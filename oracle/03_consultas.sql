/* =====================================================================
   ORACLE - 03: CONSULTAS (SELECT)
   Cada bloco tem: o que faz, quando usar e a diferença para o SQL Server.
   Dica: no FreeSQL, selecione só uma consulta e rode, para ver o resultado
   de cada uma separadamente.
   ===================================================================== */

-- =====================================================================
-- 1. BÁSICO: WHERE, ORDER BY, LIKE, BETWEEN, IN
-- =====================================================================
SELECT nome, uf
FROM cliente
WHERE uf IN ('SP', 'RJ')
  AND nome LIKE '%a%'                 -- LIKE diferencia maiúsculas no Oracle
ORDER BY nome;

SELECT pedido_id, valor_total
FROM pedido
WHERE valor_total BETWEEN 300 AND 2000
ORDER BY valor_total DESC;

-- Busca sem diferenciar maiúsculas: compare tudo em maiúsculo
SELECT nome FROM cliente WHERE UPPER(nome) LIKE '%FARM%';

-- =====================================================================
-- 2. TEXTO
--    SQL Server: '+' concatena  |  Oracle: '||'
-- =====================================================================
SELECT nome,
       UPPER(nome)                       AS maiusculo,
       INITCAP(LOWER(nome))              AS primeira_maiuscula,
       LENGTH(nome)                      AS tamanho,
       SUBSTR(documento, 1, 8)           AS raiz_cnpj,          -- SUBSTR(texto, início, quantidade)
       INSTR(nome, ' ')                  AS posicao_espaco,
       nome || ' (' || uf || ')'         AS nome_com_uf,
       LPAD(cliente_id, 6, '0')          AS codigo_6_digitos,   -- 000001
       REPLACE(documento, '0', '*')      AS documento_mascarado
FROM cliente;

-- CEP formatado 00000-000
SELECT codigo_rastreio,
       SUBSTR(cep_destino, 1, 5) || '-' || SUBSTR(cep_destino, 6, 3) AS cep
FROM entrega;

-- =====================================================================
-- 3. DATAS
--    SQL Server: GETDATE(), DATEADD, DATEDIFF  |  Oracle: SYSDATE, + n, a - b
--    DATE no Oracle guarda data E hora. TRUNC tira a hora.
-- =====================================================================
SELECT SYSDATE                                   AS agora,
       TRUNC(SYSDATE)                            AS hoje_sem_hora,
       SYSDATE + 7                               AS daqui_7_dias,
       ADD_MONTHS(TRUNC(SYSDATE), 1)             AS daqui_1_mes,
       TRUNC(SYSDATE, 'MM')                      AS primeiro_dia_do_mes,
       LAST_DAY(SYSDATE)                         AS ultimo_dia_do_mes,
       TO_CHAR(SYSDATE, 'DD/MM/YYYY HH24:MI')    AS formatado,
       TO_DATE('25/12/2026', 'DD/MM/YYYY')       AS texto_para_data
FROM dual;                                       -- DUAL: tabela de 1 linha para SELECT sem tabela

-- Dias de atraso: subtrair datas dá a diferença em dias
SELECT codigo_rastreio,
       prazo_previsto,
       data_entrega,
       NVL(data_entrega, TRUNC(SYSDATE)) - prazo_previsto AS dias_de_diferenca
FROM entrega;

-- Pedidos do mês atual
SELECT pedido_id, data_pedido
FROM pedido
WHERE data_pedido >= TRUNC(SYSDATE, 'MM');

-- =====================================================================
-- 4. NULOS E CONDIÇÕES
--    SQL Server: ISNULL  |  Oracle: NVL (COALESCE existe nos dois)
-- =====================================================================
SELECT codigo_rastreio,
       NVL(valor_frete, 0)                                AS frete_ou_zero,
       NVL2(data_entrega, 'ENTREGUE', 'PENDENTE')         AS situacao,     -- se não nulo, senão
       COALESCE(data_entrega, prazo_previsto, SYSDATE)    AS primeira_data_preenchida,
       CASE
         WHEN data_entrega IS NOT NULL AND data_entrega <= prazo_previsto THEN 'NO PRAZO'
         WHEN data_entrega IS NOT NULL                                    THEN 'ENTREGUE COM ATRASO'
         WHEN prazo_previsto < TRUNC(SYSDATE)                             THEN 'ATRASADA'
         ELSE 'DENTRO DO PRAZO'
       END                                                AS classificacao,
       DECODE(uf_destino, 'SP', 'Capital', 'Outros')      AS regiao        -- DECODE: "CASE" antigo do Oracle
