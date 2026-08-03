
/*
Created On : May 28 2025 
Created By : Pinkesh Patel
Remark     :
*/

CREATE TABLE tblUser (
    UserId INT IDENTITY(1,1) PRIMARY KEY,
    FirstName NVARCHAR(100) NOT NULL,
    LastName NVARCHAR(100) NOT NULL,
    UserName NVARCHAR(100) NOT NULL UNIQUE,
    [Password] NVARCHAR(255) NOT NULL,
    Email NVARCHAR(255) NOT NULL,
    DOB DATE NOT NULL,
    IsActive BIT NOT NULL DEFAULT(1),
    IsLocked BIT NOT NULL DEFAULT(0),
    CreatedBy INT,
    CreatedOn DATETIME NOT NULL DEFAULT GETDATE(),
    ModifiedBy INT,
    ModifiedOn DATETIME NULL
);

-- Indexes
CREATE NONCLUSTERED INDEX IX_tblUser_UserName ON tblUser(UserName);
CREATE NONCLUSTERED INDEX IX_tblUser_Email ON tblUser(Email);
CREATE NONCLUSTERED INDEX IX_tblUser_IsActive ON tblUser(IsActive);

INSERT INTO tblUser (
    FirstName,
    LastName,
    UserName,
    [Password],
    Email,
    DOB,
    CreatedBy,
    CreatedOn,
    ModifiedBy,
    ModifiedOn
)
VALUES (
    'Super',
    'Admin',
    'sa',
    LOWER(CONVERT(VARCHAR(64), HASHBYTES('SHA2_256', 'Admin@123'), 2)), -- Example: secure hash
    'superadmin@kstraders.com',
    '1998-01-01',
    '-99',
    GETDATE(),
    NULL,
    NULL
);