USE wwimporters;


GO
CREATE OR ALTER PROCEDURE target.LoadSalesCustomers
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    BEGIN TRY
        BEGIN TRANSACTION;
        UPDATE target.SalesCustomers
        SET    CustomerName               = b.CustomerName,
               BillToCustomerID           = b.BillToCustomerID,
               CustomerCategoryID         = b.CustomerCategoryID,
               BuyingGroupID              = b.BuyingGroupID,
               PrimaryContactPersonID     = b.PrimaryContactPersonID,
               AlternateContactPersonID   = b.AlternateContactPersonID,
               DeliveryMethodID           = b.DeliveryMethodID,
               DeliveryCityID             = b.DeliveryCityID,
               PostalCityID               = b.PostalCityID,
               CreditLimit                = b.CreditLimit,
               AccountOpenedDate          = b.AccountOpenedDate,
               StandardDiscountPercentage = b.StandardDiscountPercentage,
               IsStatementSent            = b.IsStatementSent,
               IsOnCreditHold             = b.IsOnCreditHold,
               PaymentDays                = b.PaymentDays,
               PhoneNumber                = b.PhoneNumber,
               FaxNumber                  = b.FaxNumber,
               DeliveryRun                = b.DeliveryRun,
               RunPosition                = b.RunPosition,
               WebsiteURL                 = b.WebsiteURL,
               DeliveryAddressLine1       = b.DeliveryAddressLine1,
               DeliveryAddressLine2       = b.DeliveryAddressLine2,
               DeliveryPostalCode         = b.DeliveryPostalCode,
               DeliveryLocation           = b.DeliveryLocation,
               PostalAddressLine1         = b.PostalAddressLine1,
               PostalAddressLine2         = b.PostalAddressLine2,
               PostalPostalCode           = b.PostalPostalCode,
               LastEditedBy               = b.LastEditedBy,
               ValidFrom                  = b.ValidFrom,
               ValidTo                    = b.ValidTo,
               UpdatedAt                  = SYSDATETIME()
        FROM   target.SalesCustomers AS a
               INNER JOIN
               stage.SalesCustomers AS b
               ON a.CustomerID = b.CustomerID
        WHERE  a.ValidFrom < b.ValidFrom;
        INSERT INTO target.SalesCustomers (
            CustomerID,
            CustomerName,
            BillToCustomerID,
            CustomerCategoryID,
            BuyingGroupID,
            PrimaryContactPersonID,
            AlternateContactPersonID,
            DeliveryMethodID,
            DeliveryCityID,
            PostalCityID,
            CreditLimit,
            AccountOpenedDate,
            StandardDiscountPercentage,
            IsStatementSent,
            IsOnCreditHold,
            PaymentDays,
            PhoneNumber,
            FaxNumber,
            DeliveryRun,
            RunPosition,
            WebsiteURL,
            DeliveryAddressLine1,
            DeliveryAddressLine2,
            DeliveryPostalCode,
            DeliveryLocation,
            PostalAddressLine1,
            PostalAddressLine2,
            PostalPostalCode,
            LastEditedBy,
            ValidFrom,
            ValidTo,
            InsertedAt,
            UpdatedAt
        )
        SELECT CustomerID,
               CustomerName,
               BillToCustomerID,
               CustomerCategoryID,
               BuyingGroupID,
               PrimaryContactPersonID,
               AlternateContactPersonID,
               DeliveryMethodID,
               DeliveryCityID,
               PostalCityID,
               CreditLimit,
               AccountOpenedDate,
               StandardDiscountPercentage,
               IsStatementSent,
               IsOnCreditHold,
               PaymentDays,
               PhoneNumber,
               FaxNumber,
               DeliveryRun,
               RunPosition,
               WebsiteURL,
               DeliveryAddressLine1,
               DeliveryAddressLine2,
               DeliveryPostalCode,
               DeliveryLocation,
               PostalAddressLine1,
               PostalAddressLine2,
               PostalPostalCode,
               LastEditedBy,
               ValidFrom,
               ValidTo,
               SYSDATETIME() AS InsertedAt,
               SYSDATETIME() AS UpdatedAt
        FROM   stage.SalesCustomers AS a
        WHERE  NOT EXISTS (SELECT 1
                           FROM   target.SalesCustomers AS b
                           WHERE  a.CustomerID = b.CustomerID);
        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0
            ROLLBACK;
        THROW;
    END CATCH
END