FROM entrega;

-- =====================================================================
-- 5. JOINS
-- =====================================================================
-- INNER: só o que existe nos dois lados
SELECT e.codigo_rastreio, c.nome, e.uf_destino
FROM entrega e
JOIN pedido p  ON p.pedido_id  = e.pedido_id
JOIN cliente c ON c.cliente_id = p.cliente_id;

-- LEFT: todos os pedidos, com ou sem entrega (pedido sem entrega = colunas nulas)
SELECT p.pedido_id, p.status, e.codigo_rastreio
FROM pedido p
LEFT JOIN entrega e ON e.pedido_id = p.pedido_id
ORDER BY p.pedido_id;

-- Pedidos SEM entrega: LEFT JOIN + IS NULL
SELECT p.pedido_id, p.status
FROM pedido p
LEFT JOIN entrega e ON e.pedido_id = p.pedido_id
WHERE e.entrega_id IS NULL;

-- FULL OUTER: tudo dos dois lados
SELECT tf.uf_destino AS uf_tabela, e.uf_destino AS uf_entrega, e.codigo_rastreio
FROM tabela_frete tf
FULL OUTER JOIN entrega e ON e.uf_destino = tf.uf_destino;

-- SELF JOIN: pares de clientes da mesma UF
SELECT c1.nome AS cliente_a, c2.nome AS cliente_b, c1.uf
FROM cliente c1
JOIN cliente c2 ON c2.uf = c1.uf AND c2.cliente_id > c1.cliente_id;

-- Sintaxe ANTIGA de join do Oracle: ainda aparece em sistema legado.
-- O (+) marca o lado opcional = LEFT JOIN.
SELECT p.pedido_id, e.codigo_rastreio
FROM pedido p, entrega e
WHERE e.pedido_id (+) = p.pedido_id;

-- =====================================================================
-- 6. AGRUPAMENTO: GROUP BY, HAVING, ROLLUP
-- =====================================================================
SELECT uf_destino,
       COUNT(*)            AS qtd_entregas,
       SUM(peso_kg)        AS peso_total,
       ROUND(AVG(valor_frete), 2) AS frete_medio,
       MAX(peso_kg)        AS maior_peso
FROM entrega
GROUP BY uf_destino
HAVING COUNT(*) >= 1                  -- HAVING filtra depois de agrupar; WHERE filtra antes
ORDER BY qtd_entregas DESC;

-- ROLLUP: acrescenta a linha de total geral
SELECT NVL(uf_destino, 'TOTAL') AS uf, COUNT(*) AS qtd, SUM(valor_frete) AS frete
FROM entrega
GROUP BY ROLLUP (uf_destino);

-- LISTAGG: junta valores de várias linhas numa só (como STRING_AGG do SQL Server)
SELECT uf_destino,
       LISTAGG(codigo_rastreio, ', ') WITHIN GROUP (ORDER BY codigo_rastreio) AS codigos
FROM entrega
GROUP BY uf_destino;

-- =====================================================================
-- 7. SUBCONSULTAS
-- =====================================================================
-- IN
SELECT nome FROM cliente
WHERE cliente_id IN (SELECT cliente_id FROM pedido WHERE status = 'CANCELADO');

-- EXISTS: clientes que têm pelo menos um pedido entregue (para na 1ª linha achada)
SELECT c.nome FROM cliente c
WHERE EXISTS (SELECT 1 FROM pedido p WHERE p.cliente_id = c.cliente_id AND p.status = 'ENTREGUE');

-- NOT EXISTS: clientes sem nenhum pedido aberto
SELECT c.nome FROM cliente c
WHERE NOT EXISTS (SELECT 1 FROM pedido p WHERE p.cliente_id = c.cliente_id AND p.status = 'ABERTO');

