IF OBJECT_ID('dbo.USP_ActiveInActiveInvoice', 'P') IS NOT NULL
    DROP PROCEDURE dbo.USP_ActiveInActiveInvoice;
GO

/*-----------------------------------------------------------------------------------------------------
    NAME               : USP_ActiveInActiveInvoice
    DESCRIPTION        : Updates the IsActive flag of an invoice and its details (soft delete or re-activate).
    REMARKS            : Use to activate or deactivate both master and related detail records.

    HISTORY
    Created By         : Pinkesh Patel
    Created On         : 29-May-2025
------------------------------------------------------------------------------------------------------*/
CREATE PROCEDURE dbo.USP_ActiveInActiveInvoice
    @InvoiceId  INT,
    @IsActive   BIT,
    @ModifiedBy INT
AS
BEGIN
    SET NOCOUNT ON;

    BEGIN TRY
        BEGIN TRAN;

        -- Update Invoice Master
        UPDATE dbo.tblInvoicesMaster
        SET 
            IsActive   = @IsActive,
            ModifiedBy = @ModifiedBy,
            ModifiedOn = GETDATE()
        WHERE InvoiceId = @InvoiceId;

        -- Update Invoice Details
        UPDATE dbo.tblInvoicesDetails
        SET 
            IsActive   = @IsActive,
            CreatedBy = @ModifiedBy,
            Createdon = GETDATE()
        WHERE InvoiceId = @InvoiceId;

        COMMIT TRAN;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0
            ROLLBACK TRAN;

        DECLARE @ErrorMessage NVARCHAR(4000);
        DECLARE @ErrorSeverity INT;
        DECLARE @ErrorState INT;

        SELECT 
            @ErrorMessage = 
                'Error while updating IsActive status for Invoice and its details' + CHAR(13) + CHAR(13) +
                'Error Line: '       + ISNULL(CAST(ERROR_LINE() AS VARCHAR(10)), '') + CHAR(13) +
                'Error Procedure: '  + ISNULL(ERROR_PROCEDURE(), '') + CHAR(13) +
                'Error Number: '     + CAST(ERROR_NUMBER() AS VARCHAR(10)) + CHAR(13) +
                'Error Message: '    + ERROR_MESSAGE(),
            @ErrorSeverity = ERROR_SEVERITY(),
            @ErrorState    = ERROR_STATE();

        RAISERROR (@ErrorMessage, @ErrorSeverity, @ErrorState);
    END CATCH
END;
GO
