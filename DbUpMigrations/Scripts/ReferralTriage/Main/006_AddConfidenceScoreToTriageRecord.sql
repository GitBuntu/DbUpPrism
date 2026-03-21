-- Add ConfidenceScore column to TriageRecord table
-- Stores AI model confidence score (0.0 to 1.0) for quality gate validation
-- Created: 2026-03-21

IF NOT EXISTS (SELECT * FROM sys.columns WHERE object_id = OBJECT_ID('[TriageRecord]') AND name = 'ConfidenceScore')
BEGIN
    ALTER TABLE [TriageRecord]
    ADD [ConfidenceScore] DECIMAL(3,2) NULL DEFAULT NULL;
    
    -- Create index for filtering by confidence score (quality gate validation)
    CREATE INDEX [IX_TriageRecord_ConfidenceScore] ON [TriageRecord]([ConfidenceScore]);
    
    PRINT 'Added ConfidenceScore column to TriageRecord table with index';
END
ELSE
BEGIN
    PRINT 'ConfidenceScore column already exists on TriageRecord table';
END
