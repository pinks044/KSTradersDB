/*-----------------------------------------------------------------------------------------------------
NAME               : Insert common units into tblUnit
Description        : Inserts common measurement units into tblUnit table if not already present

HISTORY
Created By         : Pinkesh Patel
Created On         : 31-May-2025
------------------------------------------------------------------------------------------------------*/

IF NOT EXISTS (SELECT 1 FROM dbo.tblUnit WHERE Unit = 'EA')
BEGIN
    INSERT INTO dbo.tblUnit (Unit, UnitDescription, IsActive, CreatedBy)
    VALUES ('EA', 'Each - single unit', 1, 1)
END

IF NOT EXISTS (SELECT 1 FROM dbo.tblUnit WHERE Unit = 'E')
BEGIN
    INSERT INTO dbo.tblUnit (Unit, UnitDescription, IsActive, CreatedBy)
    VALUES ('E', 'Each - single unit (short)', 1, 1)
END

IF NOT EXISTS (SELECT 1 FROM dbo.tblUnit WHERE Unit = 'EU')
BEGIN
    INSERT INTO dbo.tblUnit (Unit, UnitDescription, IsActive, CreatedBy)
    VALUES ('EU', 'European Unit', 1, 1)
END

IF NOT EXISTS (SELECT 1 FROM dbo.tblUnit WHERE Unit = 'KG')
BEGIN
    INSERT INTO dbo.tblUnit (Unit, UnitDescription, IsActive, CreatedBy)
    VALUES ('KG', 'Kilogram', 1, 1)
END

IF NOT EXISTS (SELECT 1 FROM dbo.tblUnit WHERE Unit = 'G')
BEGIN
    INSERT INTO dbo.tblUnit (Unit, UnitDescription, IsActive, CreatedBy)
    VALUES ('G', 'Gram', 1, 1)
END

IF NOT EXISTS (SELECT 1 FROM dbo.tblUnit WHERE Unit = 'L')
BEGIN
    INSERT INTO dbo.tblUnit (Unit, UnitDescription, IsActive, CreatedBy)
    VALUES ('L', 'Liter', 1, 1)
END

IF NOT EXISTS (SELECT 1 FROM dbo.tblUnit WHERE Unit = 'ML')
BEGIN
    INSERT INTO dbo.tblUnit (Unit, UnitDescription, IsActive, CreatedBy)
    VALUES ('ML', 'Milliliter', 1, 1)
END

IF NOT EXISTS (SELECT 1 FROM dbo.tblUnit WHERE Unit = 'BX')
BEGIN
    INSERT INTO dbo.tblUnit (Unit, UnitDescription, IsActive, CreatedBy)
    VALUES ('BX', 'Box', 1, 1)
END

IF NOT EXISTS (SELECT 1 FROM dbo.tblUnit WHERE Unit = 'PK')
BEGIN
    INSERT INTO dbo.tblUnit (Unit, UnitDescription, IsActive, CreatedBy)
    VALUES ('PK', 'Packet', 1, 1)
END

IF NOT EXISTS (SELECT 1 FROM dbo.tblUnit WHERE Unit = 'M')
BEGIN
    INSERT INTO dbo.tblUnit (Unit, UnitDescription, IsActive, CreatedBy)
    VALUES ('M', 'Meter', 1, 1)
END

IF NOT EXISTS (SELECT 1 FROM dbo.tblUnit WHERE Unit = 'CM')
BEGIN
    INSERT INTO dbo.tblUnit (Unit, UnitDescription, IsActive, CreatedBy)
    VALUES ('CM', 'Centimeter', 1, 1)
END

IF NOT EXISTS (SELECT 1 FROM dbo.tblUnit WHERE Unit = 'DZ')
BEGIN
    INSERT INTO dbo.tblUnit (Unit, UnitDescription, IsActive, CreatedBy)
    VALUES ('DZ', 'Dozen', 1, 1)
END
