IF OBJECT_ID('dbo.USP_Purchase_GetFiltered', 'P') IS NOT NULL
    DROP PROCEDURE dbo.USP_Purchase_GetFiltered;
GO

/*-----------------------------------------------------------------------------------------------------
    NAME               : USP_Purchase_GetFiltered
    DESCRIPTION        : Retrieves the purchase list with optional filters.
    REMARKS            : Pass NULL to any filter parameter to ignore that filter.
                         Sorted by PurchaseDate and PurchaseID descending.

    HISTORY
    Created By         : Pinkesh Patel
    Created On         : 07-December-2026
------------------------------------------------------------------------------------------------------*/
CREATE PROCEDURE dbo.USP_Purchase_GetFiltered
    @BillNo           NVARCHAR(100) = NULL,  -- Partial match
    @SupplierID       INT           = NULL,
    @PaymentStatusID  INT           = NULL,
    @FromDate         DATE          = NULL,
    @ToDate           DATE          = NULL,
    @IsActive         BIT           = NULL   -- 1 = Active, 0 = Inactive, NULL = All
AS
BEGIN
    SET NOCOUNT ON;

    SELECT
        PM.PurchaseID,
        PM.BillNo,
        PM.PurchaseDate,
        PM.SupplierID,
        S.SupplierName,
        PM.TotalAmount,
        PM.GrandTotal,
        PM.PaymentStatusID,
        PS.Name AS PaymentStatusName,
        PM.IsActive
    FROM dbo.tblPurchaseMaster PM WITH (NOLOCK)
    LEFT JOIN dbo.tblSupplier S WITH (NOLOCK) ON S.SupplierID = PM.SupplierID
    LEFT JOIN dbo.tblPaymentStatusList PS WITH (NOLOCK) ON PS.Id = PM.PaymentStatusID
    WHERE
        (@IsActive IS NULL OR PM.IsActive = @IsActive)
        AND (@BillNo IS NULL OR PM.BillNo LIKE '%' + @BillNo + '%')
        AND (@SupplierID IS NULL OR PM.SupplierID = @SupplierID)
        AND (@PaymentStatusID IS NULL OR PM.PaymentStatusID = @PaymentStatusID)
        AND (@FromDate IS NULL OR PM.PurchaseDate >= @FromDate)
        AND (@ToDate IS NULL OR PM.PurchaseDate <= @ToDate)
    ORDER BY PM.PurchaseDate DESC, PM.PurchaseID DESC;
END;
GO
