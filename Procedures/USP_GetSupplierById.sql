IF OBJECT_ID('dbo.USP_GetSupplierById', 'P') IS NOT NULL
    DROP PROCEDURE dbo.USP_GetSupplierById;
GO

/*-----------------------------------------------------------------------------------------------------
    NAME               : USP_GetSupplierById
    DESCRIPTION        : Retrieves a single supplier record based on SupplierID.
    REMARKS            : Returns supplier details if found.
    
    HISTORY
    Created By         : Pinkesh Patel
    Created On         : 19-June-2025
------------------------------------------------------------------------------------------------------*/
CREATE PROCEDURE dbo.USP_GetSupplierById
    @SupplierID INT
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
    WHERE SupplierID = @SupplierID;
END;
GO
