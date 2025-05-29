
IF EXISTS (SELECT 1 FROM sys.objects WHERE type = 'P' AND name = 'USP_DeleteUser') 
    DROP PROCEDURE USP_DeleteUser;
GO

/*-----------------------------------------------------------------------------------------------------
    NAME            : USP_DeleteUser 
    DESCRIPTION     : Deletes a user from tblUser based on the given UserId.
    REMARKS         : This performs a hard delete. Consider archiving if soft delete is preferred.

    HISTORY
    Created By      : Pinkesh Patel 
    Created On      : 25-May-2025
------------------------------------------------------------------------------------------------------*/
CREATE PROCEDURE USP_DeleteUser
    @UserId INT
AS
BEGIN
    SET NOCOUNT ON;

    DELETE FROM tblUser
    WHERE UserId = @UserId;
END;
GO
