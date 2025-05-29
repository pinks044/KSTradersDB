IF OBJECT_ID('dbo.USP_InsertOrUpdateInvoice', 'P') IS NOT NULL
    DROP PROCEDURE dbo.USP_InsertOrUpdateInvoice;
GO

/*-----------------------------------------------------------------------------------------------------
    NAME               : USP_InsertOrUpdateInvoice
    DESCRIPTION        : Inserts or updates invoice master and details using XML input.
    REMARKS            : Handles both insert and update modes based on @InvoiceId input.
    
    HISTORY
    Created By         : Pinkesh Patel
    Created On         : 29-May-2025
------------------------------------------------------------------------------------------------------*/
CREATE PROCEDURE dbo.USP_InsertOrUpdateInvoice
    @InvoiceId              INT OUTPUT,
    @InvoiceDate            DATE,
    @BuyerId                INT,
    @BuyerName              NVARCHAR(1000),
    @BuyerFullAddress       NVARCHAR(MAX),
    @BuyerMobileNumber      NVARCHAR(20),
    @BuyerGSTNumber         NVARCHAR(50),
    @PurchaseOrderNumber    NVARCHAR(50),
    @PurchaseOrderDate      DATE,
    @FreightCharges         DECIMAL(18, 2),
    @SquareOffAmount        DECIMAL(18, 2),
    @CGSTPercent            DECIMAL(5, 2),
    @SGSTPercent            DECIMAL(5, 2),
    @IGSTPercent            DECIMAL(5, 2),
    @InvoiceDetailsXML      XML,
    @CreatedBy              INT
AS
BEGIN
    SET NOCOUNT ON;

    BEGIN TRY
        BEGIN TRAN;

        IF ISNULL(@InvoiceId, 0) = 0
        BEGIN
            INSERT INTO dbo.tblInvoicesMaster 
            (
                InvoiceDate,
                BuyerId,
                BuyerName,
                BuyerFullAddress,
                BuyerMobileNumber,
                BuyerGSTNumber,
                PurchaseOrderNumber,
                PurchaseOrderDate,
                FreightCharges,
                SquareOffAmount,
                CGSTPercent,
                SGSTPercent,
                IGSTPercent,
                IsActive,
                CreatedBy,
                CreatedOn
            )
            VALUES (
                @InvoiceDate,
                @BuyerId,
                @BuyerName,
                @BuyerFullAddress,
                @BuyerMobileNumber,
                @BuyerGSTNumber,
                @PurchaseOrderNumber,
                @PurchaseOrderDate,
                @FreightCharges,
                @SquareOffAmount,
                @CGSTPercent,
                @SGSTPercent,
                @IGSTPercent,
                1,
                @CreatedBy,
                GETDATE()
            );

            SET @InvoiceId = SCOPE_IDENTITY();
        END
        ELSE
        BEGIN
            UPDATE dbo.tblInvoicesMaster
            SET 
                InvoiceDate         = @InvoiceDate,
                BuyerId             = @BuyerId,
                BuyerName           = @BuyerName,
                BuyerFullAddress    = @BuyerFullAddress,
                BuyerMobileNumber   = @BuyerMobileNumber,
                BuyerGSTNumber      = @BuyerGSTNumber,
                PurchaseOrderNumber     = @PurchaseOrderNumber,
                PurchaseOrderDate   = @PurchaseOrderDate,
                FreightCharges      = @FreightCharges,
                SquareOffAmount     = @SquareOffAmount,
                CGSTPercent         = @CGSTPercent,
                SGSTPercent         = @SGSTPercent,
                IGSTPercent         = @IGSTPercent,
                ModifiedBy          = @CreatedBy,
                ModifiedOn          = GETDATE()
            WHERE 
                InvoiceId = @InvoiceId;
        END

        -- Delete old invoice details before insert (if updating)
        DELETE 
        FROM dbo.tblInvoicesDetails
        WHERE InvoiceId = @InvoiceId;

        -- Insert details from XML
        INSERT INTO dbo.tblInvoicesDetails 
        (
            InvoiceId,
            GoodsDescription,
            Quantity,
            UnitID,
            UnitPrice,
            IsActive,
            CreatedBy,
            CreatedOn
        )
        SELECT
            @InvoiceId,
            Tbl.Col.value('(GoodsDescription)[1]', 'NVARCHAR(300)'),
            Tbl.Col.value('(Quantity)[1]', 'INT'),
            Tbl.Col.value('(Unit)[1]', 'NVARCHAR(50)'),
            Tbl.Col.value('(UnitPrice)[1]', 'DECIMAL(18,2)'),
            1,
            @CreatedBy,
            GETDATE()
        FROM 
            @InvoiceDetailsXML.nodes('/InvoiceDetails/Item') AS Tbl(Col);

        COMMIT TRAN;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0
            ROLLBACK TRAN;

        DECLARE @ErrorMessage NVARCHAR(4000);
        DECLARE @ErrorSeverity INT;
        DECLARE @ErrorState INT;

        SELECT 
            @ErrorMessage = 
                'Error occurred while inserting/updating invoice.' + CHAR(13) + CHAR(13) +
                'Error Line: '       + ISNULL(CAST(ERROR_LINE() AS VARCHAR(10)), '') + CHAR(13) +
                'Error Procedure: '  + ISNULL(ERROR_PROCEDURE(), '') + CHAR(13) +
                'Error Number: '     + CAST(ERROR_NUMBER() AS VARCHAR(10)) + CHAR(13) +
                'Error Message: '    + ERROR_MESSAGE(),
            @ErrorSeverity = ERROR_SEVERITY(),
            @ErrorState    = ERROR_STATE();

        RAISERROR (@ErrorMessage, @ErrorSeverity, @ErrorState);
    END CATCH
END;
GO
