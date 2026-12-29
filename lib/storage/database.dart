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

class Planners extends Table with SyncColumns {
  TextColumn get name => text()();
  IntColumn get color => integer()();
  BoolColumn get visible => boolean()();
}

class Appointments extends Table with SyncColumns {
  TextColumn get calendarId => text().references(Planners, #id)();
  TextColumn get title => text()();
  TextColumn get starts => text()();
  TextColumn get ends => text()();
  TextColumn get zone => text()();
  BoolColumn get allDay => boolean()();
  TextColumn get location => text()();
  TextColumn get notes => text()();
  IntColumn get color => integer().nullable()();
  TextColumn get taskId => text().nullable().references(Tasks, #id)();
}

class Preferences extends Table with SyncColumns {
  BoolColumn get weighted => boolean().withDefault(const Constant(false))();
  IntColumn get scale => integer().withDefault(const Constant(100))();
  BoolColumn get showDue => boolean().withDefault(const Constant(true))();
  IntColumn get startDays => integer()();
  IntColumn get endDays => integer()();
  IntColumn get weekStart => integer()();
  TextColumn get zone => text()();
}

class Milestones extends Table with SyncColumns {
  TextColumn get eventId => text().nullable().references(Appointments, #id)();
  TextColumn get name => text()();
  TextColumn get target => text().nullable()();
  TextColumn get taskId => text().nullable().references(Tasks, #id)();
  TextColumn get notes => text()();
  IntColumn get color => integer()();
  BoolColumn get pinned => boolean()();
  BoolColumn get annual => boolean()();
  IntColumn get archivedUs => integer().nullable()();
}

class Cycles extends Table with SyncColumns {
  TextColumn get payload => text()();
}

class TaskEdges extends Table with SyncColumns {
  TextColumn get target => text().references(Tasks, #id)();
  @ReferenceName('dependentEdges')
  TextColumn get prerequisite => text().references(Tasks, #id)();
  @override
  List<Set<Column>> get uniqueKeys => [
    {target, prerequisite},
  ];
}

class WorkLogs extends Table with SyncColumns {
  TextColumn get taskId => text().references(Tasks, #id)();
  TextColumn get projectId => text().references(TaskLists, #id)();
  IntColumn get occurredUs => integer()();
  IntColumn get minutes => integer()();
}

@DataClassName('RoutineRow')
class Routines extends Table with SyncColumns {
  TextColumn get payload => text()();
}

class AlarmMarks extends Table with SyncColumns {
  TextColumn get fingerprint => text()();
  IntColumn get snoozeUs => integer().nullable()();
}

class SavedFilters extends Table with SyncColumns {
  TextColumn get name => text()();
  TextColumn get listId => text().nullable().references(TaskLists, #id)();
  TextColumn get query => text()();
  IntColumn get horizon => integer().nullable()();
  BoolColumn get finished => boolean()();
  BoolColumn get starred => boolean()();
  IntColumn get priority => integer().nullable()();
}

class TaskFiles extends Table with SyncColumns {
  TextColumn get taskId => text().references(Tasks, #id)();
  TextColumn get name => text()();
  TextColumn get content => text()();
  TextColumn get digest => text()();
  IntColumn get size => integer()();
}

@DriftDatabase(
  tables: [
    LocalMetadata,
    TaskLists,
    Tasks,
    Changes,
    Preferences,
    Planners,
    Appointments,
    Milestones,
    Cycles,
    TaskEdges,
    WorkLogs,
    Routines,
    AlarmMarks,
    SavedFilters,
    TaskFiles,
  ],
)
class AgendaDatabase extends _$AgendaDatabase {
  AgendaDatabase(super.executor);

  @override
  int get schemaVersion => 7;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) => m.createAll(),
    onUpgrade: (m, from, to) async {
      if (from < 1 || from > 6 || to != 7) {
        throw UnsupportedError('不支持数据库版本迁移 $from → $to');
      }
      await transaction(() async {
        if (from == 1) {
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
        }
        if (from < 4) {
          await m.createTable(planners);
          await m.createTable(appointments);
          if (from < 3) {
            await m.createTable(preferences);
            await m.createTable(milestones);
          } else {
            await m.addColumn(preferences, preferences.scale);
            await m.addColumn(preferences, preferences.showDue);
            await m.addColumn(milestones, milestones.eventId);
          }
        }
        if (from < 5) await m.createTable(cycles);
        if (from < 6) {
          await m.createTable(taskEdges);
          await m.createTable(workLogs);
          await m.createTable(routines);
          await m.createTable(alarmMarks);
        }
        if (from >= 3 &&
            (await customSelect(
              "SELECT 1 FROM pragma_table_info('preferences') WHERE name='weighted'",
            ).get()).isEmpty) {
          await m.addColumn(preferences, preferences.weighted);
        }
        await m.createTable(savedFilters);
        await m.createTable(taskFiles);
        // Record the version atomically with the ALTERs even on process exit.
        await customStatement('PRAGMA user_version = 7');
      });
    },
    beforeOpen: (_) async {
      await customStatement('PRAGMA foreign_keys = ON');
      await customStatement('PRAGMA busy_timeout = 5000');
      // Device-local checkpoints are deliberately outside portable backups.
      await customStatement('''CREATE TABLE IF NOT EXISTS sync_peers (
        peer TEXT PRIMARY KEY, state TEXT NOT NULL
      )''');
      await customStatement('''CREATE TABLE IF NOT EXISTS lan_identity (
        id INTEGER PRIMARY KEY CHECK(id=1), config TEXT NOT NULL
      )''');
    },
  );
}
