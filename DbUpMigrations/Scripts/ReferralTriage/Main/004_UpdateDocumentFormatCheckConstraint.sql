-- Migration: Update DocumentFormat CHECK constraint to support all allowed file types
-- Description: Expands the CHECK constraint on Referral.DocumentFormat to include:
--              pdf, text, txt, png, jpg, jpeg, image
-- Reason: The Application Insights config allows these file types, but the DB constraint was restrictive
-- Date: 2026-03-17

-- Drop the existing restrictive CHECK constraint
ALTER TABLE [dbo].[Referral]
DROP CONSTRAINT [CK__Referral__Docume__52593CB8];

-- Add the new CHECK constraint that supports all configured file types
ALTER TABLE [dbo].[Referral]
ADD CONSTRAINT [CK_Referral_DocumentFormat] 
CHECK ([DocumentFormat] IN ('pdf', 'text', 'txt', 'png', 'jpg', 'jpeg', 'image'));

-- Verify the constraint was created successfully
PRINT 'DocumentFormat CHECK constraint updated successfully.';
