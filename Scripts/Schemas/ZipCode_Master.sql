/*
Created On : Aug 03 2026
Created By : Pinkesh Patel
Remark     : Location master tables and procedures for Country, State, City, and India Pincode.
*/

IF OBJECT_ID('dbo.tblPincodeMaster', 'U') IS NULL
BEGIN
	CREATE TABLE dbo.tblPincodeMaster
	(
		PincodeId INT IDENTITY(1,1) PRIMARY KEY,
		CityId INT NOT NULL,
		Pincode NVARCHAR(10) NOT NULL,
		IsActive BIT NOT NULL CONSTRAINT DF_PincodeMaster_IsActive DEFAULT (1),
		CONSTRAINT UQ_PincodeMaster_Pincode_City UNIQUE (Pincode, CityId)
	);
END;
GO

IF OBJECT_ID('dbo.tblCityMaster', 'U') IS NULL
BEGIN
	CREATE TABLE dbo.tblCityMaster
	(
		CityId INT IDENTITY(1,1) PRIMARY KEY,
		StateId INT NOT NULL,
		CityName NVARCHAR(100) NOT NULL,
		IsActive BIT NOT NULL CONSTRAINT DF_CityMaster_IsActive DEFAULT (1),
		CONSTRAINT UQ_CityMaster_State_City UNIQUE (StateId, CityName)
	);
END;
GO

IF OBJECT_ID('dbo.tblStateMaster', 'U') IS NULL
BEGIN
	CREATE TABLE dbo.tblStateMaster
	(
		StateId INT IDENTITY(1,1) PRIMARY KEY,
		CountryId INT NOT NULL,
		StateName NVARCHAR(100) NOT NULL,
		StateCode NVARCHAR(10) NULL,
		IsActive BIT NOT NULL CONSTRAINT DF_StateMaster_IsActive DEFAULT (1),
		CONSTRAINT UQ_StateMaster_Country_State UNIQUE (CountryId, StateName)
	);
END;
GO

IF OBJECT_ID('dbo.tblCountryMaster', 'U') IS NULL
BEGIN
	CREATE TABLE dbo.tblCountryMaster
	(
		CountryId INT IDENTITY(1,1) PRIMARY KEY,
		CountryName NVARCHAR(100) NOT NULL,
		CountryCode NVARCHAR(10) NULL,
		Iso2Code NVARCHAR(2) NULL,
		Iso3Code NVARCHAR(3) NULL,
		IsActive BIT NOT NULL CONSTRAINT DF_CountryMaster_IsActive DEFAULT (1),
		CONSTRAINT UQ_CountryMaster_CountryName UNIQUE (CountryName)
	);
END;
GO

IF NOT EXISTS (SELECT 1 FROM sys.foreign_keys WHERE name = 'FK_StateMaster_CountryMaster')
BEGIN
	ALTER TABLE dbo.tblStateMaster
	ADD CONSTRAINT FK_StateMaster_CountryMaster
	FOREIGN KEY (CountryId) REFERENCES dbo.tblCountryMaster(CountryId);
END;
GO

IF NOT EXISTS (SELECT 1 FROM sys.foreign_keys WHERE name = 'FK_CityMaster_StateMaster')
BEGIN
	ALTER TABLE dbo.tblCityMaster
	ADD CONSTRAINT FK_CityMaster_StateMaster
	FOREIGN KEY (StateId) REFERENCES dbo.tblStateMaster(StateId);
END;
GO

IF NOT EXISTS (SELECT 1 FROM sys.foreign_keys WHERE name = 'FK_PincodeMaster_CityMaster')
BEGIN
	ALTER TABLE dbo.tblPincodeMaster
	ADD CONSTRAINT FK_PincodeMaster_CityMaster
	FOREIGN KEY (CityId) REFERENCES dbo.tblCityMaster(CityId);
END;
GO

-- Indexes
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'IX_CountryMaster_IsActive' AND object_id = OBJECT_ID('dbo.tblCountryMaster'))
	CREATE NONCLUSTERED INDEX IX_CountryMaster_IsActive ON dbo.tblCountryMaster(IsActive);
GO

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'IX_StateMaster_CountryId_IsActive' AND object_id = OBJECT_ID('dbo.tblStateMaster'))
	CREATE NONCLUSTERED INDEX IX_StateMaster_CountryId_IsActive ON dbo.tblStateMaster(CountryId, IsActive);
GO

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'IX_CityMaster_StateId_IsActive' AND object_id = OBJECT_ID('dbo.tblCityMaster'))
	CREATE NONCLUSTERED INDEX IX_CityMaster_StateId_IsActive ON dbo.tblCityMaster(StateId, IsActive);
GO

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'IX_PincodeMaster_Pincode_IsActive' AND object_id = OBJECT_ID('dbo.tblPincodeMaster'))
	CREATE NONCLUSTERED INDEX IX_PincodeMaster_Pincode_IsActive ON dbo.tblPincodeMaster(Pincode, IsActive);
GO

IF NOT EXISTS (SELECT 1 FROM dbo.tblCountryMaster WHERE CountryName = 'India')
BEGIN
	INSERT INTO dbo.tblCountryMaster (CountryName, CountryCode, Iso2Code, Iso3Code)
	VALUES ('India', '+91', 'IN', 'IND');
END;
GO

IF OBJECT_ID('dbo.tblIndiaPincodeStaging', 'U') IS NULL
BEGIN
	CREATE TABLE dbo.tblIndiaPincodeStaging
	(
		StagingId BIGINT IDENTITY(1,1) PRIMARY KEY,
		Pincode NVARCHAR(10) NOT NULL,
		StateName NVARCHAR(100) NOT NULL,
		StateCode NVARCHAR(10) NULL,
		CityName NVARCHAR(100) NOT NULL,
		CountryName NVARCHAR(100) NOT NULL DEFAULT ('India'),
		CountryCode NVARCHAR(10) NULL,
		Iso2Code NVARCHAR(2) NULL,
		Iso3Code NVARCHAR(3) NULL,
		IsProcessed BIT NOT NULL DEFAULT (0),
		CreatedOn DATETIME NOT NULL DEFAULT GETDATE()
	);
END;
GO
