/// SQLite-backed [DbAdapter] for mcp_datastore.
///
/// Drives `db.query` / `db.exec` / `db.tx` against a SQLite database
/// (file-backed or in-memory) via `package:sqlite3`. Registered into a
/// [DatasourceRegistry] like any other datasource; the `db.*` tool surface
/// then exposes it.
library;

import 'package:mcp_bundle/ports.dart';
import 'package:sqlite3/sqlite3.dart';

class SqliteSource extends DbAdapter {
  /// [path] null → in-memory database (created on [open]).
  SqliteSource({required this.id, this.path});

  @override
  final String id;

  final String? path;

  Database? _db;

  Database get _conn {
    final db = _db;
    if (db == null) {
      throw const DatastoreException('sqlite source not open');
    }
    return db;
  }

  @override
  Future<void> open() async {
    _db = path == null ? sqlite3.openInMemory() : sqlite3.open(path!);
  }

  @override
  Future<void> close() async {
    _db?.dispose();
    _db = null;
  }

  @override
  Future<List<DbRow>> query(String statement,
      {List<Object?> params = const <Object?>[]}) async {
    final result = _conn.select(statement, params);
    return <DbRow>[
      for (final row in result) Map<String, Object?>.from(row),
    ];
  }

  @override
  Future<int> exec(String statement,
      {List<Object?> params = const <Object?>[]}) async {
    _conn.execute(statement, params);
    return _conn.updatedRows;
  }

  @override
  Future<void> tx(List<DbStatement> statements) async {
    final db = _conn;
    db.execute('BEGIN');
    try {
      for (final s in statements) {
        db.execute(s.statement, s.params);
      }
      db.execute('COMMIT');
    } catch (_) {
      db.execute('ROLLBACK');
      rethrow;
    }
  }
}
