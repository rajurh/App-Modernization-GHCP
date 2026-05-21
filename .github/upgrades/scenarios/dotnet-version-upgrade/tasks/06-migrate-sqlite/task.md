# 06-migrate-sqlite: Transition database from SQL Express to SQLite

Migrate the data layer from SQL Express to SQLite for simplified deployment and portability. This includes:

- **Connection string update** — Update appsettings.json to use SQLite connection string
- **SQLite database creation** — Create new SQLite database file and include in project
- **Entity Framework configuration** — Update EF6 configurations to work with SQLite provider (System.Data.SQLite.EF6)
- **Data migration** — Migrate existing data from SQL Express to SQLite if necessary
- **Schema validation** — Verify database schema matches expected structure
- **Testing** — Validate all data access operations work correctly with SQLite

This transition simplifies database deployment and enables xcopy deployment scenarios.

**Done when**: SQLite database configured and operational, data migrated if applicable, all data access tests pass, connection string updated, solution builds and runs successfully with SQLite
