# Upgrade Options — eShopLiteFx

Assessment: 1 ASP.NET MVC project on .NET Framework 4.8, 97 issues, System.Web dependencies, Autofac DI, EF6

## Strategy

### Upgrade Strategy
Single project detected — all-at-once is the only viable approach

| Value | Description |
|-------|-------------|
| **All-at-Once** (selected) | Upgrade all projects simultaneously in a single atomic pass |

## Project Structure

### Project Approach
ASP.NET Framework web application with System.Web requires migration to ASP.NET Core

| Value | Description |
|-------|-------------|
| **Side-by-side** (selected) | Create new ASP.NET Core project alongside existing Framework project for incremental migration |
| In-place rewrite | Replace Framework web project entirely in one pass — higher risk, faster for small projects |

## Compatibility

### Unsupported Packages
2 incompatible packages detected (Autofac.Mvc5, Microsoft.AspNet.Web.Optimization)

| Value | Description |
|-------|-------------|
| **Resolve Inline** (selected) | Research and resolve each incompatible package within the same task |
| Defer Resolution | Generate stubs and create follow-up tasks for real replacements |
| Compatibility Mode | Keep .NET Framework reference with compatibility shims — may cause runtime failures |

### Unsupported API Handling
67 binary incompatible APIs detected requiring code changes

| Value | Description |
|-------|-------------|
| **Fix Inline** (selected) | Resolve every API change in the same task, including complex ones |
| Defer Complex Changes | Generate stubs for complex changes and create resolution subtasks |

### System.Web Adapters
System.Web dependencies detected in ASP.NET MVC project

| Value | Description |
|-------|-------------|
| **Use System.Web Adapters** (selected) | Add compatibility shims for HttpContext and other System.Web APIs to enable incremental migration |
| Direct Migration to ASP.NET Core APIs | Replace all System.Web usage immediately with native ASP.NET Core equivalents |

## Modernization

### Dependency Injection
Autofac IoC container detected

| Value | Description |
|-------|-------------|
| **Migrate to Built-in DI Container** (selected) | Migrate to Microsoft.Extensions.DependencyInjection — standard for .NET Core |
| Keep Existing IoC Container | Retain Autofac with adapter package for .NET Core integration |

### Entity Framework
Entity Framework 6.5.1 detected, target is .NET 10.0

| Value | Description |
|-------|-------------|
| **Keep EF6** (selected) | EF6 6.3+ runs on .NET Core — complete .NET upgrade first, evaluate EF Core migration separately |
| Migrate to EF Core | Migrate Entity Framework simultaneously with .NET upgrade — higher risk |

### Nullable Reference Types
Target .NET 10.0 supports nullable reference types

| Value | Description |
|-------|-------------|
| **Leave Disabled** (selected) | Maintain existing null handling, enable separately after migration |
| Enable Nullable Reference Types | Add nullable annotations and address warnings during upgrade |
