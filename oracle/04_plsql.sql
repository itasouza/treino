/* =====================================================================
   ORACLE - 04: PL/SQL (função, procedure, trigger, package, cursor)
   Rode o script inteiro. Os testes no fim mostram o resultado na saída
   (DBMS_OUTPUT). Se a saída não aparecer, ative a opção de mostrar
   "DBMS Output" no FreeSQL.
   ===================================================================== */

-- ---------------------------------------------------------------------
-- FUNÇÃO: devolve um valor e pode ser usada dentro de SELECT.
-- %TYPE: a variável assume o mesmo tipo da coluna (muda junto se a coluna mudar).
-- ---------------------------------------------------------------------
CREATE OR REPLACE FUNCTION fn_calcular_frete (
  p_uf    IN VARCHAR2,
  p_peso  IN NUMBER
) RETURN NUMBER
IS
  v_base  tabela_frete.valor_base%TYPE;
  v_kg    tabela_frete.valor_por_kg%TYPE;
BEGIN
  SELECT valor_base, valor_por_kg
    INTO v_base, v_kg
    FROM tabela_frete
   WHERE uf_destino = p_uf;

  RETURN ROUND(v_base + p_peso * v_kg, 2);
EXCEPTION
  WHEN NO_DATA_FOUND THEN
    RETURN NULL;                     -- UF sem tabela de frete
END fn_calcular_frete;
/

-- ---------------------------------------------------------------------
-- PROCEDURE: executa uma regra de negócio que mexe em mais de uma tabela.
-- Erro de negócio: RAISE_APPLICATION_ERROR com código entre -20000 e -20999
-- (é o "THROW" do Oracle; no Delphi chega como exceção com essa mensagem).
-- Sem COMMIT aqui dentro: quem chama decide (no Delphi, StartTransaction/Commit).
-- ---------------------------------------------------------------------
CREATE OR REPLACE PROCEDURE prc_registrar_evento (
  p_codigo    IN VARCHAR2,
  p_situacao  IN VARCHAR2,
  p_local     IN VARCHAR2 DEFAULT NULL
)
IS
  v_entrega_id  entrega.entrega_id%TYPE;
  v_pedido_id   entrega.pedido_id%TYPE;
BEGIN
  SELECT entrega_id, pedido_id
    INTO v_entrega_id, v_pedido_id
    FROM entrega
   WHERE codigo_rastreio = p_codigo;

  INSERT INTO evento_rastreio (entrega_id, situacao, local_evento)
  VALUES (v_entrega_id, p_situacao, p_local);

  IF p_situacao = 'ENTREGUE' THEN
    UPDATE entrega SET data_entrega = TRUNC(SYSDATE) WHERE entrega_id = v_entrega_id;
    UPDATE pedido  SET status = 'ENTREGUE'           WHERE pedido_id  = v_pedido_id;
  END IF;
EXCEPTION
  WHEN NO_DATA_FOUND THEN
    RAISE_APPLICATION_ERROR(-20001, 'Código de rastreio não encontrado: ' || p_codigo);
END prc_registrar_evento;
/

-- ---------------------------------------------------------------------
-- TRIGGER DE AUDITORIA: grava quem mudou o peso, de quanto para quanto.
-- :OLD = valor antes  |  :NEW = valor depois
-- ---------------------------------------------------------------------
CREATE OR REPLACE TRIGGER trg_auditoria_peso
  AFTER UPDATE OF peso_kg ON entrega
  FOR EACH ROW
BEGIN
  INSERT INTO auditoria_entrega (entrega_id, campo, valor_antigo, valor_novo)
  VALUES (:OLD.entrega_id, 'PESO_KG', TO_CHAR(:OLD.peso_kg), TO_CHAR(:NEW.peso_kg));
END;
/

-- ---------------------------------------------------------------------
-- PACKAGE: agrupa funções e procedures de um mesmo assunto.
-- SPEC = o que é público  |  BODY = a implementação
-- ---------------------------------------------------------------------
CREATE OR REPLACE PACKAGE pkg_entrega IS
  FUNCTION status_atual (p_entrega_id IN NUMBER) RETURN VARCHAR2;
  FUNCTION esta_atrasada (p_entrega_id IN NUMBER) RETURN VARCHAR2;   -- 'S' ou 'N'
