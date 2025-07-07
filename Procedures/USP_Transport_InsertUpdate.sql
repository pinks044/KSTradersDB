IF EXISTS (SELECT * FROM sys.objects WHERE name = 'USP_Transport_InsertUpdate')
    DROP PROCEDURE USP_Transport_InsertUpdate
GO
/*-----------------------------------------------------------------------------------------------------
NAME               : USP_Transport_InsertUpdate
Description        : Created Procedure for Insert/Update Transport
Remarks            : Handles both insert and update operations for the Transport table with duplicate checks.

HISTORY
Created By         : Pinkesh Patel
Created On         : 04-Jul-2025

Last Modified By   : N.A.
Last modified On   : N.A.
Modification Reason: N.A.

-----------------------------------------------------------------------------------------------------*/
CREATE PROCEDURE USP_Transport_InsertUpdate
     @TransportId     INT = NULL              -- Optional for Insert; Required for Update
    ,@TransportName   NVARCHAR(200)           -- Required
    ,@ContactPerson   NVARCHAR(100) = NULL
    ,@MobileNumber    NVARCHAR(20)  = NULL
    ,@Email           NVARCHAR(100) = NULL
    ,@AddressLine1    NVARCHAR(200) = NULL
    ,@AddressLine2    NVARCHAR(200) = NULL
    ,@City            NVARCHAR(100) = NULL
    ,@State           NVARCHAR(100) = NULL
    ,@Pincode         NVARCHAR(10)  = NULL
    ,@Country         NVARCHAR(100) = NULL
    ,@LoggedInUserId  INT                    -- Required
AS
BEGIN
    BEGIN TRY
        BEGIN TRANSACTION;

        DECLARE @Status INT = 0;

        IF ISNULL(@TransportId, 0) = 0
        BEGIN
            -- INSERT Logic
            IF NOT EXISTS (SELECT 1 FROM tblTransport WHERE TransportName = @TransportName)
            BEGIN
                DECLARE @MaxDisplayOrder INT;
                SELECT @MaxDisplayOrder = ISNULL(MAX(DisplayOrder), 0) + 1 FROM tblTransport;

                INSERT INTO tblTransport 
                (
                    TransportName
                    , ContactPerson
                    , MobileNumber
                    , Email
                    , AddressLine1
                    , AddressLine2
                    , City
                    , State
                    , Pincode
                    , Country
                    , DisplayOrder
                    , IsActive
                    , CreatedBy
                    , CreatedOn
                )
                VALUES 
                (
                    @TransportName
                    , @ContactPerson
                    , @MobileNumber
                    , @Email
                    , @AddressLine1
                    , @AddressLine2
                    , @City
                    , @State
                    , @Pincode
                    , @Country
                    , @MaxDisplayOrder
                    , 1
                    , @LoggedInUserId
                    , GETDATE()
                );

                SET @TransportId = SCOPE_IDENTITY();
                SET @Status = 1; -- Inserted
            END
            ELSE IF EXISTS (SELECT 1 FROM tblTransport WHERE TransportName = @TransportName AND IsActive = 0)
                SET @Status = 2; -- Duplicate Inactive
            ELSE
                SET @Status = 3; -- Duplicate Active
        END
        ELSE
        BEGIN
            -- UPDATE Logic
            IF NOT EXISTS (
                SELECT 1 FROM tblTransport 
                WHERE TransportName = @TransportName 
                  AND City = @City
                  AND TransportId <> @TransportId
            )
            BEGIN
                UPDATE tblTransport
                SET TransportName = @TransportName,
                    ContactPerson = @ContactPerson,
                    MobileNumber = @MobileNumber,
                    Email = @Email,
                    AddressLine1 = @AddressLine1,
                    AddressLine2 = @AddressLine2,
                    City = @City,
                    State = @State,
                    Pincode = @Pincode,
                    Country = @Country,
                    ModifiedBy = @LoggedInUserId,
                    ModifiedOn = GETDATE()
                WHERE TransportId = @TransportId;

                SET @Status = 1; -- Updated
            END
            ELSE IF EXISTS (
                SELECT 1 FROM tblTransport 
                WHERE TransportName = @TransportName 
                  AND City = @City
                  AND TransportId <> @TransportId 
                  AND IsActive = 0
            )
                SET @Status = 2; -- Duplicate Inactive
            ELSE
                SET @Status = 3; -- Duplicate Active
        END

        SELECT @TransportId AS TransportId, @Status AS [Status];

        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0
            ROLLBACK TRANSACTION;

        DECLARE @Errormessage NVARCHAR(4000);
        SET @Errormessage = 'Error in USP_Transport_InsertUpdate: ' + CHAR(13) +
                            'Line: ' + CAST(ERROR_LINE() AS VARCHAR) + CHAR(13) +
                            'Procedure: ' + ISNULL(ERROR_PROCEDURE(), '') + CHAR(13) +
                            'Number: ' + CAST(ERROR_NUMBER() AS VARCHAR) + CHAR(13) +
                            'Message: ' + ERROR_MESSAGE();

        RAISERROR(@Errormessage, 16, 1);
    END CATCH
END
GO
