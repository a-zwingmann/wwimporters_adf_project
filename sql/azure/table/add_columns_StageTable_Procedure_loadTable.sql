IF COL_LENGTH(N'control.LoadTable', N'StageTableName') IS NULL
    ALTER TABLE control.LoadTable
        ADD StageTableName VARCHAR (250) NULL;

IF COL_LENGTH(N'control.LoadTable', N'LoadProcedureName') IS NULL
    ALTER TABLE control.LoadTable
        ADD LoadProcedureName VARCHAR (250) NULL;