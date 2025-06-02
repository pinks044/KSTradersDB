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
    @InvoiceDetailsXML      XML,
    @InvoiceSummaryXML      XML,
    @ModifiedBy             INT
AS
BEGIN
    SET NOCOUNT ON;

    BEGIN TRY
        BEGIN TRAN;

        -- TEMP TABLE for XML Summary + Buyer Data
        IF OBJECT_ID('tempdb..#TempSummary') IS NOT NULL DROP TABLE #TempSummary;

        CREATE TABLE #TempSummary (
            BuyerId           INT NOT NULL,
            BuyerName         NVARCHAR(1000) NOT NULL,
            BuyerFullAddress  NVARCHAR(MAX) NULL,
            BuyerMobileNumber NVARCHAR(20) NULL,
            BuyerGSTNumber    NVARCHAR(50) NULL,
            PurchaseOrderNumber NVARCHAR(50) NULL,
            PurchaseOrderDate   DATE NULL,
            CGSTPercent       DECIMAL(5, 2)  NULL,
            CGSTAmount        DECIMAL(18, 2) NULL,
            SGSTPercent       DECIMAL(5, 2) NULL,
            SGSTAmount        DECIMAL(18, 2) NULL,
            IGSTPercent       DECIMAL(5, 2) NULL,
            IGSTAmount        DECIMAL(18, 2) NULL,
            TotalAmount       DECIMAL(18, 2) NOT NULL DEFAULT 0,
            FreightCharges    DECIMAL(18, 2) NOT NULL DEFAULT 0,
            TaxableValue      DECIMAL(18, 2) NOT NULL DEFAULT 0,
            CalculatedTotal   DECIMAL(18, 2) NOT NULL DEFAULT 0,
            SquareOffAmount   DECIMAL(18, 2) NOT NULL DEFAULT 0,
            GrandTotal        DECIMAL(18, 2) NOT NULL DEFAULT 0
        );

        -- Parse XML into temp table
        INSERT INTO #TempSummary
        (
            BuyerId, BuyerName, BuyerFullAddress, BuyerMobileNumber, BuyerGSTNumber,
            PurchaseOrderNumber, PurchaseOrderDate,
            CGSTPercent, CGSTAmount, SGSTPercent, SGSTAmount,
            IGSTPercent, IGSTAmount, TotalAmount, FreightCharges,
            TaxableValue, CalculatedTotal, SquareOffAmount, GrandTotal
        )
        SELECT
            X.value('(BuyerDetails/BuyerId)[1]', 'INT'),
            X.value('(BuyerDetails/BuyerName)[1]', 'NVARCHAR(1000)'),
            X.value('(BuyerDetails/BuyerFullAddress)[1]', 'NVARCHAR(MAX)'),
            X.value('(BuyerDetails/BuyerMobileNumber)[1]', 'NVARCHAR(20)'),
            X.value('(BuyerDetails/BuyerGSTNumber)[1]', 'NVARCHAR(50)'),
            X.value('(BuyerDetails/PurchaseOrderNumber)[1]', 'NVARCHAR(50)'),
            X.value('(BuyerDetails/PurchaseOrderDate)[1]', 'DATE'),
            X.value('(GSTDetails/CGSTPercent)[1]', 'DECIMAL(5,2)'),
            X.value('(GSTDetails/CGSTAmount)[1]', 'DECIMAL(18,2)'),
            X.value('(GSTDetails/SGSTPercent)[1]', 'DECIMAL(5,2)'),
            X.value('(GSTDetails/SGSTAmount)[1]', 'DECIMAL(18,2)'),
            X.value('(GSTDetails/IGSTPercent)[1]', 'DECIMAL(5,2)'),
            X.value('(GSTDetails/IGSTAmount)[1]', 'DECIMAL(18,2)'),
            X.value('(Totals/TotalAmount)[1]', 'DECIMAL(18,2)'),
            X.value('(Totals/FreightCharges)[1]', 'DECIMAL(18,2)'),
            X.value('(Totals/TaxableValue)[1]', 'DECIMAL(18,2)'),
            X.value('(Totals/CalculatedTotal)[1]', 'DECIMAL(18,2)'),
            X.value('(Totals/SquareOffAmount)[1]', 'DECIMAL(18,2)'),
            X.value('(Totals/GrandTotal)[1]', 'DECIMAL(18,2)')
        FROM @InvoiceSummaryXML.nodes('/InvoiceSummary') AS T(X);

        -- Insert or Update Master
        IF ISNULL(@InvoiceId, 0) = 0
        BEGIN
            INSERT INTO dbo.tblInvoicesMaster 
            (
                InvoiceDate
                ,BuyerId
                ,BuyerName
                ,BuyerFullAddress
                ,BuyerMobileNumber
                ,BuyerGSTNumber
                ,PurchaseOrderNumber
                ,PurchaseOrderDate
                ,FreightCharges
                ,SquareOffAmount
                ,CGSTPercent
                ,SGSTPercent
                ,IGSTPercent
                ,CGSTAmount
                ,SGSTAmount
                ,IGSTAmount
                ,TotalAmount
                ,TaxableValue
                ,CalculatedTotal
                ,GrandTotal
                ,IsActive
                ,CreatedBy
                ,CreatedOn
            )
            SELECT
                @InvoiceDate
                ,TS.BuyerId
                ,TS.BuyerName
                ,TS.BuyerFullAddress
                ,TS.BuyerMobileNumber
                ,TS.BuyerGSTNumber
                ,TS.PurchaseOrderNumber
                ,TS.PurchaseOrderDate
                ,TS.FreightCharges
                ,TS.SquareOffAmount
                ,TS.CGSTPercent
                ,TS.SGSTPercent
                ,TS.IGSTPercent
                ,TS.CGSTAmount
                ,TS.SGSTAmount
                ,TS.IGSTAmount
                ,TS.TotalAmount
                ,TS.TaxableValue
                ,TS.CalculatedTotal
                ,TS.GrandTotal
                ,1
                ,@ModifiedBy
                ,GETDATE()
            FROM #TempSummary TS;

            SET @InvoiceId = SCOPE_IDENTITY();
        END
        ELSE
        BEGIN
            UPDATE dbo.tblInvoicesMaster
            SET
                InvoiceDate         = @InvoiceDate,
                BuyerId             = TS.BuyerId,
                BuyerName           = TS.BuyerName,
                BuyerFullAddress    = TS.BuyerFullAddress,
                BuyerMobileNumber   = TS.BuyerMobileNumber,
                BuyerGSTNumber      = TS.BuyerGSTNumber,
                PurchaseOrderNumber = TS.PurchaseOrderNumber,
                PurchaseOrderDate   = TS.PurchaseOrderDate,
                FreightCharges      = TS.FreightCharges,
                SquareOffAmount     = TS.SquareOffAmount,
                CGSTPercent         = TS.CGSTPercent,
                SGSTPercent         = TS.SGSTPercent,
                IGSTPercent         = TS.IGSTPercent,
                CGSTAmount          = TS.CGSTAmount,
                SGSTAmount          = TS.SGSTAmount,
                IGSTAmount          = TS.IGSTAmount,
                TotalAmount         = TS.TotalAmount,
                TaxableValue        = TS.TaxableValue,
                CalculatedTotal     = TS.CalculatedTotal,
                GrandTotal          = TS.GrandTotal,
                ModifiedBy          = @ModifiedBy,
                ModifiedOn          = GETDATE()
            FROM #TempSummary TS
            WHERE InvoiceId = @InvoiceId;
        END

        -- Refresh invoice item details
        DELETE FROM dbo.tblInvoicesDetails WHERE InvoiceId = @InvoiceId;

        INSERT INTO dbo.tblInvoicesDetails 
        (
            InvoiceId,
            SrNo,
            GoodsDescription,
            Quantity,
            UnitID,
            UnitPrice,
            Amount,
            IsActive,
            CreatedBy,
            CreatedOn
        )
        SELECT
            @InvoiceId,
            Tbl.Col.value('(SrNo)[1]', 'INT'),
            Tbl.Col.value('(GoodsDescription)[1]', 'NVARCHAR(300)'),
            Tbl.Col.value('(Quantity)[1]', 'INT'),
            Tbl.Col.value('(UnitID)[1]', 'NVARCHAR(50)'),
            Tbl.Col.value('(UnitPrice)[1]', 'DECIMAL(18,2)'),
            Tbl.Col.value('(Amount)[1]', 'DECIMAL(18,2)'),
            1,
            @ModifiedBy,
            GETDATE()
        FROM @InvoiceDetailsXML.nodes('/InvoiceItems/InvoiceItem') AS Tbl(Col);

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
                'Error in USP_InsertOrUpdateInvoice: ' + CHAR(13) +
                'Line: ' + CAST(ERROR_LINE() AS VARCHAR) + CHAR(13) +
                'Procedure: ' + ISNULL(ERROR_PROCEDURE(), '') + CHAR(13) +
                'Message: ' + ERROR_MESSAGE(),
            @ErrorSeverity = ERROR_SEVERITY(),
            @ErrorState = ERROR_STATE();

        RAISERROR (@ErrorMessage, @ErrorSeverity, @ErrorState);
    END CATCH
END;
GO
