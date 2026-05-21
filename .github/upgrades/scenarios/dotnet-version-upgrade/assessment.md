# Projects and dependencies analysis

This document provides a comprehensive overview of the projects and their dependencies in the context of upgrading to .NETCoreApp,Version=v10.0.

## Table of Contents

- [Executive Summary](#executive-Summary)
  - [Highlevel Metrics](#highlevel-metrics)
  - [Projects Compatibility](#projects-compatibility)
  - [Package Compatibility](#package-compatibility)
  - [API Compatibility](#api-compatibility)
- [Aggregate NuGet packages details](#aggregate-nuget-packages-details)
- [Top API Migration Challenges](#top-api-migration-challenges)
  - [Technologies and Features](#technologies-and-features)
  - [Most Frequent API Issues](#most-frequent-api-issues)
- [Projects Relationship Graph](#projects-relationship-graph)
- [Project Details](#project-details)

  - [src\eShopLite.StoreFx\eShopLite.StoreFx.csproj](#srceshoplitestorefxeshoplitestorefxcsproj)


## Executive Summary

### Highlevel Metrics

| Metric | Count | Status |
| :--- | :---: | :--- |
| Total Projects | 1 | All require upgrade |
| Total NuGet Packages | 24 | 6 need upgrade |
| Total Code Files | 16 |  |
| Total Code Files with Incidents | 8 |  |
| Total Lines of Code | 512 |  |
| Total Number of Issues | 97 |  |
| Estimated LOC to modify | 69+ | at least 13.5% of codebase |

### Projects Compatibility

| Project | Target Framework | Difficulty | Package Issues | API Issues | Est. LOC Impact | Description |
| :--- | :---: | :---: | :---: | :---: | :---: | :--- |
| [src\eShopLite.StoreFx\eShopLite.StoreFx.csproj](#srceshoplitestorefxeshoplitestorefxcsproj) | net48 | 🔴 High | 17 | 69 | 69+ | Wap, Sdk Style = False |

### Package Compatibility

| Status | Count | Percentage |
| :--- | :---: | :---: |
| ✅ Compatible | 18 | 75.0% |
| ⚠️ Incompatible | 2 | 8.3% |
| 🔄 Upgrade Recommended | 4 | 16.7% |
| ***Total NuGet Packages*** | ***24*** | ***100%*** |

### API Compatibility

| Category | Count | Impact |
| :--- | :---: | :--- |
| 🔴 Binary Incompatible | 67 | High - Require code changes |
| 🟡 Source Incompatible | 2 | Medium - Needs re-compilation and potential conflicting API error fixing |
| 🔵 Behavioral change | 0 | Low - Behavioral changes that may require testing at runtime |
| ✅ Compatible | 303 |  |
| ***Total APIs Analyzed*** | ***372*** |  |

## Aggregate NuGet packages details

| Package | Current Version | Suggested Version | Projects | Description |
| :--- | :---: | :---: | :--- | :--- |
| Antlr | 3.5.0.2 |  | [eShopLite.StoreFx.csproj](#srceshoplitestorefxeshoplitestorefxcsproj) | Needs to be replaced with Replace with new package Antlr4=4.6.6 |
| Autofac | 8.3.0 |  | [eShopLite.StoreFx.csproj](#srceshoplitestorefxeshoplitestorefxcsproj) | ✅Compatible |
| Autofac.Mvc5 | 6.1.0 |  | [eShopLite.StoreFx.csproj](#srceshoplitestorefxeshoplitestorefxcsproj) | ⚠️NuGet package is incompatible |
| bootstrap | 5.3.7 |  | [eShopLite.StoreFx.csproj](#srceshoplitestorefxeshoplitestorefxcsproj) | ✅Compatible |
| EntityFramework | 6.5.1 | 6.5.2 | [eShopLite.StoreFx.csproj](#srceshoplitestorefxeshoplitestorefxcsproj) | NuGet package upgrade is recommended |
| jQuery | 3.7.1 |  | [eShopLite.StoreFx.csproj](#srceshoplitestorefxeshoplitestorefxcsproj) | ✅Compatible |
| jQuery.Validation | 1.21.0 |  | [eShopLite.StoreFx.csproj](#srceshoplitestorefxeshoplitestorefxcsproj) | ✅Compatible |
| Microsoft.AspNet.Mvc | 5.3.0 |  | [eShopLite.StoreFx.csproj](#srceshoplitestorefxeshoplitestorefxcsproj) | NuGet package functionality is included with framework reference |
| Microsoft.AspNet.Razor | 3.3.0 |  | [eShopLite.StoreFx.csproj](#srceshoplitestorefxeshoplitestorefxcsproj) | NuGet package functionality is included with framework reference |
| Microsoft.AspNet.Web.Optimization | 1.1.3 |  | [eShopLite.StoreFx.csproj](#srceshoplitestorefxeshoplitestorefxcsproj) | ⚠️NuGet package is incompatible |
| Microsoft.AspNet.WebPages | 3.3.0 |  | [eShopLite.StoreFx.csproj](#srceshoplitestorefxeshoplitestorefxcsproj) | NuGet package functionality is included with framework reference |
| Microsoft.Bcl.AsyncInterfaces | 9.0.7 | 10.0.8 | [eShopLite.StoreFx.csproj](#srceshoplitestorefxeshoplitestorefxcsproj) | NuGet package upgrade is recommended |
| Microsoft.CodeDom.Providers.DotNetCompilerPlatform | 4.1.0 |  | [eShopLite.StoreFx.csproj](#srceshoplitestorefxeshoplitestorefxcsproj) | NuGet package functionality is included with framework reference |
| Microsoft.jQuery.Unobtrusive.Validation | 4.0.0 |  | [eShopLite.StoreFx.csproj](#srceshoplitestorefxeshoplitestorefxcsproj) | ✅Compatible |
| Microsoft.Web.Infrastructure | 2.0.0 |  | [eShopLite.StoreFx.csproj](#srceshoplitestorefxeshoplitestorefxcsproj) | NuGet package functionality is included with framework reference |
| Modernizr | 2.8.3 |  | [eShopLite.StoreFx.csproj](#srceshoplitestorefxeshoplitestorefxcsproj) | ✅Compatible |
| Newtonsoft.Json | 13.0.3 | 13.0.4 | [eShopLite.StoreFx.csproj](#srceshoplitestorefxeshoplitestorefxcsproj) | NuGet package upgrade is recommended |
| System.Buffers | 4.6.1 |  | [eShopLite.StoreFx.csproj](#srceshoplitestorefxeshoplitestorefxcsproj) | NuGet package functionality is included with framework reference |
| System.Diagnostics.DiagnosticSource | 9.0.7 | 10.0.8 | [eShopLite.StoreFx.csproj](#srceshoplitestorefxeshoplitestorefxcsproj) | NuGet package upgrade is recommended |
| System.Memory | 4.6.3 |  | [eShopLite.StoreFx.csproj](#srceshoplitestorefxeshoplitestorefxcsproj) | NuGet package functionality is included with framework reference |
| System.Numerics.Vectors | 4.6.1 |  | [eShopLite.StoreFx.csproj](#srceshoplitestorefxeshoplitestorefxcsproj) | NuGet package functionality is included with framework reference |
| System.Runtime.CompilerServices.Unsafe | 6.1.2 |  | [eShopLite.StoreFx.csproj](#srceshoplitestorefxeshoplitestorefxcsproj) | ✅Compatible |
| System.Threading.Tasks.Extensions | 4.6.3 |  | [eShopLite.StoreFx.csproj](#srceshoplitestorefxeshoplitestorefxcsproj) | NuGet package functionality is included with framework reference |
| WebGrease | 1.6.0 |  | [eShopLite.StoreFx.csproj](#srceshoplitestorefxeshoplitestorefxcsproj) | ✅Compatible |

## Top API Migration Challenges

### Technologies and Features

| Technology | Issues | Percentage | Migration Path |
| :--- | :---: | :---: | :--- |
| ASP.NET Framework (System.Web) | 69 | 100.0% | Legacy ASP.NET Framework APIs for web applications (System.Web.*) that don't exist in ASP.NET Core due to architectural differences. ASP.NET Core represents a complete redesign of the web framework. Migrate to ASP.NET Core equivalents or consider System.Web.Adapters package for compatibility. |

### Most Frequent API Issues

| API | Count | Percentage | Category |
| :--- | :---: | :---: | :--- |
| T:System.Web.Optimization.Bundle | 6 | 8.7% | Binary Incompatible |
| M:System.Web.Optimization.BundleCollection.Add(System.Web.Optimization.Bundle) | 5 | 7.2% | Binary Incompatible |
| M:System.Web.Optimization.Bundle.Include(System.String,System.Web.Optimization.IItemTransform[]) | 4 | 5.8% | Binary Incompatible |
| T:System.Web.Mvc.ActionResult | 3 | 4.3% | Binary Incompatible |
| T:System.Web.Mvc.ViewResult | 3 | 4.3% | Binary Incompatible |
| T:System.Web.Mvc.UrlParameter | 3 | 4.3% | Binary Incompatible |
| T:System.Web.Optimization.ScriptBundle | 3 | 4.3% | Binary Incompatible |
| M:System.Web.Optimization.ScriptBundle.#ctor(System.String) | 3 | 4.3% | Binary Incompatible |
| M:System.Web.Mvc.Controller.View(System.Object) | 2 | 2.9% | Binary Incompatible |
| P:System.Web.Mvc.ControllerBase.ViewBag | 2 | 2.9% | Binary Incompatible |
| M:System.Web.Mvc.Controller.#ctor | 2 | 2.9% | Binary Incompatible |
| T:System.Web.Routing.RouteCollection | 2 | 2.9% | Binary Incompatible |
| T:System.Web.Mvc.RouteCollectionExtensions | 2 | 2.9% | Binary Incompatible |
| T:System.Web.Mvc.GlobalFilterCollection | 2 | 2.9% | Binary Incompatible |
| T:System.Web.Optimization.BundleCollection | 2 | 2.9% | Binary Incompatible |
| M:System.Web.Mvc.Controller.View | 1 | 1.4% | Binary Incompatible |
| T:System.Web.Mvc.Controller | 1 | 1.4% | Binary Incompatible |
| F:System.Web.Mvc.UrlParameter.Optional | 1 | 1.4% | Binary Incompatible |
| T:System.Web.Routing.Route | 1 | 1.4% | Binary Incompatible |
| M:System.Web.Mvc.RouteCollectionExtensions.MapRoute(System.Web.Routing.RouteCollection,System.String,System.String,System.Object) | 1 | 1.4% | Binary Incompatible |
| M:System.Web.Mvc.RouteCollectionExtensions.IgnoreRoute(System.Web.Routing.RouteCollection,System.String) | 1 | 1.4% | Binary Incompatible |
| T:System.Web.Mvc.HandleErrorAttribute | 1 | 1.4% | Binary Incompatible |
| M:System.Web.Mvc.HandleErrorAttribute.#ctor | 1 | 1.4% | Binary Incompatible |
| M:System.Web.Mvc.GlobalFilterCollection.Add(System.Object) | 1 | 1.4% | Binary Incompatible |
| T:System.Web.Optimization.BundleTable | 1 | 1.4% | Binary Incompatible |
| P:System.Web.Optimization.BundleTable.Bundles | 1 | 1.4% | Binary Incompatible |
| T:System.Web.Routing.RouteTable | 1 | 1.4% | Binary Incompatible |
| P:System.Web.Routing.RouteTable.Routes | 1 | 1.4% | Binary Incompatible |
| T:System.Web.Mvc.GlobalFilters | 1 | 1.4% | Binary Incompatible |
| P:System.Web.Mvc.GlobalFilters.Filters | 1 | 1.4% | Binary Incompatible |
| T:System.Web.Mvc.AreaRegistration | 1 | 1.4% | Binary Incompatible |
| M:System.Web.Mvc.AreaRegistration.RegisterAllAreas | 1 | 1.4% | Binary Incompatible |
| T:System.Web.Mvc.DependencyResolver | 1 | 1.4% | Binary Incompatible |
| M:System.Web.Mvc.DependencyResolver.SetResolver(System.Web.Mvc.IDependencyResolver) | 1 | 1.4% | Binary Incompatible |
| M:System.Web.HttpApplication.#ctor | 1 | 1.4% | Source Incompatible |
| T:System.Web.HttpApplication | 1 | 1.4% | Source Incompatible |
| T:System.Web.Optimization.StyleBundle | 1 | 1.4% | Binary Incompatible |
| M:System.Web.Optimization.StyleBundle.#ctor(System.String) | 1 | 1.4% | Binary Incompatible |
| M:System.Web.Optimization.Bundle.Include(System.String[]) | 1 | 1.4% | Binary Incompatible |
| M:System.Web.Optimization.Bundle.#ctor(System.String) | 1 | 1.4% | Binary Incompatible |

## Projects Relationship Graph

Legend:
📦 SDK-style project
⚙️ Classic project

```mermaid
flowchart LR
    P1["<b>⚙️&nbsp;eShopLite.StoreFx.csproj</b><br/><small>net48</small>"]
    click P1 "#srceshoplitestorefxeshoplitestorefxcsproj"

```

## Project Details

<a id="srceshoplitestorefxeshoplitestorefxcsproj"></a>
### src\eShopLite.StoreFx\eShopLite.StoreFx.csproj

#### Project Info

- **Current Target Framework:** net48
- **Proposed Target Framework:** net10.0
- **SDK-style**: False
- **Project Kind:** Wap
- **Dependencies**: 0
- **Dependants**: 0
- **Number of Files**: 87
- **Number of Files with Incidents**: 8
- **Lines of Code**: 512
- **Estimated LOC to modify**: 69+ (at least 13.5% of the project)

#### Dependency Graph

Legend:
📦 SDK-style project
⚙️ Classic project

```mermaid
flowchart TB
    subgraph current["eShopLite.StoreFx.csproj"]
        MAIN["<b>⚙️&nbsp;eShopLite.StoreFx.csproj</b><br/><small>net48</small>"]
        click MAIN "#srceshoplitestorefxeshoplitestorefxcsproj"
    end

```

### API Compatibility

| Category | Count | Impact |
| :--- | :---: | :--- |
| 🔴 Binary Incompatible | 67 | High - Require code changes |
| 🟡 Source Incompatible | 2 | Medium - Needs re-compilation and potential conflicting API error fixing |
| 🔵 Behavioral change | 0 | Low - Behavioral changes that may require testing at runtime |
| ✅ Compatible | 303 |  |
| ***Total APIs Analyzed*** | ***372*** |  |

#### Project Technologies and Features

| Technology | Issues | Percentage | Migration Path |
| :--- | :---: | :---: | :--- |
| ASP.NET Framework (System.Web) | 69 | 100.0% | Legacy ASP.NET Framework APIs for web applications (System.Web.*) that don't exist in ASP.NET Core due to architectural differences. ASP.NET Core represents a complete redesign of the web framework. Migrate to ASP.NET Core equivalents or consider System.Web.Adapters package for compatibility. |

