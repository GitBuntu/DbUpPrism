using DbUp;
using Microsoft.Extensions.Configuration;
using System;
using System.Data.SqlClient;
using DbUpMigrations;

// Load configuration
var config = new ConfigurationBuilder()
    .SetBasePath(AppContext.BaseDirectory)
    .AddJsonFile("appsettings.json", optional: false, reloadOnChange: false)
    .Build();

var migrationSettings = config.GetSection("Migration").Get<MigrationSettings>();
if (migrationSettings == null || migrationSettings.Projects == null || migrationSettings.Projects.Count == 0)
{
    Console.ForegroundColor = ConsoleColor.Red;
    Console.WriteLine("✗ No migration projects configured in appsettings.json");
    Console.ResetColor();
    Environment.Exit(-1);
}

Console.WriteLine($"🚀 Starting database migrations for {migrationSettings.Projects.Count} project(s)...\n");

var failedMigrations = new List<(string Project, string Database, Exception Error)>();
var successCount = 0;

// Process each project
foreach (var project in migrationSettings.Projects)
{
    Console.ForegroundColor = ConsoleColor.Cyan;
    Console.WriteLine($"📦 Project: {project.Name}{(string.IsNullOrEmpty(project.Description) ? "" : $" - {project.Description}")}");
    Console.ResetColor();

    foreach (var database in project.Databases)
    {
        try
        {
            Console.WriteLine($"  📁 Database: {database.Name}");

            // Test connection
            Console.Write("     Testing connection... ");
            try
            {
                using (var connection = new SqlConnection(database.ConnectionString))
                {
                    connection.Open();
                    Console.ForegroundColor = ConsoleColor.Green;
                    Console.WriteLine("✓");
                    Console.ResetColor();
                    connection.Close();
                }
            }
            catch (Exception ex)
            {
                Console.ForegroundColor = ConsoleColor.Red;
                Console.WriteLine($"✗\n     Error: {ex.Message}");
                Console.ResetColor();
                throw;
            }

            // Ensure database exists
            if (database.EnableAutoCreate)
            {
                Console.Write("     Creating database if needed... ");
                try
                {
                    EnsureDatabase.For.SqlDatabase(database.ConnectionString);
                    Console.ForegroundColor = ConsoleColor.Green;
                    Console.WriteLine("✓");
                    Console.ResetColor();
                }
                catch (Exception ex)
                {
                    Console.ForegroundColor = ConsoleColor.Red;
                    Console.WriteLine($"✗\n     Error: {ex.Message}");
                    Console.ResetColor();
                    throw;
                }
            }

            // Build namespace filter for script discovery
            // Format: DbUpMigrations.Scripts.{ProjectName}.{DatabaseName}
            var scriptNamespace = $"DbUpMigrations.Scripts.{project.Name}.{database.Name}";
            
            Console.Write($"     Discovering scripts in namespace '{scriptNamespace}'... ");
            
            // Create upgrader
            var upgrader = DeployChanges.To
                .SqlDatabase(database.ConnectionString)
                .WithScriptsEmbeddedInAssembly(
                    typeof(Program).Assembly,
                    filter: s => s.StartsWith(scriptNamespace, StringComparison.OrdinalIgnoreCase)
                )
                .WithTransaction()
                .LogToNowhere() // We'll handle logging manually for better control
                .Build();

            var scripts = upgrader.GetDiscoveredScripts();
            Console.ForegroundColor = ConsoleColor.Yellow;
            Console.WriteLine($"found {scripts.Count()}");
            Console.ResetColor();

            if (scripts.Count() > 0)
            {
                foreach (var script in scripts)
                {
                    Console.WriteLine($"       • {script.Name}");
                }
            }

            // Perform upgrade
            Console.Write("     Running migrations... ");
            var result = upgrader.PerformUpgrade();

            if (!result.Successful)
            {
                Console.ForegroundColor = ConsoleColor.Red;
                Console.WriteLine("✗");
                Console.WriteLine($"     Error: {result.Error}");
                Console.ResetColor();
                failedMigrations.Add((project.Name, database.Name, result.Error));
            }
            else
            {
                Console.ForegroundColor = ConsoleColor.Green;
                Console.WriteLine("✓");
                Console.ResetColor();
                successCount++;
            }
        }
        catch (Exception ex)
        {
            Console.ForegroundColor = ConsoleColor.Red;
            Console.WriteLine($"  ✗ {database.Name}: {ex.Message}");
            Console.ResetColor();
            failedMigrations.Add((project.Name, database.Name, ex));

            if (migrationSettings.HaltOnError)
            {
                break;
            }
        }
    }

    Console.WriteLine();

    if (migrationSettings.HaltOnError && failedMigrations.Count > 0)
    {
        break;
    }
}

// Summary
Console.WriteLine("\n" + new string('=', 60));
if (failedMigrations.Count == 0)
{
    Console.ForegroundColor = ConsoleColor.Green;
    Console.WriteLine($"✓ All {successCount} migration(s) completed successfully!");
    Console.ResetColor();
    Environment.Exit(0);
}
else
{
    Console.ForegroundColor = ConsoleColor.Red;
    Console.WriteLine($"✗ {failedMigrations.Count} migration(s) failed, {successCount} succeeded:");
    foreach (var failure in failedMigrations)
    {
        Console.WriteLine($"  • {failure.Project}/{failure.Database}: {failure.Error.Message}");
    }
    Console.ResetColor();
    Environment.Exit(-1);
}
