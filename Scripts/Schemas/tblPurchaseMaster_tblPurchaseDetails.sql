/*-----------------------------------------------------------------------------------------------------
NAME               : tblPurchaseMaster & tblPurchaseDetails
Description        : 
Remarks            : 

HISTORY
Created By         : Pinkesh Patel
Created On         : 07-July-2025
------------------------------------------------------------------------------------------------------*/
IF OBJECT_ID('dbo.tblPurchaseMaster', 'U') IS NOT NULL
    DROP TABLE dbo.tblPurchaseMaster;
GO
BEGIN
CREATE TABLE dbo.tblPurchaseMaster
(
    PurchaseID                 INT IDENTITY(1,1) PRIMARY KEY,
    BillNo                     NVARCHAR(100) NOT NULL,
    PurchaseDate               DATE NOT NULL,
    SupplierID                 INT NOT NULL,
    SupplierContactPerson      NVARCHAR(100),
    BillAmount                 DECIMAL(18, 2) NOT NULL,
    CGST                       DECIMAL(5, 2),
    SGST                       DECIMAL(5, 2),
    IGST                       DECIMAL(5, 2),
    CGST_Amount                DECIMAL(18, 2),
    SGST_Amount                DECIMAL(18, 2),
    IGST_Amount                DECIMAL(18, 2),
    Discount                   DECIMAL(18, 2),
    TotalAmount                DECIMAL(18, 2),
    TransportID                INT,
    TransportReceivedByID      INT,
    TransportPaymentByID       INT, 
    TransportPayment           DECIMAL(18, 2),
    OtherCharges               DECIMAL(18, 2),
    GrandTotal                 DECIMAL(18, 2),
    PaymentStatusID            INT, 
    PaymentMadeByID            INT,
    Remarks                    NVARCHAR(500),
    IsActive                   BIT NOT NULL DEFAULT 1,
    CreatedBy                  INT NOT NULL,
    CreatedOn                  DATETIME NOT NULL DEFAULT GETDATE(),
    ModifiedBy                 INT,
    ModifiedOn                 DATETIME,
);
END
GO
-- Index for filtering by PurchaseDate
IF EXISTS (SELECT name FROM sys.indexes WHERE name = 'IX_PurchaseMaster_PurchaseDate' AND object_id = OBJECT_ID('dbo.tblPurchaseMaster'))
    DROP INDEX IX_PurchaseMaster_PurchaseDate ON dbo.tblPurchaseMaster;
GO
BEGIN
    CREATE NONCLUSTERED INDEX IX_PurchaseMaster_PurchaseDate ON dbo.tblPurchaseMaster (PurchaseDate);
END
GO

IF EXISTS (SELECT name FROM sys.indexes WHERE name = 'IX_PurchaseMaster_Date_Supplier' AND object_id = OBJECT_ID('dbo.tblPurchaseMaster'))
    DROP INDEX IX_PurchaseMaster_Date_Supplier ON dbo.tblPurchaseMaster;
GO
BEGIN
    CREATE NONCLUSTERED INDEX IX_PurchaseMaster_Date_Supplier ON dbo.tblPurchaseMaster (PurchaseDate, SupplierID) INCLUDE (BillNo, GrandTotal, PaymentStatusID);
END
GO

IF OBJECT_ID('dbo.tblPurchaseDetails', 'U') IS NOT NULL
    DROP TABLE dbo.tblPurchaseDetails;
GO
BEGIN
CREATE TABLE dbo.tblPurchaseDetails 
(
    PurchaseId           INT NOT NULL,
    SrNo                 INT NOT NULL, -- Line item number per invoice
    GoodsDescription     NVARCHAR(300) NOT NULL,
    Quantity             INT NOT NULL,
    UnitID               INT NOT NULL, -- FK to tblUnit
    UnitPrice            DECIMAL(18, 2) NOT NULL,
    Amount               DECIMAL(18, 2) NOT NULL, -- Quantity * UnitPrice
    IsActive             BIT NOT NULL DEFAULT 1,
    IsStockAvailable     BIT,
    CreatedBy            INT NOT NULL,
    CreatedOn            DATETIME NOT NULL DEFAULT GETDATE(),

    CONSTRAINT PK_tblPurchaseDetails PRIMARY KEY (PurchaseId, SrNo),
    CONSTRAINT FK_tblPurchaseDetails_PurchaseMaster FOREIGN KEY (PurchaseId)
        REFERENCES dbo.tblPurchaseMaster (PurchaseID)
);
END
GO
IF EXISTS (SELECT name FROM sys.indexes WHERE name = 'IX_PurchaseDetails_Stock' AND object_id = OBJECT_ID('dbo.tblPurchaseDetails'))
    DROP INDEX IX_PurchaseDetails_Stock ON dbo.tblPurchaseDetails;
GO
BEGIN
    CREATE NONCLUSTERED INDEX IX_PurchaseDetails_Stock ON dbo.tblPurchaseDetails (IsStockAvailable) INCLUDE (PurchaseId, SrNo, GoodsDescription, Quantity);
END
GO
