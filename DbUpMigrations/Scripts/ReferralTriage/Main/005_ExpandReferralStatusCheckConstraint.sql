-- Expand Status CHECK constraint to allow additional states
-- Previous constraint: ('pending')
-- New constraint: ('pending', 'triaging', 'completed', 'failed')

ALTER TABLE [Referral]
DROP CONSTRAINT [CK__Referral__Status__5535A963];

ALTER TABLE [Referral]
ADD CONSTRAINT [CK__Referral__Status__5535A963] 
CHECK ([Status] IN ('pending', 'triaging', 'completed', 'failed'));
