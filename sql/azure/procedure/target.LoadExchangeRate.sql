USE wwimporters;


GO
CREATE OR ALTER PROCEDURE target.LoadExchangeRate
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    BEGIN TRY
        BEGIN TRANSACTION;
        UPDATE target.ExchangeRate
        SET    RateDate         = b.TIME_PERIOD,
               CurrencyCode     = b.CURRENCY,
               BaseCurrencyCode = b.CURRENCY_DENOM,
               Rate             = b.OBS_VALUE,
               UpdatedAt        = SYSDATETIME()
        FROM   target.ExchangeRate AS a
               INNER JOIN
               stage.EcbExchangeRates AS b
               ON b.TIME_PERIOD = a.RateDate
                  AND b.CURRENCY = a.CurrencyCode
                  AND b.CURRENCY_DENOM = a.BaseCurrencyCode
        WHERE  a.Rate <> b.OBS_VALUE;
        INSERT INTO target.ExchangeRate (
            RateDate,
            CurrencyCode,
            BaseCurrencyCode,
            Rate,
            InsertedAt,
            UpdatedAt
        )
        SELECT a.TIME_PERIOD AS RateDate,
               a.CURRENCY AS CurrencyCode,
               a.CURRENCY_DENOM AS BaseCurrencyCode,
               a.OBS_VALUE AS Rate,
               SYSDATETIME() AS InsertedAt,
               SYSDATETIME() AS UpdatedAt
        FROM   stage.EcbExchangeRates AS a
        WHERE  NOT EXISTS (SELECT 1
                           FROM   target.ExchangeRate AS b
                           WHERE  a.TIME_PERIOD = b.RateDate
                                  AND a.CURRENCY = b.CurrencyCode
                                  AND a.CURRENCY_DENOM = b.BaseCurrencyCode);
        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0
            ROLLBACK;
        THROW;
    END CATCH
END


--RateDate, CurrencyCode, BaseCurrencyCode