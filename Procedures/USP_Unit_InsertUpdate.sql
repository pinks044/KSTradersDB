IF EXISTS (SELECT * FROM sys.objects WHERE name = 'USP_Unit_InsertUpdate')
    DROP PROCEDURE USP_Unit_InsertUpdate
GO
/*-----------------------------------------------------------------------------------------------------
NAME               : USP_Unit_InsertUpdate
Description        : Created Procedure for Insert/Update Unit
Remarks            : 

HISTORY
Created By         : Pinkesh Patel
Created On         : 30-Jun-2025

Last Modified By   : N.A.
Last modified On   : N.A.
Modification Reason: N.A.

*/-----------------------------------------------------------------------------------------------------
CREATE PROCEDURE USP_Unit_InsertUpdate
     @UnitID           INT = NULL         -- Optional for Insert; Required for Update
    ,@UnitName         VARCHAR(100)       -- Required
    ,@UnitDescription  VARCHAR(1000) = NULL
    ,@LoggedInUserId   INT                -- Required
AS
BEGIN
    BEGIN TRY
        BEGIN TRANSACTION;

        DECLARE @Status INT = 0;

        IF ISNULL(@UnitID, 0) = 0
        BEGIN
            -- INSERT Logic
            IF NOT EXISTS (SELECT 1 FROM tblUnit WHERE Unit = @UnitName)
            BEGIN
                DECLARE @MaxSequence INT;
                SELECT @MaxSequence = ISNULL(MAX(DisplayOrder), 0) + 1 FROM tblUnit;

                INSERT INTO tblUnit (
                    Unit, UnitDescription, DisplayOrder, IsActive,
                    CreatedBy, CreatedOn
                )
                VALUES (
                    @UnitName, @UnitDescription, @MaxSequence, 1,
                    @LoggedInUserId, GETDATE()
                );

                SET @UnitID = SCOPE_IDENTITY();
                SET @Status = 1; -- Inserted
            END
            ELSE IF EXISTS (SELECT 1 FROM tblUnit WHERE Unit = @UnitName AND IsActive = 0)
                SET @Status = 2; -- Duplicate Inactive
            ELSE
                SET @Status = 3; -- Duplicate Active
        END
        ELSE
        BEGIN
            -- UPDATE Logic
            IF NOT EXISTS (
                SELECT 1 FROM tblUnit 
                WHERE Unit = @UnitName 
                  AND UnitID <> @UnitID
            )
            BEGIN
                UPDATE tblUnit
                SET Unit = @UnitName,
                    UnitDescription = @UnitDescription,
                    ModifiedBy = @LoggedInUserId,
                    ModifiedOn = GETDATE()
                WHERE UnitID = @UnitID;

                SET @Status = 1; -- Updated
            END
            ELSE IF EXISTS (
                SELECT 1 FROM tblUnit 
                WHERE Unit = @UnitName 
                  AND UnitID <> @UnitID 
                  AND IsActive = 0
            )
                SET @Status = 2; -- Duplicate Inactive
            ELSE
                SET @Status = 3; -- Duplicate Active
        END

        SELECT @UnitID AS UnitId, @Status AS [Status];

        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        ROLLBACK TRANSACTION;

        DECLARE @Errormessage NVARCHAR(4000);
        SET @Errormessage = 'Error in USP_Unit_InsertUpdate: ' + CHAR(13) +
                            'Line: ' + CAST(ERROR_LINE() AS VARCHAR) + CHAR(13) +
                            'Procedure: ' + ISNULL(ERROR_PROCEDURE(), '') + CHAR(13) +
                            'Number: ' + CAST(ERROR_NUMBER() AS VARCHAR) + CHAR(13) +
                            'Message: ' + ERROR_MESSAGE();

        RAISERROR(@Errormessage, 16, 1);
    END CATCH
END
GO
