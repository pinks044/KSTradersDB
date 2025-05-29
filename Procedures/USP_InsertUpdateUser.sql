IF EXISTS (SELECT 1 FROM sys.objects WHERE type = 'P' AND name = 'USP_InsertUpdateUser') 
    DROP PROCEDURE USP_InsertUpdateUser;
GO

/*-----------------------------------------------------------------------------------------------------
    NAME            : USP_InsertUpdateUser 
    DESCRIPTION     : Inserts a new user or updates an existing one in tblUser.
    REMARKS         : If @UserId is NULL or not found, inserts. Otherwise updates the existing user.

    HISTORY
    Created By      : Pinkesh Patel 
    Created On      : 25-May-2025
------------------------------------------------------------------------------------------------------*/
CREATE PROCEDURE USP_InsertUpdateUser
    @UserId INT = NULL,
    @FirstName NVARCHAR(100),
    @LastName NVARCHAR(100),
    @UserName NVARCHAR(100),
    @Password NVARCHAR(255)= NULL,
    @Email NVARCHAR(255),
    @DOB DATE,
	@IsActive BIT = 1,
	@IsLocked BIT = 0,
    @CreatedBy INT
AS
BEGIN
    SET NOCOUNT ON;

    IF EXISTS (SELECT 1 FROM tblUser WHERE UserId = @UserId)
    BEGIN
        -- Update existing user
        UPDATE tblUser
        SET
            FirstName = @FirstName,
            LastName = @LastName,
            UserName = @UserName,
            [Password] = ISNULL(@Password,[Password]),
            Email = @Email,
            DOB = @DOB,
			IsActive = @IsActive,
			IsLocked = @IsLocked,
            ModifiedBy = @CreatedBy,
            ModifiedOn = GETDATE()
        WHERE UserId = @UserId;
    END
    ELSE
    BEGIN
        -- Insert new user
        INSERT INTO tblUser (
            FirstName,
            LastName,
            UserName,
            [Password],
            Email,
            DOB,	
            CreatedBy,
            CreatedOn
        )
        VALUES (
            @FirstName,
            @LastName,
            @UserName,
            @Password,
            @Email,
            @DOB,
            @CreatedBy,
            GETDATE()
        );
    END
END;
GO