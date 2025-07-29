IF OBJECT_ID('dbo.USP_InsertOrUpdatePurchase', 'P') IS NOT NULL
    DROP PROCEDURE dbo.USP_InsertOrUpdatePurchase;
GO
/*-----------------------------------------------------------------------------------------------------
    NAME               : USP_InsertOrUpdatePurchase
    DESCRIPTION        : Inserts or updates Purchase Master and Purchase Details using XML input.

                         Called from Purchase Create/Edit screen. Handles both insert and update
                         scenarios based on @PurchaseId input. Also used to refresh line items.

    REMARKS            : 
                         - Uses @PurchaseSummaryXML for header/master-level data.
                         - Uses @PurchaseItemsXML for purchase item-level data.
                         - Inserts new record if @PurchaseId is NULL or 0.
                         - Updates existing record otherwise.
                         - Deletes all previous purchase details and reinserts.
                         - Automatically sets CreatedBy/CreatedOn or ModifiedBy/ModifiedOn based on operation.

                         All monetary fields use DECIMAL(18,2).
                         Assumes IsStockAvailable = 1 when inserting new line items.

    HISTORY
    Created By         : Pinkesh Patel
    Created On         : 29-May-2025
    Updated On         : 16-July-2025
------------------------------------------------------------------------------------------------------*/
CREATE PROCEDURE dbo.USP_InsertOrUpdatePurchase
    @PurchaseId            INT OUTPUT,
    @PurchaseDate          DATE,
    @PurchaseSummaryXML    XML,
    @PurchaseItemsXML      XML,
    @ModifiedBy            INT
