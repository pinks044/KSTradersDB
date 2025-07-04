IF OBJECT_ID('dbo.USP_ActiveInActiveBuyer', 'P') IS NOT NULL
    DROP PROCEDURE dbo.USP_ActiveInActiveBuyer;
GO

/*-----------------------------------------------------------------------------------------------------
    NAME               : USP_ActiveInActiveBuyer
    DESCRIPTION        : Updates the IsActive flag of a buyer (soft delete or re-activate).
    REMARKS            : Use to activate or deactivate buyer instead of physical delete.

    HISTORY
    Created By         : Pinkesh Patel
    Created On         : 27-May-2025
------------------------------------------------------------------------------------------------------*/
CREATE PROCEDURE dbo.USP_ActiveInActiveBuyer
    @Id         INT,
    @IsActive   BIT,
    @ModifiedBy INT
AS
BEGIN
    SET NOCOUNT ON;

    BEGIN TRY
        BEGIN TRAN;

        UPDATE dbo.tblBuyer
        SET 
            IsActive   = @IsActive
            ,ModifiedBy = @ModifiedBy
            ,ModifiedOn = GETDATE()
        WHERE Id = @Id;

        COMMIT TRAN;
        
        SELECT 1 AS StatusCode, CONCAT('Buyer has been ', CASE WHEN @IsActive = 1 THEN 'activated' ELSE 'deactivated' END, ' successfully.') AS Message;
    
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0
            ROLLBACK TRAN;

        DECLARE @Errormessage NVARCHAR(4000);
        DECLARE @Errorseverity INT;
        DECLARE @Errorstate INT;

        SELECT @Errormessage = 'Error detected while updating IsActive status of Buyer' + CHAR(13)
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