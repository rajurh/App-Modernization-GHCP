# Task 03: Scaffold ASP.NET Core Project — Progress Details

## Summary
Successfully scaffolded new ASP.NET Core 10.0 MVC project (eShopLite.StoreFx.Core) with YARP reverse proxy configuration alongside existing .NET Framework project.

## Scaffolding Process

### 1. Parameter Gathering
- **Old Project**: `src\eShopLite.StoreFx\eShopLite.StoreFx.csproj` (SDK-style, net48)
- **Solution**: `eShopLiteFx.sln`
- **Target Framework**: net10.0
- **New Project Name**: eShopLite.StoreFx.Core
- **Project Type**: MVC
- **Old App URL**: `http://localhost:59274` (from old project's launchSettings.json)
- **Package Versions** (via `get_supported_package_version`):
  - Microsoft.AspNetCore.SystemWebAdapters.CoreServices: 2.3.0
  - Yarp.ReverseProxy: 2.3.0

### 2. Script Execution
**Method**: Used PowerShell scaffolding script (scaffold-project.ps1) from scaffolding-yarp-proxy-project skill

**Script Output**:
- Created project folder at `src\eShopLite.StoreFx.Core\`
- Generated template files:
  - `eShopLite.StoreFx.Core.csproj` — SDK-style web project targeting net10.0
  - `Program.cs` — With YARP forwarder, SystemWebAdapters middleware
  - `appsettings.json` & `appsettings.Development.json` — Configuration files
  - `Properties\launchSettings.json` — Launch profiles with ProxyTo environment variable
- Added project to solution
- Assigned project GUID: `F8CB78A4-F7D3-4873-B983-093671652B53`
- Added `_MigrateToProjectGuid` property to old project (links migration)
- Built successfully with 0 errors

### 3. Port Assignments
- **HTTPS**: 7245
- **HTTP**: 5471
- **IIS Express HTTP**: 64407
- **IIS Express SSL**: 44324

## Files Created
- `src\eShopLite.StoreFx.Core\eShopLite.StoreFx.Core.csproj`
- `src\eShopLite.StoreFx.Core\Program.cs`
- `src\eShopLite.StoreFx.Core\appsettings.json`
- `src\eShopLite.StoreFx.Core\appsettings.Development.json`
- `src\eShopLite.StoreFx.Core\Properties\launchSettings.json`

## Files Modified
- `src\eShopLite.StoreFx\eShopLite.StoreFx.csproj` — Added `<_MigrateToProjectGuid>` property
- `eShopLiteFx.sln` — Added new project reference

## Project Configuration Verified

### eShopLite.StoreFx.Core.csproj
- ✅ SDK: Microsoft.NET.Sdk.Web
- ✅ TargetFramework: net10.0
- ✅ Package: Microsoft.AspNetCore.SystemWebAdapters.CoreServices 2.3.0
- ✅ Package: Yarp.ReverseProxy 2.3.0

### Program.cs
- ✅ `builder.Services.AddSystemWebAdapters()` — SystemWeb compatibility shims
- ✅ `builder.Services.AddHttpForwarder()` — YARP forwarder registration
- ✅ `builder.Services.AddControllersWithViews()` — MVC services
- ✅ `app.UseSystemWebAdapters()` — Adapter middleware
- ✅ `app.MapDefaultControllerRoute()` — Default MVC routing
- ✅ `app.MapForwarder("/{**catch-all}", ...)` — Catch-all route forwarding to old app

### appsettings.json & launchSettings.json
- ✅ `"ProxyTo": ""` in appsettings.json (overridden by environment variable)
- ✅ `"ProxyTo": "http://localhost:59274"` in launchSettings.json environment variables

### Old Project Link
- ✅ `<_MigrateToProjectGuid>1BE7B8C0-68F1-42E4-B8A7-C4EC9C92F046</_MigrateToProjectGuid>` added to old project

## Build/Test Results
- ✅ **Build**: SUCCESSFUL — Both projects build with zero errors and zero warnings
- **Solution**: Builds successfully with both projects
- **New Project**: Compiles successfully, ready for incremental migration

## Success Criteria Checklist
- [x] New project folder created as sibling to old project folder
- [x] .csproj has correct TFM (net10.0) and package references (latest versions)
- [x] Program.cs has YARP forwarder and SystemWebAdapters registration
- [x] appsettings.json has ProxyTo key
- [x] launchSettings.json has ProxyTo pointing to verified old app URL
- [x] New project added to solution
- [x] Old project has _MigrateToProjectGuid property pointing to new project
- [x] New project builds with 0 errors

## Notes
- The scaffolding script handled all mechanical work automatically
- YARP will forward any unmatched requests from the new Core app to the old Framework app at `http://localhost:59274`
- Both apps can run side-by-side during incremental migration
- Old Framework project remains fully functional and unchanged (except for the GUID link property)

## Outcome
✅ **SUCCESS** — New ASP.NET Core 10.0 project scaffolded with YARP proxy configuration. Ready for incremental migration of controllers and business logic.
