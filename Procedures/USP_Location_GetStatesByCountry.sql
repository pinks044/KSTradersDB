IF EXISTS (SELECT 1 FROM sys.objects WHERE type = 'P' AND name = 'USP_Location_GetStatesByCountry')
	DROP PROCEDURE dbo.USP_Location_GetStatesByCountry;
GO

/*-----------------------------------------------------------------------------------------------------
	NAME            : USP_Location_GetStatesByCountry
	DESCRIPTION     : Returns active states by country.
	REMARKS         : Used by cascading State dropdown.

	HISTORY
	Created By      : Pinkesh Patel
	Created On      : 03-Aug-2026
------------------------------------------------------------------------------------------------------*/
CREATE PROCEDURE dbo.USP_Location_GetStatesByCountry
	@CountryId INT
AS
BEGIN
	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

	SELECT
		SM.StateId,
		SM.CountryId,
		SM.StateName
	FROM dbo.tblStateMaster SM
	WHERE SM.CountryId = @CountryId
	  AND SM.IsActive = 1
	ORDER BY SM.StateName;
END;
GO