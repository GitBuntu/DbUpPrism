-- Create Referral Table
-- Stores referral intake requests with document metadata
-- Created: 2026-03-07

IF NOT EXISTS (SELECT * FROM sys.objects WHERE type = 'U' AND name = 'Referral')
BEGIN
    CREATE TABLE [Referral]
    (
        [ReferralId] UNIQUEIDENTIFIER PRIMARY KEY NOT NULL,
        [DocumentFormat] VARCHAR(50) NOT NULL CHECK ([DocumentFormat] IN ('pdf', 'text', 'image')),
        [DocumentSize] INT NOT NULL CHECK ([DocumentSize] > 0 AND [DocumentSize] < 52428800),
        [DocumentStoragePath] NVARCHAR(MAX) NOT NULL,
        [DocumentHash] VARCHAR(64) NOT NULL,
        [Status] VARCHAR(50) NOT NULL DEFAULT 'pending' CHECK ([Status] IN ('pending', 'triaged', 'failed')),
        [SubmittedBy] NVARCHAR(255) NOT NULL,
        [SubmittedAt] DATETIME2 NOT NULL,
        [CreatedAt] DATETIME2 NOT NULL DEFAULT GETUTCDATE(),
        [ModifiedAt] DATETIME2 NOT NULL DEFAULT GETUTCDATE()
    );
    
    -- Create indexes for common query patterns
    CREATE INDEX [IX_Referral_Status] ON [Referral]([Status]);
    CREATE INDEX [IX_Referral_CreatedAt] ON [Referral]([CreatedAt]);
    CREATE INDEX [IX_Referral_SubmittedBy] ON [Referral]([SubmittedBy]);
    
    PRINT 'Created Referral table with indexes';
END
ELSE
BEGIN
    PRINT 'Referral table already exists';
END
