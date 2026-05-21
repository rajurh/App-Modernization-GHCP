# 04.01-infrastructure: Migrate infrastructure and configuration

## Objective
Set up foundational infrastructure in the Core project: configuration, DI container, and EF6.

## Scope
- **Configuration Migration**: Convert Web.config settings to appsettings.json (connection strings, app settings)
- **Dependency Injection**: Replace Autofac with ASP.NET Core built-in DI in Program.cs
- **Entity Framework 6**: Add EF6 packages to Core project, configure DbContext registration
- **Remove incompatible packages**: Remove Autofac.Mvc5, Microsoft.AspNet.Web.Optimization references

## Files to Create/Modify
- `src/eShopLite.StoreFx.Core/appsettings.json` — Add connection string and app configuration
- `src/eShopLite.StoreFx.Core/Program.cs` — Register services (StoreService, DbContext) using built-in DI
- `src/eShopLite.StoreFx.Core/eShopLite.StoreFx.Core.csproj` — Add EntityFramework 6.5.2 package

## Assessment Context
- Global.asax.cs has Autofac container configuration that needs conversion
- StoreDbContext.cs has EF6 DbContext requiring registration
- Web.config has connection string for SQL Express (LocalDB)

## Done When
- appsettings.json contains all necessary configuration
- Services registered in Program.cs using AddScoped/AddSingleton
- EntityFramework 6.5.2 package added to Core project
- DbContext registered and accessible via DI
- Core project builds successfully
