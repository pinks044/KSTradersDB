IF OBJECT_ID('dbo.USP_GetBuyerBySearchTerm', 'P') IS NOT NULL
    DROP PROCEDURE dbo.USP_GetBuyerBySearchTerm;
GO

/*-----------------------------------------------------------------------------------------------------
    NAME               : USP_GetBuyerBySearchTerm
    DESCRIPTION        : Searches buyers by search term in BuyerName, Address, City, State, or GSTNumber.
    REMARKS            : Returns BuyerId, BuyerName, concatenated FullAddress, MobileNumber, GSTNumber.
    
    HISTORY
    Created By         : Pinkesh Patel
    Created On         : 31-May-2025
------------------------------------------------------------------------------------------------------*/
CREATE PROCEDURE dbo.USP_GetBuyerBySearchTerm
    @SearchTerm NVARCHAR(100)
AS
BEGIN
    SET NOCOUNT ON;

    BEGIN TRY
        SELECT TOP 10
            Id,
            Name,
            -- Concatenate full address components
            RTRIM(
                ISNULL(Address1, '') + ', ' +
                ISNULL(Address2 + ', ', '') +
                ISNULL(City + ', ', '') +
                ISNULL(State + ', ', '') +
                ISNULL(Country + ', ', '') +
                ISNULL(Pincode, '')
            ) AS FullAddress,
            MobileNumber,
            GSTNumber
        FROM dbo.tblBuyer
        WHERE
            IsActive = 1 AND
            (
                Name LIKE '%' + @SearchTerm + '%' OR
                Address1 LIKE '%' + @SearchTerm + '%' OR
                Address2 LIKE '%' + @SearchTerm + '%' OR
                City LIKE '%' + @SearchTerm + '%' OR
                State LIKE '%' + @SearchTerm + '%' OR
                Country LIKE '%' + @SearchTerm + '%' OR
                Pincode LIKE '%' + @SearchTerm + '%' OR
                GSTNumber LIKE '%' + @SearchTerm + '%'
            )
        ORDER BY Name;
    END TRY
    BEGIN CATCH
        DECLARE @ErrorMessage NVARCHAR(4000),
                @ErrorSeverity INT,
                @ErrorState INT;

        SELECT
            @ErrorMessage = 
                'Error occurred in USP_GetBuyerBySearchTerm.' + CHAR(13) +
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
