-- Stage and target layer for ECB exchange rates
-- Target: Azure SQL Database wwimporters
-- Requires the schemas stage and target.
-- Stage: column names match the CSV header of the ECB API with detail=dataonly
IF OBJECT_ID(N'stage.EcbExchangeRates', N'U') IS NULL
    BEGIN
        CREATE TABLE stage.EcbExchangeRates (
            [KEY]          NVARCHAR (50)   NOT NULL, -- series key, e.g. EXR.D.USD.EUR.SP00.A
            FREQ           NVARCHAR (1)    NOT NULL, -- D = daily
            CURRENCY       NVARCHAR (3)    NOT NULL, -- USD
            CURRENCY_DENOM NVARCHAR (3)    NOT NULL, -- EUR
            EXR_TYPE       NVARCHAR (10)   NOT NULL, -- SP00 = reference rate
            EXR_SUFFIX     NVARCHAR (1)    NOT NULL, -- A = average or standardised measure
            TIME_PERIOD    DATE            NOT NULL,
            OBS_VALUE      DECIMAL (18, 6) NULL, -- units of CURRENCY per 1 CURRENCY_DENOM
            CONSTRAINT PK_EcbExchangeRates_Stage PRIMARY KEY (TIME_PERIOD, CURRENCY, CURRENCY_DENOM)
        );
    END


GO
-- Target: generic exchange rate table, open for more currencies later
IF OBJECT_ID(N'target.ExchangeRate', N'U') IS NULL
    BEGIN
        CREATE TABLE target.ExchangeRate (
            RateDate         DATE            NOT NULL,
            CurrencyCode     CHAR (3)        NOT NULL, -- quoted currency, e.g. USD
            BaseCurrencyCode CHAR (3)        NOT NULL, -- base currency, e.g. EUR
            Rate             DECIMAL (18, 6) NOT NULL, -- units of CurrencyCode per 1 BaseCurrencyCode
            InsertedAt       DATETIME2 (7)   NOT NULL, -- set by the load procedure
            UpdatedAt        DATETIME2 (7)   NULL, -- set by the load procedure on change
            CONSTRAINT PK_ExchangeRate_Target PRIMARY KEY (RateDate, CurrencyCode, BaseCurrencyCode)
        );
    END