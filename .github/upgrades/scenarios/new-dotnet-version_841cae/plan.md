# .NET Framework 4.8 to .NET 10 Upgrade Plan

## Table of Contents

- [Executive Summary](#executive-summary)
- [Three-Phase Migration Overview](#three-phase-migration-overview)
- [Migration Strategy](#migration-strategy)
- [Detailed Dependency Analysis](#detailed-dependency-analysis)
- [Project-by-Project Plans](#project-by-project-plans)
- [Phase 2: Blazor Migration Plan](#phase-2-blazor-migration-plan)
- [Phase 3: SQLite Migration Plan](#phase-3-sqlite-migration-plan)
- [Package Update Reference](#package-update-reference)
- [Breaking Changes Catalog](#breaking-changes-catalog)
- [Testing & Validation Strategy](#testing--validation-strategy)
- [Risk Management](#risk-management)
- [Complexity & Effort Assessment](#complexity--effort-assessment)
- [Source Control Strategy](#source-control-strategy)
- [Success Criteria](#success-criteria)

---

## Executive Summary

### Scenario Description

This plan details a **comprehensive modernization** of **eShopLite.StoreFx**, encompassing three major transformations:

1. **Framework Migration**: .NET Framework 4.8 → .NET 10 (Long Term Support)
2. **UI Architecture Migration**: ASP.NET MVC 5 → Blazor Components
3. **Database Engine Migration**: SQL Express → SQLite

This is not a simple framework upgrade—it represents a **complete application modernization** involving fundamental architectural changes across the technology stack.

### Scope

**Projects Affected:**
- `src\eShopLite.StoreFx\eShopLite.StoreFx.csproj` (ASP.NET MVC web application)

**Current State:**
- **Framework**: .NET Framework 4.8 (net48)
- **UI Technology**: ASP.NET MVC 5 with Razor views
- **Database**: SQL Express with Entity Framework 6
- **Project Format**: Non-SDK-style
- **NuGet Packages**: 24 (19 compatible, 2 incompatible, 3 requiring upgrades)
- **Lines of Code**: 512 across 16 code files
- **Estimated Initial Changes**: 69+ lines (13.5% of codebase for framework migration alone)

**Target State:**
- **Framework**: .NET 10 (net10.0)
- **UI Technology**: Blazor Components (Server or WebAssembly)
- **Database**: SQLite with Entity Framework Core 10
- **Project Format**: SDK-style
- **Architecture**: Modern .NET Core patterns throughout

### Multi-Phase Transformation Strategy

⚠️ **CRITICAL SCOPE EXPANSION**: The addition of Blazor and SQLite migrations transforms this from a high-complexity framework upgrade into an **extremely high-risk, multi-dimensional modernization** requiring phased execution.

**Recommended Approach: Three-Phase Sequential Migration**

Given the compounded complexity of three simultaneous architectural changes, we recommend **sequential phasing** rather than all-at-once:

#### Phase 1: .NET 10 + ASP.NET Core MVC (Foundation)
**Duration Estimate**: High complexity  
**Risk Level**: 🔴 High  
**Deliverable**: Application running on .NET 10 with ASP.NET Core MVC (same UI technology, different framework)

**Scope**:
- Project file conversion to SDK-style
- Framework migration to .NET 10
- ASP.NET MVC 5 → ASP.NET Core MVC
- Package ecosystem restructuring
- Application startup migration (Global.asax → Program.cs)
- DI migration (Autofac.Mvc5 → built-in DI)
- Routing, filters, and configuration migration
- Keep SQL Express + EF6 (or migrate to EF Core)
- Keep Razor MVC views

**Rationale**: Establishes stable .NET 10 foundation before UI transformation.

---

#### Phase 2: ASP.NET Core MVC → Blazor Components (UI Transformation)
**Duration Estimate**: Very high complexity  
**Risk Level**: 🔴 Critical  
**Deliverable**: Application using Blazor components with .NET 10 backend

**Scope**:
- Analyze current MVC views, controllers, and UI patterns
- Design Blazor component architecture
- Choose Blazor hosting model (Server vs. WebAssembly vs. Hybrid)
- Recreate UI as Blazor components (maintain functionality, update design)
- Implement Blazor routing and navigation
- Refactor controllers to API controllers (or minimal APIs)
- Update services to support Blazor component model
- Migrate JavaScript/jQuery logic to Blazor C# (where appropriate)
- Move static assets (CSS, images) to Blazor folder structure
- Remove obsolete MVC views, controllers, and related code
- Test component interactivity and data binding

**Rationale**: UI transformation on stable .NET 10 foundation; no framework changes during UI rewrite.

---

#### Phase 3: SQL Express → SQLite (Database Migration)
**Duration Estimate**: Medium-high complexity  
**Risk Level**: 🟡 Medium-High  
**Deliverable**: Application using SQLite database

**Scope**:
- Install SQLite NuGet packages (Microsoft.EntityFrameworkCore.Sqlite)
- Update connection string in appsettings.json
- Create SQLite database file
- Migrate EF configurations for SQLite (data type mappings, constraints)
- Export data from SQL Express
- Import data to SQLite
- Test all database operations (CRUD, queries, transactions)
- Update any SQL Express-specific queries or features
- Validate data integrity after migration

**Rationale**: Isolated database change on stable .NET 10 + Blazor foundation.

---

### Alternative: All-At-Once (NOT RECOMMENDED)

Attempting all three migrations simultaneously is **extremely high-risk** and **NOT RECOMMENDED** because:

❌ **Compounded Complexity**: Three major architectural changes intersect, creating exponential debugging difficulty  
❌ **No Intermediate Validation**: Cannot test each transformation independently  
❌ **Rollback Difficulty**: Impossible to isolate which change caused issues  
❌ **Extended Non-Functional State**: Application broken for entire migration duration  
❌ **Team Overload**: Requires expertise in .NET Core, Blazor, and database migration simultaneously

**If you choose all-at-once despite these risks**, acknowledge:
- Development time will be significantly longer
- Risk of catastrophic failure is high
- Rollback may require complete restart
- Testing complexity is exponentially higher

**This plan will proceed with the RECOMMENDED phased approach unless explicitly directed otherwise.**

### Expanded Metrics (All Phases)

| Metric | Phase 1 (Framework) | Phase 2 (Blazor) | Phase 3 (SQLite) | Total |
| :--- | :---: | :---: | :---: | :---: |
| **Projects Affected** | 1 | 1 | 1 | 1 |
| **LOC to Modify** | 69+ (13.5%) | ~400+ (80%+ of UI) | ~20-50 | ~500+ (95%+) |
| **New Files Created** | ~5 | ~20-40 (components) | ~2 | ~30-50 |
| **Files Deleted** | ~8 (App_Start, Global.asax) | ~10-15 (MVC views/controllers) | 0 | ~20+ |
| **Package Changes** | 15 (remove/update/add) | ~5-10 (Blazor packages) | ~3 (SQLite packages) | ~25 |
| **API Breaking Changes** | 67+ | N/A (architectural) | ~5-10 (EF provider) | 75+ |
| **Risk Level** | 🔴 High | 🔴 Critical | 🟡 Medium-High | 🔴🔴 Extreme (if all-at-once) |

### Complexity Assessment (Revised)

**Overall Complexity: 🔴🔴 EXTREME (Multi-Phase Transformation)**

This modernization is classified as **EXTREME** due to:

**Phase 1 (Framework Migration)**:
1. ✅ Paradigm shift: .NET Framework → .NET Core
2. ✅ System.Web dependencies: 69 API incompatibilities
3. ✅ Non-SDK project conversion
4. ✅ Application startup: Global.asax → Program.cs
5. ✅ DI container: Autofac.Mvc5 → built-in services
6. ✅ Routing architecture: Complete replacement

**Phase 2 (Blazor Migration)** - **NEW**:
7. ✅ **UI Paradigm Shift**: Server-rendered MVC → Interactive Blazor components
8. ✅ **Stateful Components**: Transition from stateless MVC to stateful component model
9. ✅ **JavaScript/C# Boundary**: Migrate jQuery/JavaScript to Blazor C# (or interop)
10. ✅ **Routing Model**: MVC routing → Blazor routing (@page directives)
11. ✅ **Controller Architecture**: MVC controllers → API controllers or minimal APIs
12. ✅ **Form Handling**: MVC form posts → Blazor data binding and events

**Phase 3 (SQLite Migration)** - **NEW**:
13. ✅ **Database Engine**: SQL Express → SQLite (different feature sets)
14. ✅ **Data Type Mappings**: SQL Server types → SQLite types
15. ✅ **Data Migration**: Export/import without data loss
16. ✅ **EF Provider**: EF6/EF Core SQL Server provider → EF Core SQLite provider
17. ✅ **Query Compatibility**: SQL Server-specific syntax → SQLite-compatible

**Critical Issues (Expanded)**:
- ⚠️ **Autofac.Mvc5** incompatible—migrate to ASP.NET Core DI (Phase 1)
- ⚠️ **Microsoft.AspNet.Web.Optimization** incompatible—remove in Phase 1, rethink in Phase 2
- ⚠️ **Antlr 3.5.0.2** deprecated—upgrade to Antlr4 4.6.6 (Phase 1)
- 🔴 **Entity Framework 6** → **EF Core 10** migration required for SQLite (Phase 3)
- 🔴 **MVC → Blazor** requires complete UI rewrite (Phase 2)
- 🔴 **SQL Express → SQLite** requires data migration and query validation (Phase 3)
- 🔴 **Component Design** requires architectural decisions: Server, WASM, or Hybrid? (Phase 2)
- 🔴 **JavaScript Dependencies** (jQuery, etc.) need migration strategy for Blazor (Phase 2)

### Expected Timeline (Phased Approach)

**Phase 1: .NET 10 + ASP.NET Core MVC**
- Planning: Complete (this document)
- Execution: High complexity
- Testing: High complexity
- **Total**: Significant effort

**Phase 2: Blazor Component Migration**
- Planning: Requires architectural design sessions
- Execution: Very high complexity (UI complete rewrite)
- Testing: Very high complexity (component testing + integration)
- **Total**: Very significant effort

**Phase 3: SQLite Migration**
- Planning: Medium effort
- Execution: Medium complexity
- Testing: Medium complexity (data integrity focus)
- **Total**: Moderate effort

**Total Project**: **Extremely significant effort** spanning all three phases

### Success Criteria (High-Level)

**Phase 1 Complete**:
- ✅ Application runs on .NET 10
- ✅ ASP.NET Core MVC functional
- ✅ All MVC features work (same UI)
- ✅ SQL Express database still functional

**Phase 2 Complete**:
- ✅ Application uses Blazor components
- ✅ All UI functionality recreated
- ✅ Navigation and routing work
- ✅ No MVC views remain

**Phase 3 Complete**:
- ✅ Application uses SQLite database
- ✅ All data migrated successfully
- ✅ All database operations functional
- ✅ No SQL Express dependencies remain

**Final Success**:
- ✅ Application fully modernized on .NET 10 + Blazor + SQLite
- ✅ All functionality preserved or improved
- ✅ Performance acceptable
- ✅ No critical bugs

---

## Three-Phase Migration Overview

This section provides detailed planning for each of the three migration phases. Each phase is designed to be independently executable, testable, and deployable.

### Phase 1: .NET 10 + ASP.NET Core MVC Foundation

**Goal**: Migrate framework and architecture while keeping UI technology (MVC/Razor) intact.

#### Phase 1 Scope

**In Scope**:
- ✅ Project file conversion (non-SDK → SDK-style)
- ✅ Framework migration (.NET Framework 4.8 → .NET 10)
- ✅ ASP.NET MVC 5 → ASP.NET Core MVC (controllers + Razor views)
- ✅ Package ecosystem restructuring
- ✅ Application startup (Global.asax → Program.cs)
- ✅ Dependency injection (Autofac.Mvc5 → built-in DI)
- ✅ Routing (RouteCollection → ASP.NET Core routing)
- ✅ Configuration (web.config → appsettings.json)
- ✅ Keep Entity Framework 6 with SQL Express (OR migrate to EF Core during this phase)

**Out of Scope**:
- ❌ Blazor migration (Phase 2)
- ❌ SQLite migration (Phase 3)
- ❌ UI redesign (Phase 2)

#### Phase 1 Deliverables

1. ✅ SDK-style project targeting net10.0
2. ✅ Application runs on .NET 10 runtime
3. ✅ ASP.NET Core MVC with same UI/UX as original
4. ✅ All controllers functional
5. ✅ All Razor views render correctly
6. ✅ SQL Express database connectivity working
7. ✅ All features functional (same as .NET Framework version)

#### Phase 1 Success Criteria

- [ ] Project builds with 0 errors
- [ ] Application starts successfully
- [ ] All pages load and render correctly
- [ ] All forms submit successfully
- [ ] Database CRUD operations work
- [ ] No functional regressions
- [ ] Performance acceptable

**Phase 1 Plan Location**: See [Migration Strategy](#migration-strategy), [Project-by-Project Plans](#project-by-project-plans), and [Breaking Changes Catalog](#breaking-changes-catalog) sections below for complete Phase 1 details.

---

### Phase 2: Blazor Component Migration

**Goal**: Transform UI from server-rendered MVC/Razor to interactive Blazor components.

⚠️ **Prerequisite**: Phase 1 must be complete and stable before starting Phase 2.

#### Phase 2 Architectural Decisions

Before starting Phase 2 execution, make these critical decisions:

**Decision 1: Blazor Hosting Model**

Choose ONE of the following:

| Hosting Model | Pros | Cons | Recommendation |
| :--- | :--- | :--- | :--- |
| **Blazor Server** | Easier migration; real-time updates; smaller download | Requires persistent connection; server load per user | ✅ **Recommended** for eShop (simpler, fewer changes) |
| **Blazor WebAssembly** | Offline capable; lower server load | Large initial download; migration complexity | Consider if offline is critical |
| **Blazor Hybrid** (Auto mode) | Best of both; server first, then WASM | Complex; .NET 8+ feature | Advanced scenario |

**Decision 2: API Strategy**

Since Blazor components run on client side (WASM) or server side (Server), you need APIs:

| Approach | Description | When to Use |
| :--- | :--- | :--- |
| **Refactor Controllers to API Controllers** | Keep existing controllers, remove View() calls, return JSON | If controller logic is reusable |
| **Minimal APIs** | Create new lightweight API endpoints | For new greenfield API design |
| **Mix** | API controllers for complex, minimal APIs for simple | Pragmatic approach |

**Decision 3: UI Design Refresh**

As requested, you want to "update the design but keep the same functionality":

- Define new design language (Bootstrap 5, Material, Fluent, custom?)
- Decide on component library (MudBlazor, Radzen, Telerik, pure CSS?)
- Plan responsive design improvements

#### Phase 2 Analysis Phase

**Before writing code**, analyze current application:

**Step 1: Inventory Current MVC Application**

Document:
- [ ] List all controllers and actions (e.g., HomeController: Index, About, Contact)
- [ ] List all Razor views and partials (e.g., Views/Home/Index.cshtml, _Layout.cshtml)
- [ ] Document view models and data passed to views
- [ ] Identify form submissions and model binding
- [ ] Document jQuery/JavaScript usage (validation, AJAX, UI effects)
- [ ] List static assets (CSS, images, fonts)
- [ ] Document routing patterns

**Current Application Structure** (from assessment):
```
Controllers/
  HomeController.cs          → Actions: Index(), About(), Contact()?
  [Other controllers]

Views/
  Home/
    Index.cshtml
    About.cshtml
    [Other views]
  Shared/
    _Layout.cshtml
    Error.cshtml
    [Partials]

Scripts/
  jquery-{version}.js
  jquery.validate*
  bootstrap.js
  [Other JS]

Content/
  bootstrap.css
  site.css
  [Other CSS]
```

**Step 2: Design Blazor Component Structure**

Map MVC views to Blazor components:

| MVC View | Blazor Component | Notes |
| :--- | :--- | :--- |
| Views/Home/Index.cshtml | Pages/Index.razor | @page "/" |
| Views/Home/About.cshtml | Pages/About.razor | @page "/about" |
| Views/Home/Contact.cshtml | Pages/Contact.razor | @page "/contact", form handling |
| Views/Shared/_Layout.cshtml | Shared/MainLayout.razor | Layout component |
| Views/Shared/_NavMenu.cshtml | Shared/NavMenu.razor | Navigation component |
| [Product list view] | Pages/Products/ProductList.razor | Example |
| [Product details view] | Pages/Products/ProductDetails.razor | Example with parameter |

**Step 3: Component Decomposition**

Break pages into reusable components:

Example for Product List page:
```
ProductList.razor (page)
├── ProductSearchBar.razor (component)
├── ProductFilters.razor (component)
├── ProductGrid.razor (component)
│   └── ProductCard.razor (component) [repeated]
└── Pagination.razor (component)
```

#### Phase 2 Execution Steps

**2.1 Project Configuration**

1. **Add Blazor NuGet Packages**:
   ```xml
   <PackageReference Include="Microsoft.AspNetCore.Components" Version="10.0.0" />
   <PackageReference Include="Microsoft.AspNetCore.Components.Web" Version="10.0.0" />
   ```

   For Blazor Server:
   ```xml
   <PackageReference Include="Microsoft.AspNetCore.Components.Server" Version="10.0.0" />
   ```

   For Blazor WebAssembly (if chosen):
   ```xml
   <PackageReference Include="Microsoft.AspNetCore.Components.WebAssembly" Version="10.0.0" />
   <PackageReference Include="Microsoft.AspNetCore.Components.WebAssembly.Server" Version="10.0.0" />
   ```

2. **Update Program.cs** to enable Blazor:

   For Blazor Server:
   ```csharp
   builder.Services.AddRazorPages();
   builder.Services.AddServerSideBlazor();

   app.MapBlazorHub();
   app.MapFallbackToPage("/_Host");
   ```

3. **Create Blazor Folder Structure**:
   ```
   Pages/              ← Blazor pages (@page directive)
   Shared/             ← Layout and shared components
   Components/         ← Reusable components
   Services/           ← Services for Blazor components
   wwwroot/            ← Static files (already exists from Phase 1)
   ```

**2.2 Create Blazor Host Page**

Create `Pages/_Host.cshtml`:
```cshtml
@page "/"
@addTagHelper *, Microsoft.AspNetCore.Mvc.TagHelpers

<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="utf-8" />
    <meta name="viewport" content="width=device-width, initial-scale=1.0" />
    <title>eShopLite</title>
    <base href="/" />
    <link rel="stylesheet" href="~/lib/bootstrap/dist/css/bootstrap.min.css" />
    <link rel="stylesheet" href="~/css/site.css" />
    <component type="typeof(HeadOutlet)" render-mode="ServerPrerendered" />
</head>
<body>
    <component type="typeof(App)" render-mode="ServerPrerendered" />

    <script src="_framework/blazor.server.js"></script>
</body>
</html>
```

Create `App.razor`:
```razor
<Router AppAssembly="@typeof(App).Assembly">
    <Found Context="routeData">
        <RouteView RouteData="@routeData" DefaultLayout="@typeof(MainLayout)" />
    </Found>
    <NotFound>
        <PageTitle>Not found</PageTitle>
        <LayoutView Layout="@typeof(MainLayout)">
            <p role="alert">Sorry, there's nothing at this address.</p>
        </LayoutView>
    </NotFound>
</Router>
```

**2.3 Create Layout Component**

Migrate `Views/Shared/_Layout.cshtml` → `Shared/MainLayout.razor`:

**Before (MVC Razor)**:
```cshtml
<!DOCTYPE html>
<html>
<head>
    <title>@ViewBag.Title</title>
    @RenderSection("styles", required: false)
</head>
<body>
    @RenderBody()
    @RenderSection("scripts", required: false)
</body>
</html>
```

**After (Blazor)**:
```razor
@inherits LayoutComponentBase

<div class="page">
    <div class="sidebar">
        <NavMenu />
    </div>

    <main>
        <div class="top-row px-4">
            <a href="https://docs.microsoft.com/aspnet/" target="_blank">About</a>
        </div>

        <article class="content px-4">
            @Body
        </article>
    </main>
</div>
```

**2.4 Migrate Each View to Blazor Component**

**Example: Home/Index View**

**Before (MVC Razor View - Views/Home/Index.cshtml)**:
```cshtml
@model HomeViewModel

<div class="text-center">
    <h1 class="display-4">Welcome</h1>
    <p>@Model.Message</p>
</div>
```

**After (Blazor Component - Pages/Index.razor)**:
```razor
@page "/"
@inject IHomeService HomeService

<PageTitle>Home</PageTitle>

<div class="text-center">
    <h1 class="display-4">Welcome</h1>
    <p>@message</p>
</div>

@code {
    private string message = string.Empty;

    protected override async Task OnInitializedAsync()
    {
        message = await HomeService.GetWelcomeMessageAsync();
    }
}
```

**2.5 Convert Controllers to API Controllers**

**Before (MVC Controller)**:
```csharp
public class HomeController : Controller
{
    public IActionResult Index()
    {
        var model = new HomeViewModel { Message = "Welcome!" };
        return View(model);
    }
}
```

**After (API Controller)**:
```csharp
[ApiController]
[Route("api/[controller]")]
public class HomeController : ControllerBase
{
    [HttpGet("message")]
    public async Task<ActionResult<string>> GetWelcomeMessage()
    {
        return Ok("Welcome!");
    }
}
```

Or using Minimal APIs:
```csharp
// In Program.cs
app.MapGet("/api/home/message", () => "Welcome!");
```

**2.6 Migrate Forms and Data Binding**

**Before (MVC Form - Contact.cshtml)**:
```cshtml
@model ContactViewModel

<form asp-action="Contact" method="post">
    <div asp-validation-summary="ModelOnly"></div>

    <div class="form-group">
        <label asp-for="Name"></label>
        <input asp-for="Name" class="form-control" />
        <span asp-validation-for="Name"></span>
    </div>

    <button type="submit">Submit</button>
</form>
```

**After (Blazor Form - Contact.razor)**:
```razor
@page "/contact"
@inject IContactService ContactService

<PageTitle>Contact</PageTitle>

<h2>Contact Us</h2>

<EditForm Model="@contactModel" OnValidSubmit="@HandleValidSubmit">
    <DataAnnotationsValidator />
    <ValidationSummary />

    <div class="form-group">
        <label>Name:</label>
        <InputText @bind-Value="contactModel.Name" class="form-control" />
        <ValidationMessage For="@(() => contactModel.Name)" />
    </div>

    <button type="submit" class="btn btn-primary">Submit</button>
</EditForm>

@if (submitted)
{
    <p class="text-success">Thank you for contacting us!</p>
}

@code {
    private ContactModel contactModel = new();
    private bool submitted = false;

    private async Task HandleValidSubmit()
    {
        await ContactService.SubmitContactAsync(contactModel);
        submitted = true;
    }
}
```

**2.7 Handle JavaScript Interop**

If current app uses jQuery/JavaScript, decide:

**Option 1: Migrate to Blazor C#** (preferred where possible)
```razor
@code {
    private ElementReference myElement;

    private async Task DoSomething()
    {
        // Pure C# logic instead of jQuery
    }
}
```

**Option 2: JavaScript Interop** (when necessary)
```razor
@inject IJSRuntime JS

@code {
    protected override async Task OnAfterRenderAsync(bool firstRender)
    {
        if (firstRender)
        {
            await JS.InvokeVoidAsync("myJavaScriptFunction", "parameter");
        }
    }
}
```

**2.8 Migrate Static Assets**

**Current Structure** (from Phase 1):
```
wwwroot/
  lib/
    bootstrap/
    jquery/
  css/
    site.css
  images/
```

**Updated for Blazor**:
```
wwwroot/
  lib/
    bootstrap/        ← Keep if using Bootstrap
  css/
    app.css          ← Blazor-specific styles
    site.css         ← Existing styles (keep what's needed)
  images/            ← Keep
  js/
    interop.js       ← JS interop functions (if needed)
```

Update references in `_Host.cshtml` or `index.html`.

**2.9 Update Routing**

Blazor routing uses `@page` directives:

```razor
@page "/products"
@page "/products/{id:int}"

@code {
    [Parameter]
    public int Id { get; set; }
}
```

Update all navigation links:

**Before (MVC)**:
```cshtml
<a asp-controller="Home" asp-action="Index">Home</a>
```

**After (Blazor)**:
```razor
<NavLink href="/" Match="NavLinkMatch.All">Home</NavLink>
```

**2.10 Remove Obsolete MVC Code**

Once all functionality migrated to Blazor:

Delete:
- [ ] `Controllers/` folder (keep API controllers if using)
- [ ] `Views/` folder (all `.cshtml` views)
- [ ] `App_Start/` folder (if any remains from Phase 1)
- [ ] MVC-specific packages

Update `Program.cs`:
- Remove `builder.Services.AddControllersWithViews()` (unless keeping API controllers)
- Remove `app.MapControllerRoute()` (unless using API controllers)

#### Phase 2 Testing Strategy

**Component-Level Testing**:
- [ ] Each component renders correctly
- [ ] Component parameters bind correctly
- [ ] Component events fire correctly
- [ ] Component state management works

**Page-Level Testing**:
- [ ] All pages accessible via routing
- [ ] Page parameters work (e.g., `/products/123`)
- [ ] Navigation between pages works
- [ ] Browser back/forward buttons work

**Form Testing**:
- [ ] Forms display correctly
- [ ] Validation triggers correctly
- [ ] Form submission works
- [ ] Success/error messages display

**Integration Testing**:
- [ ] Components communicate correctly
- [ ] Service calls work
- [ ] Database operations functional
- [ ] Authentication/authorization (if applicable)

**UI/UX Testing**:
- [ ] Design updated as intended
- [ ] Responsive design works
- [ ] Accessibility maintained
- [ ] Performance acceptable (component load times)

#### Phase 2 Success Criteria

- [ ] All pages recreated as Blazor components
- [ ] All functionality preserved
- [ ] Design updated as specified
- [ ] Routing and navigation functional
- [ ] Forms and data entry working
- [ ] No MVC views/controllers remain (except API controllers)
- [ ] Static assets migrated
- [ ] Application performs well
- [ ] No critical bugs

---

### Phase 3: SQLite Migration

**Goal**: Replace SQL Express database with SQLite.

⚠️ **Prerequisite**: Phase 2 must be complete and stable before starting Phase 3.

#### Phase 3 Analysis Phase

**Step 1: Analyze Current Database**

Document:
- [ ] Current connection string (in appsettings.json from Phase 1)
- [ ] Database name and location
- [ ] All tables and relationships
- [ ] Data types used
- [ ] Stored procedures (SQLite doesn't support—need migration plan)
- [ ] Views (SQLite supports—verify compatibility)
- [ ] Triggers (SQLite supports—verify compatibility)
- [ ] Indexes (SQLite supports—recreate)
- [ ] Constraints (foreign keys, unique, etc.)

**Step 2: Assess SQLite Compatibility**

| Feature | SQL Server/Express | SQLite | Action Required |
| :--- | :--- | :--- | :--- |
| **Data Types** | Many specific types | Limited types (INTEGER, REAL, TEXT, BLOB) | Map types |
| **AUTO_INCREMENT** | IDENTITY | AUTOINCREMENT | Update entity configs |
| **Stored Procedures** | Supported | NOT supported | Migrate to EF queries or code |
| **Views** | Supported | Supported | Verify syntax |
| **Triggers** | Supported | Supported (limited) | Verify syntax |
| **Full-text Search** | Supported | Supported (FTS5) | May need reconfiguration |
| **JSON** | Supported | Supported | Usually compatible |
| **Transactions** | Supported | Supported | Usually compatible |

**Step 3: Plan Data Migration**

Decision: Will you migrate existing data or start fresh?

| Approach | When to Use | Steps |
| :--- | :--- | :--- |
| **Migrate Existing Data** | Production system with valuable data | Export → Import with mapping |
| **Start Fresh** | Development or demo system | Just create new empty DB |
| **Hybrid** | Some tables migrate, others fresh | Selective export/import |

#### Phase 3 Execution Steps

**3.1 Install SQLite Packages**

Update project file:
```xml
<!-- Remove (if present) -->
<PackageReference Include="Microsoft.EntityFrameworkCore.SqlServer" Version="X.X.X" />

<!-- Add -->
<PackageReference Include="Microsoft.EntityFrameworkCore.Sqlite" Version="10.0.0" />
<PackageReference Include="Microsoft.EntityFrameworkCore.Design" Version="10.0.0" />
```

**3.2 Update Connection String**

**Before (SQL Express - appsettings.json)**:
```json
{
  "ConnectionStrings": {
    "DefaultConnection": "Server=.\\SQLEXPRESS;Database=eShopLiteDb;Trusted_Connection=True;MultipleActiveResultSets=true"
  }
}
```

**After (SQLite - appsettings.json)**:
```json
{
  "ConnectionStrings": {
    "DefaultConnection": "Data Source=eShopLite.db"
  }
}
```

**3.3 Update DbContext Configuration**

**Before (SQL Server)**:
```csharp
// In Program.cs
builder.Services.AddDbContext<AppDbContext>(options =>
    options.UseSqlServer(builder.Configuration.GetConnectionString("DefaultConnection")));
```

**After (SQLite)**:
```csharp
// In Program.cs
builder.Services.AddDbContext<AppDbContext>(options =>
    options.UseSqlite(builder.Configuration.GetConnectionString("DefaultConnection")));
```

**3.4 Update Entity Configurations for SQLite**

Review and update entity configurations:

**Data Type Mappings**:

| SQL Server | SQLite | EF Core Mapping |
| :--- | :--- | :--- |
| int, bigint | INTEGER | No change needed |
| decimal, money | REAL | Consider precision loss |
| nvarchar, varchar | TEXT | No change needed |
| datetime, datetime2 | TEXT (ISO8601) | Usually automatic |
| bit | INTEGER (0/1) | No change needed |
| uniqueidentifier (GUID) | TEXT | Configure as string |
| varbinary | BLOB | No change needed |

**Example Entity Update**:
```csharp
public class Product
{
    public int Id { get; set; }  // INTEGER - OK
    public string Name { get; set; }  // TEXT - OK

    // May need adjustment for SQLite
    [Column(TypeName = "decimal(18,2)")]  // SQL Server specific
    public decimal Price { get; set; }
}
```

For SQLite, simplify:
```csharp
public class Product
{
    public int Id { get; set; }
    public string Name { get; set; }
    public decimal Price { get; set; }  // SQLite will use REAL
}
```

**3.5 Handle Identity/Auto-Increment**

SQL Server `IDENTITY` → SQLite `AUTOINCREMENT`:

Usually automatic, but verify:
```csharp
public class Product
{
    [DatabaseGenerated(DatabaseGeneratedOption.Identity)]
    public int Id { get; set; }
}
```

**3.6 Create SQLite Database**

**Option 1: Use EF Migrations** (recommended):
```bash
# If using EF Core (not EF6)
dotnet ef migrations add InitialCreate
dotnet ef database update
```

**Option 2: Manual Creation**:
```csharp
// In Program.cs, after builder.Build()
using (var scope = app.Services.CreateScope())
{
    var context = scope.ServiceProvider.GetRequiredService<AppDbContext>();
    context.Database.EnsureCreated();
}
```

This creates `eShopLite.db` file in the application directory.

**3.7 Migrate Data (if needed)**

**Export from SQL Express**:

Option 1 - Using Code:
```csharp
// Connect to SQL Server and export to JSON/CSV
using var sqlContext = new AppDbContext(sqlServerOptions);
var products = await sqlContext.Products.ToListAsync();
var json = JsonSerializer.Serialize(products);
File.WriteAllText("products.json", json);
```

Option 2 - Using SQL Server Management Studio:
- Export tables to CSV files
- Write import script for SQLite

**Import to SQLite**:
```csharp
// Read exported data and insert into SQLite
var json = File.ReadAllText("products.json");
var products = JsonSerializer.Deserialize<List<Product>>(json);

using var sqliteContext = new AppDbContext(sqliteOptions);
sqliteContext.Products.AddRange(products);
await sqliteContext.SaveChangesAsync();
```

**3.8 Update Queries for SQLite Compatibility**

**Potential Issues**:

1. **String Comparison** (case sensitivity):
   - SQL Server: Case-insensitive by default
   - SQLite: Case-sensitive by default
   - Fix: Use `.ToLower()` or `.ToUpper()` for consistency

2. **Date Functions**:
   - SQL Server: `GETDATE()`, `DATEADD()`
   - SQLite: `datetime('now')`, different syntax
   - Fix: Use EF Core functions or LINQ

3. **LIKE Queries**:
   - Usually compatible, but test thoroughly

**Example Query Update**:

**Before (SQL Server specific)**:
```csharp
var products = context.Products
    .Where(p => EF.Functions.Like(p.Name, searchTerm))
    .ToList();
```

**After (SQLite compatible)**:
```csharp
var products = context.Products
    .Where(p => p.Name.ToLower().Contains(searchTerm.ToLower()))
    .ToList();
```

**3.9 Handle Stored Procedures** (if any)

⚠️ **SQLite does NOT support stored procedures**.

If current application uses stored procedures:

**Option 1: Convert to EF Core Queries**:
```csharp
// Instead of EXEC GetProductsByCategory @CategoryId
var products = context.Products
    .Where(p => p.CategoryId == categoryId)
    .ToList();
```

**Option 2: Convert to Application Code**:
```csharp
// Move stored procedure logic to service class
public class ProductService
{
    public async Task<List<Product>> GetProductsByCategoryAsync(int categoryId)
    {
        // Logic that was in stored procedure
        return await _context.Products
            .Where(p => p.CategoryId == categoryId)
            .Include(p => p.Category)
            .OrderBy(p => p.Name)
            .ToListAsync();
    }
}
```

**3.10 Include Database File in Project**

Add to `.csproj`:
```xml
<ItemGroup>
  <None Update="eShopLite.db">
    <CopyToOutputDirectory>PreserveNewest</CopyToOutputDirectory>
  </None>
</ItemGroup>
```

This ensures the database file is copied to the output directory during build.

**3.11 Remove SQL Express Dependencies**

Remove:
- [ ] `Microsoft.EntityFrameworkCore.SqlServer` package (if present)
- [ ] SQL Server-specific NuGet packages
- [ ] SQL Express installation requirements from documentation

Update:
- [ ] Deployment documentation (no SQL Server required)
- [ ] Development setup documentation
- [ ] Connection string examples

#### Phase 3 Testing Strategy

**Database Connectivity**:
- [ ] Application connects to SQLite database
- [ ] Database file created successfully
- [ ] Connection string correct

**Data Integrity**:
- [ ] All tables created
- [ ] All relationships preserved
- [ ] All data migrated correctly (if applicable)
- [ ] No data loss

**CRUD Operations**:
- [ ] Create (INSERT) works
- [ ] Read (SELECT) works
- [ ] Update works
- [ ] Delete works

**Query Compatibility**:
- [ ] All queries execute successfully
- [ ] Query results match expected output
- [ ] Performance acceptable

**Transaction Support**:
- [ ] Transactions work correctly
- [ ] Rollback works
- [ ] Commit works

**Constraint Validation**:
- [ ] Primary keys enforced
- [ ] Foreign keys enforced
- [ ] Unique constraints enforced
- [ ] Check constraints work (if any)

#### Phase 3 Success Criteria

- [ ] SQLite packages installed
- [ ] Connection string updated
- [ ] SQLite database created
- [ ] Data migrated successfully (if applicable)
- [ ] All database operations functional
- [ ] No SQL Server dependencies remain
- [ ] Application performs well with SQLite
- [ ] No data integrity issues

---

### Cross-Phase Considerations

**Source Control Strategy** (applies to all phases):

Each phase should have its own branch:
```
main (production)
  ├── upgrade-to-NET10 (Phase 1 - .NET 10 + ASP.NET Core MVC)
  ├── upgrade-to-NET10-blazor (Phase 2 - Blazor migration)
  └── upgrade-to-NET10-sqlite (Phase 3 - SQLite migration)
```

OR sequential branching:
```
main → upgrade-to-NET10 (Phase 1) → merge to main
main → blazor-migration (Phase 2) → merge to main  
main → sqlite-migration (Phase 3) → merge to main
```

**Testing Between Phases**:

After each phase, perform **full regression testing** before proceeding to next phase.

**Deployment Between Phases**:

Consider deploying each phase to production sequentially:
- Deploy Phase 1 → Stabilize → Deploy Phase 2 → Stabilize → Deploy Phase 3

This reduces risk by allowing rollback to previous stable state.

---

## Migration Strategy

⚠️ **Note**: This section details **Phase 1 only** (.NET 10 + ASP.NET Core MVC migration). For Phase 2 (Blazor) and Phase 3 (SQLite) strategies, see the [Three-Phase Migration Overview](#three-phase-migration-overview) section above.

### Approach Selection

**Selected: All-At-Once Strategy** (for Phase 1 framework migration)

This migration will upgrade the single project in one comprehensive, atomic operation. All project file changes, package updates, architectural transformations, and code modifications will be performed together before building and testing.

### Justification

**Why All-At-Once:**

1. **Single Project Context**: With only one project in the solution, there are no multi-project dependencies to manage incrementally.

2. **Architectural Atomicity**: The migration involves deeply interconnected changes:
   - Project format conversion affects how packages are referenced
   - Framework change affects which APIs are available
   - Application startup patterns are completely replaced
   - Routing, DI, and middleware systems are interdependent

   These changes cannot be tested in isolation—the application must be fully migrated to build successfully.

3. **No Intermediate State**: There is no viable "partially migrated" state. The application either:
   - Runs on .NET Framework 4.8 with System.Web, OR
   - Runs on .NET 10 with ASP.NET Core

   No hybrid configuration exists.

4. **Framework Paradigm Shift**: This is not a version upgrade within the same framework family—it's a complete platform migration. Incremental approaches don't reduce risk because:
   - .NET Framework and .NET Core use fundamentally different runtime environments
   - ASP.NET MVC 5 and ASP.NET Core MVC have different request pipelines
   - The entire application must be rewritten to use new patterns

5. **Clean Testing Boundary**: Atomic migration provides a clear testing checkpoint: "Does the application build and run on .NET 10?" Partial migrations would leave unclear validation points.

**Why NOT Incremental:**
- ❌ Cannot multi-target .NET Framework and .NET Core in a web application
- ❌ No meaningful intermediate milestones exist
- ❌ Incremental approach would multiply complexity without reducing risk
- ❌ Would require maintaining two parallel application startup configurations

### All-At-Once Strategy: Specific Considerations

**Ordering Principles:**

1. **Infrastructure First**: Project file and package updates establish the foundation
2. **Entry Point Next**: Application startup (Global.asax → Program.cs) must be functional
3. **Framework Services**: DI, routing, middleware configured to support controllers
4. **Application Code Last**: Controllers and views updated once infrastructure is ready

**Batching Approach:**

All changes will be batched into a **single comprehensive task**:
- Project file conversion to SDK-style
- TargetFramework update to net10.0
- All package additions/updates/removals
- All architectural code changes (startup, DI, routing, middleware)
- All API compatibility fixes in controllers and views
- Build and resolve all compilation errors
- Validate application functionality

**Risk Management:**

While All-At-Once involves a larger change surface, risk is mitigated by:
- ✅ **Clear Rollback Point**: Git branch allows immediate rollback to working .NET Framework version
- ✅ **Comprehensive Assessment**: We have complete visibility into all required changes
- ✅ **Documented Breaking Changes**: Every incompatible API is cataloged with migration path
- ✅ **Single Project Scope**: Limited blast radius compared to multi-project solutions
- ✅ **Testing Checkpoint**: Clear pass/fail validation once migration is complete

**Execution Sequence:**

The atomic upgrade will follow this internal sequence (all within a single operation):

1. Convert project file to SDK-style format
2. Update TargetFramework to net10.0
3. Add ASP.NET Core framework reference
4. Remove incompatible packages (Autofac.Mvc5, Microsoft.AspNet.Web.Optimization)
5. Remove framework-included packages (8 packages now redundant)
6. Update packages requiring version changes (3 packages)
7. Add Antlr4 4.6.6 (replacing deprecated Antlr 3.5.0.2)
8. Create Program.cs with ASP.NET Core startup configuration
9. Migrate application startup logic from Global.asax.cs
10. Convert routing configuration to ASP.NET Core pattern
11. Configure built-in dependency injection (replacing Autofac.Mvc5)
12. Set up middleware pipeline (replacing GlobalFilterCollection)
13. Update controllers to use Microsoft.AspNetCore.Mvc namespaces
14. Replace bundling/minification with modern approach
15. Update web.config to appsettings.json where applicable
16. Build solution
17. Fix any remaining compilation errors discovered during build
18. Rebuild and verify zero errors

### Parallel vs Sequential Execution

**Not Applicable** - Single project precludes parallelization. All work is sequential by nature.

### Phase Definitions

**Phase 0: Prerequisites**
- ✅ .NET 10 SDK installed
- ✅ Git repository with `upgrade-to-NET10` branch created
- ✅ Baseline committed on `feature/v1` branch

**Phase 1: Atomic Upgrade**

**Scope**: Complete migration of eShopLite.StoreFx.csproj from .NET Framework 4.8 to .NET 10

**Operations** (performed as single coordinated batch):
1. Project file format conversion and framework target update
2. Package ecosystem restructuring (remove, update, add)
3. Application architecture migration (startup, DI, routing, middleware)
4. Code modifications for API compatibility
5. Configuration migration
6. Build and fix all compilation errors
7. Rebuild and verify

**Deliverables**:
- ✅ SDK-style project file targeting net10.0
- ✅ All packages compatible with .NET 10
- ✅ ASP.NET Core architecture implemented
- ✅ Solution builds with 0 errors
- ✅ No obsolete API usage

**Success Criteria**:
- Project file is valid SDK-style format
- TargetFramework is net10.0
- No incompatible packages remain
- Application builds without errors
- No compiler warnings related to obsolete APIs

**Phase 2: Validation & Testing**

**Scope**: Verify application functionality on .NET 10

**Operations**:
1. Run application locally
2. Verify core functionality:
   - Application starts without errors
   - Routing works (pages load)
   - Data access functions (Entity Framework queries execute)
   - Views render correctly
3. Validate bundling/minification replacement (if applicable)
4. Check for runtime errors in logs
5. Perform basic smoke testing of key user scenarios

**Deliverables**:
- ✅ Application runs successfully on .NET 10
- ✅ No runtime errors
- ✅ Core functionality validated

**Success Criteria**:
- Application starts and serves requests
- No exceptions thrown during basic operations
- Database connectivity works
- Views render without errors

### Validation Checkpoints

| Checkpoint | Validation | Pass Criteria |
| :--- | :--- | :--- |
| **Project File Conversion** | Open project in Visual Studio, check properties | SDK-style format, TargetFramework shows net10.0 |
| **Package Restoration** | `dotnet restore` | Completes without errors, no package conflicts |
| **Build Success** | `dotnet build` | Build succeeds with 0 errors |
| **Warning Check** | Review build output | No warnings about obsolete APIs or deprecated packages |
| **Application Start** | `dotnet run` | Application starts, listens on configured port |
| **Basic Request** | Navigate to home page in browser | Page loads successfully, no 500 errors |
| **Routing Validation** | Test multiple routes | All configured routes respond correctly |
| **Data Access** | Trigger database query | Query executes, data returns successfully |

**Post-Migration Validation:**
- Compare application behavior before and after migration
- Verify all features work identically on .NET 10 as they did on .NET Framework 4.8
- Check application logs for unexpected warnings or errors
- Validate performance is acceptable (no significant regressions)

---

## Detailed Dependency Analysis

### Dependency Graph Summary

The solution contains a single project with **zero project dependencies**, making this a straightforward, isolated migration with no cross-project coordination required.

```mermaid
flowchart TB
    P1["<b>⚙️ eShopLite.StoreFx.csproj</b><br/><small>net48 → net10.0</small><br/><small>ASP.NET MVC 5 → ASP.NET Core MVC</small>"]

    style P1 fill:#ff6b6b,stroke:#c92a2a,stroke-width:3px,color:#fff
```

**Legend:**
- ⚙️ Non-SDK-style project (requires conversion)
- 🔴 Red = Critical complexity migration

### Project Groupings

Since only one project exists, there is only one migration phase:

**Phase 1: Atomic Upgrade**
- `src\eShopLite.StoreFx\eShopLite.StoreFx.csproj`

**Dependencies:** None
**Dependants:** None
**Migration Order:** N/A (single project)

### Critical Path

The critical path for this migration is **linear** with the following mandatory sequence:

1. **Project Conversion**: Transform from non-SDK-style to SDK-style project format
2. **Framework Target Update**: Change TargetFramework from net48 to net10.0
3. **Package Restructuring**: Remove incompatible packages, update compatible ones, remove framework-included packages
4. **Application Architecture Migration**: 
   - Global.asax.cs → Program.cs + Startup patterns
   - System.Web.Mvc → Microsoft.AspNetCore.Mvc
   - Autofac.Mvc5 → ASP.NET Core DI
   - System.Web.Optimization → Modern asset management
   - RouteCollection → ASP.NET Core routing
   - GlobalFilterCollection → ASP.NET Core middleware
5. **Code Modifications**: Update all API calls to ASP.NET Core equivalents
6. **Configuration Updates**: Migrate web.config to appsettings.json and Program.cs configuration
7. **Build & Compilation**: Resolve all breaking changes
8. **Testing**: Validate functionality

**⚠️ Critical Dependencies:**
- Steps 1-3 must complete before Step 4 (can't migrate code until project structure is updated)
- Step 4 must complete before Step 5 (can't fix API calls until framework packages are in place)
- Steps 5-6 must complete before Step 7 (can't build until code is updated)

### Circular Dependencies

**None** - Single project has no opportunity for circular dependencies.

### External Dependencies

The project depends on external NuGet packages, with the following critical considerations:

**Incompatible Packages (Must Replace/Remove):**
- `Autofac.Mvc5` 6.1.0 → Migrate to ASP.NET Core built-in DI
- `Microsoft.AspNet.Web.Optimization` 1.1.3 → Replace with modern approach or remove
- `Antlr` 3.5.0.2 → Upgrade to `Antlr4` 4.6.6 (deprecated)

**Framework-Included Packages (Remove from project file):**
- Microsoft.AspNet.Mvc
- Microsoft.AspNet.Razor
- Microsoft.AspNet.WebPages
- Microsoft.CodeDom.Providers.DotNetCompilerPlatform
- Microsoft.Web.Infrastructure
- System.Buffers
- System.Memory
- System.Numerics.Vectors
- System.Threading.Tasks.Extensions

**Upgrade Required:**
- `Microsoft.Bcl.AsyncInterfaces` 9.0.7 → 10.0.5
- `Newtonsoft.Json` 13.0.3 → 13.0.4
- `System.Diagnostics.DiagnosticSource` 9.0.7 → 10.0.5

**Compatible (No Change):**
- Autofac 8.3.0 ✅
- EntityFramework 6.5.1 ✅ (EF6 supports .NET Core)
- bootstrap 5.3.7 ✅
- jQuery 3.7.1 ✅
- jQuery.Validation 1.21.0 ✅
- Microsoft.jQuery.Unobtrusive.Validation 4.0.0 ✅
- Modernizr 2.8.3 ✅
- WebGrease 1.6.0 ✅
- System.Runtime.CompilerServices.Unsafe 6.1.2 ✅

---

## Project-by-Project Plans

### Project: src\eShopLite.StoreFx\eShopLite.StoreFx.csproj

#### Current State

| Property | Value |
| :--- | :--- |
| **Target Framework** | .NET Framework 4.8 (net48) |
| **Project Type** | ASP.NET MVC 5 Web Application |
| **Project Format** | Non-SDK-style (classic .csproj) |
| **Project Dependencies** | None |
| **Dependant Projects** | None |
| **NuGet Packages** | 24 total |
| **Code Files** | 16 files |
| **Files with Issues** | 8 files (50%) |
| **Lines of Code** | 512 |
| **Estimated LOC to Modify** | 69+ (at least 13.5%) |
| **Complexity** | 🔴 Critical |
| **Risk Level** | 🔴 High |

**Key Dependencies:**
- Microsoft.AspNet.Mvc 5.3.0 (framework-included in .NET Core)
- Autofac.Mvc5 6.1.0 (incompatible—requires migration)
- Microsoft.AspNet.Web.Optimization 1.1.3 (incompatible—no .NET Core equivalent)
- EntityFramework 6.5.1 (compatible with .NET Core)
- Antlr 3.5.0.2 (deprecated—upgrade to Antlr4 4.6.6)
- Various System.* packages (framework-included)

**Current Architecture Patterns:**
- Global.asax.cs for application startup
- RouteCollection-based routing (RouteConfig.cs)
- GlobalFilterCollection for filters (FilterConfig.cs)
- System.Web.Optimization for bundling/minification (BundleConfig.cs)
- Autofac for dependency injection
- ASP.NET MVC 5 controllers and views
- Entity Framework 6 for data access

---

#### Target State

| Property | Value |
| :--- | :--- |
| **Target Framework** | .NET 10 (net10.0) |
| **Project Type** | ASP.NET Core MVC Application |
| **Project Format** | SDK-style |
| **Framework References** | Microsoft.AspNetCore.App (implicit) |
| **NuGet Packages** | ~15 (after removing framework-included and incompatible packages) |
| **Architecture** | ASP.NET Core patterns |

**Target Architecture Patterns:**
- Program.cs with WebApplicationBuilder for application startup
- ASP.NET Core routing with MapControllerRoute
- Middleware pipeline for cross-cutting concerns
- Built-in ASP.NET Core dependency injection
- ASP.NET Core MVC controllers (Microsoft.AspNetCore.Mvc)
- Modern asset management (or raw HTML references)
- Entity Framework 6 on .NET Core (or EF Core if migration needed)

---

#### Migration Steps

##### 1. Prerequisites

**Verify Environment:**
- ✅ .NET 10 SDK installed (verified during initialization)
- ✅ Visual Studio 2022 (version 17.12 or later recommended)
- ✅ Git repository with `upgrade-to-NET10` branch active
- ✅ Baseline committed on `feature/v1` branch

**Backup Current State:**
- ✅ Committed to `feature/v1` before branch creation
- ✅ Working on isolated `upgrade-to-NET10` branch

---

##### 2. Project File Conversion to SDK-Style

**Action**: Convert the non-SDK-style .csproj to SDK-style format.

**Current Project File Structure** (non-SDK-style):
```xml
<Project ToolsVersion="...">
  <Import Project="..."/>
  <PropertyGroup>
    <TargetFrameworkVersion>v4.8</TargetFrameworkVersion>
    <!-- Many explicit properties -->
  </PropertyGroup>
  <ItemGroup>
    <!-- Explicit file includes -->
    <Compile Include="Controllers\HomeController.cs" />
    <Compile Include="Global.asax.cs" />
    <!-- ... many more -->
  </ItemGroup>
  <ItemGroup>
    <!-- Package references via packages.config -->
  </ItemGroup>
  <!-- Build targets -->
</Project>
```

**Target Project File Structure** (SDK-style):
```xml
<Project Sdk="Microsoft.NET.Sdk.Web">
  <PropertyGroup>
    <TargetFramework>net10.0</TargetFramework>
    <Nullable>enable</Nullable>
    <ImplicitUsings>enable</ImplicitUsings>
  </PropertyGroup>

  <ItemGroup>
    <!-- Only packages not included in framework -->
    <PackageReference Include="Autofac" Version="8.3.0" />
    <PackageReference Include="Antlr4" Version="4.6.6" />
    <PackageReference Include="EntityFramework" Version="6.5.1" />
    <PackageReference Include="Microsoft.Bcl.AsyncInterfaces" Version="10.0.5" />
    <PackageReference Include="Newtonsoft.Json" Version="13.0.4" />
    <PackageReference Include="System.Diagnostics.DiagnosticSource" Version="10.0.5" />
    <PackageReference Include="System.Runtime.CompilerServices.Unsafe" Version="6.1.2" />

    <!-- Client-side libraries (if keeping) -->
    <PackageReference Include="bootstrap" Version="5.3.7" />
    <PackageReference Include="jQuery" Version="3.7.1" />
    <PackageReference Include="jQuery.Validation" Version="1.21.0" />
    <PackageReference Include="Microsoft.jQuery.Unobtrusive.Validation" Version="4.0.0" />
    <PackageReference Include="Modernizr" Version="2.8.3" />
    <PackageReference Include="WebGrease" Version="1.6.0" />
  </ItemGroup>
</Project>
```

**Key Changes:**
- Add `Sdk="Microsoft.NET.Sdk.Web"` attribute
- Change `TargetFrameworkVersion` to `TargetFramework` with value `net10.0`
- Remove explicit file includes (SDK-style auto-includes)
- Remove framework-included package references
- Remove incompatible package references (will replace in code)
- Update packages requiring version changes
- Delete packages.config file
- Simplify project structure

**Note**: Visual Studio has a project conversion tool, but manual conversion provides more control and understanding.

---

##### 3. Package Ecosystem Restructuring

**Remove Incompatible Packages:**

| Package | Reason | Replacement |
| :--- | :--- | :--- |
| `Autofac.Mvc5` 6.1.0 | MVC5-specific integration; not compatible with ASP.NET Core | Use ASP.NET Core built-in DI (or Autofac.Extensions.DependencyInjection if needed) |
| `Microsoft.AspNet.Web.Optimization` 1.1.3 | System.Web dependency; no direct .NET Core equivalent | Use raw HTML references, or modern bundling tools (Webpack, Vite), or ASP.NET Core bundling libraries |
| `Antlr` 3.5.0.2 | Deprecated version | Upgrade to `Antlr4` 4.6.6 |

**Remove Framework-Included Packages:**

These packages are now part of the .NET Core runtime or ASP.NET Core framework and should be removed from the project file:

- `Microsoft.AspNet.Mvc` 5.3.0
- `Microsoft.AspNet.Razor` 3.3.0
- `Microsoft.AspNet.WebPages` 3.3.0
- `Microsoft.CodeDom.Providers.DotNetCompilerPlatform` 4.1.0
- `Microsoft.Web.Infrastructure` 2.0.0
- `System.Buffers` 4.6.1
- `System.Memory` 4.6.3
- `System.Numerics.Vectors` 4.6.1
- `System.Threading.Tasks.Extensions` 4.6.3

**Update Package Versions:**

| Package | Current Version | Target Version | Reason |
| :--- | :---: | :---: | :--- |
| `Microsoft.Bcl.AsyncInterfaces` | 9.0.7 | **10.0.5** | Align with .NET 10 |
| `Newtonsoft.Json` | 13.0.3 | **13.0.4** | Latest stable version |
| `System.Diagnostics.DiagnosticSource` | 9.0.7 | **10.0.5** | Align with .NET 10 |

**Keep Compatible Packages:**

These packages remain unchanged:

- ✅ `Autofac` 8.3.0
- ✅ `EntityFramework` 6.5.1
- ✅ `bootstrap` 5.3.7
- ✅ `jQuery` 3.7.1
- ✅ `jQuery.Validation` 1.21.0
- ✅ `Microsoft.jQuery.Unobtrusive.Validation` 4.0.0
- ✅ `Modernizr` 2.8.3
- ✅ `WebGrease` 1.6.0
- ✅ `System.Runtime.CompilerServices.Unsafe` 6.1.2

**Add New Package (Antlr Upgrade):**

- ➕ `Antlr4` 4.6.6 (replaces deprecated Antlr 3.5.0.2)

**Validation:**
```bash
dotnet restore
```
Expected: Restoration completes without errors or conflicts.

---

##### 4. Application Startup Migration

**Action**: Replace Global.asax.cs pattern with ASP.NET Core Program.cs.

**Current: Global.asax.cs**

```csharp
using System;
using System.Web;
using System.Web.Mvc;
using System.Web.Optimization;
using System.Web.Routing;

namespace eShopLite.StoreFx
{
    public class MvcApplication : System.Web.HttpApplication
    {
        protected void Application_Start()
        {
            AreaRegistration.RegisterAllAreas();
            FilterConfig.RegisterGlobalFilters(GlobalFilters.Filters);
            RouteConfig.RegisterRoutes(RouteTable.Routes);
            BundleConfig.RegisterBundles(BundleTable.Bundles);

            // Autofac DI configuration (assumed)
            // ContainerConfig.Configure();
        }
    }
}
```

**Target: Program.cs**

Create new file: `src\eShopLite.StoreFx\Program.cs`

```csharp
using Microsoft.AspNetCore.Builder;
using Microsoft.Extensions.DependencyInjection;
using Microsoft.Extensions.Hosting;

var builder = WebApplication.CreateBuilder(args);

// Add services to the container
builder.Services.AddControllersWithViews();

// Register application dependencies (replacing Autofac)
// Add your service registrations here
// builder.Services.AddScoped<IService, ServiceImplementation>();

var app = builder.Build();

// Configure the HTTP request pipeline
if (!app.Environment.IsDevelopment())
{
    app.UseExceptionHandler("/Home/Error");
    app.UseHsts();
}

app.UseHttpsRedirection();
app.UseStaticFiles();

app.UseRouting();

app.UseAuthorization();

// Configure routes (replacing RouteConfig.RegisterRoutes)
app.MapControllerRoute(
    name: "default",
    pattern: "{controller=Home}/{action=Index}/{id?}");

app.Run();
```

**Migration Mapping:**

| Global.asax.cs | Program.cs Equivalent |
| :--- | :--- |
| `Application_Start()` | Top-level statements in Program.cs |
| `AreaRegistration.RegisterAllAreas()` | Areas configured via routing in .NET Core |
| `RouteConfig.RegisterRoutes()` | `app.MapControllerRoute()` |
| `BundleConfig.RegisterBundles()` | Removed or replaced with modern approach |
| `FilterConfig.RegisterGlobalFilters()` | Middleware pipeline or filter registration in services |
| Autofac container setup | `builder.Services.Add*()` registrations |

**Files to Update/Remove:**
- ✅ Create: `Program.cs`
- ⚠️ Keep but deprecate: `Global.asax.cs` (can be left for reference, removed from compilation)
- ⚠️ Remove: `Global.asax` markup file
- ✅ Update: `App_Start\RouteConfig.cs` → Logic moved to Program.cs
- ⚠️ Remove or replace: `App_Start\BundleConfig.cs`
- ✅ Update: `App_Start\FilterConfig.cs` → Convert to middleware or service filters

---

##### 5. Dependency Injection Migration

**Action**: Replace Autofac.Mvc5 integration with ASP.NET Core built-in DI.

**Current Pattern** (assumed based on Autofac.Mvc5 usage):
```csharp
// In Global.asax.cs or separate config file
var builder = new ContainerBuilder();

// Register controllers
builder.RegisterControllers(typeof(MvcApplication).Assembly);

// Register services
builder.RegisterType<MyService>().As<IMyService>().InstancePerLifetimeScope();

var container = builder.Build();
DependencyResolver.SetResolver(new AutofacDependencyResolver(container));
```

**Target Pattern** (ASP.NET Core DI):
```csharp
// In Program.cs, before builder.Build()

// Controllers registered automatically by AddControllersWithViews()

// Register services
builder.Services.AddScoped<IMyService, MyService>();
builder.Services.AddTransient<IAnotherService, AnotherService>();
builder.Services.AddSingleton<IConfiguration>(builder.Configuration);

// DbContext registration (if using EF)
// builder.Services.AddDbContext<MyDbContext>(options =>
//     options.UseSqlServer(builder.Configuration.GetConnectionString("DefaultConnection")));
```

**Lifetime Mapping:**

| Autofac | ASP.NET Core DI |
| :--- | :--- |
| `InstancePerDependency()` | `AddTransient<>()` |
| `InstancePerLifetimeScope()` | `AddScoped<>()` |
| `InstancePerRequest()` | `AddScoped<>()` |
| `SingleInstance()` | `AddSingleton<>()` |

**Steps:**
1. Identify all Autofac module registrations
2. Map each registration to ASP.NET Core DI equivalent
3. Add registrations to `builder.Services` in Program.cs
4. Remove Autofac.Mvc5 package reference
5. Keep Autofac 8.3.0 if needed for advanced scenarios (optional)
6. Test service resolution by running application

**Validation:**
- Application starts without DI resolution errors
- All controller dependencies resolve correctly
- Service lifetimes behave as expected (especially scoped vs. singleton)

**Alternative**: If built-in DI is insufficient, can use `Autofac.Extensions.DependencyInjection` to continue using Autofac with ASP.NET Core (adds complexity but provides Autofac features).

---

##### 6. Routing Configuration Migration

**Action**: Replace RouteCollection-based routing with ASP.NET Core routing.

**Current: App_Start\RouteConfig.cs**

```csharp
using System.Web.Mvc;
using System.Web.Routing;

namespace eShopLite.StoreFx
{
    public class RouteConfig
    {
        public static void RegisterRoutes(RouteCollection routes)
        {
            routes.IgnoreRoute("{resource}.axd/{*pathInfo}");

            routes.MapRoute(
                name: "Default",
                url: "{controller}/{action}/{id}",
                defaults: new { controller = "Home", action = "Index", id = UrlParameter.Optional }
            );
        }
    }
}
```

**Target: Program.cs (routing section)**

```csharp
// In Program.cs, after app.UseRouting()

app.MapControllerRoute(
    name: "default",
    pattern: "{controller=Home}/{action=Index}/{id?}");

// Additional routes if needed
// app.MapControllerRoute(
//     name: "custom",
//     pattern: "custom/{action=Index}",
//     defaults: new { controller = "Custom" });
```

**Key Changes:**
- `routes.IgnoreRoute()` → Not needed in .NET Core (static files handled by middleware)
- `routes.MapRoute()` → `app.MapControllerRoute()`
- `url:` parameter → `pattern:` parameter
- `defaults: new { ... }` → Inline defaults in pattern using `{controller=Home}` syntax
- `id = UrlParameter.Optional` → `{id?}` (optional parameter syntax)

**Validation:**
- All routes from RouteConfig mapped to Program.cs
- Test each route to ensure it resolves correctly
- Verify default route works (Home/Index)

---

##### 7. Filter Configuration Migration

**Action**: Replace GlobalFilterCollection with ASP.NET Core middleware or filter registration.

**Current: App_Start\FilterConfig.cs**

```csharp
using System.Web.Mvc;

namespace eShopLite.StoreFx
{
    public class FilterConfig
    {
        public static void RegisterGlobalFilters(GlobalFilterCollection filters)
        {
            filters.Add(new HandleErrorAttribute());
        }
    }
}
```

**Target: Program.cs or Filter Registration**

```csharp
// Option 1: Exception middleware (preferred)
if (!app.Environment.IsDevelopment())
{
    app.UseExceptionHandler("/Home/Error");
}

// Option 2: Global filter registration in services
builder.Services.AddControllersWithViews(options =>
{
    // Add global filters here if needed
    // options.Filters.Add<CustomFilter>();
});
```

**HandleErrorAttribute Migration:**
- `HandleErrorAttribute` → ASP.NET Core uses middleware: `app.UseExceptionHandler("/Home/Error")`
- Create error handling controller action: `HomeController.Error()`

**Validation:**
- Trigger an error and verify it's handled correctly
- Verify error page displays in non-development environments
- Check that detailed error info appears in development mode

---

##### 8. Bundling and Minification Migration

**Action**: Replace System.Web.Optimization with modern approach.

**Current: App_Start\BundleConfig.cs**

```csharp
using System.Web.Optimization;

namespace eShopLite.StoreFx
{
    public class BundleConfig
    {
        public static void RegisterBundles(BundleCollection bundles)
        {
            bundles.Add(new ScriptBundle("~/bundles/jquery").Include(
                        "~/Scripts/jquery-{version}.js"));

            bundles.Add(new ScriptBundle("~/bundles/jqueryval").Include(
                        "~/Scripts/jquery.validate*"));

            bundles.Add(new ScriptBundle("~/bundles/bootstrap").Include(
                      "~/Scripts/bootstrap.js"));

            bundles.Add(new StyleBundle("~/Content/css").Include(
                      "~/Content/bootstrap.css",
                      "~/Content/site.css"));
        }
    }
}
```

**Target Options:**

**Option 1: Raw HTML References (Simplest)**

Update `Views\Shared\_Layout.cshtml`:

```cshtml
<!-- Replace @Scripts.Render("~/bundles/jquery") with: -->
<script src="~/lib/jquery/dist/jquery.min.js"></script>
<script src="~/lib/jquery-validation/dist/jquery.validate.min.js"></script>
<script src="~/lib/bootstrap/dist/js/bootstrap.bundle.min.js"></script>

<!-- Replace @Styles.Render("~/Content/css") with: -->
<link rel="stylesheet" href="~/lib/bootstrap/dist/css/bootstrap.min.css" />
<link rel="stylesheet" href="~/css/site.css" />
```

Move client libraries to `wwwroot/lib/` folder (ASP.NET Core convention).

**Option 2: Modern Bundling (More Complex)**

Use build-time tools like:
- Webpack
- Vite
- ASP.NET Core bundling libraries (e.g., WebOptimizer, BuildBundlerMinifier)

**Recommendation**: Start with Option 1 (raw references) for simplicity. Optimize later if needed.

**Steps:**
1. Create `wwwroot` folder (ASP.NET Core static files root)
2. Move client libraries from `Scripts/` and `Content/` to `wwwroot/lib/`
3. Update `_Layout.cshtml` to reference files directly
4. Remove `BundleConfig.cs`
5. Remove `@Scripts.Render()` and `@Styles.Render()` calls
6. Test that all assets load correctly

**Validation:**
- Open browser developer tools
- Verify all JavaScript and CSS files load (200 status)
- Check console for missing file errors
- Validate page styling and functionality intact

---

##### 9. Controller and View Updates

**Action**: Update all controllers to use Microsoft.AspNetCore.Mvc namespaces and patterns.

**Current Controller Pattern:**

```csharp
using System.Web.Mvc;

namespace eShopLite.StoreFx.Controllers
{
    public class HomeController : Controller
    {
        public ActionResult Index()
        {
            ViewBag.Message = "Welcome";
            return View();
        }

        public ActionResult About()
        {
            return View();
        }
    }
}
```

**Target Controller Pattern:**

```csharp
using Microsoft.AspNetCore.Mvc;

namespace eShopLite.StoreFx.Controllers
{
    public class HomeController : Controller
    {
        public IActionResult Index()
        {
            ViewBag.Message = "Welcome";
            return View();
        }

        public IActionResult About()
        {
            return View();
        }
    }
}
```

**Key Changes:**

| System.Web.Mvc | Microsoft.AspNetCore.Mvc |
| :--- | :--- |
| `using System.Web.Mvc;` | `using Microsoft.AspNetCore.Mvc;` |
| `ActionResult` return type | `IActionResult` return type |
| `Controller` base class | `Controller` base class (same name, different namespace) |
| `ViewBag`, `ViewData` | Same (compatible) |
| `View()`, `RedirectToAction()` | Same methods (compatible) |
| `HttpPost`, `HttpGet` attributes | Same (compatible) |

**Affected Files** (from assessment):
- `Controllers\HomeController.cs` - Update namespaces, return types
- Any other controller files in the project

**View Updates:**

Razor views are mostly compatible, but check for:
- `@using System.Web.Mvc` → `@using Microsoft.AspNetCore.Mvc`
- Helper methods that may have changed (e.g., `Html.BeginForm()` is mostly compatible)
- URL generation (`Url.Action()` is compatible)
- Form helpers are compatible

**Steps:**
1. For each controller file:
   - Replace `using System.Web.Mvc;` with `using Microsoft.AspNetCore.Mvc;`
   - Change `ActionResult` to `IActionResult` (or keep specific types like `ViewResult`)
   - Update any action filter attributes if they changed
   - Update model binding if custom binders used
2. For each view file:
   - Update any `@using System.Web.Mvc` references
   - Test form helpers and HTML helpers
3. Build and fix any compilation errors

**Validation:**
- Project builds without errors
- All controller actions accessible
- Views render correctly
- Form posts work correctly

---

##### 10. Configuration Migration

**Action**: Migrate configuration from web.config to appsettings.json and Program.cs.

**Current: Web.config**

```xml
<configuration>
  <appSettings>
    <add key="Setting1" value="Value1" />
  </appSettings>
  <connectionStrings>
    <add name="DefaultConnection" 
         connectionString="..." 
         providerName="System.Data.SqlClient" />
  </connectionStrings>
  <system.web>
    <compilation debug="true" targetFramework="4.8" />
    <httpRuntime targetFramework="4.8" />
  </system.web>
</configuration>
```

**Target: appsettings.json**

Create new file: `src\eShopLite.StoreFx\appsettings.json`

```json
{
  "ConnectionStrings": {
    "DefaultConnection": "..."
  },
  "AppSettings": {
    "Setting1": "Value1"
  },
  "Logging": {
    "LogLevel": {
      "Default": "Information",
      "Microsoft.AspNetCore": "Warning"
    }
  },
  "AllowedHosts": "*"
}
```

**Accessing Configuration in Code:**

**Current (web.config):**
```csharp
using System.Configuration;

string setting = ConfigurationManager.AppSettings["Setting1"];
string connStr = ConfigurationManager.ConnectionStrings["DefaultConnection"].ConnectionString;
```

**Target (appsettings.json):**
```csharp
using Microsoft.Extensions.Configuration;

// Inject IConfiguration via constructor
public class MyService
{
    private readonly IConfiguration _configuration;

    public MyService(IConfiguration configuration)
    {
        _configuration = configuration;
    }

    public void DoSomething()
    {
        string setting = _configuration["AppSettings:Setting1"];
        string connStr = _configuration.GetConnectionString("DefaultConnection");
    }
}
```

**Entity Framework Connection String:**

If using EntityFramework 6 with .NET Core:

```csharp
// In DbContext or during configuration
public class MyDbContext : DbContext
{
    public MyDbContext(string connectionString) 
        : base(connectionString)
    {
    }
}

// Register in Program.cs
builder.Services.AddScoped<MyDbContext>(provider =>
{
    var configuration = provider.GetRequiredService<IConfiguration>();
    var connectionString = configuration.GetConnectionString("DefaultConnection");
    return new MyDbContext(connectionString);
});
```

**Steps:**
1. Create `appsettings.json` and `appsettings.Development.json`
2. Migrate all `<appSettings>` to JSON format
3. Migrate all `<connectionStrings>` to JSON format
4. Update code to use `IConfiguration` instead of `ConfigurationManager`
5. Test that all configuration values are read correctly
6. Keep web.config for IIS-specific settings (if deploying to IIS)

**Validation:**
- Application starts and reads configuration correctly
- Database connection string works
- All app settings accessible via `IConfiguration`

---

##### 11. Entity Framework Adjustments

**Action**: Verify Entity Framework 6 compatibility with .NET Core and adjust if needed.

**Current: Entity Framework 6.5.1 on .NET Framework**

EntityFramework 6.5.1 is marked as compatible with .NET Core in the assessment.

**Potential Issues:**

1. **Connection String Provider**: .NET Core may require explicit provider specification
2. **Database Initialization**: Automatic migration/initialization behaves differently
3. **Async Patterns**: Should work but test thoroughly
4. **Configuration**: Database configuration may need adjustment

**Validation Steps:**

1. **Test DbContext Creation:**
   ```csharp
   using (var context = new MyDbContext())
   {
       var canConnect = context.Database.Exists();
   }
   ```

2. **Test Query Execution:**
   ```csharp
   var items = context.MyEntities.ToList();
   ```

3. **Test Async Operations:**
   ```csharp
   var items = await context.MyEntities.ToListAsync();
   ```

4. **Test Transactions:**
   ```csharp
   using (var transaction = context.Database.BeginTransaction())
   {
       // operations
       transaction.Commit();
   }
   ```

**If EF6 Issues Arise:**

Consider migrating to EF Core 10:
- **Pros**: Better .NET Core integration, better performance, modern features
- **Cons**: Significant additional effort, potential breaking changes in LINQ queries

**Recommendation**: Start with EF6; migrate to EF Core only if issues discovered.

---

##### 12. Build and Compilation

**Action**: Build the project and systematically fix all compilation errors.

**Build Command:**
```bash
cd src\eShopLite.StoreFx
dotnet build
```

**Expected Error Categories:**

1. **Namespace Errors**: System.Web.* references not found
   - **Fix**: Replace with Microsoft.AspNetCore.* equivalents

2. **Type Errors**: Types from incompatible packages
   - **Fix**: Use ASP.NET Core equivalent types

3. **Method Signature Errors**: API changes
   - **Fix**: Update to new signatures

4. **Missing Dependencies**: Removed packages still referenced
   - **Fix**: Remove references or add compatible replacements

**Systematic Approach:**

1. Build project
2. Review first 10-20 errors
3. Identify common patterns
4. Fix all instances of each pattern
5. Rebuild
6. Repeat until zero errors

**Common Fixes:**

| Error | Fix |
| :--- | :--- |
| `System.Web.Mvc.Controller` not found | Change to `Microsoft.AspNetCore.Mvc.Controller` |
| `System.Web.Optimization.Bundle` not found | Remove bundling code; use raw references |
| `RouteCollection` not found | Remove RouteConfig calls; already moved to Program.cs |
| `GlobalFilterCollection` not found | Remove FilterConfig calls; already moved to Program.cs |
| `HttpApplication` not found | Remove Global.asax.cs from compilation |

**Validation:**
```bash
dotnet build
```
Expected output: `Build succeeded. 0 Warning(s). 0 Error(s).`

---

##### 13. Testing Strategy

**Action**: Comprehensively test the migrated application.

**Testing Levels:**

**Level 1: Startup Testing**
- ✅ Application starts without exceptions
- ✅ Listens on configured port
- ✅ Startup logs show no errors

**Level 2: Route Testing**
- ✅ Home page loads (/)
- ✅ All controller/action combinations accessible
- ✅ Static files load (CSS, JS, images)
- ✅ 404 handling works for invalid routes

**Level 3: Functionality Testing**
- ✅ Forms submit correctly
- ✅ Model validation works
- ✅ Database queries execute
- ✅ Data displays correctly in views
- ✅ CRUD operations function
- ✅ Authentication/authorization (if present)

**Level 4: Integration Testing**
- ✅ Full user scenarios work end-to-end
- ✅ Cross-cutting concerns work (error handling, logging)
- ✅ External dependencies function (APIs, services)

**Level 5: Performance Testing**
- ✅ Page load times acceptable
- ✅ Database query performance acceptable
- ✅ No obvious performance regressions

**Test Cases** (examples—tailor to actual application):

1. **Navigate to home page**
   - Expected: Page loads, displays correctly
2. **Navigate to About page**
   - Expected: Page loads, displays correctly
3. **Submit a form (if applicable)**
   - Expected: Form posts, validation works, success message displays
4. **Query database (if applicable)**
   - Expected: Data retrieves, displays correctly
5. **Trigger error (e.g., navigate to invalid route)**
   - Expected: Error page displays, no unhandled exception

**Validation Checklist:**
- [ ] Application starts without errors
- [ ] All routes accessible
- [ ] Static files load correctly
- [ ] Controllers function correctly
- [ ] Views render correctly
- [ ] Forms submit successfully
- [ ] Database operations work
- [ ] Error handling functions
- [ ] No console errors in browser
- [ ] No exceptions in application logs

---

##### 14. Validation Checklist

**Final Pre-Deployment Validation:**

**Project Structure:**
- [ ] Project file is SDK-style format
- [ ] TargetFramework is net10.0
- [ ] No incompatible packages in project file
- [ ] All framework-included packages removed
- [ ] All package versions updated as specified

**Code:**
- [ ] No System.Web.* namespace references remain
- [ ] All controllers use Microsoft.AspNetCore.Mvc
- [ ] Program.cs exists and contains startup configuration
- [ ] Global.asax.cs removed or excluded from compilation
- [ ] Routing configured in Program.cs
- [ ] DI configured in Program.cs
- [ ] Bundling/minification replaced or removed

**Configuration:**
- [ ] appsettings.json exists with required settings
- [ ] Connection strings migrated
- [ ] All app settings migrated
- [ ] Configuration injection works in code

**Build:**
- [ ] `dotnet build` succeeds with 0 errors
- [ ] `dotnet build` produces 0 warnings (or only expected warnings)
- [ ] No obsolete API warnings

**Runtime:**
- [ ] Application starts successfully
- [ ] No startup exceptions
- [ ] All routes respond correctly
- [ ] Static files serve correctly
- [ ] Database connectivity works
- [ ] Core functionality validated

**Quality:**
- [ ] No security vulnerabilities in packages
- [ ] No deprecated packages remain
- [ ] Code follows .NET Core patterns
- [ ] Performance is acceptable

**Documentation:**
- [ ] Changes documented
- [ ] Deployment instructions updated (if .NET 10 runtime required)
- [ ] Configuration changes noted
- [ ] Known issues documented

---

#### Expected Breaking Changes

Based on the assessment, the following breaking changes are expected during migration:

##### Category 1: System.Web.Mvc → Microsoft.AspNetCore.Mvc (67 instances)

**Impact**: High—affects every controller and many view files.

**Breaking Changes:**

1. **Namespace Changes:**
   - `System.Web.Mvc` → `Microsoft.AspNetCore.Mvc`

2. **Type Changes:**
   - `ActionResult` → `IActionResult` (or specific types like `ViewResult`)
   - `Controller` base class (same name, different namespace—may cause ambiguity)
   - `ViewResult`, `JsonResult`, etc. (same names, different namespaces)

3. **Method Changes:**
   - Most methods are compatible (`View()`, `RedirectToAction()`, etc.)
   - `UrlParameter.Optional` → Use `{id?}` syntax in routing instead

4. **Attribute Changes:**
   - `HandleErrorAttribute` → Use middleware (`app.UseExceptionHandler()`)
   - Most other attributes compatible (`[HttpPost]`, `[HttpGet]`, etc.)

5. **Helper Changes:**
   - `Html.BeginForm()` mostly compatible
   - `Url.Action()` compatible
   - `@Scripts.Render()` and `@Styles.Render()` → Remove; use raw references

**Migration Path:**
- Systematic namespace replacement in all files
- Update return types from `ActionResult` to `IActionResult`
- Test each controller after updates
- Validate routing works for all actions

---

##### Category 2: System.Web.Optimization (Bundling/Minification)

**Impact**: Medium—affects asset management.

**Breaking Changes:**

1. **Bundle and BundleCollection Types Not Available:**
   - `Bundle`, `ScriptBundle`, `StyleBundle` → No direct equivalent
   - `BundleCollection` → Not in .NET Core
   - `BundleTable.Bundles` → Not available

2. **View Helper Changes:**
   - `@Scripts.Render("~/bundles/jquery")` → Not available
   - `@Styles.Render("~/Content/css")` → Not available

**Migration Path:**
- **Option 1**: Use raw HTML `<script>` and `<link>` tags (simplest)
- **Option 2**: Use modern build tools (Webpack, Vite)
- **Option 3**: Use ASP.NET Core bundling libraries (e.g., WebOptimizer)

---

##### Category 3: System.Web.Routing

**Impact**: Medium—affects routing configuration.

**Breaking Changes:**

1. **RouteCollection API:**
   - `RouteCollection.MapRoute()` → `app.MapControllerRoute()`
   - `RouteCollection.IgnoreRoute()` → Not needed

2. **Route Parameter Syntax:**
   - `id = UrlParameter.Optional` → `{id?}` in pattern

3. **Configuration Location:**
   - RouteConfig.cs called from Global.asax → Routes configured in Program.cs

**Migration Path:**
- Move all route definitions to Program.cs
- Update route syntax to ASP.NET Core pattern
- Test all routes

---

##### Category 4: Global Filters

**Impact**: Low—minimal filter usage.

**Breaking Changes:**

1. **GlobalFilterCollection:**
   - `GlobalFilters.Filters.Add()` → Middleware or service filter registration

2. **HandleErrorAttribute:**
   - Replaced by `app.UseExceptionHandler()` middleware

**Migration Path:**
- Convert filters to middleware where possible
- Register filters globally in `AddControllersWithViews(options => ...)` if needed

---

##### Category 5: Application Lifecycle

**Impact**: High—fundamental architecture change.

**Breaking Changes:**

1. **HttpApplication:**
   - `System.Web.HttpApplication` → Not available in .NET Core
   - `Application_Start()` → Top-level statements in Program.cs
   - `Application_BeginRequest()` → Middleware
   - `Application_End()` → Hosted service shutdown

2. **Global.asax Pattern:**
   - Entire pattern not available → Use Program.cs

**Migration Path:**
- Move all Global.asax.cs logic to Program.cs
- Convert lifecycle events to middleware or hosted services
- Remove Global.asax files

---

##### Category 6: Dependency Injection

**Impact**: High—affects service registration and resolution.

**Breaking Changes:**

1. **Autofac.Mvc5 Integration:**
   - `DependencyResolver.SetResolver()` → Not available
   - `AutofacDependencyResolver` → Not available

2. **Service Registration:**
   - Autofac `ContainerBuilder` → ASP.NET Core `IServiceCollection`

**Migration Path:**
- Map all Autofac registrations to built-in DI
- Register services in Program.cs
- Test service resolution
- Optionally keep Autofac core with `Autofac.Extensions.DependencyInjection` if needed

---

#### Code Modification Areas

Based on the assessment, the following files require modification:

**Files with Issues (8 files):**

1. **Controllers\HomeController.cs** (or similar controller files)
   - Update namespaces: `System.Web.Mvc` → `Microsoft.AspNetCore.Mvc`
   - Update return types: `ActionResult` → `IActionResult`
   - Test controller actions

2. **App_Start\RouteConfig.cs**
   - Logic moved to Program.cs
   - File can be removed after migration

3. **App_Start\FilterConfig.cs**
   - Logic moved to Program.cs (middleware or filter registration)
   - File can be removed after migration

4. **App_Start\BundleConfig.cs**
   - Logic replaced with raw HTML references or modern bundling
   - File can be removed after migration

5. **Global.asax.cs**
   - Logic moved to Program.cs
   - File can be removed or excluded from compilation

6. **Views\Shared\_Layout.cshtml**
   - Replace `@Scripts.Render()` and `@Styles.Render()` with raw references
   - Update any `@using System.Web.Mvc` to `@using Microsoft.AspNetCore.Mvc`

7. **Views\_ViewStart.cshtml** (if present)
   - Usually compatible; verify `Layout` path correct

8. **Views\Web.config** (if present)
   - Can be removed; view configuration now in Program.cs

**Additional Files to Create:**

- `Program.cs` (new application entry point)
- `appsettings.json` (configuration file)
- `appsettings.Development.json` (development-specific configuration)

**Additional Files to Remove/Update:**

- `Global.asax` (markup file—remove)
- `packages.config` (remove—packages now in project file)
- `Web.config` (keep for IIS settings, remove ASP.NET-specific sections)

---

#### Testing Strategy (Detailed)

**Phase 1: Build Validation**

1. Clean build:
   ```bash
   dotnet clean
   dotnet build
   ```
   - Expected: 0 errors, 0 warnings

2. Restore validation:
   ```bash
   dotnet restore
   ```
   - Expected: All packages restore successfully

**Phase 2: Startup Validation**

1. Start application:
   ```bash
   dotnet run
   ```
   - Expected: Application starts, outputs listening URL

2. Check startup logs:
   - No exceptions or errors
   - All services registered correctly

**Phase 3: Functional Validation**

1. **Home Page Test:**
   - Navigate to: `http://localhost:5000` (or configured port)
   - Expected: Home page loads, no errors

2. **Static Files Test:**
   - Verify CSS loads (page has styling)
   - Verify JavaScript loads (check browser console, no 404s)
   - Verify images load (if present)

3. **Routing Test:**
   - Test all known routes
   - Verify 404 for invalid routes

4. **Controller Test:**
   - Test each controller action
   - Verify views render
   - Verify data displays correctly

5. **Form Test (if applicable):**
   - Submit forms
   - Verify validation
   - Verify data saves correctly

6. **Database Test (if applicable):**
   - Query data
   - Verify results display
   - Test CRUD operations

**Phase 4: Error Handling Validation**

1. **Trigger Exception:**
   - Force an exception in controller
   - Expected: Error page displays (not yellow screen of death)

2. **404 Test:**
   - Navigate to invalid route
   - Expected: 404 page or error page displays

3. **Validation Error Test:**
   - Submit invalid form
   - Expected: Validation messages display

**Phase 5: Integration Validation**

1. **End-to-End Scenarios:**
   - Execute complete user workflows
   - Verify all steps work correctly

2. **External Dependencies:**
   - Test API calls (if applicable)
   - Test external services (if applicable)

**Phase 6: Performance Validation**

1. **Page Load Time:**
   - Measure load times for key pages
   - Compare to .NET Framework baseline (if available)

2. **Database Performance:**
   - Check query execution times
   - Verify no N+1 query issues

3. **Memory Usage:**
   - Monitor application memory usage
   - Verify no memory leaks

**Validation Sign-Off:**

Once all tests pass, migration is complete. Document any known issues or limitations.

---

### Summary

This project requires a **comprehensive architectural migration** from .NET Framework 4.8 to .NET 10. The migration includes:

- ✅ Project format conversion (non-SDK to SDK-style)
- ✅ Framework target change (net48 to net10.0)
- ✅ Package ecosystem restructuring (remove 10 packages, update 3, add 1)
- ✅ Application startup rewrite (Global.asax.cs → Program.cs)
- ✅ Dependency injection migration (Autofac.Mvc5 → built-in DI)
- ✅ Routing system replacement (RouteCollection → ASP.NET Core routing)
- ✅ Asset management replacement (System.Web.Optimization → modern approach)
- ✅ Controller and view updates (67 API incompatibilities)
- ✅ Configuration migration (web.config → appsettings.json)
- ✅ Comprehensive testing

**Estimated Complexity**: 🔴 **Critical**  
**Estimated Risk**: 🔴 **High**  
**Recommended Approach**: All-at-once migration with comprehensive testing

---

## Package Update Reference

### Package Actions Summary

| Action | Count | Packages |
| :--- | :---: | :--- |
| **Remove (Incompatible)** | 3 | Autofac.Mvc5, Microsoft.AspNet.Web.Optimization, Antlr |
| **Remove (Framework-Included)** | 9 | Microsoft.AspNet.Mvc, Microsoft.AspNet.Razor, Microsoft.AspNet.WebPages, Microsoft.CodeDom.Providers.DotNetCompilerPlatform, Microsoft.Web.Infrastructure, System.Buffers, System.Memory, System.Numerics.Vectors, System.Threading.Tasks.Extensions |
| **Upgrade Version** | 3 | Microsoft.Bcl.AsyncInterfaces, Newtonsoft.Json, System.Diagnostics.DiagnosticSource |
| **Add (Replacement)** | 1 | Antlr4 |
| **Keep Unchanged** | 8 | Autofac, EntityFramework, bootstrap, jQuery, jQuery.Validation, Microsoft.jQuery.Unobtrusive.Validation, Modernizr, WebGrease, System.Runtime.CompilerServices.Unsafe |

---

### Detailed Package Matrix

#### Packages to Remove (Incompatible)

| Package | Current Version | Reason | Replacement Strategy |
| :--- | :---: | :--- | :--- |
| **Autofac.Mvc5** | 6.1.0 | MVC5-specific; not compatible with ASP.NET Core | Migrate to ASP.NET Core built-in DI (`builder.Services.Add*()`) or use `Autofac.Extensions.DependencyInjection` if advanced features needed |
| **Microsoft.AspNet.Web.Optimization** | 1.1.3 | System.Web dependency; no direct .NET Core equivalent | Use raw HTML references for `<script>` and `<link>` tags, or implement modern bundling with build tools (Webpack, Vite) or libraries (WebOptimizer) |
| **Antlr** | 3.5.0.2 | Deprecated version | Upgrade to **Antlr4** 4.6.6 |

---

#### Packages to Remove (Framework-Included)

These packages are now part of the .NET 10 runtime or ASP.NET Core framework and should be removed from the project file:

| Package | Current Version | Included In | Notes |
| :--- | :---: | :--- | :--- |
| **Microsoft.AspNet.Mvc** | 5.3.0 | ASP.NET Core framework | Functionality provided by `Microsoft.AspNetCore.Mvc` (part of `Microsoft.AspNetCore.App` framework reference) |
| **Microsoft.AspNet.Razor** | 3.3.0 | ASP.NET Core framework | Razor engine included in ASP.NET Core |
| **Microsoft.AspNet.WebPages** | 3.3.0 | ASP.NET Core framework | Functionality integrated into ASP.NET Core |
| **Microsoft.CodeDom.Providers.DotNetCompilerPlatform** | 4.1.0 | .NET 10 SDK | Roslyn compiler included in SDK |
| **Microsoft.Web.Infrastructure** | 2.0.0 | ASP.NET Core framework | Infrastructure provided by ASP.NET Core |
| **System.Buffers** | 4.6.1 | .NET 10 runtime | Part of core runtime libraries |
| **System.Memory** | 4.6.3 | .NET 10 runtime | Part of core runtime libraries |
| **System.Numerics.Vectors** | 4.6.1 | .NET 10 runtime | Part of core runtime libraries |
| **System.Threading.Tasks.Extensions** | 4.6.3 | .NET 10 runtime | Part of core runtime libraries |

---

#### Packages Requiring Version Updates

| Package | Current Version | Target Version | Update Reason | Breaking Changes |
| :--- | :---: | :---: | :--- | :--- |
| **Microsoft.Bcl.AsyncInterfaces** | 9.0.7 | **10.0.5** | Align with .NET 10 version | None expected—backward compatible |
| **Newtonsoft.Json** | 13.0.3 | **13.0.4** | Latest stable patch version | None—patch update only |
| **System.Diagnostics.DiagnosticSource** | 9.0.7 | **10.0.5** | Align with .NET 10 version | None expected—backward compatible |

---

#### Packages to Add

| Package | Version | Reason | Notes |
| :--- | :---: | :--- | :--- |
| **Antlr4** | 4.6.6 | Replace deprecated Antlr 3.5.0.2 | Modern version of Antlr parser generator; may require code updates if Antlr grammar files used |

---

#### Packages to Keep (No Changes)

| Package | Version | Status | Notes |
| :--- | :---: | :--- | :--- |
| **Autofac** | 8.3.0 | ✅ Compatible | Core Autofac container; compatible with .NET 10; can be kept if using `Autofac.Extensions.DependencyInjection` for ASP.NET Core integration, or can be removed if migrating entirely to built-in DI |
| **EntityFramework** | 6.5.1 | ✅ Compatible | EF6 supports .NET Core/10; verify connection string and initialization patterns |
| **bootstrap** | 5.3.7 | ✅ Compatible | Client-side library; framework-agnostic; move to `wwwroot/lib/` folder |
| **jQuery** | 3.7.1 | ✅ Compatible | Client-side library; framework-agnostic; move to `wwwroot/lib/` folder |
| **jQuery.Validation** | 1.21.0 | ✅ Compatible | Client-side library; framework-agnostic; move to `wwwroot/lib/` folder |
| **Microsoft.jQuery.Unobtrusive.Validation** | 4.0.0 | ✅ Compatible | Works with ASP.NET Core validation; move to `wwwroot/lib/` folder |
| **Modernizr** | 2.8.3 | ✅ Compatible | Client-side library; framework-agnostic; move to `wwwroot/lib/` folder |
| **WebGrease** | 1.6.0 | ✅ Compatible | May not be needed if removing bundling; evaluate usage |
| **System.Runtime.CompilerServices.Unsafe** | 6.1.2 | ✅ Compatible | Compatible with .NET 10; required by some libraries |

---

### Target Project File Package Section

After all package updates, the `<ItemGroup>` for packages should look like:

```xml
<ItemGroup>
  <!-- Core application packages -->
  <PackageReference Include="Autofac" Version="8.3.0" />
  <PackageReference Include="Antlr4" Version="4.6.6" />
  <PackageReference Include="EntityFramework" Version="6.5.1" />

  <!-- Updated Microsoft packages -->
  <PackageReference Include="Microsoft.Bcl.AsyncInterfaces" Version="10.0.5" />
  <PackageReference Include="Newtonsoft.Json" Version="13.0.4" />
  <PackageReference Include="System.Diagnostics.DiagnosticSource" Version="10.0.5" />
  <PackageReference Include="System.Runtime.CompilerServices.Unsafe" Version="6.1.2" />

  <!-- Client-side libraries (optional—can be managed via LibMan or npm instead) -->
  <PackageReference Include="bootstrap" Version="5.3.7" />
  <PackageReference Include="jQuery" Version="3.7.1" />
  <PackageReference Include="jQuery.Validation" Version="1.21.0" />
  <PackageReference Include="Microsoft.jQuery.Unobtrusive.Validation" Version="4.0.0" />
  <PackageReference Include="Modernizr" Version="2.8.3" />
  <PackageReference Include="WebGrease" Version="1.6.0" />
</ItemGroup>
```

**Note on Client-Side Libraries**: 
- Client-side packages (bootstrap, jQuery, etc.) managed via NuGet are unconventional in modern .NET Core development
- Consider managing these via:
  - **LibMan** (Library Manager) built into Visual Studio
  - **npm** with package.json
  - **CDN references** in HTML
  - Manual download to `wwwroot/lib/`

For this migration, keeping them as NuGet packages initially is acceptable to minimize changes, but refactoring to modern client-side package management is recommended as a follow-up task.

---

### Package Validation Commands

After updating packages in the project file:

```bash
# Restore all packages
dotnet restore

# List all packages (verify versions)
dotnet list package

# Check for transitive dependencies
dotnet list package --include-transitive

# Check for package vulnerabilities
dotnet list package --vulnerable
```

Expected output:
- Restore completes without errors
- All packages show correct versions
- No vulnerable packages reported

---

## Breaking Changes Catalog

This section catalogs all breaking changes identified in the assessment and provides specific migration guidance for each.

---

### Category 1: ASP.NET MVC Controllers (System.Web.Mvc → Microsoft.AspNetCore.Mvc)

**Affected Files**: All controller files (Controllers\*.cs)

**Total API Incompatibilities**: 67 instances

#### 1.1 Namespace Changes

**Breaking Change**: `System.Web.Mvc` namespace does not exist in .NET Core.

**Current Code**:
```csharp
using System.Web.Mvc;
```

**Migration**:
```csharp
using Microsoft.AspNetCore.Mvc;
```

**Instances**: All controller files

**Validation**: Project builds without namespace errors.

---

#### 1.2 Controller Base Class

**Breaking Change**: `System.Web.Mvc.Controller` → `Microsoft.AspNetCore.Mvc.Controller` (same name, different namespace)

**Current Code**:
```csharp
public class HomeController : Controller
{
    // System.Web.Mvc.Controller implied
}
```

**Migration**:
```csharp
using Microsoft.AspNetCore.Mvc;

public class HomeController : Controller
{
    // Microsoft.AspNetCore.Mvc.Controller
}
```

**Impact**: Usually seamless once namespace updated, but watch for:
- Ambiguous references if both namespaces present
- Different constructor signatures
- Different base class members

**Instances**: Every controller class

**Validation**: Controllers instantiate correctly; DI works.

---

#### 1.3 ActionResult Return Types

**Breaking Change**: `ActionResult` class moved to `Microsoft.AspNetCore.Mvc`; best practice changed to `IActionResult`.

**Current Code**:
```csharp
public ActionResult Index()
{
    return View();
}
```

**Migration Option 1** (Recommended):
```csharp
public IActionResult Index()
{
    return View();
}
```

**Migration Option 2** (Also valid):
```csharp
public ActionResult Index()
{
    // Still works, but IActionResult is preferred
    return View();
}
```

**Specific Return Types**:
- `ViewResult` → Available in both (prefer `IActionResult`)
- `JsonResult` → Available in both (prefer `IActionResult`)
- `RedirectToActionResult` → Available in both (prefer `IActionResult`)
- `PartialViewResult` → Available in both (prefer `IActionResult`)

**Instances**: Every controller action method (~67 total based on assessment)

**Validation**: All actions return appropriate result types; routing works.

---

#### 1.4 ViewBag and ViewData

**Breaking Change**: Minimal—mostly compatible but technically different implementations.

**Current Code**:
```csharp
ViewBag.Message = "Welcome";
ViewData["Title"] = "Home Page";
```

**Migration**:
```csharp
// No changes needed—API is compatible
ViewBag.Message = "Welcome";
ViewData["Title"] = "Home Page";
```

**Instances**: Throughout controllers and views

**Validation**: ViewBag/ViewData values accessible in views.

---

#### 1.5 View() Method

**Breaking Change**: Method signature unchanged, but behavior differences possible.

**Current Code**:
```csharp
return View();
return View("ViewName");
return View(model);
return View("ViewName", model);
```

**Migration**:
```csharp
// Same API—no changes needed
return View();
return View("ViewName");
return View(model);
return View("ViewName", model);
```

**Note**: View discovery paths may differ; ensure views are in standard locations:
- `Views/{ControllerName}/{ActionName}.cshtml`
- `Views/Shared/{ViewName}.cshtml`

**Instances**: Throughout controllers

**Validation**: All views render correctly; no view not found errors.

---

#### 1.6 RedirectToAction() Method

**Breaking Change**: API mostly compatible but returns different type.

**Current Code**:
```csharp
return RedirectToAction("Index");
return RedirectToAction("Index", "Home");
return RedirectToAction("Index", new { id = 1 });
```

**Migration**:
```csharp
// Same API—no changes needed
return RedirectToAction("Index");
return RedirectToAction("Index", "Home");
return RedirectToAction("Index", new { id = 1 });
```

**Instances**: Throughout controllers

**Validation**: Redirects work correctly; routes resolve.

---

#### 1.7 HttpPost, HttpGet, and Other HTTP Method Attributes

**Breaking Change**: Minimal—attributes exist in both frameworks with same names.

**Current Code**:
```csharp
[HttpPost]
public ActionResult Create(Model model)
{
    // ...
}
```

**Migration**:
```csharp
// No changes needed—attributes are compatible
[HttpPost]
public IActionResult Create(Model model)
{
    // ...
}
```

**Instances**: Throughout controllers

**Validation**: HTTP method routing works correctly; POST/GET/etc. actions respond to correct verbs.

---

#### 1.8 Model Binding

**Breaking Change**: Model binding engine completely rewritten, but most scenarios compatible.

**Current Code**:
```csharp
public ActionResult Edit(int id, FormCollection collection)
{
    // ...
}

public ActionResult Create(MyModel model)
{
    // ...
}
```

**Migration**:
```csharp
// FormCollection → IFormCollection (avoid if possible; use strongly-typed models)
public IActionResult Edit(int id, IFormCollection collection)
{
    // ...
}

// Strongly-typed binding works the same
public IActionResult Create(MyModel model)
{
    // ...
}
```

**Preferred Pattern** (ASP.NET Core):
```csharp
// Use strongly-typed models; avoid IFormCollection
public IActionResult Create(MyModel model)
{
    if (ModelState.IsValid)
    {
        // Process model
        return RedirectToAction("Index");
    }
    return View(model);
}
```

**Instances**: Controller actions with parameters

**Validation**: Model binding works; form values bind to model properties correctly.

---

### Category 2: System.Web.Optimization (Bundling and Minification)

**Affected Files**: App_Start\BundleConfig.cs, Views\Shared\_Layout.cshtml

**Total API Incompatibilities**: ~15 instances

#### 2.1 Bundle and BundleCollection Classes

**Breaking Change**: `System.Web.Optimization.Bundle`, `BundleCollection`, `ScriptBundle`, `StyleBundle` do not exist in .NET Core.

**Current Code** (App_Start\BundleConfig.cs):
```csharp
using System.Web.Optimization;

public class BundleConfig
{
    public static void RegisterBundles(BundleCollection bundles)
    {
        bundles.Add(new ScriptBundle("~/bundles/jquery").Include(
                    "~/Scripts/jquery-{version}.js"));

        bundles.Add(new StyleBundle("~/Content/css").Include(
                    "~/Content/bootstrap.css",
                    "~/Content/site.css"));
    }
}
```

**Migration**: Remove BundleConfig.cs entirely; replace with one of:

**Option 1: Raw HTML References** (Simplest)

In `Views\Shared\_Layout.cshtml`:
```cshtml
<!-- Instead of @Scripts.Render("~/bundles/jquery") -->
<script src="~/lib/jquery/dist/jquery.min.js"></script>
<script src="~/lib/bootstrap/dist/js/bootstrap.bundle.min.js"></script>

<!-- Instead of @Styles.Render("~/Content/css") -->
<link rel="stylesheet" href="~/lib/bootstrap/dist/css/bootstrap.min.css" />
<link rel="stylesheet" href="~/css/site.css" />
```

Move files from `Scripts/` and `Content/` to `wwwroot/lib/` (ASP.NET Core static file convention).

**Option 2: Modern Bundling Library** (e.g., WebOptimizer)

Add package:
```xml
<PackageReference Include="LigerShark.WebOptimizer.Core" Version="3.0.422" />
```

Configure in Program.cs:
```csharp
builder.Services.AddWebOptimizer(pipeline =>
{
    pipeline.AddJavaScriptBundle("/js/site.min.js", "js/site.js");
    pipeline.AddCssBundle("/css/site.min.css", "css/site.css");
});

app.UseWebOptimizer();
```

**Instances**: BundleConfig.cs (~5-10 bundle definitions), _Layout.cshtml (~3-5 render calls)

**Validation**: 
- Static files load correctly (check browser network tab)
- CSS applies (page has styling)
- JavaScript executes (check browser console, no errors)

---

#### 2.2 Scripts.Render() and Styles.Render() Helpers

**Breaking Change**: `@Scripts.Render()` and `@Styles.Render()` do not exist in ASP.NET Core.

**Current Code** (Views\Shared\_Layout.cshtml):
```cshtml
@Scripts.Render("~/bundles/jquery")
@Scripts.Render("~/bundles/bootstrap")
@Styles.Render("~/Content/css")
```

**Migration**:
```cshtml
<!-- Raw HTML references -->
<script src="~/lib/jquery/dist/jquery.min.js"></script>
<script src="~/lib/bootstrap/dist/js/bootstrap.bundle.min.js"></script>

<link rel="stylesheet" href="~/lib/bootstrap/dist/css/bootstrap.min.css" />
<link rel="stylesheet" href="~/css/site.css" />
```

**Instances**: ~3-5 in _Layout.cshtml

**Validation**: View source in browser; verify all `<script>` and `<link>` tags present and loading (200 status).

---

### Category 3: System.Web.Routing (Routing Configuration)

**Affected Files**: App_Start\RouteConfig.cs, Global.asax.cs

**Total API Incompatibilities**: ~5 instances

#### 3.1 RouteCollection.MapRoute()

**Breaking Change**: `RouteCollection.MapRoute()` does not exist; use `app.MapControllerRoute()`.

**Current Code** (App_Start\RouteConfig.cs):
```csharp
using System.Web.Mvc;
using System.Web.Routing;

public class RouteConfig
{
    public static void RegisterRoutes(RouteCollection routes)
    {
        routes.IgnoreRoute("{resource}.axd/{*pathInfo}");

        routes.MapRoute(
            name: "Default",
            url: "{controller}/{action}/{id}",
            defaults: new { controller = "Home", action = "Index", id = UrlParameter.Optional }
        );
    }
}
```

**Migration** (Program.cs):
```csharp
// After app.UseRouting();

app.MapControllerRoute(
    name: "default",
    pattern: "{controller=Home}/{action=Index}/{id?}");
```

**Key Changes**:
- `url:` → `pattern:`
- `defaults: new { controller = "Home", ... }` → Inline defaults: `{controller=Home}`
- `id = UrlParameter.Optional` → `{id?}` (optional parameter syntax)
- `routes.IgnoreRoute()` → Not needed (static files handled by `app.UseStaticFiles()`)

**Instances**: RouteConfig.cs (~1-3 route definitions)

**Validation**: 
- All routes resolve correctly
- Default route works (Home/Index)
- Optional parameters work (`{id?}`)

---

#### 3.2 UrlParameter.Optional

**Breaking Change**: `UrlParameter.Optional` does not exist; use `{id?}` syntax.

**Current Code**:
```csharp
defaults: new { controller = "Home", action = "Index", id = UrlParameter.Optional }
```

**Migration**:
```csharp
pattern: "{controller=Home}/{action=Index}/{id?}"
```

**Instances**: ~1-3 route definitions

**Validation**: Optional parameters work; routes with and without parameter both resolve.

---

### Category 4: Global Filters (System.Web.Mvc.GlobalFilterCollection)

**Affected Files**: App_Start\FilterConfig.cs, Global.asax.cs

**Total API Incompatibilities**: ~3 instances

#### 4.1 GlobalFilterCollection and HandleErrorAttribute

**Breaking Change**: `GlobalFilterCollection` and `HandleErrorAttribute` do not exist in ASP.NET Core.

**Current Code** (App_Start\FilterConfig.cs):
```csharp
using System.Web.Mvc;

public class FilterConfig
{
    public static void RegisterGlobalFilters(GlobalFilterCollection filters)
    {
        filters.Add(new HandleErrorAttribute());
    }
}
```

**Migration** (Program.cs):
```csharp
// Exception handling middleware
if (!app.Environment.IsDevelopment())
{
    app.UseExceptionHandler("/Home/Error");
    app.UseHsts();
}
else
{
    app.UseDeveloperExceptionPage();
}
```

Create error handler action:
```csharp
// HomeController.cs
public IActionResult Error()
{
    return View(new ErrorViewModel { RequestId = Activity.Current?.Id ?? HttpContext.TraceIdentifier });
}
```

Create error view: `Views\Shared\Error.cshtml`

**Instances**: FilterConfig.cs (~1-2 filter registrations)

**Validation**: 
- Trigger exception in controller
- Verify error page displays (not yellow screen of death)
- Verify detailed errors in development mode

---

### Category 5: Application Lifecycle (System.Web.HttpApplication)

**Affected Files**: Global.asax.cs, Global.asax

**Total API Incompatibilities**: ~2 instances

#### 5.1 HttpApplication and Application_Start()

**Breaking Change**: `System.Web.HttpApplication` does not exist in .NET Core; application startup completely redesigned.

**Current Code** (Global.asax.cs):
```csharp
using System.Web;
using System.Web.Mvc;
using System.Web.Optimization;
using System.Web.Routing;

namespace eShopLite.StoreFx
{
    public class MvcApplication : System.Web.HttpApplication
    {
        protected void Application_Start()
        {
            AreaRegistration.RegisterAllAreas();
            FilterConfig.RegisterGlobalFilters(GlobalFilters.Filters);
            RouteConfig.RegisterRoutes(RouteTable.Routes);
            BundleConfig.RegisterBundles(BundleTable.Bundles);
        }
    }
}
```

**Migration** (Program.cs):
```csharp
var builder = WebApplication.CreateBuilder(args);

// Service registration (replaces DI setup)
builder.Services.AddControllersWithViews();

var app = builder.Build();

// Middleware pipeline (replaces Application_Start configuration)
if (!app.Environment.IsDevelopment())
{
    app.UseExceptionHandler("/Home/Error");
    app.UseHsts();
}

app.UseHttpsRedirection();
app.UseStaticFiles();
app.UseRouting();
app.UseAuthorization();

// Routing (replaces RouteConfig.RegisterRoutes)
app.MapControllerRoute(
    name: "default",
    pattern: "{controller=Home}/{action=Index}/{id?}");

app.Run();
```

**Migration Mapping**:
- `Application_Start()` → Top-level Program.cs statements
- `AreaRegistration.RegisterAllAreas()` → Areas configured via routing (if using areas)
- `FilterConfig.RegisterGlobalFilters()` → Middleware or service filter registration
- `RouteConfig.RegisterRoutes()` → `app.MapControllerRoute()`
- `BundleConfig.RegisterBundles()` → Removed or replaced

**Instances**: Global.asax.cs (~1 class, ~5-10 configuration calls)

**Validation**: 
- Application starts without errors
- All startup configuration executes correctly
- Routing, filters, services work as expected

---

### Category 6: Dependency Injection (Autofac.Mvc5)

**Affected Files**: Global.asax.cs or separate DI configuration file

**Total API Incompatibilities**: ~5-10 instances (varies by DI setup)

#### 6.1 Autofac.Mvc5 Integration

**Breaking Change**: `Autofac.Mvc5` package incompatible; `DependencyResolver.SetResolver()` does not exist.

**Current Code** (assumed):
```csharp
using Autofac;
using Autofac.Integration.Mvc;

var builder = new ContainerBuilder();

// Register controllers
builder.RegisterControllers(typeof(MvcApplication).Assembly);

// Register services
builder.RegisterType<MyService>().As<IMyService>().InstancePerLifetimeScope();
builder.RegisterType<AnotherService>().As<IAnotherService>().InstancePerDependency();

var container = builder.Build();
DependencyResolver.SetResolver(new AutofacDependencyResolver(container));
```

**Migration Option 1: ASP.NET Core Built-In DI** (Recommended)

```csharp
// Program.cs
builder.Services.AddScoped<IMyService, MyService>();
builder.Services.AddTransient<IAnotherService, AnotherService>();
```

**Migration Option 2: Continue Using Autofac with ASP.NET Core**

Add package:
```xml
<PackageReference Include="Autofac.Extensions.DependencyInjection" Version="9.0.0" />
```

Configure:
```csharp
// Program.cs
builder.Host.UseServiceProviderFactory(new AutofacServiceProviderFactory());

builder.Host.ConfigureContainer<ContainerBuilder>(containerBuilder =>
{
    containerBuilder.RegisterType<MyService>().As<IMyService>().InstancePerLifetimeScope();
    containerBuilder.RegisterType<AnotherService>().As<IAnotherService>().InstancePerDependency();
});
```

**Lifetime Mapping**:
| Autofac | ASP.NET Core DI |
| :--- | :--- |
| `InstancePerDependency()` | `AddTransient<>()` |
| `InstancePerLifetimeScope()` | `AddScoped<>()` |
| `InstancePerRequest()` | `AddScoped<>()` |
| `SingleInstance()` | `AddSingleton<>()` |

**Instances**: Varies by application DI setup (~5-20 registrations typical)

**Validation**: 
- All services resolve correctly
- Service lifetimes behave as expected
- No circular dependency errors
- Controllers receive injected dependencies

---

### Category 7: Entity Framework (Configuration and Initialization)

**Affected Files**: Global.asax.cs, DbContext classes, configuration files

**Total API Incompatibilities**: ~0-2 (EF6 mostly compatible, but initialization differs)

#### 7.1 Database Initialization

**Breaking Change**: `Database.SetInitializer<>()` pattern differs in .NET Core.

**Current Code**:
```csharp
// In Global.asax.cs Application_Start() or static constructor
Database.SetInitializer(new MigrateDatabaseToLatestVersion<MyDbContext, Configuration>());
```

**Migration**: 

EF6 on .NET Core typically doesn't use automatic initialization. Instead, run migrations explicitly:

```bash
# Command line
Update-Database -ConfigurationTypeName MyNamespace.Migrations.Configuration
```

Or in code:
```csharp
// In Program.cs, after app.Build()
using (var scope = app.Services.CreateScope())
{
    var context = scope.ServiceProvider.GetRequiredService<MyDbContext>();
    context.Database.Migrate(); // If using EF Core
    // or
    var migrator = new System.Data.Entity.Migrations.DbMigrator(new Configuration());
    migrator.Update(); // If using EF6
}
```

**Instances**: ~1-2 initialization calls

**Validation**: 
- Database initializes correctly
- Migrations apply (if using)
- Queries execute successfully

---

### Category 8: Configuration (web.config → appsettings.json)

**Affected Files**: Web.config, application code accessing configuration

**Total API Incompatibilities**: Varies by configuration usage

#### 8.1 ConfigurationManager.AppSettings

**Breaking Change**: `ConfigurationManager.AppSettings` does not exist; use `IConfiguration`.

**Current Code**:
```csharp
using System.Configuration;

string setting = ConfigurationManager.AppSettings["MySetting"];
string connStr = ConfigurationManager.ConnectionStrings["DefaultConnection"].ConnectionString;
```

**Migration**:

Create `appsettings.json`:
```json
{
  "AppSettings": {
    "MySetting": "value"
  },
  "ConnectionStrings": {
    "DefaultConnection": "connection string"
  }
}
```

Access in code:
```csharp
using Microsoft.Extensions.Configuration;

public class MyService
{
    private readonly IConfiguration _configuration;

    public MyService(IConfiguration configuration)
    {
        _configuration = configuration;
    }

    public void DoSomething()
    {
        string setting = _configuration["AppSettings:MySetting"];
        string connStr = _configuration.GetConnectionString("DefaultConnection");
    }
}
```

**Instances**: Varies by application (every configuration access point)

**Validation**: 
- All configuration values accessible
- Connection strings work
- Environment-specific settings load correctly (appsettings.Development.json, etc.)

---

### Breaking Changes Summary by Severity

| Severity | Count | Category | Mitigation Complexity |
| :--- | :---: | :--- | :---: |
| 🔴 **Critical** | ~67 | System.Web.Mvc API changes | 🟡 Medium (systematic namespace replacement) |
| 🔴 **High** | ~15 | Bundling/Minification removal | 🟢 Low (replace with raw HTML) or 🟡 Medium (modern bundling) |
| 🟡 **Medium** | ~5 | Routing API changes | 🟢 Low (straightforward mapping) |
| 🟡 **Medium** | ~3 | Global filters | 🟢 Low (middleware replacement) |
| 🔴 **High** | ~2 | Application lifecycle | 🟡 Medium (Program.cs rewrite) |
| 🔴 **High** | ~5-10 | Dependency injection | 🟡 Medium (service registration mapping) |
| 🟢 **Low** | ~2 | Entity Framework initialization | 🟢 Low (minor adjustment) |
| 🟡 **Medium** | Varies | Configuration access | 🟢 Low (IConfiguration injection) |

**Total Breaking Changes**: ~100-110 instances across all categories

**Overall Migration Complexity**: 🔴 **High** due to volume and architectural scope, but individual fixes are mostly straightforward and well-documented.

---

## Testing & Validation Strategy

This section defines a comprehensive, multi-level testing approach to validate the migration from .NET Framework 4.8 to .NET 10.

---

### Testing Pyramid

```
                    ┌─────────────────────┐
                    │   Manual E2E Testing│  ← Comprehensive user scenarios
                    │    (Critical Level) │
                    └─────────────────────┘
                  ┌───────────────────────────┐
                  │   Integration Testing     │  ← Feature-level validation
                  │      (High Level)         │
                  └───────────────────────────┘
              ┌─────────────────────────────────────┐
              │      Functional Testing             │  ← Controller/view validation
              │         (Medium Level)              │
              └─────────────────────────────────────┘
          ┌───────────────────────────────────────────────┐
          │          Build & Startup Testing              │  ← Compilation & initialization
          │              (Low Level)                      │
          └───────────────────────────────────────────────┘
```

---

### Phase-by-Phase Testing Requirements

#### Phase 1: Atomic Upgrade - Testing

Testing occurs **after** all code changes are complete and the project builds successfully.

**Checkpoint 1: Build Validation**

Run after project file conversion and package updates:

```bash
dotnet clean
dotnet restore
dotnet build --configuration Release
```

**Pass Criteria**:
- ✅ `dotnet restore` completes without package conflicts or errors
- ✅ `dotnet build` succeeds with 0 errors
- ✅ 0 warnings about obsolete APIs (or only expected warnings documented)
- ✅ Output assemblies generated in `bin/Release/net10.0/`

**Common Issues**:
- Package version conflicts → Review transitive dependencies with `dotnet list package --include-transitive`
- Missing types → Verify all framework-included packages removed and ASP.NET Core references present
- Namespace errors → Verify all `System.Web.*` namespaces replaced

---

**Checkpoint 2: Startup Validation**

Run after Program.cs created and application architecture migrated:

```bash
dotnet run --configuration Release
```

**Pass Criteria**:
- ✅ Application starts without exceptions
- ✅ Console output shows listening URL (e.g., `http://localhost:5000`)
- ✅ No error messages in startup logs
- ✅ All services registered successfully (no DI resolution errors)

**Common Issues**:
- DI resolution failures → Verify all services registered in Program.cs
- Missing configuration → Verify appsettings.json exists and loads correctly
- Middleware errors → Verify middleware order correct (UseRouting before MapControllerRoute)
- Port conflicts → Change port in launchSettings.json if needed

**Test Procedure**:
1. Start application: `dotnet run`
2. Observe console output
3. Application should display: "Now listening on: http://localhost:XXXX"
4. Application should remain running (not exit immediately)
5. Press Ctrl+C to stop; verify graceful shutdown

---

**Checkpoint 3: Static Files Validation**

Run after wwwroot folder created and static files migrated:

**Test Procedure**:
1. Start application
2. Open browser to `http://localhost:XXXX/`
3. Open browser Developer Tools (F12)
4. Go to Network tab
5. Reload page

**Pass Criteria**:
- ✅ All CSS files load (status 200)
- ✅ All JavaScript files load (status 200)
- ✅ All images load (status 200)
- ✅ No 404 errors in Network tab
- ✅ Page has styling (not unstyled HTML)
- ✅ Browser console shows no JavaScript errors

**Common Issues**:
- 404 for CSS/JS → Verify files in `wwwroot/` folder
- 404 for specific files → Check file paths in _Layout.cshtml
- Permission errors → Verify `app.UseStaticFiles()` in middleware pipeline

---

**Checkpoint 4: Routing Validation**

Run after routing configured in Program.cs:

**Test Procedure**:

Test each known route:

1. **Default Route**: `http://localhost:XXXX/`
   - Should route to Home/Index
   - Page should load

2. **Explicit Controller/Action**: `http://localhost:XXXX/Home/About`
   - Should route to Home/About action
   - Page should load

3. **Optional Parameters**: `http://localhost:XXXX/Product/Details/123` (if applicable)
   - Should route with parameter
   - Parameter should be accessible in controller

4. **404 Test**: `http://localhost:XXXX/InvalidController/InvalidAction`
   - Should return 404 or error page
   - Should not crash application

**Pass Criteria**:
- ✅ All routes resolve correctly
- ✅ Controllers and actions execute
- ✅ Route parameters bind correctly
- ✅ Default route works (Home/Index)
- ✅ Invalid routes handled gracefully (404 or error page)

---

**Checkpoint 5: Controller Validation**

Run after all controllers updated to ASP.NET Core:

**Test Procedure**:

For each controller:

1. Navigate to each action via browser
2. Verify view renders
3. Verify data displays correctly (if applicable)
4. Test form submission (if applicable)
5. Check browser console for errors

**Pass Criteria**:
- ✅ All controller actions accessible
- ✅ All views render without errors
- ✅ ViewBag/ViewData values display correctly
- ✅ Model binding works for forms
- ✅ Redirects work correctly
- ✅ No server errors (500)
- ✅ No exceptions in application logs

**Test Matrix**:

| Controller | Action | Method | Expected Behavior | Status |
| :--- | :--- | :--- | :--- | :---: |
| Home | Index | GET | Display home page | ☐ |
| Home | About | GET | Display about page | ☐ |
| Home | Contact | GET | Display contact form | ☐ |
| Home | Contact | POST | Submit contact form, redirect | ☐ |
| ... | ... | ... | ... | ☐ |

---

**Checkpoint 6: Database Validation**

Run after Entity Framework configuration migrated:

**Test Procedure**:

1. Verify connection string in appsettings.json
2. Start application
3. Trigger database queries:
   - Navigate to pages that query data
   - View data lists
   - View detail pages
   - Create/update/delete records (if applicable)
4. Check application logs for database queries

**Pass Criteria**:
- ✅ Database connection succeeds
- ✅ Queries execute without errors
- ✅ Data displays correctly
- ✅ CRUD operations function (if applicable)
- ✅ Transactions work (if used)
- ✅ Async queries work (if used)
- ✅ No N+1 query issues (validate with logging or profiler)

**Common Issues**:
- Connection failures → Verify connection string format (may differ slightly from .NET Framework)
- Provider errors → Verify SQL Server provider compatible with .NET 10
- Query errors → Check for EF6 .NET Core differences in query translation

---

#### Phase 2: Validation & Testing

This phase occurs after Phase 1 (Atomic Upgrade) is complete and the application builds and runs.

**Level 1: Smoke Testing**

Quick validation of critical functionality to identify major issues.

**Test Cases**:

1. **Application Starts**: ✅ `dotnet run` succeeds
2. **Home Page Loads**: ✅ Navigate to `/`, page renders
3. **Navigation Works**: ✅ Click links, pages load
4. **Forms Submit**: ✅ Submit a form (if applicable), processes correctly
5. **Data Displays**: ✅ View pages with database data, displays correctly

**Pass Criteria**: All smoke tests pass; no critical blockers.

---

**Level 2: Comprehensive Functionality Testing**

Detailed validation of all application features.

**Test Categories**:

**1. User Interface Testing**

- [ ] All pages load without errors
- [ ] All pages render correctly (styling intact)
- [ ] All forms display correctly
- [ ] All form inputs function (text boxes, dropdowns, checkboxes, etc.)
- [ ] Client-side validation works (if applicable)
- [ ] JavaScript functionality works (dropdowns, toggles, AJAX calls, etc.)
- [ ] Responsive design works (if applicable)

**2. Business Logic Testing**

- [ ] All CRUD operations function correctly
- [ ] Data validation works (both client and server side)
- [ ] Business rules enforced correctly
- [ ] Error messages display appropriately
- [ ] Success messages display appropriately

**3. Data Access Testing**

- [ ] All database queries execute successfully
- [ ] Data retrieval correct
- [ ] Data insertion/update/deletion correct
- [ ] Transactions work correctly
- [ ] Concurrency handled correctly (if applicable)
- [ ] Database migrations applied correctly (if using)

**4. Integration Testing**

- [ ] Authentication works (if applicable)
- [ ] Authorization works (if applicable)
- [ ] Session management works (if applicable)
- [ ] External API calls work (if applicable)
- [ ] File uploads work (if applicable)
- [ ] Email sending works (if applicable)

**5. Error Handling Testing**

- [ ] Application exceptions handled gracefully
- [ ] Error pages display correctly
- [ ] Detailed errors shown in development mode
- [ ] Generic errors shown in production mode
- [ ] Logging works correctly
- [ ] 404 pages display correctly

---

**Level 3: End-to-End Scenario Testing**

Test complete user workflows from start to finish.

**Example Scenarios** (tailor to actual application):

**Scenario 1: User Registration & Login** (if applicable)
1. Navigate to registration page
2. Fill out registration form
3. Submit form
4. Verify success message
5. Verify email sent (if applicable)
6. Navigate to login page
7. Login with new credentials
8. Verify successful login
9. Verify user dashboard displays

**Scenario 2: Product Browse & Purchase** (if e-commerce)
1. Navigate to product listing
2. Browse products
3. Click product details
4. Add product to cart
5. View cart
6. Proceed to checkout
7. Complete purchase
8. Verify order confirmation

**Scenario 3: Data Entry Workflow** (if data application)
1. Navigate to data entry page
2. Fill out form
3. Submit form
4. Verify validation
5. Verify data saved
6. Navigate to list page
7. Verify new entry appears
8. Edit entry
9. Verify changes saved
10. Delete entry (if applicable)
11. Verify entry removed

**Pass Criteria**: All scenarios complete successfully without errors.

---

### Performance Testing

Validate that performance is acceptable after migration.

**Test Areas**:

**1. Page Load Time**

Measure time for pages to load:

- Home page
- Data listing pages
- Detail pages
- Form pages

**Acceptance Criteria**: Page load times similar to or better than .NET Framework version.

**Tools**: Browser Developer Tools (Network tab), Application Insights (if integrated)

---

**2. Database Query Performance**

Measure query execution times:

- Simple queries (SELECT single row)
- Complex queries (JOIN multiple tables)
- Aggregation queries (SUM, COUNT, etc.)
- Large result sets

**Acceptance Criteria**: Query times similar to or better than .NET Framework version.

**Tools**: Application logs with query timing, SQL Profiler, EF logging

---

**3. Memory Usage**

Monitor application memory usage:

- Baseline memory (application idle)
- Memory under load (concurrent users)
- Memory after extended use (check for leaks)

**Acceptance Criteria**: Memory usage stable; no memory leaks.

**Tools**: Task Manager, Performance Monitor, dotnet-counters

---

**4. Throughput Testing** (if applicable)

Test concurrent user capacity:

- Simulate 10 concurrent users
- Simulate 50 concurrent users
- Simulate 100 concurrent users

**Acceptance Criteria**: Application responsive under expected load.

**Tools**: Apache JMeter, Artillery, Visual Studio Load Testing

---

### Regression Testing

Ensure migrated application behaves identically to .NET Framework version.

**Comparison Areas**:

1. **Functionality**: All features work the same
2. **UI Rendering**: Pages look identical
3. **Data Results**: Queries return same data
4. **Validation**: Validation rules behave identically
5. **Error Handling**: Errors handled the same way
6. **Performance**: Performance similar or better

**Test Procedure**:

1. **Side-by-Side Testing**:
   - Run .NET Framework version (on feature/v1 branch)
   - Run .NET 10 version (on upgrade-to-NET10 branch)
   - Execute same test cases on both
   - Compare results

2. **Screenshot Comparison**:
   - Capture screenshots of key pages on both versions
   - Compare visually for differences
   - Verify styling, layout, and content identical

3. **Data Comparison**:
   - Execute same database queries on both versions
   - Compare result sets
   - Verify data integrity maintained

---

### Validation Checklist (Complete)

**Project Structure**:
- [ ] Project file is SDK-style format
- [ ] TargetFramework is net10.0
- [ ] No incompatible packages in project file
- [ ] All framework-included packages removed
- [ ] All package versions updated as specified

**Code**:
- [ ] No System.Web.* namespace references remain
- [ ] All controllers use Microsoft.AspNetCore.Mvc
- [ ] Program.cs exists and contains startup configuration
- [ ] Global.asax.cs removed or excluded from compilation
- [ ] Routing configured in Program.cs
- [ ] DI configured in Program.cs
- [ ] Bundling/minification replaced or removed
- [ ] All views updated (if needed)
- [ ] Configuration migrated to appsettings.json

**Configuration**:
- [ ] appsettings.json exists with required settings
- [ ] appsettings.Development.json exists (if needed)
- [ ] Connection strings migrated and working
- [ ] All app settings migrated
- [ ] Configuration injection works in code

**Build**:
- [ ] `dotnet build` succeeds with 0 errors
- [ ] `dotnet build` produces 0 warnings (or only expected warnings)
- [ ] No obsolete API warnings

**Runtime**:
- [ ] Application starts successfully
- [ ] No startup exceptions
- [ ] All routes respond correctly
- [ ] Static files serve correctly
- [ ] Database connectivity works
- [ ] All controllers function correctly
- [ ] All views render correctly
- [ ] Forms submit correctly
- [ ] Error handling works

**Testing**:
- [ ] Smoke tests pass
- [ ] Functional tests pass
- [ ] End-to-end scenarios pass
- [ ] Performance acceptable
- [ ] No regression issues identified

**Quality**:
- [ ] No security vulnerabilities in packages
- [ ] No deprecated packages remain
- [ ] Code follows .NET Core patterns
- [ ] Documentation updated

---

### Testing Tools & Commands

**Build & Validation**:
```bash
# Clean build
dotnet clean
dotnet restore
dotnet build --configuration Release

# Run application
dotnet run --configuration Release

# Check package vulnerabilities
dotnet list package --vulnerable

# List all packages
dotnet list package

# Check for outdated packages
dotnet list package --outdated
```

**Logging & Diagnostics**:
```bash
# Run with detailed logging
dotnet run --configuration Release --verbosity detailed

# Enable EF query logging (in appsettings.json)
{
  "Logging": {
    "LogLevel": {
      "Microsoft.EntityFrameworkCore.Database.Command": "Information"
    }
  }
}
```

**Performance Monitoring**:
```bash
# Install dotnet-counters
dotnet tool install --global dotnet-counters

# Monitor application
dotnet-counters monitor --process-id <PID> --counters System.Runtime,Microsoft.AspNetCore.Hosting

# Memory snapshot
dotnet-dump collect --process-id <PID>
```

---

### Sign-Off Criteria

The migration is considered **complete and validated** when:

✅ All checklist items above are checked  
✅ All smoke tests pass  
✅ All functional tests pass  
✅ All end-to-end scenarios pass  
✅ Performance is acceptable  
✅ No critical or high-priority bugs remain  
✅ Stakeholders approve functionality  
✅ Documentation updated  
✅ Deployment plan validated  

**Final Approval**: Project lead or stakeholder signs off on migration success before merging `upgrade-to-NET10` branch to main.

---

## Risk Management

### High-Level Risk Assessment

| Risk Category | Level | Description | Mitigation |
| :--- | :---: | :--- | :--- |
| **Framework Paradigm Shift** | 🔴 Critical | Complete architectural change from .NET Framework to .NET Core | Comprehensive assessment completed; detailed breaking changes catalog; clear migration paths documented |
| **Application Startup** | 🔴 High | Global.asax pattern completely replaced in .NET Core | Document exact configuration mappings; validate startup sequence; test application initialization |
| **Dependency Injection** | 🔴 High | Autofac.Mvc5 incompatible; must migrate to built-in DI | Review all Autofac registrations; map to ASP.NET Core DI; test service resolution |
| **Routing System** | 🟡 Medium | RouteCollection API incompatible; requires ASP.NET Core routing | Map existing routes to new pattern; test all route configurations |
| **Asset Management** | 🟡 Medium | System.Web.Optimization not supported | Use raw HTML references or implement modern bundling; validate asset loading |
| **Package Incompatibilities** | 🟡 Medium | 2 packages incompatible, 3 requiring upgrades | Remove/replace incompatible packages; upgrade required packages; validate functionality |
| **Entity Framework** | 🟡 Medium | EF6 on .NET Core has differences from .NET Framework | Verify EF6 .NET Core compatibility; test all database operations; consider EF Core migration if issues arise |
| **API Breaking Changes** | 🔴 High | 67 binary incompatible APIs requiring changes | Systematic replacement following catalog; compile-time validation catches most issues |
| **Configuration System** | 🟡 Medium | web.config pattern replaced by appsettings.json + code | Migrate configuration values; test configuration loading; validate environment-specific settings |
| **Build System** | 🟡 Low | SDK-style project format changes build process | Test build on developer machines and CI/CD; update build scripts if needed |

### High-Risk Changes Detail

#### 1. Application Startup Architecture (🔴 Critical)

**Risk**: Global.asax.cs pattern does not exist in .NET Core; application may fail to initialize correctly.

**Description**: ASP.NET Framework uses Global.asax.cs with Application_Start, Application_BeginRequest, etc. ASP.NET Core uses Program.cs with WebApplicationBuilder and middleware pipeline.

**Current Code Pattern**:
```csharp
// Global.asax.cs
protected void Application_Start()
{
    AreaRegistration.RegisterAllAreas();
    RouteConfig.RegisterRoutes(RouteTable.Routes);
    BundleConfig.RegisterBundles(BundleTable.Bundles);
    FilterConfig.RegisterGlobalFilters(GlobalFilters.Filters);
    // Autofac DI setup
}
```

**Required Migration**:
```csharp
// Program.cs
var builder = WebApplication.CreateBuilder(args);

// Register services
builder.Services.AddControllersWithViews();
builder.Services.AddRazorPages();
// Register dependencies (formerly in Autofac)

var app = builder.Build();

// Configure middleware pipeline
app.UseHttpsRedirection();
app.UseStaticFiles();
app.UseRouting();
app.UseAuthorization();

app.MapControllerRoute(
    name: "default",
    pattern: "{controller=Home}/{action=Index}/{id?}");

app.Run();
```

**Mitigation**:
- Create detailed mapping of Global.asax.cs configuration to Program.cs
- Test application initialization step-by-step
- Verify all startup dependencies are registered
- Test application shutdown behavior

**Contingency**: If startup fails, incrementally add configuration elements until failure point is identified.

---

#### 2. Dependency Injection Migration (🔴 High)

**Risk**: Autofac.Mvc5 is incompatible; replacing with ASP.NET Core DI may reveal different service lifetime behaviors or missing registrations.

**Description**: Current application uses Autofac for dependency injection. Must migrate to ASP.NET Core's built-in DI container.

**Migration Complexity**:
- Identify all Autofac module registrations
- Map Autofac lifetime scopes to ASP.NET Core service lifetimes:
  - `InstancePerDependency` → `AddTransient`
  - `InstancePerLifetimeScope` → `AddScoped`
  - `SingleInstance` → `AddSingleton`
- Autofac property injection not supported in built-in DI (must use constructor injection)
- Module-based registration replaced by extension methods

**Mitigation**:
- Audit all Autofac registrations before migration
- Document lifetime scope mappings
- Test service resolution for each registered type
- Watch for service lifetime issues (unintended singletons, etc.)

**Contingency**: If built-in DI is insufficient, can continue using Autofac core package (8.3.0) with ASP.NET Core integration via `Autofac.Extensions.DependencyInjection` package.

---

#### 3. System.Web.Mvc → Microsoft.AspNetCore.Mvc (🔴 High)

**Risk**: 67 binary incompatible APIs across controllers and views.

**Description**: All controller base classes, action result types, helper methods, and view patterns use incompatible System.Web.Mvc types.

**Affected Areas**:
- Controller base class (System.Web.Mvc.Controller → Microsoft.AspNetCore.Mvc.Controller)
- ActionResult types (ViewResult, JsonResult, etc.)
- URL helper methods
- ViewBag/ViewData patterns (mostly compatible but may have subtle differences)
- Filter attributes (HandleErrorAttribute → ExceptionFilter middleware)
- Model binding

**Mitigation**:
- Systematic namespace replacement in all controller and view files
- Compile after each file to catch cascading errors early
- Test each controller action after migration
- Validate model binding for each action parameter

**Contingency**: If migration complexity is overwhelming, consider System.Web.Adapters package as temporary bridge (not recommended for new .NET Core applications).

---

#### 4. Entity Framework 6 on .NET Core (🟡 Medium)

**Risk**: EF6 is supported on .NET Core but has subtle behavioral differences from .NET Framework version.

**Description**: EntityFramework 6.5.1 package is marked compatible, but EF6 on .NET Core:
- Uses different transaction behavior
- Has different connection string handling
- May perform differently under async operations

**Mitigation**:
- Test all database operations after migration
- Verify connection string format in appsettings.json
- Test transaction behavior explicitly
- Run existing unit/integration tests against data layer

**Contingency**: If EF6 issues are discovered, migration to EF Core 10 may be necessary (significant additional effort).

---

### Security Vulnerabilities

**None identified** in the assessment. All packages are either up-to-date or have recommended upgrades to current versions.

**Post-Migration Security Considerations**:
- Review ASP.NET Core security defaults (HTTPS redirection, HSTS, etc.)
- Validate authentication/authorization if present
- Check for CSRF protection (built-in by default in ASP.NET Core)
- Review cookie security settings
- Scan upgraded packages for newly disclosed vulnerabilities

---

### Contingency Plans

#### Scenario: Build Fails After Package Updates

**Symptoms**: Compilation errors, package conflicts, missing type references

**Actions**:
1. Review build output for specific error messages
2. Check for package version conflicts: `dotnet list package --include-transitive`
3. Verify all framework-included packages were removed
4. Check for packages that need .NET Core-specific versions
5. Review Breaking Changes Catalog for specific APIs causing errors

**Fallback**: Temporarily add System.Web.Adapters package to bridge compatibility gaps while resolving issues incrementally.

---

#### Scenario: Application Fails to Start

**Symptoms**: Runtime exception during startup, application exits immediately

**Actions**:
1. Check Program.cs configuration for syntax errors
2. Verify all required services are registered (AddControllersWithViews, etc.)
3. Check for missing dependencies in DI container
4. Review startup logs for specific error messages
5. Validate appsettings.json format and required configuration values

**Fallback**: Simplify Program.cs to minimal configuration, then incrementally add features until failure point identified.

---

#### Scenario: Runtime Errors After Startup

**Symptoms**: Application starts but crashes on specific routes or actions

**Actions**:
1. Review exception stack traces for incompatible API usage
2. Check controller constructors for dependency resolution failures
3. Validate routing configuration matches expected patterns
4. Test database connectivity and query execution
5. Review middleware pipeline order (incorrect order causes issues)

**Fallback**: Isolate failing functionality and address incrementally; ensure core application functions before addressing edge cases.

---

#### Scenario: Performance Degradation

**Symptoms**: Application is slower on .NET 10 than .NET Framework

**Actions**:
1. Profile application to identify bottlenecks
2. Review DI service lifetimes (incorrect lifetime can cause performance issues)
3. Check for synchronous I/O blocking async pipelines
4. Validate database query performance (EF6 differences)
5. Review middleware pipeline for inefficient ordering

**Fallback**: Use performance profiling tools to identify specific regressions; consider EF Core migration if EF6 is bottleneck.

---

### Rollback Strategy

**Immediate Rollback** (if migration fails catastrophically):
```bash
git checkout feature/v1
```
This returns to the working .NET Framework 4.8 version instantly.

**Gradual Rollback** (if issues discovered after deployment):
1. Revert to `feature/v1` branch
2. Deploy .NET Framework version
3. Investigate issues in isolated environment
4. Fix issues on `upgrade-to-NET10` branch
5. Re-test before re-deployment

**Branching Protection**: Never merge `upgrade-to-NET10` to main branch until full validation complete.

---

## Complexity & Effort Assessment

### Overall Project Complexity

| Project | Complexity | Dependencies | Risk | Justification |
| :--- | :---: | :---: | :---: | :--- |
| **eShopLite.StoreFx.csproj** | 🔴 **Critical** | 0 projects, 24 packages | 🔴 **High** | Framework paradigm shift; non-SDK project; 67 incompatible APIs; architectural transformation required |

### Complexity Breakdown by Area

| Area | Complexity | Rationale |
| :--- | :---: | :--- |
| **Project File Conversion** | 🟡 Medium | Non-SDK to SDK-style transformation; must preserve functionality while modernizing format |
| **Framework Target Update** | 🔴 High | net48 → net10.0 is paradigm shift, not version update; fundamentally different runtime and framework |
| **Package Ecosystem** | 🟡 Medium | 24 packages; 2 incompatible (must replace); 8 framework-included (remove); 3 upgrades |
| **Application Startup** | 🔴 Critical | Global.asax pattern completely replaced; requires understanding ASP.NET Core startup model |
| **Dependency Injection** | 🔴 High | Autofac.Mvc5 → ASP.NET Core DI; must map registrations, lifetimes, and patterns |
| **Routing System** | 🟡 Medium | RouteCollection → ASP.NET Core routing; different registration patterns but straightforward mapping |
| **Controllers & Actions** | 🔴 High | 67 incompatible APIs; every controller file requires namespace updates and potential pattern changes |
| **Views** | 🟡 Low-Medium | Razor syntax mostly compatible; may need helper method updates |
| **Bundling/Minification** | 🟡 Medium | System.Web.Optimization removed; must implement alternative or use raw references |
| **Entity Framework** | 🟡 Medium | EF6 on .NET Core mostly compatible but requires testing; potential migration to EF Core if issues arise |
| **Configuration** | 🟡 Medium | web.config → appsettings.json; different patterns for accessing configuration |
| **Static Files** | 🟢 Low | Mostly compatible; may need middleware configuration adjustment |
| **Testing** | 🟡 Medium | Application must be tested comprehensively; no automated unit tests identified in assessment |

### Phase Complexity Assessment

**Phase 1: Atomic Upgrade**

**Complexity: 🔴 Critical**

This phase encompasses the entire migration and includes all critical complexity areas simultaneously:

- Project structure transformation
- Framework paradigm shift
- Major architectural changes (startup, DI, routing)
- Extensive API compatibility fixes (67 incompatibilities)
- Package ecosystem restructuring

**Critical Complexity Factors**:
1. **Interdependencies**: Changes cannot be tested in isolation—all must work together
2. **No Partial Success State**: Either the entire migration succeeds or it fails
3. **Learning Curve**: Team must understand ASP.NET Core patterns comprehensively
4. **Debugging Difficulty**: Issues may manifest far from their root cause due to interconnected systems

**Phase 2: Validation & Testing**

**Complexity: 🟡 Medium**

While testing is straightforward conceptually, the complexity lies in:
- Comprehensive test coverage without existing automated tests
- Identifying subtle behavioral differences between frameworks
- Validating all edge cases and error handling paths
- Performance comparison and tuning

### Resource Requirements

**Skill Levels Required:**

| Skill | Level | Justification |
| :--- | :---: | :--- |
| **.NET Framework Knowledge** | Expert | Must understand current architecture to migrate it correctly |
| **ASP.NET Core Knowledge** | Expert | Must understand target architecture and patterns deeply |
| **ASP.NET Core Migration Experience** | Advanced | Familiarity with common migration patterns and pitfalls highly beneficial |
| **Entity Framework** | Intermediate-Advanced | Must understand EF6 and .NET Core compatibility considerations |
| **Dependency Injection** | Advanced | Must understand both Autofac and ASP.NET Core DI patterns |
| **Web Development** | Intermediate | HTML, JavaScript, CSS for validating front-end functionality |
| **Debugging & Troubleshooting** | Advanced | Complex issues will arise requiring systematic investigation |

**Team Composition:**

**Recommended**: 
- **1 Senior .NET Developer** with ASP.NET Core migration experience (lead)
- **1 .NET Developer** familiar with the existing application (support)

**Parallel Capacity**: Not applicable—single project with tightly coupled changes.

**Estimated Effort Distribution:**

*Note: These are relative complexity indicators, not time estimates. Actual duration depends on team experience, tooling, and unforeseen issues.*

| Activity | Relative Complexity | Notes |
| :--- | :---: | :--- |
| **Project File & Package Updates** | 🟡 Medium | Mostly mechanical but requires careful validation |
| **Application Startup Migration** | 🔴 High | Requires deep understanding of both frameworks |
| **Dependency Injection Migration** | 🔴 High | Must audit and map all registrations carefully |
| **Controller & API Updates** | 🔴 High | 67 incompatibilities across 8 files; systematic but time-consuming |
| **Routing Configuration** | 🟡 Medium | Straightforward mapping but must be precise |
| **Bundling/Minification** | 🟡 Medium | Decision on approach required; implementation depends on choice |
| **Configuration Migration** | 🟡 Medium | Mostly mechanical; validate all settings transferred correctly |
| **Build & Compilation Fixes** | 🔴 High | Iterative process; some issues only appear after others resolved |
| **Functionality Testing** | 🔴 High | Comprehensive manual testing required; no automated test suite identified |
| **Performance Validation** | 🟡 Medium | Comparative testing; profiling if issues found |
| **Documentation** | 🟡 Low | Document changes, new patterns, deployment differences |

### Complexity Factors Summary

**Increasing Complexity:**
- ✅ Framework paradigm shift (not a version update)
- ✅ No incremental migration path
- ✅ Architectural patterns completely replaced
- ✅ High API incompatibility count (67 issues)
- ✅ No automated test coverage identified
- ✅ Multiple critical subsystems affected simultaneously

**Decreasing Complexity:**
- ✅ Single project (no multi-project coordination)
- ✅ Zero project dependencies
- ✅ Comprehensive assessment completed
- ✅ Most packages are compatible (79%)
- ✅ Clear documentation of all breaking changes
- ✅ Well-understood migration patterns (ASP.NET Framework → Core is common)

**Net Assessment**: Despite being a single project, the **critical complexity** rating is justified by the comprehensive architectural transformation required.

---

## Source Control Strategy

This section defines the branching, committing, and merging strategy for the .NET 10 upgrade.

---

### Branching Strategy

#### Branch Structure

```
main (production)
  ├── feature/v1 (source branch - .NET Framework 4.8)
  └── upgrade-to-NET10 (upgrade branch - .NET 10 migration)
```

**Branch Purposes**:

- **`main`**: Production-ready code; currently .NET Framework 4.8
- **`feature/v1`**: Source branch; stable .NET Framework 4.8 baseline; ***DO NOT MODIFY*** during upgrade
- **`upgrade-to-NET10`**: Isolated upgrade branch; all migration work happens here

---

#### Branch Protection

**Critical Rules**:

1. **Never commit directly to `main`** - All changes via pull requests
2. **Never modify `feature/v1` during upgrade** - Preserves rollback point
3. **All upgrade work on `upgrade-to-NET10`** - Complete isolation until validated

**Rationale**: Maintaining `feature/v1` untouched ensures immediate rollback capability if migration fails.

---

### Commit Strategy

#### All-At-Once Strategy: Single Commit Approach (Recommended)

Given the atomic nature of the migration (all changes interdependent), a **single comprehensive commit** is recommended:

**Single Commit Structure**:

```bash
git add -A
git commit -m "Migrate eShopLite.StoreFx from .NET Framework 4.8 to .NET 10

- Convert project to SDK-style format
- Update TargetFramework to net10.0
- Remove incompatible packages (Autofac.Mvc5, Microsoft.AspNet.Web.Optimization)
- Remove framework-included packages (9 packages)
- Update package versions (Microsoft.Bcl.AsyncInterfaces, Newtonsoft.Json, System.Diagnostics.DiagnosticSource)
- Replace deprecated Antlr 3.5.0.2 with Antlr4 4.6.6
- Create Program.cs with ASP.NET Core startup configuration
- Migrate application startup from Global.asax.cs to Program.cs
- Migrate routing from RouteConfig to Program.cs
- Migrate DI from Autofac.Mvc5 to ASP.NET Core built-in DI
- Replace System.Web.Optimization bundling with raw HTML references
- Update all controllers to use Microsoft.AspNetCore.Mvc (67 API changes)
- Migrate configuration from web.config to appsettings.json
- Remove Global.asax and related App_Start files
- Update views to use ASP.NET Core patterns
- Resolve all compilation errors
- Application builds and runs successfully on .NET 10

Resolves: #<issue-number> (if applicable)
"
```

**Advantages of Single Commit**:
- ✅ Matches all-at-once strategy philosophy
- ✅ Atomic: can be reverted cleanly in one operation
- ✅ Clear milestone: "before migration" vs. "after migration"
- ✅ Simplifies history: no intermediate broken states
- ✅ Easy to cherry-pick or revert as unit

**When Single Commit is Appropriate**:
- Migration is atomic (no meaningful intermediate states)
- All changes are interdependent
- Project doesn't build until all changes complete
- Single developer or small team working in coordination

---

#### Alternative: Multi-Commit Approach

If you prefer incremental commits for easier review or to track progress, use logical commit boundaries:

**Commit 1: Project Structure**
```bash
git add src/eShopLite.StoreFx/eShopLite.StoreFx.csproj
git add src/eShopLite.StoreFx/Program.cs
git commit -m "Convert project to SDK-style and add Program.cs

- Convert eShopLite.StoreFx.csproj to SDK-style format
- Update TargetFramework to net10.0
- Create Program.cs with ASP.NET Core startup configuration
- Update package references (remove incompatible, update versions)
"
```

**Commit 2: Remove Obsolete Files**
```bash
git rm src/eShopLite.StoreFx/Global.asax
git rm src/eShopLite.StoreFx/Global.asax.cs
git rm src/eShopLite.StoreFx/App_Start/BundleConfig.cs
git rm src/eShopLite.StoreFx/App_Start/RouteConfig.cs
git rm src/eShopLite.StoreFx/App_Start/FilterConfig.cs
git rm src/eShopLite.StoreFx/packages.config
git commit -m "Remove .NET Framework-specific files

- Remove Global.asax and Global.asax.cs (replaced by Program.cs)
- Remove App_Start configuration files (logic moved to Program.cs)
- Remove packages.config (packages now in project file)
"
```

**Commit 3: Configuration Migration**
```bash
git add src/eShopLite.StoreFx/appsettings.json
git add src/eShopLite.StoreFx/appsettings.Development.json
git commit -m "Migrate configuration to appsettings.json

- Create appsettings.json with connection strings and app settings
- Create appsettings.Development.json for development-specific settings
- Update code to use IConfiguration injection
"
```

**Commit 4: Controller Updates**
```bash
git add src/eShopLite.StoreFx/Controllers/
git commit -m "Update controllers to ASP.NET Core MVC

- Replace System.Web.Mvc with Microsoft.AspNetCore.Mvc in all controllers
- Update ActionResult return types to IActionResult
- Update all controller actions (67 API compatibility changes)
- Resolve namespace conflicts
"
```

**Commit 5: View Updates**
```bash
git add src/eShopLite.StoreFx/Views/
git commit -m "Update views for ASP.NET Core

- Replace @Scripts.Render() and @Styles.Render() with raw HTML references
- Update namespaces in views
- Update _Layout.cshtml for ASP.NET Core static files
- Move client libraries to wwwroot folder
"
```

**Commit 6: Static Files Migration**
```bash
git add src/eShopLite.StoreFx/wwwroot/
git commit -m "Migrate static files to wwwroot

- Create wwwroot folder
- Move CSS files from Content/ to wwwroot/css/
- Move JavaScript files from Scripts/ to wwwroot/lib/
- Move images to wwwroot/images/
"
```

**Commit 7: Final Build Fixes**
```bash
git add -A
git commit -m "Resolve remaining compilation errors and finalize migration

- Fix remaining API compatibility issues
- Resolve namespace conflicts
- Address breaking changes
- Application builds successfully with 0 errors
"
```

**Disadvantages of Multi-Commit**:
- ⚠️ Intermediate commits may not build (broken states in history)
- ⚠️ More complex to revert (must revert multiple commits)
- ⚠️ Cherry-picking difficult (commits interdependent)
- ⚠️ More overhead (writing commit messages for each step)

**When Multi-Commit is Appropriate**:
- Multiple developers collaborating with review checkpoints
- Organization requires granular commit history for auditing
- Very large migration requiring progress tracking

---

### Commit Message Format

**Standard Format**:

```
<Short summary> (50 characters or less)

<Detailed description of changes>
- Bullet point 1
- Bullet point 2
- Bullet point 3

<Additional context>
- Why changes were made
- Any breaking changes
- Related issues or tickets

Resolves: #<issue-number>
Refs: #<related-issue>
```

**Example**:
```
Migrate eShopLite.StoreFx to .NET 10

Complete migration from .NET Framework 4.8 to .NET 10 including:
- SDK-style project conversion
- ASP.NET Core MVC migration
- Package ecosystem updates
- Application startup refactoring
- Configuration migration

Breaking changes addressed:
- System.Web.Mvc → Microsoft.AspNetCore.Mvc (67 instances)
- Global.asax → Program.cs startup pattern
- RouteCollection → ASP.NET Core routing
- Autofac.Mvc5 → Built-in dependency injection

Application builds and runs successfully on .NET 10.

Resolves: #123
```

---

### Review & Merge Process

#### Pull Request Creation

Once migration is complete and validated:

1. **Push branch to remote**:
   ```bash
   git push origin upgrade-to-NET10
   ```

2. **Create Pull Request**:
   - Source: `upgrade-to-NET10`
   - Target: `main` (or staging branch if using)
   - Title: "Migrate eShopLite.StoreFx from .NET Framework 4.8 to .NET 10"

3. **PR Description Template**:

```markdown
## Migration Overview

This PR migrates the eShopLite.StoreFx project from .NET Framework 4.8 to .NET 10.

## Changes Summary

### Project Structure
- ✅ Converted to SDK-style project format
- ✅ Updated TargetFramework to net10.0
- ✅ Removed Global.asax and App_Start files
- ✅ Created Program.cs with ASP.NET Core startup

### Package Updates
- ✅ Removed 3 incompatible packages
- ✅ Removed 9 framework-included packages
- ✅ Updated 3 packages to latest versions
- ✅ Replaced deprecated Antlr with Antlr4

### Code Changes
- ✅ Updated 67 API calls to ASP.NET Core equivalents
- ✅ Migrated routing to ASP.NET Core pattern
- ✅ Migrated DI from Autofac.Mvc5 to built-in services
- ✅ Replaced bundling/minification with raw HTML references
- ✅ Updated views for ASP.NET Core

### Configuration
- ✅ Migrated from web.config to appsettings.json
- ✅ Updated configuration access to use IConfiguration

## Testing Completed

- ✅ Build succeeds with 0 errors
- ✅ Application starts successfully
- ✅ All routes functional
- ✅ Static files load correctly
- ✅ Database connectivity works
- ✅ Core functionality validated
- ✅ No regression issues identified

## Performance

- Page load times: ✅ Similar to .NET Framework version
- Database queries: ✅ Performance maintained
- Memory usage: ✅ Stable

## Deployment Notes

**Requirements**:
- .NET 10 runtime must be installed on target servers
- Update deployment scripts to use .NET 10
- Update CI/CD pipelines for .NET 10

**Configuration**:
- Review appsettings.json for environment-specific settings
- Update connection strings if needed

## Rollback Plan

If issues arise post-deployment:
1. Revert to `feature/v1` branch
2. Deploy .NET Framework 4.8 version
3. Investigate issues in isolated environment

## Checklist

- [ ] Code reviewed by at least one other developer
- [ ] All tests pass
- [ ] No security vulnerabilities in packages
- [ ] Documentation updated
- [ ] Deployment plan validated
- [ ] Stakeholders notified

## Related Issues

Resolves: #<issue-number>
```

---

#### Code Review Checklist

**Reviewers should verify**:

**Project Structure**:
- [ ] Project file is valid SDK-style format
- [ ] TargetFramework is net10.0
- [ ] No incompatible packages remain
- [ ] All framework-included packages removed

**Code Quality**:
- [ ] No System.Web.* references remain
- [ ] All controllers use Microsoft.AspNetCore.Mvc
- [ ] Dependency injection configured correctly
- [ ] Routing configured correctly
- [ ] Error handling implemented

**Configuration**:
- [ ] appsettings.json contains all required settings
- [ ] Connection strings present and correct format
- [ ] No sensitive data in appsettings.json (use user secrets or env vars)

**Testing**:
- [ ] Build succeeds
- [ ] Application starts
- [ ] Core functionality validated
- [ ] No obvious bugs or regressions

**Documentation**:
- [ ] README updated (if needed)
- [ ] Deployment instructions updated
- [ ] Breaking changes documented

---

#### Merge Strategy

**Option 1: Squash Merge** (Recommended for Multi-Commit)

If using multi-commit approach, squash all commits into one on merge:

```bash
git checkout main
git merge --squash upgrade-to-NET10
git commit -m "Migrate eShopLite.StoreFx from .NET Framework 4.8 to .NET 10"
git push origin main
```

**Advantages**:
- Clean main branch history
- Single revert point if issues arise
- Easier to understand history

---

**Option 2: Merge Commit** (Preserves History)

If using single commit or wanting to preserve individual commits:

```bash
git checkout main
git merge --no-ff upgrade-to-NET10 -m "Merge upgrade-to-NET10: Migrate to .NET 10"
git push origin main
```

**Advantages**:
- Preserves complete commit history
- Shows who worked on what
- Can cherry-pick individual commits if needed

---

**Option 3: Rebase** (Linear History)

For very clean linear history:

```bash
git checkout upgrade-to-NET10
git rebase main
git checkout main
git merge --ff-only upgrade-to-NET10
git push origin main
```

**Advantages**:
- Linear history
- No merge commits
- Clean git log

**Disadvantages**:
- Rewrites history
- Can be confusing for collaborators

---

### Post-Merge Actions

**After merging to main**:

1. **Tag the release**:
   ```bash
   git tag -a v2.0.0-net10 -m "Version 2.0.0 - Migrated to .NET 10"
   git push origin v2.0.0-net10
   ```

2. **Update documentation**:
   - Update README with .NET 10 requirements
   - Update deployment documentation
   - Update architecture diagrams (if needed)

3. **Notify team**:
   - Announce migration complete
   - Share deployment notes
   - Schedule deployment to staging/production

4. **Archive old branch** (optional):
   ```bash
   git branch -d upgrade-to-NET10  # Delete local branch
   git push origin --delete upgrade-to-NET10  # Delete remote branch (optional)
   ```

   Or keep as reference:
   ```bash
   git tag -a archive/upgrade-to-NET10 -m "Archive of upgrade branch"
   git push origin archive/upgrade-to-NET10
   ```

5. **Clean up**:
   - Archive or delete old .NET Framework deployment artifacts
   - Update CI/CD pipelines
   - Update monitoring/logging configurations

---

### Branch Lifecycle Summary

```
Day 1: 
  feature/v1 (baseline) → upgrade-to-NET10 (create branch)

Day 1-N: 
  upgrade-to-NET10 (all migration work)

Day N: 
  upgrade-to-NET10 → main (PR + merge after validation)

Day N+1: 
  main (production deployment)
  feature/v1 (keep as historical reference or delete)
  upgrade-to-NET10 (archive or delete)
```

---

### Git Commands Reference

**Branch Management**:
```bash
# Create and switch to upgrade branch (already done)
git checkout -b upgrade-to-NET10

# View all branches
git branch -a

# Switch between branches
git checkout feature/v1
git checkout upgrade-to-NET10
git checkout main

# Delete branch (local)
git branch -d upgrade-to-NET10

# Delete branch (remote)
git push origin --delete upgrade-to-NET10
```

**Commit Management**:
```bash
# Stage all changes
git add -A

# Commit with message
git commit -m "Commit message"

# Amend last commit (if needed)
git commit --amend -m "Updated message"

# View commit history
git log --oneline
git log --graph --oneline --all
```

**Merge Management**:
```bash
# Merge upgrade branch to main
git checkout main
git merge upgrade-to-NET10

# Squash merge
git merge --squash upgrade-to-NET10

# Abort merge (if conflicts)
git merge --abort
```

**Rollback**:
```bash
# Rollback to feature/v1 (if needed)
git checkout feature/v1

# Create hotfix branch from feature/v1
git checkout -b hotfix/rollback-NET10

# Reset main to before merge (dangerous!)
git reset --hard <commit-before-merge>
```

---

### Recommended Approach for This Migration

**Given**:
- Single project
- All-at-once migration strategy
- All changes interdependent
- No meaningful intermediate states

**Recommendation**: **Single commit approach**

1. Complete all migration work
2. Test thoroughly
3. Create single comprehensive commit
4. Push to remote
5. Create pull request
6. Code review
7. Merge to main (squash or regular merge)
8. Tag release
9. Deploy

This approach aligns with the all-at-once strategy and provides clean, atomic history.

---

## Success Criteria

This section defines the clear, measurable criteria that determine when the .NET Framework 4.8 to .NET 10 migration is considered **complete and successful**.

---

### Technical Criteria

#### 1. Project Structure ✅

- [x] Project file converted to SDK-style format
- [x] `<Project Sdk="Microsoft.NET.Sdk.Web">` attribute present
- [x] `TargetFramework` element set to `net10.0`
- [x] No explicit file includes (SDK-style auto-includes in use)
- [x] Simplified project structure (no Import statements for standard targets)

**Validation**: Open project file; verify format; check properties in Visual Studio.

---

#### 2. Package Ecosystem ✅

- [x] All incompatible packages removed:
  - Autofac.Mvc5
  - Microsoft.AspNet.Web.Optimization
  - Antlr 3.5.0.2
- [x] All framework-included packages removed (9 packages)
- [x] All required packages updated to correct versions:
  - Microsoft.Bcl.AsyncInterfaces → 10.0.5
  - Newtonsoft.Json → 13.0.4
  - System.Diagnostics.DiagnosticSource → 10.0.5
- [x] Antlr4 4.6.6 added (replacement for deprecated Antlr)
- [x] All remaining packages compatible with .NET 10
- [x] `packages.config` file removed

**Validation**: 
```bash
dotnet list package
dotnet list package --vulnerable
```
Expected: All packages show correct versions; no vulnerable packages.

---

#### 3. Build Success ✅

- [x] `dotnet clean` executes without errors
- [x] `dotnet restore` completes successfully
  - No package conflicts
  - No missing package errors
  - All packages restored
- [x] `dotnet build` succeeds with **0 errors**
- [x] `dotnet build` produces **0 warnings** (or only documented expected warnings)
- [x] No obsolete API usage warnings
- [x] Output assemblies generated in `bin/Release/net10.0/` or `bin/Debug/net10.0/`

**Validation**:
```bash
dotnet clean
dotnet restore
dotnet build --configuration Release
```
Expected output: `Build succeeded. 0 Warning(s). 0 Error(s).`

---

#### 4. Code Migration ✅

- [x] No `System.Web.*` namespace references remain
- [x] All controllers inherit from `Microsoft.AspNetCore.Mvc.Controller`
- [x] All controller actions return `IActionResult` or specific result types
- [x] All 67 API incompatibilities resolved
- [x] `Program.cs` created with ASP.NET Core startup configuration
- [x] `Global.asax` and `Global.asax.cs` removed or excluded from compilation
- [x] `App_Start` folder files removed or logic migrated:
  - RouteConfig logic → Program.cs
  - FilterConfig logic → Program.cs or middleware
  - BundleConfig logic → Removed or replaced
- [x] Views updated (namespace references, helper methods, etc.)
- [x] Dependency injection migrated from Autofac.Mvc5 to built-in DI

**Validation**: Code search for `System.Web`, `Global.asax`, `RouteCollection`, etc.; verify no matches.

---

#### 5. Configuration ✅

- [x] `appsettings.json` created with all required settings
- [x] `appsettings.Development.json` created for development-specific settings
- [x] All connection strings migrated from web.config
- [x] All app settings migrated from web.config
- [x] Code updated to use `IConfiguration` injection
- [x] No `ConfigurationManager.AppSettings` or `ConfigurationManager.ConnectionStrings` references remain

**Validation**: 
- Open appsettings.json; verify all settings present
- Search code for `ConfigurationManager`; verify no matches
- Run application; verify configuration loads correctly

---

#### 6. Application Startup ✅

- [x] Application starts without exceptions
- [x] `dotnet run` outputs listening URL
- [x] No errors in startup logs
- [x] All services registered successfully (no DI errors)
- [x] Middleware pipeline configured correctly
- [x] Application remains running (doesn't exit immediately)
- [x] Graceful shutdown works (Ctrl+C)

**Validation**:
```bash
dotnet run
```
Expected: Application starts, displays "Now listening on: http://localhost:XXXX", remains running.

---

#### 7. Routing ✅

- [x] All routes configured in Program.cs
- [x] Default route works (Home/Index)
- [x] All controller/action combinations accessible
- [x] Optional parameters work (`{id?}`)
- [x] Invalid routes return 404 or error page (not crash)
- [x] All area routes work (if using areas)

**Validation**: Navigate to all known routes; verify pages load; test 404 handling.

---

#### 8. Static Files ✅

- [x] `wwwroot` folder exists
- [x] Static files moved to `wwwroot` (CSS, JavaScript, images)
- [x] `app.UseStaticFiles()` configured in middleware pipeline
- [x] All CSS files load (status 200)
- [x] All JavaScript files load (status 200)
- [x] All images load (status 200)
- [x] No 404 errors for static files
- [x] Page styling applies correctly

**Validation**: 
- Open browser to application
- Open Developer Tools (F12) → Network tab
- Reload page
- Verify all static files load with 200 status

---

#### 9. Controllers & Views ✅

- [x] All controller actions execute without errors
- [x] All views render without errors
- [x] ViewBag/ViewData values display correctly
- [x] Model binding works for form submissions
- [x] Form validation works (client and server side)
- [x] Redirects work correctly
- [x] No 500 errors during normal operation

**Validation**: Navigate to each controller action; submit forms; verify functionality.

---

#### 10. Database & Entity Framework ✅

- [x] Database connection succeeds
- [x] Connection string format correct for .NET Core
- [x] All queries execute successfully
- [x] Data displays correctly
- [x] CRUD operations function (if applicable)
- [x] Transactions work correctly (if used)
- [x] Async queries work (if used)
- [x] No N+1 query issues (validate with logging)
- [x] Database initialization works (if using migrations)

**Validation**: 
- Trigger database queries (view data pages)
- Perform CRUD operations
- Check application logs for query execution
- Verify no database errors

---

#### 11. Error Handling ✅

- [x] Exception middleware configured (`app.UseExceptionHandler()`)
- [x] Developer exception page enabled in development
- [x] Generic error page shown in production
- [x] Error page displays correctly (not yellow screen of death)
- [x] 404 errors handled gracefully
- [x] Application doesn't crash on exceptions
- [x] Exceptions logged correctly

**Validation**: 
- Trigger exception in controller
- Navigate to invalid route
- Verify error pages display correctly in both development and production modes

---

### Quality Criteria

#### 12. Code Quality ✅

- [x] Code follows .NET Core patterns and conventions
- [x] No obsolete patterns or anti-patterns
- [x] Dependency injection used correctly
- [x] Async/await patterns used appropriately
- [x] No code smells introduced during migration
- [x] Code is readable and maintainable

**Validation**: Code review by team lead or senior developer.

---

#### 13. Security ✅

- [x] No security vulnerabilities in packages
  - `dotnet list package --vulnerable` returns no issues
- [x] No deprecated packages with known vulnerabilities
- [x] HTTPS redirection enabled (`app.UseHttpsRedirection()`)
- [x] HSTS enabled in production (`app.UseHsts()`)
- [x] Authentication/authorization working (if applicable)
- [x] CSRF protection enabled (built-in by default in ASP.NET Core)
- [x] Secure cookie settings (if applicable)
- [x] No sensitive data in appsettings.json (use user secrets or environment variables)

**Validation**: 
```bash
dotnet list package --vulnerable
```
Review security-related middleware in Program.cs.

---

#### 14. Performance ✅

- [x] Application startup time acceptable
- [x] Page load times similar to or better than .NET Framework version
- [x] Database query performance maintained
- [x] Memory usage stable (no leaks)
- [x] CPU usage acceptable under expected load
- [x] No obvious performance regressions

**Validation**: 
- Measure page load times (browser Developer Tools)
- Compare to .NET Framework baseline
- Monitor memory usage over time
- Profile application if performance concerns

---

#### 15. Testing ✅

- [x] All smoke tests pass
- [x] All functional tests pass
- [x] All end-to-end scenarios pass
- [x] Regression testing complete (no regressions identified)
- [x] Performance testing complete (performance acceptable)
- [x] Manual testing complete (core functionality validated)

**Validation**: Execute complete testing checklist; verify all tests pass.

---

### Process Criteria

#### 16. All-At-Once Strategy Adherence ✅

- [x] All project changes made in single coordinated operation
- [x] Project file, packages, and code updated together
- [x] No intermediate half-migrated state
- [x] Application either fully on .NET Framework OR fully on .NET 10
- [x] All breaking changes addressed in single pass
- [x] Build succeeds after all changes complete

**Validation**: Review commit history; verify all changes in single commit or coordinated set.

---

#### 17. Source Control ✅

- [x] All work on `upgrade-to-NET10` branch
- [x] `feature/v1` branch untouched (rollback point preserved)
- [x] Commit(s) include clear, comprehensive messages
- [x] All changes committed (no uncommitted work)
- [x] Branch pushed to remote

**Validation**: 
```bash
git status  # Should show clean working directory
git log     # Review commit messages
```

---

#### 18. Documentation ✅

- [x] README updated (if .NET 10 requirements need documenting)
- [x] Deployment instructions updated
- [x] Architecture documentation updated (if significant changes)
- [x] Known issues documented
- [x] Migration notes documented
- [x] API changes documented (if public API)

**Validation**: Review documentation; verify accuracy and completeness.

---

#### 19. Code Review ✅

- [x] Pull request created
- [x] Code reviewed by at least one other developer
- [x] All review comments addressed
- [x] No unresolved review comments
- [x] Reviewers approve PR

**Validation**: PR approved and ready to merge.

---

### Deployment Criteria

#### 20. Deployment Readiness ✅

- [x] .NET 10 runtime/SDK installation instructions documented
- [x] Deployment scripts updated for .NET 10
- [x] CI/CD pipelines updated (if applicable)
- [x] Environment-specific configuration reviewed
- [x] Connection strings for production/staging validated
- [x] Deployment plan documented
- [x] Rollback plan documented
- [x] Stakeholders notified of deployment timeline

**Validation**: Review deployment checklist; verify all items addressed.

---

### Sign-Off Criteria

The migration is **officially complete** when:

✅ **ALL technical criteria met** (items 1-11)  
✅ **ALL quality criteria met** (items 12-15)  
✅ **ALL process criteria met** (items 16-19)  
✅ **Deployment readiness confirmed** (item 20)  
✅ **Stakeholder approval obtained**  
✅ **No critical or high-priority bugs remain**  
✅ **Team confident in migration success**  

---

### Final Checklist (Summary)

**Before merging to `main`**:

- [ ] Project builds with 0 errors and 0 warnings
- [ ] All 67 API incompatibilities resolved
- [ ] Application starts and runs successfully
- [ ] All routes work correctly
- [ ] Static files load correctly
- [ ] Database connectivity works
- [ ] All controllers and views function correctly
- [ ] Error handling works correctly
- [ ] No security vulnerabilities remain
- [ ] Performance is acceptable
- [ ] All tests pass (smoke, functional, E2E, regression)
- [ ] Code reviewed and approved
- [ ] Documentation updated
- [ ] Deployment plan validated
- [ ] Stakeholders approve

**When all checklist items are checked**, the migration is **complete and ready for production deployment**.

---

### Post-Deployment Success Criteria

**Within 24 hours of production deployment**:

- [ ] Application deployed successfully to production
- [ ] No deployment errors or issues
- [ ] Application starts in production environment
- [ ] Core functionality validated in production
- [ ] No critical bugs reported
- [ ] Performance acceptable in production
- [ ] Monitoring/logging working correctly
- [ ] No rollback required

**Within 1 week of production deployment**:

- [ ] No major bugs reported
- [ ] User feedback positive or neutral
- [ ] Performance stable over time
- [ ] No memory leaks or resource issues
- [ ] Team confident migration successful

**When post-deployment criteria met**, the migration is **officially successful** and the `upgrade-to-NET10` branch can be archived or deleted.

---

### Success Declaration

**Final sign-off statement**:

> "The migration of eShopLite.StoreFx from .NET Framework 4.8 to .NET 10 is complete and successful. All technical, quality, and process criteria have been met. The application builds, runs, and functions correctly on .NET 10 with no regressions. The migration is approved for production deployment."

**Signed by**: [Project Lead / Tech Lead]  
**Date**: [Date]

---

This completes the Success Criteria section of the migration plan.
