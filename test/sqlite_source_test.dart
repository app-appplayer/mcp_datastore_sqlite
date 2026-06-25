import 'package:mcp_datastore/mcp_datastore.dart';
import 'package:mcp_datastore_sqlite/mcp_datastore_sqlite.dart';
import 'package:test/test.dart';

void main() {
  late SqliteSource db;
  late DatastoreTools tools;

  setUp(() async {
    db = SqliteSource(id: 'main'); // in-memory
    await db.open();
    final reg = DatasourceRegistry()..register(db);
    tools = DatastoreTools(
      registry: reg,
      // exec/tx are `mutate` (not destructive) so they run without a commit gate.
      policy: DatastorePolicy(),
    );
  });

  tearDown(() async => db.close());

  test('catalog exposes db.* when a DbAdapter is registered', () {
    final names = tools.tools.map((t) => t.name).toList();
    expect(names, containsAll(<String>['db.query', 'db.exec', 'db.tx']));
    expect(names.where((n) => n.startsWith('fs.')), isEmpty);
  });

  test('exec creates a table + insert; query reads it back', () async {
    final create = await tools.call(
        'db.exec', {'statement': 'CREATE TABLE t(id INTEGER, name TEXT)'});
    expect(create.isError, isFalse);

    final ins = await tools.call('db.exec', {
      'statement': 'INSERT INTO t(id, name) VALUES (?, ?)',
      'params': [1, 'alice'],
    });
    expect(ins.isError, isFalse);
    expect((ins.value as Map)['affected'], 1);

    final sel = await tools.call(
        'db.query', {'statement': 'SELECT id, name FROM t ORDER BY id'});
    expect(sel.isError, isFalse);
    final rows = (sel.value as Map)['rows'] as List;
    expect(rows, hasLength(1));
    expect((rows.first as Map)['name'], 'alice');
  });

  test('tx commits all statements atomically', () async {
    await tools.call('db.exec', {'statement': 'CREATE TABLE n(v INTEGER)'});
    final tx = await tools.call('db.tx', {
      'statements': [
        {'statement': 'INSERT INTO n(v) VALUES (?)', 'params': [1]},
        {'statement': 'INSERT INTO n(v) VALUES (?)', 'params': [2]},
      ],
    });
    expect(tx.isError, isFalse);
    final sel = await tools.call('db.query', {'statement': 'SELECT count(*) c FROM n'});
    expect(((sel.value as Map)['rows'] as List).first['c'], 2);
  });

  test('tx rolls back on failure (atomicity)', () async {
    await tools.call('db.exec', {'statement': 'CREATE TABLE u(v INTEGER PRIMARY KEY)'});
    final bad = await tools.call('db.tx', {
      'statements': [
        {'statement': 'INSERT INTO u(v) VALUES (1)'},
        {'statement': 'INSERT INTO u(v) VALUES (1)'}, // duplicate PK → fails
      ],
    });
    expect(bad.isError, isTrue);
    final sel = await tools.call('db.query', {'statement': 'SELECT count(*) c FROM u'});
    expect(((sel.value as Map)['rows'] as List).first['c'], 0); // rolled back
  });
}
