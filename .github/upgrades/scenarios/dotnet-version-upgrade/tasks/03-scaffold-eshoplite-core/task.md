# 03-scaffold-eshoplite-core: Scaffold new ASP.NET Core project

Create a new ASP.NET Core 10.0 MVC project (eShopLite.StoreFx.Core) alongside the existing Framework project. Configure YARP reverse proxy to route requests to the old project, enabling side-by-side operation during migration.

The new project provides the target architecture for incremental migration. Both projects will coexist in the solution until migration completes.

## Research Findings

**Parameters Gathered**:
- **Old Project**: `src\eShopLite.StoreFx\eShopLite.StoreFx.csproj` (SDK-style, net48)
- **Solution**: `eShopLiteFx.sln`
- **Target Framework**: net10.0
- **New Project Name**: eShopLite.StoreFx.Core
- **Project Type**: MVC
- **Old App URL**: `http://localhost:59274` (from launchSettings.json)
- **SystemWebAdapters Version**: 2.3.0
- **YARP Version**: 2.3.0

**Approach**:
- `scaffold_yarp_proxy_web_project` tool failed (expects legacy format, project is now SDK-style)
- Using PowerShell script from scaffolding-yarp-proxy-project skill
- Script will create project from templates, configure YARP proxy, add to solution

**Done when**: New ASP.NET Core project created targeting net10.0, YARP proxy configured and routing to old project, solution builds, new project returns 200 response when run
