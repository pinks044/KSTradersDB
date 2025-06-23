IF OBJECT_ID('dbo.USP_GetInvoiceById', 'P') IS NOT NULL
    DROP PROCEDURE dbo.USP_GetInvoiceById;
GO
/*-----------------------------------------------------------------------------------------------------
    NAME               : USP_GetInvoiceById
    DESCRIPTION        : Get Invoice by id
    REMARKS            : 
	
    HISTORY
    Created By         : Pinkesh Patel
    Created On         : 27-May-2025
------------------------------------------------------------------------------------------------------*/
CREATE PROCEDURE USP_GetInvoiceById
    @InvoiceId INT
AS
BEGIN
    SET NOCOUNT ON;

    -- 1. Get Invoice Master Details
    SELECT 
        IM.InvoiceId
        ,IM.InvoiceDate
        ,IM.BuyerId
        ,IM.BuyerName
        ,IM.BuyerFullAddress AS BuyerAddress
        ,IM.BuyerGSTNumber AS BuyerGSTNumber
        ,IM.BuyerMobileNumber AS BuyerMobileNumber
        ,IM.PurchaseOrderNumber
        ,IM.PurchaseOrderDate
        ,IM.FreightCharges
        ,IM.CGSTPercent
        ,IM.SGSTPercent
        ,IM.IGSTPercent      
        ,IM.CGSTAmount
        ,IM.SGSTAmount
        ,IM.IGSTAmount
        ,IM.TotalAmount
        ,IM.FreightCharges
        ,IM.TaxableValue
        ,IM.CalculatedTotal
        ,IM.SquareOffAmount
        ,IM.GrandTotal
        ,IM.IsActive
        ,IM.CreatedBy
        ,IM.CreatedOn
        ,IM.ModifiedBy
        ,IM.ModifiedOn
    FROM tblInvoicesMaster IM
    WHERE IM.InvoiceId = @InvoiceId;

    -- 2. Get Invoice Items
    SELECT 
         II.InvoiceId
        ,II.SrNo
        ,II.GoodsDescription
        ,II.Quantity
        ,II.UnitID
        ,II.UnitPrice
        ,II.Amount
        ,II.IsActive
        ,II.CreatedBy
        ,II.CreatedOn
        ,U.Unit
    FROM tblInvoicesDetails II
    INNER JOIN tblUnit U ON II.UnitId = U.UnitId
    WHERE II.InvoiceId = @InvoiceId;
END
