IF EXISTS (SELECT 1 FROM SYS.OBJECTS WHERE NAME = 'USP_GetUserById' AND TYPE = 'P')
    DROP PROCEDURE USP_GetUserById;
GO

/*-----------------------------------------------------------------------------------------------------
NAME               : USP_GetUserById
Description        : Get a user by their UserId.
Remarks            : Returns complete user details.
HISTORY
Created By         : Pinkesh Patel
Created On         : 25-May-2025
------------------------------------------------------------------------------------------------------*/

CREATE PROCEDURE USP_GetUserById
    @UserId INT
AS
BEGIN
    SET NOCOUNT ON;

    SELECT 
        UserId,
        FirstName,
        LastName,
        UserName,
        [Password],
        Email,
        DOB,
        IsActive,
        IsLocked,
        CreatedBy,
        CreatedOn,
        ModifiedBy,
        ModifiedOn
    FROM tblUser
    WHERE UserId = @UserId;
END;
GO
