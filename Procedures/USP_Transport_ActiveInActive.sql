IF EXISTS (SELECT 1 FROM sys.objects WHERE type = 'P' AND name = 'USP_Transport_ActiveInActive') 
    DROP PROCEDURE USP_Transport_ActiveInActive;
GO
/*-----------------------------------------------------------------------------------------------------
NAME               : USP_Transport_ActiveInActive
Description        : Activates or Inactivates a transport record and reorders display sequence
Remarks            : 

HISTORY
Created By         : Pinkesh Patel
Created On         : 04-Jul-2025
-----------------------------------------------------------------------------------------------------*/
CREATE PROCEDURE [dbo].[USP_Transport_ActiveInActive]
     @TransportID      INT                -- Mandatory
    ,@IsActive         BIT                -- Mandatory
    ,@LoggedInUserId   INT                -- Mandatory
AS
BEGIN
    BEGIN TRY
        BEGIN TRANSACTION;

        DECLARE @Status TINYINT = 0;

        ;WITH CTE1 AS (
            SELECT 
                CASE 
                    WHEN @IsActive = 0 THEN 0 
                    WHEN @IsActive = 1 THEN ISNULL(MAX(DisplayOrder), 0) + 1
                END AS NewDisplayOrder
            FROM tblTransport
            WHERE IsActive = 1
        )
        UPDATE T
        SET 
            DisplayOrder = NewDisplayOrder,
            IsActive = @IsActive,
            ModifiedBy = @LoggedInUserId,
            ModifiedOn = GETDATE()
        FROM tblTransport AS T
        JOIN CTE1 ON T.TransportId = @TransportID;

        IF @IsActive = 0
        BEGIN
            ;WITH CTE2 AS (
                SELECT 
                    TransportId,
                    ROW_NUMBER() OVER (ORDER BY DisplayOrder) AS NewDisplayOrder
                FROM tblTransport
                WHERE IsActive = 1
            )
            UPDATE T
            SET DisplayOrder = CTE2.NewDisplayOrder
            FROM tblTransport AS T
            JOIN CTE2 ON CTE2.TransportId = T.TransportId;
        END

        SET @Status = 1;
        SELECT @Status AS [Status];

        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK;

        DECLARE @Errormessage NVARCHAR(4000), @Errorseverity INT, @Errorstate INT;

        SELECT @Errormessage = 'Error detected while Activating/Inactivating Transport Master' + CHAR(13)
                            + 'Error Line: ' + CAST(ERROR_LINE() AS VARCHAR) + CHAR(13)
                            + 'Procedure: ' + ISNULL(ERROR_PROCEDURE(), '') + CHAR(13)
                            + 'Error Number: ' + CAST(ERROR_NUMBER() AS VARCHAR) + CHAR(13)
                            + 'Message: ' + ERROR_MESSAGE(),
               @Errorseverity = ERROR_SEVERITY(),
               @Errorstate = ERROR_STATE();

        RAISERROR (@Errormessage, @Errorseverity, @Errorstate);
    END CATCH
END
GO
