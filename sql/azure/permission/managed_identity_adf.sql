-- Permissions for the Azure Data Factory managed identity
-- Target: Azure SQL Database wwimporters
-- Must be run by a Microsoft Entra account (e.g. the Entra admin of the server):
-- users FROM EXTERNAL PROVIDER cannot be created with a SQL login.
-- Database user for the managed identity of the data factory
IF DATABASE_PRINCIPAL_ID(N'adf-wwimporters-dev-gwc') IS NULL
    CREATE USER [adf-wwimporters-dev-gwc] FOR EXTERNAL PROVIDER;


GO
-- Read and write data in all schemas (control table, stage, target)
ALTER ROLE db_datareader ADD MEMBER [adf-wwimporters-dev-gwc];

ALTER ROLE db_datawriter ADD MEMBER [adf-wwimporters-dev-gwc];


GO
-- Run stored procedures (watermark, load procedures)
GRANT EXECUTE TO [adf-wwimporters-dev-gwc];


GO
-- TRUNCATE TABLE in the pre-copy script needs ALTER on the table;
-- granted on the stage schema only, so control and target stay protected
GRANT ALTER
    ON SCHEMA::stage TO [adf-wwimporters-dev-gwc];