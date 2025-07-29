/*-----------------------------------------------------------------------------------------------------
NAME               : Create and populate tblPaymentStatusList
Description        : Drops and recreates the payment status list table with DisplayOrder,
                     and inserts default statuses if not already present.

HISTORY
Created By         : Pinkesh Patel
Created On         : 16-Jul-2025
------------------------------------------------------------------------------------------------------*/

-- Drop if exists
IF OBJECT_ID('dbo.tblPaymentStatusList', 'U') IS NOT NULL
    DROP TABLE dbo.tblPaymentStatusList;

-- Create table
CREATE TABLE tblPaymentStatusList 
(
    ID              INT IDENTITY(1,1) PRIMARY KEY,
    Name            VARCHAR(100) NOT NULL,
    DisplayOrder    INT,
    IsActive        BIT DEFAULT 1,
    CreatedBy       INT,
    CreatedOn       DATETIME DEFAULT GETDATE(),
    ModifiedBy      INT,
    ModifiedOn      DATETIME
);

-- Safe insert: only insert if not exists

IF NOT EXISTS (SELECT 1 FROM tblPaymentStatusList WHERE Name = 'Pending')
BEGIN
    INSERT INTO tblPaymentStatusList (Name, DisplayOrder, IsActive, CreatedBy, CreatedOn)
    VALUES ('Pending', 1, 1, 0, GETDATE());
END

IF NOT EXISTS (SELECT 1 FROM tblPaymentStatusList WHERE Name = 'Partial Completed')
BEGIN
    INSERT INTO tblPaymentStatusList (Name, DisplayOrder, IsActive, CreatedBy, CreatedOn)
    VALUES ('Partial Completed', 2, 1, 0, GETDATE());
END

IF NOT EXISTS (SELECT 1 FROM tblPaymentStatusList WHERE Name = 'Completed')
BEGIN
    INSERT INTO tblPaymentStatusList (Name, DisplayOrder, IsActive, CreatedBy, CreatedOn)
    VALUES ('Completed', 3, 1, 0, GETDATE());
END