-- Correlacionada: pedidos acima da média do PRÓPRIO cliente
SELECT p.pedido_id, p.cliente_id, p.valor_total
FROM pedido p
WHERE p.valor_total > (SELECT AVG(p2.valor_total) FROM pedido p2 WHERE p2.cliente_id = p.cliente_id);

-- Escalar no SELECT: quantidade de eventos de cada entrega
SELECT e.codigo_rastreio,
       (SELECT COUNT(*) FROM evento_rastreio ev WHERE ev.entrega_id = e.entrega_id) AS qtd_eventos
FROM entrega e;

-- =====================================================================
-- 8. CTE (WITH): consulta em etapas, mais fácil de ler
-- =====================================================================
WITH total_por_cliente AS (
  SELECT cliente_id, SUM(valor_total) AS total
  FROM pedido
  WHERE status <> 'CANCELADO'
  GROUP BY cliente_id
)
SELECT c.nome, t.total
FROM total_por_cliente t
JOIN cliente c ON c.cliente_id = t.cliente_id
WHERE t.total > (SELECT AVG(total) FROM total_por_cliente)
ORDER BY t.total DESC;

-- =====================================================================
-- 9. FUNÇÕES DE JANELA (OVER): calculam sem "juntar" as linhas
-- =====================================================================
SELECT cliente_id, pedido_id, valor_total,
       ROW_NUMBER() OVER (PARTITION BY cliente_id ORDER BY valor_total DESC) AS posicao_no_cliente,
       RANK()       OVER (ORDER BY valor_total DESC)                        AS ranking_geral,
       SUM(valor_total) OVER (PARTITION BY cliente_id)                      AS total_do_cliente,
       SUM(valor_total) OVER (ORDER BY data_pedido)                         AS acumulado_no_tempo,
       ROUND(RATIO_TO_REPORT(valor_total) OVER () * 100, 1)                 AS percentual_do_total
FROM pedido
ORDER BY cliente_id, posicao_no_cliente;

-- LAG / LEAD: comparar com o evento anterior / seguinte
-- Tempo entre um evento e outro da mesma entrega (em horas)
SELECT entrega_id, situacao, data_evento,
       LAG(situacao) OVER (PARTITION BY entrega_id ORDER BY data_evento) AS situacao_anterior,
       ROUND((data_evento - LAG(data_evento) OVER (PARTITION BY entrega_id ORDER BY data_evento)) * 24, 1) AS horas_desde_anterior
FROM evento_rastreio
ORDER BY entrega_id, data_evento;

-- =====================================================================
-- 10. TOP-N E PAGINAÇÃO
--     SQL Server: TOP 3  |  Oracle 12c+: FETCH FIRST  |  antigo: ROWNUM
-- =====================================================================
SELECT pedido_id, valor_total FROM pedido
ORDER BY valor_total DESC
FETCH FIRST 3 ROWS ONLY;

-- Página 2, com 3 registros por página
SELECT pedido_id, valor_total FROM pedido
ORDER BY pedido_id
OFFSET 3 ROWS FETCH NEXT 3 ROWS ONLY;

-- Jeito antigo (Oracle 11g ou anterior): ROWNUM só depois de ordenar na subconsulta
SELECT * FROM (
  SELECT pedido_id, valor_total FROM pedido ORDER BY valor_total DESC
) WHERE ROWNUM <= 3;

-- =====================================================================
-- 11. ÚLTIMO EVENTO DE CADA ENTREGA (a pergunta mais clássica)
-- =====================================================================
-- A) ROW_NUMBER: funciona em qualquer versão
SELECT entrega_id, situacao, data_evento
FROM (
  SELECT ev.*, ROW_NUMBER() OVER (PARTITION BY entrega_id ORDER BY data_evento DESC) AS rn
  FROM evento_rastreio ev
)
WHERE rn = 1;

-- B) KEEP (DENSE_RANK LAST): jeito bem "Oracle", curto
SELECT entrega_id,
       MAX(situacao) KEEP (DENSE_RANK LAST ORDER BY data_evento) AS ultima_situacao,
       MAX(data_evento)                                           AS ultima_data
FROM evento_rastreio
GROUP BY entrega_id;

