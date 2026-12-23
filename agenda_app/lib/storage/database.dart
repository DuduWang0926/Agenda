import 'package:drift/drift.dart';

part 'database.g.dart';

class LocalMetadata extends Table {
  IntColumn get singleton =>
      integer().check(const CustomExpression<bool>('singleton = 1'))();
  TextColumn get deviceId => text()();

  @override
  Set<Column> get primaryKey => {singleton};
}

mixin SyncColumns on Table {
  TextColumn get id => text()();
  IntColumn get createdUs => integer()();
  IntColumn get updatedUs => integer()();
  IntColumn get version => integer()();
  TextColumn get modifiedBy => text()();
  BoolColumn get deleted => boolean().withDefault(const Constant(false))();

  @override
  Set<Column> get primaryKey => {id};
}

class TaskLists extends Table with SyncColumns {
  TextColumn get systemKey => text().nullable().unique()();
  TextColumn get name => text()();
}

class Tasks extends Table with SyncColumns {
  TextColumn get listId => text().references(TaskLists, #id)();
  TextColumn get title => text().withLength(min: 1)();
}

class Changes extends Table {
  TextColumn get id => text()();
  TextColumn get entityType => text()();
  TextColumn get entityId => text()();
  TextColumn get deviceId => text()();
  IntColumn get occurredUs => integer()();
  IntColumn get baseVersion => integer().nullable()();
  IntColumn get version => integer()();
  TextColumn get beforeJson => text().nullable()();
  TextColumn get afterJson => text()();

  @override
  Set<Column> get primaryKey => {id};
}

@DriftDatabase(tables: [LocalMetadata, TaskLists, Tasks, Changes])
class AgendaDatabase extends _$AgendaDatabase {
  AgendaDatabase(super.executor);

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) => m.createAll(),
    onUpgrade: (m, from, to) async {
      // Add explicit version steps when advancing the schema. Never recreate user data.
      throw UnsupportedError('不支持数据库版本迁移 $from → $to');
    },
    beforeOpen: (_) async {
      await customStatement('PRAGMA foreign_keys = ON');
      await customStatement('PRAGMA busy_timeout = 5000');
    },
  );
}
