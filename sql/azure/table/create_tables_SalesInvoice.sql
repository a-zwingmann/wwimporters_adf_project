---------------------------------------------------------------------------
-- Sales.Invoices
-- ConfirmedDeliveryTime and ConfirmedReceivedBy are computed columns in the
-- source (derived from ReturnedDeliveryData). They arrive as plain values in
-- the CSV and are stored as regular columns here.
---------------------------------------------------------------------------
IF OBJECT_ID(N'stage.SalesInvoices', N'U') IS NULL
    BEGIN
        CREATE TABLE stage.SalesInvoices (
            InvoiceID                   INT             NOT NULL,
            CustomerID                  INT             NOT NULL,
            BillToCustomerID            INT             NOT NULL,
            OrderID                     INT             NULL,
            DeliveryMethodID            INT             NOT NULL,
            ContactPersonID             INT             NOT NULL,
            AccountsPersonID            INT             NOT NULL,
            SalespersonPersonID         INT             NOT NULL,
            PackedByPersonID            INT             NOT NULL,
            InvoiceDate                 DATE            NOT NULL,
            CustomerPurchaseOrderNumber NVARCHAR (20)   NULL,
            IsCreditNote                BIT             NOT NULL,
            CreditNoteReason            NVARCHAR (MAX)  NULL,
            Comments                    NVARCHAR (MAX)  NULL,
            DeliveryInstructions        NVARCHAR (MAX)  NULL,
            InternalComments            NVARCHAR (MAX)  NULL,
            TotalDryItems               INT             NOT NULL,
            TotalChillerItems           INT             NOT NULL,
            DeliveryRun                 NVARCHAR (5)    NULL,
            RunPosition                 NVARCHAR (5)    NULL,
            ReturnedDeliveryData        NVARCHAR (MAX)  NULL,
            ConfirmedDeliveryTime       DATETIME2 (7)   NULL,
            ConfirmedReceivedBy         NVARCHAR (4000) NULL,
            LastEditedBy                INT             NOT NULL,
            LastEditedWhen              DATETIME2 (7)   NOT NULL,
            CONSTRAINT PK_SalesInvoices_Stage PRIMARY KEY (InvoiceID)
        );
    END


GO
IF OBJECT_ID(N'target.SalesInvoices', N'U') IS NULL
    BEGIN
        CREATE TABLE target.SalesInvoices (
            InvoiceID                   INT             NOT NULL,
            CustomerID                  INT             NOT NULL,
            BillToCustomerID            INT             NOT NULL,
            OrderID                     INT             NULL,
            DeliveryMethodID            INT             NOT NULL,
            ContactPersonID             INT             NOT NULL,
            AccountsPersonID            INT             NOT NULL,
            SalespersonPersonID         INT             NOT NULL,
            PackedByPersonID            INT             NOT NULL,
            InvoiceDate                 DATE            NOT NULL,
            CustomerPurchaseOrderNumber NVARCHAR (20)   NULL,
            IsCreditNote                BIT             NOT NULL,
            CreditNoteReason            NVARCHAR (MAX)  NULL,
            Comments                    NVARCHAR (MAX)  NULL,
            DeliveryInstructions        NVARCHAR (MAX)  NULL,
            InternalComments            NVARCHAR (MAX)  NULL,
            TotalDryItems               INT             NOT NULL,
            TotalChillerItems           INT             NOT NULL,
            DeliveryRun                 NVARCHAR (5)    NULL,
            RunPosition                 NVARCHAR (5)    NULL,
            ReturnedDeliveryData        NVARCHAR (MAX)  NULL,
            ConfirmedDeliveryTime       DATETIME2 (7)   NULL,
            ConfirmedReceivedBy         NVARCHAR (4000) NULL,
            LastEditedBy                INT             NOT NULL,
            LastEditedWhen              DATETIME2 (7)   NOT NULL,
            InsertedAt                  DATETIME2 (7)   NOT NULL,
            UpdatedAt                   DATETIME2 (7)   NULL,
            CONSTRAINT PK_SalesInvoices_Target PRIMARY KEY (InvoiceID)
        );
    END


GO
---------------------------------------------------------------------------
-- Sales.InvoiceLines
---------------------------------------------------------------------------
IF OBJECT_ID(N'stage.SalesInvoiceLines', N'U') IS NULL
    BEGIN
        CREATE TABLE stage.SalesInvoiceLines (
            InvoiceLineID  INT             NOT NULL,
            InvoiceID      INT             NOT NULL,
            StockItemID    INT             NOT NULL,
            Description    NVARCHAR (100)  NOT NULL,
            PackageTypeID  INT             NOT NULL,
            Quantity       INT             NOT NULL,
            UnitPrice      DECIMAL (18, 2) NULL,
            TaxRate        DECIMAL (18, 3) NOT NULL,
            TaxAmount      DECIMAL (18, 2) NOT NULL,
            LineProfit     DECIMAL (18, 2) NOT NULL,
            ExtendedPrice  DECIMAL (18, 2) NOT NULL,
            LastEditedBy   INT             NOT NULL,
            LastEditedWhen DATETIME2 (7)   NOT NULL,
            CONSTRAINT PK_SalesInvoiceLines_Stage PRIMARY KEY (InvoiceLineID)
        );
    END


GO
IF OBJECT_ID(N'target.SalesInvoiceLines', N'U') IS NULL
    BEGIN
        CREATE TABLE target.SalesInvoiceLines (
            InvoiceLineID  INT             NOT NULL,
            InvoiceID      INT             NOT NULL,
            StockItemID    INT             NOT NULL,
            Description    NVARCHAR (100)  NOT NULL,
            PackageTypeID  INT             NOT NULL,
            Quantity       INT             NOT NULL,
            UnitPrice      DECIMAL (18, 2) NULL,
            TaxRate        DECIMAL (18, 3) NOT NULL,
            TaxAmount      DECIMAL (18, 2) NOT NULL,
            LineProfit     DECIMAL (18, 2) NOT NULL,
            ExtendedPrice  DECIMAL (18, 2) NOT NULL,
            LastEditedBy   INT             NOT NULL,
            LastEditedWhen DATETIME2 (7)   NOT NULL,
            InsertedAt     DATETIME2 (7)   NOT NULL,
            UpdatedAt      DATETIME2 (7)   NULL,
            CONSTRAINT PK_SalesInvoiceLines_Target PRIMARY KEY (InvoiceLineID)
        );
    END