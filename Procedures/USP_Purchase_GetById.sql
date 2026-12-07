IF OBJECT_ID('dbo.USP_Purchase_GetById', 'P') IS NOT NULL
    DROP PROCEDURE dbo.USP_Purchase_GetById;
GO

/*-----------------------------------------------------------------------------------------------------
    NAME               : USP_Purchase_GetById
    DESCRIPTION        : Retrieves a purchase (header and line items) for the Edit / View screens.
    REMARKS            : Result sets are:
                            1. Purchase master (with lookup names)
                            2. Purchase details (with unit name), ordered by SrNo

    HISTORY
    Created By         : Pinkesh Patel
    Created On         : 07-December-2026
------------------------------------------------------------------------------------------------------*/
CREATE PROCEDURE dbo.USP_Purchase_GetById
    @PurchaseID INT
AS
BEGIN
    SET NOCOUNT ON;

    -- 1. Master
    SELECT
        PM.PurchaseID,
        PM.BillNo,
        PM.PurchaseDate,
        PM.SupplierID,
        S.SupplierName,
        PM.SupplierContactPerson,
        PM.BillAmount,
        PM.CGST,
        PM.SGST,
        PM.IGST,
        PM.CGST_Amount,
        PM.SGST_Amount,
        PM.IGST_Amount,
        PM.Discount,
        PM.TotalAmount,
        PM.TransportID,
        T.TransportName,
        PM.TransportReceivedByID,
        TR.Name AS TransportReceivedByName,
        PM.TransportPaymentByID,
        TP.Name AS TransportPaymentByName,
        PM.TransportPayment,
        PM.OtherCharges,
        PM.GrandTotal,
        PM.PaymentStatusID,
        PS.Name AS PaymentStatusName,
        PM.PaymentMadeByID,
        PMB.Name AS PaymentMadeByName,
        PM.Remarks,
        PM.IsActive,
        PM.CreatedBy,
        PM.CreatedOn,
        PM.ModifiedBy,
        PM.ModifiedOn
    FROM dbo.tblPurchaseMaster PM WITH (NOLOCK)
    LEFT JOIN dbo.tblSupplier S WITH (NOLOCK) ON S.SupplierID = PM.SupplierID
    LEFT JOIN dbo.tblTransport T WITH (NOLOCK) ON T.TransportID = PM.TransportID
    LEFT JOIN dbo.tblTransportHandlerList TR WITH (NOLOCK) ON TR.Id = PM.TransportReceivedByID
    LEFT JOIN dbo.tblTransportHandlerList TP WITH (NOLOCK) ON TP.Id = PM.TransportPaymentByID
    LEFT JOIN dbo.tblTransportHandlerList PMB WITH (NOLOCK) ON PMB.Id = PM.PaymentMadeByID
    LEFT JOIN dbo.tblPaymentStatusList PS WITH (NOLOCK) ON PS.Id = PM.PaymentStatusID
    WHERE PM.PurchaseID = @PurchaseID;

    -- 2. Details
    SELECT
        PD.PurchaseId,
        PD.SrNo,
        PD.GoodsDescription,
        PD.Quantity,
        PD.UnitID AS UnitId,
        U.Unit AS UnitName,
        PD.UnitPrice,
        PD.IsStockAvailable,
        PD.IsActive,
        PD.CreatedBy,
        PD.CreatedOn
    FROM dbo.tblPurchaseDetails PD WITH (NOLOCK)
    LEFT JOIN dbo.tblUnit U WITH (NOLOCK) ON U.UnitID = PD.UnitID
    WHERE PD.PurchaseId = @PurchaseID
    ORDER BY PD.SrNo;
END;
GO
