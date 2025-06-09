IF OBJECT_ID('dbo.USP_InvoiceMaster_GetFiltered', 'P') IS NOT NULL
    DROP PROCEDURE dbo.USP_InvoiceMaster_GetFiltered;
GO

/*-----------------------------------------------------------------------------------------------------
    NAME               : USP_InvoiceMaster_GetFiltered
    DESCRIPTION        : Retrive Invoice details
    REMARKS            : 

    HISTORY
    Created By         : Pinkesh Patel
    Created On         : 27-May-2025
------------------------------------------------------------------------------------------------------*/
CREATE PROCEDURE USP_InvoiceMaster_GetFiltered
    @InvoiceFromDate            DATE           = NULL,
    @InvoiceToDate              DATE           = NULL,
    @BuyerName                  NVARCHAR(100)  = NULL,
    @BuyerGSTNumber             NVARCHAR(50)   = NULL,
    @PONumber                   NVARCHAR(50)   = NULL,
    @POFromDate                 DATE           = NULL,
    @POToDate                   DATE           = NULL,
    @IsActive                   BIT            = NULL
AS
BEGIN
    SET NOCOUNT ON;

    BEGIN TRY
            SELECT
                InvoiceID,
                InvoiceDate,
                BuyerName,
                BuyerGSTNumber,
                PurchaseOrderNumber AS PONumber,
                PurchaseOrderDate AS PODate,
                GrandTotal AS TotalAmount,
                IsActive
            FROM dbo.tblInvoicesMaster
            WHERE (@InvoiceFromDate IS NULL OR InvoiceDate >= @InvoiceFromDate)
                AND (@InvoiceToDate IS NULL OR InvoiceDate <= @InvoiceToDate)
                AND (@BuyerName IS NULL OR BuyerName LIKE '%' + @BuyerName + '%')
                AND (@BuyerGSTNumber IS NULL OR BuyerGSTNumber LIKE '%' + @BuyerGSTNumber + '%')
                AND (@PONumber IS NULL OR PurchaseOrderNumber LIKE '%' + @PONumber + '%')
                AND (@POFromDate IS NULL OR PurchaseOrderDate >= @POFromDate)
                AND (@POToDate IS NULL OR PurchaseOrderDate <= @POToDate)
                AND (@IsActive IS NULL OR IsActive = @IsActive)
            ORDER BY InvoiceDate DESC
    END TRY
    BEGIN CATCH
        DECLARE @Errormessage NVARCHAR(4000);
        DECLARE @Errorseverity INT;
        DECLARE @Errorstate INT;

        SELECT @Errormessage = 'Error detected while retrieving Buyer by ID' + CHAR(13)
                             + CHAR(13) + 'Error line: ' + ISNULL(CAST(ERROR_LINE() AS VARCHAR(10)), '')
                             + CHAR(13) + 'Error procedure: ' + ISNULL(ERROR_PROCEDURE(), '')
                             + CHAR(13) + 'Error no.: ' + CAST(ERROR_NUMBER() AS VARCHAR(10))
                             + CHAR(13) + 'Error message: ' + ERROR_MESSAGE(),
               @Errorseverity = ERROR_SEVERITY(),
               @Errorstate = ERROR_STATE();

        RAISERROR (@Errormessage, @Errorseverity, @Errorstate);
    END CATCH
END
GO