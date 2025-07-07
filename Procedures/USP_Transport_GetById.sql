IF EXISTS (SELECT * FROM sys.objects WHERE name = 'USP_Transport_GetById' AND type = 'P')
    DROP PROCEDURE USP_Transport_GetById;
GO

/*-----------------------------------------------------------------------------------------------------
NAME               : USP_Transport_GetById
Description        : Get a single Transport by TransportID
Remarks            : Used for Edit functionality in Master Maintenance

HISTORY
Created By         : Pinkesh Patel
Created On         : 04-Jul-2025

Last Modified By   : N.A.
Last Modified On   : N.A.
Modification Reason: N.A.

EXEC USP_Transport_GetById @TransportID = 1001
-----------------------------------------------------------------------------------------------------*/
CREATE PROCEDURE USP_Transport_GetById
    @TransportID INT
AS
BEGIN
    BEGIN TRY
        -- Return transport details
        SELECT 
            TransportId,
            TransportName,
            ContactPerson,
            MobileNumber,
            Email,
            AddressLine1,
            AddressLine2,
            City,
            State,
            Pincode,
            Country,
            DisplayOrder,
            IsActive,
            CreatedBy,
            CreatedOn,
            ModifiedBy,
            ModifiedOn
        FROM tblTransport
        WHERE TransportId = @TransportID;
    END TRY

    BEGIN CATCH
        DECLARE @Errormessage NVARCHAR(4000),
                @Errorseverity INT,
                @Errorstate INT;

        SELECT @Errormessage = 'Error while fetching Transport by ID.' + CHAR(13)
                             + 'Error Line: ' + CAST(ERROR_LINE() AS VARCHAR)
                             + ', Procedure: ' + ISNULL(ERROR_PROCEDURE(), '')
                             + ', Number: ' + CAST(ERROR_NUMBER() AS VARCHAR)
                             + ', Message: ' + ERROR_MESSAGE(),
               @Errorseverity = ERROR_SEVERITY(),
               @Errorstate = ERROR_STATE();

        RAISERROR(@Errormessage, @Errorseverity, @Errorstate);
    END CATCH
END
GO
