/*-----------------------------------------------------------------------------------------------------
NAME               : tblTransport
Description        : Stores transport vendor information used for shipment, invoices, and logistics
Remarks            : Includes contact and address details with audit and display order support

HISTORY
Created By         : Pinkesh Patel
Created On         : 04-Jul-2025
------------------------------------------------------------------------------------------------------*/
-- Drop table if exists
IF OBJECT_ID('dbo.tblTransport', 'U') IS NOT NULL
    DROP TABLE dbo.tblTransport;
GO

BEGIN
    CREATE TABLE dbo.tblTransport
    (
        TransportId       INT IDENTITY(1,1) PRIMARY KEY,
        TransportName     NVARCHAR(200) NOT NULL,

        ContactPerson     NVARCHAR(100) NULL,
        MobileNumber      NVARCHAR(20)  NULL,
        Email             NVARCHAR(100) NULL,

        AddressLine1      NVARCHAR(200) NULL,
        AddressLine2      NVARCHAR(200) NULL,
        City              NVARCHAR(100) NULL,
        State             NVARCHAR(100) NULL,
        Pincode           NVARCHAR(10)  NULL,
        Country           NVARCHAR(100) NULL,

        IsActive          BIT           NOT NULL DEFAULT 1,
        DisplayOrder      INT           NOT NULL DEFAULT 0,

        CreatedBy         INT           NOT NULL,
        CreatedOn         DATETIME      NOT NULL DEFAULT GETDATE(),
        ModifiedBy        INT           NULL,
        ModifiedOn        DATETIME      NULL
    );
END
GO

-- Drop and recreate index
IF EXISTS (
    SELECT 1 FROM sys.indexes 
    WHERE name = 'IX_tblTransport_TransportName'
      AND object_id = OBJECT_ID('dbo.tblTransport')
)
DROP INDEX IX_tblTransport_TransportName ON dbo.tblTransport;
GO

CREATE NONCLUSTERED INDEX IX_tblTransport_TransportName 
ON dbo.tblTransport (TransportName);
GO
