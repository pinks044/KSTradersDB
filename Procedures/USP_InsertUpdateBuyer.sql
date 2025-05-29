IF OBJECT_ID('dbo.USP_InsertUpdateBuyer', 'P') IS NOT NULL
    DROP PROCEDURE dbo.USP_InsertUpdateBuyer;
GO

/*-----------------------------------------------------------------------------------------------------
    NAME               : USP_InsertUpdateBuyer
    DESCRIPTION        : Inserts or updates a buyer record in tblBuyer.
    REMARKS            : If @Id is NULL or not found, inserts. Otherwise updates the existing buyer.

    HISTORY
    Created By         : Pinkesh Patel
    Created On         : 27-May-2025
------------------------------------------------------------------------------------------------------*/
CREATE PROCEDURE dbo.USP_InsertUpdateBuyer
    @Id               INT              = NULL
    ,@Name            NVARCHAR(200)
    ,@Address1        NVARCHAR(255)    = NULL
    ,@Address2        NVARCHAR(255)    = NULL
    ,@City            NVARCHAR(100)    = NULL
    ,@State           NVARCHAR(100)    = NULL
    ,@Country         NVARCHAR(100)    = NULL
    ,@Pincode         NVARCHAR(20)     = NULL
    ,@MobileNumber    NVARCHAR(20)     = NULL
    ,@AlternateNumber NVARCHAR(20)     = NULL
    ,@GSTNumber       NVARCHAR(50)     = NULL
    ,@Email           NVARCHAR(255)    = NULL
    ,@IsActive        BIT              = 1
    ,@CreatedBy       INT
AS
BEGIN
    SET NOCOUNT ON;

    BEGIN TRY
        BEGIN TRAN;

        IF EXISTS (SELECT 1 FROM dbo.tblBuyer WHERE Id = @Id)
        BEGIN
            -- Update existing buyer
            UPDATE dbo.tblBuyer
            SET
                Name             = @Name
                ,Address1         = @Address1
                ,Address2         = @Address2
                ,City             = @City
                ,State            = @State
                ,Country          = @Country
                ,Pincode          = @Pincode
                ,MobileNumber     = @MobileNumber
                ,AlternateNumber  = @AlternateNumber
                ,GSTNumber        = @GSTNumber
                ,Email            = @Email
                ,IsActive         = @IsActive
                ,ModifiedBy       = @CreatedBy
                ,ModifiedOn       = GETDATE()
            WHERE Id = @Id;
        END
        ELSE
        BEGIN
            -- Insert new buyer
            INSERT INTO dbo.tblBuyer (
                Name
                ,Address1
                ,Address2
                ,City
                ,State
                ,Country
                ,Pincode
                ,MobileNumber
                ,AlternateNumber
                ,GSTNumber
                ,Email
                ,IsActive
                ,CreatedBy
                ,CreatedOn
            )
            VALUES (
                @Name
                ,@Address1
                ,@Address2
                ,@City
                ,@State
                ,@Country
                ,@Pincode
                ,@MobileNumber
                ,@AlternateNumber
                ,@GSTNumber
                ,@Email
                ,1
                ,@CreatedBy
                ,GETDATE()
            );
        END

        COMMIT TRAN;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0
            ROLLBACK TRAN;

        DECLARE @Errormessage NVARCHAR(4000);
        DECLARE @Errorseverity INT;
        DECLARE @Errorstate INT;

        SELECT @Errormessage = 'Error detected while inserting or updating Buyer' + CHAR(13)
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