AS
BEGIN
    SET NOCOUNT ON;

    BEGIN TRY
        BEGIN TRAN;

        -- Temp table for summary (from XML)
        IF OBJECT_ID('tempdb..#TempPurchaseSummary') IS NOT NULL DROP TABLE #TempPurchaseSummary;

        CREATE TABLE #TempPurchaseSummary (
            BillNo                   NVARCHAR(100),
            SupplierID               INT,
            SupplierContactPerson    NVARCHAR(100),
            BillAmount               DECIMAL(18,2),
            CGST                     DECIMAL(5,2),
            SGST                     DECIMAL(5,2),
            IGST                     DECIMAL(5,2),
            CGST_Amount              DECIMAL(18,2),
            SGST_Amount              DECIMAL(18,2),
            IGST_Amount              DECIMAL(18,2),
            Discount                 DECIMAL(18,2),
            TotalAmount              DECIMAL(18,2),
            TransportID              INT,
            TransportReceivedByID    INT,
            TransportPaymentByID     INT,
            TransportPayment         DECIMAL(18,2),
            OtherCharges             DECIMAL(18,2),
            GrandTotal               DECIMAL(18,2),
            PaymentStatusID          INT,
            PaymentMadeByID          INT,
            Remarks                  NVARCHAR(500)
        );

        -- Parse the XML into the temp summary table
        INSERT INTO #TempPurchaseSummary
        SELECT
            X.value('(BillNo)[1]', 'NVARCHAR(100)'),
            X.value('(SupplierID)[1]', 'INT'),
            X.value('(SupplierContactPerson)[1]', 'NVARCHAR(100)'),
            X.value('(BillAmount)[1]', 'DECIMAL(18,2)'),
            X.value('(CGST)[1]', 'DECIMAL(5,2)'),
            X.value('(SGST)[1]', 'DECIMAL(5,2)'),
            X.value('(IGST)[1]', 'DECIMAL(5,2)'),
            X.value('(CGST_Amount)[1]', 'DECIMAL(18,2)'),
            X.value('(SGST_Amount)[1]', 'DECIMAL(18,2)'),
            X.value('(IGST_Amount)[1]', 'DECIMAL(18,2)'),
            X.value('(Discount)[1]', 'DECIMAL(18,2)'),
            X.value('(TotalAmount)[1]', 'DECIMAL(18,2)'),
            X.value('(TransportID)[1]', 'INT'),
            X.value('(TransportReceivedByID)[1]', 'INT'),
            X.value('(TransportPaymentByID)[1]', 'INT'),
            X.value('(TransportPayment)[1]', 'DECIMAL(18,2)'),
            X.value('(OtherCharges)[1]', 'DECIMAL(18,2)'),
            X.value('(GrandTotal)[1]', 'DECIMAL(18,2)'),
            X.value('(PaymentStatusID)[1]', 'INT'),
            X.value('(PaymentMadeByID)[1]', 'INT'),
            X.value('(Remarks)[1]', 'NVARCHAR(500)')
        FROM @PurchaseSummaryXML.nodes('/PurchaseSummary') AS T(X);

        -- Insert or update purchase master
        IF ISNULL(@PurchaseId, 0) = 0
        BEGIN
            INSERT INTO dbo.tblPurchaseMaster 
            (
                BillNo
                , PurchaseDate
                , SupplierID
                , SupplierContactPerson
                , BillAmount
                , CGST
                , SGST
                , IGST
                , CGST_Amount
                , SGST_Amount
                , IGST_Amount
                , Discount
                , TotalAmount
                , TransportID
                , TransportReceivedByID
                , TransportPaymentByID
                , TransportPayment
                , OtherCharges
                , GrandTotal
                , PaymentStatusID
                , PaymentMadeByID
                , Remarks
                , IsActive
                , CreatedBy
                , CreatedOn
            )
            SELECT
                TS.BillNo, @PurchaseDate, TS.SupplierID, TS.SupplierContactPerson,
                TS.BillAmount, TS.CGST, TS.SGST, TS.IGST,
                TS.CGST_Amount, TS.SGST_Amount, TS.IGST_Amount,
                TS.Discount, TS.TotalAmount, TS.TransportID, TS.TransportReceivedByID,
                TS.TransportPaymentByID, TS.TransportPayment, TS.OtherCharges,
                TS.GrandTotal, TS.PaymentStatusID, TS.PaymentMadeByID, TS.Remarks,
                1, @ModifiedBy, GETDATE()
            FROM #TempPurchaseSummary TS;

            SET @PurchaseId = SCOPE_IDENTITY();
        END
        ELSE
        BEGIN
            UPDATE PM
            SET
                BillNo = TS.BillNo,
                PurchaseDate = @PurchaseDate,
                SupplierID = TS.SupplierID,
                SupplierContactPerson = TS.SupplierContactPerson,
                BillAmount = TS.BillAmount,
                CGST = TS.CGST, SGST = TS.SGST, IGST = TS.IGST,
                CGST_Amount = TS.CGST_Amount, SGST_Amount = TS.SGST_Amount, IGST_Amount = TS.IGST_Amount,
                Discount = TS.Discount, TotalAmount = TS.TotalAmount,
                TransportID = TS.TransportID,
                TransportReceivedByID = TS.TransportReceivedByID,
                TransportPaymentByID = TS.TransportPaymentByID,
                TransportPayment = TS.TransportPayment,
                OtherCharges = TS.OtherCharges,
                GrandTotal = TS.GrandTotal,
                PaymentStatusID = TS.PaymentStatusID,
                PaymentMadeByID = TS.PaymentMadeByID,
                Remarks = TS.Remarks,
                ModifiedBy = @ModifiedBy,
                ModifiedOn = GETDATE()
            FROM dbo.tblPurchaseMaster PM
            CROSS APPLY #TempPurchaseSummary TS
            WHERE PM.PurchaseID = @PurchaseId;
        END

        -- Delete existing details for update
        DELETE FROM dbo.tblPurchaseDetails WHERE PurchaseId = @PurchaseId;

        -- Insert details
        INSERT INTO dbo.tblPurchaseDetails (
            PurchaseId, SrNo, GoodsDescription, Quantity,
            UnitID, UnitPrice, Amount, IsActive, IsStockAvailable,
            CreatedBy, CreatedOn
        )
        SELECT
            @PurchaseId,
            T.Item.value('(SrNo)[1]', 'INT'),
            T.Item.value('(GoodsDescription)[1]', 'NVARCHAR(300)'),
            T.Item.value('(Quantity)[1]', 'INT'),
            T.Item.value('(UnitID)[1]', 'INT'),
            T.Item.value('(UnitPrice)[1]', 'DECIMAL(18,2)'),
            T.Item.value('(Amount)[1]', 'DECIMAL(18,2)'),
            1,
            T.Item.value('(IsStockAvailable)[1]', 'BIT'),
            @ModifiedBy,
            GETDATE()
        FROM @PurchaseItemsXML.nodes('/PurchaseItems/PurchaseItem') AS T(Item);

        COMMIT TRAN;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 
        ROLLBACK TRAN;

        DECLARE 
            @ErrMsg NVARCHAR(MAX),
            @ErrSeverity INT,
            @ErrState INT,
            @ErrLine INT,
            @ErrProc NVARCHAR(200);

        SELECT 
            @ErrMsg = ERROR_MESSAGE(),
            @ErrSeverity = ERROR_SEVERITY(),
            @ErrState = ERROR_STATE(),
            @ErrLine = ERROR_LINE(),
            @ErrProc = ERROR_PROCEDURE();

        -- Construct a detailed message
        SET @ErrMsg = 'Error in USP_InsertOrUpdatePurchase:' + CHAR(13) + CHAR(10) +
                      'Message: ' + ISNULL(@ErrMsg, '') + CHAR(13) + CHAR(10) +
                      'Procedure: ' + ISNULL(@ErrProc, '') + CHAR(13) + CHAR(10) +
                      'Line: ' + CAST(@ErrLine AS NVARCHAR(10));

        RAISERROR(@ErrMsg, @ErrSeverity, @ErrState);

    END CATCH
END;
GO