-- Create DomainEventLog Table
-- Stores domain events for audit trail and event sourcing
-- Created: 2026-03-07

IF NOT EXISTS (SELECT * FROM sys.objects WHERE type = 'U' AND name = 'DomainEventLog')
BEGIN
    CREATE TABLE [DomainEventLog]
    (
        [DomainEventId] UNIQUEIDENTIFIER PRIMARY KEY NOT NULL,
        [EventType] VARCHAR(100) NOT NULL,
        [ReferralId] UNIQUEIDENTIFIER NOT NULL,
        [Payload] NVARCHAR(MAX) NOT NULL,
        [CreatedAt] DATETIME2 NOT NULL DEFAULT GETUTCDATE()
    );
    
    -- Create indexes for common event queries
    CREATE INDEX [IX_DomainEventLog_ReferralId] ON [DomainEventLog]([ReferralId]);
    CREATE INDEX [IX_DomainEventLog_EventType] ON [DomainEventLog]([EventType]);
    CREATE INDEX [IX_DomainEventLog_CreatedAt] ON [DomainEventLog]([CreatedAt]);
    
    PRINT 'Created DomainEventLog table with indexes';
END
ELSE
BEGIN
    PRINT 'DomainEventLog table already exists';
END
