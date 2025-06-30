IF OBJECT_ID('dbo.usp_GetUnits', 'P') IS NOT NULL
    DROP PROCEDURE dbo.usp_GetUnits;
GO
/*-----------------------------------------------------------------------------------------------------
NAME               : usp_GetUnits
Description        : Retrieve all active units from tblUnit table
Remarks            : Returns UnitID and UnitName, ordered by UnitName

HISTORY
Created By         : Pinkesh Patel
Created On         : 31-May-2025
------------------------------------------------------------------------------------------------------*/
CREATE PROCEDURE dbo.usp_GetUnits
AS
BEGIN
    SET NOCOUNT ON;

    SELECT UnitID, Unit
    FROM dbo.tblUnit
    WHERE IsActive = 1 -- Assuming you have this column, remove if not
    ORDER BY DisplayOrder;
END
GO