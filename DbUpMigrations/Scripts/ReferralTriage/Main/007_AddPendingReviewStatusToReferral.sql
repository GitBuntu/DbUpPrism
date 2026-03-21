-- Expand Status CHECK constraint to include 'pending_review' state
-- Previous states: ('pending', 'triaging', 'completed', 'failed')
-- New states: ('pending', 'triaging', 'completed', 'failed', 'pending_review')
-- pending_review: Low confidence or incomplete extraction - awaiting manual review
-- Created: 2026-03-21

ALTER TABLE [Referral]
DROP CONSTRAINT [CK__Referral__Status__5535A963];

ALTER TABLE [Referral]
ADD CONSTRAINT [CK__Referral__Status__5535A963] 
CHECK ([Status] IN ('pending', 'triaging', 'completed', 'failed', 'pending_review'));

PRINT 'Expanded Referral Status constraint to include pending_review state';
