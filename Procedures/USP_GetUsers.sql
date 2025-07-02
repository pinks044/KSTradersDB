IF EXISTS (SELECT 1 FROM sys.objects WHERE type = 'P' AND name = 'USP_GetUsers')
    DROP PROCEDURE USP_GetUsers;
GO

/*-----------------------------------------------------------------------------------------------------
    NAME            : USP_GetUsers
    DESCRIPTION     : Retrieves all users from tblUser.
    REMARKS         : Excludes password. Useful for listing in management views.
    
    HISTORY
    Created By      : Pinkesh Patel
    Created On      : 25-May-2025
------------------------------------------------------------------------------------------------------*/
CREATE PROCEDURE USP_GetUsers
AS
BEGIN
    SET NOCOUNT ON;

    SELECT
        UserId,
        FirstName,
        LastName,
        UserName,
        Email,
        DOB,
        IsActive,
        IsLocked,
        CreatedBy,
        CreatedOn,
        ModifiedBy,
        ModifiedOn
    FROM tblUser
    WHERE UserID <> 1
    ORDER BY UserId;
END;
GO
