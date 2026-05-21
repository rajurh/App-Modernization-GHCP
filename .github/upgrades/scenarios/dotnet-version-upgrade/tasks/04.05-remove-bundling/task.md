# 04.05-remove-bundling: Remove System.Web.Optimization bundling

## Objective
Remove System.Web.Optimization bundling infrastructure (not supported in .NET Core).

## Scope
- Remove `App_Start/BundleConfig.cs` references from Program.cs (if any carryover)
- Document bundling removal for views migration (Task 05 will handle Blazor, which doesn't use bundles)

## Assessment Context
- BundleConfig.cs has 27 issues (System.Web.Optimization not supported in .NET Core)
- Views currently reference @Scripts.Render() and @Styles.Render() — will be replaced in Blazor migration

## Done When
- No System.Web.Optimization references in Core project
- Bundling documented as removed (Blazor will handle assets directly)
- Core project builds without errors
