-- =====================================================================
-- Treino PGL - Procedure com transação (integridade de dados)
-- Registra um evento de rastreio e, se for ENTREGUE, fecha a entrega e
-- o pedido. Tudo ou nada.
-- =====================================================================
USE TreinoPGL;
GO
CREATE OR ALTER PROCEDURE dbo.sp_RegistrarEvento
    @CodigoRastreio VARCHAR(20),
    @Situacao       VARCHAR(30),
    @Local          VARCHAR(60) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;   -- qualquer erro desfaz a transação inteira

    DECLARE @EntregaId INT, @PedidoId INT;

    SELECT @EntregaId = EntregaId, @PedidoId = PedidoId
    FROM dbo.Entrega WHERE CodigoRastreio = @CodigoRastreio;

    IF @EntregaId IS NULL
        THROW 50001, 'Código de rastreio não encontrado.', 1;

    BEGIN TRY
        BEGIN TRANSACTION;

        INSERT INTO dbo.EventoRastreio (EntregaId, Situacao, Local)
        VALUES (@EntregaId, @Situacao, @Local);

        IF @Situacao = 'ENTREGUE'
        BEGIN
            UPDATE dbo.Entrega SET DataEntrega = CAST(SYSDATETIME() AS DATE)
            WHERE EntregaId = @EntregaId;

            UPDATE dbo.Pedido SET Status = 'ENTREGUE'
            WHERE PedidoId = @PedidoId;
        END

        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
        THROW;   -- devolve o erro original para quem chamou (o Delphi)
    END CATCH
END;
GO

-- Teste:
-- EXEC dbo.sp_RegistrarEvento 'PGL0000002BR', 'ENTREGUE', 'São Paulo/SP';
-- EXEC dbo.sp_RegistrarEvento 'NAOEXISTE',    'ENTREGUE';   -- deve dar erro 50001
