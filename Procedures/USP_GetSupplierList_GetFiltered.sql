IF OBJECT_ID('dbo.USP_GetSupplierList_GetFiltered', 'P') IS NOT NULL
    DROP PROCEDURE dbo.USP_GetSupplierList_GetFiltered;
GO

/*-----------------------------------------------------------------------------------------------------
    NAME               : USP_GetSupplierList_GetFiltered
    DESCRIPTION        : Retrieves a list of suppliers with optional filters on IsActive, Name, Phone, Email, and City.
    REMARKS            : Pass NULL to any filter parameter to ignore that filter.
    
    HISTORY
    Created By         : Pinkesh Patel
    Created On         : 19-June-2025
------------------------------------------------------------------------------------------------------*/
CREATE PROCEDURE dbo.USP_GetSupplierList_GetFiltered
    @IsActive      BIT = NULL,           -- 1 = Active, 0 = Inactive, NULL = All
    @SupplierName  NVARCHAR(100) = NULL, -- Partial match
    @PhoneNumber   NVARCHAR(20) = NULL,  -- Partial match
    @Email         NVARCHAR(100) = NULL, -- Partial match
    @City          NVARCHAR(100) = NULL  -- Partial match
AS
BEGIN
    SET NOCOUNT ON;

    SELECT 
        SupplierID,
        SupplierName,
        Address1,
        Address2,
        City,
        State,
        Zipcode,
        Country,
        PhoneNumber,
        MobileNo,
        Email,
        IsActive,
        CreatedBy,
        CreatedOn,
        ModifiedBy,
        ModifiedOn
    FROM dbo.tblSupplier
    WHERE 
        (@IsActive IS NULL OR IsActive = @IsActive)
        AND (@SupplierName IS NULL OR SupplierName LIKE '%' + @SupplierName + '%')
        AND (@PhoneNumber IS NULL OR PhoneNumber LIKE '%' + @PhoneNumber + '%')
        AND (@Email IS NULL OR Email LIKE '%' + @Email + '%')
        AND (@City IS NULL OR City LIKE '%' + @City + '%');
END;
GO
