USE wwimporters;


GO
CREATE OR ALTER PROCEDURE target.LoadSalesOrders
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    BEGIN TRY
        BEGIN TRANSACTION;
        UPDATE target.SalesOrders
        SET    CustomerID                  = b.CustomerID,
               SalespersonPersonID         = b.SalespersonPersonID,
               PickedByPersonID            = b.PickedByPersonID,
               ContactPersonID             = b.ContactPersonID,
               BackorderOrderID            = b.BackorderOrderID,
               OrderDate                   = b.OrderDate,
               ExpectedDeliveryDate        = b.ExpectedDeliveryDate,
               CustomerPurchaseOrderNumber = b.CustomerPurchaseOrderNumber,
               IsUndersupplyBackordered    = b.IsUndersupplyBackordered,
               Comments                    = b.Comments,
               DeliveryInstructions        = b.DeliveryInstructions,
               InternalComments            = b.InternalComments,
               PickingCompletedWhen        = b.PickingCompletedWhen,
               LastEditedBy                = b.LastEditedBy,
               LastEditedWhen              = b.LastEditedWhen,
               UpdatedAt                   = SYSDATETIME()
        FROM   target.SalesOrders AS a
               INNER JOIN
               stage.SalesOrders AS b
               ON a.OrderID = b.OrderID
        WHERE  a.LastEditedWhen < b.LastEditedWhen;
        INSERT INTO target.SalesOrders (
            OrderID,
            CustomerID,
            SalespersonPersonID,
            PickedByPersonID,
            ContactPersonID,
            BackorderOrderID,
            OrderDate,
            ExpectedDeliveryDate,
            CustomerPurchaseOrderNumber,
            IsUndersupplyBackordered,
            Comments,
            DeliveryInstructions,
            InternalComments,
            PickingCompletedWhen,
            LastEditedBy,
            LastEditedWhen,
            InsertedAt,
            UpdatedAt
        )
        SELECT OrderID,
               CustomerID,
               SalespersonPersonID,
               PickedByPersonID,
               ContactPersonID,
               BackorderOrderID,
               OrderDate,
               ExpectedDeliveryDate,
               CustomerPurchaseOrderNumber,
               IsUndersupplyBackordered,
               Comments,
               DeliveryInstructions,
               InternalComments,
               PickingCompletedWhen,
               LastEditedBy,
               LastEditedWhen,
               SYSDATETIME() AS InsertedAt,
               SYSDATETIME() AS UpdatedAt
        FROM   stage.SalesOrders AS a
        WHERE  NOT EXISTS (SELECT 1
                           FROM   target.SalesOrders AS b
                           WHERE  a.OrderID = b.OrderID);
        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0
            ROLLBACK;
        THROW;
    END CATCH
END