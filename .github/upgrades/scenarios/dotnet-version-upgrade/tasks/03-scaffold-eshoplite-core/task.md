# 03-scaffold-eshoplite-core: Scaffold new ASP.NET Core project

Create a new ASP.NET Core 10.0 MVC project (eShopLite.StoreFx.Core) alongside the existing Framework project. Configure YARP reverse proxy to route requests to the old project, enabling side-by-side operation during migration.

The new project provides the target architecture for incremental migration. Both projects will coexist in the solution until migration completes.

**Done when**: New ASP.NET Core project created targeting net10.0, YARP proxy configured and routing to old project, solution builds, new project returns 200 response when run
