IF OBJECT_ID('dbo.USP_InsertOrUpdateSupplier', 'P') IS NOT NULL
    DROP PROCEDURE dbo.USP_InsertOrUpdateSupplier;
GO

/*-----------------------------------------------------------------------------------------------------
    NAME               : USP_InsertOrUpdateSupplier
    DESCRIPTION        : Inserts or updates supplier record based on @SupplierID input.
    REMARKS            : If @SupplierID = 0 or NULL, performs INSERT. Otherwise, performs UPDATE.
    
    HISTORY
    Created By         : Pinkesh Patel
    Created On         : 19-June-2025
------------------------------------------------------------------------------------------------------*/
CREATE PROCEDURE dbo.USP_InsertOrUpdateSupplier
    @SupplierID      INT OUTPUT,
    @SupplierName    NVARCHAR(200),
    @Address1        NVARCHAR(200) = NULL,
    @Address2        NVARCHAR(200) = NULL,
    @City            NVARCHAR(100) = NULL,
    @State           NVARCHAR(100) = NULL,
    @Zipcode         NVARCHAR(20) = NULL,
    @Country         NVARCHAR(100) = NULL,
    @PhoneNumber     NVARCHAR(20) = NULL,
    @MobileNo        NVARCHAR(20) = NULL,
    @Email           NVARCHAR(100) = NULL,
    @IsActive        BIT = 1,
    @ModifiedBy      INT
AS
BEGIN
    SET NOCOUNT ON;

    BEGIN TRY
        BEGIN TRAN;

        -- Insert
        IF ISNULL(@SupplierID, 0) = 0
        BEGIN
            INSERT INTO dbo.tblSupplier
            (
                SupplierName,
                Address1,
                Address2,
                City,
                State,
                Zipcode,
                Country,
                PhoneNumber,
                MobileNo,
                Email,
                IsActive,
                CreatedBy,
                CreatedOn
            )
            VALUES
            (
                @SupplierName,
                @Address1,
                @Address2,
                @City,
                @State,
                @Zipcode,
                @Country,
                @PhoneNumber,
                @MobileNo,
                @Email,
                @IsActive,
                @ModifiedBy,
                GETDATE()
            );

            SET @SupplierID = SCOPE_IDENTITY();
        END
        -- Update
        ELSE
        BEGIN
            UPDATE dbo.tblSupplier
            SET
                SupplierName   = @SupplierName,
                Address1       = @Address1,
                Address2       = @Address2,
                City           = @City,
                State          = @State,
                Zipcode        = @Zipcode,
                Country        = @Country,
                PhoneNumber    = @PhoneNumber,
                MobileNo       = @MobileNo,
                Email          = @Email,
                IsActive       = @IsActive,
                ModifiedBy     = @ModifiedBy,
                ModifiedOn     = GETDATE()
            WHERE SupplierID = @SupplierID;
        END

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
                'Error in USP_InsertOrUpdateSupplier: ' + CHAR(13) +
                'Line: ' + CAST(ERROR_LINE() AS VARCHAR) + CHAR(13) +
                'Procedure: ' + ISNULL(ERROR_PROCEDURE(), '') + CHAR(13) +
                'Message: ' + ERROR_MESSAGE(),
            @ErrorSeverity = ERROR_SEVERITY(),
            @ErrorState = ERROR_STATE();

        RAISERROR (@ErrorMessage, @ErrorSeverity, @ErrorState);
    END CATCH
END;
GO
