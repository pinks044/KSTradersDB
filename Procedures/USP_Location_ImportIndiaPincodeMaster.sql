IF EXISTS (SELECT 1 FROM sys.objects WHERE type = 'P' AND name = 'USP_Location_ImportIndiaPincodeMaster')
	DROP PROCEDURE dbo.USP_Location_ImportIndiaPincodeMaster;
GO

/*-----------------------------------------------------------------------------------------------------
	NAME            : USP_Location_ImportIndiaPincodeMaster
	DESCRIPTION     : Imports complete India pincode data from staging into tblCountryMaster/tblStateMaster/tblCityMaster/tblPincodeMaster.
	REMARKS         : Load dbo.tblIndiaPincodeStaging first, then run this procedure.

	HISTORY
	Created By      : Pinkesh Patel
	Created On      : 03-Aug-2026
------------------------------------------------------------------------------------------------------*/
CREATE PROCEDURE dbo.USP_Location_ImportIndiaPincodeMaster
AS
BEGIN
	SET NOCOUNT ON;

	BEGIN TRY
		BEGIN TRANSACTION;

		INSERT INTO dbo.tblCountryMaster (CountryName, CountryCode, Iso2Code, Iso3Code)
		SELECT DISTINCT
			IPS.CountryName,
			IPS.CountryCode,
			IPS.Iso2Code,
			IPS.Iso3Code
		FROM dbo.tblIndiaPincodeStaging IPS
		LEFT JOIN dbo.tblCountryMaster CM ON CM.CountryName = IPS.CountryName
		WHERE IPS.IsProcessed = 0
		  AND CM.CountryId IS NULL;

		INSERT INTO dbo.tblStateMaster (CountryId, StateName, StateCode)
		SELECT DISTINCT
			CM.CountryId,
			IPS.StateName,
			IPS.StateCode
		FROM dbo.tblIndiaPincodeStaging IPS
		INNER JOIN dbo.tblCountryMaster CM ON CM.CountryName = IPS.CountryName
		LEFT JOIN dbo.tblStateMaster SM ON SM.CountryId = CM.CountryId AND SM.StateName = IPS.StateName
		WHERE IPS.IsProcessed = 0
		  AND SM.StateId IS NULL;

		INSERT INTO dbo.tblCityMaster (StateId, CityName)
		SELECT DISTINCT
			SM.StateId,
			IPS.CityName
		FROM dbo.tblIndiaPincodeStaging IPS
		INNER JOIN dbo.tblCountryMaster CM ON CM.CountryName = IPS.CountryName
		INNER JOIN dbo.tblStateMaster SM ON SM.CountryId = CM.CountryId AND SM.StateName = IPS.StateName
		LEFT JOIN dbo.tblCityMaster CYM ON CYM.StateId = SM.StateId AND CYM.CityName = IPS.CityName
		WHERE IPS.IsProcessed = 0
		  AND CYM.CityId IS NULL;

		INSERT INTO dbo.tblPincodeMaster (CityId, Pincode)
		SELECT DISTINCT
			CYM.CityId,
			IPS.Pincode
		FROM dbo.tblIndiaPincodeStaging IPS
		INNER JOIN dbo.tblCountryMaster CM ON CM.CountryName = IPS.CountryName
		INNER JOIN dbo.tblStateMaster SM ON SM.CountryId = CM.CountryId AND SM.StateName = IPS.StateName
		INNER JOIN dbo.tblCityMaster CYM ON CYM.StateId = SM.StateId AND CYM.CityName = IPS.CityName
		LEFT JOIN dbo.tblPincodeMaster PM ON PM.CityId = CYM.CityId AND PM.Pincode = IPS.Pincode
		WHERE IPS.IsProcessed = 0
		  AND PM.PincodeId IS NULL;

		UPDATE dbo.tblIndiaPincodeStaging
		SET IsProcessed = 1
		WHERE IsProcessed = 0;

		COMMIT TRANSACTION;
	END TRY
	BEGIN CATCH
		IF @@TRANCOUNT > 0
			ROLLBACK TRANSACTION;

		THROW;
	END CATCH
END;
GO