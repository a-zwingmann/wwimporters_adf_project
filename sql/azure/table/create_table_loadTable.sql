IF OBJECT_ID(N'control.LoadTable', N'U') IS NULL
    BEGIN
        CREATE TABLE control.LoadTable (
            LoadTableID         INT          IDENTITY (1, 1) NOT NULL,
            SourceSchemaName    sysname      NOT NULL,
            SourceTableName     sysname      NOT NULL,
            LoadType            VARCHAR (20) NOT NULL,
            WatermarkColumnName sysname      NULL,
            IsActive            BIT          NOT NULL,
            CONSTRAINT PK_LoadTable PRIMARY KEY (LoadTableID),
            CONSTRAINT UQ_LoadTable_Source UNIQUE (SourceSchemaName, SourceTableName),
            CONSTRAINT CK_LoadTable_LoadType CHECK (LoadType IN ('full', 'incremental')),
            CONSTRAINT CK_LoadTable_WatermarkColumn CHECK ((LoadType = 'full'
                                                            AND WatermarkColumnName IS NULL)
                                                           OR (LoadType = 'incremental'
                                                               AND WatermarkColumnName IS NOT NULL))
        );
    END