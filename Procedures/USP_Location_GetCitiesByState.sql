IF EXISTS (SELECT 1 FROM sys.objects WHERE type = 'P' AND name = 'USP_Location_GetCitiesByState')
	DROP PROCEDURE dbo.USP_Location_GetCitiesByState;
GO

/*-----------------------------------------------------------------------------------------------------
	NAME            : USP_Location_GetCitiesByState
	DESCRIPTION     : Returns active cities by state.
	REMARKS         : Used by cascading City dropdown.

	HISTORY
	Created By      : Pinkesh Patel
	Created On      : 03-Aug-2026
------------------------------------------------------------------------------------------------------*/
CREATE PROCEDURE dbo.USP_Location_GetCitiesByState
	@StateId INT
AS
BEGIN
	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

	SELECT
		CYM.CityId,
		CYM.StateId,
		CYM.CityName
	FROM dbo.tblCityMaster CYM
	WHERE CYM.StateId = @StateId
	  AND CYM.IsActive = 1
	ORDER BY CYM.CityName;
END;
GO