END pkg_entrega;
/

CREATE OR REPLACE PACKAGE BODY pkg_entrega IS

  FUNCTION status_atual (p_entrega_id IN NUMBER) RETURN VARCHAR2 IS
    v_situacao  evento_rastreio.situacao%TYPE;
  BEGIN
    SELECT MAX(situacao) KEEP (DENSE_RANK LAST ORDER BY data_evento)
      INTO v_situacao
      FROM evento_rastreio
     WHERE entrega_id = p_entrega_id;
    RETURN NVL(v_situacao, 'SEM EVENTO');
  END status_atual;

  FUNCTION esta_atrasada (p_entrega_id IN NUMBER) RETURN VARCHAR2 IS
    v_qtd  NUMBER;
  BEGIN
    SELECT COUNT(*)
      INTO v_qtd
      FROM entrega
     WHERE entrega_id = p_entrega_id
       AND data_entrega IS NULL
       AND prazo_previsto < TRUNC(SYSDATE);
    RETURN CASE WHEN v_qtd > 0 THEN 'S' ELSE 'N' END;
  END esta_atrasada;

END pkg_entrega;
/

-- =====================================================================
-- TESTES (rodam como blocos anônimos)
-- =====================================================================

-- Função dentro de SELECT
SELECT codigo_rastreio, uf_destino, peso_kg,
       fn_calcular_frete(uf_destino, peso_kg) AS frete_calculado,
       pkg_entrega.status_atual(entrega_id)   AS status,
       pkg_entrega.esta_atrasada(entrega_id)  AS atrasada
FROM entrega
ORDER BY entrega_id;

-- CURSOR FOR LOOP: percorre linha a linha (o jeito mais simples de cursor)
BEGIN
  FOR r IN (SELECT codigo_rastreio, prazo_previsto
              FROM entrega
             WHERE data_entrega IS NULL
               AND prazo_previsto < TRUNC(SYSDATE)) LOOP
    DBMS_OUTPUT.PUT_LINE(r.codigo_rastreio || ' atrasada desde ' ||
                         TO_CHAR(r.prazo_previsto, 'DD/MM/YYYY'));
  END LOOP;
END;
/

-- Procedure com sucesso e com erro tratado
BEGIN
  prc_registrar_evento('PG000000004BR', 'SAIU_PARA_ENTREGA', 'Belo Horizonte/MG');
  DBMS_OUTPUT.PUT_LINE('Evento registrado. Status agora: ' || pkg_entrega.status_atual(4));

  BEGIN
    prc_registrar_evento('NAOEXISTE', 'ENTREGUE');
  EXCEPTION
    WHEN OTHERS THEN
      DBMS_OUTPUT.PUT_LINE('Erro esperado -> ' || SQLERRM);   -- SQLERRM: mensagem do erro
  END;

  COMMIT;
END;
/

-- Trigger de auditoria em ação
UPDATE entrega SET peso_kg = 31.5 WHERE entrega_id = 4;
COMMIT;
SELECT * FROM auditoria_entrega ORDER BY auditoria_id;

-- BULK COLLECT + FORALL: processa em lote (muito mais rápido que linha a linha)
DECLARE
  TYPE t_ids IS TABLE OF entrega.entrega_id%TYPE;
  v_ids  t_ids;
BEGIN
  SELECT entrega_id BULK COLLECT INTO v_ids
    FROM entrega
   WHERE valor_frete IS NULL;

  FORALL i IN 1 .. v_ids.COUNT
    UPDATE entrega
       SET valor_frete = fn_calcular_frete(uf_destino, peso_kg)
     WHERE entrega_id = v_ids(i);

  DBMS_OUTPUT.PUT_LINE(v_ids.COUNT || ' frete(s) calculado(s) em lote');
  COMMIT;
END;
/
