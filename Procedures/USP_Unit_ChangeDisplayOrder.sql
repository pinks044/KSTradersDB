IF OBJECT_ID('dbo.USP_Unit_ChangeDisplayOrder', 'P') IS NOT NULL
    DROP PROCEDURE dbo.USP_Unit_ChangeDisplayOrder;
GO

/*-----------------------------------------------------------------------------------------------------
    NAME               : USP_Unit_ChangeDisplayOrder
    DESCRIPTION        : Updates the display order of units in tblUnit.
    REMARKS            : Use this procedure to reorder units using drag/drop or swap logic.

    HISTORY
    Created By         : Pinkesh Patel
    Created On         : 04-Jul-2025
------------------------------------------------------------------------------------------------------*/
CREATE PROCEDURE dbo.USP_Unit_ChangeDisplayOrder
    @UnitId        INT,        -- Required: Target UnitId
    @OldSeq        INT,        -- Required: Current DisplayOrder
    @NewSeq        INT,        -- Required: New DisplayOrder
    @ModifiedBy    INT         -- Required: User performing the update
AS
BEGIN
    SET NOCOUNT ON;

    BEGIN TRY
        BEGIN TRANSACTION;

        DECLARE @IncOrder INT;

        IF @NewSeq = 0
            SET @NewSeq = 1;

        IF @OldSeq > 0 AND @OldSeq <> @NewSeq
        BEGIN
            IF @OldSeq < @NewSeq
                SET @IncOrder = -1;
            ELSE
                SET @IncOrder = 1;

            -- Adjust other records between old and new positions
            UPDATE tblUnit
            SET DisplayOrder = DisplayOrder + @IncOrder
            WHERE
                ((@IncOrder = -1 AND DisplayOrder BETWEEN @OldSeq AND @NewSeq)
                 OR
                 (@IncOrder = 1 AND DisplayOrder BETWEEN @NewSeq AND @OldSeq))
                AND DisplayOrder <> @OldSeq;

            -- Set new display order to target unit
            UPDATE tblUnit
            SET 
                DisplayOrder = @NewSeq,
                ModifiedBy = @ModifiedBy,
                ModifiedOn = GETDATE()
            WHERE UnitId = @UnitId;
        END

        SELECT 1 AS [Status];

        COMMIT TRANSACTION;
    END TRY

    BEGIN CATCH
        IF @@TRANCOUNT > 0
            ROLLBACK TRANSACTION;

        DECLARE @Errormessage NVARCHAR(4000);
        DECLARE @Errorseverity INT;
        DECLARE @Errorstate INT;

        SELECT @Errormessage = 'Error detected while changing DisplayOrder in tblUnit.' + CHAR(13)
                             + CHAR(13) + 'Error line: ' + ISNULL(CAST(ERROR_LINE() AS VARCHAR(10)), '')
                             + CHAR(13) + 'Error procedure: ' + ISNULL(ERROR_PROCEDURE(), '')
                             + CHAR(13) + 'Error no.: ' + CAST(ERROR_NUMBER() AS VARCHAR(10))
                             + CHAR(13) + 'Error message: ' + ERROR_MESSAGE(),
               @Errorseverity = ERROR_SEVERITY(),
               @Errorstate = ERROR_STATE();

        RAISERROR (@Errormessage, @Errorseverity, @Errorstate);
    END CATCH
END;
GO
