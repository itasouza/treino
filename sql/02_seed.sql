USE TreinoPGL;
GO
INSERT INTO dbo.Cliente (Nome, Documento, UF) VALUES
 ('Mercado Bom Preço', '11222333000144', 'SP'),
 ('Farmácia Vida',     '22333444000155', 'RJ'),
 ('Loja do Ponto',     '33444555000166', 'MG'),
 ('João da Silva',     '12345678901',    'SP'),
 ('Distribuidora Sul', '44555666000177', 'RS');

INSERT INTO dbo.TabelaFrete (UFDestino, PrazoDias, ValorBase, ValorPorKg) VALUES
 ('SP', 1, 12.00, 1.50), ('RJ', 2, 15.00, 2.00), ('MG', 3, 16.00, 2.20),
 ('RS', 4, 20.00, 2.80), ('BA', 5, 22.00, 3.10);

INSERT INTO dbo.Pedido (ClienteId, DataPedido, ValorTotal, Status) VALUES
 (1, '2026-11-02', 1500.00, 'ENTREGUE'),
 (1, '2026-11-20',  320.50, 'EXPEDIDO'),
 (2, '2026-11-05',  980.00, 'ENTREGUE'),
 (3, '2026-11-10', 2100.00, 'EXPEDIDO'),
 (4, '2026-11-25',   89.90, 'ABERTO'),
 (5, '2026-11-12', 4300.00, 'ENTREGUE'),
 (2, '2026-12-01',  450.00, 'CANCELADO');

INSERT INTO dbo.Entrega (PedidoId, CodigoRastreio, CEPDestino, UFDestino, PesoKg, ValorFrete, PrazoPrevisto, DataEntrega) VALUES
 (1, 'PGL0000001BR', '01310100', 'SP',  5.000, 19.50, '2026-11-03', '2026-11-03'),
 (2, 'PGL0000002BR', '04583110', 'SP',  1.200, 13.80, '2026-11-21', NULL),
 (3, 'PGL0000003BR', '20040002', 'RJ', 12.000, 39.00, '2026-11-07', '2026-11-10'),
 (4, 'PGL0000004BR', '30130010', 'MG', 30.000, 82.00, '2026-11-13', NULL),
 (6, 'PGL0000006BR', '90010000', 'RS', 50.000,160.00, '2026-11-16', '2026-11-15');

INSERT INTO dbo.EventoRastreio (EntregaId, DataEvento, Situacao, Local) VALUES
 (1, '2026-11-02 10:00', 'POSTADO',           'São Paulo/SP'),
 (1, '2026-11-03 09:00', 'SAIU_PARA_ENTREGA', 'São Paulo/SP'),
 (1, '2026-11-03 15:30', 'ENTREGUE',          'São Paulo/SP'),
 (2, '2026-11-20 16:00', 'POSTADO',           'São Paulo/SP'),
 (2, '2026-11-21 08:00', 'OCORRENCIA',        'São Paulo/SP'),
 (3, '2026-11-05 11:00', 'POSTADO',           'São Paulo/SP'),
 (3, '2026-11-07 07:00', 'EM_TRANSITO',       'Resende/RJ'),
 (3, '2026-11-10 14:00', 'ENTREGUE',          'Rio de Janeiro/RJ'),
 (4, '2026-11-10 17:00', 'POSTADO',           'São Paulo/SP'),
 (4, '2026-11-12 06:00', 'EM_TRANSITO',       'Belo Horizonte/MG'),
 (5, '2026-11-12 12:00', 'POSTADO',           'São Paulo/SP'),
 (5, '2026-11-15 10:00', 'ENTREGUE',          'Porto Alegre/RS');
GO
