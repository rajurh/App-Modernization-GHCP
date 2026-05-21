# 04.03-business-logic: Migrate business logic services

## Objective
Migrate business logic service layer to the Core project.

## Scope
- Copy `Services/StoreService.cs` to Core project
- Fix any API incompatibilities
- Ensure service is injectable via DI (already registered in 04.01)

## Assessment Context
- StoreService.cs uses StoreDbContext for data access
- No System.Web dependencies detected in service layer

## Done When
- StoreService.cs copied to Core project
- API incompatibilities resolved
- Service accessible via DI
- Business logic builds without errors
