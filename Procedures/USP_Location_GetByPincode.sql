IF EXISTS (SELECT 1 FROM sys.objects WHERE type = 'P' AND name = 'USP_Location_GetByPincode')
	DROP PROCEDURE dbo.USP_Location_GetByPincode;
GO

/*-----------------------------------------------------------------------------------------------------
	NAME            : USP_Location_GetByPincode
	DESCRIPTION     : Returns Country, State and City for a given pincode.
	REMARKS         : Used to auto-populate location fields from pincode.

	HISTORY
	Created By      : Pinkesh Patel
	Created On      : 03-Aug-2026
------------------------------------------------------------------------------------------------------*/
CREATE PROCEDURE dbo.USP_Location_GetByPincode
	@Pincode NVARCHAR(10)
AS
BEGIN
	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

	SELECT TOP (1)
		PM.Pincode,
		CM.CountryId,
		CM.CountryName,
		SM.StateId,
		SM.StateName,
		CYM.CityId,
		CYM.CityName
	FROM dbo.tblPincodeMaster PM
	INNER JOIN dbo.tblCityMaster CYM ON CYM.CityId = PM.CityId AND CYM.IsActive = 1
	INNER JOIN dbo.tblStateMaster SM ON SM.StateId = CYM.StateId AND SM.IsActive = 1
	INNER JOIN dbo.tblCountryMaster CM ON CM.CountryId = SM.CountryId AND CM.IsActive = 1
	WHERE PM.Pincode = @Pincode
	  AND PM.IsActive = 1;
END;
GO