USE wwimporters;


GO
CREATE OR ALTER PROCEDURE Control.SetWatermark
@LoadTableID INT, @WatermarkValue DATETIME2 (7)
AS
BEGIN
    SET NOCOUNT ON;
    UPDATE control.LoadTable
    SET    WatermarkValue = @WatermarkValue
    WHERE  LoadTableID = @LoadTableID;
    IF @@ROWCOUNT <> 1
        THROW 50001, N'SetWatermark: LoadTableID not found.', 1;
END