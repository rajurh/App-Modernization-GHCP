# .NET 10.0 Upgrade Plan

## Overview

**Target**: Upgrade eShopLite.StoreFx from .NET Framework 4.8 to .NET 10.0
**Scope**: Single ASP.NET MVC web application with System.Web dependencies, Autofac DI, and Entity Framework 6

### Selected Strategy
**All-at-Once** with Side-by-side web migration — Single project, Framework to modern .NET boundary.
**Rationale**: Single project detected. Side-by-side approach enables incremental migration of ASP.NET Framework web application while keeping old project live.

## Tasks

### 01-prerequisites: Verify upgrade prerequisites

Validate that the local environment is ready for .NET 10.0 development. Check .NET 10.0 SDK installation, verify global.json compatibility if present, and confirm tooling support in Visual Studio.

This task ensures the upgrade can proceed without tooling blockers.

**Done when**: .NET 10.0 SDK confirmed installed, global.json validated (or confirmed absent), Visual Studio tooling verified compatible

---

### 02-convert-sdk-style: Convert project to SDK-style format

Convert eShopLite.StoreFx from legacy .csproj format to SDK-style on current .NET Framework 4.8 target. This structural change must complete before TFM upgrade to avoid conflating two different types of compilation errors.

Assessment shows the project uses old-style csproj with packages.config. SDK-style conversion will migrate packages.config to PackageReference and streamline the project file.

**Done when**: Project converted to SDK-style format, still targeting net48, solution builds successfully, all package references migrated to PackageReference format

---

### 03-scaffold-eshoplite-core: Scaffold new ASP.NET Core project

Create a new ASP.NET Core 10.0 MVC project (eShopLite.StoreFx.Core) alongside the existing Framework project. Configure YARP reverse proxy to route requests to the old project, enabling side-by-side operation during migration.

The new project provides the target architecture for incremental migration. Both projects will coexist in the solution until migration completes.

**Done when**: New ASP.NET Core project created targeting net10.0, YARP proxy configured and routing to old project, solution builds, new project returns 200 response when run

---

### 04-migrate-eshoplite-core: Migrate web application to ASP.NET Core

Incrementally migrate backend infrastructure and API layer from eShopLite.StoreFx (Framework) to eShopLite.StoreFx.Core (ASP.NET Core). This includes:

- **System.Web Adapters integration** — Use Microsoft.AspNetCore.SystemWebAdapters to bridge HttpContext and other System.Web APIs during incremental migration
- **Dependency injection migration** — Replace Autofac IoC container with ASP.NET Core built-in DI (Microsoft.Extensions.DependencyInjection)
- **Application initialization** — Convert Global.asax.cs startup logic to Program.cs/Startup.cs pattern
- **Routing migration** — Convert RouteCollection and GlobalFilterCollection to ASP.NET Core endpoint routing and middleware
- **Entity Framework 6 retention** — Keep EF6 6.5.1 (upgrade to 6.5.2), defer EF Core migration to separate effort post-upgrade
- **Package updates** — Remove incompatible packages (Autofac.Mvc5, Microsoft.AspNet.Web.Optimization), resolve 2 incompatible packages inline, update 4 packages to latest versions
- **API compatibility fixes** — Address 67 binary incompatible APIs and 2 source incompatible APIs detected in assessment
- **Controllers and business logic** — Migrate MVC controllers, models, services, and business logic to ASP.NET Core
- **Configuration** — Convert Web.config to appsettings.json
- **Reference cleanup** — Repoint test projects to new Core project

This task will be broken into subtasks during execution based on controller groups, feature areas, and dependency layers. The old Framework project remains live and deployable throughout this entire phase.

**Done when**: Backend infrastructure and API layer migrated to Core project, controllers and business logic functional, solution builds with zero errors and zero warnings, all backend tests pass

---

### 05-migrate-blazor: Migrate front-end from MVC to Blazor

Replace the MVC Razor views front-end with modern Blazor components while maintaining the same functionality. This includes:

- **Current implementation analysis** — Review existing MVC views, layouts, partials, and client-side patterns to understand current UI structure and behavior
- **Blazor component creation** — Recreate each view as Blazor components with updated design while preserving functionality
- **Routing and navigation** — Implement proper Blazor routing to replace MVC routing for front-end navigation
- **Service integration** — Update or create services to support Blazor component data binding and state management
- **Static assets migration** — Move scripts, images, CSS, and other assets to Blazor wwwroot folder structure
- **Cleanup** — Remove obsolete MVC view files, layouts, and unused client-side code

This migration modernizes the UI layer to use Blazor's component model, enabling better interactivity and maintainability.

**Done when**: All MVC views replaced with Blazor components, routing and navigation functional, static assets properly organized, obsolete MVC front-end code removed, UI tests pass, solution builds with zero errors and zero warnings

---

### 06-migrate-sqlite: Transition database from SQL Express to SQLite

Migrate the data layer from SQL Express to SQLite for simplified deployment and portability. This includes:

- **Connection string update** — Update appsettings.json to use SQLite connection string
- **SQLite database creation** — Create new SQLite database file and include in project
- **Entity Framework configuration** — Update EF6 configurations to work with SQLite provider (System.Data.SQLite.EF6)
- **Data migration** — Migrate existing data from SQL Express to SQLite if necessary
- **Schema validation** — Verify database schema matches expected structure
- **Testing** — Validate all data access operations work correctly with SQLite

This transition simplifies database deployment and enables xcopy deployment scenarios.

**Done when**: SQLite database configured and operational, data migrated if applicable, all data access tests pass, connection string updated, solution builds and runs successfully with SQLite

---

### 07-final-validation: Final validation and documentation

Validate the complete solution with all modernizations applied, run full test suite, generate upgrade summary documentation. Document any deferred work (EF Core migration, nullable reference types enablement) and post-upgrade recommendations.

**Done when**: Full solution builds with zero errors and zero warnings, all tests pass (backend, UI, data access), upgrade complete summary documented with next steps and deferred recommendations
