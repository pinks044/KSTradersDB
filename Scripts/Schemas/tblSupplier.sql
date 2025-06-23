/*-----------------------------------------------------------------------------------------------------
NAME               : tblSupplier
Description        : 
Remarks            : 

HISTORY
Created By         : Pinkesh Patel
Created On         : 25-May-2025
------------------------------------------------------------------------------------------------------*/
IF OBJECT_ID('dbo.tblSupplier', 'U') IS NOT NULL
    DROP TABLE dbo.tblSupplier;
GO
BEGIN
    CREATE TABLE tblSupplier 
    (
        SupplierID 			INT 			PRIMARY KEY IDENTITY(1,1)
        ,SupplierName 		NVARCHAR(200) 	NOT NULL
        ,Address1 			NVARCHAR(200) 	NULL
        ,Address2 			NVARCHAR(200) 	NULL
        ,City 				NVARCHAR(100) 	NULL
        ,State 				NVARCHAR(100) 	NULL
        ,Zipcode 			NVARCHAR(20)  	NULL
        ,Country 			NVARCHAR(100) 	NULL
        ,PhoneNumber 		NVARCHAR(20) 	NULL
        ,MobileNo 			NVARCHAR(20) 	NULL
        ,Email 				NVARCHAR(100) 	NULL
        ,IsActive 			BIT 			NOT NULL DEFAULT 1
        ,CreatedBy 			INT 			NOT NULL
        ,CreatedOn 			DATETIME 		NOT NULL DEFAULT GETDATE()
        ,ModifiedBy 		INT 			NULL
        ,ModifiedOn 		DATETIME 		NULL
    )
END
GO