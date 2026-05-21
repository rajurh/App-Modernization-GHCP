# 04.02-data-layer: Migrate data access layer

## Objective
Migrate Entity Framework 6 DbContext, models, and data access to the Core project.

## Scope
- Copy `Data/StoreDbContext.cs` to Core project
- Copy `Models/Product.cs` and `Models/StoreInfo.cs` to Core project
- Update EF6 initialization for .NET Core (remove Database.SetInitializer if present)
- Fix any API incompatibilities in the data layer

## Assessment Context
- StoreDbContext.cs has 1 mandatory issue: EF6 initialization needs adjustment
- Models are simple POCOs with no System.Web dependencies

## Done When
- StoreDbContext.cs copied and updated for .NET Core
- Models copied to Core project
- EF6 initialization updated (compatible with .NET Core)
- Data layer builds without errors
