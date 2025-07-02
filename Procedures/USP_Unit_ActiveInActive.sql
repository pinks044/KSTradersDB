IF EXISTS (SELECT 1 FROM sys.objects WHERE type = 'P' AND name = 'USP_Unit_ActiveInActive') 
    DROP PROCEDURE USP_Unit_ActiveInActive;
GO
/*-----------------------------------------------------------------------------------------------------
NAME               : USP_Unit_ActiveInActive
Description        : Created separate Procedure from single
Remarks            : 

HISTORY
Created By         : Pinkesh Patel
Created On         : 30-Jun-2025

Last Modified By   : N.A.
Last modified On   : N.A.
Modification Reason: N.A.

*/-----------------------------------------------------------------------------------------------------
CREATE PROCEDURE [dbo].[USP_Unit_ActiveInActive]
	 @UnitID			INT	--Mandetory to pass
	,@IsActive			BIT	--Mandetory to pass
	,@LoggedInUserId	INT --Mandetory to pass
AS
BEGIN
	BEGIN TRY
		BEGIN TRANSACTION
			
			DECLARE @Status TINYINT = 0

			;WITH CTE1
			AS
			(
				SELECT 					
					CASE 
						WHEN @IsActive = 0 THEN 0 
						WHEN @IsActive = 1 THEN ISNULL(MAX(DisplayOrder),0) + 1
					END AS NewDisplayOrder
				FROM tblUnit
				WHERE IsActive = 1
			)			
			UPDATE TA
			SET 
				 DisplayOrder = NewDisplayOrder
				,IsActive = @IsActive
				,ModifiedBy = @LoggedInUserId
				,ModifiedOn = GETDATE()
			FROM tblUnit AS TA
			JOIN CTE1 ON TA.UnitId = @UnitID

			IF @IsActive = 0
			BEGIN
				;WITH CTE2
				AS
				(
					SELECT
						 UnitID
						,ROW_NUMBER() OVER (ORDER BY DisplayOrder) AS NewDisplayOrder
					FROM tblUnit
					WHERE IsActive = 1
				)
				UPDATE TA
				SET DisplayOrder = NewDisplayOrder
				FROM tblUnit AS TA
				JOIN CTE2 ON CTE2.UnitID = TA.UnitID
			
			END

			SET @Status = 1
				
			SELECT @Status AS [Status]

		COMMIT TRANSACTION
	END TRY
	
	BEGIN CATCH
		DECLARE @Errormessage Nvarchar(4000)	-- message text.
		DECLARE @Errorseverity Int				-- severity.
		DECLARE @Errorstate Int					-- state.

		If @@Error <> 0 --//rollback in case of Error & return the Error code
		BEGIN
			ROLLBACK TRANSACTION
			SELECT 0 As [Status], 0 AS ID
			-------------------------------------------------------------------------------------------------------------
			/*in case any Error occoured*/
			SELECT @Errormessage = 'Error detected while Active / InActive Unit Master' + CHAR(13)
								+ CHAR(13) + 'Error line: ' + IsNull(Cast(Error_Line() AS VARCHAR(10)),'')
								+ CHAR(13) + 'Error procedure: ' + IsNull(Cast(Error_Procedure() AS VARCHAR(100)),'')
								+ CHAR(13) + 'Error no.: ' + IsNull(Cast(Error_Number() AS VARCHAR(10)),'')
								+ CHAR(13) + 'Error message: ' + IsNull(Cast(Error_Message() AS VARCHAR(MAX)),'')
					,@Errorseverity = Error_severity()
					,@Errorstate = Error_state()

			RAISERROR (@Errormessage, @Errorseverity, @Errorstate )
			-------------------------------------------------------------------------------------------------------------
		END
	END CATCH
END
