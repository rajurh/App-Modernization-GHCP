# eShopLite.StoreFx .NET Framework 4.8 to .NET 10 Upgrade Tasks

## Overview

This document tracks the execution of Phase 1 of the eShopLite.StoreFx modernization: upgrading from .NET Framework 4.8 to .NET 10 with ASP.NET Core MVC. All components will be upgraded simultaneously in a single atomic operation, followed by testing and validation.

**Progress**: 4/4 tasks complete (100%) ![0%](https://progress-bar.xyz/100)

---

## Tasks

### [✓] TASK-001: Verify prerequisites *(Completed: 2026-03-31 09:05)*
**References**: Plan §Phase 1, Plan §Prerequisites

- [✓] (1) Verify .NET 10 SDK installed per Plan §Prerequisites
- [✓] (2) .NET 10 SDK version meets minimum requirements (**Verify**)
- [✓] (3) Check global.json file compatibility (if present in repository)
- [✓] (4) global.json compatible with .NET 10 or updated (**Verify**)

---

### [✓] TASK-002: Atomic framework and package upgrade with compilation fixes *(Completed: 2026-03-31 09:27)*
**References**: Plan §Phase 1 Atomic Upgrade, Plan §Project-by-Project Plans, Plan §Package Update Reference, Plan §Breaking Changes Catalog

- [✓] (1) Convert project file to SDK-style format per Plan §Step 2: Project File Conversion (update to `<Project Sdk="Microsoft.NET.Sdk.Web">`, change TargetFramework to net10.0)
- [✓] (2) Project file is valid SDK-style format targeting net10.0 (**Verify**)
- [✓] (3) Update package references per Plan §Package Update Reference (remove 3 incompatible packages: Autofac.Mvc5, Microsoft.AspNet.Web.Optimization, Antlr 3.5.0.2; remove 9 framework-included packages; update 3 packages to target versions; add Antlr4 4.6.6)
- [✓] (4) All package references updated correctly (**Verify**)
- [✓] (5) Create Program.cs with ASP.NET Core startup configuration per Plan §Step 4: Application Startup Migration
- [✓] (6) Program.cs created with required startup configuration (**Verify**)
- [✓] (7) Migrate application startup logic from Global.asax.cs to Program.cs per Plan §Step 4 (routing, DI, middleware pipeline)
- [✓] (8) Migrate dependency injection from Autofac.Mvc5 to ASP.NET Core built-in DI per Plan §Step 5: Dependency Injection Migration
- [✓] (9) Update routing configuration per Plan §Step 6: Routing Configuration Migration (move from RouteConfig.cs to Program.cs)
- [✓] (10) Replace bundling/minification per Plan §Step 8: Bundling and Minification Migration (use raw HTML references or modern approach)
- [✓] (11) Update all controllers to use Microsoft.AspNetCore.Mvc per Plan §Step 9: Controller and View Updates (replace System.Web.Mvc namespaces, update ActionResult to IActionResult)
- [✓] (12) Update views per Plan §Step 9 (replace @Scripts.Render() and @Styles.Render() with raw HTML references, update namespaces)
- [✓] (13) Migrate configuration from web.config to appsettings.json per Plan §Step 10: Configuration Migration
- [✓] (14) Configuration files created and settings migrated (**Verify**)
- [✓] (15) Remove obsolete files (Global.asax, Global.asax.cs, App_Start folder files, packages.config)
- [✓] (16) Obsolete files removed (**Verify**)
- [✓] (17) Restore all dependencies
- [✓] (18) All dependencies restored successfully (**Verify**)
- [✓] (19) Build solution and fix all compilation errors per Plan §Breaking Changes Catalog (focus areas: System.Web.Mvc → Microsoft.AspNetCore.Mvc API changes, bundling/minification replacement, routing updates, filter configuration, Entity Framework adjustments)
- [✓] (20) Solution builds with 0 errors (**Verify**)

---

### [✓] TASK-003: Run tests and validate upgrade *(Completed: 2026-03-31 09:29)*
**References**: Plan §Phase 2: Validation & Testing, Plan §Testing & Validation Strategy

- [✓] (1) Start application to verify startup succeeds per Plan §Checkpoint 2: Startup Validation
- [✓] (2) Application starts without exceptions (**Verify**)
- [✓] (3) Validate routing by testing all known routes per Plan §Checkpoint 4: Routing Validation (Home/Index, other controller actions)
- [✓] (4) All routes respond correctly (**Verify**)
- [✓] (5) Validate static files load per Plan §Checkpoint 3: Static Files Validation (CSS, JavaScript, images)
- [✓] (6) All static files load with status 200 (**Verify**)
- [✓] (7) Test database connectivity and queries per Plan §Checkpoint 6: Database Validation (trigger database queries, verify CRUD operations if applicable)
- [✓] (8) Database operations function correctly (**Verify**)
- [✓] (9) Execute comprehensive functionality testing per Plan §Level 2: Comprehensive Functionality Testing (UI rendering, forms, business logic, data access, error handling)
- [✓] (10) All core functionality validated successfully (**Verify**)

---

### [✓] TASK-004: Final commit *(Completed: 2026-03-31 09:38)*
**References**: Plan §Source Control Strategy

- [✓] (1) Commit all changes with message: "Migrate eShopLite.StoreFx from .NET Framework 4.8 to .NET 10 (Phase 1 complete)"

---







