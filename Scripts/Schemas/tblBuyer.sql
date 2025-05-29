IF OBJECT_ID('dbo.tblBuyer', 'U') IS NOT NULL
    DROP TABLE dbo.tblBuyer;
GO

CREATE TABLE dbo.tblBuyer
(
    Id               INT             IDENTITY(1,1)      PRIMARY KEY      -- Primary Key
    ,Name            NVARCHAR(200)   NOT NULL           -- Buyer Name
    ,Address1        NVARCHAR(255)   NULL
    ,Address2        NVARCHAR(255)   NULL
    ,City            NVARCHAR(100)   NULL
    ,State           NVARCHAR(100)   NULL
    ,Country         NVARCHAR(100)   NULL
    ,Pincode         NVARCHAR(20)    NULL
    ,MobileNumber    NVARCHAR(20)    NULL
    ,AlternateNumber NVARCHAR(20)    NULL
    ,GSTNumber       NVARCHAR(50)    NULL
    ,Email           NVARCHAR(255)   NULL
    ,IsActive        BIT             NOT NULL           DEFAULT 1
    ,CreatedBy       INT             NOT NULL
    ,CreatedOn       DATETIME        NOT NULL           DEFAULT GETDATE()
    ,ModifiedBy      INT             NULL
    ,ModifiedOn      DATETIME        NULL
);
GO