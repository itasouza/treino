-- =====================================================================
-- Treino PGL - Exercícios de SQL (tente antes de olhar a solução)
-- =====================================================================
USE TreinoPGL;
GO

-- ---------------------------------------------------------------------
-- E1 (INNER JOIN): liste código de rastreio, nome do cliente e UF de
--     destino de todas as entregas.
-- ---------------------------------------------------------------------
SELECT e.CodigoRastreio, c.Nome, e.UFDestino
FROM dbo.Entrega e
INNER JOIN dbo.Pedido  p ON p.PedidoId  = e.PedidoId
INNER JOIN dbo.Cliente c ON c.ClienteId = p.ClienteId;

-- ---------------------------------------------------------------------
-- E2 (LEFT JOIN): pedidos que ainda NÃO têm entrega criada.
--     Pergunta-armadilha: por que o filtro vai no WHERE com IS NULL?
-- ---------------------------------------------------------------------
SELECT p.PedidoId, p.Status, p.ValorTotal
FROM dbo.Pedido p
LEFT JOIN dbo.Entrega e ON e.PedidoId = p.PedidoId
WHERE e.EntregaId IS NULL;

-- ---------------------------------------------------------------------
-- E3 (GROUP BY + HAVING): por UF, quantidade de entregas, peso total e
--     frete médio; só UFs com mais de 1 entrega.
-- ---------------------------------------------------------------------
SELECT e.UFDestino,
       COUNT(*)              AS QtdEntregas,
       SUM(e.PesoKg)         AS PesoTotalKg,
       AVG(e.ValorFrete)     AS FreteMedio
FROM dbo.Entrega e
GROUP BY e.UFDestino
HAVING COUNT(*) > 1;

-- ---------------------------------------------------------------------
-- E4 (prazo): entregas atrasadas. Atrasou = entregou depois do prazo
--     OU ainda não entregou e o prazo já passou.
-- ---------------------------------------------------------------------
SELECT e.CodigoRastreio, e.PrazoPrevisto, e.DataEntrega,
       DATEDIFF(DAY, e.PrazoPrevisto, COALESCE(e.DataEntrega, CAST(GETDATE() AS DATE))) AS DiasAtraso
FROM dbo.Entrega e
WHERE (e.DataEntrega IS NOT NULL AND e.DataEntrega > e.PrazoPrevisto)
   OR (e.DataEntrega IS NULL     AND e.PrazoPrevisto < CAST(GETDATE() AS DATE));

-- ---------------------------------------------------------------------
-- E5 (último evento de cada entrega) - pergunta clássica.
--     Solução A: ROW_NUMBER. Solução B: OUTER APPLY (a que você usa no Protheus).
-- ---------------------------------------------------------------------
-- A
WITH Ult AS (
    SELECT ev.*, ROW_NUMBER() OVER (PARTITION BY ev.EntregaId ORDER BY ev.DataEvento DESC) AS rn
    FROM dbo.EventoRastreio ev
)
SELECT e.CodigoRastreio, u.Situacao, u.DataEvento, u.Local
FROM dbo.Entrega e
JOIN Ult u ON u.EntregaId = e.EntregaId AND u.rn = 1;

-- B
SELECT e.CodigoRastreio, u.Situacao, u.DataEvento, u.Local
FROM dbo.Entrega e
OUTER APPLY (
    SELECT TOP 1 ev.Situacao, ev.DataEvento, ev.Local
    FROM dbo.EventoRastreio ev
    WHERE ev.EntregaId = e.EntregaId
    ORDER BY ev.DataEvento DESC
) u;

-- ---------------------------------------------------------------------
-- E6 (subconsulta): clientes cujo valor total de pedidos está acima da
--     média dos clientes.
-- ---------------------------------------------------------------------
SELECT c.Nome, SUM(p.ValorTotal) AS TotalCliente
FROM dbo.Cliente c
JOIN dbo.Pedido p ON p.ClienteId = c.ClienteId
WHERE p.Status <> 'CANCELADO'
GROUP BY c.Nome
HAVING SUM(p.ValorTotal) > (
    SELECT AVG(t.Total) FROM (
        SELECT SUM(ValorTotal) AS Total
        FROM dbo.Pedido WHERE Status <> 'CANCELADO'
        GROUP BY ClienteId) t
);

-- ---------------------------------------------------------------------
-- E7 (cálculo de frete em SQL): frete = ValorBase + PesoKg * ValorPorKg,
--     comparado com o frete gravado.
-- ---------------------------------------------------------------------
SELECT e.CodigoRastreio, e.PesoKg, e.ValorFrete AS FreteGravado,
       CAST(tf.ValorBase + e.PesoKg * tf.ValorPorKg AS DECIMAL(10,2)) AS FreteCalculado
FROM dbo.Entrega e
JOIN dbo.TabelaFrete tf ON tf.UFDestino = e.UFDestino;
GO
