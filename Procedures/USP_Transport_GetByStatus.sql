IF OBJECT_ID('dbo.USP_Transport_GetByStatus', 'P') IS NOT NULL
    DROP PROCEDURE dbo.USP_Transport_GetByStatus;
GO
/*-----------------------------------------------------------------------------------------------------
NAME               : USP_Transport_GetByStatus
Description        : Retrieve all transports from tblTransport table based on active/inactive status
Remarks            : Returns TransportId, TransportName, contact and address details

HISTORY
Created By         : Pinkesh Patel
Created On         : 04-Jul-2025
------------------------------------------------------------------------------------------------------*/
CREATE PROCEDURE [dbo].[USP_Transport_GetByStatus]
    @IsActive BIT
AS
BEGIN
    SET NOCOUNT ON;

    BEGIN TRY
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
            DisplayOrder AS SequenceNo,
            IsActive
        FROM
            dbo.tblTransport
        WHERE
            IsActive = @IsActive
        ORDER BY
            DisplayOrder;
    END TRY
    BEGIN CATCH
        DECLARE @ErrMsg NVARCHAR(4000), @ErrSeverity INT, @ErrState INT;
        SELECT 
            @ErrMsg = ERROR_MESSAGE(),
            @ErrSeverity = ERROR_SEVERITY(),
            @ErrState = ERROR_STATE();
        RAISERROR(@ErrMsg, @ErrSeverity, @ErrState);
    END CATCH
END
GO
