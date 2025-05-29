IF EXISTS (SELECT 1 FROM sys.objects WHERE type = 'P' AND name = 'USP_GetUser') 
    DROP PROCEDURE USP_GetUser;
GO

/*-----------------------------------------------------------------------------------------------------
    NAME            : USP_GetUser 
    DESCRIPTION     : Retrieves user details from tblUser. 
                      If @UserId is provided, returns the specific user; otherwise, returns all users.
    REMARKS         : Basic SELECT with optional filtering.

    HISTORY
    Created By      : Pinkesh Patel 
    Created On      : 25-May-2025
------------------------------------------------------------------------------------------------------*/
CREATE PROCEDURE USP_GetUser
    @UserId INT = NULL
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
        CreatedBy,
        CreatedOn,
        ModifiedBy,
        ModifiedOn
    FROM tblUser
    WHERE (@UserId IS NULL OR UserId = @UserId);
END;
GO