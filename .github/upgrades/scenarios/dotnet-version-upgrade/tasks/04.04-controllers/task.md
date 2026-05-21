# 04.04-controllers: Migrate MVC controller

## Objective
Migrate HomeController from Framework to Core project.

## Scope
- Copy `Controllers/HomeController.cs` to Core project
- Fix 14 API incompatibilities (System.Web.Mvc → Microsoft.AspNetCore.Mvc)
- Update base class from Controller to Microsoft.AspNetCore.Mvc.Controller
- Fix ActionResult types and return helpers (View(), RedirectToAction(), etc.)

## Assessment Context
- HomeController.cs has 14 API incompatibilities (primarily System.Web.Mvc namespace changes)
- Controller uses StoreService via constructor injection

## Done When
- HomeController.cs copied and updated for ASP.NET Core
- All API incompatibilities resolved
- Controller actions return appropriate ASP.NET Core types
- Controllers build without errors
