-- Initial schema creation
-- Created: 2026-03-07

IF NOT EXISTS (SELECT * FROM sys.objects WHERE type = 'U' AND name = 'Users')
BEGIN
    CREATE TABLE [Users]
    (
        [Id] INT PRIMARY KEY IDENTITY(1,1),
        [Username] NVARCHAR(100) NOT NULL UNIQUE,
        [Email] NVARCHAR(255) NOT NULL UNIQUE,
        [CreatedDate] DATETIME2 NOT NULL DEFAULT GETUTCDATE(),
        [ModifiedDate] DATETIME2 NOT NULL DEFAULT GETUTCDATE()
    );
    
    PRINT 'Created Users table';
END
ELSE
BEGIN
    PRINT 'Users table already exists';
END
