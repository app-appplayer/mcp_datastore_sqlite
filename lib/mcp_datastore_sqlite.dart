/// mcp_datastore_sqlite — SQLite `DbAdapter` for mcp_datastore.
///
/// Register a [SqliteSource] into a `DatasourceRegistry` and the `db.*`
/// verbs (`db.query` / `db.exec` / `db.tx`) of `DatastoreTools` drive a
/// SQLite database. The mcp_datastore core carries no DB-client dependency;
/// this sibling adds `package:sqlite3`.
library;

export 'src/sqlite_source.dart';
