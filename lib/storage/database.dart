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
  IntColumn get position => integer().withDefault(const Constant(0))();
  IntColumn get archivedUs => integer().nullable()();
}

class Tasks extends Table with SyncColumns {
  TextColumn get listId => text().references(TaskLists, #id)();
  TextColumn get title => text().withLength(min: 1)();
  TextColumn get parentId => text().nullable().references(Tasks, #id)();
  IntColumn get position => integer().withDefault(const Constant(0))();
  TextColumn get planned => text().nullable()();
  TextColumn get due => text().nullable()();
  TextColumn get dueTime => text().nullable()();
  TextColumn get zone => text().nullable()();
  IntColumn get priority => integer().withDefault(const Constant(0))();
  BoolColumn get important => boolean().withDefault(const Constant(false))();
  TextColumn get tags => text().withDefault(const Constant(''))();
  TextColumn get notes => text().withDefault(const Constant(''))();
  TextColumn get links => text().withDefault(const Constant(''))();
  IntColumn get minutes => integer().nullable()();
  IntColumn get completedUs => integer().nullable()();
  IntColumn get archivedUs => integer().nullable()();
  IntColumn get deletedUs => integer().nullable()();
  TextColumn get deletionGroup => text().nullable()();
  TextColumn get archiveGroup => text().nullable()();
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
  int get schemaVersion => 2;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) => m.createAll(),
    onUpgrade: (m, from, to) async {
      if (from != 1 || to != 2) {
        throw UnsupportedError('不支持数据库版本迁移 $from → $to');
      }
      await transaction(() async {
        await m.addColumn(taskLists, taskLists.position);
        await m.addColumn(taskLists, taskLists.archivedUs);
        for (final column in [
          tasks.parentId,
          tasks.position,
          tasks.planned,
          tasks.due,
          tasks.dueTime,
          tasks.zone,
          tasks.priority,
          tasks.important,
          tasks.tags,
          tasks.notes,
          tasks.links,
          tasks.minutes,
          tasks.completedUs,
          tasks.archivedUs,
          tasks.deletedUs,
          tasks.deletionGroup,
          tasks.archiveGroup,
        ]) {
          await m.addColumn(tasks, column);
        }
        // Match P01's newest-first order without changing sync versions.
        await customStatement('''
          WITH ranked AS (
            SELECT id, ROW_NUMBER() OVER (PARTITION BY list_id ORDER BY created_us DESC, rowid DESC) AS n
            FROM tasks
          )
          UPDATE tasks SET position = (SELECT n FROM ranked WHERE ranked.id = tasks.id)
        ''');
        // Record the version atomically with the ALTERs even on process exit.
        await customStatement('PRAGMA user_version = 2');
      });
    },
    beforeOpen: (_) async {
      await customStatement('PRAGMA foreign_keys = ON');
      await customStatement('PRAGMA busy_timeout = 5000');
    },
  );
}
