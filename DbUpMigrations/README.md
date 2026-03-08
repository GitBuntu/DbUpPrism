# DbUp Migrations Project

A flexible, configuration-driven database migration management system using DbUp. This project supports **multiple migration projects**, each managing **multiple databases** independently.

## Project Structure

```
DbUpMigrations/
├── Scripts/                                          # Organized by project and database
│   └── ReferralTriage/
│       └── Main/                                    # Database name (Main, Replica, etc.)
│           ├── 001_CreateInitialSchema.sql
│           ├── 001_CreateReferralTable.sql
│           ├── 002_AddSampleData.sql
│           ├── 002_CreateTriageRecordTable.sql
│           └── 003_CreateDomainEventLogTable.sql
├── Program.cs                                        # Main migration orchestrator
├── MigrationConfig.cs                               # Configuration model classes
├── DbUpMigrations.csproj                            # Project file
├── appsettings.json                                 # Migration projects & database configuration
└── README.md                                         # This file
```

## Getting Started

### 1. Prerequisites
- .NET 8.0 SDK or later
- SQL Server (local or remote)

### 2. Configure Migrations
Edit `appsettings.json` to define your migration projects and databases:

```json
{
  "Migration": {
    "HaltOnError": false,
    "Projects": [
      {
        "Name": "ReferralTriage",
        "Description": "Core referral and triage system databases",
        "Databases": [
          {
            "Name": "Main",
            "ConnectionString": "Server=localhost;Database=ReferralTriage;Integrated Security=true;TrustServerCertificate=true;",
            "EnableAutoCreate": true
          },
          {
            "Name": "Replica",
            "ConnectionString": "Server=replica-server;Database=ReferralTriage_Replica;Integrated Security=true;TrustServerCertificate=true;",
            "EnableAutoCreate": true
          }
        ]
      },
      {
        "Name": "IdentityManagement",
        "Description": "User and identity management",
        "Databases": [
          {
            "Name": "Main",
            "ConnectionString": "Server=localhost;Database=IdentityMgmt;Integrated Security=true;TrustServerCertificate=true;",
            "EnableAutoCreate": true
          }
        ]
      }
    ]
  }
}
```

**Configuration Fields:**
- `Migration.HaltOnError`: If `true`, stop on first database failure; if `false`, continue with other databases
- `Projects[].Name`: Project identifier (used for script namespace discovery)
- `Projects[].Databases[].Name`: Database identifier (used for script namespace discovery)
- `Projects[].Databases[].ConnectionString`: SQL Server connection string
- `Projects[].Databases[].EnableAutoCreate`: Auto-create database if it doesn't exist

### 3. Run Migrations
```bash
dotnet run
```

The application will:
1. Load configuration from `appsettings.json`
2. For each project and database:
   - Test the connection
   - Create the database (if `EnableAutoCreate` is true)
   - Discover scripts matching the namespace: `DbUpMigrations.Scripts.{ProjectName}.{DatabaseName}`
   - Execute scripts in alphabetical (numeric prefix) order
   - Wrap execution in a transaction
   - Log results with colored output
3. Report summary: successful and failed migrations

**Exit Codes:**
- `0`: All migrations successful
- `-1`: One or more migrations failed

## Adding New Migrations

### For an Existing Project/Database
1. Navigate to `Scripts/{ProjectName}/{DatabaseName}/`
   - Example: `Scripts/ReferralTriage/Main/`

2. Create a new SQL file with naming convention: `NNN_DescriptiveTitle.sql`
   - Example: `004_AddProductsTable.sql`
   - Numbering enforces execution order

3. Write your migration with idempotency checks:
   ```sql
   -- Add products table for product catalog
   -- Created: 2026-03-08

   IF NOT EXISTS (SELECT * FROM sys.objects WHERE type = 'U' AND name = 'Products')
   BEGIN
       CREATE TABLE [Products]
       (
           [Id] INT PRIMARY KEY IDENTITY(1,1),
           [Name] NVARCHAR(255) NOT NULL,
           [Price] DECIMAL(18,2) NOT NULL
       );
       
       CREATE INDEX [IX_Product_Name] ON [Products]([Name]);
       
       PRINT 'Created Products table';
   END
   ELSE
   BEGIN
       PRINT 'Products table already exists';
   END
   ```

4. Build and run:
   ```bash
   dotnet build
   dotnet run
   ```

