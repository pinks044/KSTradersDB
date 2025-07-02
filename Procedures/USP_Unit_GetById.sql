IF EXISTS (SELECT * FROM sys.objects WHERE name = 'USP_Unit_GetById' AND type = 'P')
    DROP PROCEDURE USP_Unit_GetById
GO

/*-----------------------------------------------------------------------------------------------------
NAME               : USP_Unit_GetById
Description        : Get a single Unit by UnitID
Remarks            : Used for Edit functionality in Master Maintenance

HISTORY
Created By         : Pinkesh Patel
Created On         : 02-Jul-2025

Last Modified By   : N.A.
Last Modified On   : N.A.
Modification Reason: N.A.

EXEC USP_Unit_GetById @UnitID = 1002
-----------------------------------------------------------------------------------------------------*/
CREATE PROCEDURE USP_Unit_GetById
    @UnitID INT
AS
BEGIN
    BEGIN TRY
        -- Return unit details
        SELECT TOP 1
            UnitID,
            Unit AS UnitName,
            UnitDescription,
            DisplayOrder,
            IsActive,
            CreatedBy,
            CreatedOn,
            ModifiedBy,
            ModifiedOn
        FROM tblUnit
        WHERE UnitID = @UnitID
    END TRY

    BEGIN CATCH
        DECLARE @Errormessage NVARCHAR(4000),
                @Errorseverity INT,
                @Errorstate INT

        -- Log or throw the error
        SELECT @Errormessage = 'Error while fetching Unit by ID.' + CHAR(13)
                             + 'Error Line: ' + CAST(ERROR_LINE() AS VARCHAR)
                             + ', Procedure: ' + ISNULL(ERROR_PROCEDURE(), '')
                             + ', Number: ' + CAST(ERROR_NUMBER() AS VARCHAR)
                             + ', Message: ' + ERROR_MESSAGE(),
               @Errorseverity = ERROR_SEVERITY(),
               @Errorstate = ERROR_STATE()

        RAISERROR(@Errormessage, @Errorseverity, @Errorstate)
    END CATCH
END
GO
