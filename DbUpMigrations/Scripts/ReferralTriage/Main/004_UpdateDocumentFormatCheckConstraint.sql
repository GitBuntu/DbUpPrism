-- Migration: Update DocumentFormat CHECK constraint to support all allowed file types
-- Description: Expands the CHECK constraint on Referral.DocumentFormat to include:
--              pdf, text, txt, png, jpg, jpeg, image
-- Reason: The Application Insights config allows these file types, but the DB constraint was restrictive
-- Date: 2026-03-17

-- Drop the existing restrictive CHECK constraint (find by column and pattern)
IF EXISTS (
    SELECT 1 FROM sys.check_constraints 
    WHERE parent_object_id = OBJECT_ID('[dbo].[Referral]')
    AND definition LIKE '%DocumentFormat%'
)
BEGIN
    DECLARE @ConstraintName NVARCHAR(128);
    SELECT TOP 1 @ConstraintName = name 
    FROM sys.check_constraints 
    WHERE parent_object_id = OBJECT_ID('[dbo].[Referral]')
    AND definition LIKE '%DocumentFormat%';
    
    DECLARE @DropSQL NVARCHAR(255) = 'ALTER TABLE [dbo].[Referral] DROP CONSTRAINT [' + @ConstraintName + ']';
    EXEC sp_executesql @DropSQL;
    PRINT 'Dropped existing DocumentFormat constraint: ' + @ConstraintName;
END

-- Add the new CHECK constraint that supports all configured file types
ALTER TABLE [dbo].[Referral]
ADD CONSTRAINT [CK_Referral_DocumentFormat] 
CHECK ([DocumentFormat] IN ('pdf', 'text', 'txt', 'png', 'jpg', 'jpeg', 'image'));

-- Verify the constraint was created successfully
PRINT 'DocumentFormat CHECK constraint updated successfully.';
