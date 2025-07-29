/*-----------------------------------------------------------------------------------------------------
NAME               : Insert default transport handlers into tblTransportHandlerList
Description        : Inserts specific handlers by UsageType
                        1 = TransportReceivedByID
                        2 = TransportPaymentByID
                        3 = PaymentMadeByID

HISTORY
Created By         : Pinkesh Patel
Created On         : 16-Jul-2025
------------------------------------------------------------------------------------------------------*/

-- Drop and recreate table
IF OBJECT_ID('dbo.tblTransportHandlerList', 'U') IS NOT NULL
    DROP TABLE dbo.tblTransportHandlerList;

CREATE TABLE tblTransportHandlerList 
(
    ID          INT IDENTITY(1,1) PRIMARY KEY,
    Name        VARCHAR(200) NOT NULL,
    UsageType   INT NOT NULL, -- 1=TransportReceivedByID, 2=TransportPaymentByID, 3=PaymentMadeByID
    IsActive    BIT DEFAULT 1,
    CreatedBy   INT,
    CreatedOn   DATETIME DEFAULT GETDATE(),
    ModifiedBy  INT,
    ModifiedOn  DATETIME
);

-- Declare name list
DECLARE @Handlers TABLE (Name VARCHAR(200));
INSERT INTO @Handlers (Name)
VALUES 
('KSTraders'), 
('Dipak Patel'), 
('Kanaksinh Gohil'), 
('Suhash Patel'), 
('Ketan');

-- Insert for UsageType = 1
INSERT INTO tblTransportHandlerList (Name, UsageType, IsActive, CreatedBy, CreatedOn)
SELECT h.Name, 1, 1, 0, GETDATE()
FROM @Handlers h
WHERE NOT EXISTS (
    SELECT 1 FROM tblTransportHandlerList t 
    WHERE t.Name = h.Name AND t.UsageType = 1
);

-- Insert for UsageType = 2
INSERT INTO tblTransportHandlerList (Name, UsageType, IsActive, CreatedBy, CreatedOn)
SELECT h.Name, 2, 1, 0, GETDATE()
FROM @Handlers h
WHERE NOT EXISTS (
    SELECT 1 FROM tblTransportHandlerList t 
    WHERE t.Name = h.Name AND t.UsageType = 2
);

-- Insert for UsageType = 3
INSERT INTO tblTransportHandlerList (Name, UsageType, IsActive, CreatedBy, CreatedOn)
SELECT h.Name, 3, 1, 0, GETDATE()
FROM @Handlers h
WHERE NOT EXISTS (
    SELECT 1 FROM tblTransportHandlerList t 
    WHERE t.Name = h.Name AND t.UsageType = 3
);
