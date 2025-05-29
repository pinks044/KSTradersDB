IF OBJECT_ID('dbo.USP_GetBuyers_FilterSortPage', 'P') IS NOT NULL
    DROP PROCEDURE dbo.USP_GetBuyers_FilterSortPage;
GO
/*-----------------------------------------------------------------------------------------------------
    NAME               : USP_GetBuyers_FilterSortPage
    DESCRIPTION        : Get Filter based buyer
    REMARKS            : 
	
    HISTORY
    Created By         : Pinkesh Patel
    Created On         : 27-May-2025
------------------------------------------------------------------------------------------------------*/
CREATE PROCEDURE dbo.USP_GetBuyers_FilterSortPage
    @SearchTerm NVARCHAR(100) = NULL,
    @IsActive BIT = NULL,
    @SortOrder NVARCHAR(50) = 'name_asc',
    @Page INT = 1,
    @PageSize INT = 10,
    @TotalCount INT OUTPUT
AS
BEGIN
    SET NOCOUNT ON;

    BEGIN TRY
        IF OBJECT_ID('tempdb..#FilteredBuyers') IS NOT NULL
            DROP TABLE #FilteredBuyers;

        -- Step 1: Filter data and insert into temp table
        SELECT *
        INTO #FilteredBuyers
        FROM dbo.tblBuyer
        WHERE
            (@IsActive IS NULL OR IsActive = @IsActive)
            AND (
                @SearchTerm IS NULL
                OR
                (
                    Name LIKE '%' + @SearchTerm + '%'
                    OR City LIKE '%' + @SearchTerm + '%'
                    OR State LIKE '%' + @SearchTerm + '%'
                    OR Email LIKE '%' + @SearchTerm + '%'
                    OR MobileNumber LIKE '%' + @SearchTerm + '%'
                    OR GSTNumber LIKE '%' + @SearchTerm + '%'
                )
            );

        -- Get total count before pagination
        SELECT @TotalCount = COUNT(*) FROM #FilteredBuyers;

        -- Step 2: Select paged, sorted results from temp table using ROW_NUMBER
        ;WITH OrderedBuyers AS (
            SELECT *,
                ROW_NUMBER() OVER (
                    ORDER BY
                        CASE WHEN @SortOrder = 'name_asc' THEN Name END ASC,
                        CASE WHEN @SortOrder = 'name_desc' THEN Name END DESC,
                        CASE WHEN @SortOrder = 'city_asc' THEN City END ASC,
                        CASE WHEN @SortOrder = 'city_desc' THEN City END DESC,
                        CASE WHEN @SortOrder = 'state_asc' THEN State END ASC,
                        CASE WHEN @SortOrder = 'state_desc' THEN State END DESC,
                        Name ASC -- fallback
                ) AS RowNum
            FROM #FilteredBuyers
        )
        SELECT 
            Id, Name, Address1, Address2, City, State, Country, Pincode, MobileNumber, AlternateNumber,
            GSTNumber, Email, IsActive, CreatedBy, CreatedOn, ModifiedBy, ModifiedOn
        FROM OrderedBuyers
        WHERE RowNum BETWEEN (@Page - 1) * @PageSize + 1 AND @Page * @PageSize;
    END TRY
    BEGIN CATCH
        DECLARE @Errormessage NVARCHAR(4000);
        DECLARE @Errorseverity INT;
        DECLARE @Errorstate INT;

        SELECT @Errormessage = 'Error detected while retrieving filtered buyers' + CHAR(13)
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
