# .NET Version Upgrade to .NET 10.0

## Preferences
- **Flow Mode**: Guided
- **Target Framework**: .NET 10.0 (LTS)

## Source Control
- **Source Branch**: main
- **Working Branch**: upgrade-dotnet-10
- **Commit Strategy**: After Each Task

## Upgrade Options
**Source**: .github/upgrades/scenarios/dotnet-version-upgrade/upgrade-options.md

### Strategy
- Upgrade Strategy: All-at-Once

### Project Structure
- Project Approach: Side-by-side (web projects)

### Compatibility
- Unsupported Packages: Resolve Inline (2 incompatible packages)
- Unsupported API Handling: Fix Inline
- System.Web Adapters: Use System.Web Adapters
  Skill: aspnet-system-web-adapters

### Modernization
- Dependency Injection: Migrate to Built-in DI Container
- Entity Framework: Keep EF6
- Nullable Reference Types: Leave Disabled

## User Preferences

### Technical Preferences
- **Front-end Framework**: Migrate from MVC Razor views to Blazor components (maintain functionality, update design)
- **Database**: Transition from SQL Express to SQLite for simplified deployment

## Strategy
**Selected**: All-at-Once with Side-by-side web migration
**Rationale**: Single ASP.NET Framework project detected. All-at-once is the only viable approach for single-project solutions. Side-by-side web migration selected to enable incremental migration while keeping old application live.

### Execution Constraints
- Single atomic upgrade — all components updated together
- Validate full solution build after each major milestone
- SDK-style conversion and TFM changes are separate tasks (different failure modes)

### Side-by-Side Web Migration Constraints
- Scaffold task must complete and validate (builds, stub 200 response) before migrate starts
- Old Framework project remains live and deployable throughout entire migrate phase
- Migrate task will be broken into subtasks at execution time — load migrating-aspnet-framework-to-core skill
- Reference cleanup (test projects) is part of migrate, not a separate task
- Old project is NOT deleted by the agent — documented as post-upgrade step for user
