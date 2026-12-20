-- Stage and target layer for Sales.Orders, Sales.OrderLines, Sales.Invoices, Sales.InvoiceLines
-- Target: Azure SQL Database wwimporters
-- Requires the schemas stage and target (see create_stage_target_customers.sql).
-- Stage holds only the current load (truncated before each copy), target keeps the full dataset.
---------------------------------------------------------------------------
-- Sales.Orders
---------------------------------------------------------------------------
IF OBJECT_ID(N'stage.SalesOrders', N'U') IS NULL
    BEGIN
        CREATE TABLE stage.SalesOrders (
            OrderID                     INT            NOT NULL,
            CustomerID                  INT            NOT NULL,
            SalespersonPersonID         INT            NOT NULL,
            PickedByPersonID            INT            NULL,
            ContactPersonID             INT            NOT NULL,
            BackorderOrderID            INT            NULL,
            OrderDate                   DATE           NOT NULL,
            ExpectedDeliveryDate        DATE           NOT NULL,
            CustomerPurchaseOrderNumber NVARCHAR (20)  NULL,
            IsUndersupplyBackordered    BIT            NOT NULL,
            Comments                    NVARCHAR (MAX) NULL,
            DeliveryInstructions        NVARCHAR (MAX) NULL,
            InternalComments            NVARCHAR (MAX) NULL,
            PickingCompletedWhen        DATETIME2 (7)  NULL,
            LastEditedBy                INT            NOT NULL,
            LastEditedWhen              DATETIME2 (7)  NOT NULL,
            CONSTRAINT PK_SalesOrders_Stage PRIMARY KEY (OrderID)
        );
    END


GO
IF OBJECT_ID(N'target.SalesOrders', N'U') IS NULL
    BEGIN
        CREATE TABLE target.SalesOrders (
            OrderID                     INT            NOT NULL,
            CustomerID                  INT            NOT NULL,
            SalespersonPersonID         INT            NOT NULL,
            PickedByPersonID            INT            NULL,
            ContactPersonID             INT            NOT NULL,
            BackorderOrderID            INT            NULL,
            OrderDate                   DATE           NOT NULL,
            ExpectedDeliveryDate        DATE           NOT NULL,
            CustomerPurchaseOrderNumber NVARCHAR (20)  NULL,
            IsUndersupplyBackordered    BIT            NOT NULL,
            Comments                    NVARCHAR (MAX) NULL,
            DeliveryInstructions        NVARCHAR (MAX) NULL,
            InternalComments            NVARCHAR (MAX) NULL,
            PickingCompletedWhen        DATETIME2 (7)  NULL,
            LastEditedBy                INT            NOT NULL,
            LastEditedWhen              DATETIME2 (7)  NOT NULL,
            InsertedAt                  DATETIME2 (7)  NOT NULL, -- set by the MERGE procedure
            UpdatedAt                   DATETIME2 (7)  NULL, -- set by the MERGE procedure on change
            CONSTRAINT PK_SalesOrders_Target PRIMARY KEY (OrderID)
        );
    END


GO
---------------------------------------------------------------------------
-- Sales.OrderLines
---------------------------------------------------------------------------
IF OBJECT_ID(N'stage.SalesOrderLines', N'U') IS NULL
    BEGIN
        CREATE TABLE stage.SalesOrderLines (
            OrderLineID          INT             NOT NULL,
            OrderID              INT             NOT NULL,
            StockItemID          INT             NOT NULL,
            Description          NVARCHAR (100)  NOT NULL,
            PackageTypeID        INT             NOT NULL,
            Quantity             INT             NOT NULL,
            UnitPrice            DECIMAL (18, 2) NULL,
            TaxRate              DECIMAL (18, 3) NOT NULL,
            PickedQuantity       INT             NOT NULL,
            PickingCompletedWhen DATETIME2 (7)   NULL,
            LastEditedBy         INT             NOT NULL,
            LastEditedWhen       DATETIME2 (7)   NOT NULL,
            CONSTRAINT PK_SalesOrderLines_Stage PRIMARY KEY (OrderLineID)
        );
    END


GO
IF OBJECT_ID(N'target.SalesOrderLines', N'U') IS NULL
    BEGIN
        CREATE TABLE target.SalesOrderLines (
            OrderLineID          INT             NOT NULL,
            OrderID              INT             NOT NULL,
            StockItemID          INT             NOT NULL,
            Description          NVARCHAR (100)  NOT NULL,
            PackageTypeID        INT             NOT NULL,
            Quantity             INT             NOT NULL,
            UnitPrice            DECIMAL (18, 2) NULL,
            TaxRate              DECIMAL (18, 3) NOT NULL,
            PickedQuantity       INT             NOT NULL,
            PickingCompletedWhen DATETIME2 (7)   NULL,
            LastEditedBy         INT             NOT NULL,
            LastEditedWhen       DATETIME2 (7)   NOT NULL,
            InsertedAt           DATETIME2 (7)   NOT NULL,
            UpdatedAt            DATETIME2 (7)   NULL,
            CONSTRAINT PK_SalesOrderLines_Target PRIMARY KEY (OrderLineID)
        );
    END