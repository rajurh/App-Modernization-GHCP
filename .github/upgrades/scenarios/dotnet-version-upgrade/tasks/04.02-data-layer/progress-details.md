# Subtask 04.02: Data Layer Migration — Progress Details

## Summary
Successfully migrated Entity Framework 6 DbContext and models from Framework project to Core project with .NET Core compatibility updates.

## Files Migrated

### 1. StoreDbContext.cs
**Source**: `src/eShopLite.StoreFx/Data/StoreDbContext.cs`  
**Destination**: `src/eShopLite.StoreFx.Core/Data/StoreDbContext.cs`

**Key Changes**:
- **Namespace updated**: `eShopLite.StoreFx.Data` → `eShopLite.StoreFx.Core.Data`
- **Model references updated**: `eShopLite.StoreFx.Models` → `eShopLite.StoreFx.Core.Models`
- **Constructor updated**: Added connection string parameter `StoreDbContext(string connectionString)` for DI compatibility
- **Database.SetInitializer removed**: EF6 on .NET Core doesn't use `Database.SetInitializer<T>()` pattern
- **Seeding refactored**: Moved from `StoreDbInitializer` class to `SeedDatabase()` method for manual invocation
- **IStoreDbContext interface**: Added `int SaveChanges()` method signature for DI

**Before** (Framework):
```csharp
public StoreDbContext() : base("StoreDbContext") { }

public class StoreDbInitializer : DropCreateDatabaseIfModelChanges<StoreDbContext>
{
	protected override void Seed(StoreDbContext context) { ... }
}
```

**After** (Core):
```csharp
public StoreDbContext(string connectionString) : base(connectionString)
{
	// Note: Database.SetInitializer is not called here for .NET Core
}

public void SeedDatabase()
{
	// Seed logic moved here for manual invocation
}
```

### 2. Product.cs
**Source**: `src/eShopLite.StoreFx/Models/Product.cs`  
**Destination**: `src/eShopLite.StoreFx.Core/Models/Product.cs`

**Changes**:
- Namespace updated: `eShopLite.StoreFx.Models` → `eShopLite.StoreFx.Core.Models`
- No other changes — simple POCO with Newtonsoft.Json attributes

### 3. StoreInfo.cs
**Source**: `src/eShopLite.StoreFx/Models/StoreInfo.cs`  
**Destination**: `src/eShopLite.StoreFx.Core/Models/StoreInfo.cs`

**Changes**:
- Namespace updated: `eShopLite.StoreFx.Models` → `eShopLite.StoreFx.Core.Models`
- No other changes — simple POCO with Newtonsoft.Json attributes

## Dependency Injection Registration

**File**: `src/eShopLite.StoreFx.Core/Program.cs`

**Added**:
```csharp
using eShopLite.StoreFx.Core.Data;

builder.Services.AddScoped<IStoreDbContext, StoreDbContext>(serviceProvider =>
{
	var connectionString = builder.Configuration.GetConnectionString("StoreDbContext");
	return new StoreDbContext(connectionString);
});
```

**Result**: DbContext now registered with DI, connection string from appsettings.json

## Packages Added
- **Newtonsoft.Json 13.0.4** — Required by model JsonProperty attributes

## EF6 .NET Core Compatibility Changes

### Issue from Assessment
**Rule**: Feature.0004 — "Classic EntityFramework initialization needs to be adjusted in .NET Core"

### Resolution
1. **Removed `Database.SetInitializer<T>()`**: This API is not supported on .NET Core. EF6 on .NET Core initializes databases differently.
2. **Refactored seeding**: Moved seed logic from `DropCreateDatabaseIfModelChanges<T>` to explicit `SeedDatabase()` method
3. **Connection string handling**: Updated constructor to accept connection string parameter for DI injection

### Database Initialization Pattern
**Old Framework pattern**:
```csharp
Database.SetInitializer(new StoreDbInitializer());
```

**New Core pattern**:
```csharp
// In Program.cs or startup logic
using (var scope = app.Services.CreateScope())
{
	var context = scope.ServiceProvider.GetRequiredService<IStoreDbContext>() as StoreDbContext;
	context.Database.CreateIfNotExists();
	context.SeedDatabase();
}
```

## Files Created
- `src/eShopLite.StoreFx.Core/Data/StoreDbContext.cs`
- `src/eShopLite.StoreFx.Core/Models/Product.cs`
- `src/eShopLite.StoreFx.Core/Models/StoreInfo.cs`

## Files Modified
- `src/eShopLite.StoreFx.Core/Program.cs` — Added DbContext DI registration
- `src/eShopLite.StoreFx.Core/eShopLite.StoreFx.Core.csproj` — Added Newtonsoft.Json package

## Build/Test Results
- ✅ **Build**: SUCCESSFUL — Core project builds with zero errors and zero warnings
- **Both projects**: Build successfully together

## Validation Checklist
- [x] StoreDbContext.cs copied and updated for .NET Core
- [x] Models (Product, StoreInfo) copied to Core project
- [x] EF6 initialization updated (Database.SetInitializer removed, SeedDatabase method added)
- [x] IStoreDbContext interface includes SaveChanges method
- [x] DbContext registered in DI with connection string injection
- [x] Newtonsoft.Json package added
- [x] Data layer builds without errors

## Notes
- Database initialization (CreateIfNotExists + SeedDatabase) can be invoked manually during app startup or via migration scripts
- EF6 6.5.2 is fully compatible with .NET Core 3.1+ and .NET 5+
- Connection string sourced from appsettings.json via IConfiguration

## Outcome
✅ **SUCCESS** — Data access layer migrated to Core project. DbContext and models ready for use by business logic and controllers.
