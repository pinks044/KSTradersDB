/*-----------------------------------------------------------------------------------------------------
NAME               : tblUnit
Description        : Use this table for the Invoice and purchase order Units
Remarks            : 

HISTORY
Created By         : Pinkesh Patel
Created On         : 25-May-2025
------------------------------------------------------------------------------------------------------*/
-- Drop table if exists
IF OBJECT_ID('dbo.tblUnit', 'U') IS NOT NULL
    DROP TABLE dbo.tblUnit;
GO
BEGIN
-- Create table
CREATE TABLE dbo.tblUnit 
(
    UnitID                  INT IDENTITY(1,1) PRIMARY KEY
    ,Unit                    NVARCHAR(50)    NOT NULL
    ,UnitDescription         NVARCHAR(500)   NULL
    ,IsActive                BIT             NOT NULL DEFAULT 1
    ,DisplayOrder            INT             NOT NULL DEFAULT 0
    ,CreatedBy               INT             NOT NULL
    ,CreatedOn               DATETIME        NOT NULL DEFAULT GETDATE()
    ,ModifiedBy              INT             NULL
    ,ModifiedOn              DATETIME        NULL
)
END
GO

-- Drop index if it exists
IF EXISTS (
    SELECT 1 FROM sys.indexes 
    WHERE name = 'IX_tblUnit_Unit' 
      AND object_id = OBJECT_ID('dbo.tblUnit')
)
DROP INDEX IX_tblUnit_Unit ON dbo.tblUnit;
GO
BEGIN
    CREATE NONCLUSTERED INDEX IX_tblUnit_Unit ON dbo.tblUnit (Unit);
END
GO
