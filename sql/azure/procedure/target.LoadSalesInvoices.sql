USE wwimporters;


GO
CREATE OR ALTER PROCEDURE target.LoadSalesInvoices
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    BEGIN TRY
        BEGIN TRANSACTION;
        UPDATE target.SalesInvoices
        SET    CustomerID                  = b.CustomerID,
               BillToCustomerID            = b.BillToCustomerID,
               OrderID                     = b.OrderID,
               DeliveryMethodID            = b.DeliveryMethodID,
               ContactPersonID             = b.ContactPersonID,
               AccountsPersonID            = b.AccountsPersonID,
               SalespersonPersonID         = b.SalespersonPersonID,
               PackedByPersonID            = b.PackedByPersonID,
               InvoiceDate                 = b.InvoiceDate,
               CustomerPurchaseOrderNumber = b.CustomerPurchaseOrderNumber,
               IsCreditNote                = b.IsCreditNote,
               CreditNoteReason            = b.CreditNoteReason,
               Comments                    = b.Comments,
               DeliveryInstructions        = b.DeliveryInstructions,
               InternalComments            = b.InternalComments,
               TotalDryItems               = b.TotalDryItems,
               TotalChillerItems           = b.TotalChillerItems,
               DeliveryRun                 = b.DeliveryRun,
               RunPosition                 = b.RunPosition,
               ReturnedDeliveryData        = b.ReturnedDeliveryData,
               ConfirmedDeliveryTime       = b.ConfirmedDeliveryTime,
               ConfirmedReceivedBy         = b.ConfirmedReceivedBy,
               LastEditedBy                = b.LastEditedBy,
               LastEditedWhen              = b.LastEditedWhen,
               UpdatedAt                   = SYSDATETIME()
        FROM   target.SalesInvoices AS a
               INNER JOIN
               stage.SalesInvoices AS b
               ON a.InvoiceID = b.InvoiceID
        WHERE  a.LastEditedWhen < b.LastEditedWhen;
        INSERT INTO target.SalesInvoices (
            InvoiceID,
            CustomerID,
            BillToCustomerID,
            OrderID,
            DeliveryMethodID,
            ContactPersonID,
            AccountsPersonID,
            SalespersonPersonID,
            PackedByPersonID,
            InvoiceDate,
            CustomerPurchaseOrderNumber,
            IsCreditNote,
            CreditNoteReason,
            Comments,
            DeliveryInstructions,
            InternalComments,
            TotalDryItems,
            TotalChillerItems,
            DeliveryRun,
            RunPosition,
            ReturnedDeliveryData,
            ConfirmedDeliveryTime,
            ConfirmedReceivedBy,
            LastEditedBy,
            LastEditedWhen,
            InsertedAt,
            UpdatedAt
        )
        SELECT InvoiceID,
               CustomerID,
               BillToCustomerID,
               OrderID,
               DeliveryMethodID,
               ContactPersonID,
               AccountsPersonID,
               SalespersonPersonID,
               PackedByPersonID,
               InvoiceDate,
               CustomerPurchaseOrderNumber,
               IsCreditNote,
               CreditNoteReason,
               Comments,
               DeliveryInstructions,
               InternalComments,
               TotalDryItems,
               TotalChillerItems,
               DeliveryRun,
               RunPosition,
               ReturnedDeliveryData,
               ConfirmedDeliveryTime,
               ConfirmedReceivedBy,
               LastEditedBy,
               LastEditedWhen,
               SYSDATETIME() AS InsertedAt,
               SYSDATETIME() AS UpdatedAt
        FROM   stage.SalesInvoices AS a
        WHERE  NOT EXISTS (SELECT 1
                           FROM   target.SalesInvoices AS b
                           WHERE  a.InvoiceID = b.InvoiceID);
        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0
            ROLLBACK;
        THROW;
    END CATCH
END