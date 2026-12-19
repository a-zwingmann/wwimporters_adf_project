IF COL_LENGTH(N'control.LoadTable', N'WatermarkValue') IS NULL
    ALTER TABLE control.LoadTable
        ADD WatermarkValue DATETIME2 (7) NULL;