-- C) OUTER APPLY (Oracle 12c+, igual ao SQL Server)
SELECT e.codigo_rastreio, u.situacao, u.data_evento
FROM entrega e
OUTER APPLY (
  SELECT ev.situacao, ev.data_evento
  FROM evento_rastreio ev
  WHERE ev.entrega_id = e.entrega_id
  ORDER BY ev.data_evento DESC
  FETCH FIRST 1 ROW ONLY
) u;

-- =====================================================================
-- 12. PIVOT: transforma linhas em colunas
--     Entregas por UF, separadas em entregues e pendentes
-- =====================================================================
SELECT *
FROM (
  SELECT uf_destino, NVL2(data_entrega, 'ENTREGUE', 'PENDENTE') AS situacao
  FROM entrega
)
PIVOT (COUNT(*) FOR situacao IN ('ENTREGUE' AS entregues, 'PENDENTE' AS pendentes))
ORDER BY uf_destino;

-- =====================================================================
-- 13. CONJUNTOS: UNION, UNION ALL, INTERSECT, MINUS
--     SQL Server: EXCEPT  |  Oracle: MINUS
-- =====================================================================
-- UFs atendidas na tabela de frete que ainda não receberam entrega
SELECT uf_destino FROM tabela_frete
MINUS
SELECT uf_destino FROM entrega;

-- UFs que aparecem nas duas
SELECT uf_destino FROM tabela_frete
INTERSECT
SELECT uf_destino FROM entrega;

-- =====================================================================
-- 14. NEGÓCIO (estilo PGL)
-- =====================================================================
-- Entregas atrasadas (não entregues e com prazo vencido)
SELECT e.codigo_rastreio, c.nome, e.prazo_previsto,
       TRUNC(SYSDATE) - e.prazo_previsto AS dias_atraso
FROM entrega e
JOIN pedido p  ON p.pedido_id  = e.pedido_id
JOIN cliente c ON c.cliente_id = p.cliente_id
WHERE e.data_entrega IS NULL
  AND e.prazo_previsto < TRUNC(SYSDATE)
ORDER BY dias_atraso DESC;

-- KPI: % de entregas no prazo (On Time Delivery), por UF
SELECT uf_destino,
       COUNT(*)                                                         AS entregues,
       SUM(CASE WHEN data_entrega <= prazo_previsto THEN 1 ELSE 0 END)  AS no_prazo,
       ROUND(100 * SUM(CASE WHEN data_entrega <= prazo_previsto THEN 1 ELSE 0 END) / COUNT(*), 1) AS perc_no_prazo
FROM entrega
WHERE data_entrega IS NOT NULL
GROUP BY uf_destino;

-- Frete gravado x frete pela tabela (conferência)
SELECT e.codigo_rastreio, e.peso_kg, e.valor_frete AS frete_gravado,
       ROUND(tf.valor_base + e.peso_kg * tf.valor_por_kg, 2) AS frete_tabela
FROM entrega e
JOIN tabela_frete tf ON tf.uf_destino = e.uf_destino;

-- =====================================================================
-- 15. VIEW: guarda uma consulta com nome, para reaproveitar
-- =====================================================================
CREATE OR REPLACE VIEW vw_entrega_status AS
SELECT e.entrega_id, e.codigo_rastreio, c.nome AS cliente, e.uf_destino,
       e.prazo_previsto, e.data_entrega,
       u.situacao AS ultima_situacao
FROM entrega e
JOIN pedido p  ON p.pedido_id  = e.pedido_id
JOIN cliente c ON c.cliente_id = p.cliente_id
OUTER APPLY (
  SELECT ev.situacao FROM evento_rastreio ev
  WHERE ev.entrega_id = e.entrega_id
  ORDER BY ev.data_evento DESC
  FETCH FIRST 1 ROW ONLY
) u;

SELECT * FROM vw_entrega_status ORDER BY entrega_id;

-- =====================================================================
-- 16. PLANO DE EXECUÇÃO: como o Oracle vai executar a consulta
--     Use para responder "a consulta ficou lenta, o que você faz?"
-- =====================================================================
EXPLAIN PLAN FOR
SELECT * FROM evento_rastreio WHERE entrega_id = 3 ORDER BY data_evento;

SELECT * FROM TABLE(DBMS_XPLAN.DISPLAY);
