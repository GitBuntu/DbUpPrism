namespace DbUpMigrations;

/// <summary>
/// Root configuration for all migration projects and their databases.
/// Loaded from appsettings.json.
/// </summary>
public class MigrationSettings
{
    public List<MigrationProject> Projects { get; set; } = new();
    public bool HaltOnError { get; set; } = false;
}

/// <summary>
/// Represents a migration project that manages one or more databases.
/// </summary>
public class MigrationProject
{
    public string Name { get; set; } = string.Empty;
    public string? Description { get; set; }
    public List<MigrationDatabase> Databases { get; set; } = new();
}

/// <summary>
/// Represents a single database to which migrations will be applied.
/// </summary>
public class MigrationDatabase
{
    public string Name { get; set; } = string.Empty;
    public string ConnectionString { get; set; } = string.Empty;
    public bool EnableAutoCreate { get; set; } = true;
}
