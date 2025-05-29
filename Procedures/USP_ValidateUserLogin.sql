IF EXISTS (SELECT 1 FROM sys.objects WHERE type = 'P' AND name = 'USP_ValidateUserLogin')
    DROP PROCEDURE USP_ValidateUserLogin;
GO

/*-----------------------------------------------------------------------------------------------------
    NAME            : USP_ValidateUserLogin
    DESCRIPTION     : Validates user login credentials and returns status and UserId as a result set.
    REMARKS         : 
                      Status Codes:
                        0 = Login failed (wrong username or password)
                        1 = Login successful
                        2 = Password correct but account inactive
                        3 = Account locked
    HISTORY
    Created By      : Pinkesh Patel
    Created On      : 25-May-2025
    Updated By      : ChatGPT
    Updated On      : 25-May-2025
------------------------------------------------------------------------------------------------------*/
CREATE PROCEDURE USP_ValidateUserLogin
    @UserName NVARCHAR(100),
    @Password NVARCHAR(255)
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @DbUserId INT;
    DECLARE @DbPassword NVARCHAR(255);
    DECLARE @IsActive BIT = 1;
    DECLARE @IsLocked BIT = 0;

    -- Select user details (case-insensitive username match, trim spaces)
    SELECT 
        @DbUserId = UserId,
        @DbPassword = [Password],
        @IsActive = IsActive,
        @IsLocked = ISNULL(IsLocked, 0)  -- remove if column does not exist
    FROM tblUser
    WHERE LOWER(LTRIM(RTRIM(UserName))) = LOWER(LTRIM(RTRIM(@UserName)));

    IF @DbUserId IS NULL
    BEGIN
        -- User not found
        SELECT 0 AS Status, 0 AS UserId;
        RETURN;
    END

    IF @IsLocked = 1
    BEGIN
        -- Account locked
        SELECT 3 AS Status, @DbUserId AS UserId;
        RETURN;
    END

    IF @DbPassword = @Password
    BEGIN
        -- Password matches
        IF @IsActive = 1
        BEGIN
            SELECT 1 AS Status, @DbUserId AS UserId;  -- success
        END
        ELSE
        BEGIN
            SELECT 2 AS Status, @DbUserId AS UserId;  -- inactive account
        END
    END
    ELSE
    BEGIN
        -- Password mismatch
        SELECT 0 AS Status, 0 AS UserId;
    END
END;
GO