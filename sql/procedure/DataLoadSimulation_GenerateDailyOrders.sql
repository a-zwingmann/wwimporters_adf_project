-- Daily order simulation for WideWorldImporters
-- Replaces DataLoadSimulation.PopulateDataToCurrentDate for daily deltas.
-- Only inserts and updates rows: no changes to table structures, temporal settings or row level security.
-- Runs in one transaction: either everything is written or nothing.

USE WideWorldImporters;
GO

IF SCHEMA_ID(N'Simulation') IS NULL
    EXEC (N'CREATE SCHEMA Simulation AUTHORIZATION dbo;');
GO

CREATE OR ALTER PROCEDURE DataLoadSimulation.GenerateDailyOrders
    @NewOrderCount     int = 20,
    @UpdatedOrderCount int = 5 
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    DECLARE @RunTime   datetime2(7) = SYSDATETIME();
    DECLARE @OrderDate date         = CAST(@RunTime AS date);
    DECLARE @NewOrders TABLE (OrderID int NOT NULL PRIMARY KEY);

    BEGIN TRY
        BEGIN TRANSACTION;

        INSERT INTO Sales.Orders
            (CustomerID, SalespersonPersonID, ContactPersonID, OrderDate, ExpectedDeliveryDate,
             IsUndersupplyBackordered, LastEditedBy, LastEditedWhen)
        OUTPUT inserted.OrderID INTO @NewOrders (OrderID)
        SELECT TOP (@NewOrderCount)
            customer.CustomerID,
            salesperson.PersonID,
            customer.PrimaryContactPersonID,
            @OrderDate,
            DATEADD(day, 1, @OrderDate),
            1,
            salesperson.PersonID,
            @RunTime
        FROM Sales.Customers AS customer
        CROSS APPLY (
            SELECT TOP (1) person.PersonID
            FROM Application.People AS person
            WHERE person.IsSalesperson = 1
            ORDER BY CHECKSUM(NEWID(), customer.CustomerID)
        ) AS salesperson
        ORDER BY NEWID();

        INSERT INTO Sales.OrderLines
            (OrderID, StockItemID, Description, PackageTypeID, Quantity, UnitPrice, TaxRate,
             PickedQuantity, LastEditedBy, LastEditedWhen)
        SELECT
            new_order.OrderID,
            stock_item.StockItemID,
            stock_item.StockItemName,
            stock_item.UnitPackageID,
            1 + ABS(CHECKSUM(NEWID())) % 10,
            stock_item.UnitPrice,
            stock_item.TaxRate,
            0,
            sales_order.LastEditedBy,
            @RunTime
        FROM @NewOrders AS new_order
        JOIN Sales.Orders AS sales_order
            ON sales_order.OrderID = new_order.OrderID
        CROSS APPLY (
            SELECT TOP (1 + ABS(CHECKSUM(NEWID(), new_order.OrderID)) % 3)
                item.StockItemID, item.StockItemName, item.UnitPackageID, item.UnitPrice, item.TaxRate
            FROM Warehouse.StockItems AS item
            ORDER BY CHECKSUM(NEWID(), new_order.OrderID, item.StockItemID)
        ) AS stock_item;

        WITH orders_to_update AS (
            SELECT TOP (@UpdatedOrderCount) sales_order.*
            FROM Sales.Orders AS sales_order
            WHERE sales_order.OrderDate >= DATEADD(day, -30, @OrderDate)
              AND sales_order.OrderDate <  @OrderDate
            ORDER BY NEWID()
        )
        UPDATE orders_to_update
        SET InternalComments = N'Changed by simulation run ' + CONVERT(nvarchar(30), @RunTime, 126),
            LastEditedWhen   = @RunTime;

        COMMIT TRANSACTION;

        PRINT CONCAT(N'Simulation run ', CONVERT(nvarchar(30), @RunTime, 126),
                     N': ', (SELECT COUNT(*) FROM @NewOrders), N' new orders, ',
                     @UpdatedOrderCount, N' orders changed (at most).');
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0
            ROLLBACK TRANSACTION;
        THROW;
    END CATCH;
END;
GO