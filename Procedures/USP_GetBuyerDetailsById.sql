IF OBJECT_ID('dbo.USP_GetBuyerDetailsById', 'P') IS NOT NULL
    DROP PROCEDURE dbo.USP_GetBuyerDetailsById;
GO

/*-----------------------------------------------------------------------------------------------------
    NAME               : USP_GetBuyerDetailsById
    DESCRIPTION        : Retrieves full buyer details by BuyerId including concatenated full address.
    REMARKS            : Returns BuyerId, BuyerName, FullAddress, MobileNumber, GSTNumber, and other fields.
    
    HISTORY
    Created By         : Pinkesh Patel
    Created On         : 31-May-2025
------------------------------------------------------------------------------------------------------*/
CREATE PROCEDURE dbo.USP_GetBuyerDetailsById
    @BuyerId INT
AS
BEGIN
    SET NOCOUNT ON;

    BEGIN TRY
        SELECT
            Id,
            Name,
            RTRIM(
                ISNULL(Address1, '') + ', ' +
                ISNULL(Address2 + ', ', '') +
                ISNULL(City + ', ', '') +
                ISNULL(State + ', ', '') +
                ISNULL(Country + ', ', '') +
                ISNULL(Pincode, '')
            ) AS FullAddress,
            MobileNumber,
            GSTNumber,
            Email,
            IsActive,
            CreatedOn,
            ModifiedOn
        FROM dbo.tblBuyer
        WHERE Id = @BuyerId;
    END TRY
    BEGIN CATCH
        DECLARE @ErrorMessage NVARCHAR(4000),
                @ErrorSeverity INT,
                @ErrorState INT;

        SELECT
            @ErrorMessage = 
                'Error occurred in USP_GetBuyerDetailsById.' + CHAR(13) +
                'Error Line: '       + ISNULL(CAST(ERROR_LINE() AS VARCHAR(10)), '') + CHAR(13) +
                'Error Procedure: '  + ISNULL(ERROR_PROCEDURE(), '') + CHAR(13) +
                'Error Number: '     + CAST(ERROR_NUMBER() AS VARCHAR(10)) + CHAR(13) +
                'Error Message: '    + ERROR_MESSAGE(),
            @ErrorSeverity = ERROR_SEVERITY(),
            @ErrorState = ERROR_STATE();

        RAISERROR(@ErrorMessage, @ErrorSeverity, @ErrorState);
    END CATCH
END;
GO
