USE wwimporters;


GO
CREATE OR ALTER PROCEDURE target.LoadSalesInvoiceLines
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    BEGIN TRY
        BEGIN TRANSACTION;
        UPDATE target.SalesInvoiceLines
        SET    InvoiceID      = b.InvoiceID,
               StockItemID    = b.StockItemID,
               Description    = b.Description,
               PackageTypeID  = b.PackageTypeID,
               Quantity       = b.Quantity,
               UnitPrice      = b.UnitPrice,
               TaxRate        = b.TaxRate,
               TaxAmount      = b.TaxAmount,
               LineProfit     = b.LineProfit,
               ExtendedPrice  = b.ExtendedPrice,
               LastEditedBy   = b.LastEditedBy,
               LastEditedWhen = b.LastEditedWhen,
               UpdatedAt      = SYSDATETIME()
        FROM   target.SalesInvoiceLines AS a
               INNER JOIN
               stage.SalesInvoiceLines AS b
               ON a.InvoiceLineID = b.InvoiceLineID
        WHERE  a.LastEditedWhen < b.LastEditedWhen;
        INSERT INTO target.SalesInvoiceLines (
            InvoiceLineID,
            InvoiceID,
            StockItemID,
            Description,
            PackageTypeID,
            Quantity,
            UnitPrice,
            TaxRate,
            TaxAmount,
            LineProfit,
            ExtendedPrice,
            LastEditedBy,
            LastEditedWhen,
            InsertedAt,
            UpdatedAt
        )
        SELECT InvoiceLineID,
               InvoiceID,
               StockItemID,
               Description,
               PackageTypeID,
               Quantity,
               UnitPrice,
               TaxRate,
               TaxAmount,
               LineProfit,
               ExtendedPrice,
               LastEditedBy,
               LastEditedWhen,
               SYSDATETIME() AS InsertedAt,
               SYSDATETIME() AS UpdatedAt
        FROM   stage.SalesInvoiceLines AS a
        WHERE  NOT EXISTS (SELECT 1
                           FROM   target.SalesInvoiceLines AS b
                           WHERE  a.InvoiceLineID = b.InvoiceLineID);
        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0
            ROLLBACK;
        THROW;
    END CATCH
END