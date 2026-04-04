-- Expand Status CHECK constraint to include 'pending_review' state
-- Previous states: ('pending', 'triaging', 'completed', 'failed')
-- New states: ('pending', 'triaging', 'completed', 'failed', 'pending_review')
-- pending_review: Low confidence or incomplete extraction - awaiting manual review
-- Created: 2026-03-21

-- Drop existing Status constraint dynamically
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
    AND definition LIKE '%Status%'
    ORDER BY name;
    
    DECLARE @DropSQL NVARCHAR(255) = 'ALTER TABLE [dbo].[Referral] DROP CONSTRAINT [' + @ConstraintName + ']';
    EXEC sp_executesql @DropSQL;
    PRINT 'Dropped existing Status constraint: ' + @ConstraintName;
END

ALTER TABLE [dbo].[Referral]
ADD CONSTRAINT [CK_Referral_Status_Extended] 
CHECK ([Status] IN ('pending', 'triaging', 'completed', 'failed', 'pending_review'));

PRINT 'Expanded Referral Status constraint to include pending_review state';
