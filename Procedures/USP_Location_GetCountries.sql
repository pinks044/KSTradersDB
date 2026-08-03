IF EXISTS (SELECT 1 FROM sys.objects WHERE type = 'P' AND name = 'USP_Location_GetCountries')
	DROP PROCEDURE dbo.USP_Location_GetCountries;
GO

/*-----------------------------------------------------------------------------------------------------
	NAME            : USP_Location_GetCountries
	DESCRIPTION     : Returns active countries for location dropdown.
	REMARKS         : Used by UI for Country list.

	HISTORY
	Created By      : Pinkesh Patel
	Created On      : 03-Aug-2026
------------------------------------------------------------------------------------------------------*/
CREATE PROCEDURE dbo.USP_Location_GetCountries
AS
BEGIN
	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

	SELECT
		CM.CountryId,
		CM.CountryName
	FROM dbo.tblCountryMaster CM
	WHERE CM.IsActive = 1
	ORDER BY CM.CountryName;
END;
GO