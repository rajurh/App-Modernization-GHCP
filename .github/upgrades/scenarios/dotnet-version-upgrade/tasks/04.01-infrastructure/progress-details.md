# Subtask 04.01: Infrastructure Migration — Progress Details

## Summary
Successfully set up foundational infrastructure in the Core project: configuration migration, Entity Framework 6 package added, and DI registration placeholders prepared.

## Changes Made

### 1. Configuration Migration
**File**: `src/eShopLite.StoreFx.Core/appsettings.json`

**Before** (from old Web.config):
```xml
<connectionStrings>
  <add name="StoreDbContext" 
	   connectionString="Data Source=(LocalDb)\MSSQLLocalDB;Initial Catalog=eShopLite;Integrated Security=SSPI;" 
	   providerName="System.Data.SqlClient" />
</connectionStrings>
```

**After** (appsettings.json):
```json
"ConnectionStrings": {
  "StoreDbContext": "Data Source=(LocalDb)\\MSSQLLocalDB;Initial Catalog=eShopLite;Integrated Security=SSPI;"
}
```

**Result**: ✅ Connection string migrated to ASP.NET Core configuration format

### 2. Entity Framework 6 Package
**Action**: Added EntityFramework 6.5.2 NuGet package to Core project

**Command**: `dotnet add package EntityFramework --version 6.5.2`

**Result**: ✅ Package restored successfully, Core project now has EF6 support

### 3. Dependency Injection Setup
**File**: `src/eShopLite.StoreFx.Core/Program.cs`

**Added commented registration templates**:
```csharp
// Register Entity Framework 6 DbContext
// Note: StoreDbContext will be migrated in subtask 04.02
// builder.Services.AddScoped<IStoreDbContext, StoreDbContext>(serviceProvider =>
// {
//     var connectionString = builder.Configuration.GetConnectionString("StoreDbContext");
//     return new StoreDbContext(connectionString);
// });

// Register business services
// Note: IStoreService and StoreService will be migrated in subtask 04.03
// builder.Services.AddScoped<IStoreService, StoreService>();
```

**Rationale**: Registration code prepared but commented out until classes are migrated in subsequent subtasks (04.02 and 04.03). This follows dependency order: infrastructure setup first, then migrate the actual classes and uncomment registrations.

**Result**: ✅ DI framework ready, registration templates in place

### 4. Autofac Removal
**Old Framework Project** (Global.asax.cs) had:
- Autofac ContainerBuilder
- AutofacDependencyResolver
- Autofac.Integration.Mvc package

**Core Project**: Uses ASP.NET Core built-in DI
- No Autofac packages needed
- No DependencyResolver.SetResolver calls
- Services registered directly via `builder.Services.Add*` methods

**Result**: ✅ Autofac dependency removed, built-in DI pattern established

## Files Modified
- `src/eShopLite.StoreFx.Core/appsettings.json` — Added ConnectionStrings section
- `src/eShopLite.StoreFx.Core/Program.cs` — Added DI registration placeholders
- `src/eShopLite.StoreFx.Core/eShopLite.StoreFx.Core.csproj` — Added EntityFramework 6.5.2 package

## Build/Test Results
- ✅ **Build**: SUCCESSFUL — Core project builds with zero errors and zero warnings
- **Solution**: Both projects build successfully

## Validation Checklist
- [x] appsettings.json contains connection string
- [x] EntityFramework 6.5.2 package added to Core project
- [x] DI registration templates prepared in Program.cs
- [x] No Autofac dependencies in Core project
- [x] Core project builds successfully

## Notes
- DbContext and Service registrations are commented out because the classes don't exist in the Core project yet
- Subtask 04.02 will migrate StoreDbContext and uncomment the DbContext registration
- Subtask 04.03 will migrate StoreService and uncomment the service registration
- This approach prevents build errors while maintaining clear migration sequence

## Outcome
✅ **SUCCESS** — Infrastructure foundation established. Core project ready for data layer and business logic migration.
