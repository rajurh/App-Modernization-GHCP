# 04-migrate-eshoplite-core: Migrate web application to ASP.NET Core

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
