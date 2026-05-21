# eShopLite Upgrade Summary

**Upgrade**: .NET Framework 4.8 → .NET 10.0 (LTS)  
**Branch**: `upgrade-dotnet-10`  
**Completed**: All 12 tasks

---

## What Was Upgraded

| Area | Before | After |
|------|--------|-------|
| **Framework** | .NET Framework 4.8 | .NET 10.0 (LTS) |
| **Web Framework** | ASP.NET MVC 5 (System.Web) | ASP.NET Core + Blazor Server |
| **Front-end** | MVC Razor Views | Blazor Server components |
| **Database** | SQL Server Express (LocalDB) | SQLite (file-based) |
| **DI Container** | Autofac | ASP.NET Core built-in DI |
| **EF Version** | EF 6.5.1 | EF 6.5.2 (kept, not migrated to EF Core) |
| **Project Format** | Legacy .csproj | SDK-style |
| **Startup** | Global.asax | Program.cs (minimal hosting model) |
| **Bundling** | System.Web.Optimization | Bootstrap 5.3 via CDN |

---

## New Project Structure

```
eShopLiteFx.sln
├── src/eShopLite.StoreFx/          ← Old .NET Framework project (net48, preserved)
└── src/eShopLite.StoreFx.Core/     ← New ASP.NET Core 10.0 project
	├── App.razor                    ← Blazor router
	├── _Imports.razor               ← Global Blazor usings
	├── Program.cs                   ← Minimal hosting + DI + startup
	├── appsettings.json             ← SQLite connection string
	├── Controllers/
	│   └── HomeController.cs        ← MVC controller (available for API use)
	├── Data/
	│   └── StoreDbContext.cs        ← EF6 + SQLite DbContext
	├── Models/
	│   ├── Product.cs
	│   └── StoreInfo.cs
	├── Pages/
	│   ├── _Host.cshtml             ← Blazor Server entry point
	│   ├── Index.razor              ← Home page
	│   ├── Products.razor           ← Products page
	│   ├── Stores.razor             ← Stores page
	│   └── Error.razor              ← Error page
	├── Services/
	│   └── StoreService.cs          ← Business logic
	├── Shared/
	│   └── MainLayout.razor         ← Blazor layout
	└── wwwroot/
		├── css/site.css
		└── images/ (9 product images)
```

---

## NuGet Package Summary

| Package | Version | Notes |
|---------|---------|-------|
| EntityFramework | 6.5.2 | Upgraded from 6.5.1 |
| System.Data.SQLite.EF6 | 2.0.3 | New — SQLite provider for EF6 |
| Microsoft.AspNetCore.SystemWebAdapters.CoreServices | 2.3.0 | System.Web compatibility shims |
| Newtonsoft.Json | 13.0.4 | Upgraded from 13.0.3 |
| Yarp.ReverseProxy | 2.3.0 | YARP proxy (scaffolded, no longer actively routing) |

---

## Post-Upgrade Steps (Manual)

### 1. Remove Old Framework Project
Once `eShopLite.StoreFx.Core` is validated in production:
```bash
# Remove old project from solution
dotnet sln eShopLiteFx.sln remove src/eShopLite.StoreFx/eShopLite.StoreFx.csproj
# Delete old project directory
rm -rf src/eShopLite.StoreFx
```

### 2. Remove YARP Dependency (Optional)
If the old Framework project is decommissioned, YARP is no longer needed:
- Remove `Yarp.ReverseProxy` from Core project
- Remove `builder.Services.AddHttpForwarder()` from Program.cs
- Remove `app.MapForwarder(...)` if still present

### 3. Add Test Project
No tests exist in the solution. Recommended test stack for .NET 10:
- `xUnit` for unit tests
- `bUnit` for Blazor component tests
- `Microsoft.AspNetCore.Mvc.Testing` for integration tests

---

## Deferred Work (Follow-On Efforts)

### EF Core Migration (Recommended)
EF 6.5.2 works on .NET Core but is not the long-term strategic path.
- **When**: After the .NET upgrade is stable in production
- **Effort**: Medium — models are simple (2 DbSets, 9 products, 2 stores)
- **Guide**: Use `migrating-ef6-code-first-to-ef-core` skill

### Nullable Reference Types
The Core project has `<Nullable>enable</Nullable>` set. Model string properties were made nullable (`string?`) to avoid warnings. Further hardening recommended:
- Audit all nullable usages
- Add proper null guards where needed

### Production Configuration
- Move SQLite db path to environment variable for production flexibility
- Configure HTTPS certificates
- Set up logging (Application Insights, Serilog, etc.)
- Enable health checks endpoint

### Remove YARP Scaffolding Artifacts
The `HomeController.cs` is no longer serving views (Blazor handles routing). Evaluate whether it should be repurposed as an API controller or removed.
