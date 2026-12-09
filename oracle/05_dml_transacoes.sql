/* =====================================================================
   ORACLE - 05: INSERT, UPDATE, DELETE, MERGE E TRANSAÇÕES
   Importante: no Oracle NÃO existe autocommit por padrão.
   Toda alteração fica pendente até COMMIT (grava) ou ROLLBACK (desfaz).
   ===================================================================== */

-- ---------------------------------------------------------------------
-- INSERT com IDENTITY e com SEQUENCE
-- ---------------------------------------------------------------------
INSERT INTO cliente (nome, documento, uf)                 -- cliente_id vem do IDENTITY
VALUES ('Transportes Norte', '55666777000188', 'BA');

INSERT INTO entrega (pedido_id, codigo_rastreio, cep_destino, uf_destino, peso_kg)
VALUES (5, 'PG000000101BR', '04583110', 'SP', 2.5);       -- entrega_id vem da trigger + sequence

SELECT seq_entrega.CURRVAL AS ultimo_id_gerado FROM dual; -- CURRVAL: último valor desta sessão

-- INSERT ... SELECT: copia dados de uma consulta
INSERT INTO evento_rastreio (entrega_id, situacao, local_evento)
SELECT entrega_id, 'POSTADO', 'Centro de distribuição'
FROM entrega
WHERE codigo_rastreio = 'PG000000101BR';

COMMIT;

-- ---------------------------------------------------------------------
-- RETURNING INTO: recupera o ID gerado no mesmo comando (dentro de PL/SQL)
-- ---------------------------------------------------------------------
DECLARE
  v_id  entrega.entrega_id%TYPE;
BEGIN
  INSERT INTO entrega (pedido_id, codigo_rastreio, cep_destino, uf_destino, peso_kg)
  VALUES (5, 'PG000000102BR', '01310100', 'SP', 1.0)
  RETURNING entrega_id INTO v_id;

  DBMS_OUTPUT.PUT_LINE('Nova entrega criada com id ' || v_id);
  ROLLBACK;                                            -- desfaz: era só um teste
END;
/

-- ---------------------------------------------------------------------
-- UPDATE usando valor de outra tabela (subconsulta correlacionada)
-- ---------------------------------------------------------------------
UPDATE entrega e
   SET valor_frete = (SELECT ROUND(tf.valor_base + e.peso_kg * tf.valor_por_kg, 2)
                        FROM tabela_frete tf
                       WHERE tf.uf_destino = e.uf_destino),
       prazo_previsto = NVL(prazo_previsto,
                            TRUNC(SYSDATE) + (SELECT tf.prazo_dias FROM tabela_frete tf
                                               WHERE tf.uf_destino = e.uf_destino))
 WHERE valor_frete IS NULL;

COMMIT;

-- ---------------------------------------------------------------------
-- MERGE: "atualiza se existe, insere se não existe" (upsert)
-- Uso típico: importar a tabela de frete enviada por um parceiro.
-- ---------------------------------------------------------------------
MERGE INTO tabela_frete t
USING (
  SELECT 'SP' AS uf, 1 AS prazo, 13.00 AS base, 1.60 AS kg FROM dual UNION ALL   -- já existe: atualiza
  SELECT 'BA',       5,          22.00,         3.10       FROM dual             -- não existe: insere
) s
ON (t.uf_destino = s.uf)
WHEN MATCHED THEN
  UPDATE SET t.prazo_dias = s.prazo, t.valor_base = s.base, t.valor_por_kg = s.kg
WHEN NOT MATCHED THEN
  INSERT (uf_destino, prazo_dias, valor_base, valor_por_kg)
  VALUES (s.uf, s.prazo, s.base, s.kg);

SELECT * FROM tabela_frete ORDER BY uf_destino;
COMMIT;

-- ---------------------------------------------------------------------
-- SAVEPOINT: desfazer só uma parte da transação
-- ---------------------------------------------------------------------
UPDATE pedido SET status = 'EXPEDIDO' WHERE pedido_id = 5;
SAVEPOINT depois_do_pedido;

DELETE FROM evento_rastreio WHERE entrega_id = 2;      -- engano!
ROLLBACK TO depois_do_pedido;                           -- volta só o DELETE

SELECT pedido_id, status FROM pedido WHERE pedido_id = 5;              -- continua EXPEDIDO
SELECT COUNT(*) AS eventos_entrega_2 FROM evento_rastreio WHERE entrega_id = 2;   -- eventos voltaram
ROLLBACK;                                               -- desfaz o resto (o UPDATE)

-- ---------------------------------------------------------------------
-- DELETE respeitando a chave estrangeira: filhos antes do pai
-- (ou ON DELETE CASCADE na FK, que apaga os filhos sozinho - use com cuidado)
-- ---------------------------------------------------------------------
DELETE FROM evento_rastreio
 WHERE entrega_id = (SELECT entrega_id FROM entrega WHERE codigo_rastreio = 'PG000000101BR');
DELETE FROM entrega WHERE codigo_rastreio = 'PG000000101BR';
COMMIT;

-- ---------------------------------------------------------------------
-- Erro de constraint: tente rodar e leia a mensagem
-- ---------------------------------------------------------------------
-- INSERT INTO entrega (pedido_id, codigo_rastreio, cep_destino, uf_destino, peso_kg)
-- VALUES (1, 'PG000000001BR', '01310100', 'SP', 1);   -- ORA-00001: código duplicado (UNIQUE)
-- INSERT INTO entrega (pedido_id, codigo_rastreio, cep_destino, uf_destino, peso_kg)
-- VALUES (999, 'PG999999999BR', '01310100', 'SP', 1); -- ORA-02291: pedido 999 não existe (FK)
-- UPDATE entrega SET peso_kg = 0 WHERE entrega_id = 1; -- ORA-02290: viola o CHECK do peso