### For a New Project
1. Create a new project folder structure: `Scripts/{NewProjectName}/{DatabaseName}/`
   - Example: `Scripts/EventManagement/Main/`

2. Add your migration scripts to this folder

3. Add the new project to `appsettings.json`:
   ```json
   {
     "Name": "EventManagement",
     "Description": "Event management system databases",
     "Databases": [
       {
         "Name": "Main",
         "ConnectionString": "Server=localhost;Database=EventMgmt;Integrated Security=true;TrustServerCertificate=true;",
         "EnableAutoCreate": true
       }
     ]
   }
   ```

4. Build and run:
   ```bash
   dotnet build
   dotnet run
   ```

### For a New Database in an Existing Project
1. Create a new database folder: `Scripts/{ExistingProjectName}/{NewDatabaseName}/`
   - Example: `Scripts/ReferralTriage/Analytics/`

2. Add your migration scripts to this folder

3. Add the new database to `appsettings.json` under the project:
   ```json
   {
     "Name": "Analytics",
     "ConnectionString": "Server=analytics-server;Database=ReferralTriage_Analytics;Integrated Security=true;TrustServerCertificate=true;",
     "EnableAutoCreate": true
   }
   ```

4. Build and run:
   ```bash
   dotnet build
   dotnet run
   ```

## DbUp Features Used

- **WithScriptsEmbeddedInAssembly**: SQL scripts compiled into the assembly for immutable deployments
- **Namespace Filtering**: Scripts are discovered based on `DbUpMigrations.Scripts.{ProjectName}.{DatabaseName}` namespace
- **WithTransaction**: Each script executes within a transaction for consistency
- **EnsureDatabase**: Automatically creates databases before running migrations
- **Console Logging**: Color-coded, structured output showing per-project and per-database migration status

## Best Practices

1. **Script Naming**: Use sequential numbering (001, 002, 003...) followed by descriptive names
   - ✓ `001_CreateUsersTable.sql`
   - ✗ `CreateUsersTable.sql`

2. **Idempotency**: Always check if objects exist before creating:
   ```sql
   IF NOT EXISTS (SELECT * FROM sys.objects WHERE type = 'U' AND name = 'TableName')
   BEGIN
       CREATE TABLE ...
   END
   ```

3. **Folder Isolation**: Keep scripts strictly organized by project and database to prevent namespace collisions

4. **Version Control**: Commit all scripts and `appsettings.json` to version control

5. **Testing**: Test migrations on a development database before deploying to production

6. **Environment-Specific Config**: Use `appsettings.{Environment}.json` for environment-specific connection strings:
   ```bash
   # appsettings.Production.json
   # This overrides/extends appsettings.json in production
   ```

7. **Permissions**: Ensure the service account running migrations has:
   - Create Database permission (if `EnableAutoCreate` is true)
   - Create Table, Index, View permissions
   - Execute stored procedure permissions (if applicable)

## Running with Specific Configuration

To use environment-specific configuration, set the `ASPNETCORE_ENVIRONMENT` environment variable:

```bash
# Use appsettings.Production.json
ASPNETCORE_ENVIRONMENT=Production dotnet run

# Use appsettings.Development.json
ASPNETCORE_ENVIRONMENT=Development dotnet run
```

Then create corresponding `appsettings.{Environment}.json` files in the output directory (they override `appsettings.json`).

## Troubleshooting

### Scripts not found
- Ensure the folder structure matches: `Scripts/{ProjectName}/{DatabaseName}/`
- Verify the project and database names in `appsettings.json` match the folder names exactly (case-sensitive)
- Ensure scripts have `.sql` extension
- Rebuild the project: `dotnet build`

### Connection errors
- Verify connection strings in `appsettings.json`
- Test connectivity: `sqlcmd -S YourServer -d YourDatabase`
- Check for firewall or network issues
- Ensure the service account has appropriate SQL Server permissions

### Migration failures
- Check the error message in the console output
- Review the SQL script for syntax errors
- Test the SQL script directly against the target database
- Ensure idempotency (scripts check if objects exist before creating)

## Resources

- [DbUp Documentation](https://dbup.readthedocs.io/)
- [DbUp GitHub](https://github.com/DbUp/DbUp)
- [SQL Server Documentation](https://docs.microsoft.com/en-us/sql/)
