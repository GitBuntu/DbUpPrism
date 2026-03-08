-- Add sample data
-- Created: 2026-03-07

IF NOT EXISTS (SELECT * FROM [Users] WHERE [Username] = 'admin')
BEGIN
    INSERT INTO [Users] ([Username], [Email])
    VALUES ('admin', 'admin@example.com');
    
    PRINT 'Inserted admin user';
END
ELSE
BEGIN
    PRINT 'Admin user already exists';
END
