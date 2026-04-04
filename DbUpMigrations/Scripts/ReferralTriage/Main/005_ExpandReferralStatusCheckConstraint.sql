-- Expand Status CHECK constraint to allow additional states
-- Previous constraint: ('pending')
-- New constraint: ('pending', 'triaging', 'completed', 'failed')

-- Drop any existing Status check constraint
IF EXISTS (
    SELECT 1 FROM sys.check_constraints 
    WHERE parent_object_id = OBJECT_ID('[dbo].[Referral]')
    AND definition LIKE '%Status%'
)
BEGIN
    DECLARE @ConstraintName NVARCHAR(128);
    SELECT TOP 1 @ConstraintName = name 
    FROM sys.check_constraints 
    WHERE parent_object_id = OBJECT_ID('[dbo].[Referral]')
    AND definition LIKE '%Status%';
    
    DECLARE @DropSQL NVARCHAR(255) = 'ALTER TABLE [dbo].[Referral] DROP CONSTRAINT [' + @ConstraintName + ']';
    EXEC sp_executesql @DropSQL;
    PRINT 'Dropped existing Status constraint: ' + @ConstraintName;
END

ALTER TABLE [dbo].[Referral]
ADD CONSTRAINT [CK_Referral_Status] 
CHECK ([Status] IN ('pending', 'triaging', 'completed', 'failed'));

PRINT 'Status CHECK constraint expanded successfully.';
