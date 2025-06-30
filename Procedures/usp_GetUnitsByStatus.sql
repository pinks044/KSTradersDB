IF OBJECT_ID('dbo.usp_GetUnitsByStatus', 'P') IS NOT NULL
    DROP PROCEDURE dbo.usp_GetUnitsByStatus;
GO
/*-----------------------------------------------------------------------------------------------------
NAME               : usp_GetUnitsByStatus
Description        : Retrieve all units from tblUnit table
Remarks            : Returns UnitID and UnitName

HISTORY
Created By         : Pinkesh Patel
Created On         : 31-May-2025
------------------------------------------------------------------------------------------------------*/
CREATE PROCEDURE [dbo].[usp_GetUnitsByStatus]
    @IsActive BIT
AS
BEGIN
    SELECT
        UnitId,
        Unit AS UnitName,
        UnitDescription,
        DisplayOrder As SequenceNo,
        IsActive
    FROM
        tblUnit
    WHERE
        IsActive = @IsActive
    ORDER BY DisplayOrder
END
