-- Banco de teste para o exercício "Ache os erros" (SQL Server)

CREATE TABLE Clientes (
  Id   INT IDENTITY(1,1) PRIMARY KEY,
  Nome NVARCHAR(100) NOT NULL
);

CREATE TABLE Pedidos (
  Id        INT IDENTITY(1,1) PRIMARY KEY,
  ClienteId INT NOT NULL REFERENCES Clientes(Id),
  Status    VARCHAR(20) NOT NULL DEFAULT 'PENDENTE'
);

CREATE TABLE Entregas (
  Id          INT IDENTITY(1,1) PRIMARY KEY,
  PedidoId    INT NOT NULL REFERENCES Pedidos(Id),
  PesoKg      DECIMAL(10,3) NOT NULL,
  Entregue    BIT NOT NULL DEFAULT 0,
  DataEntrega DATE NULL
);

INSERT INTO Clientes (Nome) VALUES
  (N'Ana Souza'),
  (N'Bruno Lima'),
  (N'Carla D''Ávila');   -- apóstrofo no nome: quebra o SQL concatenado (item 3)

INSERT INTO Pedidos (ClienteId) VALUES (1), (2), (3);

INSERT INTO Entregas (PedidoId, PesoKg) VALUES
  (1, 0.750),   -- peso fracionário: some com Integer (item 6)
  (1, 1.200),
  (2, 2.500),
  (3, 0.300);

-- ------------------------------------------------------------------
-- Teste do item 7 (transação sem Rollback):
-- crie a constraint abaixo para forçar falha no 2º UPDATE,
-- execute MarcarComoEntregue e depois remova a constraint.
--
-- ALTER TABLE Pedidos ADD CONSTRAINT ck_TesteFalha CHECK (Status <> 'ENTREGUE');
-- ALTER TABLE Pedidos DROP CONSTRAINT ck_TesteFalha;
-- ------------------------------------------------------------------