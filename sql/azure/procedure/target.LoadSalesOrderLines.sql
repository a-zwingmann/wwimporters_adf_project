USE wwimporters;


GO
CREATE OR ALTER PROCEDURE target.LoadSalesOrderLines
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    BEGIN TRY
        BEGIN TRANSACTION;
        UPDATE target.SalesOrderLines
        SET    OrderID              = b.OrderID,
               StockItemID          = b.StockItemID,
               Description          = b.Description,
               PackageTypeID        = b.PackageTypeID,
               Quantity             = b.Quantity,
               UnitPrice            = b.UnitPrice,
               TaxRate              = b.TaxRate,
               PickedQuantity       = b.PickedQuantity,
               PickingCompletedWhen = b.PickingCompletedWhen,
               LastEditedBy         = b.LastEditedBy,
               LastEditedWhen       = b.LastEditedWhen,
               UpdatedAt            = SYSDATETIME()
        FROM   target.SalesOrderLines AS a
               INNER JOIN
               stage.SalesOrderLines AS b
               ON a.OrderLineID = b.OrderLineID
        WHERE  a.LastEditedWhen < b.LastEditedWhen;
        INSERT INTO target.SalesOrderLines (
            OrderLineID,
            OrderID,
            StockItemID,
            Description,
            PackageTypeID,
            Quantity,
            UnitPrice,
            TaxRate,
            PickedQuantity,
            PickingCompletedWhen,
            LastEditedBy,
            LastEditedWhen,
            InsertedAt,
            UpdatedAt
        )
        SELECT OrderLineID,
               OrderID,
               StockItemID,
               Description,
               PackageTypeID,
               Quantity,
               UnitPrice,
               TaxRate,
               PickedQuantity,
               PickingCompletedWhen,
               LastEditedBy,
               LastEditedWhen,
               SYSDATETIME() AS InsertedAt,
               SYSDATETIME() AS UpdatedAt
        FROM   stage.SalesOrderLines AS a
        WHERE  NOT EXISTS (SELECT 1
                           FROM   target.SalesOrderLines AS b
                           WHERE  a.OrderLineID = b.OrderLineID);
        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0
            ROLLBACK;
        THROW;
    END CATCH
END