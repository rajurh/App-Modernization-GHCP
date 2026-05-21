# 04.06-validation: Final backend validation

## Objective
Validate the complete backend migration, fix any remaining issues, ensure zero errors and warnings.

## Scope
- Build both projects (old Framework and new Core)
- Run any backend tests
- Verify DbContext can connect to database
- Verify controllers are discoverable and routable
- Fix all warnings

## Done When
- Both projects build with zero errors and zero warnings
- All backend tests pass (if any exist)
- Controllers registered and discoverable in Core app
- End-to-end smoke test: Core app can start, connect to database, serve controller actions
