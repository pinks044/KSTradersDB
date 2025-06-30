/*-----------------------------------------------------------------------------------------------------
NAME               : Insert common units into tblUnit
Description        : Inserts common measurement units into tblUnit table if not already present

HISTORY
Created By         : Pinkesh Patel
Created On         : 31-May-2025
------------------------------------------------------------------------------------------------------*/

IF NOT EXISTS (SELECT 1 FROM dbo.tblUnit WHERE Unit = 'EA')
BEGIN
    INSERT INTO dbo.tblUnit (Unit, UnitDescription, IsActive, CreatedBy,DisplayOrder)
    VALUES ('EA', 'Each - single unit', 1, 1,1)
END

IF NOT EXISTS (SELECT 1 FROM dbo.tblUnit WHERE Unit = 'E')
BEGIN
    INSERT INTO dbo.tblUnit (Unit, UnitDescription, IsActive, CreatedBy,DisplayOrder)
    VALUES ('E', 'Each - single unit (short)', 1, 1,2)
END

IF NOT EXISTS (SELECT 1 FROM dbo.tblUnit WHERE Unit = 'EU')
BEGIN
    INSERT INTO dbo.tblUnit (Unit, UnitDescription, IsActive, CreatedBy,DisplayOrder)
    VALUES ('EU', 'European Unit', 1, 1,3)
END

IF NOT EXISTS (SELECT 1 FROM dbo.tblUnit WHERE Unit = 'KG')
BEGIN
    INSERT INTO dbo.tblUnit (Unit, UnitDescription, IsActive, CreatedBy,DisplayOrder)
    VALUES ('KG', 'Kilogram', 1, 1,4)
END

IF NOT EXISTS (SELECT 1 FROM dbo.tblUnit WHERE Unit = 'G')
BEGIN
    INSERT INTO dbo.tblUnit (Unit, UnitDescription, IsActive, CreatedBy,DisplayOrder)
    VALUES ('G', 'Gram', 1, 1,5)
END

IF NOT EXISTS (SELECT 1 FROM dbo.tblUnit WHERE Unit = 'L')
BEGIN
    INSERT INTO dbo.tblUnit (Unit, UnitDescription, IsActive, CreatedBy,DisplayOrder)
    VALUES ('L', 'Liter', 1, 1,6)
END

IF NOT EXISTS (SELECT 1 FROM dbo.tblUnit WHERE Unit = 'ML')
BEGIN
    INSERT INTO dbo.tblUnit (Unit, UnitDescription, IsActive, CreatedBy,DisplayOrder)
    VALUES ('ML', 'Milliliter', 1, 1,7)
END

