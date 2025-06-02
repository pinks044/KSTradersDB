/*-----------------------------------------------------------------------------------------------------
NAME               : tblInvoicesMaster & tblInvoicesDetails
Description        : 
Remarks            : 

HISTORY
Created By         : Pinkesh Patel
Created On         : 25-May-2025
------------------------------------------------------------------------------------------------------*/
IF OBJECT_ID('dbo.tblInvoicesMaster', 'U') IS NOT NULL
    DROP TABLE dbo.tblInvoicesMaster;
GO
BEGIN
    -- Create tblInvoicesMaster
    CREATE TABLE dbo.tblInvoicesMaster 
    (
        InvoiceId               INT IDENTITY(1,1) PRIMARY KEY
        ,InvoiceDate             DATE NOT NULL 
        ,BuyerId                 INT NOT NULL
        ,BuyerName               NVARCHAR(1000) NOT NULL
        ,BuyerFullAddress        NVARCHAR(MAX) NULL
        ,BuyerMobileNumber       NVARCHAR(20) NULL
        ,BuyerGSTNumber          NVARCHAR(50) NULL   
        ,PurchaseOrderNumber     NVARCHAR(50) NULL
        ,PurchaseOrderDate       DATE NULL      
        ,CGSTPercent             DECIMAL(5, 2) NULL
        ,SGSTPercent             DECIMAL(5, 2) NULL
        ,IGSTPercent             DECIMAL(5, 2) NULL
        ,CGSTAmount              DECIMAL(18, 2) NULL
        ,SGSTAmount              DECIMAL(18, 2) NULL
        ,IGSTAmount              DECIMAL(18, 2) NULL
        ,TotalAmount             DECIMAL(18, 2) NOT NULL DEFAULT 0  --Total Amount
        ,FreightCharges          DECIMAL(18, 2) NOT NULL DEFAULT 0
        ,TaxableValue            DECIMAL(18, 2) NOT NULL DEFAULT 0  --TotalAmount + FreightCharges;
        ,CalculatedTotal         DECIMAL(18, 2) NOT NULL DEFAULT 0  --TaxableValue + CGSTAmount + SGSTAmount + IGSTAmount;
        ,SquareOffAmount         DECIMAL(18, 2) NOT NULL DEFAULT 0
        ,GrandTotal              DECIMAL(18, 2) NOT NULL DEFAULT 0  --GranTotal
        ,IsActive                BIT NOT NULL DEFAULT 1
        ,CreatedBy               INT NOT NULL
        ,CreatedOn               DATETIME NOT NULL DEFAULT GETDATE()
        ,ModifiedBy              INT NULL
        ,ModifiedOn              DATETIME NULL
    
        CONSTRAINT FK_tblInvoicesMaster_tblBuyer FOREIGN KEY (BuyerId)
            REFERENCES dbo.tblBuyer(Id)
            ON DELETE NO ACTION
            ON UPDATE CASCADE
    );
END
GO



-- Drop indexes on tblInvoicesMaster if exist
IF EXISTS (SELECT name FROM sys.indexes WHERE name = 'IX_tblInvoicesMaster_BuyerId' AND object_id = OBJECT_ID('dbo.tblInvoicesMaster'))
    DROP INDEX IX_tblInvoicesMaster_BuyerId ON dbo.tblInvoicesMaster;
GO
BEGIN
    CREATE NONCLUSTERED INDEX IX_tblInvoicesMaster_BuyerId ON dbo.tblInvoicesMaster (BuyerId);
END
GO


IF EXISTS (SELECT name FROM sys.indexes WHERE name = 'IX_tblInvoicesMaster_InvoiceDate' AND object_id = OBJECT_ID('dbo.tblInvoicesMaster'))
    DROP INDEX IX_tblInvoicesMaster_InvoiceDate ON dbo.tblInvoicesMaster;
GO
BEGIN
    CREATE NONCLUSTERED INDEX IX_tblInvoicesMaster_InvoiceDate ON dbo.tblInvoicesMaster (InvoiceDate);
END
GO



-- Drop tables if they exist (order matters due to FK)
IF OBJECT_ID('dbo.tblInvoicesDetails', 'U') IS NOT NULL
    DROP TABLE dbo.tblInvoicesDetails;
GO
BEGIN
    -- Create tblInvoicesDetails
    CREATE TABLE dbo.tblInvoicesDetails 
    (
       InvoiceId            INT NOT NULL
       ,SrNo                INT NOT NULL -- Line item number per invoice
       ,GoodsDescription    NVARCHAR(300) NOT NULL
       ,Quantity            INT NOT NULL
       ,UnitID              INT NOT NULL
       ,UnitPrice           DECIMAL(18, 2) NOT NULL
       ,Amount              DECIMAL(18, 2) NOT NULL
       ,IsActive            BIT NOT NULL DEFAULT 1
       ,CreatedBy           INT NOT NULL
       ,CreatedOn           DATETIME NOT NULL DEFAULT GETDATE()

    CONSTRAINT PK_tblInvoicesDetails PRIMARY KEY (InvoiceId, SrNo),
    
    CONSTRAINT FK_tblInvoicesDetails_tblInvoicesMaster FOREIGN KEY (InvoiceId)
        REFERENCES dbo.tblInvoicesMaster (InvoiceId)
        ON DELETE CASCADE
    )
END
GO



-- Drop indexes on tblInvoicesDetails if exist
IF EXISTS (SELECT name FROM sys.indexes WHERE name = 'IX_tblInvoicesDetails_InvoiceId' AND object_id = OBJECT_ID('dbo.tblInvoicesDetails'))
    DROP INDEX IX_tblInvoicesDetails_InvoiceId ON dbo.tblInvoicesDetails;
GO
BEGIN
    CREATE NONCLUSTERED INDEX IX_tblInvoicesDetails_InvoiceId ON dbo.tblInvoicesDetails (InvoiceId);
END
GO