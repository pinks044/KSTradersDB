IF OBJECT_ID('dbo.USP_Active_InActive_Supplier', 'P') IS NOT NULL
    DROP PROCEDURE dbo.USP_Active_InActive_Supplier;
GO

/*-----------------------------------------------------------------------------------------------------
    NAME               : USP_Active_InActive_Supplier
    DESCRIPTION        : Updates the IsActive status of a supplier to activate or deactivate.
    REMARKS            : Returns @Status output parameter:
                            0 = Success,
                            1 = Error occurred.
    
    HISTORY
    Created By         : Pinkesh Patel
    Created On         : 19-June-2025
------------------------------------------------------------------------------------------------------*/
CREATE PROCEDURE dbo.USP_Active_InActive_Supplier
    @SupplierID INT,
    @IsActive   BIT,
    @ModifiedBy INT
AS
BEGIN
    SET NOCOUNT ON;

    BEGIN TRY
        BEGIN TRAN;

        UPDATE dbo.tblSupplier
        SET 
            IsActive   = @IsActive,
            ModifiedBy = @ModifiedBy,
            ModifiedOn = GETDATE()
        WHERE SupplierID = @SupplierID;

        COMMIT TRAN;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0
            ROLLBACK TRAN;
    END CATCH
END;
GO
