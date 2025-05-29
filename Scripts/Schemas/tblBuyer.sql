/*-----------------------------------------------------------------------------------------------------
NAME               : tblBuyer
Description        : 
Remarks            : 

HISTORY
Created By         : Pinkesh Patel
Created On         : 25-May-2025
------------------------------------------------------------------------------------------------------*/
IF OBJECT_ID('dbo.tblBuyer', 'U') IS NOT NULL
    DROP TABLE dbo.tblBuyer;
GO
BEGIN
-- Create tblBuyer
CREATE TABLE dbo.tblBuyer
(
    Id               INT             IDENTITY(1,1)      PRIMARY KEY,
    Name             NVARCHAR(200)   NOT NULL,
    Address1         NVARCHAR(255)   NULL,
    Address2         NVARCHAR(255)   NULL,
    City             NVARCHAR(100)   NULL,
    State            NVARCHAR(100)   NULL,
    Country          NVARCHAR(100)   NULL,
    Pincode          NVARCHAR(20)    NULL,
    MobileNumber     NVARCHAR(20)    NULL,
    AlternateNumber  NVARCHAR(20)    NULL,
    GSTNumber        NVARCHAR(50)    NULL,
    Email            NVARCHAR(255)   NULL,
    IsActive         BIT             NOT NULL           DEFAULT 1,
    CreatedBy        INT             NOT NULL,
    CreatedOn        DATETIME        NOT NULL           DEFAULT GETDATE(),
    ModifiedBy       INT             NULL,
    ModifiedOn       DATETIME        NULL
);
END
GO

-- Drop indexes on tblBuyer if exist
IF EXISTS (SELECT name FROM sys.indexes WHERE name = 'IX_tblBuyer_GSTNumber' AND object_id = OBJECT_ID('dbo.tblBuyer'))
    DROP INDEX IX_tblBuyer_GSTNumber ON dbo.tblBuyer;
GO
BEGIN
    CREATE NONCLUSTERED INDEX IX_tblBuyer_GSTNumber ON dbo.tblBuyer (GSTNumber);
END

IF EXISTS (SELECT name FROM sys.indexes WHERE name = 'IX_tblBuyer_MobileNumber' AND object_id = OBJECT_ID('dbo.tblBuyer'))
    DROP INDEX IX_tblBuyer_MobileNumber ON dbo.tblBuyer;
GO
BEGIN
    CREATE NONCLUSTERED INDEX IX_tblBuyer_MobileNumber ON dbo.tblBuyer (MobileNumber);
END
GO