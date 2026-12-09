-- =====================================================================
-- Treino PGL - Modelo logístico (SQL Server)
-- Cria um banco pequeno de pedidos, entregas e rastreio.
-- =====================================================================
IF DB_ID('TreinoPGL') IS NULL CREATE DATABASE TreinoPGL;
GO
USE TreinoPGL;
GO

IF OBJECT_ID('dbo.EventoRastreio') IS NOT NULL DROP TABLE dbo.EventoRastreio;
IF OBJECT_ID('dbo.Entrega')        IS NOT NULL DROP TABLE dbo.Entrega;
IF OBJECT_ID('dbo.Pedido')         IS NOT NULL DROP TABLE dbo.Pedido;
IF OBJECT_ID('dbo.TabelaFrete')    IS NOT NULL DROP TABLE dbo.TabelaFrete;
IF OBJECT_ID('dbo.Cliente')        IS NOT NULL DROP TABLE dbo.Cliente;
GO

CREATE TABLE dbo.Cliente (
    ClienteId   INT IDENTITY PRIMARY KEY,
    Nome        VARCHAR(100) NOT NULL,
    Documento   VARCHAR(14)  NOT NULL UNIQUE,   -- CPF ou CNPJ só com dígitos
    UF          CHAR(2)      NOT NULL
);

CREATE TABLE dbo.TabelaFrete (
    UFDestino     CHAR(2)       NOT NULL PRIMARY KEY,
    PrazoDias     INT           NOT NULL,
    ValorBase     DECIMAL(10,2) NOT NULL,       -- valor fixo por envio
    ValorPorKg    DECIMAL(10,2) NOT NULL
);

CREATE TABLE dbo.Pedido (
    PedidoId     INT IDENTITY PRIMARY KEY,
    ClienteId    INT           NOT NULL REFERENCES dbo.Cliente(ClienteId),
    DataPedido   DATETIME2     NOT NULL DEFAULT SYSDATETIME(),
    ValorTotal   DECIMAL(12,2) NOT NULL,
    Status       VARCHAR(20)   NOT NULL DEFAULT 'ABERTO'
        CHECK (Status IN ('ABERTO','EXPEDIDO','ENTREGUE','CANCELADO'))
);

CREATE TABLE dbo.Entrega (
    EntregaId      INT IDENTITY PRIMARY KEY,
    PedidoId       INT           NOT NULL REFERENCES dbo.Pedido(PedidoId),
    CodigoRastreio VARCHAR(20)   NOT NULL UNIQUE,
    CEPDestino     CHAR(8)       NOT NULL,
    UFDestino      CHAR(2)       NOT NULL,
    PesoKg         DECIMAL(10,3) NOT NULL CHECK (PesoKg > 0),
    ValorFrete     DECIMAL(10,2) NULL,
    PrazoPrevisto  DATE          NULL,
    DataEntrega    DATE          NULL
);

CREATE TABLE dbo.EventoRastreio (
    EventoId    BIGINT IDENTITY PRIMARY KEY,
    EntregaId   INT          NOT NULL REFERENCES dbo.Entrega(EntregaId),
    DataEvento  DATETIME2    NOT NULL DEFAULT SYSDATETIME(),
    Situacao    VARCHAR(30)  NOT NULL,          -- POSTADO, EM_TRANSITO, SAIU_PARA_ENTREGA, ENTREGUE, OCORRENCIA
    Local       VARCHAR(60)  NULL
);

-- Índices que você deve saber justificar na entrevista
CREATE INDEX IX_Pedido_Cliente      ON dbo.Pedido(ClienteId, DataPedido);
CREATE INDEX IX_Entrega_Pedido      ON dbo.Entrega(PedidoId);
CREATE INDEX IX_Evento_Entrega_Data ON dbo.EventoRastreio(EntregaId, DataEvento DESC);
GO
