-- Stage and target layer for Sales.Customers
-- Target: Azure SQL Database wwimporters
-- Stage holds only the current load (truncated before each copy), target keeps the full dataset.
-- Stage: same columns and types as the source, no metadata columns
IF OBJECT_ID(N'stage.SalesCustomers', N'U') IS NULL
    BEGIN
        CREATE TABLE stage.SalesCustomers (
            CustomerID                 INT             NOT NULL,
            CustomerName               NVARCHAR (100)  NOT NULL,
            BillToCustomerID           INT             NOT NULL,
            CustomerCategoryID         INT             NOT NULL,
            BuyingGroupID              INT             NULL,
            PrimaryContactPersonID     INT             NOT NULL,
            AlternateContactPersonID   INT             NULL,
            DeliveryMethodID           INT             NOT NULL,
            DeliveryCityID             INT             NOT NULL,
            PostalCityID               INT             NOT NULL,
            CreditLimit                DECIMAL (18, 2) NULL,
            AccountOpenedDate          DATE            NOT NULL,
            StandardDiscountPercentage DECIMAL (18, 3) NOT NULL,
            IsStatementSent            BIT             NOT NULL,
            IsOnCreditHold             BIT             NOT NULL,
            PaymentDays                INT             NOT NULL,
            PhoneNumber                NVARCHAR (20)   NOT NULL,
            FaxNumber                  NVARCHAR (20)   NOT NULL,
            DeliveryRun                NVARCHAR (5)    NULL,
            RunPosition                NVARCHAR (5)    NULL,
            WebsiteURL                 NVARCHAR (256)  NOT NULL,
            DeliveryAddressLine1       NVARCHAR (60)   NOT NULL,
            DeliveryAddressLine2       NVARCHAR (60)   NULL,
            DeliveryPostalCode         NVARCHAR (10)   NOT NULL,
            DeliveryLocation           NVARCHAR (MAX)  NULL, -- geography in the source, kept as text
            PostalAddressLine1         NVARCHAR (60)   NOT NULL,
            PostalAddressLine2         NVARCHAR (60)   NULL,
            PostalPostalCode           NVARCHAR (10)   NOT NULL,
            LastEditedBy               INT             NOT NULL,
            ValidFrom                  DATETIME2 (7)   NOT NULL,
            ValidTo                    DATETIME2 (7)   NOT NULL,
            CONSTRAINT PK_SalesCustomers_Stage PRIMARY KEY (CustomerID)
        );
    END


GO
-- Target: same columns plus load metadata
IF OBJECT_ID(N'target.SalesCustomers', N'U') IS NULL
    BEGIN
        CREATE TABLE target.SalesCustomers (
            CustomerID                 INT             NOT NULL,
            CustomerName               NVARCHAR (100)  NOT NULL,
            BillToCustomerID           INT             NOT NULL,
            CustomerCategoryID         INT             NOT NULL,
            BuyingGroupID              INT             NULL,
            PrimaryContactPersonID     INT             NOT NULL,
            AlternateContactPersonID   INT             NULL,
            DeliveryMethodID           INT             NOT NULL,
            DeliveryCityID             INT             NOT NULL,
            PostalCityID               INT             NOT NULL,
            CreditLimit                DECIMAL (18, 2) NULL,
            AccountOpenedDate          DATE            NOT NULL,
            StandardDiscountPercentage DECIMAL (18, 3) NOT NULL,
            IsStatementSent            BIT             NOT NULL,
            IsOnCreditHold             BIT             NOT NULL,
            PaymentDays                INT             NOT NULL,
            PhoneNumber                NVARCHAR (20)   NOT NULL,
            FaxNumber                  NVARCHAR (20)   NOT NULL,
            DeliveryRun                NVARCHAR (5)    NULL,
            RunPosition                NVARCHAR (5)    NULL,
            WebsiteURL                 NVARCHAR (256)  NOT NULL,
            DeliveryAddressLine1       NVARCHAR (60)   NOT NULL,
            DeliveryAddressLine2       NVARCHAR (60)   NULL,
            DeliveryPostalCode         NVARCHAR (10)   NOT NULL,
            DeliveryLocation           NVARCHAR (MAX)  NULL,
            PostalAddressLine1         NVARCHAR (60)   NOT NULL,
            PostalAddressLine2         NVARCHAR (60)   NULL,
            PostalPostalCode           NVARCHAR (10)   NOT NULL,
            LastEditedBy               INT             NOT NULL,
            ValidFrom                  DATETIME2 (7)   NOT NULL,
            ValidTo                    DATETIME2 (7)   NOT NULL,
            InsertedAt                 DATETIME2 (7)   NOT NULL, -- set by the MERGE procedure
            UpdatedAt                  DATETIME2 (7)   NULL, -- set by the MERGE procedure on change
            CONSTRAINT PK_SalesCustomers_Target PRIMARY KEY (CustomerID)
        );
    END