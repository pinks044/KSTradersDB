IF OBJECT_ID('dbo.USP_Purchase_ActiveInActive', 'P') IS NOT NULL
    DROP PROCEDURE dbo.USP_Purchase_ActiveInActive;
GO

/*-----------------------------------------------------------------------------------------------------
    NAME               : USP_Purchase_ActiveInActive
    DESCRIPTION        : Activates or deactivates a purchase.
    REMARKS            : Only tblPurchaseMaster.IsActive is changed; line items are left untouched.

    HISTORY
    Created By         : Pinkesh Patel
    Created On         : 07-December-2026
------------------------------------------------------------------------------------------------------*/
CREATE PROCEDURE dbo.USP_Purchase_ActiveInActive
    @PurchaseID INT,
    @IsActive   BIT,
    @ModifiedBy INT
AS
BEGIN
    SET NOCOUNT ON;

    BEGIN TRY
        BEGIN TRAN;

        UPDATE dbo.tblPurchaseMaster
        SET
            IsActive   = @IsActive,
            ModifiedBy = @ModifiedBy,
            ModifiedOn = GETDATE()
        WHERE PurchaseID = @PurchaseID;

        COMMIT TRAN;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0
            ROLLBACK TRAN;
        THROW;
    END CATCH
END;
GO
