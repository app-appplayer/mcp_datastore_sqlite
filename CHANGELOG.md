## 0.1.0 - 2026-06-25 - First release

### Added
- `SqliteSource` — a `DbAdapter` (mcp_datastore) over `package:sqlite3`,
  file-backed or in-memory. Implements `query` / `exec` / `tx` (transactional
  batch with rollback). Register it into a `DatasourceRegistry` and the `db.*`
  tool surface drives SQLite. Core `mcp_datastore` stays DB-client-free.
