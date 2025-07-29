IF OBJECT_ID('dbo.USP_Purchase_PageLoad', 'P') IS NOT NULL
    DROP PROCEDURE dbo.USP_Purchase_PageLoad;
GO

/*-----------------------------------------------------------------------------------------------------
    NAME               : USP_Purchase_PageLoad
    DESCRIPTION        : Purchase Page load - dropdown bindings for Supplier, Transport, Unit,
                         Transport Handler by UsageType, and Payment Status list.
    REMARKS            : All SELECTs use WITH (NOLOCK). Result sets are:
                            1. Supplier
                            2. Transport
                            3. TransportReceivedByID (UsageType = 1)
                            4. TransportPaymentByID (UsageType = 2)
                            5. PaymentMadeByID (UsageType = 3)
                            6. Payment Status List

    HISTORY
    Created By         : Pinkesh Patel
    Created On         : 08-July-2025
    Updated On         : 16-July-2025
------------------------------------------------------------------------------------------------------*/
CREATE PROCEDURE USP_Purchase_PageLoad
AS
BEGIN
    SET NOCOUNT ON;

    BEGIN TRY
        -- 1. Supplier List
        SELECT SupplierID AS Id, SupplierName AS Name
        FROM tblSupplier WITH (NOLOCK)
        WHERE IsActive = 1
        ORDER BY SupplierName;

        -- 2. Transport List
        SELECT TransportID AS Id, TransportName AS Name
        FROM tblTransport WITH (NOLOCK)
        WHERE IsActive = 1
        ORDER BY DisplayOrder;

        -- 3. TransportReceivedByID (UsageType = 1)
        SELECT Id , Name
        FROM tblTransportHandlerList WITH (NOLOCK)
        WHERE IsActive = 1 AND UsageType = 1
        ORDER BY Name;

        -- 4. TransportPaymentByID (UsageType = 2)
        SELECT Id , Name
        FROM tblTransportHandlerList WITH (NOLOCK)
        WHERE IsActive = 1 AND UsageType = 2
        ORDER BY Name;

        -- 5. PaymentMadeByID (UsageType = 3)
        SELECT Id , Name
        FROM tblTransportHandlerList WITH (NOLOCK)
        WHERE IsActive = 1 AND UsageType = 3
        ORDER BY Name;

        -- 6. Payment Status List
        SELECT Id , Name
        FROM tblPaymentStatusList WITH (NOLOCK)
        WHERE IsActive = 1
        ORDER BY DisplayOrder;

    END TRY
    BEGIN CATCH
        -- In case of error, return basic error message
        SELECT 
            ERROR_NUMBER() AS ErrorNumber,
            ERROR_MESSAGE() AS ErrorMessage,
            ERROR_PROCEDURE() AS ErrorProcedure,
            ERROR_LINE() AS ErrorLine;
    END CATCH
END
GO
