# mcp_datastore_sqlite

A SQLite database adapter for `mcp_datastore` — drives the `db.*` verbs
(`query` / `exec` / `tx`) against a SQLite database, file-backed or in-memory.

## Usage

Register a `SqliteSource` into a `DatasourceRegistry`; the `db.*` tool surface
then drives SQLite:

```dart
final db = SqliteSource(id: 'main', path: 'app.db'); // path null → in-memory
await db.open();

final registry = DatasourceRegistry()..register(db);
final tools = DatastoreTools(registry: registry, policy: DatastorePolicy());

await tools.call('db.exec', {'statement': 'CREATE TABLE t(id INTEGER)'});
await tools.call('db.query', {'statement': 'SELECT * FROM t'});
```

`db.tx` runs a batch of statements in a single transaction, rolling back on
failure. Backed by `package:sqlite3`.

## Learn more

- **Samples** — runnable examples: [github.com/makemind-academy](https://github.com/makemind-academy)
- **Lessons** — step-by-step courses: [academy.makemind.dev](https://academy.makemind.dev)
- **Magazine** — articles and case studies: [makemind.dev](https://makemind.dev)

## License

MIT.
