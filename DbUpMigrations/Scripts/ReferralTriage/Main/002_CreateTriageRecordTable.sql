-- Create TriageRecord Table
-- Stores AI-based triage classification results
-- Created: 2026-03-07

IF NOT EXISTS (SELECT * FROM sys.objects WHERE type = 'U' AND name = 'TriageRecord')
BEGIN
    CREATE TABLE [TriageRecord]
    (
        [TriageRecordId] UNIQUEIDENTIFIER PRIMARY KEY NOT NULL,
        [ReferralId] UNIQUEIDENTIFIER NOT NULL UNIQUE,
        [Specialty] VARCHAR(50) NOT NULL CHECK ([Specialty] IN ('cardiology', 'orthopaedics', 'neurology', 'dermatology', 'general_medicine')),
        [Urgency] VARCHAR(50) NOT NULL CHECK ([Urgency] IN ('routine', 'soon', 'urgent')),
        [ExtractedFields] NVARCHAR(MAX) NOT NULL,
        [ClinicalSummary] NVARCHAR(500) NOT NULL CHECK (LEN([ClinicalSummary]) BETWEEN 1 AND 500),
        [CreatedAt] DATETIME2 NOT NULL DEFAULT GETUTCDATE(),
        [TriagedAt] DATETIME2 NOT NULL,
        [ModifiedAt] DATETIME2 NOT NULL DEFAULT GETUTCDATE(),
        CONSTRAINT [FK_TriageRecord_Referral] FOREIGN KEY ([ReferralId]) REFERENCES [Referral]([ReferralId])
    );
    
    -- Create indexes for common query patterns
    CREATE INDEX [IX_TriageRecord_ReferralId] ON [TriageRecord]([ReferralId]);
    CREATE INDEX [IX_TriageRecord_Specialty] ON [TriageRecord]([Specialty]);
    CREATE INDEX [IX_TriageRecord_Urgency] ON [TriageRecord]([Urgency]);
    CREATE INDEX [IX_TriageRecord_CreatedAt] ON [TriageRecord]([CreatedAt]);
    
    PRINT 'Created TriageRecord table with indexes';
END
ELSE
BEGIN
    PRINT 'TriageRecord table already exists';
END
