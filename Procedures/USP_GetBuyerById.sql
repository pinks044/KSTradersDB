IF OBJECT_ID('dbo.USP_GetBuyerById', 'P') IS NOT NULL
    DROP PROCEDURE dbo.USP_GetBuyerById;
GO

/*-----------------------------------------------------------------------------------------------------
    NAME               : USP_GetBuyerById
    DESCRIPTION        : Retrieves a buyer's details by ID.
    REMARKS            : Returns full buyer information for given Id.

    HISTORY
    Created By         : Pinkesh Patel
    Created On         : 27-May-2025
------------------------------------------------------------------------------------------------------*/
CREATE PROCEDURE dbo.USP_GetBuyerById
    @Id INT
AS
BEGIN
    SET NOCOUNT ON;

    BEGIN TRY
        SELECT 
            Id
            ,Name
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
            ,ModifiedBy
            ,ModifiedOn
        FROM dbo.tblBuyer
        WHERE Id = @Id;
    END TRY
    BEGIN CATCH
        DECLARE @Errormessage NVARCHAR(4000);
        DECLARE @Errorseverity INT;
        DECLARE @Errorstate INT;

        SELECT @Errormessage = 'Error detected while retrieving Buyer by ID' + CHAR(13)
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