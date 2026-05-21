# Task 06: SQLite Migration — Progress Details

## Summary
Successfully transitioned the data layer from SQL Server Express (LocalDB) to SQLite for simplified deployment and portability.

## Changes Made

### 1. Package Added
- **System.Data.SQLite.EF6 2.0.3** — EF6 provider for SQLite (includes System.Data.SQLite 2.0.3 as dependency)

### 2. appsettings.json
**Before** (SQL Server LocalDB):
```json
"ConnectionStrings": {
  "StoreDbContext": "Data Source=(LocalDb)\\MSSQLLocalDB;Initial Catalog=eShopLite;Integrated Security=SSPI;"
}
```

**After** (SQLite):
```json
"ConnectionStrings": {
  "StoreDbContext": "eShopLite.db"
}
```

The value is now just the filename — resolved to `ContentRootPath` at runtime so the database file lands next to the application.

### 3. StoreDbContext.cs

**Constructor updated** — EF6 + SQLite on .NET Core requires an explicit `SQLiteConnection` rather than a connection string name:

```csharp
// Before — passed raw connection string to EF6 base constructor
public StoreDbContext(string connectionString) : base(connectionString) { }

// After — opens a SQLiteConnection explicitly
public StoreDbContext(string databasePath)
	: base(new SQLiteConnection($"Data Source={databasePath};Version=3;"), contextOwnsConnection: true)
{
	Database.SetInitializer<StoreDbContext>(null);
}
```

**`EnsureCreated()` method added** — Creates schema and seeds data on first run:
```csharp
public void EnsureCreated()
{
	Database.CreateIfNotExists();
	if (!Products.Any())
		SeedDatabase();
}
```

**`SeedDatabase()` made private** — Seeding is now an internal implementation detail called only from `EnsureCreated()`.

### 4. Program.cs

**DbContext registration updated** — Resolves the DB file path at startup:
```csharp
builder.Services.AddScoped<IStoreDbContext, StoreDbContext>(serviceProvider =>
{
	var dbFileName = builder.Configuration.GetConnectionString("StoreDbContext")
		?? throw new InvalidOperationException("Connection string 'StoreDbContext' not found.");
	var dbPath = Path.Combine(builder.Environment.ContentRootPath, dbFileName);
	return new StoreDbContext(dbPath);
});
```

**Database initialization on startup** — Creates and seeds the SQLite database at first launch:
```csharp
using (var scope = app.Services.CreateScope())
{
	var ctx = scope.ServiceProvider.GetRequiredService<IStoreDbContext>() as StoreDbContext;
	ctx?.EnsureCreated();
}
```

## SQLite vs SQL Server Express Comparison

| Aspect | SQL Server Express (Before) | SQLite (After) |
|--------|----------------------------|---------------|
| Setup | Requires SQL Server installation | Zero install — file-based |
| Database file | Managed by SQL Server | `eShopLite.db` alongside app |
| Connection string | Full MSSQL connection string | File path only |
| Deployment | Requires server setup | xcopy / file copy |
| Portability | Windows only (LocalDB) | Cross-platform |
| Data migration | N/A (existing data in LocalDB) | Fresh database, seeded on startup |

## Data Migration
**Approach**: Fresh database — seeded on startup via `EnsureCreated()` + `SeedDatabase()`.

**Rationale**: 
- The original LocalDB database was for development only
- Sample data is defined in code (9 products, 2 stores) and reseeded automatically
- No production data to migrate

## Files Modified
- `src/eShopLite.StoreFx.Core/appsettings.json` — SQLite filename connection string
- `src/eShopLite.StoreFx.Core/Data/StoreDbContext.cs` — SQLite connection, EnsureCreated
- `src/eShopLite.StoreFx.Core/Program.cs` — Path resolution, startup initialization
- `src/eShopLite.StoreFx.Core/eShopLite.StoreFx.Core.csproj` — System.Data.SQLite.EF6 package

## Build/Test Results
- ✅ **Build**: SUCCESSFUL — Zero errors, zero warnings
- **Database file**: Created at `{ContentRootPath}/eShopLite.db` on first run

## Done-When Validation
- [x] SQLite database configured in appsettings.json
- [x] System.Data.SQLite.EF6 package added
- [x] EF6 DbContext updated to use SQLiteConnection
- [x] Database path resolved relative to ContentRootPath
- [x] EnsureCreated() seeds data on first launch
- [x] Connection string updated — no SQL Server dependency
- [x] Solution builds with zero errors and zero warnings

## Notes
- The `eShopLite.db` file is created at runtime — it should be added to `.gitignore`
- For production, consider configuring the DB path via environment variable for flexibility
- SQLite is not recommended for high-concurrency production scenarios; suitable for simplified single-server deployment as requested

## Outcome
✅ **SUCCESS** — Data layer transitioned from SQL Server Express to SQLite. Zero-install deployment enabled. Builds with zero warnings.
