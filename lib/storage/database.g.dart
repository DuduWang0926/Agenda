// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'database.dart';

// ignore_for_file: type=lint
class $LocalMetadataTable extends LocalMetadata
    with TableInfo<$LocalMetadataTable, LocalMetadataData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LocalMetadataTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _singletonMeta = const VerificationMeta(
    'singleton',
  );
  @override
  late final GeneratedColumn<int> singleton = GeneratedColumn<int>(
    'singleton',
    aliasedName,
    false,
    check: () => const CustomExpression<bool>('singleton = 1'),
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _deviceIdMeta = const VerificationMeta(
    'deviceId',
  );
  @override
  late final GeneratedColumn<String> deviceId = GeneratedColumn<String>(
    'device_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [singleton, deviceId];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'local_metadata';
  @override
  VerificationContext validateIntegrity(
    Insertable<LocalMetadataData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('singleton')) {
      context.handle(
        _singletonMeta,
        singleton.isAcceptableOrUnknown(data['singleton']!, _singletonMeta),
      );
    }
    if (data.containsKey('device_id')) {
      context.handle(
        _deviceIdMeta,
        deviceId.isAcceptableOrUnknown(data['device_id']!, _deviceIdMeta),
      );
    } else if (isInserting) {
      context.missing(_deviceIdMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {singleton};
  @override
  LocalMetadataData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LocalMetadataData(
      singleton: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}singleton'],
      )!,
      deviceId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}device_id'],
      )!,
    );
  }

  @override
  $LocalMetadataTable createAlias(String alias) {
    return $LocalMetadataTable(attachedDatabase, alias);
  }
}

class LocalMetadataData extends DataClass
    implements Insertable<LocalMetadataData> {
  final int singleton;
  final String deviceId;
  const LocalMetadataData({required this.singleton, required this.deviceId});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['singleton'] = Variable<int>(singleton);
    map['device_id'] = Variable<String>(deviceId);
    return map;
  }

  LocalMetadataCompanion toCompanion(bool nullToAbsent) {
    return LocalMetadataCompanion(
      singleton: Value(singleton),
      deviceId: Value(deviceId),
    );
  }

  factory LocalMetadataData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LocalMetadataData(
      singleton: serializer.fromJson<int>(json['singleton']),
      deviceId: serializer.fromJson<String>(json['deviceId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'singleton': serializer.toJson<int>(singleton),
      'deviceId': serializer.toJson<String>(deviceId),
    };
  }

  LocalMetadataData copyWith({int? singleton, String? deviceId}) =>
      LocalMetadataData(
        singleton: singleton ?? this.singleton,
        deviceId: deviceId ?? this.deviceId,
      );
  LocalMetadataData copyWithCompanion(LocalMetadataCompanion data) {
    return LocalMetadataData(
      singleton: data.singleton.present ? data.singleton.value : this.singleton,
      deviceId: data.deviceId.present ? data.deviceId.value : this.deviceId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LocalMetadataData(')
          ..write('singleton: $singleton, ')
          ..write('deviceId: $deviceId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(singleton, deviceId);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LocalMetadataData &&
          other.singleton == this.singleton &&
          other.deviceId == this.deviceId);
}

class LocalMetadataCompanion extends UpdateCompanion<LocalMetadataData> {
  final Value<int> singleton;
  final Value<String> deviceId;
  const LocalMetadataCompanion({
    this.singleton = const Value.absent(),
    this.deviceId = const Value.absent(),
  });
  LocalMetadataCompanion.insert({
    this.singleton = const Value.absent(),
    required String deviceId,
  }) : deviceId = Value(deviceId);
  static Insertable<LocalMetadataData> custom({
    Expression<int>? singleton,
    Expression<String>? deviceId,
  }) {
    return RawValuesInsertable({
      if (singleton != null) 'singleton': singleton,
      if (deviceId != null) 'device_id': deviceId,
    });
  }

  LocalMetadataCompanion copyWith({
    Value<int>? singleton,
    Value<String>? deviceId,
  }) {
    return LocalMetadataCompanion(
      singleton: singleton ?? this.singleton,
      deviceId: deviceId ?? this.deviceId,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (singleton.present) {
      map['singleton'] = Variable<int>(singleton.value);
    }
    if (deviceId.present) {
      map['device_id'] = Variable<String>(deviceId.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LocalMetadataCompanion(')
          ..write('singleton: $singleton, ')
          ..write('deviceId: $deviceId')
          ..write(')'))
        .toString();
  }
}

class $TaskListsTable extends TaskLists
    with TableInfo<$TaskListsTable, TaskList> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TaskListsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdUsMeta = const VerificationMeta(
    'createdUs',
  );
  @override
  late final GeneratedColumn<int> createdUs = GeneratedColumn<int>(
    'created_us',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedUsMeta = const VerificationMeta(
    'updatedUs',
  );
  @override
  late final GeneratedColumn<int> updatedUs = GeneratedColumn<int>(
    'updated_us',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _versionMeta = const VerificationMeta(
    'version',
  );
  @override
  late final GeneratedColumn<int> version = GeneratedColumn<int>(
    'version',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _modifiedByMeta = const VerificationMeta(
    'modifiedBy',
  );
  @override
  late final GeneratedColumn<String> modifiedBy = GeneratedColumn<String>(
    'modified_by',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deletedMeta = const VerificationMeta(
    'deleted',
  );
  @override
  late final GeneratedColumn<bool> deleted = GeneratedColumn<bool>(
    'deleted',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("deleted" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _systemKeyMeta = const VerificationMeta(
    'systemKey',
  );
  @override
  late final GeneratedColumn<String> systemKey = GeneratedColumn<String>(
    'system_key',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _positionMeta = const VerificationMeta(
    'position',
  );
  @override
  late final GeneratedColumn<int> position = GeneratedColumn<int>(
    'position',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _archivedUsMeta = const VerificationMeta(
    'archivedUs',
  );
  @override
  late final GeneratedColumn<int> archivedUs = GeneratedColumn<int>(
    'archived_us',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    createdUs,
    updatedUs,
    version,
    modifiedBy,
    deleted,
    systemKey,
    name,
    position,
    archivedUs,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'task_lists';
  @override
  VerificationContext validateIntegrity(
    Insertable<TaskList> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('created_us')) {
      context.handle(
        _createdUsMeta,
        createdUs.isAcceptableOrUnknown(data['created_us']!, _createdUsMeta),
      );
    } else if (isInserting) {
      context.missing(_createdUsMeta);
    }
    if (data.containsKey('updated_us')) {
      context.handle(
        _updatedUsMeta,
        updatedUs.isAcceptableOrUnknown(data['updated_us']!, _updatedUsMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedUsMeta);
    }
    if (data.containsKey('version')) {
      context.handle(
        _versionMeta,
        version.isAcceptableOrUnknown(data['version']!, _versionMeta),
      );
    } else if (isInserting) {
      context.missing(_versionMeta);
    }
    if (data.containsKey('modified_by')) {
      context.handle(
        _modifiedByMeta,
        modifiedBy.isAcceptableOrUnknown(data['modified_by']!, _modifiedByMeta),
      );
    } else if (isInserting) {
      context.missing(_modifiedByMeta);
    }
    if (data.containsKey('deleted')) {
      context.handle(
        _deletedMeta,
        deleted.isAcceptableOrUnknown(data['deleted']!, _deletedMeta),
      );
    }
    if (data.containsKey('system_key')) {
      context.handle(
        _systemKeyMeta,
        systemKey.isAcceptableOrUnknown(data['system_key']!, _systemKeyMeta),
      );
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('position')) {
      context.handle(
        _positionMeta,
        position.isAcceptableOrUnknown(data['position']!, _positionMeta),
      );
    }
    if (data.containsKey('archived_us')) {
      context.handle(
        _archivedUsMeta,
        archivedUs.isAcceptableOrUnknown(data['archived_us']!, _archivedUsMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  TaskList map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return TaskList(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      createdUs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_us'],
      )!,
      updatedUs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_us'],
      )!,
      version: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}version'],
      )!,
      modifiedBy: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}modified_by'],
      )!,
      deleted: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}deleted'],
      )!,
      systemKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}system_key'],
      ),
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      position: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}position'],
      )!,
      archivedUs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}archived_us'],
      ),
    );
  }

  @override
  $TaskListsTable createAlias(String alias) {
    return $TaskListsTable(attachedDatabase, alias);
  }
}

class TaskList extends DataClass implements Insertable<TaskList> {
  final String id;
  final int createdUs;
  final int updatedUs;
  final int version;
  final String modifiedBy;
  final bool deleted;
  final String? systemKey;
  final String name;
  final int position;
  final int? archivedUs;
  const TaskList({
    required this.id,
    required this.createdUs,
    required this.updatedUs,
    required this.version,
    required this.modifiedBy,
    required this.deleted,
    this.systemKey,
    required this.name,
    required this.position,
    this.archivedUs,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['created_us'] = Variable<int>(createdUs);
    map['updated_us'] = Variable<int>(updatedUs);
    map['version'] = Variable<int>(version);
    map['modified_by'] = Variable<String>(modifiedBy);
    map['deleted'] = Variable<bool>(deleted);
    if (!nullToAbsent || systemKey != null) {
      map['system_key'] = Variable<String>(systemKey);
    }
    map['name'] = Variable<String>(name);
    map['position'] = Variable<int>(position);
    if (!nullToAbsent || archivedUs != null) {
      map['archived_us'] = Variable<int>(archivedUs);
    }
    return map;
  }

  TaskListsCompanion toCompanion(bool nullToAbsent) {
    return TaskListsCompanion(
      id: Value(id),
      createdUs: Value(createdUs),
      updatedUs: Value(updatedUs),
      version: Value(version),
      modifiedBy: Value(modifiedBy),
      deleted: Value(deleted),
      systemKey: systemKey == null && nullToAbsent
          ? const Value.absent()
          : Value(systemKey),
      name: Value(name),
      position: Value(position),
      archivedUs: archivedUs == null && nullToAbsent
          ? const Value.absent()
          : Value(archivedUs),
    );
  }

  factory TaskList.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return TaskList(
      id: serializer.fromJson<String>(json['id']),
      createdUs: serializer.fromJson<int>(json['createdUs']),
      updatedUs: serializer.fromJson<int>(json['updatedUs']),
      version: serializer.fromJson<int>(json['version']),
      modifiedBy: serializer.fromJson<String>(json['modifiedBy']),
      deleted: serializer.fromJson<bool>(json['deleted']),
      systemKey: serializer.fromJson<String?>(json['systemKey']),
      name: serializer.fromJson<String>(json['name']),
      position: serializer.fromJson<int>(json['position']),
      archivedUs: serializer.fromJson<int?>(json['archivedUs']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'createdUs': serializer.toJson<int>(createdUs),
      'updatedUs': serializer.toJson<int>(updatedUs),
      'version': serializer.toJson<int>(version),
      'modifiedBy': serializer.toJson<String>(modifiedBy),
      'deleted': serializer.toJson<bool>(deleted),
      'systemKey': serializer.toJson<String?>(systemKey),
      'name': serializer.toJson<String>(name),
      'position': serializer.toJson<int>(position),
      'archivedUs': serializer.toJson<int?>(archivedUs),
    };
  }

  TaskList copyWith({
    String? id,
    int? createdUs,
    int? updatedUs,
    int? version,
    String? modifiedBy,
    bool? deleted,
    Value<String?> systemKey = const Value.absent(),
    String? name,
    int? position,
    Value<int?> archivedUs = const Value.absent(),
  }) => TaskList(
    id: id ?? this.id,
    createdUs: createdUs ?? this.createdUs,
    updatedUs: updatedUs ?? this.updatedUs,
    version: version ?? this.version,
    modifiedBy: modifiedBy ?? this.modifiedBy,
    deleted: deleted ?? this.deleted,
    systemKey: systemKey.present ? systemKey.value : this.systemKey,
    name: name ?? this.name,
    position: position ?? this.position,
    archivedUs: archivedUs.present ? archivedUs.value : this.archivedUs,
  );
  TaskList copyWithCompanion(TaskListsCompanion data) {
    return TaskList(
      id: data.id.present ? data.id.value : this.id,
      createdUs: data.createdUs.present ? data.createdUs.value : this.createdUs,
      updatedUs: data.updatedUs.present ? data.updatedUs.value : this.updatedUs,
      version: data.version.present ? data.version.value : this.version,
      modifiedBy: data.modifiedBy.present
          ? data.modifiedBy.value
          : this.modifiedBy,
      deleted: data.deleted.present ? data.deleted.value : this.deleted,
      systemKey: data.systemKey.present ? data.systemKey.value : this.systemKey,
      name: data.name.present ? data.name.value : this.name,
      position: data.position.present ? data.position.value : this.position,
      archivedUs: data.archivedUs.present
          ? data.archivedUs.value
          : this.archivedUs,
    );
  }

  @override
  String toString() {
    return (StringBuffer('TaskList(')
          ..write('id: $id, ')
          ..write('createdUs: $createdUs, ')
          ..write('updatedUs: $updatedUs, ')
          ..write('version: $version, ')
          ..write('modifiedBy: $modifiedBy, ')
          ..write('deleted: $deleted, ')
          ..write('systemKey: $systemKey, ')
          ..write('name: $name, ')
          ..write('position: $position, ')
          ..write('archivedUs: $archivedUs')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    createdUs,
    updatedUs,
    version,
    modifiedBy,
    deleted,
    systemKey,
    name,
    position,
    archivedUs,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is TaskList &&
          other.id == this.id &&
          other.createdUs == this.createdUs &&
          other.updatedUs == this.updatedUs &&
          other.version == this.version &&
          other.modifiedBy == this.modifiedBy &&
          other.deleted == this.deleted &&
          other.systemKey == this.systemKey &&
          other.name == this.name &&
          other.position == this.position &&
          other.archivedUs == this.archivedUs);
}

class TaskListsCompanion extends UpdateCompanion<TaskList> {
  final Value<String> id;
  final Value<int> createdUs;
  final Value<int> updatedUs;
  final Value<int> version;
  final Value<String> modifiedBy;
  final Value<bool> deleted;
  final Value<String?> systemKey;
  final Value<String> name;
  final Value<int> position;
  final Value<int?> archivedUs;
  final Value<int> rowid;
  const TaskListsCompanion({
    this.id = const Value.absent(),
    this.createdUs = const Value.absent(),
    this.updatedUs = const Value.absent(),
    this.version = const Value.absent(),
    this.modifiedBy = const Value.absent(),
    this.deleted = const Value.absent(),
    this.systemKey = const Value.absent(),
    this.name = const Value.absent(),
    this.position = const Value.absent(),
    this.archivedUs = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  TaskListsCompanion.insert({
    required String id,
    required int createdUs,
    required int updatedUs,
    required int version,
    required String modifiedBy,
    this.deleted = const Value.absent(),
    this.systemKey = const Value.absent(),
    required String name,
    this.position = const Value.absent(),
    this.archivedUs = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       createdUs = Value(createdUs),
       updatedUs = Value(updatedUs),
       version = Value(version),
       modifiedBy = Value(modifiedBy),
       name = Value(name);
  static Insertable<TaskList> custom({
    Expression<String>? id,
    Expression<int>? createdUs,
    Expression<int>? updatedUs,
    Expression<int>? version,
    Expression<String>? modifiedBy,
    Expression<bool>? deleted,
    Expression<String>? systemKey,
    Expression<String>? name,
    Expression<int>? position,
    Expression<int>? archivedUs,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (createdUs != null) 'created_us': createdUs,
      if (updatedUs != null) 'updated_us': updatedUs,
      if (version != null) 'version': version,
      if (modifiedBy != null) 'modified_by': modifiedBy,
      if (deleted != null) 'deleted': deleted,
      if (systemKey != null) 'system_key': systemKey,
      if (name != null) 'name': name,
      if (position != null) 'position': position,
      if (archivedUs != null) 'archived_us': archivedUs,
      if (rowid != null) 'rowid': rowid,
    });
  }

  TaskListsCompanion copyWith({
    Value<String>? id,
    Value<int>? createdUs,
    Value<int>? updatedUs,
    Value<int>? version,
    Value<String>? modifiedBy,
    Value<bool>? deleted,
    Value<String?>? systemKey,
    Value<String>? name,
    Value<int>? position,
    Value<int?>? archivedUs,
    Value<int>? rowid,
  }) {
    return TaskListsCompanion(
      id: id ?? this.id,
      createdUs: createdUs ?? this.createdUs,
      updatedUs: updatedUs ?? this.updatedUs,
      version: version ?? this.version,
      modifiedBy: modifiedBy ?? this.modifiedBy,
      deleted: deleted ?? this.deleted,
      systemKey: systemKey ?? this.systemKey,
      name: name ?? this.name,
      position: position ?? this.position,
      archivedUs: archivedUs ?? this.archivedUs,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (createdUs.present) {
      map['created_us'] = Variable<int>(createdUs.value);
    }
    if (updatedUs.present) {
      map['updated_us'] = Variable<int>(updatedUs.value);
    }
    if (version.present) {
      map['version'] = Variable<int>(version.value);
    }
    if (modifiedBy.present) {
      map['modified_by'] = Variable<String>(modifiedBy.value);
    }
    if (deleted.present) {
      map['deleted'] = Variable<bool>(deleted.value);
    }
    if (systemKey.present) {
      map['system_key'] = Variable<String>(systemKey.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (position.present) {
      map['position'] = Variable<int>(position.value);
    }
    if (archivedUs.present) {
      map['archived_us'] = Variable<int>(archivedUs.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TaskListsCompanion(')
          ..write('id: $id, ')
          ..write('createdUs: $createdUs, ')
          ..write('updatedUs: $updatedUs, ')
          ..write('version: $version, ')
          ..write('modifiedBy: $modifiedBy, ')
          ..write('deleted: $deleted, ')
          ..write('systemKey: $systemKey, ')
          ..write('name: $name, ')
          ..write('position: $position, ')
          ..write('archivedUs: $archivedUs, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $TasksTable extends Tasks with TableInfo<$TasksTable, Task> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TasksTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdUsMeta = const VerificationMeta(
    'createdUs',
  );
  @override
  late final GeneratedColumn<int> createdUs = GeneratedColumn<int>(
    'created_us',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedUsMeta = const VerificationMeta(
    'updatedUs',
  );
  @override
  late final GeneratedColumn<int> updatedUs = GeneratedColumn<int>(
    'updated_us',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _versionMeta = const VerificationMeta(
    'version',
  );
  @override
  late final GeneratedColumn<int> version = GeneratedColumn<int>(
    'version',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _modifiedByMeta = const VerificationMeta(
    'modifiedBy',
  );
  @override
  late final GeneratedColumn<String> modifiedBy = GeneratedColumn<String>(
    'modified_by',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deletedMeta = const VerificationMeta(
    'deleted',
  );
  @override
  late final GeneratedColumn<bool> deleted = GeneratedColumn<bool>(
    'deleted',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("deleted" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _listIdMeta = const VerificationMeta('listId');
  @override
  late final GeneratedColumn<String> listId = GeneratedColumn<String>(
    'list_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES task_lists (id)',
    ),
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(minTextLength: 1),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _parentIdMeta = const VerificationMeta(
    'parentId',
  );
  @override
  late final GeneratedColumn<String> parentId = GeneratedColumn<String>(
    'parent_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES tasks (id)',
    ),
  );
  static const VerificationMeta _positionMeta = const VerificationMeta(
    'position',
  );
  @override
  late final GeneratedColumn<int> position = GeneratedColumn<int>(
    'position',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _plannedMeta = const VerificationMeta(
    'planned',
  );
  @override
  late final GeneratedColumn<String> planned = GeneratedColumn<String>(
    'planned',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _dueMeta = const VerificationMeta('due');
  @override
  late final GeneratedColumn<String> due = GeneratedColumn<String>(
    'due',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _dueTimeMeta = const VerificationMeta(
    'dueTime',
  );
  @override
  late final GeneratedColumn<String> dueTime = GeneratedColumn<String>(
    'due_time',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _zoneMeta = const VerificationMeta('zone');
  @override
  late final GeneratedColumn<String> zone = GeneratedColumn<String>(
    'zone',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _priorityMeta = const VerificationMeta(
    'priority',
  );
  @override
  late final GeneratedColumn<int> priority = GeneratedColumn<int>(
    'priority',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _importantMeta = const VerificationMeta(
    'important',
  );
  @override
  late final GeneratedColumn<bool> important = GeneratedColumn<bool>(
    'important',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("important" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _tagsMeta = const VerificationMeta('tags');
  @override
  late final GeneratedColumn<String> tags = GeneratedColumn<String>(
    'tags',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _notesMeta = const VerificationMeta('notes');
  @override
  late final GeneratedColumn<String> notes = GeneratedColumn<String>(
    'notes',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _linksMeta = const VerificationMeta('links');
  @override
  late final GeneratedColumn<String> links = GeneratedColumn<String>(
    'links',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _minutesMeta = const VerificationMeta(
    'minutes',
  );
  @override
  late final GeneratedColumn<int> minutes = GeneratedColumn<int>(
    'minutes',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _completedUsMeta = const VerificationMeta(
    'completedUs',
  );
  @override
  late final GeneratedColumn<int> completedUs = GeneratedColumn<int>(
    'completed_us',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _archivedUsMeta = const VerificationMeta(
    'archivedUs',
  );
  @override
  late final GeneratedColumn<int> archivedUs = GeneratedColumn<int>(
    'archived_us',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _deletedUsMeta = const VerificationMeta(
    'deletedUs',
  );
  @override
  late final GeneratedColumn<int> deletedUs = GeneratedColumn<int>(
    'deleted_us',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _deletionGroupMeta = const VerificationMeta(
    'deletionGroup',
  );
  @override
  late final GeneratedColumn<String> deletionGroup = GeneratedColumn<String>(
    'deletion_group',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _archiveGroupMeta = const VerificationMeta(
    'archiveGroup',
  );
  @override
  late final GeneratedColumn<String> archiveGroup = GeneratedColumn<String>(
    'archive_group',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    createdUs,
    updatedUs,
    version,
    modifiedBy,
    deleted,
    listId,
    title,
    parentId,
    position,
    planned,
    due,
    dueTime,
    zone,
    priority,
    important,
    tags,
    notes,
    links,
    minutes,
    completedUs,
    archivedUs,
    deletedUs,
    deletionGroup,
    archiveGroup,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'tasks';
  @override
  VerificationContext validateIntegrity(
    Insertable<Task> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('created_us')) {
      context.handle(
        _createdUsMeta,
        createdUs.isAcceptableOrUnknown(data['created_us']!, _createdUsMeta),
      );
    } else if (isInserting) {
      context.missing(_createdUsMeta);
    }
    if (data.containsKey('updated_us')) {
      context.handle(
        _updatedUsMeta,
        updatedUs.isAcceptableOrUnknown(data['updated_us']!, _updatedUsMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedUsMeta);
    }
    if (data.containsKey('version')) {
      context.handle(
        _versionMeta,
        version.isAcceptableOrUnknown(data['version']!, _versionMeta),
      );
    } else if (isInserting) {
      context.missing(_versionMeta);
    }
    if (data.containsKey('modified_by')) {
      context.handle(
        _modifiedByMeta,
        modifiedBy.isAcceptableOrUnknown(data['modified_by']!, _modifiedByMeta),
      );
    } else if (isInserting) {
      context.missing(_modifiedByMeta);
    }
    if (data.containsKey('deleted')) {
      context.handle(
        _deletedMeta,
        deleted.isAcceptableOrUnknown(data['deleted']!, _deletedMeta),
      );
    }
    if (data.containsKey('list_id')) {
      context.handle(
        _listIdMeta,
        listId.isAcceptableOrUnknown(data['list_id']!, _listIdMeta),
      );
    } else if (isInserting) {
      context.missing(_listIdMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('parent_id')) {
      context.handle(
        _parentIdMeta,
        parentId.isAcceptableOrUnknown(data['parent_id']!, _parentIdMeta),
      );
    }
    if (data.containsKey('position')) {
      context.handle(
        _positionMeta,
        position.isAcceptableOrUnknown(data['position']!, _positionMeta),
      );
    }
    if (data.containsKey('planned')) {
      context.handle(
        _plannedMeta,
        planned.isAcceptableOrUnknown(data['planned']!, _plannedMeta),
      );
    }
    if (data.containsKey('due')) {
      context.handle(
        _dueMeta,
        due.isAcceptableOrUnknown(data['due']!, _dueMeta),
      );
    }
    if (data.containsKey('due_time')) {
      context.handle(
        _dueTimeMeta,
        dueTime.isAcceptableOrUnknown(data['due_time']!, _dueTimeMeta),
      );
    }
    if (data.containsKey('zone')) {
      context.handle(
        _zoneMeta,
        zone.isAcceptableOrUnknown(data['zone']!, _zoneMeta),
      );
    }
    if (data.containsKey('priority')) {
      context.handle(
        _priorityMeta,
        priority.isAcceptableOrUnknown(data['priority']!, _priorityMeta),
      );
    }
    if (data.containsKey('important')) {
      context.handle(
        _importantMeta,
        important.isAcceptableOrUnknown(data['important']!, _importantMeta),
      );
    }
    if (data.containsKey('tags')) {
      context.handle(
        _tagsMeta,
        tags.isAcceptableOrUnknown(data['tags']!, _tagsMeta),
      );
    }
    if (data.containsKey('notes')) {
      context.handle(
        _notesMeta,
        notes.isAcceptableOrUnknown(data['notes']!, _notesMeta),
      );
    }
    if (data.containsKey('links')) {
      context.handle(
        _linksMeta,
        links.isAcceptableOrUnknown(data['links']!, _linksMeta),
      );
    }
    if (data.containsKey('minutes')) {
      context.handle(
        _minutesMeta,
        minutes.isAcceptableOrUnknown(data['minutes']!, _minutesMeta),
      );
    }
    if (data.containsKey('completed_us')) {
      context.handle(
        _completedUsMeta,
        completedUs.isAcceptableOrUnknown(
          data['completed_us']!,
          _completedUsMeta,
        ),
      );
    }
    if (data.containsKey('archived_us')) {
      context.handle(
        _archivedUsMeta,
        archivedUs.isAcceptableOrUnknown(data['archived_us']!, _archivedUsMeta),
      );
    }
    if (data.containsKey('deleted_us')) {
      context.handle(
        _deletedUsMeta,
        deletedUs.isAcceptableOrUnknown(data['deleted_us']!, _deletedUsMeta),
      );
    }
    if (data.containsKey('deletion_group')) {
      context.handle(
        _deletionGroupMeta,
        deletionGroup.isAcceptableOrUnknown(
          data['deletion_group']!,
          _deletionGroupMeta,
        ),
      );
    }
    if (data.containsKey('archive_group')) {
      context.handle(
        _archiveGroupMeta,
        archiveGroup.isAcceptableOrUnknown(
          data['archive_group']!,
          _archiveGroupMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Task map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Task(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      createdUs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_us'],
      )!,
      updatedUs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_us'],
      )!,
      version: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}version'],
      )!,
      modifiedBy: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}modified_by'],
      )!,
      deleted: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}deleted'],
      )!,
      listId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}list_id'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      parentId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}parent_id'],
      ),
      position: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}position'],
      )!,
      planned: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}planned'],
      ),
      due: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}due'],
      ),
      dueTime: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}due_time'],
      ),
      zone: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}zone'],
      ),
      priority: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}priority'],
      )!,
      important: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}important'],
      )!,
      tags: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}tags'],
      )!,
      notes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notes'],
      )!,
      links: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}links'],
      )!,
      minutes: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}minutes'],
      ),
      completedUs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}completed_us'],
      ),
      archivedUs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}archived_us'],
      ),
      deletedUs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}deleted_us'],
      ),
      deletionGroup: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}deletion_group'],
      ),
      archiveGroup: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}archive_group'],
      ),
    );
  }

  @override
  $TasksTable createAlias(String alias) {
    return $TasksTable(attachedDatabase, alias);
  }
}

class Task extends DataClass implements Insertable<Task> {
  final String id;
  final int createdUs;
  final int updatedUs;
  final int version;
  final String modifiedBy;
  final bool deleted;
  final String listId;
  final String title;
  final String? parentId;
  final int position;
  final String? planned;
  final String? due;
  final String? dueTime;
  final String? zone;
  final int priority;
  final bool important;
  final String tags;
  final String notes;
  final String links;
  final int? minutes;
  final int? completedUs;
  final int? archivedUs;
  final int? deletedUs;
  final String? deletionGroup;
  final String? archiveGroup;
  const Task({
    required this.id,
    required this.createdUs,
    required this.updatedUs,
    required this.version,
    required this.modifiedBy,
    required this.deleted,
    required this.listId,
    required this.title,
    this.parentId,
    required this.position,
    this.planned,
    this.due,
    this.dueTime,
    this.zone,
    required this.priority,
    required this.important,
    required this.tags,
    required this.notes,
    required this.links,
    this.minutes,
    this.completedUs,
    this.archivedUs,
    this.deletedUs,
    this.deletionGroup,
    this.archiveGroup,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['created_us'] = Variable<int>(createdUs);
    map['updated_us'] = Variable<int>(updatedUs);
    map['version'] = Variable<int>(version);
    map['modified_by'] = Variable<String>(modifiedBy);
    map['deleted'] = Variable<bool>(deleted);
    map['list_id'] = Variable<String>(listId);
    map['title'] = Variable<String>(title);
    if (!nullToAbsent || parentId != null) {
      map['parent_id'] = Variable<String>(parentId);
    }
    map['position'] = Variable<int>(position);
    if (!nullToAbsent || planned != null) {
      map['planned'] = Variable<String>(planned);
    }
    if (!nullToAbsent || due != null) {
      map['due'] = Variable<String>(due);
    }
    if (!nullToAbsent || dueTime != null) {
      map['due_time'] = Variable<String>(dueTime);
    }
    if (!nullToAbsent || zone != null) {
      map['zone'] = Variable<String>(zone);
    }
    map['priority'] = Variable<int>(priority);
    map['important'] = Variable<bool>(important);
    map['tags'] = Variable<String>(tags);
    map['notes'] = Variable<String>(notes);
    map['links'] = Variable<String>(links);
    if (!nullToAbsent || minutes != null) {
      map['minutes'] = Variable<int>(minutes);
    }
    if (!nullToAbsent || completedUs != null) {
      map['completed_us'] = Variable<int>(completedUs);
    }
    if (!nullToAbsent || archivedUs != null) {
      map['archived_us'] = Variable<int>(archivedUs);
    }
    if (!nullToAbsent || deletedUs != null) {
      map['deleted_us'] = Variable<int>(deletedUs);
    }
    if (!nullToAbsent || deletionGroup != null) {
      map['deletion_group'] = Variable<String>(deletionGroup);
    }
    if (!nullToAbsent || archiveGroup != null) {
      map['archive_group'] = Variable<String>(archiveGroup);
    }
    return map;
  }

  TasksCompanion toCompanion(bool nullToAbsent) {
    return TasksCompanion(
      id: Value(id),
      createdUs: Value(createdUs),
      updatedUs: Value(updatedUs),
      version: Value(version),
      modifiedBy: Value(modifiedBy),
      deleted: Value(deleted),
      listId: Value(listId),
      title: Value(title),
      parentId: parentId == null && nullToAbsent
          ? const Value.absent()
          : Value(parentId),
      position: Value(position),
      planned: planned == null && nullToAbsent
          ? const Value.absent()
          : Value(planned),
      due: due == null && nullToAbsent ? const Value.absent() : Value(due),
      dueTime: dueTime == null && nullToAbsent
          ? const Value.absent()
          : Value(dueTime),
      zone: zone == null && nullToAbsent ? const Value.absent() : Value(zone),
      priority: Value(priority),
      important: Value(important),
      tags: Value(tags),
      notes: Value(notes),
      links: Value(links),
      minutes: minutes == null && nullToAbsent
          ? const Value.absent()
          : Value(minutes),
      completedUs: completedUs == null && nullToAbsent
          ? const Value.absent()
          : Value(completedUs),
      archivedUs: archivedUs == null && nullToAbsent
          ? const Value.absent()
          : Value(archivedUs),
      deletedUs: deletedUs == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedUs),
      deletionGroup: deletionGroup == null && nullToAbsent
          ? const Value.absent()
          : Value(deletionGroup),
      archiveGroup: archiveGroup == null && nullToAbsent
          ? const Value.absent()
          : Value(archiveGroup),
    );
  }

  factory Task.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Task(
      id: serializer.fromJson<String>(json['id']),
      createdUs: serializer.fromJson<int>(json['createdUs']),
      updatedUs: serializer.fromJson<int>(json['updatedUs']),
      version: serializer.fromJson<int>(json['version']),
      modifiedBy: serializer.fromJson<String>(json['modifiedBy']),
      deleted: serializer.fromJson<bool>(json['deleted']),
      listId: serializer.fromJson<String>(json['listId']),
      title: serializer.fromJson<String>(json['title']),
      parentId: serializer.fromJson<String?>(json['parentId']),
      position: serializer.fromJson<int>(json['position']),
      planned: serializer.fromJson<String?>(json['planned']),
      due: serializer.fromJson<String?>(json['due']),
      dueTime: serializer.fromJson<String?>(json['dueTime']),
      zone: serializer.fromJson<String?>(json['zone']),
      priority: serializer.fromJson<int>(json['priority']),
      important: serializer.fromJson<bool>(json['important']),
      tags: serializer.fromJson<String>(json['tags']),
      notes: serializer.fromJson<String>(json['notes']),
      links: serializer.fromJson<String>(json['links']),
      minutes: serializer.fromJson<int?>(json['minutes']),
      completedUs: serializer.fromJson<int?>(json['completedUs']),
      archivedUs: serializer.fromJson<int?>(json['archivedUs']),
      deletedUs: serializer.fromJson<int?>(json['deletedUs']),
      deletionGroup: serializer.fromJson<String?>(json['deletionGroup']),
      archiveGroup: serializer.fromJson<String?>(json['archiveGroup']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'createdUs': serializer.toJson<int>(createdUs),
      'updatedUs': serializer.toJson<int>(updatedUs),
      'version': serializer.toJson<int>(version),
      'modifiedBy': serializer.toJson<String>(modifiedBy),
      'deleted': serializer.toJson<bool>(deleted),
      'listId': serializer.toJson<String>(listId),
      'title': serializer.toJson<String>(title),
      'parentId': serializer.toJson<String?>(parentId),
      'position': serializer.toJson<int>(position),
      'planned': serializer.toJson<String?>(planned),
      'due': serializer.toJson<String?>(due),
      'dueTime': serializer.toJson<String?>(dueTime),
      'zone': serializer.toJson<String?>(zone),
      'priority': serializer.toJson<int>(priority),
      'important': serializer.toJson<bool>(important),
      'tags': serializer.toJson<String>(tags),
      'notes': serializer.toJson<String>(notes),
      'links': serializer.toJson<String>(links),
      'minutes': serializer.toJson<int?>(minutes),
      'completedUs': serializer.toJson<int?>(completedUs),
      'archivedUs': serializer.toJson<int?>(archivedUs),
      'deletedUs': serializer.toJson<int?>(deletedUs),
      'deletionGroup': serializer.toJson<String?>(deletionGroup),
      'archiveGroup': serializer.toJson<String?>(archiveGroup),
    };
  }

  Task copyWith({
    String? id,
    int? createdUs,
    int? updatedUs,
    int? version,
    String? modifiedBy,
    bool? deleted,
    String? listId,
    String? title,
    Value<String?> parentId = const Value.absent(),
    int? position,
    Value<String?> planned = const Value.absent(),
    Value<String?> due = const Value.absent(),
    Value<String?> dueTime = const Value.absent(),
    Value<String?> zone = const Value.absent(),
    int? priority,
    bool? important,
    String? tags,
    String? notes,
    String? links,
    Value<int?> minutes = const Value.absent(),
    Value<int?> completedUs = const Value.absent(),
    Value<int?> archivedUs = const Value.absent(),
    Value<int?> deletedUs = const Value.absent(),
    Value<String?> deletionGroup = const Value.absent(),
    Value<String?> archiveGroup = const Value.absent(),
  }) => Task(
    id: id ?? this.id,
    createdUs: createdUs ?? this.createdUs,
    updatedUs: updatedUs ?? this.updatedUs,
    version: version ?? this.version,
    modifiedBy: modifiedBy ?? this.modifiedBy,
    deleted: deleted ?? this.deleted,
    listId: listId ?? this.listId,
    title: title ?? this.title,
    parentId: parentId.present ? parentId.value : this.parentId,
    position: position ?? this.position,
    planned: planned.present ? planned.value : this.planned,
    due: due.present ? due.value : this.due,
    dueTime: dueTime.present ? dueTime.value : this.dueTime,
    zone: zone.present ? zone.value : this.zone,
    priority: priority ?? this.priority,
    important: important ?? this.important,
    tags: tags ?? this.tags,
    notes: notes ?? this.notes,
    links: links ?? this.links,
    minutes: minutes.present ? minutes.value : this.minutes,
    completedUs: completedUs.present ? completedUs.value : this.completedUs,
    archivedUs: archivedUs.present ? archivedUs.value : this.archivedUs,
    deletedUs: deletedUs.present ? deletedUs.value : this.deletedUs,
    deletionGroup: deletionGroup.present
        ? deletionGroup.value
        : this.deletionGroup,
    archiveGroup: archiveGroup.present ? archiveGroup.value : this.archiveGroup,
  );
  Task copyWithCompanion(TasksCompanion data) {
    return Task(
      id: data.id.present ? data.id.value : this.id,
      createdUs: data.createdUs.present ? data.createdUs.value : this.createdUs,
      updatedUs: data.updatedUs.present ? data.updatedUs.value : this.updatedUs,
      version: data.version.present ? data.version.value : this.version,
      modifiedBy: data.modifiedBy.present
          ? data.modifiedBy.value
          : this.modifiedBy,
      deleted: data.deleted.present ? data.deleted.value : this.deleted,
      listId: data.listId.present ? data.listId.value : this.listId,
      title: data.title.present ? data.title.value : this.title,
      parentId: data.parentId.present ? data.parentId.value : this.parentId,
      position: data.position.present ? data.position.value : this.position,
      planned: data.planned.present ? data.planned.value : this.planned,
      due: data.due.present ? data.due.value : this.due,
      dueTime: data.dueTime.present ? data.dueTime.value : this.dueTime,
      zone: data.zone.present ? data.zone.value : this.zone,
      priority: data.priority.present ? data.priority.value : this.priority,
      important: data.important.present ? data.important.value : this.important,
      tags: data.tags.present ? data.tags.value : this.tags,
      notes: data.notes.present ? data.notes.value : this.notes,
      links: data.links.present ? data.links.value : this.links,
      minutes: data.minutes.present ? data.minutes.value : this.minutes,
      completedUs: data.completedUs.present
          ? data.completedUs.value
          : this.completedUs,
      archivedUs: data.archivedUs.present
          ? data.archivedUs.value
          : this.archivedUs,
      deletedUs: data.deletedUs.present ? data.deletedUs.value : this.deletedUs,
      deletionGroup: data.deletionGroup.present
          ? data.deletionGroup.value
          : this.deletionGroup,
      archiveGroup: data.archiveGroup.present
          ? data.archiveGroup.value
          : this.archiveGroup,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Task(')
          ..write('id: $id, ')
          ..write('createdUs: $createdUs, ')
          ..write('updatedUs: $updatedUs, ')
          ..write('version: $version, ')
          ..write('modifiedBy: $modifiedBy, ')
          ..write('deleted: $deleted, ')
          ..write('listId: $listId, ')
          ..write('title: $title, ')
          ..write('parentId: $parentId, ')
          ..write('position: $position, ')
          ..write('planned: $planned, ')
          ..write('due: $due, ')
          ..write('dueTime: $dueTime, ')
          ..write('zone: $zone, ')
          ..write('priority: $priority, ')
          ..write('important: $important, ')
          ..write('tags: $tags, ')
          ..write('notes: $notes, ')
          ..write('links: $links, ')
          ..write('minutes: $minutes, ')
          ..write('completedUs: $completedUs, ')
          ..write('archivedUs: $archivedUs, ')
          ..write('deletedUs: $deletedUs, ')
          ..write('deletionGroup: $deletionGroup, ')
          ..write('archiveGroup: $archiveGroup')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hashAll([
    id,
    createdUs,
    updatedUs,
    version,
    modifiedBy,
    deleted,
    listId,
    title,
    parentId,
    position,
    planned,
    due,
    dueTime,
    zone,
    priority,
    important,
    tags,
    notes,
    links,
    minutes,
    completedUs,
    archivedUs,
    deletedUs,
    deletionGroup,
    archiveGroup,
  ]);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Task &&
          other.id == this.id &&
          other.createdUs == this.createdUs &&
          other.updatedUs == this.updatedUs &&
          other.version == this.version &&
          other.modifiedBy == this.modifiedBy &&
          other.deleted == this.deleted &&
          other.listId == this.listId &&
          other.title == this.title &&
          other.parentId == this.parentId &&
          other.position == this.position &&
          other.planned == this.planned &&
          other.due == this.due &&
          other.dueTime == this.dueTime &&
          other.zone == this.zone &&
          other.priority == this.priority &&
          other.important == this.important &&
          other.tags == this.tags &&
          other.notes == this.notes &&
          other.links == this.links &&
          other.minutes == this.minutes &&
          other.completedUs == this.completedUs &&
          other.archivedUs == this.archivedUs &&
          other.deletedUs == this.deletedUs &&
          other.deletionGroup == this.deletionGroup &&
          other.archiveGroup == this.archiveGroup);
}

class TasksCompanion extends UpdateCompanion<Task> {
  final Value<String> id;
  final Value<int> createdUs;
  final Value<int> updatedUs;
  final Value<int> version;
  final Value<String> modifiedBy;
  final Value<bool> deleted;
  final Value<String> listId;
  final Value<String> title;
  final Value<String?> parentId;
  final Value<int> position;
  final Value<String?> planned;
  final Value<String?> due;
  final Value<String?> dueTime;
  final Value<String?> zone;
  final Value<int> priority;
  final Value<bool> important;
  final Value<String> tags;
  final Value<String> notes;
  final Value<String> links;
  final Value<int?> minutes;
  final Value<int?> completedUs;
  final Value<int?> archivedUs;
  final Value<int?> deletedUs;
  final Value<String?> deletionGroup;
  final Value<String?> archiveGroup;
  final Value<int> rowid;
  const TasksCompanion({
    this.id = const Value.absent(),
    this.createdUs = const Value.absent(),
    this.updatedUs = const Value.absent(),
    this.version = const Value.absent(),
    this.modifiedBy = const Value.absent(),
    this.deleted = const Value.absent(),
    this.listId = const Value.absent(),
    this.title = const Value.absent(),
    this.parentId = const Value.absent(),
    this.position = const Value.absent(),
    this.planned = const Value.absent(),
    this.due = const Value.absent(),
    this.dueTime = const Value.absent(),
    this.zone = const Value.absent(),
    this.priority = const Value.absent(),
    this.important = const Value.absent(),
    this.tags = const Value.absent(),
    this.notes = const Value.absent(),
    this.links = const Value.absent(),
    this.minutes = const Value.absent(),
    this.completedUs = const Value.absent(),
    this.archivedUs = const Value.absent(),
    this.deletedUs = const Value.absent(),
    this.deletionGroup = const Value.absent(),
    this.archiveGroup = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  TasksCompanion.insert({
    required String id,
    required int createdUs,
    required int updatedUs,
    required int version,
    required String modifiedBy,
    this.deleted = const Value.absent(),
    required String listId,
    required String title,
    this.parentId = const Value.absent(),
    this.position = const Value.absent(),
    this.planned = const Value.absent(),
    this.due = const Value.absent(),
    this.dueTime = const Value.absent(),
    this.zone = const Value.absent(),
    this.priority = const Value.absent(),
    this.important = const Value.absent(),
    this.tags = const Value.absent(),
    this.notes = const Value.absent(),
    this.links = const Value.absent(),
    this.minutes = const Value.absent(),
    this.completedUs = const Value.absent(),
    this.archivedUs = const Value.absent(),
    this.deletedUs = const Value.absent(),
    this.deletionGroup = const Value.absent(),
    this.archiveGroup = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       createdUs = Value(createdUs),
       updatedUs = Value(updatedUs),
       version = Value(version),
       modifiedBy = Value(modifiedBy),
       listId = Value(listId),
       title = Value(title);
  static Insertable<Task> custom({
    Expression<String>? id,
    Expression<int>? createdUs,
    Expression<int>? updatedUs,
    Expression<int>? version,
    Expression<String>? modifiedBy,
    Expression<bool>? deleted,
    Expression<String>? listId,
    Expression<String>? title,
    Expression<String>? parentId,
    Expression<int>? position,
    Expression<String>? planned,
    Expression<String>? due,
    Expression<String>? dueTime,
    Expression<String>? zone,
    Expression<int>? priority,
    Expression<bool>? important,
    Expression<String>? tags,
    Expression<String>? notes,
    Expression<String>? links,
    Expression<int>? minutes,
    Expression<int>? completedUs,
    Expression<int>? archivedUs,
    Expression<int>? deletedUs,
    Expression<String>? deletionGroup,
    Expression<String>? archiveGroup,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (createdUs != null) 'created_us': createdUs,
      if (updatedUs != null) 'updated_us': updatedUs,
      if (version != null) 'version': version,
      if (modifiedBy != null) 'modified_by': modifiedBy,
      if (deleted != null) 'deleted': deleted,
      if (listId != null) 'list_id': listId,
      if (title != null) 'title': title,
      if (parentId != null) 'parent_id': parentId,
      if (position != null) 'position': position,
      if (planned != null) 'planned': planned,
      if (due != null) 'due': due,
      if (dueTime != null) 'due_time': dueTime,
      if (zone != null) 'zone': zone,
      if (priority != null) 'priority': priority,
      if (important != null) 'important': important,
      if (tags != null) 'tags': tags,
      if (notes != null) 'notes': notes,
      if (links != null) 'links': links,
      if (minutes != null) 'minutes': minutes,
      if (completedUs != null) 'completed_us': completedUs,
      if (archivedUs != null) 'archived_us': archivedUs,
      if (deletedUs != null) 'deleted_us': deletedUs,
      if (deletionGroup != null) 'deletion_group': deletionGroup,
      if (archiveGroup != null) 'archive_group': archiveGroup,
      if (rowid != null) 'rowid': rowid,
    });
  }

  TasksCompanion copyWith({
    Value<String>? id,
    Value<int>? createdUs,
    Value<int>? updatedUs,
    Value<int>? version,
    Value<String>? modifiedBy,
    Value<bool>? deleted,
    Value<String>? listId,
    Value<String>? title,
    Value<String?>? parentId,
    Value<int>? position,
    Value<String?>? planned,
    Value<String?>? due,
    Value<String?>? dueTime,
    Value<String?>? zone,
    Value<int>? priority,
    Value<bool>? important,
    Value<String>? tags,
    Value<String>? notes,
    Value<String>? links,
    Value<int?>? minutes,
    Value<int?>? completedUs,
    Value<int?>? archivedUs,
    Value<int?>? deletedUs,
    Value<String?>? deletionGroup,
    Value<String?>? archiveGroup,
    Value<int>? rowid,
  }) {
    return TasksCompanion(
      id: id ?? this.id,
      createdUs: createdUs ?? this.createdUs,
      updatedUs: updatedUs ?? this.updatedUs,
      version: version ?? this.version,
      modifiedBy: modifiedBy ?? this.modifiedBy,
      deleted: deleted ?? this.deleted,
      listId: listId ?? this.listId,
      title: title ?? this.title,
      parentId: parentId ?? this.parentId,
      position: position ?? this.position,
      planned: planned ?? this.planned,
      due: due ?? this.due,
      dueTime: dueTime ?? this.dueTime,
      zone: zone ?? this.zone,
      priority: priority ?? this.priority,
      important: important ?? this.important,
      tags: tags ?? this.tags,
      notes: notes ?? this.notes,
      links: links ?? this.links,
      minutes: minutes ?? this.minutes,
      completedUs: completedUs ?? this.completedUs,
      archivedUs: archivedUs ?? this.archivedUs,
      deletedUs: deletedUs ?? this.deletedUs,
      deletionGroup: deletionGroup ?? this.deletionGroup,
      archiveGroup: archiveGroup ?? this.archiveGroup,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (createdUs.present) {
      map['created_us'] = Variable<int>(createdUs.value);
    }
    if (updatedUs.present) {
      map['updated_us'] = Variable<int>(updatedUs.value);
    }
    if (version.present) {
      map['version'] = Variable<int>(version.value);
    }
    if (modifiedBy.present) {
      map['modified_by'] = Variable<String>(modifiedBy.value);
    }
    if (deleted.present) {
      map['deleted'] = Variable<bool>(deleted.value);
    }
    if (listId.present) {
      map['list_id'] = Variable<String>(listId.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (parentId.present) {
      map['parent_id'] = Variable<String>(parentId.value);
    }
    if (position.present) {
      map['position'] = Variable<int>(position.value);
    }
    if (planned.present) {
      map['planned'] = Variable<String>(planned.value);
    }
    if (due.present) {
      map['due'] = Variable<String>(due.value);
    }
    if (dueTime.present) {
      map['due_time'] = Variable<String>(dueTime.value);
    }
    if (zone.present) {
      map['zone'] = Variable<String>(zone.value);
    }
    if (priority.present) {
      map['priority'] = Variable<int>(priority.value);
    }
    if (important.present) {
      map['important'] = Variable<bool>(important.value);
    }
    if (tags.present) {
      map['tags'] = Variable<String>(tags.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    if (links.present) {
      map['links'] = Variable<String>(links.value);
    }
    if (minutes.present) {
      map['minutes'] = Variable<int>(minutes.value);
    }
    if (completedUs.present) {
      map['completed_us'] = Variable<int>(completedUs.value);
    }
    if (archivedUs.present) {
      map['archived_us'] = Variable<int>(archivedUs.value);
    }
    if (deletedUs.present) {
      map['deleted_us'] = Variable<int>(deletedUs.value);
    }
    if (deletionGroup.present) {
      map['deletion_group'] = Variable<String>(deletionGroup.value);
    }
    if (archiveGroup.present) {
      map['archive_group'] = Variable<String>(archiveGroup.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TasksCompanion(')
          ..write('id: $id, ')
          ..write('createdUs: $createdUs, ')
          ..write('updatedUs: $updatedUs, ')
          ..write('version: $version, ')
          ..write('modifiedBy: $modifiedBy, ')
          ..write('deleted: $deleted, ')
          ..write('listId: $listId, ')
          ..write('title: $title, ')
          ..write('parentId: $parentId, ')
          ..write('position: $position, ')
          ..write('planned: $planned, ')
          ..write('due: $due, ')
          ..write('dueTime: $dueTime, ')
          ..write('zone: $zone, ')
          ..write('priority: $priority, ')
          ..write('important: $important, ')
          ..write('tags: $tags, ')
          ..write('notes: $notes, ')
          ..write('links: $links, ')
          ..write('minutes: $minutes, ')
          ..write('completedUs: $completedUs, ')
          ..write('archivedUs: $archivedUs, ')
          ..write('deletedUs: $deletedUs, ')
          ..write('deletionGroup: $deletionGroup, ')
          ..write('archiveGroup: $archiveGroup, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ChangesTable extends Changes with TableInfo<$ChangesTable, Change> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ChangesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _entityTypeMeta = const VerificationMeta(
    'entityType',
  );
  @override
  late final GeneratedColumn<String> entityType = GeneratedColumn<String>(
    'entity_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _entityIdMeta = const VerificationMeta(
    'entityId',
  );
  @override
  late final GeneratedColumn<String> entityId = GeneratedColumn<String>(
    'entity_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deviceIdMeta = const VerificationMeta(
    'deviceId',
  );
  @override
  late final GeneratedColumn<String> deviceId = GeneratedColumn<String>(
    'device_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _occurredUsMeta = const VerificationMeta(
    'occurredUs',
  );
  @override
  late final GeneratedColumn<int> occurredUs = GeneratedColumn<int>(
    'occurred_us',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _baseVersionMeta = const VerificationMeta(
    'baseVersion',
  );
  @override
  late final GeneratedColumn<int> baseVersion = GeneratedColumn<int>(
    'base_version',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _versionMeta = const VerificationMeta(
    'version',
  );
  @override
  late final GeneratedColumn<int> version = GeneratedColumn<int>(
    'version',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _beforeJsonMeta = const VerificationMeta(
    'beforeJson',
  );
  @override
  late final GeneratedColumn<String> beforeJson = GeneratedColumn<String>(
    'before_json',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _afterJsonMeta = const VerificationMeta(
    'afterJson',
  );
  @override
  late final GeneratedColumn<String> afterJson = GeneratedColumn<String>(
    'after_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    entityType,
    entityId,
    deviceId,
    occurredUs,
    baseVersion,
    version,
    beforeJson,
    afterJson,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'changes';
  @override
  VerificationContext validateIntegrity(
    Insertable<Change> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('entity_type')) {
      context.handle(
        _entityTypeMeta,
        entityType.isAcceptableOrUnknown(data['entity_type']!, _entityTypeMeta),
      );
    } else if (isInserting) {
      context.missing(_entityTypeMeta);
    }
    if (data.containsKey('entity_id')) {
      context.handle(
        _entityIdMeta,
        entityId.isAcceptableOrUnknown(data['entity_id']!, _entityIdMeta),
      );
    } else if (isInserting) {
      context.missing(_entityIdMeta);
    }
    if (data.containsKey('device_id')) {
      context.handle(
        _deviceIdMeta,
        deviceId.isAcceptableOrUnknown(data['device_id']!, _deviceIdMeta),
      );
    } else if (isInserting) {
      context.missing(_deviceIdMeta);
    }
    if (data.containsKey('occurred_us')) {
      context.handle(
        _occurredUsMeta,
        occurredUs.isAcceptableOrUnknown(data['occurred_us']!, _occurredUsMeta),
      );
    } else if (isInserting) {
      context.missing(_occurredUsMeta);
    }
    if (data.containsKey('base_version')) {
      context.handle(
        _baseVersionMeta,
        baseVersion.isAcceptableOrUnknown(
          data['base_version']!,
          _baseVersionMeta,
        ),
      );
    }
    if (data.containsKey('version')) {
      context.handle(
        _versionMeta,
        version.isAcceptableOrUnknown(data['version']!, _versionMeta),
      );
    } else if (isInserting) {
      context.missing(_versionMeta);
    }
    if (data.containsKey('before_json')) {
      context.handle(
        _beforeJsonMeta,
        beforeJson.isAcceptableOrUnknown(data['before_json']!, _beforeJsonMeta),
      );
    }
    if (data.containsKey('after_json')) {
      context.handle(
        _afterJsonMeta,
        afterJson.isAcceptableOrUnknown(data['after_json']!, _afterJsonMeta),
      );
    } else if (isInserting) {
      context.missing(_afterJsonMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Change map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Change(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      entityType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}entity_type'],
      )!,
      entityId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}entity_id'],
      )!,
      deviceId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}device_id'],
      )!,
      occurredUs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}occurred_us'],
      )!,
      baseVersion: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}base_version'],
      ),
      version: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}version'],
      )!,
      beforeJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}before_json'],
      ),
      afterJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}after_json'],
      )!,
    );
  }

  @override
  $ChangesTable createAlias(String alias) {
    return $ChangesTable(attachedDatabase, alias);
  }
}

class Change extends DataClass implements Insertable<Change> {
  final String id;
  final String entityType;
  final String entityId;
  final String deviceId;
  final int occurredUs;
  final int? baseVersion;
  final int version;
  final String? beforeJson;
  final String afterJson;
  const Change({
    required this.id,
    required this.entityType,
    required this.entityId,
    required this.deviceId,
    required this.occurredUs,
    this.baseVersion,
    required this.version,
    this.beforeJson,
    required this.afterJson,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['entity_type'] = Variable<String>(entityType);
    map['entity_id'] = Variable<String>(entityId);
    map['device_id'] = Variable<String>(deviceId);
    map['occurred_us'] = Variable<int>(occurredUs);
    if (!nullToAbsent || baseVersion != null) {
      map['base_version'] = Variable<int>(baseVersion);
    }
    map['version'] = Variable<int>(version);
    if (!nullToAbsent || beforeJson != null) {
      map['before_json'] = Variable<String>(beforeJson);
    }
    map['after_json'] = Variable<String>(afterJson);
    return map;
  }

  ChangesCompanion toCompanion(bool nullToAbsent) {
    return ChangesCompanion(
      id: Value(id),
      entityType: Value(entityType),
      entityId: Value(entityId),
      deviceId: Value(deviceId),
      occurredUs: Value(occurredUs),
      baseVersion: baseVersion == null && nullToAbsent
          ? const Value.absent()
          : Value(baseVersion),
      version: Value(version),
      beforeJson: beforeJson == null && nullToAbsent
          ? const Value.absent()
          : Value(beforeJson),
      afterJson: Value(afterJson),
    );
  }

  factory Change.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Change(
      id: serializer.fromJson<String>(json['id']),
      entityType: serializer.fromJson<String>(json['entityType']),
      entityId: serializer.fromJson<String>(json['entityId']),
      deviceId: serializer.fromJson<String>(json['deviceId']),
      occurredUs: serializer.fromJson<int>(json['occurredUs']),
      baseVersion: serializer.fromJson<int?>(json['baseVersion']),
      version: serializer.fromJson<int>(json['version']),
      beforeJson: serializer.fromJson<String?>(json['beforeJson']),
      afterJson: serializer.fromJson<String>(json['afterJson']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'entityType': serializer.toJson<String>(entityType),
      'entityId': serializer.toJson<String>(entityId),
      'deviceId': serializer.toJson<String>(deviceId),
      'occurredUs': serializer.toJson<int>(occurredUs),
      'baseVersion': serializer.toJson<int?>(baseVersion),
      'version': serializer.toJson<int>(version),
      'beforeJson': serializer.toJson<String?>(beforeJson),
      'afterJson': serializer.toJson<String>(afterJson),
    };
  }

  Change copyWith({
    String? id,
    String? entityType,
    String? entityId,
    String? deviceId,
    int? occurredUs,
    Value<int?> baseVersion = const Value.absent(),
    int? version,
    Value<String?> beforeJson = const Value.absent(),
    String? afterJson,
  }) => Change(
    id: id ?? this.id,
    entityType: entityType ?? this.entityType,
    entityId: entityId ?? this.entityId,
    deviceId: deviceId ?? this.deviceId,
    occurredUs: occurredUs ?? this.occurredUs,
    baseVersion: baseVersion.present ? baseVersion.value : this.baseVersion,
    version: version ?? this.version,
    beforeJson: beforeJson.present ? beforeJson.value : this.beforeJson,
    afterJson: afterJson ?? this.afterJson,
  );
  Change copyWithCompanion(ChangesCompanion data) {
    return Change(
      id: data.id.present ? data.id.value : this.id,
      entityType: data.entityType.present
          ? data.entityType.value
          : this.entityType,
      entityId: data.entityId.present ? data.entityId.value : this.entityId,
      deviceId: data.deviceId.present ? data.deviceId.value : this.deviceId,
      occurredUs: data.occurredUs.present
          ? data.occurredUs.value
          : this.occurredUs,
      baseVersion: data.baseVersion.present
          ? data.baseVersion.value
          : this.baseVersion,
      version: data.version.present ? data.version.value : this.version,
      beforeJson: data.beforeJson.present
          ? data.beforeJson.value
          : this.beforeJson,
      afterJson: data.afterJson.present ? data.afterJson.value : this.afterJson,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Change(')
          ..write('id: $id, ')
          ..write('entityType: $entityType, ')
          ..write('entityId: $entityId, ')
          ..write('deviceId: $deviceId, ')
          ..write('occurredUs: $occurredUs, ')
          ..write('baseVersion: $baseVersion, ')
          ..write('version: $version, ')
          ..write('beforeJson: $beforeJson, ')
          ..write('afterJson: $afterJson')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    entityType,
    entityId,
    deviceId,
    occurredUs,
    baseVersion,
    version,
    beforeJson,
    afterJson,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Change &&
          other.id == this.id &&
          other.entityType == this.entityType &&
          other.entityId == this.entityId &&
          other.deviceId == this.deviceId &&
          other.occurredUs == this.occurredUs &&
          other.baseVersion == this.baseVersion &&
          other.version == this.version &&
          other.beforeJson == this.beforeJson &&
          other.afterJson == this.afterJson);
}

class ChangesCompanion extends UpdateCompanion<Change> {
  final Value<String> id;
  final Value<String> entityType;
  final Value<String> entityId;
  final Value<String> deviceId;
  final Value<int> occurredUs;
  final Value<int?> baseVersion;
  final Value<int> version;
  final Value<String?> beforeJson;
  final Value<String> afterJson;
  final Value<int> rowid;
  const ChangesCompanion({
    this.id = const Value.absent(),
    this.entityType = const Value.absent(),
    this.entityId = const Value.absent(),
    this.deviceId = const Value.absent(),
    this.occurredUs = const Value.absent(),
    this.baseVersion = const Value.absent(),
    this.version = const Value.absent(),
    this.beforeJson = const Value.absent(),
    this.afterJson = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ChangesCompanion.insert({
    required String id,
    required String entityType,
    required String entityId,
    required String deviceId,
    required int occurredUs,
    this.baseVersion = const Value.absent(),
    required int version,
    this.beforeJson = const Value.absent(),
    required String afterJson,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       entityType = Value(entityType),
       entityId = Value(entityId),
       deviceId = Value(deviceId),
       occurredUs = Value(occurredUs),
       version = Value(version),
       afterJson = Value(afterJson);
  static Insertable<Change> custom({
    Expression<String>? id,
    Expression<String>? entityType,
    Expression<String>? entityId,
    Expression<String>? deviceId,
    Expression<int>? occurredUs,
    Expression<int>? baseVersion,
    Expression<int>? version,
    Expression<String>? beforeJson,
    Expression<String>? afterJson,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (entityType != null) 'entity_type': entityType,
      if (entityId != null) 'entity_id': entityId,
      if (deviceId != null) 'device_id': deviceId,
      if (occurredUs != null) 'occurred_us': occurredUs,
      if (baseVersion != null) 'base_version': baseVersion,
      if (version != null) 'version': version,
      if (beforeJson != null) 'before_json': beforeJson,
      if (afterJson != null) 'after_json': afterJson,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ChangesCompanion copyWith({
    Value<String>? id,
    Value<String>? entityType,
    Value<String>? entityId,
    Value<String>? deviceId,
    Value<int>? occurredUs,
    Value<int?>? baseVersion,
    Value<int>? version,
    Value<String?>? beforeJson,
    Value<String>? afterJson,
    Value<int>? rowid,
  }) {
    return ChangesCompanion(
      id: id ?? this.id,
      entityType: entityType ?? this.entityType,
      entityId: entityId ?? this.entityId,
      deviceId: deviceId ?? this.deviceId,
      occurredUs: occurredUs ?? this.occurredUs,
      baseVersion: baseVersion ?? this.baseVersion,
      version: version ?? this.version,
      beforeJson: beforeJson ?? this.beforeJson,
      afterJson: afterJson ?? this.afterJson,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (entityType.present) {
      map['entity_type'] = Variable<String>(entityType.value);
    }
    if (entityId.present) {
      map['entity_id'] = Variable<String>(entityId.value);
    }
    if (deviceId.present) {
      map['device_id'] = Variable<String>(deviceId.value);
    }
    if (occurredUs.present) {
      map['occurred_us'] = Variable<int>(occurredUs.value);
    }
    if (baseVersion.present) {
      map['base_version'] = Variable<int>(baseVersion.value);
    }
    if (version.present) {
      map['version'] = Variable<int>(version.value);
    }
    if (beforeJson.present) {
      map['before_json'] = Variable<String>(beforeJson.value);
    }
    if (afterJson.present) {
      map['after_json'] = Variable<String>(afterJson.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ChangesCompanion(')
          ..write('id: $id, ')
          ..write('entityType: $entityType, ')
          ..write('entityId: $entityId, ')
          ..write('deviceId: $deviceId, ')
          ..write('occurredUs: $occurredUs, ')
          ..write('baseVersion: $baseVersion, ')
          ..write('version: $version, ')
          ..write('beforeJson: $beforeJson, ')
          ..write('afterJson: $afterJson, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $PreferencesTable extends Preferences
    with TableInfo<$PreferencesTable, Preference> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PreferencesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdUsMeta = const VerificationMeta(
    'createdUs',
  );
  @override
  late final GeneratedColumn<int> createdUs = GeneratedColumn<int>(
    'created_us',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedUsMeta = const VerificationMeta(
    'updatedUs',
  );
  @override
  late final GeneratedColumn<int> updatedUs = GeneratedColumn<int>(
    'updated_us',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _versionMeta = const VerificationMeta(
    'version',
  );
  @override
  late final GeneratedColumn<int> version = GeneratedColumn<int>(
    'version',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _modifiedByMeta = const VerificationMeta(
    'modifiedBy',
  );
  @override
  late final GeneratedColumn<String> modifiedBy = GeneratedColumn<String>(
    'modified_by',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deletedMeta = const VerificationMeta(
    'deleted',
  );
  @override
  late final GeneratedColumn<bool> deleted = GeneratedColumn<bool>(
    'deleted',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("deleted" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _weightedMeta = const VerificationMeta(
    'weighted',
  );
  @override
  late final GeneratedColumn<bool> weighted = GeneratedColumn<bool>(
    'weighted',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("weighted" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _scaleMeta = const VerificationMeta('scale');
  @override
  late final GeneratedColumn<int> scale = GeneratedColumn<int>(
    'scale',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(100),
  );
  static const VerificationMeta _showDueMeta = const VerificationMeta(
    'showDue',
  );
  @override
  late final GeneratedColumn<bool> showDue = GeneratedColumn<bool>(
    'show_due',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("show_due" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _startDaysMeta = const VerificationMeta(
    'startDays',
  );
  @override
  late final GeneratedColumn<int> startDays = GeneratedColumn<int>(
    'start_days',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _endDaysMeta = const VerificationMeta(
    'endDays',
  );
  @override
  late final GeneratedColumn<int> endDays = GeneratedColumn<int>(
    'end_days',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _weekStartMeta = const VerificationMeta(
    'weekStart',
  );
  @override
  late final GeneratedColumn<int> weekStart = GeneratedColumn<int>(
    'week_start',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _zoneMeta = const VerificationMeta('zone');
  @override
  late final GeneratedColumn<String> zone = GeneratedColumn<String>(
    'zone',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    createdUs,
    updatedUs,
    version,
    modifiedBy,
    deleted,
    weighted,
    scale,
    showDue,
    startDays,
    endDays,
    weekStart,
    zone,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'preferences';
  @override
  VerificationContext validateIntegrity(
    Insertable<Preference> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('created_us')) {
      context.handle(
        _createdUsMeta,
        createdUs.isAcceptableOrUnknown(data['created_us']!, _createdUsMeta),
      );
    } else if (isInserting) {
      context.missing(_createdUsMeta);
    }
    if (data.containsKey('updated_us')) {
      context.handle(
        _updatedUsMeta,
        updatedUs.isAcceptableOrUnknown(data['updated_us']!, _updatedUsMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedUsMeta);
    }
    if (data.containsKey('version')) {
      context.handle(
        _versionMeta,
        version.isAcceptableOrUnknown(data['version']!, _versionMeta),
      );
    } else if (isInserting) {
      context.missing(_versionMeta);
    }
    if (data.containsKey('modified_by')) {
      context.handle(
        _modifiedByMeta,
        modifiedBy.isAcceptableOrUnknown(data['modified_by']!, _modifiedByMeta),
      );
    } else if (isInserting) {
      context.missing(_modifiedByMeta);
    }
    if (data.containsKey('deleted')) {
      context.handle(
        _deletedMeta,
        deleted.isAcceptableOrUnknown(data['deleted']!, _deletedMeta),
      );
    }
    if (data.containsKey('weighted')) {
      context.handle(
        _weightedMeta,
        weighted.isAcceptableOrUnknown(data['weighted']!, _weightedMeta),
      );
    }
    if (data.containsKey('scale')) {
      context.handle(
        _scaleMeta,
        scale.isAcceptableOrUnknown(data['scale']!, _scaleMeta),
      );
    }
    if (data.containsKey('show_due')) {
      context.handle(
        _showDueMeta,
        showDue.isAcceptableOrUnknown(data['show_due']!, _showDueMeta),
      );
    }
    if (data.containsKey('start_days')) {
      context.handle(
        _startDaysMeta,
        startDays.isAcceptableOrUnknown(data['start_days']!, _startDaysMeta),
      );
    } else if (isInserting) {
      context.missing(_startDaysMeta);
    }
    if (data.containsKey('end_days')) {
      context.handle(
        _endDaysMeta,
        endDays.isAcceptableOrUnknown(data['end_days']!, _endDaysMeta),
      );
    } else if (isInserting) {
      context.missing(_endDaysMeta);
    }
    if (data.containsKey('week_start')) {
      context.handle(
        _weekStartMeta,
        weekStart.isAcceptableOrUnknown(data['week_start']!, _weekStartMeta),
      );
    } else if (isInserting) {
      context.missing(_weekStartMeta);
    }
    if (data.containsKey('zone')) {
      context.handle(
        _zoneMeta,
        zone.isAcceptableOrUnknown(data['zone']!, _zoneMeta),
      );
    } else if (isInserting) {
      context.missing(_zoneMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Preference map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Preference(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      createdUs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_us'],
      )!,
      updatedUs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_us'],
      )!,
      version: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}version'],
      )!,
      modifiedBy: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}modified_by'],
      )!,
      deleted: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}deleted'],
      )!,
      weighted: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}weighted'],
      )!,
      scale: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}scale'],
      )!,
      showDue: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}show_due'],
      )!,
      startDays: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}start_days'],
      )!,
      endDays: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}end_days'],
      )!,
      weekStart: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}week_start'],
      )!,
      zone: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}zone'],
      )!,
    );
  }

  @override
  $PreferencesTable createAlias(String alias) {
    return $PreferencesTable(attachedDatabase, alias);
  }
}

class Preference extends DataClass implements Insertable<Preference> {
  final String id;
  final int createdUs;
  final int updatedUs;
  final int version;
  final String modifiedBy;
  final bool deleted;
  final bool weighted;
  final int scale;
  final bool showDue;
  final int startDays;
  final int endDays;
  final int weekStart;
  final String zone;
  const Preference({
    required this.id,
    required this.createdUs,
    required this.updatedUs,
    required this.version,
    required this.modifiedBy,
    required this.deleted,
    required this.weighted,
    required this.scale,
    required this.showDue,
    required this.startDays,
    required this.endDays,
    required this.weekStart,
    required this.zone,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['created_us'] = Variable<int>(createdUs);
    map['updated_us'] = Variable<int>(updatedUs);
    map['version'] = Variable<int>(version);
    map['modified_by'] = Variable<String>(modifiedBy);
    map['deleted'] = Variable<bool>(deleted);
    map['weighted'] = Variable<bool>(weighted);
    map['scale'] = Variable<int>(scale);
    map['show_due'] = Variable<bool>(showDue);
    map['start_days'] = Variable<int>(startDays);
    map['end_days'] = Variable<int>(endDays);
    map['week_start'] = Variable<int>(weekStart);
    map['zone'] = Variable<String>(zone);
    return map;
  }

  PreferencesCompanion toCompanion(bool nullToAbsent) {
    return PreferencesCompanion(
      id: Value(id),
      createdUs: Value(createdUs),
      updatedUs: Value(updatedUs),
      version: Value(version),
      modifiedBy: Value(modifiedBy),
      deleted: Value(deleted),
      weighted: Value(weighted),
      scale: Value(scale),
      showDue: Value(showDue),
      startDays: Value(startDays),
      endDays: Value(endDays),
      weekStart: Value(weekStart),
      zone: Value(zone),
    );
  }

  factory Preference.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Preference(
      id: serializer.fromJson<String>(json['id']),
      createdUs: serializer.fromJson<int>(json['createdUs']),
      updatedUs: serializer.fromJson<int>(json['updatedUs']),
      version: serializer.fromJson<int>(json['version']),
      modifiedBy: serializer.fromJson<String>(json['modifiedBy']),
      deleted: serializer.fromJson<bool>(json['deleted']),
      weighted: serializer.fromJson<bool>(json['weighted']),
      scale: serializer.fromJson<int>(json['scale']),
      showDue: serializer.fromJson<bool>(json['showDue']),
      startDays: serializer.fromJson<int>(json['startDays']),
      endDays: serializer.fromJson<int>(json['endDays']),
      weekStart: serializer.fromJson<int>(json['weekStart']),
      zone: serializer.fromJson<String>(json['zone']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'createdUs': serializer.toJson<int>(createdUs),
      'updatedUs': serializer.toJson<int>(updatedUs),
      'version': serializer.toJson<int>(version),
      'modifiedBy': serializer.toJson<String>(modifiedBy),
      'deleted': serializer.toJson<bool>(deleted),
      'weighted': serializer.toJson<bool>(weighted),
      'scale': serializer.toJson<int>(scale),
      'showDue': serializer.toJson<bool>(showDue),
      'startDays': serializer.toJson<int>(startDays),
      'endDays': serializer.toJson<int>(endDays),
      'weekStart': serializer.toJson<int>(weekStart),
      'zone': serializer.toJson<String>(zone),
    };
  }

  Preference copyWith({
    String? id,
    int? createdUs,
    int? updatedUs,
    int? version,
    String? modifiedBy,
    bool? deleted,
    bool? weighted,
    int? scale,
    bool? showDue,
    int? startDays,
    int? endDays,
    int? weekStart,
    String? zone,
  }) => Preference(
    id: id ?? this.id,
    createdUs: createdUs ?? this.createdUs,
    updatedUs: updatedUs ?? this.updatedUs,
    version: version ?? this.version,
    modifiedBy: modifiedBy ?? this.modifiedBy,
    deleted: deleted ?? this.deleted,
    weighted: weighted ?? this.weighted,
    scale: scale ?? this.scale,
    showDue: showDue ?? this.showDue,
    startDays: startDays ?? this.startDays,
    endDays: endDays ?? this.endDays,
    weekStart: weekStart ?? this.weekStart,
    zone: zone ?? this.zone,
  );
  Preference copyWithCompanion(PreferencesCompanion data) {
    return Preference(
      id: data.id.present ? data.id.value : this.id,
      createdUs: data.createdUs.present ? data.createdUs.value : this.createdUs,
      updatedUs: data.updatedUs.present ? data.updatedUs.value : this.updatedUs,
      version: data.version.present ? data.version.value : this.version,
      modifiedBy: data.modifiedBy.present
          ? data.modifiedBy.value
          : this.modifiedBy,
      deleted: data.deleted.present ? data.deleted.value : this.deleted,
      weighted: data.weighted.present ? data.weighted.value : this.weighted,
      scale: data.scale.present ? data.scale.value : this.scale,
      showDue: data.showDue.present ? data.showDue.value : this.showDue,
      startDays: data.startDays.present ? data.startDays.value : this.startDays,
      endDays: data.endDays.present ? data.endDays.value : this.endDays,
      weekStart: data.weekStart.present ? data.weekStart.value : this.weekStart,
      zone: data.zone.present ? data.zone.value : this.zone,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Preference(')
          ..write('id: $id, ')
          ..write('createdUs: $createdUs, ')
          ..write('updatedUs: $updatedUs, ')
          ..write('version: $version, ')
          ..write('modifiedBy: $modifiedBy, ')
          ..write('deleted: $deleted, ')
          ..write('weighted: $weighted, ')
          ..write('scale: $scale, ')
          ..write('showDue: $showDue, ')
          ..write('startDays: $startDays, ')
          ..write('endDays: $endDays, ')
          ..write('weekStart: $weekStart, ')
          ..write('zone: $zone')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    createdUs,
    updatedUs,
    version,
    modifiedBy,
    deleted,
    weighted,
    scale,
    showDue,
    startDays,
    endDays,
    weekStart,
    zone,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Preference &&
          other.id == this.id &&
          other.createdUs == this.createdUs &&
          other.updatedUs == this.updatedUs &&
          other.version == this.version &&
          other.modifiedBy == this.modifiedBy &&
          other.deleted == this.deleted &&
          other.weighted == this.weighted &&
          other.scale == this.scale &&
          other.showDue == this.showDue &&
          other.startDays == this.startDays &&
          other.endDays == this.endDays &&
          other.weekStart == this.weekStart &&
          other.zone == this.zone);
}

class PreferencesCompanion extends UpdateCompanion<Preference> {
  final Value<String> id;
  final Value<int> createdUs;
  final Value<int> updatedUs;
  final Value<int> version;
  final Value<String> modifiedBy;
  final Value<bool> deleted;
  final Value<bool> weighted;
  final Value<int> scale;
  final Value<bool> showDue;
  final Value<int> startDays;
  final Value<int> endDays;
  final Value<int> weekStart;
  final Value<String> zone;
  final Value<int> rowid;
  const PreferencesCompanion({
    this.id = const Value.absent(),
    this.createdUs = const Value.absent(),
    this.updatedUs = const Value.absent(),
    this.version = const Value.absent(),
    this.modifiedBy = const Value.absent(),
    this.deleted = const Value.absent(),
    this.weighted = const Value.absent(),
    this.scale = const Value.absent(),
    this.showDue = const Value.absent(),
    this.startDays = const Value.absent(),
    this.endDays = const Value.absent(),
    this.weekStart = const Value.absent(),
    this.zone = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PreferencesCompanion.insert({
    required String id,
    required int createdUs,
    required int updatedUs,
    required int version,
    required String modifiedBy,
    this.deleted = const Value.absent(),
    this.weighted = const Value.absent(),
    this.scale = const Value.absent(),
    this.showDue = const Value.absent(),
    required int startDays,
    required int endDays,
    required int weekStart,
    required String zone,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       createdUs = Value(createdUs),
       updatedUs = Value(updatedUs),
       version = Value(version),
       modifiedBy = Value(modifiedBy),
       startDays = Value(startDays),
       endDays = Value(endDays),
       weekStart = Value(weekStart),
       zone = Value(zone);
  static Insertable<Preference> custom({
    Expression<String>? id,
    Expression<int>? createdUs,
    Expression<int>? updatedUs,
    Expression<int>? version,
    Expression<String>? modifiedBy,
    Expression<bool>? deleted,
    Expression<bool>? weighted,
    Expression<int>? scale,
    Expression<bool>? showDue,
    Expression<int>? startDays,
    Expression<int>? endDays,
    Expression<int>? weekStart,
    Expression<String>? zone,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (createdUs != null) 'created_us': createdUs,
      if (updatedUs != null) 'updated_us': updatedUs,
      if (version != null) 'version': version,
      if (modifiedBy != null) 'modified_by': modifiedBy,
      if (deleted != null) 'deleted': deleted,
      if (weighted != null) 'weighted': weighted,
      if (scale != null) 'scale': scale,
      if (showDue != null) 'show_due': showDue,
      if (startDays != null) 'start_days': startDays,
      if (endDays != null) 'end_days': endDays,
      if (weekStart != null) 'week_start': weekStart,
      if (zone != null) 'zone': zone,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PreferencesCompanion copyWith({
    Value<String>? id,
    Value<int>? createdUs,
    Value<int>? updatedUs,
    Value<int>? version,
    Value<String>? modifiedBy,
    Value<bool>? deleted,
    Value<bool>? weighted,
    Value<int>? scale,
    Value<bool>? showDue,
    Value<int>? startDays,
    Value<int>? endDays,
    Value<int>? weekStart,
    Value<String>? zone,
    Value<int>? rowid,
  }) {
    return PreferencesCompanion(
      id: id ?? this.id,
      createdUs: createdUs ?? this.createdUs,
      updatedUs: updatedUs ?? this.updatedUs,
      version: version ?? this.version,
      modifiedBy: modifiedBy ?? this.modifiedBy,
      deleted: deleted ?? this.deleted,
      weighted: weighted ?? this.weighted,
      scale: scale ?? this.scale,
      showDue: showDue ?? this.showDue,
      startDays: startDays ?? this.startDays,
      endDays: endDays ?? this.endDays,
      weekStart: weekStart ?? this.weekStart,
      zone: zone ?? this.zone,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (createdUs.present) {
      map['created_us'] = Variable<int>(createdUs.value);
    }
    if (updatedUs.present) {
      map['updated_us'] = Variable<int>(updatedUs.value);
    }
    if (version.present) {
      map['version'] = Variable<int>(version.value);
    }
    if (modifiedBy.present) {
      map['modified_by'] = Variable<String>(modifiedBy.value);
    }
    if (deleted.present) {
      map['deleted'] = Variable<bool>(deleted.value);
    }
    if (weighted.present) {
      map['weighted'] = Variable<bool>(weighted.value);
    }
    if (scale.present) {
      map['scale'] = Variable<int>(scale.value);
    }
    if (showDue.present) {
      map['show_due'] = Variable<bool>(showDue.value);
    }
    if (startDays.present) {
      map['start_days'] = Variable<int>(startDays.value);
    }
    if (endDays.present) {
      map['end_days'] = Variable<int>(endDays.value);
    }
    if (weekStart.present) {
      map['week_start'] = Variable<int>(weekStart.value);
    }
    if (zone.present) {
      map['zone'] = Variable<String>(zone.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PreferencesCompanion(')
          ..write('id: $id, ')
          ..write('createdUs: $createdUs, ')
          ..write('updatedUs: $updatedUs, ')
          ..write('version: $version, ')
          ..write('modifiedBy: $modifiedBy, ')
          ..write('deleted: $deleted, ')
          ..write('weighted: $weighted, ')
          ..write('scale: $scale, ')
          ..write('showDue: $showDue, ')
          ..write('startDays: $startDays, ')
          ..write('endDays: $endDays, ')
          ..write('weekStart: $weekStart, ')
          ..write('zone: $zone, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $PlannersTable extends Planners with TableInfo<$PlannersTable, Planner> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PlannersTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdUsMeta = const VerificationMeta(
    'createdUs',
  );
  @override
  late final GeneratedColumn<int> createdUs = GeneratedColumn<int>(
    'created_us',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedUsMeta = const VerificationMeta(
    'updatedUs',
  );
  @override
  late final GeneratedColumn<int> updatedUs = GeneratedColumn<int>(
    'updated_us',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _versionMeta = const VerificationMeta(
    'version',
  );
  @override
  late final GeneratedColumn<int> version = GeneratedColumn<int>(
    'version',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _modifiedByMeta = const VerificationMeta(
    'modifiedBy',
  );
  @override
  late final GeneratedColumn<String> modifiedBy = GeneratedColumn<String>(
    'modified_by',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deletedMeta = const VerificationMeta(
    'deleted',
  );
  @override
  late final GeneratedColumn<bool> deleted = GeneratedColumn<bool>(
    'deleted',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("deleted" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _colorMeta = const VerificationMeta('color');
  @override
  late final GeneratedColumn<int> color = GeneratedColumn<int>(
    'color',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _visibleMeta = const VerificationMeta(
    'visible',
  );
  @override
  late final GeneratedColumn<bool> visible = GeneratedColumn<bool>(
    'visible',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("visible" IN (0, 1))',
    ),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    createdUs,
    updatedUs,
    version,
    modifiedBy,
    deleted,
    name,
    color,
    visible,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'planners';
  @override
  VerificationContext validateIntegrity(
    Insertable<Planner> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('created_us')) {
      context.handle(
        _createdUsMeta,
        createdUs.isAcceptableOrUnknown(data['created_us']!, _createdUsMeta),
      );
    } else if (isInserting) {
      context.missing(_createdUsMeta);
    }
    if (data.containsKey('updated_us')) {
      context.handle(
        _updatedUsMeta,
        updatedUs.isAcceptableOrUnknown(data['updated_us']!, _updatedUsMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedUsMeta);
    }
    if (data.containsKey('version')) {
      context.handle(
        _versionMeta,
        version.isAcceptableOrUnknown(data['version']!, _versionMeta),
      );
    } else if (isInserting) {
      context.missing(_versionMeta);
    }
    if (data.containsKey('modified_by')) {
      context.handle(
        _modifiedByMeta,
        modifiedBy.isAcceptableOrUnknown(data['modified_by']!, _modifiedByMeta),
      );
    } else if (isInserting) {
      context.missing(_modifiedByMeta);
    }
    if (data.containsKey('deleted')) {
      context.handle(
        _deletedMeta,
        deleted.isAcceptableOrUnknown(data['deleted']!, _deletedMeta),
      );
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('color')) {
      context.handle(
        _colorMeta,
        color.isAcceptableOrUnknown(data['color']!, _colorMeta),
      );
    } else if (isInserting) {
      context.missing(_colorMeta);
    }
    if (data.containsKey('visible')) {
      context.handle(
        _visibleMeta,
        visible.isAcceptableOrUnknown(data['visible']!, _visibleMeta),
      );
    } else if (isInserting) {
      context.missing(_visibleMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Planner map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Planner(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      createdUs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_us'],
      )!,
      updatedUs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_us'],
      )!,
      version: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}version'],
      )!,
      modifiedBy: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}modified_by'],
      )!,
      deleted: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}deleted'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      color: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}color'],
      )!,
      visible: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}visible'],
      )!,
    );
  }

  @override
  $PlannersTable createAlias(String alias) {
    return $PlannersTable(attachedDatabase, alias);
  }
}

class Planner extends DataClass implements Insertable<Planner> {
  final String id;
  final int createdUs;
  final int updatedUs;
  final int version;
  final String modifiedBy;
  final bool deleted;
  final String name;
  final int color;
  final bool visible;
  const Planner({
    required this.id,
    required this.createdUs,
    required this.updatedUs,
    required this.version,
    required this.modifiedBy,
    required this.deleted,
    required this.name,
    required this.color,
    required this.visible,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['created_us'] = Variable<int>(createdUs);
    map['updated_us'] = Variable<int>(updatedUs);
    map['version'] = Variable<int>(version);
    map['modified_by'] = Variable<String>(modifiedBy);
    map['deleted'] = Variable<bool>(deleted);
    map['name'] = Variable<String>(name);
    map['color'] = Variable<int>(color);
    map['visible'] = Variable<bool>(visible);
    return map;
  }

  PlannersCompanion toCompanion(bool nullToAbsent) {
    return PlannersCompanion(
      id: Value(id),
      createdUs: Value(createdUs),
      updatedUs: Value(updatedUs),
      version: Value(version),
      modifiedBy: Value(modifiedBy),
      deleted: Value(deleted),
      name: Value(name),
      color: Value(color),
      visible: Value(visible),
    );
  }

  factory Planner.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Planner(
      id: serializer.fromJson<String>(json['id']),
      createdUs: serializer.fromJson<int>(json['createdUs']),
      updatedUs: serializer.fromJson<int>(json['updatedUs']),
      version: serializer.fromJson<int>(json['version']),
      modifiedBy: serializer.fromJson<String>(json['modifiedBy']),
      deleted: serializer.fromJson<bool>(json['deleted']),
      name: serializer.fromJson<String>(json['name']),
      color: serializer.fromJson<int>(json['color']),
      visible: serializer.fromJson<bool>(json['visible']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'createdUs': serializer.toJson<int>(createdUs),
      'updatedUs': serializer.toJson<int>(updatedUs),
      'version': serializer.toJson<int>(version),
      'modifiedBy': serializer.toJson<String>(modifiedBy),
      'deleted': serializer.toJson<bool>(deleted),
      'name': serializer.toJson<String>(name),
      'color': serializer.toJson<int>(color),
      'visible': serializer.toJson<bool>(visible),
    };
  }

  Planner copyWith({
    String? id,
    int? createdUs,
    int? updatedUs,
    int? version,
    String? modifiedBy,
    bool? deleted,
    String? name,
    int? color,
    bool? visible,
  }) => Planner(
    id: id ?? this.id,
    createdUs: createdUs ?? this.createdUs,
    updatedUs: updatedUs ?? this.updatedUs,
    version: version ?? this.version,
    modifiedBy: modifiedBy ?? this.modifiedBy,
    deleted: deleted ?? this.deleted,
    name: name ?? this.name,
    color: color ?? this.color,
    visible: visible ?? this.visible,
  );
  Planner copyWithCompanion(PlannersCompanion data) {
    return Planner(
      id: data.id.present ? data.id.value : this.id,
      createdUs: data.createdUs.present ? data.createdUs.value : this.createdUs,
      updatedUs: data.updatedUs.present ? data.updatedUs.value : this.updatedUs,
      version: data.version.present ? data.version.value : this.version,
      modifiedBy: data.modifiedBy.present
          ? data.modifiedBy.value
          : this.modifiedBy,
      deleted: data.deleted.present ? data.deleted.value : this.deleted,
      name: data.name.present ? data.name.value : this.name,
      color: data.color.present ? data.color.value : this.color,
      visible: data.visible.present ? data.visible.value : this.visible,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Planner(')
          ..write('id: $id, ')
          ..write('createdUs: $createdUs, ')
          ..write('updatedUs: $updatedUs, ')
          ..write('version: $version, ')
          ..write('modifiedBy: $modifiedBy, ')
          ..write('deleted: $deleted, ')
          ..write('name: $name, ')
          ..write('color: $color, ')
          ..write('visible: $visible')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    createdUs,
    updatedUs,
    version,
    modifiedBy,
    deleted,
    name,
    color,
    visible,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Planner &&
          other.id == this.id &&
          other.createdUs == this.createdUs &&
          other.updatedUs == this.updatedUs &&
          other.version == this.version &&
          other.modifiedBy == this.modifiedBy &&
          other.deleted == this.deleted &&
          other.name == this.name &&
          other.color == this.color &&
          other.visible == this.visible);
}

class PlannersCompanion extends UpdateCompanion<Planner> {
  final Value<String> id;
  final Value<int> createdUs;
  final Value<int> updatedUs;
  final Value<int> version;
  final Value<String> modifiedBy;
  final Value<bool> deleted;
  final Value<String> name;
  final Value<int> color;
  final Value<bool> visible;
  final Value<int> rowid;
  const PlannersCompanion({
    this.id = const Value.absent(),
    this.createdUs = const Value.absent(),
    this.updatedUs = const Value.absent(),
    this.version = const Value.absent(),
    this.modifiedBy = const Value.absent(),
    this.deleted = const Value.absent(),
    this.name = const Value.absent(),
    this.color = const Value.absent(),
    this.visible = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PlannersCompanion.insert({
    required String id,
    required int createdUs,
    required int updatedUs,
    required int version,
    required String modifiedBy,
    this.deleted = const Value.absent(),
    required String name,
    required int color,
    required bool visible,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       createdUs = Value(createdUs),
       updatedUs = Value(updatedUs),
       version = Value(version),
       modifiedBy = Value(modifiedBy),
       name = Value(name),
       color = Value(color),
       visible = Value(visible);
  static Insertable<Planner> custom({
    Expression<String>? id,
    Expression<int>? createdUs,
    Expression<int>? updatedUs,
    Expression<int>? version,
    Expression<String>? modifiedBy,
    Expression<bool>? deleted,
    Expression<String>? name,
    Expression<int>? color,
    Expression<bool>? visible,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (createdUs != null) 'created_us': createdUs,
      if (updatedUs != null) 'updated_us': updatedUs,
      if (version != null) 'version': version,
      if (modifiedBy != null) 'modified_by': modifiedBy,
      if (deleted != null) 'deleted': deleted,
      if (name != null) 'name': name,
      if (color != null) 'color': color,
      if (visible != null) 'visible': visible,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PlannersCompanion copyWith({
    Value<String>? id,
    Value<int>? createdUs,
    Value<int>? updatedUs,
    Value<int>? version,
    Value<String>? modifiedBy,
    Value<bool>? deleted,
    Value<String>? name,
    Value<int>? color,
    Value<bool>? visible,
    Value<int>? rowid,
  }) {
    return PlannersCompanion(
      id: id ?? this.id,
      createdUs: createdUs ?? this.createdUs,
      updatedUs: updatedUs ?? this.updatedUs,
      version: version ?? this.version,
      modifiedBy: modifiedBy ?? this.modifiedBy,
      deleted: deleted ?? this.deleted,
      name: name ?? this.name,
      color: color ?? this.color,
      visible: visible ?? this.visible,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (createdUs.present) {
      map['created_us'] = Variable<int>(createdUs.value);
    }
    if (updatedUs.present) {
      map['updated_us'] = Variable<int>(updatedUs.value);
    }
    if (version.present) {
      map['version'] = Variable<int>(version.value);
    }
    if (modifiedBy.present) {
      map['modified_by'] = Variable<String>(modifiedBy.value);
    }
    if (deleted.present) {
      map['deleted'] = Variable<bool>(deleted.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (color.present) {
      map['color'] = Variable<int>(color.value);
    }
    if (visible.present) {
      map['visible'] = Variable<bool>(visible.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PlannersCompanion(')
          ..write('id: $id, ')
          ..write('createdUs: $createdUs, ')
          ..write('updatedUs: $updatedUs, ')
          ..write('version: $version, ')
          ..write('modifiedBy: $modifiedBy, ')
          ..write('deleted: $deleted, ')
          ..write('name: $name, ')
          ..write('color: $color, ')
          ..write('visible: $visible, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $AppointmentsTable extends Appointments
    with TableInfo<$AppointmentsTable, Appointment> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AppointmentsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdUsMeta = const VerificationMeta(
    'createdUs',
  );
  @override
  late final GeneratedColumn<int> createdUs = GeneratedColumn<int>(
    'created_us',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedUsMeta = const VerificationMeta(
    'updatedUs',
  );
  @override
  late final GeneratedColumn<int> updatedUs = GeneratedColumn<int>(
    'updated_us',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _versionMeta = const VerificationMeta(
    'version',
  );
  @override
  late final GeneratedColumn<int> version = GeneratedColumn<int>(
    'version',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _modifiedByMeta = const VerificationMeta(
    'modifiedBy',
  );
  @override
  late final GeneratedColumn<String> modifiedBy = GeneratedColumn<String>(
    'modified_by',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deletedMeta = const VerificationMeta(
    'deleted',
  );
  @override
  late final GeneratedColumn<bool> deleted = GeneratedColumn<bool>(
    'deleted',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("deleted" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _calendarIdMeta = const VerificationMeta(
    'calendarId',
  );
  @override
  late final GeneratedColumn<String> calendarId = GeneratedColumn<String>(
    'calendar_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES planners (id)',
    ),
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _startsMeta = const VerificationMeta('starts');
  @override
  late final GeneratedColumn<String> starts = GeneratedColumn<String>(
    'starts',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _endsMeta = const VerificationMeta('ends');
  @override
  late final GeneratedColumn<String> ends = GeneratedColumn<String>(
    'ends',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _zoneMeta = const VerificationMeta('zone');
  @override
  late final GeneratedColumn<String> zone = GeneratedColumn<String>(
    'zone',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _allDayMeta = const VerificationMeta('allDay');
  @override
  late final GeneratedColumn<bool> allDay = GeneratedColumn<bool>(
    'all_day',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("all_day" IN (0, 1))',
    ),
  );
  static const VerificationMeta _locationMeta = const VerificationMeta(
    'location',
  );
  @override
  late final GeneratedColumn<String> location = GeneratedColumn<String>(
    'location',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _notesMeta = const VerificationMeta('notes');
  @override
  late final GeneratedColumn<String> notes = GeneratedColumn<String>(
    'notes',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _colorMeta = const VerificationMeta('color');
  @override
  late final GeneratedColumn<int> color = GeneratedColumn<int>(
    'color',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _taskIdMeta = const VerificationMeta('taskId');
  @override
  late final GeneratedColumn<String> taskId = GeneratedColumn<String>(
    'task_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES tasks (id)',
    ),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    createdUs,
    updatedUs,
    version,
    modifiedBy,
    deleted,
    calendarId,
    title,
    starts,
    ends,
    zone,
    allDay,
    location,
    notes,
    color,
    taskId,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'appointments';
  @override
  VerificationContext validateIntegrity(
    Insertable<Appointment> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('created_us')) {
      context.handle(
        _createdUsMeta,
        createdUs.isAcceptableOrUnknown(data['created_us']!, _createdUsMeta),
      );
    } else if (isInserting) {
      context.missing(_createdUsMeta);
    }
    if (data.containsKey('updated_us')) {
      context.handle(
        _updatedUsMeta,
        updatedUs.isAcceptableOrUnknown(data['updated_us']!, _updatedUsMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedUsMeta);
    }
    if (data.containsKey('version')) {
      context.handle(
        _versionMeta,
        version.isAcceptableOrUnknown(data['version']!, _versionMeta),
      );
    } else if (isInserting) {
      context.missing(_versionMeta);
    }
    if (data.containsKey('modified_by')) {
      context.handle(
        _modifiedByMeta,
        modifiedBy.isAcceptableOrUnknown(data['modified_by']!, _modifiedByMeta),
      );
    } else if (isInserting) {
      context.missing(_modifiedByMeta);
    }
    if (data.containsKey('deleted')) {
      context.handle(
        _deletedMeta,
        deleted.isAcceptableOrUnknown(data['deleted']!, _deletedMeta),
      );
    }
    if (data.containsKey('calendar_id')) {
      context.handle(
        _calendarIdMeta,
        calendarId.isAcceptableOrUnknown(data['calendar_id']!, _calendarIdMeta),
      );
    } else if (isInserting) {
      context.missing(_calendarIdMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('starts')) {
      context.handle(
        _startsMeta,
        starts.isAcceptableOrUnknown(data['starts']!, _startsMeta),
      );
    } else if (isInserting) {
      context.missing(_startsMeta);
    }
    if (data.containsKey('ends')) {
      context.handle(
        _endsMeta,
        ends.isAcceptableOrUnknown(data['ends']!, _endsMeta),
      );
    } else if (isInserting) {
      context.missing(_endsMeta);
    }
    if (data.containsKey('zone')) {
      context.handle(
        _zoneMeta,
        zone.isAcceptableOrUnknown(data['zone']!, _zoneMeta),
      );
    } else if (isInserting) {
      context.missing(_zoneMeta);
    }
    if (data.containsKey('all_day')) {
      context.handle(
        _allDayMeta,
        allDay.isAcceptableOrUnknown(data['all_day']!, _allDayMeta),
      );
    } else if (isInserting) {
      context.missing(_allDayMeta);
    }
    if (data.containsKey('location')) {
      context.handle(
        _locationMeta,
        location.isAcceptableOrUnknown(data['location']!, _locationMeta),
      );
    } else if (isInserting) {
      context.missing(_locationMeta);
    }
    if (data.containsKey('notes')) {
      context.handle(
        _notesMeta,
        notes.isAcceptableOrUnknown(data['notes']!, _notesMeta),
      );
    } else if (isInserting) {
      context.missing(_notesMeta);
    }
    if (data.containsKey('color')) {
      context.handle(
        _colorMeta,
        color.isAcceptableOrUnknown(data['color']!, _colorMeta),
      );
    }
    if (data.containsKey('task_id')) {
      context.handle(
        _taskIdMeta,
        taskId.isAcceptableOrUnknown(data['task_id']!, _taskIdMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Appointment map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Appointment(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      createdUs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_us'],
      )!,
      updatedUs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_us'],
      )!,
      version: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}version'],
      )!,
      modifiedBy: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}modified_by'],
      )!,
      deleted: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}deleted'],
      )!,
      calendarId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}calendar_id'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      starts: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}starts'],
      )!,
      ends: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}ends'],
      )!,
      zone: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}zone'],
      )!,
      allDay: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}all_day'],
      )!,
      location: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}location'],
      )!,
      notes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notes'],
      )!,
      color: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}color'],
      ),
      taskId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}task_id'],
      ),
    );
  }

  @override
  $AppointmentsTable createAlias(String alias) {
    return $AppointmentsTable(attachedDatabase, alias);
  }
}

class Appointment extends DataClass implements Insertable<Appointment> {
  final String id;
  final int createdUs;
  final int updatedUs;
  final int version;
  final String modifiedBy;
  final bool deleted;
  final String calendarId;
  final String title;
  final String starts;
  final String ends;
  final String zone;
  final bool allDay;
  final String location;
  final String notes;
  final int? color;
  final String? taskId;
  const Appointment({
    required this.id,
    required this.createdUs,
    required this.updatedUs,
    required this.version,
    required this.modifiedBy,
    required this.deleted,
    required this.calendarId,
    required this.title,
    required this.starts,
    required this.ends,
    required this.zone,
    required this.allDay,
    required this.location,
    required this.notes,
    this.color,
    this.taskId,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['created_us'] = Variable<int>(createdUs);
    map['updated_us'] = Variable<int>(updatedUs);
    map['version'] = Variable<int>(version);
    map['modified_by'] = Variable<String>(modifiedBy);
    map['deleted'] = Variable<bool>(deleted);
    map['calendar_id'] = Variable<String>(calendarId);
    map['title'] = Variable<String>(title);
    map['starts'] = Variable<String>(starts);
    map['ends'] = Variable<String>(ends);
    map['zone'] = Variable<String>(zone);
    map['all_day'] = Variable<bool>(allDay);
    map['location'] = Variable<String>(location);
    map['notes'] = Variable<String>(notes);
    if (!nullToAbsent || color != null) {
      map['color'] = Variable<int>(color);
    }
    if (!nullToAbsent || taskId != null) {
      map['task_id'] = Variable<String>(taskId);
    }
    return map;
  }

  AppointmentsCompanion toCompanion(bool nullToAbsent) {
    return AppointmentsCompanion(
      id: Value(id),
      createdUs: Value(createdUs),
      updatedUs: Value(updatedUs),
      version: Value(version),
      modifiedBy: Value(modifiedBy),
      deleted: Value(deleted),
      calendarId: Value(calendarId),
      title: Value(title),
      starts: Value(starts),
      ends: Value(ends),
      zone: Value(zone),
      allDay: Value(allDay),
      location: Value(location),
      notes: Value(notes),
      color: color == null && nullToAbsent
          ? const Value.absent()
          : Value(color),
      taskId: taskId == null && nullToAbsent
          ? const Value.absent()
          : Value(taskId),
    );
  }

  factory Appointment.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Appointment(
      id: serializer.fromJson<String>(json['id']),
      createdUs: serializer.fromJson<int>(json['createdUs']),
      updatedUs: serializer.fromJson<int>(json['updatedUs']),
      version: serializer.fromJson<int>(json['version']),
      modifiedBy: serializer.fromJson<String>(json['modifiedBy']),
      deleted: serializer.fromJson<bool>(json['deleted']),
      calendarId: serializer.fromJson<String>(json['calendarId']),
      title: serializer.fromJson<String>(json['title']),
      starts: serializer.fromJson<String>(json['starts']),
      ends: serializer.fromJson<String>(json['ends']),
      zone: serializer.fromJson<String>(json['zone']),
      allDay: serializer.fromJson<bool>(json['allDay']),
      location: serializer.fromJson<String>(json['location']),
      notes: serializer.fromJson<String>(json['notes']),
      color: serializer.fromJson<int?>(json['color']),
      taskId: serializer.fromJson<String?>(json['taskId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'createdUs': serializer.toJson<int>(createdUs),
      'updatedUs': serializer.toJson<int>(updatedUs),
      'version': serializer.toJson<int>(version),
      'modifiedBy': serializer.toJson<String>(modifiedBy),
      'deleted': serializer.toJson<bool>(deleted),
      'calendarId': serializer.toJson<String>(calendarId),
      'title': serializer.toJson<String>(title),
      'starts': serializer.toJson<String>(starts),
      'ends': serializer.toJson<String>(ends),
      'zone': serializer.toJson<String>(zone),
      'allDay': serializer.toJson<bool>(allDay),
      'location': serializer.toJson<String>(location),
      'notes': serializer.toJson<String>(notes),
      'color': serializer.toJson<int?>(color),
      'taskId': serializer.toJson<String?>(taskId),
    };
  }

  Appointment copyWith({
    String? id,
    int? createdUs,
    int? updatedUs,
    int? version,
    String? modifiedBy,
    bool? deleted,
    String? calendarId,
    String? title,
    String? starts,
    String? ends,
    String? zone,
    bool? allDay,
    String? location,
    String? notes,
    Value<int?> color = const Value.absent(),
    Value<String?> taskId = const Value.absent(),
  }) => Appointment(
    id: id ?? this.id,
    createdUs: createdUs ?? this.createdUs,
    updatedUs: updatedUs ?? this.updatedUs,
    version: version ?? this.version,
    modifiedBy: modifiedBy ?? this.modifiedBy,
    deleted: deleted ?? this.deleted,
    calendarId: calendarId ?? this.calendarId,
    title: title ?? this.title,
    starts: starts ?? this.starts,
    ends: ends ?? this.ends,
    zone: zone ?? this.zone,
    allDay: allDay ?? this.allDay,
    location: location ?? this.location,
    notes: notes ?? this.notes,
    color: color.present ? color.value : this.color,
    taskId: taskId.present ? taskId.value : this.taskId,
  );
  Appointment copyWithCompanion(AppointmentsCompanion data) {
    return Appointment(
      id: data.id.present ? data.id.value : this.id,
      createdUs: data.createdUs.present ? data.createdUs.value : this.createdUs,
      updatedUs: data.updatedUs.present ? data.updatedUs.value : this.updatedUs,
      version: data.version.present ? data.version.value : this.version,
      modifiedBy: data.modifiedBy.present
          ? data.modifiedBy.value
          : this.modifiedBy,
      deleted: data.deleted.present ? data.deleted.value : this.deleted,
      calendarId: data.calendarId.present
          ? data.calendarId.value
          : this.calendarId,
      title: data.title.present ? data.title.value : this.title,
      starts: data.starts.present ? data.starts.value : this.starts,
      ends: data.ends.present ? data.ends.value : this.ends,
      zone: data.zone.present ? data.zone.value : this.zone,
      allDay: data.allDay.present ? data.allDay.value : this.allDay,
      location: data.location.present ? data.location.value : this.location,
      notes: data.notes.present ? data.notes.value : this.notes,
      color: data.color.present ? data.color.value : this.color,
      taskId: data.taskId.present ? data.taskId.value : this.taskId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Appointment(')
          ..write('id: $id, ')
          ..write('createdUs: $createdUs, ')
          ..write('updatedUs: $updatedUs, ')
          ..write('version: $version, ')
          ..write('modifiedBy: $modifiedBy, ')
          ..write('deleted: $deleted, ')
          ..write('calendarId: $calendarId, ')
          ..write('title: $title, ')
          ..write('starts: $starts, ')
          ..write('ends: $ends, ')
          ..write('zone: $zone, ')
          ..write('allDay: $allDay, ')
          ..write('location: $location, ')
          ..write('notes: $notes, ')
          ..write('color: $color, ')
          ..write('taskId: $taskId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    createdUs,
    updatedUs,
    version,
    modifiedBy,
    deleted,
    calendarId,
    title,
    starts,
    ends,
    zone,
    allDay,
    location,
    notes,
    color,
    taskId,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Appointment &&
          other.id == this.id &&
          other.createdUs == this.createdUs &&
          other.updatedUs == this.updatedUs &&
          other.version == this.version &&
          other.modifiedBy == this.modifiedBy &&
          other.deleted == this.deleted &&
          other.calendarId == this.calendarId &&
          other.title == this.title &&
          other.starts == this.starts &&
          other.ends == this.ends &&
          other.zone == this.zone &&
          other.allDay == this.allDay &&
          other.location == this.location &&
          other.notes == this.notes &&
          other.color == this.color &&
          other.taskId == this.taskId);
}

class AppointmentsCompanion extends UpdateCompanion<Appointment> {
  final Value<String> id;
  final Value<int> createdUs;
  final Value<int> updatedUs;
  final Value<int> version;
  final Value<String> modifiedBy;
  final Value<bool> deleted;
  final Value<String> calendarId;
  final Value<String> title;
  final Value<String> starts;
  final Value<String> ends;
  final Value<String> zone;
  final Value<bool> allDay;
  final Value<String> location;
  final Value<String> notes;
  final Value<int?> color;
  final Value<String?> taskId;
  final Value<int> rowid;
  const AppointmentsCompanion({
    this.id = const Value.absent(),
    this.createdUs = const Value.absent(),
    this.updatedUs = const Value.absent(),
    this.version = const Value.absent(),
    this.modifiedBy = const Value.absent(),
    this.deleted = const Value.absent(),
    this.calendarId = const Value.absent(),
    this.title = const Value.absent(),
    this.starts = const Value.absent(),
    this.ends = const Value.absent(),
    this.zone = const Value.absent(),
    this.allDay = const Value.absent(),
    this.location = const Value.absent(),
    this.notes = const Value.absent(),
    this.color = const Value.absent(),
    this.taskId = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AppointmentsCompanion.insert({
    required String id,
    required int createdUs,
    required int updatedUs,
    required int version,
    required String modifiedBy,
    this.deleted = const Value.absent(),
    required String calendarId,
    required String title,
    required String starts,
    required String ends,
    required String zone,
    required bool allDay,
    required String location,
    required String notes,
    this.color = const Value.absent(),
    this.taskId = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       createdUs = Value(createdUs),
       updatedUs = Value(updatedUs),
       version = Value(version),
       modifiedBy = Value(modifiedBy),
       calendarId = Value(calendarId),
       title = Value(title),
       starts = Value(starts),
       ends = Value(ends),
       zone = Value(zone),
       allDay = Value(allDay),
       location = Value(location),
       notes = Value(notes);
  static Insertable<Appointment> custom({
    Expression<String>? id,
    Expression<int>? createdUs,
    Expression<int>? updatedUs,
    Expression<int>? version,
    Expression<String>? modifiedBy,
    Expression<bool>? deleted,
    Expression<String>? calendarId,
    Expression<String>? title,
    Expression<String>? starts,
    Expression<String>? ends,
    Expression<String>? zone,
    Expression<bool>? allDay,
    Expression<String>? location,
    Expression<String>? notes,
    Expression<int>? color,
    Expression<String>? taskId,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (createdUs != null) 'created_us': createdUs,
      if (updatedUs != null) 'updated_us': updatedUs,
      if (version != null) 'version': version,
      if (modifiedBy != null) 'modified_by': modifiedBy,
      if (deleted != null) 'deleted': deleted,
      if (calendarId != null) 'calendar_id': calendarId,
      if (title != null) 'title': title,
      if (starts != null) 'starts': starts,
      if (ends != null) 'ends': ends,
      if (zone != null) 'zone': zone,
      if (allDay != null) 'all_day': allDay,
      if (location != null) 'location': location,
      if (notes != null) 'notes': notes,
      if (color != null) 'color': color,
      if (taskId != null) 'task_id': taskId,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AppointmentsCompanion copyWith({
    Value<String>? id,
    Value<int>? createdUs,
    Value<int>? updatedUs,
    Value<int>? version,
    Value<String>? modifiedBy,
    Value<bool>? deleted,
    Value<String>? calendarId,
    Value<String>? title,
    Value<String>? starts,
    Value<String>? ends,
    Value<String>? zone,
    Value<bool>? allDay,
    Value<String>? location,
    Value<String>? notes,
    Value<int?>? color,
    Value<String?>? taskId,
    Value<int>? rowid,
  }) {
    return AppointmentsCompanion(
      id: id ?? this.id,
      createdUs: createdUs ?? this.createdUs,
      updatedUs: updatedUs ?? this.updatedUs,
      version: version ?? this.version,
      modifiedBy: modifiedBy ?? this.modifiedBy,
      deleted: deleted ?? this.deleted,
      calendarId: calendarId ?? this.calendarId,
      title: title ?? this.title,
      starts: starts ?? this.starts,
      ends: ends ?? this.ends,
      zone: zone ?? this.zone,
      allDay: allDay ?? this.allDay,
      location: location ?? this.location,
      notes: notes ?? this.notes,
      color: color ?? this.color,
      taskId: taskId ?? this.taskId,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (createdUs.present) {
      map['created_us'] = Variable<int>(createdUs.value);
    }
    if (updatedUs.present) {
      map['updated_us'] = Variable<int>(updatedUs.value);
    }
    if (version.present) {
      map['version'] = Variable<int>(version.value);
    }
    if (modifiedBy.present) {
      map['modified_by'] = Variable<String>(modifiedBy.value);
    }
    if (deleted.present) {
      map['deleted'] = Variable<bool>(deleted.value);
    }
    if (calendarId.present) {
      map['calendar_id'] = Variable<String>(calendarId.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (starts.present) {
      map['starts'] = Variable<String>(starts.value);
    }
    if (ends.present) {
      map['ends'] = Variable<String>(ends.value);
    }
    if (zone.present) {
      map['zone'] = Variable<String>(zone.value);
    }
    if (allDay.present) {
      map['all_day'] = Variable<bool>(allDay.value);
    }
    if (location.present) {
      map['location'] = Variable<String>(location.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    if (color.present) {
      map['color'] = Variable<int>(color.value);
    }
    if (taskId.present) {
      map['task_id'] = Variable<String>(taskId.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AppointmentsCompanion(')
          ..write('id: $id, ')
          ..write('createdUs: $createdUs, ')
          ..write('updatedUs: $updatedUs, ')
          ..write('version: $version, ')
          ..write('modifiedBy: $modifiedBy, ')
          ..write('deleted: $deleted, ')
          ..write('calendarId: $calendarId, ')
          ..write('title: $title, ')
          ..write('starts: $starts, ')
          ..write('ends: $ends, ')
          ..write('zone: $zone, ')
          ..write('allDay: $allDay, ')
          ..write('location: $location, ')
          ..write('notes: $notes, ')
          ..write('color: $color, ')
          ..write('taskId: $taskId, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $MilestonesTable extends Milestones
    with TableInfo<$MilestonesTable, Milestone> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $MilestonesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdUsMeta = const VerificationMeta(
    'createdUs',
  );
  @override
  late final GeneratedColumn<int> createdUs = GeneratedColumn<int>(
    'created_us',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedUsMeta = const VerificationMeta(
    'updatedUs',
  );
  @override
  late final GeneratedColumn<int> updatedUs = GeneratedColumn<int>(
    'updated_us',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _versionMeta = const VerificationMeta(
    'version',
  );
  @override
  late final GeneratedColumn<int> version = GeneratedColumn<int>(
    'version',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _modifiedByMeta = const VerificationMeta(
    'modifiedBy',
  );
  @override
  late final GeneratedColumn<String> modifiedBy = GeneratedColumn<String>(
    'modified_by',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deletedMeta = const VerificationMeta(
    'deleted',
  );
  @override
  late final GeneratedColumn<bool> deleted = GeneratedColumn<bool>(
    'deleted',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("deleted" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _eventIdMeta = const VerificationMeta(
    'eventId',
  );
  @override
  late final GeneratedColumn<String> eventId = GeneratedColumn<String>(
    'event_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES appointments (id)',
    ),
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _targetMeta = const VerificationMeta('target');
  @override
  late final GeneratedColumn<String> target = GeneratedColumn<String>(
    'target',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _taskIdMeta = const VerificationMeta('taskId');
  @override
  late final GeneratedColumn<String> taskId = GeneratedColumn<String>(
    'task_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES tasks (id)',
    ),
  );
  static const VerificationMeta _notesMeta = const VerificationMeta('notes');
  @override
  late final GeneratedColumn<String> notes = GeneratedColumn<String>(
    'notes',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _colorMeta = const VerificationMeta('color');
  @override
  late final GeneratedColumn<int> color = GeneratedColumn<int>(
    'color',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _pinnedMeta = const VerificationMeta('pinned');
  @override
  late final GeneratedColumn<bool> pinned = GeneratedColumn<bool>(
    'pinned',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("pinned" IN (0, 1))',
    ),
  );
  static const VerificationMeta _annualMeta = const VerificationMeta('annual');
  @override
  late final GeneratedColumn<bool> annual = GeneratedColumn<bool>(
    'annual',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("annual" IN (0, 1))',
    ),
  );
  static const VerificationMeta _archivedUsMeta = const VerificationMeta(
    'archivedUs',
  );
  @override
  late final GeneratedColumn<int> archivedUs = GeneratedColumn<int>(
    'archived_us',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    createdUs,
    updatedUs,
    version,
    modifiedBy,
    deleted,
    eventId,
    name,
    target,
    taskId,
    notes,
    color,
    pinned,
    annual,
    archivedUs,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'milestones';
  @override
  VerificationContext validateIntegrity(
    Insertable<Milestone> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('created_us')) {
      context.handle(
        _createdUsMeta,
        createdUs.isAcceptableOrUnknown(data['created_us']!, _createdUsMeta),
      );
    } else if (isInserting) {
      context.missing(_createdUsMeta);
    }
    if (data.containsKey('updated_us')) {
      context.handle(
        _updatedUsMeta,
        updatedUs.isAcceptableOrUnknown(data['updated_us']!, _updatedUsMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedUsMeta);
    }
    if (data.containsKey('version')) {
      context.handle(
        _versionMeta,
        version.isAcceptableOrUnknown(data['version']!, _versionMeta),
      );
    } else if (isInserting) {
      context.missing(_versionMeta);
    }
    if (data.containsKey('modified_by')) {
      context.handle(
        _modifiedByMeta,
        modifiedBy.isAcceptableOrUnknown(data['modified_by']!, _modifiedByMeta),
      );
    } else if (isInserting) {
      context.missing(_modifiedByMeta);
    }
    if (data.containsKey('deleted')) {
      context.handle(
        _deletedMeta,
        deleted.isAcceptableOrUnknown(data['deleted']!, _deletedMeta),
      );
    }
    if (data.containsKey('event_id')) {
      context.handle(
        _eventIdMeta,
        eventId.isAcceptableOrUnknown(data['event_id']!, _eventIdMeta),
      );
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('target')) {
      context.handle(
        _targetMeta,
        target.isAcceptableOrUnknown(data['target']!, _targetMeta),
      );
    }
    if (data.containsKey('task_id')) {
      context.handle(
        _taskIdMeta,
        taskId.isAcceptableOrUnknown(data['task_id']!, _taskIdMeta),
      );
    }
    if (data.containsKey('notes')) {
      context.handle(
        _notesMeta,
        notes.isAcceptableOrUnknown(data['notes']!, _notesMeta),
      );
    } else if (isInserting) {
      context.missing(_notesMeta);
    }
    if (data.containsKey('color')) {
      context.handle(
        _colorMeta,
        color.isAcceptableOrUnknown(data['color']!, _colorMeta),
      );
    } else if (isInserting) {
      context.missing(_colorMeta);
    }
    if (data.containsKey('pinned')) {
      context.handle(
        _pinnedMeta,
        pinned.isAcceptableOrUnknown(data['pinned']!, _pinnedMeta),
      );
    } else if (isInserting) {
      context.missing(_pinnedMeta);
    }
    if (data.containsKey('annual')) {
      context.handle(
        _annualMeta,
        annual.isAcceptableOrUnknown(data['annual']!, _annualMeta),
      );
    } else if (isInserting) {
      context.missing(_annualMeta);
    }
    if (data.containsKey('archived_us')) {
      context.handle(
        _archivedUsMeta,
        archivedUs.isAcceptableOrUnknown(data['archived_us']!, _archivedUsMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Milestone map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Milestone(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      createdUs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_us'],
      )!,
      updatedUs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_us'],
      )!,
      version: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}version'],
      )!,
      modifiedBy: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}modified_by'],
      )!,
      deleted: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}deleted'],
      )!,
      eventId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}event_id'],
      ),
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      target: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}target'],
      ),
      taskId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}task_id'],
      ),
      notes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notes'],
      )!,
      color: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}color'],
      )!,
      pinned: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}pinned'],
      )!,
      annual: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}annual'],
      )!,
      archivedUs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}archived_us'],
      ),
    );
  }

  @override
  $MilestonesTable createAlias(String alias) {
    return $MilestonesTable(attachedDatabase, alias);
  }
}

class Milestone extends DataClass implements Insertable<Milestone> {
  final String id;
  final int createdUs;
  final int updatedUs;
  final int version;
  final String modifiedBy;
  final bool deleted;
  final String? eventId;
  final String name;
  final String? target;
  final String? taskId;
  final String notes;
  final int color;
  final bool pinned;
  final bool annual;
  final int? archivedUs;
  const Milestone({
    required this.id,
    required this.createdUs,
    required this.updatedUs,
    required this.version,
    required this.modifiedBy,
    required this.deleted,
    this.eventId,
    required this.name,
    this.target,
    this.taskId,
    required this.notes,
    required this.color,
    required this.pinned,
    required this.annual,
    this.archivedUs,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['created_us'] = Variable<int>(createdUs);
    map['updated_us'] = Variable<int>(updatedUs);
    map['version'] = Variable<int>(version);
    map['modified_by'] = Variable<String>(modifiedBy);
    map['deleted'] = Variable<bool>(deleted);
    if (!nullToAbsent || eventId != null) {
      map['event_id'] = Variable<String>(eventId);
    }
    map['name'] = Variable<String>(name);
    if (!nullToAbsent || target != null) {
      map['target'] = Variable<String>(target);
    }
    if (!nullToAbsent || taskId != null) {
      map['task_id'] = Variable<String>(taskId);
    }
    map['notes'] = Variable<String>(notes);
    map['color'] = Variable<int>(color);
    map['pinned'] = Variable<bool>(pinned);
    map['annual'] = Variable<bool>(annual);
    if (!nullToAbsent || archivedUs != null) {
      map['archived_us'] = Variable<int>(archivedUs);
    }
    return map;
  }

  MilestonesCompanion toCompanion(bool nullToAbsent) {
    return MilestonesCompanion(
      id: Value(id),
      createdUs: Value(createdUs),
      updatedUs: Value(updatedUs),
      version: Value(version),
      modifiedBy: Value(modifiedBy),
      deleted: Value(deleted),
      eventId: eventId == null && nullToAbsent
          ? const Value.absent()
          : Value(eventId),
      name: Value(name),
      target: target == null && nullToAbsent
          ? const Value.absent()
          : Value(target),
      taskId: taskId == null && nullToAbsent
          ? const Value.absent()
          : Value(taskId),
      notes: Value(notes),
      color: Value(color),
      pinned: Value(pinned),
      annual: Value(annual),
      archivedUs: archivedUs == null && nullToAbsent
          ? const Value.absent()
          : Value(archivedUs),
    );
  }

  factory Milestone.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Milestone(
      id: serializer.fromJson<String>(json['id']),
      createdUs: serializer.fromJson<int>(json['createdUs']),
      updatedUs: serializer.fromJson<int>(json['updatedUs']),
      version: serializer.fromJson<int>(json['version']),
      modifiedBy: serializer.fromJson<String>(json['modifiedBy']),
      deleted: serializer.fromJson<bool>(json['deleted']),
      eventId: serializer.fromJson<String?>(json['eventId']),
      name: serializer.fromJson<String>(json['name']),
      target: serializer.fromJson<String?>(json['target']),
      taskId: serializer.fromJson<String?>(json['taskId']),
      notes: serializer.fromJson<String>(json['notes']),
      color: serializer.fromJson<int>(json['color']),
      pinned: serializer.fromJson<bool>(json['pinned']),
      annual: serializer.fromJson<bool>(json['annual']),
      archivedUs: serializer.fromJson<int?>(json['archivedUs']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'createdUs': serializer.toJson<int>(createdUs),
      'updatedUs': serializer.toJson<int>(updatedUs),
      'version': serializer.toJson<int>(version),
      'modifiedBy': serializer.toJson<String>(modifiedBy),
      'deleted': serializer.toJson<bool>(deleted),
      'eventId': serializer.toJson<String?>(eventId),
      'name': serializer.toJson<String>(name),
      'target': serializer.toJson<String?>(target),
      'taskId': serializer.toJson<String?>(taskId),
      'notes': serializer.toJson<String>(notes),
      'color': serializer.toJson<int>(color),
      'pinned': serializer.toJson<bool>(pinned),
      'annual': serializer.toJson<bool>(annual),
      'archivedUs': serializer.toJson<int?>(archivedUs),
    };
  }

  Milestone copyWith({
    String? id,
    int? createdUs,
    int? updatedUs,
    int? version,
    String? modifiedBy,
    bool? deleted,
    Value<String?> eventId = const Value.absent(),
    String? name,
    Value<String?> target = const Value.absent(),
    Value<String?> taskId = const Value.absent(),
    String? notes,
    int? color,
    bool? pinned,
    bool? annual,
    Value<int?> archivedUs = const Value.absent(),
  }) => Milestone(
    id: id ?? this.id,
    createdUs: createdUs ?? this.createdUs,
    updatedUs: updatedUs ?? this.updatedUs,
    version: version ?? this.version,
    modifiedBy: modifiedBy ?? this.modifiedBy,
    deleted: deleted ?? this.deleted,
    eventId: eventId.present ? eventId.value : this.eventId,
    name: name ?? this.name,
    target: target.present ? target.value : this.target,
    taskId: taskId.present ? taskId.value : this.taskId,
    notes: notes ?? this.notes,
    color: color ?? this.color,
    pinned: pinned ?? this.pinned,
    annual: annual ?? this.annual,
    archivedUs: archivedUs.present ? archivedUs.value : this.archivedUs,
  );
  Milestone copyWithCompanion(MilestonesCompanion data) {
    return Milestone(
      id: data.id.present ? data.id.value : this.id,
      createdUs: data.createdUs.present ? data.createdUs.value : this.createdUs,
      updatedUs: data.updatedUs.present ? data.updatedUs.value : this.updatedUs,
      version: data.version.present ? data.version.value : this.version,
      modifiedBy: data.modifiedBy.present
          ? data.modifiedBy.value
          : this.modifiedBy,
      deleted: data.deleted.present ? data.deleted.value : this.deleted,
      eventId: data.eventId.present ? data.eventId.value : this.eventId,
      name: data.name.present ? data.name.value : this.name,
      target: data.target.present ? data.target.value : this.target,
      taskId: data.taskId.present ? data.taskId.value : this.taskId,
      notes: data.notes.present ? data.notes.value : this.notes,
      color: data.color.present ? data.color.value : this.color,
      pinned: data.pinned.present ? data.pinned.value : this.pinned,
      annual: data.annual.present ? data.annual.value : this.annual,
      archivedUs: data.archivedUs.present
          ? data.archivedUs.value
          : this.archivedUs,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Milestone(')
          ..write('id: $id, ')
          ..write('createdUs: $createdUs, ')
          ..write('updatedUs: $updatedUs, ')
          ..write('version: $version, ')
          ..write('modifiedBy: $modifiedBy, ')
          ..write('deleted: $deleted, ')
          ..write('eventId: $eventId, ')
          ..write('name: $name, ')
          ..write('target: $target, ')
          ..write('taskId: $taskId, ')
          ..write('notes: $notes, ')
          ..write('color: $color, ')
          ..write('pinned: $pinned, ')
          ..write('annual: $annual, ')
          ..write('archivedUs: $archivedUs')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    createdUs,
    updatedUs,
    version,
    modifiedBy,
    deleted,
    eventId,
    name,
    target,
    taskId,
    notes,
    color,
    pinned,
    annual,
    archivedUs,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Milestone &&
          other.id == this.id &&
          other.createdUs == this.createdUs &&
          other.updatedUs == this.updatedUs &&
          other.version == this.version &&
          other.modifiedBy == this.modifiedBy &&
          other.deleted == this.deleted &&
          other.eventId == this.eventId &&
          other.name == this.name &&
          other.target == this.target &&
          other.taskId == this.taskId &&
          other.notes == this.notes &&
          other.color == this.color &&
          other.pinned == this.pinned &&
          other.annual == this.annual &&
          other.archivedUs == this.archivedUs);
}

class MilestonesCompanion extends UpdateCompanion<Milestone> {
  final Value<String> id;
  final Value<int> createdUs;
  final Value<int> updatedUs;
  final Value<int> version;
  final Value<String> modifiedBy;
  final Value<bool> deleted;
  final Value<String?> eventId;
  final Value<String> name;
  final Value<String?> target;
  final Value<String?> taskId;
  final Value<String> notes;
  final Value<int> color;
  final Value<bool> pinned;
  final Value<bool> annual;
  final Value<int?> archivedUs;
  final Value<int> rowid;
  const MilestonesCompanion({
    this.id = const Value.absent(),
    this.createdUs = const Value.absent(),
    this.updatedUs = const Value.absent(),
    this.version = const Value.absent(),
    this.modifiedBy = const Value.absent(),
    this.deleted = const Value.absent(),
    this.eventId = const Value.absent(),
    this.name = const Value.absent(),
    this.target = const Value.absent(),
    this.taskId = const Value.absent(),
    this.notes = const Value.absent(),
    this.color = const Value.absent(),
    this.pinned = const Value.absent(),
    this.annual = const Value.absent(),
    this.archivedUs = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  MilestonesCompanion.insert({
    required String id,
    required int createdUs,
    required int updatedUs,
    required int version,
    required String modifiedBy,
    this.deleted = const Value.absent(),
    this.eventId = const Value.absent(),
    required String name,
    this.target = const Value.absent(),
    this.taskId = const Value.absent(),
    required String notes,
    required int color,
    required bool pinned,
    required bool annual,
    this.archivedUs = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       createdUs = Value(createdUs),
       updatedUs = Value(updatedUs),
       version = Value(version),
       modifiedBy = Value(modifiedBy),
       name = Value(name),
       notes = Value(notes),
       color = Value(color),
       pinned = Value(pinned),
       annual = Value(annual);
  static Insertable<Milestone> custom({
    Expression<String>? id,
    Expression<int>? createdUs,
    Expression<int>? updatedUs,
    Expression<int>? version,
    Expression<String>? modifiedBy,
    Expression<bool>? deleted,
    Expression<String>? eventId,
    Expression<String>? name,
    Expression<String>? target,
    Expression<String>? taskId,
    Expression<String>? notes,
    Expression<int>? color,
    Expression<bool>? pinned,
    Expression<bool>? annual,
    Expression<int>? archivedUs,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (createdUs != null) 'created_us': createdUs,
      if (updatedUs != null) 'updated_us': updatedUs,
      if (version != null) 'version': version,
      if (modifiedBy != null) 'modified_by': modifiedBy,
      if (deleted != null) 'deleted': deleted,
      if (eventId != null) 'event_id': eventId,
      if (name != null) 'name': name,
      if (target != null) 'target': target,
      if (taskId != null) 'task_id': taskId,
      if (notes != null) 'notes': notes,
      if (color != null) 'color': color,
      if (pinned != null) 'pinned': pinned,
      if (annual != null) 'annual': annual,
      if (archivedUs != null) 'archived_us': archivedUs,
      if (rowid != null) 'rowid': rowid,
    });
  }

  MilestonesCompanion copyWith({
    Value<String>? id,
    Value<int>? createdUs,
    Value<int>? updatedUs,
    Value<int>? version,
    Value<String>? modifiedBy,
    Value<bool>? deleted,
    Value<String?>? eventId,
    Value<String>? name,
    Value<String?>? target,
    Value<String?>? taskId,
    Value<String>? notes,
    Value<int>? color,
    Value<bool>? pinned,
    Value<bool>? annual,
    Value<int?>? archivedUs,
    Value<int>? rowid,
  }) {
    return MilestonesCompanion(
      id: id ?? this.id,
      createdUs: createdUs ?? this.createdUs,
      updatedUs: updatedUs ?? this.updatedUs,
      version: version ?? this.version,
      modifiedBy: modifiedBy ?? this.modifiedBy,
      deleted: deleted ?? this.deleted,
      eventId: eventId ?? this.eventId,
      name: name ?? this.name,
      target: target ?? this.target,
      taskId: taskId ?? this.taskId,
      notes: notes ?? this.notes,
      color: color ?? this.color,
      pinned: pinned ?? this.pinned,
      annual: annual ?? this.annual,
      archivedUs: archivedUs ?? this.archivedUs,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (createdUs.present) {
      map['created_us'] = Variable<int>(createdUs.value);
    }
    if (updatedUs.present) {
      map['updated_us'] = Variable<int>(updatedUs.value);
    }
    if (version.present) {
      map['version'] = Variable<int>(version.value);
    }
    if (modifiedBy.present) {
      map['modified_by'] = Variable<String>(modifiedBy.value);
    }
    if (deleted.present) {
      map['deleted'] = Variable<bool>(deleted.value);
    }
    if (eventId.present) {
      map['event_id'] = Variable<String>(eventId.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (target.present) {
      map['target'] = Variable<String>(target.value);
    }
    if (taskId.present) {
      map['task_id'] = Variable<String>(taskId.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    if (color.present) {
      map['color'] = Variable<int>(color.value);
    }
    if (pinned.present) {
      map['pinned'] = Variable<bool>(pinned.value);
    }
    if (annual.present) {
      map['annual'] = Variable<bool>(annual.value);
    }
    if (archivedUs.present) {
      map['archived_us'] = Variable<int>(archivedUs.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MilestonesCompanion(')
          ..write('id: $id, ')
          ..write('createdUs: $createdUs, ')
          ..write('updatedUs: $updatedUs, ')
          ..write('version: $version, ')
          ..write('modifiedBy: $modifiedBy, ')
          ..write('deleted: $deleted, ')
          ..write('eventId: $eventId, ')
          ..write('name: $name, ')
          ..write('target: $target, ')
          ..write('taskId: $taskId, ')
          ..write('notes: $notes, ')
          ..write('color: $color, ')
          ..write('pinned: $pinned, ')
          ..write('annual: $annual, ')
          ..write('archivedUs: $archivedUs, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CyclesTable extends Cycles with TableInfo<$CyclesTable, Cycle> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CyclesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdUsMeta = const VerificationMeta(
    'createdUs',
  );
  @override
  late final GeneratedColumn<int> createdUs = GeneratedColumn<int>(
    'created_us',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedUsMeta = const VerificationMeta(
    'updatedUs',
  );
  @override
  late final GeneratedColumn<int> updatedUs = GeneratedColumn<int>(
    'updated_us',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _versionMeta = const VerificationMeta(
    'version',
  );
  @override
  late final GeneratedColumn<int> version = GeneratedColumn<int>(
    'version',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _modifiedByMeta = const VerificationMeta(
    'modifiedBy',
  );
  @override
  late final GeneratedColumn<String> modifiedBy = GeneratedColumn<String>(
    'modified_by',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deletedMeta = const VerificationMeta(
    'deleted',
  );
  @override
  late final GeneratedColumn<bool> deleted = GeneratedColumn<bool>(
    'deleted',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("deleted" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _payloadMeta = const VerificationMeta(
    'payload',
  );
  @override
  late final GeneratedColumn<String> payload = GeneratedColumn<String>(
    'payload',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    createdUs,
    updatedUs,
    version,
    modifiedBy,
    deleted,
    payload,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'cycles';
  @override
  VerificationContext validateIntegrity(
    Insertable<Cycle> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('created_us')) {
      context.handle(
        _createdUsMeta,
        createdUs.isAcceptableOrUnknown(data['created_us']!, _createdUsMeta),
      );
    } else if (isInserting) {
      context.missing(_createdUsMeta);
    }
    if (data.containsKey('updated_us')) {
      context.handle(
        _updatedUsMeta,
        updatedUs.isAcceptableOrUnknown(data['updated_us']!, _updatedUsMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedUsMeta);
    }
    if (data.containsKey('version')) {
      context.handle(
        _versionMeta,
        version.isAcceptableOrUnknown(data['version']!, _versionMeta),
      );
    } else if (isInserting) {
      context.missing(_versionMeta);
    }
    if (data.containsKey('modified_by')) {
      context.handle(
        _modifiedByMeta,
        modifiedBy.isAcceptableOrUnknown(data['modified_by']!, _modifiedByMeta),
      );
    } else if (isInserting) {
      context.missing(_modifiedByMeta);
    }
    if (data.containsKey('deleted')) {
      context.handle(
        _deletedMeta,
        deleted.isAcceptableOrUnknown(data['deleted']!, _deletedMeta),
      );
    }
    if (data.containsKey('payload')) {
      context.handle(
        _payloadMeta,
        payload.isAcceptableOrUnknown(data['payload']!, _payloadMeta),
      );
    } else if (isInserting) {
      context.missing(_payloadMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Cycle map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Cycle(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      createdUs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_us'],
      )!,
      updatedUs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_us'],
      )!,
      version: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}version'],
      )!,
      modifiedBy: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}modified_by'],
      )!,
      deleted: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}deleted'],
      )!,
      payload: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}payload'],
      )!,
    );
  }

  @override
  $CyclesTable createAlias(String alias) {
    return $CyclesTable(attachedDatabase, alias);
  }
}

class Cycle extends DataClass implements Insertable<Cycle> {
  final String id;
  final int createdUs;
  final int updatedUs;
  final int version;
  final String modifiedBy;
  final bool deleted;
  final String payload;
  const Cycle({
    required this.id,
    required this.createdUs,
    required this.updatedUs,
    required this.version,
    required this.modifiedBy,
    required this.deleted,
    required this.payload,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['created_us'] = Variable<int>(createdUs);
    map['updated_us'] = Variable<int>(updatedUs);
    map['version'] = Variable<int>(version);
    map['modified_by'] = Variable<String>(modifiedBy);
    map['deleted'] = Variable<bool>(deleted);
    map['payload'] = Variable<String>(payload);
    return map;
  }

  CyclesCompanion toCompanion(bool nullToAbsent) {
    return CyclesCompanion(
      id: Value(id),
      createdUs: Value(createdUs),
      updatedUs: Value(updatedUs),
      version: Value(version),
      modifiedBy: Value(modifiedBy),
      deleted: Value(deleted),
      payload: Value(payload),
    );
  }

  factory Cycle.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Cycle(
      id: serializer.fromJson<String>(json['id']),
      createdUs: serializer.fromJson<int>(json['createdUs']),
      updatedUs: serializer.fromJson<int>(json['updatedUs']),
      version: serializer.fromJson<int>(json['version']),
      modifiedBy: serializer.fromJson<String>(json['modifiedBy']),
      deleted: serializer.fromJson<bool>(json['deleted']),
      payload: serializer.fromJson<String>(json['payload']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'createdUs': serializer.toJson<int>(createdUs),
      'updatedUs': serializer.toJson<int>(updatedUs),
      'version': serializer.toJson<int>(version),
      'modifiedBy': serializer.toJson<String>(modifiedBy),
      'deleted': serializer.toJson<bool>(deleted),
      'payload': serializer.toJson<String>(payload),
    };
  }

  Cycle copyWith({
    String? id,
    int? createdUs,
    int? updatedUs,
    int? version,
    String? modifiedBy,
    bool? deleted,
    String? payload,
  }) => Cycle(
    id: id ?? this.id,
    createdUs: createdUs ?? this.createdUs,
    updatedUs: updatedUs ?? this.updatedUs,
    version: version ?? this.version,
    modifiedBy: modifiedBy ?? this.modifiedBy,
    deleted: deleted ?? this.deleted,
    payload: payload ?? this.payload,
  );
  Cycle copyWithCompanion(CyclesCompanion data) {
    return Cycle(
      id: data.id.present ? data.id.value : this.id,
      createdUs: data.createdUs.present ? data.createdUs.value : this.createdUs,
      updatedUs: data.updatedUs.present ? data.updatedUs.value : this.updatedUs,
      version: data.version.present ? data.version.value : this.version,
      modifiedBy: data.modifiedBy.present
          ? data.modifiedBy.value
          : this.modifiedBy,
      deleted: data.deleted.present ? data.deleted.value : this.deleted,
      payload: data.payload.present ? data.payload.value : this.payload,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Cycle(')
          ..write('id: $id, ')
          ..write('createdUs: $createdUs, ')
          ..write('updatedUs: $updatedUs, ')
          ..write('version: $version, ')
          ..write('modifiedBy: $modifiedBy, ')
          ..write('deleted: $deleted, ')
          ..write('payload: $payload')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    createdUs,
    updatedUs,
    version,
    modifiedBy,
    deleted,
    payload,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Cycle &&
          other.id == this.id &&
          other.createdUs == this.createdUs &&
          other.updatedUs == this.updatedUs &&
          other.version == this.version &&
          other.modifiedBy == this.modifiedBy &&
          other.deleted == this.deleted &&
          other.payload == this.payload);
}

class CyclesCompanion extends UpdateCompanion<Cycle> {
  final Value<String> id;
  final Value<int> createdUs;
  final Value<int> updatedUs;
  final Value<int> version;
  final Value<String> modifiedBy;
  final Value<bool> deleted;
  final Value<String> payload;
  final Value<int> rowid;
  const CyclesCompanion({
    this.id = const Value.absent(),
    this.createdUs = const Value.absent(),
    this.updatedUs = const Value.absent(),
    this.version = const Value.absent(),
    this.modifiedBy = const Value.absent(),
    this.deleted = const Value.absent(),
    this.payload = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CyclesCompanion.insert({
    required String id,
    required int createdUs,
    required int updatedUs,
    required int version,
    required String modifiedBy,
    this.deleted = const Value.absent(),
    required String payload,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       createdUs = Value(createdUs),
       updatedUs = Value(updatedUs),
       version = Value(version),
       modifiedBy = Value(modifiedBy),
       payload = Value(payload);
  static Insertable<Cycle> custom({
    Expression<String>? id,
    Expression<int>? createdUs,
    Expression<int>? updatedUs,
    Expression<int>? version,
    Expression<String>? modifiedBy,
    Expression<bool>? deleted,
    Expression<String>? payload,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (createdUs != null) 'created_us': createdUs,
      if (updatedUs != null) 'updated_us': updatedUs,
      if (version != null) 'version': version,
      if (modifiedBy != null) 'modified_by': modifiedBy,
      if (deleted != null) 'deleted': deleted,
      if (payload != null) 'payload': payload,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CyclesCompanion copyWith({
    Value<String>? id,
    Value<int>? createdUs,
    Value<int>? updatedUs,
    Value<int>? version,
    Value<String>? modifiedBy,
    Value<bool>? deleted,
    Value<String>? payload,
    Value<int>? rowid,
  }) {
    return CyclesCompanion(
      id: id ?? this.id,
      createdUs: createdUs ?? this.createdUs,
      updatedUs: updatedUs ?? this.updatedUs,
      version: version ?? this.version,
      modifiedBy: modifiedBy ?? this.modifiedBy,
      deleted: deleted ?? this.deleted,
      payload: payload ?? this.payload,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (createdUs.present) {
      map['created_us'] = Variable<int>(createdUs.value);
    }
    if (updatedUs.present) {
      map['updated_us'] = Variable<int>(updatedUs.value);
    }
    if (version.present) {
      map['version'] = Variable<int>(version.value);
    }
    if (modifiedBy.present) {
      map['modified_by'] = Variable<String>(modifiedBy.value);
    }
    if (deleted.present) {
      map['deleted'] = Variable<bool>(deleted.value);
    }
    if (payload.present) {
      map['payload'] = Variable<String>(payload.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CyclesCompanion(')
          ..write('id: $id, ')
          ..write('createdUs: $createdUs, ')
          ..write('updatedUs: $updatedUs, ')
          ..write('version: $version, ')
          ..write('modifiedBy: $modifiedBy, ')
          ..write('deleted: $deleted, ')
          ..write('payload: $payload, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $TaskEdgesTable extends TaskEdges
    with TableInfo<$TaskEdgesTable, TaskEdge> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TaskEdgesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdUsMeta = const VerificationMeta(
    'createdUs',
  );
  @override
  late final GeneratedColumn<int> createdUs = GeneratedColumn<int>(
    'created_us',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedUsMeta = const VerificationMeta(
    'updatedUs',
  );
  @override
  late final GeneratedColumn<int> updatedUs = GeneratedColumn<int>(
    'updated_us',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _versionMeta = const VerificationMeta(
    'version',
  );
  @override
  late final GeneratedColumn<int> version = GeneratedColumn<int>(
    'version',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _modifiedByMeta = const VerificationMeta(
    'modifiedBy',
  );
  @override
  late final GeneratedColumn<String> modifiedBy = GeneratedColumn<String>(
    'modified_by',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deletedMeta = const VerificationMeta(
    'deleted',
  );
  @override
  late final GeneratedColumn<bool> deleted = GeneratedColumn<bool>(
    'deleted',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("deleted" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _targetMeta = const VerificationMeta('target');
  @override
  late final GeneratedColumn<String> target = GeneratedColumn<String>(
    'target',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES tasks (id)',
    ),
  );
  static const VerificationMeta _prerequisiteMeta = const VerificationMeta(
    'prerequisite',
  );
  @override
  late final GeneratedColumn<String> prerequisite = GeneratedColumn<String>(
    'prerequisite',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES tasks (id)',
    ),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    createdUs,
    updatedUs,
    version,
    modifiedBy,
    deleted,
    target,
    prerequisite,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'task_edges';
  @override
  VerificationContext validateIntegrity(
    Insertable<TaskEdge> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('created_us')) {
      context.handle(
        _createdUsMeta,
        createdUs.isAcceptableOrUnknown(data['created_us']!, _createdUsMeta),
      );
    } else if (isInserting) {
      context.missing(_createdUsMeta);
    }
    if (data.containsKey('updated_us')) {
      context.handle(
        _updatedUsMeta,
        updatedUs.isAcceptableOrUnknown(data['updated_us']!, _updatedUsMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedUsMeta);
    }
    if (data.containsKey('version')) {
      context.handle(
        _versionMeta,
        version.isAcceptableOrUnknown(data['version']!, _versionMeta),
      );
    } else if (isInserting) {
      context.missing(_versionMeta);
    }
    if (data.containsKey('modified_by')) {
      context.handle(
        _modifiedByMeta,
        modifiedBy.isAcceptableOrUnknown(data['modified_by']!, _modifiedByMeta),
      );
    } else if (isInserting) {
      context.missing(_modifiedByMeta);
    }
    if (data.containsKey('deleted')) {
      context.handle(
        _deletedMeta,
        deleted.isAcceptableOrUnknown(data['deleted']!, _deletedMeta),
      );
    }
    if (data.containsKey('target')) {
      context.handle(
        _targetMeta,
        target.isAcceptableOrUnknown(data['target']!, _targetMeta),
      );
    } else if (isInserting) {
      context.missing(_targetMeta);
    }
    if (data.containsKey('prerequisite')) {
      context.handle(
        _prerequisiteMeta,
        prerequisite.isAcceptableOrUnknown(
          data['prerequisite']!,
          _prerequisiteMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_prerequisiteMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {target, prerequisite},
  ];
  @override
  TaskEdge map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return TaskEdge(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      createdUs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_us'],
      )!,
      updatedUs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_us'],
      )!,
      version: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}version'],
      )!,
      modifiedBy: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}modified_by'],
      )!,
      deleted: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}deleted'],
      )!,
      target: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}target'],
      )!,
      prerequisite: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}prerequisite'],
      )!,
    );
  }

  @override
  $TaskEdgesTable createAlias(String alias) {
    return $TaskEdgesTable(attachedDatabase, alias);
  }
}

class TaskEdge extends DataClass implements Insertable<TaskEdge> {
  final String id;
  final int createdUs;
  final int updatedUs;
  final int version;
  final String modifiedBy;
  final bool deleted;
  final String target;
  final String prerequisite;
  const TaskEdge({
    required this.id,
    required this.createdUs,
    required this.updatedUs,
    required this.version,
    required this.modifiedBy,
    required this.deleted,
    required this.target,
    required this.prerequisite,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['created_us'] = Variable<int>(createdUs);
    map['updated_us'] = Variable<int>(updatedUs);
    map['version'] = Variable<int>(version);
    map['modified_by'] = Variable<String>(modifiedBy);
    map['deleted'] = Variable<bool>(deleted);
    map['target'] = Variable<String>(target);
    map['prerequisite'] = Variable<String>(prerequisite);
    return map;
  }

  TaskEdgesCompanion toCompanion(bool nullToAbsent) {
    return TaskEdgesCompanion(
      id: Value(id),
      createdUs: Value(createdUs),
      updatedUs: Value(updatedUs),
      version: Value(version),
      modifiedBy: Value(modifiedBy),
      deleted: Value(deleted),
      target: Value(target),
      prerequisite: Value(prerequisite),
    );
  }

  factory TaskEdge.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return TaskEdge(
      id: serializer.fromJson<String>(json['id']),
      createdUs: serializer.fromJson<int>(json['createdUs']),
      updatedUs: serializer.fromJson<int>(json['updatedUs']),
      version: serializer.fromJson<int>(json['version']),
      modifiedBy: serializer.fromJson<String>(json['modifiedBy']),
      deleted: serializer.fromJson<bool>(json['deleted']),
      target: serializer.fromJson<String>(json['target']),
      prerequisite: serializer.fromJson<String>(json['prerequisite']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'createdUs': serializer.toJson<int>(createdUs),
      'updatedUs': serializer.toJson<int>(updatedUs),
      'version': serializer.toJson<int>(version),
      'modifiedBy': serializer.toJson<String>(modifiedBy),
      'deleted': serializer.toJson<bool>(deleted),
      'target': serializer.toJson<String>(target),
      'prerequisite': serializer.toJson<String>(prerequisite),
    };
  }

  TaskEdge copyWith({
    String? id,
    int? createdUs,
    int? updatedUs,
    int? version,
    String? modifiedBy,
    bool? deleted,
    String? target,
    String? prerequisite,
  }) => TaskEdge(
    id: id ?? this.id,
    createdUs: createdUs ?? this.createdUs,
    updatedUs: updatedUs ?? this.updatedUs,
    version: version ?? this.version,
    modifiedBy: modifiedBy ?? this.modifiedBy,
    deleted: deleted ?? this.deleted,
    target: target ?? this.target,
    prerequisite: prerequisite ?? this.prerequisite,
  );
  TaskEdge copyWithCompanion(TaskEdgesCompanion data) {
    return TaskEdge(
      id: data.id.present ? data.id.value : this.id,
      createdUs: data.createdUs.present ? data.createdUs.value : this.createdUs,
      updatedUs: data.updatedUs.present ? data.updatedUs.value : this.updatedUs,
      version: data.version.present ? data.version.value : this.version,
      modifiedBy: data.modifiedBy.present
          ? data.modifiedBy.value
          : this.modifiedBy,
      deleted: data.deleted.present ? data.deleted.value : this.deleted,
      target: data.target.present ? data.target.value : this.target,
      prerequisite: data.prerequisite.present
          ? data.prerequisite.value
          : this.prerequisite,
    );
  }

  @override
  String toString() {
    return (StringBuffer('TaskEdge(')
          ..write('id: $id, ')
          ..write('createdUs: $createdUs, ')
          ..write('updatedUs: $updatedUs, ')
          ..write('version: $version, ')
          ..write('modifiedBy: $modifiedBy, ')
          ..write('deleted: $deleted, ')
          ..write('target: $target, ')
          ..write('prerequisite: $prerequisite')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    createdUs,
    updatedUs,
    version,
    modifiedBy,
    deleted,
    target,
    prerequisite,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is TaskEdge &&
          other.id == this.id &&
          other.createdUs == this.createdUs &&
          other.updatedUs == this.updatedUs &&
          other.version == this.version &&
          other.modifiedBy == this.modifiedBy &&
          other.deleted == this.deleted &&
          other.target == this.target &&
          other.prerequisite == this.prerequisite);
}

class TaskEdgesCompanion extends UpdateCompanion<TaskEdge> {
  final Value<String> id;
  final Value<int> createdUs;
  final Value<int> updatedUs;
  final Value<int> version;
  final Value<String> modifiedBy;
  final Value<bool> deleted;
  final Value<String> target;
  final Value<String> prerequisite;
  final Value<int> rowid;
  const TaskEdgesCompanion({
    this.id = const Value.absent(),
    this.createdUs = const Value.absent(),
    this.updatedUs = const Value.absent(),
    this.version = const Value.absent(),
    this.modifiedBy = const Value.absent(),
    this.deleted = const Value.absent(),
    this.target = const Value.absent(),
    this.prerequisite = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  TaskEdgesCompanion.insert({
    required String id,
    required int createdUs,
    required int updatedUs,
    required int version,
    required String modifiedBy,
    this.deleted = const Value.absent(),
    required String target,
    required String prerequisite,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       createdUs = Value(createdUs),
       updatedUs = Value(updatedUs),
       version = Value(version),
       modifiedBy = Value(modifiedBy),
       target = Value(target),
       prerequisite = Value(prerequisite);
  static Insertable<TaskEdge> custom({
    Expression<String>? id,
    Expression<int>? createdUs,
    Expression<int>? updatedUs,
    Expression<int>? version,
    Expression<String>? modifiedBy,
    Expression<bool>? deleted,
    Expression<String>? target,
    Expression<String>? prerequisite,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (createdUs != null) 'created_us': createdUs,
      if (updatedUs != null) 'updated_us': updatedUs,
      if (version != null) 'version': version,
      if (modifiedBy != null) 'modified_by': modifiedBy,
      if (deleted != null) 'deleted': deleted,
      if (target != null) 'target': target,
      if (prerequisite != null) 'prerequisite': prerequisite,
      if (rowid != null) 'rowid': rowid,
    });
  }

  TaskEdgesCompanion copyWith({
    Value<String>? id,
    Value<int>? createdUs,
    Value<int>? updatedUs,
    Value<int>? version,
    Value<String>? modifiedBy,
    Value<bool>? deleted,
    Value<String>? target,
    Value<String>? prerequisite,
    Value<int>? rowid,
  }) {
    return TaskEdgesCompanion(
      id: id ?? this.id,
      createdUs: createdUs ?? this.createdUs,
      updatedUs: updatedUs ?? this.updatedUs,
      version: version ?? this.version,
      modifiedBy: modifiedBy ?? this.modifiedBy,
      deleted: deleted ?? this.deleted,
      target: target ?? this.target,
      prerequisite: prerequisite ?? this.prerequisite,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (createdUs.present) {
      map['created_us'] = Variable<int>(createdUs.value);
    }
    if (updatedUs.present) {
      map['updated_us'] = Variable<int>(updatedUs.value);
    }
    if (version.present) {
      map['version'] = Variable<int>(version.value);
    }
    if (modifiedBy.present) {
      map['modified_by'] = Variable<String>(modifiedBy.value);
    }
    if (deleted.present) {
      map['deleted'] = Variable<bool>(deleted.value);
    }
    if (target.present) {
      map['target'] = Variable<String>(target.value);
    }
    if (prerequisite.present) {
      map['prerequisite'] = Variable<String>(prerequisite.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TaskEdgesCompanion(')
          ..write('id: $id, ')
          ..write('createdUs: $createdUs, ')
          ..write('updatedUs: $updatedUs, ')
          ..write('version: $version, ')
          ..write('modifiedBy: $modifiedBy, ')
          ..write('deleted: $deleted, ')
          ..write('target: $target, ')
          ..write('prerequisite: $prerequisite, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $WorkLogsTable extends WorkLogs with TableInfo<$WorkLogsTable, WorkLog> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $WorkLogsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdUsMeta = const VerificationMeta(
    'createdUs',
  );
  @override
  late final GeneratedColumn<int> createdUs = GeneratedColumn<int>(
    'created_us',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedUsMeta = const VerificationMeta(
    'updatedUs',
  );
  @override
  late final GeneratedColumn<int> updatedUs = GeneratedColumn<int>(
    'updated_us',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _versionMeta = const VerificationMeta(
    'version',
  );
  @override
  late final GeneratedColumn<int> version = GeneratedColumn<int>(
    'version',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _modifiedByMeta = const VerificationMeta(
    'modifiedBy',
  );
  @override
  late final GeneratedColumn<String> modifiedBy = GeneratedColumn<String>(
    'modified_by',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deletedMeta = const VerificationMeta(
    'deleted',
  );
  @override
  late final GeneratedColumn<bool> deleted = GeneratedColumn<bool>(
    'deleted',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("deleted" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _taskIdMeta = const VerificationMeta('taskId');
  @override
  late final GeneratedColumn<String> taskId = GeneratedColumn<String>(
    'task_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES tasks (id)',
    ),
  );
  static const VerificationMeta _projectIdMeta = const VerificationMeta(
    'projectId',
  );
  @override
  late final GeneratedColumn<String> projectId = GeneratedColumn<String>(
    'project_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES task_lists (id)',
    ),
  );
  static const VerificationMeta _occurredUsMeta = const VerificationMeta(
    'occurredUs',
  );
  @override
  late final GeneratedColumn<int> occurredUs = GeneratedColumn<int>(
    'occurred_us',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _minutesMeta = const VerificationMeta(
    'minutes',
  );
  @override
  late final GeneratedColumn<int> minutes = GeneratedColumn<int>(
    'minutes',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    createdUs,
    updatedUs,
    version,
    modifiedBy,
    deleted,
    taskId,
    projectId,
    occurredUs,
    minutes,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'work_logs';
  @override
  VerificationContext validateIntegrity(
    Insertable<WorkLog> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('created_us')) {
      context.handle(
        _createdUsMeta,
        createdUs.isAcceptableOrUnknown(data['created_us']!, _createdUsMeta),
      );
    } else if (isInserting) {
      context.missing(_createdUsMeta);
    }
    if (data.containsKey('updated_us')) {
      context.handle(
        _updatedUsMeta,
        updatedUs.isAcceptableOrUnknown(data['updated_us']!, _updatedUsMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedUsMeta);
    }
    if (data.containsKey('version')) {
      context.handle(
        _versionMeta,
        version.isAcceptableOrUnknown(data['version']!, _versionMeta),
      );
    } else if (isInserting) {
      context.missing(_versionMeta);
    }
    if (data.containsKey('modified_by')) {
      context.handle(
        _modifiedByMeta,
        modifiedBy.isAcceptableOrUnknown(data['modified_by']!, _modifiedByMeta),
      );
    } else if (isInserting) {
      context.missing(_modifiedByMeta);
    }
    if (data.containsKey('deleted')) {
      context.handle(
        _deletedMeta,
        deleted.isAcceptableOrUnknown(data['deleted']!, _deletedMeta),
      );
    }
    if (data.containsKey('task_id')) {
      context.handle(
        _taskIdMeta,
        taskId.isAcceptableOrUnknown(data['task_id']!, _taskIdMeta),
      );
    } else if (isInserting) {
      context.missing(_taskIdMeta);
    }
    if (data.containsKey('project_id')) {
      context.handle(
        _projectIdMeta,
        projectId.isAcceptableOrUnknown(data['project_id']!, _projectIdMeta),
      );
    } else if (isInserting) {
      context.missing(_projectIdMeta);
    }
    if (data.containsKey('occurred_us')) {
      context.handle(
        _occurredUsMeta,
        occurredUs.isAcceptableOrUnknown(data['occurred_us']!, _occurredUsMeta),
      );
    } else if (isInserting) {
      context.missing(_occurredUsMeta);
    }
    if (data.containsKey('minutes')) {
      context.handle(
        _minutesMeta,
        minutes.isAcceptableOrUnknown(data['minutes']!, _minutesMeta),
      );
    } else if (isInserting) {
      context.missing(_minutesMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  WorkLog map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return WorkLog(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      createdUs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_us'],
      )!,
      updatedUs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_us'],
      )!,
      version: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}version'],
      )!,
      modifiedBy: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}modified_by'],
      )!,
      deleted: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}deleted'],
      )!,
      taskId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}task_id'],
      )!,
      projectId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}project_id'],
      )!,
      occurredUs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}occurred_us'],
      )!,
      minutes: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}minutes'],
      )!,
    );
  }

  @override
  $WorkLogsTable createAlias(String alias) {
    return $WorkLogsTable(attachedDatabase, alias);
  }
}

class WorkLog extends DataClass implements Insertable<WorkLog> {
  final String id;
  final int createdUs;
  final int updatedUs;
  final int version;
  final String modifiedBy;
  final bool deleted;
  final String taskId;
  final String projectId;
  final int occurredUs;
  final int minutes;
  const WorkLog({
    required this.id,
    required this.createdUs,
    required this.updatedUs,
    required this.version,
    required this.modifiedBy,
    required this.deleted,
    required this.taskId,
    required this.projectId,
    required this.occurredUs,
    required this.minutes,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['created_us'] = Variable<int>(createdUs);
    map['updated_us'] = Variable<int>(updatedUs);
    map['version'] = Variable<int>(version);
    map['modified_by'] = Variable<String>(modifiedBy);
    map['deleted'] = Variable<bool>(deleted);
    map['task_id'] = Variable<String>(taskId);
    map['project_id'] = Variable<String>(projectId);
    map['occurred_us'] = Variable<int>(occurredUs);
    map['minutes'] = Variable<int>(minutes);
    return map;
  }

  WorkLogsCompanion toCompanion(bool nullToAbsent) {
    return WorkLogsCompanion(
      id: Value(id),
      createdUs: Value(createdUs),
      updatedUs: Value(updatedUs),
      version: Value(version),
      modifiedBy: Value(modifiedBy),
      deleted: Value(deleted),
      taskId: Value(taskId),
      projectId: Value(projectId),
      occurredUs: Value(occurredUs),
      minutes: Value(minutes),
    );
  }

  factory WorkLog.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return WorkLog(
      id: serializer.fromJson<String>(json['id']),
      createdUs: serializer.fromJson<int>(json['createdUs']),
      updatedUs: serializer.fromJson<int>(json['updatedUs']),
      version: serializer.fromJson<int>(json['version']),
      modifiedBy: serializer.fromJson<String>(json['modifiedBy']),
      deleted: serializer.fromJson<bool>(json['deleted']),
      taskId: serializer.fromJson<String>(json['taskId']),
      projectId: serializer.fromJson<String>(json['projectId']),
      occurredUs: serializer.fromJson<int>(json['occurredUs']),
      minutes: serializer.fromJson<int>(json['minutes']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'createdUs': serializer.toJson<int>(createdUs),
      'updatedUs': serializer.toJson<int>(updatedUs),
      'version': serializer.toJson<int>(version),
      'modifiedBy': serializer.toJson<String>(modifiedBy),
      'deleted': serializer.toJson<bool>(deleted),
      'taskId': serializer.toJson<String>(taskId),
      'projectId': serializer.toJson<String>(projectId),
      'occurredUs': serializer.toJson<int>(occurredUs),
      'minutes': serializer.toJson<int>(minutes),
    };
  }

  WorkLog copyWith({
    String? id,
    int? createdUs,
    int? updatedUs,
    int? version,
    String? modifiedBy,
    bool? deleted,
    String? taskId,
    String? projectId,
    int? occurredUs,
    int? minutes,
  }) => WorkLog(
    id: id ?? this.id,
    createdUs: createdUs ?? this.createdUs,
    updatedUs: updatedUs ?? this.updatedUs,
    version: version ?? this.version,
    modifiedBy: modifiedBy ?? this.modifiedBy,
    deleted: deleted ?? this.deleted,
    taskId: taskId ?? this.taskId,
    projectId: projectId ?? this.projectId,
    occurredUs: occurredUs ?? this.occurredUs,
    minutes: minutes ?? this.minutes,
  );
  WorkLog copyWithCompanion(WorkLogsCompanion data) {
    return WorkLog(
      id: data.id.present ? data.id.value : this.id,
      createdUs: data.createdUs.present ? data.createdUs.value : this.createdUs,
      updatedUs: data.updatedUs.present ? data.updatedUs.value : this.updatedUs,
      version: data.version.present ? data.version.value : this.version,
      modifiedBy: data.modifiedBy.present
          ? data.modifiedBy.value
          : this.modifiedBy,
      deleted: data.deleted.present ? data.deleted.value : this.deleted,
      taskId: data.taskId.present ? data.taskId.value : this.taskId,
      projectId: data.projectId.present ? data.projectId.value : this.projectId,
      occurredUs: data.occurredUs.present
          ? data.occurredUs.value
          : this.occurredUs,
      minutes: data.minutes.present ? data.minutes.value : this.minutes,
    );
  }

  @override
  String toString() {
    return (StringBuffer('WorkLog(')
          ..write('id: $id, ')
          ..write('createdUs: $createdUs, ')
          ..write('updatedUs: $updatedUs, ')
          ..write('version: $version, ')
          ..write('modifiedBy: $modifiedBy, ')
          ..write('deleted: $deleted, ')
          ..write('taskId: $taskId, ')
          ..write('projectId: $projectId, ')
          ..write('occurredUs: $occurredUs, ')
          ..write('minutes: $minutes')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    createdUs,
    updatedUs,
    version,
    modifiedBy,
    deleted,
    taskId,
    projectId,
    occurredUs,
    minutes,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is WorkLog &&
          other.id == this.id &&
          other.createdUs == this.createdUs &&
          other.updatedUs == this.updatedUs &&
          other.version == this.version &&
          other.modifiedBy == this.modifiedBy &&
          other.deleted == this.deleted &&
          other.taskId == this.taskId &&
          other.projectId == this.projectId &&
          other.occurredUs == this.occurredUs &&
          other.minutes == this.minutes);
}

class WorkLogsCompanion extends UpdateCompanion<WorkLog> {
  final Value<String> id;
  final Value<int> createdUs;
  final Value<int> updatedUs;
  final Value<int> version;
  final Value<String> modifiedBy;
  final Value<bool> deleted;
  final Value<String> taskId;
  final Value<String> projectId;
  final Value<int> occurredUs;
  final Value<int> minutes;
  final Value<int> rowid;
  const WorkLogsCompanion({
    this.id = const Value.absent(),
    this.createdUs = const Value.absent(),
    this.updatedUs = const Value.absent(),
    this.version = const Value.absent(),
    this.modifiedBy = const Value.absent(),
    this.deleted = const Value.absent(),
    this.taskId = const Value.absent(),
    this.projectId = const Value.absent(),
    this.occurredUs = const Value.absent(),
    this.minutes = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  WorkLogsCompanion.insert({
    required String id,
    required int createdUs,
    required int updatedUs,
    required int version,
    required String modifiedBy,
    this.deleted = const Value.absent(),
    required String taskId,
    required String projectId,
    required int occurredUs,
    required int minutes,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       createdUs = Value(createdUs),
       updatedUs = Value(updatedUs),
       version = Value(version),
       modifiedBy = Value(modifiedBy),
       taskId = Value(taskId),
       projectId = Value(projectId),
       occurredUs = Value(occurredUs),
       minutes = Value(minutes);
  static Insertable<WorkLog> custom({
    Expression<String>? id,
    Expression<int>? createdUs,
    Expression<int>? updatedUs,
    Expression<int>? version,
    Expression<String>? modifiedBy,
    Expression<bool>? deleted,
    Expression<String>? taskId,
    Expression<String>? projectId,
    Expression<int>? occurredUs,
    Expression<int>? minutes,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (createdUs != null) 'created_us': createdUs,
      if (updatedUs != null) 'updated_us': updatedUs,
      if (version != null) 'version': version,
      if (modifiedBy != null) 'modified_by': modifiedBy,
      if (deleted != null) 'deleted': deleted,
      if (taskId != null) 'task_id': taskId,
      if (projectId != null) 'project_id': projectId,
      if (occurredUs != null) 'occurred_us': occurredUs,
      if (minutes != null) 'minutes': minutes,
      if (rowid != null) 'rowid': rowid,
    });
  }

  WorkLogsCompanion copyWith({
    Value<String>? id,
    Value<int>? createdUs,
    Value<int>? updatedUs,
    Value<int>? version,
    Value<String>? modifiedBy,
    Value<bool>? deleted,
    Value<String>? taskId,
    Value<String>? projectId,
    Value<int>? occurredUs,
    Value<int>? minutes,
    Value<int>? rowid,
  }) {
    return WorkLogsCompanion(
      id: id ?? this.id,
      createdUs: createdUs ?? this.createdUs,
      updatedUs: updatedUs ?? this.updatedUs,
      version: version ?? this.version,
      modifiedBy: modifiedBy ?? this.modifiedBy,
      deleted: deleted ?? this.deleted,
      taskId: taskId ?? this.taskId,
      projectId: projectId ?? this.projectId,
      occurredUs: occurredUs ?? this.occurredUs,
      minutes: minutes ?? this.minutes,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (createdUs.present) {
      map['created_us'] = Variable<int>(createdUs.value);
    }
    if (updatedUs.present) {
      map['updated_us'] = Variable<int>(updatedUs.value);
    }
    if (version.present) {
      map['version'] = Variable<int>(version.value);
    }
    if (modifiedBy.present) {
      map['modified_by'] = Variable<String>(modifiedBy.value);
    }
    if (deleted.present) {
      map['deleted'] = Variable<bool>(deleted.value);
    }
    if (taskId.present) {
      map['task_id'] = Variable<String>(taskId.value);
    }
    if (projectId.present) {
      map['project_id'] = Variable<String>(projectId.value);
    }
    if (occurredUs.present) {
      map['occurred_us'] = Variable<int>(occurredUs.value);
    }
    if (minutes.present) {
      map['minutes'] = Variable<int>(minutes.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('WorkLogsCompanion(')
          ..write('id: $id, ')
          ..write('createdUs: $createdUs, ')
          ..write('updatedUs: $updatedUs, ')
          ..write('version: $version, ')
          ..write('modifiedBy: $modifiedBy, ')
          ..write('deleted: $deleted, ')
          ..write('taskId: $taskId, ')
          ..write('projectId: $projectId, ')
          ..write('occurredUs: $occurredUs, ')
          ..write('minutes: $minutes, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $RoutinesTable extends Routines
    with TableInfo<$RoutinesTable, RoutineRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $RoutinesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdUsMeta = const VerificationMeta(
    'createdUs',
  );
  @override
  late final GeneratedColumn<int> createdUs = GeneratedColumn<int>(
    'created_us',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedUsMeta = const VerificationMeta(
    'updatedUs',
  );
  @override
  late final GeneratedColumn<int> updatedUs = GeneratedColumn<int>(
    'updated_us',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _versionMeta = const VerificationMeta(
    'version',
  );
  @override
  late final GeneratedColumn<int> version = GeneratedColumn<int>(
    'version',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _modifiedByMeta = const VerificationMeta(
    'modifiedBy',
  );
  @override
  late final GeneratedColumn<String> modifiedBy = GeneratedColumn<String>(
    'modified_by',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deletedMeta = const VerificationMeta(
    'deleted',
  );
  @override
  late final GeneratedColumn<bool> deleted = GeneratedColumn<bool>(
    'deleted',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("deleted" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _payloadMeta = const VerificationMeta(
    'payload',
  );
  @override
  late final GeneratedColumn<String> payload = GeneratedColumn<String>(
    'payload',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    createdUs,
    updatedUs,
    version,
    modifiedBy,
    deleted,
    payload,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'routines';
  @override
  VerificationContext validateIntegrity(
    Insertable<RoutineRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('created_us')) {
      context.handle(
        _createdUsMeta,
        createdUs.isAcceptableOrUnknown(data['created_us']!, _createdUsMeta),
      );
    } else if (isInserting) {
      context.missing(_createdUsMeta);
    }
    if (data.containsKey('updated_us')) {
      context.handle(
        _updatedUsMeta,
        updatedUs.isAcceptableOrUnknown(data['updated_us']!, _updatedUsMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedUsMeta);
    }
    if (data.containsKey('version')) {
      context.handle(
        _versionMeta,
        version.isAcceptableOrUnknown(data['version']!, _versionMeta),
      );
    } else if (isInserting) {
      context.missing(_versionMeta);
    }
    if (data.containsKey('modified_by')) {
      context.handle(
        _modifiedByMeta,
        modifiedBy.isAcceptableOrUnknown(data['modified_by']!, _modifiedByMeta),
      );
    } else if (isInserting) {
      context.missing(_modifiedByMeta);
    }
    if (data.containsKey('deleted')) {
      context.handle(
        _deletedMeta,
        deleted.isAcceptableOrUnknown(data['deleted']!, _deletedMeta),
      );
    }
    if (data.containsKey('payload')) {
      context.handle(
        _payloadMeta,
        payload.isAcceptableOrUnknown(data['payload']!, _payloadMeta),
      );
    } else if (isInserting) {
      context.missing(_payloadMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  RoutineRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return RoutineRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      createdUs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_us'],
      )!,
      updatedUs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_us'],
      )!,
      version: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}version'],
      )!,
      modifiedBy: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}modified_by'],
      )!,
      deleted: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}deleted'],
      )!,
      payload: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}payload'],
      )!,
    );
  }

  @override
  $RoutinesTable createAlias(String alias) {
    return $RoutinesTable(attachedDatabase, alias);
  }
}

class RoutineRow extends DataClass implements Insertable<RoutineRow> {
  final String id;
  final int createdUs;
  final int updatedUs;
  final int version;
  final String modifiedBy;
  final bool deleted;
  final String payload;
  const RoutineRow({
    required this.id,
    required this.createdUs,
    required this.updatedUs,
    required this.version,
    required this.modifiedBy,
    required this.deleted,
    required this.payload,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['created_us'] = Variable<int>(createdUs);
    map['updated_us'] = Variable<int>(updatedUs);
    map['version'] = Variable<int>(version);
    map['modified_by'] = Variable<String>(modifiedBy);
    map['deleted'] = Variable<bool>(deleted);
    map['payload'] = Variable<String>(payload);
    return map;
  }

  RoutinesCompanion toCompanion(bool nullToAbsent) {
    return RoutinesCompanion(
      id: Value(id),
      createdUs: Value(createdUs),
      updatedUs: Value(updatedUs),
      version: Value(version),
      modifiedBy: Value(modifiedBy),
      deleted: Value(deleted),
      payload: Value(payload),
    );
  }

  factory RoutineRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return RoutineRow(
      id: serializer.fromJson<String>(json['id']),
      createdUs: serializer.fromJson<int>(json['createdUs']),
      updatedUs: serializer.fromJson<int>(json['updatedUs']),
      version: serializer.fromJson<int>(json['version']),
      modifiedBy: serializer.fromJson<String>(json['modifiedBy']),
      deleted: serializer.fromJson<bool>(json['deleted']),
      payload: serializer.fromJson<String>(json['payload']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'createdUs': serializer.toJson<int>(createdUs),
      'updatedUs': serializer.toJson<int>(updatedUs),
      'version': serializer.toJson<int>(version),
      'modifiedBy': serializer.toJson<String>(modifiedBy),
      'deleted': serializer.toJson<bool>(deleted),
      'payload': serializer.toJson<String>(payload),
    };
  }

  RoutineRow copyWith({
    String? id,
    int? createdUs,
    int? updatedUs,
    int? version,
    String? modifiedBy,
    bool? deleted,
    String? payload,
  }) => RoutineRow(
    id: id ?? this.id,
    createdUs: createdUs ?? this.createdUs,
    updatedUs: updatedUs ?? this.updatedUs,
    version: version ?? this.version,
    modifiedBy: modifiedBy ?? this.modifiedBy,
    deleted: deleted ?? this.deleted,
    payload: payload ?? this.payload,
  );
  RoutineRow copyWithCompanion(RoutinesCompanion data) {
    return RoutineRow(
      id: data.id.present ? data.id.value : this.id,
      createdUs: data.createdUs.present ? data.createdUs.value : this.createdUs,
      updatedUs: data.updatedUs.present ? data.updatedUs.value : this.updatedUs,
      version: data.version.present ? data.version.value : this.version,
      modifiedBy: data.modifiedBy.present
          ? data.modifiedBy.value
          : this.modifiedBy,
      deleted: data.deleted.present ? data.deleted.value : this.deleted,
      payload: data.payload.present ? data.payload.value : this.payload,
    );
  }

  @override
  String toString() {
    return (StringBuffer('RoutineRow(')
          ..write('id: $id, ')
          ..write('createdUs: $createdUs, ')
          ..write('updatedUs: $updatedUs, ')
          ..write('version: $version, ')
          ..write('modifiedBy: $modifiedBy, ')
          ..write('deleted: $deleted, ')
          ..write('payload: $payload')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    createdUs,
    updatedUs,
    version,
    modifiedBy,
    deleted,
    payload,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is RoutineRow &&
          other.id == this.id &&
          other.createdUs == this.createdUs &&
          other.updatedUs == this.updatedUs &&
          other.version == this.version &&
          other.modifiedBy == this.modifiedBy &&
          other.deleted == this.deleted &&
          other.payload == this.payload);
}

class RoutinesCompanion extends UpdateCompanion<RoutineRow> {
  final Value<String> id;
  final Value<int> createdUs;
  final Value<int> updatedUs;
  final Value<int> version;
  final Value<String> modifiedBy;
  final Value<bool> deleted;
  final Value<String> payload;
  final Value<int> rowid;
  const RoutinesCompanion({
    this.id = const Value.absent(),
    this.createdUs = const Value.absent(),
    this.updatedUs = const Value.absent(),
    this.version = const Value.absent(),
    this.modifiedBy = const Value.absent(),
    this.deleted = const Value.absent(),
    this.payload = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  RoutinesCompanion.insert({
    required String id,
    required int createdUs,
    required int updatedUs,
    required int version,
    required String modifiedBy,
    this.deleted = const Value.absent(),
    required String payload,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       createdUs = Value(createdUs),
       updatedUs = Value(updatedUs),
       version = Value(version),
       modifiedBy = Value(modifiedBy),
       payload = Value(payload);
  static Insertable<RoutineRow> custom({
    Expression<String>? id,
    Expression<int>? createdUs,
    Expression<int>? updatedUs,
    Expression<int>? version,
    Expression<String>? modifiedBy,
    Expression<bool>? deleted,
    Expression<String>? payload,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (createdUs != null) 'created_us': createdUs,
      if (updatedUs != null) 'updated_us': updatedUs,
      if (version != null) 'version': version,
      if (modifiedBy != null) 'modified_by': modifiedBy,
      if (deleted != null) 'deleted': deleted,
      if (payload != null) 'payload': payload,
      if (rowid != null) 'rowid': rowid,
    });
  }

  RoutinesCompanion copyWith({
    Value<String>? id,
    Value<int>? createdUs,
    Value<int>? updatedUs,
    Value<int>? version,
    Value<String>? modifiedBy,
    Value<bool>? deleted,
    Value<String>? payload,
    Value<int>? rowid,
  }) {
    return RoutinesCompanion(
      id: id ?? this.id,
      createdUs: createdUs ?? this.createdUs,
      updatedUs: updatedUs ?? this.updatedUs,
      version: version ?? this.version,
      modifiedBy: modifiedBy ?? this.modifiedBy,
      deleted: deleted ?? this.deleted,
      payload: payload ?? this.payload,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (createdUs.present) {
      map['created_us'] = Variable<int>(createdUs.value);
    }
    if (updatedUs.present) {
      map['updated_us'] = Variable<int>(updatedUs.value);
    }
    if (version.present) {
      map['version'] = Variable<int>(version.value);
    }
    if (modifiedBy.present) {
      map['modified_by'] = Variable<String>(modifiedBy.value);
    }
    if (deleted.present) {
      map['deleted'] = Variable<bool>(deleted.value);
    }
    if (payload.present) {
      map['payload'] = Variable<String>(payload.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('RoutinesCompanion(')
          ..write('id: $id, ')
          ..write('createdUs: $createdUs, ')
          ..write('updatedUs: $updatedUs, ')
          ..write('version: $version, ')
          ..write('modifiedBy: $modifiedBy, ')
          ..write('deleted: $deleted, ')
          ..write('payload: $payload, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $AlarmMarksTable extends AlarmMarks
    with TableInfo<$AlarmMarksTable, AlarmMark> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AlarmMarksTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdUsMeta = const VerificationMeta(
    'createdUs',
  );
  @override
  late final GeneratedColumn<int> createdUs = GeneratedColumn<int>(
    'created_us',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedUsMeta = const VerificationMeta(
    'updatedUs',
  );
  @override
  late final GeneratedColumn<int> updatedUs = GeneratedColumn<int>(
    'updated_us',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _versionMeta = const VerificationMeta(
    'version',
  );
  @override
  late final GeneratedColumn<int> version = GeneratedColumn<int>(
    'version',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _modifiedByMeta = const VerificationMeta(
    'modifiedBy',
  );
  @override
  late final GeneratedColumn<String> modifiedBy = GeneratedColumn<String>(
    'modified_by',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deletedMeta = const VerificationMeta(
    'deleted',
  );
  @override
  late final GeneratedColumn<bool> deleted = GeneratedColumn<bool>(
    'deleted',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("deleted" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _fingerprintMeta = const VerificationMeta(
    'fingerprint',
  );
  @override
  late final GeneratedColumn<String> fingerprint = GeneratedColumn<String>(
    'fingerprint',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _snoozeUsMeta = const VerificationMeta(
    'snoozeUs',
  );
  @override
  late final GeneratedColumn<int> snoozeUs = GeneratedColumn<int>(
    'snooze_us',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    createdUs,
    updatedUs,
    version,
    modifiedBy,
    deleted,
    fingerprint,
    snoozeUs,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'alarm_marks';
  @override
  VerificationContext validateIntegrity(
    Insertable<AlarmMark> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('created_us')) {
      context.handle(
        _createdUsMeta,
        createdUs.isAcceptableOrUnknown(data['created_us']!, _createdUsMeta),
      );
    } else if (isInserting) {
      context.missing(_createdUsMeta);
    }
    if (data.containsKey('updated_us')) {
      context.handle(
        _updatedUsMeta,
        updatedUs.isAcceptableOrUnknown(data['updated_us']!, _updatedUsMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedUsMeta);
    }
    if (data.containsKey('version')) {
      context.handle(
        _versionMeta,
        version.isAcceptableOrUnknown(data['version']!, _versionMeta),
      );
    } else if (isInserting) {
      context.missing(_versionMeta);
    }
    if (data.containsKey('modified_by')) {
      context.handle(
        _modifiedByMeta,
        modifiedBy.isAcceptableOrUnknown(data['modified_by']!, _modifiedByMeta),
      );
    } else if (isInserting) {
      context.missing(_modifiedByMeta);
    }
    if (data.containsKey('deleted')) {
      context.handle(
        _deletedMeta,
        deleted.isAcceptableOrUnknown(data['deleted']!, _deletedMeta),
      );
    }
    if (data.containsKey('fingerprint')) {
      context.handle(
        _fingerprintMeta,
        fingerprint.isAcceptableOrUnknown(
          data['fingerprint']!,
          _fingerprintMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_fingerprintMeta);
    }
    if (data.containsKey('snooze_us')) {
      context.handle(
        _snoozeUsMeta,
        snoozeUs.isAcceptableOrUnknown(data['snooze_us']!, _snoozeUsMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  AlarmMark map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AlarmMark(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      createdUs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_us'],
      )!,
      updatedUs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_us'],
      )!,
      version: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}version'],
      )!,
      modifiedBy: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}modified_by'],
      )!,
      deleted: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}deleted'],
      )!,
      fingerprint: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}fingerprint'],
      )!,
      snoozeUs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}snooze_us'],
      ),
    );
  }

  @override
  $AlarmMarksTable createAlias(String alias) {
    return $AlarmMarksTable(attachedDatabase, alias);
  }
}

class AlarmMark extends DataClass implements Insertable<AlarmMark> {
  final String id;
  final int createdUs;
  final int updatedUs;
  final int version;
  final String modifiedBy;
  final bool deleted;
  final String fingerprint;
  final int? snoozeUs;
  const AlarmMark({
    required this.id,
    required this.createdUs,
    required this.updatedUs,
    required this.version,
    required this.modifiedBy,
    required this.deleted,
    required this.fingerprint,
    this.snoozeUs,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['created_us'] = Variable<int>(createdUs);
    map['updated_us'] = Variable<int>(updatedUs);
    map['version'] = Variable<int>(version);
    map['modified_by'] = Variable<String>(modifiedBy);
    map['deleted'] = Variable<bool>(deleted);
    map['fingerprint'] = Variable<String>(fingerprint);
    if (!nullToAbsent || snoozeUs != null) {
      map['snooze_us'] = Variable<int>(snoozeUs);
    }
    return map;
  }

  AlarmMarksCompanion toCompanion(bool nullToAbsent) {
    return AlarmMarksCompanion(
      id: Value(id),
      createdUs: Value(createdUs),
      updatedUs: Value(updatedUs),
      version: Value(version),
      modifiedBy: Value(modifiedBy),
      deleted: Value(deleted),
      fingerprint: Value(fingerprint),
      snoozeUs: snoozeUs == null && nullToAbsent
          ? const Value.absent()
          : Value(snoozeUs),
    );
  }

  factory AlarmMark.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AlarmMark(
      id: serializer.fromJson<String>(json['id']),
      createdUs: serializer.fromJson<int>(json['createdUs']),
      updatedUs: serializer.fromJson<int>(json['updatedUs']),
      version: serializer.fromJson<int>(json['version']),
      modifiedBy: serializer.fromJson<String>(json['modifiedBy']),
      deleted: serializer.fromJson<bool>(json['deleted']),
      fingerprint: serializer.fromJson<String>(json['fingerprint']),
      snoozeUs: serializer.fromJson<int?>(json['snoozeUs']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'createdUs': serializer.toJson<int>(createdUs),
      'updatedUs': serializer.toJson<int>(updatedUs),
      'version': serializer.toJson<int>(version),
      'modifiedBy': serializer.toJson<String>(modifiedBy),
      'deleted': serializer.toJson<bool>(deleted),
      'fingerprint': serializer.toJson<String>(fingerprint),
      'snoozeUs': serializer.toJson<int?>(snoozeUs),
    };
  }

  AlarmMark copyWith({
    String? id,
    int? createdUs,
    int? updatedUs,
    int? version,
    String? modifiedBy,
    bool? deleted,
    String? fingerprint,
    Value<int?> snoozeUs = const Value.absent(),
  }) => AlarmMark(
    id: id ?? this.id,
    createdUs: createdUs ?? this.createdUs,
    updatedUs: updatedUs ?? this.updatedUs,
    version: version ?? this.version,
    modifiedBy: modifiedBy ?? this.modifiedBy,
    deleted: deleted ?? this.deleted,
    fingerprint: fingerprint ?? this.fingerprint,
    snoozeUs: snoozeUs.present ? snoozeUs.value : this.snoozeUs,
  );
  AlarmMark copyWithCompanion(AlarmMarksCompanion data) {
    return AlarmMark(
      id: data.id.present ? data.id.value : this.id,
      createdUs: data.createdUs.present ? data.createdUs.value : this.createdUs,
      updatedUs: data.updatedUs.present ? data.updatedUs.value : this.updatedUs,
      version: data.version.present ? data.version.value : this.version,
      modifiedBy: data.modifiedBy.present
          ? data.modifiedBy.value
          : this.modifiedBy,
      deleted: data.deleted.present ? data.deleted.value : this.deleted,
      fingerprint: data.fingerprint.present
          ? data.fingerprint.value
          : this.fingerprint,
      snoozeUs: data.snoozeUs.present ? data.snoozeUs.value : this.snoozeUs,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AlarmMark(')
          ..write('id: $id, ')
          ..write('createdUs: $createdUs, ')
          ..write('updatedUs: $updatedUs, ')
          ..write('version: $version, ')
          ..write('modifiedBy: $modifiedBy, ')
          ..write('deleted: $deleted, ')
          ..write('fingerprint: $fingerprint, ')
          ..write('snoozeUs: $snoozeUs')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    createdUs,
    updatedUs,
    version,
    modifiedBy,
    deleted,
    fingerprint,
    snoozeUs,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AlarmMark &&
          other.id == this.id &&
          other.createdUs == this.createdUs &&
          other.updatedUs == this.updatedUs &&
          other.version == this.version &&
          other.modifiedBy == this.modifiedBy &&
          other.deleted == this.deleted &&
          other.fingerprint == this.fingerprint &&
          other.snoozeUs == this.snoozeUs);
}

class AlarmMarksCompanion extends UpdateCompanion<AlarmMark> {
  final Value<String> id;
  final Value<int> createdUs;
  final Value<int> updatedUs;
  final Value<int> version;
  final Value<String> modifiedBy;
  final Value<bool> deleted;
  final Value<String> fingerprint;
  final Value<int?> snoozeUs;
  final Value<int> rowid;
  const AlarmMarksCompanion({
    this.id = const Value.absent(),
    this.createdUs = const Value.absent(),
    this.updatedUs = const Value.absent(),
    this.version = const Value.absent(),
    this.modifiedBy = const Value.absent(),
    this.deleted = const Value.absent(),
    this.fingerprint = const Value.absent(),
    this.snoozeUs = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AlarmMarksCompanion.insert({
    required String id,
    required int createdUs,
    required int updatedUs,
    required int version,
    required String modifiedBy,
    this.deleted = const Value.absent(),
    required String fingerprint,
    this.snoozeUs = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       createdUs = Value(createdUs),
       updatedUs = Value(updatedUs),
       version = Value(version),
       modifiedBy = Value(modifiedBy),
       fingerprint = Value(fingerprint);
  static Insertable<AlarmMark> custom({
    Expression<String>? id,
    Expression<int>? createdUs,
    Expression<int>? updatedUs,
    Expression<int>? version,
    Expression<String>? modifiedBy,
    Expression<bool>? deleted,
    Expression<String>? fingerprint,
    Expression<int>? snoozeUs,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (createdUs != null) 'created_us': createdUs,
      if (updatedUs != null) 'updated_us': updatedUs,
      if (version != null) 'version': version,
      if (modifiedBy != null) 'modified_by': modifiedBy,
      if (deleted != null) 'deleted': deleted,
      if (fingerprint != null) 'fingerprint': fingerprint,
      if (snoozeUs != null) 'snooze_us': snoozeUs,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AlarmMarksCompanion copyWith({
    Value<String>? id,
    Value<int>? createdUs,
    Value<int>? updatedUs,
    Value<int>? version,
    Value<String>? modifiedBy,
    Value<bool>? deleted,
    Value<String>? fingerprint,
    Value<int?>? snoozeUs,
    Value<int>? rowid,
  }) {
    return AlarmMarksCompanion(
      id: id ?? this.id,
      createdUs: createdUs ?? this.createdUs,
      updatedUs: updatedUs ?? this.updatedUs,
      version: version ?? this.version,
      modifiedBy: modifiedBy ?? this.modifiedBy,
      deleted: deleted ?? this.deleted,
      fingerprint: fingerprint ?? this.fingerprint,
      snoozeUs: snoozeUs ?? this.snoozeUs,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (createdUs.present) {
      map['created_us'] = Variable<int>(createdUs.value);
    }
    if (updatedUs.present) {
      map['updated_us'] = Variable<int>(updatedUs.value);
    }
    if (version.present) {
      map['version'] = Variable<int>(version.value);
    }
    if (modifiedBy.present) {
      map['modified_by'] = Variable<String>(modifiedBy.value);
    }
    if (deleted.present) {
      map['deleted'] = Variable<bool>(deleted.value);
    }
    if (fingerprint.present) {
      map['fingerprint'] = Variable<String>(fingerprint.value);
    }
    if (snoozeUs.present) {
      map['snooze_us'] = Variable<int>(snoozeUs.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AlarmMarksCompanion(')
          ..write('id: $id, ')
          ..write('createdUs: $createdUs, ')
          ..write('updatedUs: $updatedUs, ')
          ..write('version: $version, ')
          ..write('modifiedBy: $modifiedBy, ')
          ..write('deleted: $deleted, ')
          ..write('fingerprint: $fingerprint, ')
          ..write('snoozeUs: $snoozeUs, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SavedFiltersTable extends SavedFilters
    with TableInfo<$SavedFiltersTable, SavedFilter> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SavedFiltersTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdUsMeta = const VerificationMeta(
    'createdUs',
  );
  @override
  late final GeneratedColumn<int> createdUs = GeneratedColumn<int>(
    'created_us',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedUsMeta = const VerificationMeta(
    'updatedUs',
  );
  @override
  late final GeneratedColumn<int> updatedUs = GeneratedColumn<int>(
    'updated_us',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _versionMeta = const VerificationMeta(
    'version',
  );
  @override
  late final GeneratedColumn<int> version = GeneratedColumn<int>(
    'version',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _modifiedByMeta = const VerificationMeta(
    'modifiedBy',
  );
  @override
  late final GeneratedColumn<String> modifiedBy = GeneratedColumn<String>(
    'modified_by',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deletedMeta = const VerificationMeta(
    'deleted',
  );
  @override
  late final GeneratedColumn<bool> deleted = GeneratedColumn<bool>(
    'deleted',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("deleted" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _listIdMeta = const VerificationMeta('listId');
  @override
  late final GeneratedColumn<String> listId = GeneratedColumn<String>(
    'list_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES task_lists (id)',
    ),
  );
  static const VerificationMeta _queryMeta = const VerificationMeta('query');
  @override
  late final GeneratedColumn<String> query = GeneratedColumn<String>(
    'query',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _horizonMeta = const VerificationMeta(
    'horizon',
  );
  @override
  late final GeneratedColumn<int> horizon = GeneratedColumn<int>(
    'horizon',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _finishedMeta = const VerificationMeta(
    'finished',
  );
  @override
  late final GeneratedColumn<bool> finished = GeneratedColumn<bool>(
    'finished',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("finished" IN (0, 1))',
    ),
  );
  static const VerificationMeta _starredMeta = const VerificationMeta(
    'starred',
  );
  @override
  late final GeneratedColumn<bool> starred = GeneratedColumn<bool>(
    'starred',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("starred" IN (0, 1))',
    ),
  );
  static const VerificationMeta _priorityMeta = const VerificationMeta(
    'priority',
  );
  @override
  late final GeneratedColumn<int> priority = GeneratedColumn<int>(
    'priority',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    createdUs,
    updatedUs,
    version,
    modifiedBy,
    deleted,
    name,
    listId,
    query,
    horizon,
    finished,
    starred,
    priority,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'saved_filters';
  @override
  VerificationContext validateIntegrity(
    Insertable<SavedFilter> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('created_us')) {
      context.handle(
        _createdUsMeta,
        createdUs.isAcceptableOrUnknown(data['created_us']!, _createdUsMeta),
      );
    } else if (isInserting) {
      context.missing(_createdUsMeta);
    }
    if (data.containsKey('updated_us')) {
      context.handle(
        _updatedUsMeta,
        updatedUs.isAcceptableOrUnknown(data['updated_us']!, _updatedUsMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedUsMeta);
    }
    if (data.containsKey('version')) {
      context.handle(
        _versionMeta,
        version.isAcceptableOrUnknown(data['version']!, _versionMeta),
      );
    } else if (isInserting) {
      context.missing(_versionMeta);
    }
    if (data.containsKey('modified_by')) {
      context.handle(
        _modifiedByMeta,
        modifiedBy.isAcceptableOrUnknown(data['modified_by']!, _modifiedByMeta),
      );
    } else if (isInserting) {
      context.missing(_modifiedByMeta);
    }
    if (data.containsKey('deleted')) {
      context.handle(
        _deletedMeta,
        deleted.isAcceptableOrUnknown(data['deleted']!, _deletedMeta),
      );
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('list_id')) {
      context.handle(
        _listIdMeta,
        listId.isAcceptableOrUnknown(data['list_id']!, _listIdMeta),
      );
    }
    if (data.containsKey('query')) {
      context.handle(
        _queryMeta,
        query.isAcceptableOrUnknown(data['query']!, _queryMeta),
      );
    } else if (isInserting) {
      context.missing(_queryMeta);
    }
    if (data.containsKey('horizon')) {
      context.handle(
        _horizonMeta,
        horizon.isAcceptableOrUnknown(data['horizon']!, _horizonMeta),
      );
    }
    if (data.containsKey('finished')) {
      context.handle(
        _finishedMeta,
        finished.isAcceptableOrUnknown(data['finished']!, _finishedMeta),
      );
    } else if (isInserting) {
      context.missing(_finishedMeta);
    }
    if (data.containsKey('starred')) {
      context.handle(
        _starredMeta,
        starred.isAcceptableOrUnknown(data['starred']!, _starredMeta),
      );
    } else if (isInserting) {
      context.missing(_starredMeta);
    }
    if (data.containsKey('priority')) {
      context.handle(
        _priorityMeta,
        priority.isAcceptableOrUnknown(data['priority']!, _priorityMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  SavedFilter map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SavedFilter(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      createdUs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_us'],
      )!,
      updatedUs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_us'],
      )!,
      version: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}version'],
      )!,
      modifiedBy: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}modified_by'],
      )!,
      deleted: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}deleted'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      listId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}list_id'],
      ),
      query: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}query'],
      )!,
      horizon: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}horizon'],
      ),
      finished: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}finished'],
      )!,
      starred: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}starred'],
      )!,
      priority: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}priority'],
      ),
    );
  }

  @override
  $SavedFiltersTable createAlias(String alias) {
    return $SavedFiltersTable(attachedDatabase, alias);
  }
}

class SavedFilter extends DataClass implements Insertable<SavedFilter> {
  final String id;
  final int createdUs;
  final int updatedUs;
  final int version;
  final String modifiedBy;
  final bool deleted;
  final String name;
  final String? listId;
  final String query;
  final int? horizon;
  final bool finished;
  final bool starred;
  final int? priority;
  const SavedFilter({
    required this.id,
    required this.createdUs,
    required this.updatedUs,
    required this.version,
    required this.modifiedBy,
    required this.deleted,
    required this.name,
    this.listId,
    required this.query,
    this.horizon,
    required this.finished,
    required this.starred,
    this.priority,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['created_us'] = Variable<int>(createdUs);
    map['updated_us'] = Variable<int>(updatedUs);
    map['version'] = Variable<int>(version);
    map['modified_by'] = Variable<String>(modifiedBy);
    map['deleted'] = Variable<bool>(deleted);
    map['name'] = Variable<String>(name);
    if (!nullToAbsent || listId != null) {
      map['list_id'] = Variable<String>(listId);
    }
    map['query'] = Variable<String>(query);
    if (!nullToAbsent || horizon != null) {
      map['horizon'] = Variable<int>(horizon);
    }
    map['finished'] = Variable<bool>(finished);
    map['starred'] = Variable<bool>(starred);
    if (!nullToAbsent || priority != null) {
      map['priority'] = Variable<int>(priority);
    }
    return map;
  }

  SavedFiltersCompanion toCompanion(bool nullToAbsent) {
    return SavedFiltersCompanion(
      id: Value(id),
      createdUs: Value(createdUs),
      updatedUs: Value(updatedUs),
      version: Value(version),
      modifiedBy: Value(modifiedBy),
      deleted: Value(deleted),
      name: Value(name),
      listId: listId == null && nullToAbsent
          ? const Value.absent()
          : Value(listId),
      query: Value(query),
      horizon: horizon == null && nullToAbsent
          ? const Value.absent()
          : Value(horizon),
      finished: Value(finished),
      starred: Value(starred),
      priority: priority == null && nullToAbsent
          ? const Value.absent()
          : Value(priority),
    );
  }

  factory SavedFilter.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SavedFilter(
      id: serializer.fromJson<String>(json['id']),
      createdUs: serializer.fromJson<int>(json['createdUs']),
      updatedUs: serializer.fromJson<int>(json['updatedUs']),
      version: serializer.fromJson<int>(json['version']),
      modifiedBy: serializer.fromJson<String>(json['modifiedBy']),
      deleted: serializer.fromJson<bool>(json['deleted']),
      name: serializer.fromJson<String>(json['name']),
      listId: serializer.fromJson<String?>(json['listId']),
      query: serializer.fromJson<String>(json['query']),
      horizon: serializer.fromJson<int?>(json['horizon']),
      finished: serializer.fromJson<bool>(json['finished']),
      starred: serializer.fromJson<bool>(json['starred']),
      priority: serializer.fromJson<int?>(json['priority']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'createdUs': serializer.toJson<int>(createdUs),
      'updatedUs': serializer.toJson<int>(updatedUs),
      'version': serializer.toJson<int>(version),
      'modifiedBy': serializer.toJson<String>(modifiedBy),
      'deleted': serializer.toJson<bool>(deleted),
      'name': serializer.toJson<String>(name),
      'listId': serializer.toJson<String?>(listId),
      'query': serializer.toJson<String>(query),
      'horizon': serializer.toJson<int?>(horizon),
      'finished': serializer.toJson<bool>(finished),
      'starred': serializer.toJson<bool>(starred),
      'priority': serializer.toJson<int?>(priority),
    };
  }

  SavedFilter copyWith({
    String? id,
    int? createdUs,
    int? updatedUs,
    int? version,
    String? modifiedBy,
    bool? deleted,
    String? name,
    Value<String?> listId = const Value.absent(),
    String? query,
    Value<int?> horizon = const Value.absent(),
    bool? finished,
    bool? starred,
    Value<int?> priority = const Value.absent(),
  }) => SavedFilter(
    id: id ?? this.id,
    createdUs: createdUs ?? this.createdUs,
    updatedUs: updatedUs ?? this.updatedUs,
    version: version ?? this.version,
    modifiedBy: modifiedBy ?? this.modifiedBy,
    deleted: deleted ?? this.deleted,
    name: name ?? this.name,
    listId: listId.present ? listId.value : this.listId,
    query: query ?? this.query,
    horizon: horizon.present ? horizon.value : this.horizon,
    finished: finished ?? this.finished,
    starred: starred ?? this.starred,
    priority: priority.present ? priority.value : this.priority,
  );
  SavedFilter copyWithCompanion(SavedFiltersCompanion data) {
    return SavedFilter(
      id: data.id.present ? data.id.value : this.id,
      createdUs: data.createdUs.present ? data.createdUs.value : this.createdUs,
      updatedUs: data.updatedUs.present ? data.updatedUs.value : this.updatedUs,
      version: data.version.present ? data.version.value : this.version,
      modifiedBy: data.modifiedBy.present
          ? data.modifiedBy.value
          : this.modifiedBy,
      deleted: data.deleted.present ? data.deleted.value : this.deleted,
      name: data.name.present ? data.name.value : this.name,
      listId: data.listId.present ? data.listId.value : this.listId,
      query: data.query.present ? data.query.value : this.query,
      horizon: data.horizon.present ? data.horizon.value : this.horizon,
      finished: data.finished.present ? data.finished.value : this.finished,
      starred: data.starred.present ? data.starred.value : this.starred,
      priority: data.priority.present ? data.priority.value : this.priority,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SavedFilter(')
          ..write('id: $id, ')
          ..write('createdUs: $createdUs, ')
          ..write('updatedUs: $updatedUs, ')
          ..write('version: $version, ')
          ..write('modifiedBy: $modifiedBy, ')
          ..write('deleted: $deleted, ')
          ..write('name: $name, ')
          ..write('listId: $listId, ')
          ..write('query: $query, ')
          ..write('horizon: $horizon, ')
          ..write('finished: $finished, ')
          ..write('starred: $starred, ')
          ..write('priority: $priority')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    createdUs,
    updatedUs,
    version,
    modifiedBy,
    deleted,
    name,
    listId,
    query,
    horizon,
    finished,
    starred,
    priority,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SavedFilter &&
          other.id == this.id &&
          other.createdUs == this.createdUs &&
          other.updatedUs == this.updatedUs &&
          other.version == this.version &&
          other.modifiedBy == this.modifiedBy &&
          other.deleted == this.deleted &&
          other.name == this.name &&
          other.listId == this.listId &&
          other.query == this.query &&
          other.horizon == this.horizon &&
          other.finished == this.finished &&
          other.starred == this.starred &&
          other.priority == this.priority);
}

class SavedFiltersCompanion extends UpdateCompanion<SavedFilter> {
  final Value<String> id;
  final Value<int> createdUs;
  final Value<int> updatedUs;
  final Value<int> version;
  final Value<String> modifiedBy;
  final Value<bool> deleted;
  final Value<String> name;
  final Value<String?> listId;
  final Value<String> query;
  final Value<int?> horizon;
  final Value<bool> finished;
  final Value<bool> starred;
  final Value<int?> priority;
  final Value<int> rowid;
  const SavedFiltersCompanion({
    this.id = const Value.absent(),
    this.createdUs = const Value.absent(),
    this.updatedUs = const Value.absent(),
    this.version = const Value.absent(),
    this.modifiedBy = const Value.absent(),
    this.deleted = const Value.absent(),
    this.name = const Value.absent(),
    this.listId = const Value.absent(),
    this.query = const Value.absent(),
    this.horizon = const Value.absent(),
    this.finished = const Value.absent(),
    this.starred = const Value.absent(),
    this.priority = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SavedFiltersCompanion.insert({
    required String id,
    required int createdUs,
    required int updatedUs,
    required int version,
    required String modifiedBy,
    this.deleted = const Value.absent(),
    required String name,
    this.listId = const Value.absent(),
    required String query,
    this.horizon = const Value.absent(),
    required bool finished,
    required bool starred,
    this.priority = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       createdUs = Value(createdUs),
       updatedUs = Value(updatedUs),
       version = Value(version),
       modifiedBy = Value(modifiedBy),
       name = Value(name),
       query = Value(query),
       finished = Value(finished),
       starred = Value(starred);
  static Insertable<SavedFilter> custom({
    Expression<String>? id,
    Expression<int>? createdUs,
    Expression<int>? updatedUs,
    Expression<int>? version,
    Expression<String>? modifiedBy,
    Expression<bool>? deleted,
    Expression<String>? name,
    Expression<String>? listId,
    Expression<String>? query,
    Expression<int>? horizon,
    Expression<bool>? finished,
    Expression<bool>? starred,
    Expression<int>? priority,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (createdUs != null) 'created_us': createdUs,
      if (updatedUs != null) 'updated_us': updatedUs,
      if (version != null) 'version': version,
      if (modifiedBy != null) 'modified_by': modifiedBy,
      if (deleted != null) 'deleted': deleted,
      if (name != null) 'name': name,
      if (listId != null) 'list_id': listId,
      if (query != null) 'query': query,
      if (horizon != null) 'horizon': horizon,
      if (finished != null) 'finished': finished,
      if (starred != null) 'starred': starred,
      if (priority != null) 'priority': priority,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SavedFiltersCompanion copyWith({
    Value<String>? id,
    Value<int>? createdUs,
    Value<int>? updatedUs,
    Value<int>? version,
    Value<String>? modifiedBy,
    Value<bool>? deleted,
    Value<String>? name,
    Value<String?>? listId,
    Value<String>? query,
    Value<int?>? horizon,
    Value<bool>? finished,
    Value<bool>? starred,
    Value<int?>? priority,
    Value<int>? rowid,
  }) {
    return SavedFiltersCompanion(
      id: id ?? this.id,
      createdUs: createdUs ?? this.createdUs,
      updatedUs: updatedUs ?? this.updatedUs,
      version: version ?? this.version,
      modifiedBy: modifiedBy ?? this.modifiedBy,
      deleted: deleted ?? this.deleted,
      name: name ?? this.name,
      listId: listId ?? this.listId,
      query: query ?? this.query,
      horizon: horizon ?? this.horizon,
      finished: finished ?? this.finished,
      starred: starred ?? this.starred,
      priority: priority ?? this.priority,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (createdUs.present) {
      map['created_us'] = Variable<int>(createdUs.value);
    }
    if (updatedUs.present) {
      map['updated_us'] = Variable<int>(updatedUs.value);
    }
    if (version.present) {
      map['version'] = Variable<int>(version.value);
    }
    if (modifiedBy.present) {
      map['modified_by'] = Variable<String>(modifiedBy.value);
    }
    if (deleted.present) {
      map['deleted'] = Variable<bool>(deleted.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (listId.present) {
      map['list_id'] = Variable<String>(listId.value);
    }
    if (query.present) {
      map['query'] = Variable<String>(query.value);
    }
    if (horizon.present) {
      map['horizon'] = Variable<int>(horizon.value);
    }
    if (finished.present) {
      map['finished'] = Variable<bool>(finished.value);
    }
    if (starred.present) {
      map['starred'] = Variable<bool>(starred.value);
    }
    if (priority.present) {
      map['priority'] = Variable<int>(priority.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SavedFiltersCompanion(')
          ..write('id: $id, ')
          ..write('createdUs: $createdUs, ')
          ..write('updatedUs: $updatedUs, ')
          ..write('version: $version, ')
          ..write('modifiedBy: $modifiedBy, ')
          ..write('deleted: $deleted, ')
          ..write('name: $name, ')
          ..write('listId: $listId, ')
          ..write('query: $query, ')
          ..write('horizon: $horizon, ')
          ..write('finished: $finished, ')
          ..write('starred: $starred, ')
          ..write('priority: $priority, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $TaskFilesTable extends TaskFiles
    with TableInfo<$TaskFilesTable, TaskFile> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TaskFilesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdUsMeta = const VerificationMeta(
    'createdUs',
  );
  @override
  late final GeneratedColumn<int> createdUs = GeneratedColumn<int>(
    'created_us',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedUsMeta = const VerificationMeta(
    'updatedUs',
  );
  @override
  late final GeneratedColumn<int> updatedUs = GeneratedColumn<int>(
    'updated_us',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _versionMeta = const VerificationMeta(
    'version',
  );
  @override
  late final GeneratedColumn<int> version = GeneratedColumn<int>(
    'version',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _modifiedByMeta = const VerificationMeta(
    'modifiedBy',
  );
  @override
  late final GeneratedColumn<String> modifiedBy = GeneratedColumn<String>(
    'modified_by',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deletedMeta = const VerificationMeta(
    'deleted',
  );
  @override
  late final GeneratedColumn<bool> deleted = GeneratedColumn<bool>(
    'deleted',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("deleted" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _taskIdMeta = const VerificationMeta('taskId');
  @override
  late final GeneratedColumn<String> taskId = GeneratedColumn<String>(
    'task_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES tasks (id)',
    ),
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _contentMeta = const VerificationMeta(
    'content',
  );
  @override
  late final GeneratedColumn<String> content = GeneratedColumn<String>(
    'content',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _digestMeta = const VerificationMeta('digest');
  @override
  late final GeneratedColumn<String> digest = GeneratedColumn<String>(
    'digest',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sizeMeta = const VerificationMeta('size');
  @override
  late final GeneratedColumn<int> size = GeneratedColumn<int>(
    'size',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    createdUs,
    updatedUs,
    version,
    modifiedBy,
    deleted,
    taskId,
    name,
    content,
    digest,
    size,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'task_files';
  @override
  VerificationContext validateIntegrity(
    Insertable<TaskFile> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('created_us')) {
      context.handle(
        _createdUsMeta,
        createdUs.isAcceptableOrUnknown(data['created_us']!, _createdUsMeta),
      );
    } else if (isInserting) {
      context.missing(_createdUsMeta);
    }
    if (data.containsKey('updated_us')) {
      context.handle(
        _updatedUsMeta,
        updatedUs.isAcceptableOrUnknown(data['updated_us']!, _updatedUsMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedUsMeta);
    }
    if (data.containsKey('version')) {
      context.handle(
        _versionMeta,
        version.isAcceptableOrUnknown(data['version']!, _versionMeta),
      );
    } else if (isInserting) {
      context.missing(_versionMeta);
    }
    if (data.containsKey('modified_by')) {
      context.handle(
        _modifiedByMeta,
        modifiedBy.isAcceptableOrUnknown(data['modified_by']!, _modifiedByMeta),
      );
    } else if (isInserting) {
      context.missing(_modifiedByMeta);
    }
    if (data.containsKey('deleted')) {
      context.handle(
        _deletedMeta,
        deleted.isAcceptableOrUnknown(data['deleted']!, _deletedMeta),
      );
    }
    if (data.containsKey('task_id')) {
      context.handle(
        _taskIdMeta,
        taskId.isAcceptableOrUnknown(data['task_id']!, _taskIdMeta),
      );
    } else if (isInserting) {
      context.missing(_taskIdMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('content')) {
      context.handle(
        _contentMeta,
        content.isAcceptableOrUnknown(data['content']!, _contentMeta),
      );
    } else if (isInserting) {
      context.missing(_contentMeta);
    }
    if (data.containsKey('digest')) {
      context.handle(
        _digestMeta,
        digest.isAcceptableOrUnknown(data['digest']!, _digestMeta),
      );
    } else if (isInserting) {
      context.missing(_digestMeta);
    }
    if (data.containsKey('size')) {
      context.handle(
        _sizeMeta,
        size.isAcceptableOrUnknown(data['size']!, _sizeMeta),
      );
    } else if (isInserting) {
      context.missing(_sizeMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  TaskFile map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return TaskFile(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      createdUs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_us'],
      )!,
      updatedUs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_us'],
      )!,
      version: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}version'],
      )!,
      modifiedBy: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}modified_by'],
      )!,
      deleted: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}deleted'],
      )!,
      taskId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}task_id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      content: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}content'],
      )!,
      digest: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}digest'],
      )!,
      size: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}size'],
      )!,
    );
  }

  @override
  $TaskFilesTable createAlias(String alias) {
    return $TaskFilesTable(attachedDatabase, alias);
  }
}

class TaskFile extends DataClass implements Insertable<TaskFile> {
  final String id;
  final int createdUs;
  final int updatedUs;
  final int version;
  final String modifiedBy;
  final bool deleted;
  final String taskId;
  final String name;
  final String content;
  final String digest;
  final int size;
  const TaskFile({
    required this.id,
    required this.createdUs,
    required this.updatedUs,
    required this.version,
    required this.modifiedBy,
    required this.deleted,
    required this.taskId,
    required this.name,
    required this.content,
    required this.digest,
    required this.size,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['created_us'] = Variable<int>(createdUs);
    map['updated_us'] = Variable<int>(updatedUs);
    map['version'] = Variable<int>(version);
    map['modified_by'] = Variable<String>(modifiedBy);
    map['deleted'] = Variable<bool>(deleted);
    map['task_id'] = Variable<String>(taskId);
    map['name'] = Variable<String>(name);
    map['content'] = Variable<String>(content);
    map['digest'] = Variable<String>(digest);
    map['size'] = Variable<int>(size);
    return map;
  }

  TaskFilesCompanion toCompanion(bool nullToAbsent) {
    return TaskFilesCompanion(
      id: Value(id),
      createdUs: Value(createdUs),
      updatedUs: Value(updatedUs),
      version: Value(version),
      modifiedBy: Value(modifiedBy),
      deleted: Value(deleted),
      taskId: Value(taskId),
      name: Value(name),
      content: Value(content),
      digest: Value(digest),
      size: Value(size),
    );
  }

  factory TaskFile.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return TaskFile(
      id: serializer.fromJson<String>(json['id']),
      createdUs: serializer.fromJson<int>(json['createdUs']),
      updatedUs: serializer.fromJson<int>(json['updatedUs']),
      version: serializer.fromJson<int>(json['version']),
      modifiedBy: serializer.fromJson<String>(json['modifiedBy']),
      deleted: serializer.fromJson<bool>(json['deleted']),
      taskId: serializer.fromJson<String>(json['taskId']),
      name: serializer.fromJson<String>(json['name']),
      content: serializer.fromJson<String>(json['content']),
      digest: serializer.fromJson<String>(json['digest']),
      size: serializer.fromJson<int>(json['size']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'createdUs': serializer.toJson<int>(createdUs),
      'updatedUs': serializer.toJson<int>(updatedUs),
      'version': serializer.toJson<int>(version),
      'modifiedBy': serializer.toJson<String>(modifiedBy),
      'deleted': serializer.toJson<bool>(deleted),
      'taskId': serializer.toJson<String>(taskId),
      'name': serializer.toJson<String>(name),
      'content': serializer.toJson<String>(content),
      'digest': serializer.toJson<String>(digest),
      'size': serializer.toJson<int>(size),
    };
  }

  TaskFile copyWith({
    String? id,
    int? createdUs,
    int? updatedUs,
    int? version,
    String? modifiedBy,
    bool? deleted,
    String? taskId,
    String? name,
    String? content,
    String? digest,
    int? size,
  }) => TaskFile(
    id: id ?? this.id,
    createdUs: createdUs ?? this.createdUs,
    updatedUs: updatedUs ?? this.updatedUs,
    version: version ?? this.version,
    modifiedBy: modifiedBy ?? this.modifiedBy,
    deleted: deleted ?? this.deleted,
    taskId: taskId ?? this.taskId,
    name: name ?? this.name,
    content: content ?? this.content,
    digest: digest ?? this.digest,
    size: size ?? this.size,
  );
  TaskFile copyWithCompanion(TaskFilesCompanion data) {
    return TaskFile(
      id: data.id.present ? data.id.value : this.id,
      createdUs: data.createdUs.present ? data.createdUs.value : this.createdUs,
      updatedUs: data.updatedUs.present ? data.updatedUs.value : this.updatedUs,
      version: data.version.present ? data.version.value : this.version,
      modifiedBy: data.modifiedBy.present
          ? data.modifiedBy.value
          : this.modifiedBy,
      deleted: data.deleted.present ? data.deleted.value : this.deleted,
      taskId: data.taskId.present ? data.taskId.value : this.taskId,
      name: data.name.present ? data.name.value : this.name,
      content: data.content.present ? data.content.value : this.content,
      digest: data.digest.present ? data.digest.value : this.digest,
      size: data.size.present ? data.size.value : this.size,
    );
  }

  @override
  String toString() {
    return (StringBuffer('TaskFile(')
          ..write('id: $id, ')
          ..write('createdUs: $createdUs, ')
          ..write('updatedUs: $updatedUs, ')
          ..write('version: $version, ')
          ..write('modifiedBy: $modifiedBy, ')
          ..write('deleted: $deleted, ')
          ..write('taskId: $taskId, ')
          ..write('name: $name, ')
          ..write('content: $content, ')
          ..write('digest: $digest, ')
          ..write('size: $size')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    createdUs,
    updatedUs,
    version,
    modifiedBy,
    deleted,
    taskId,
    name,
    content,
    digest,
    size,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is TaskFile &&
          other.id == this.id &&
          other.createdUs == this.createdUs &&
          other.updatedUs == this.updatedUs &&
          other.version == this.version &&
          other.modifiedBy == this.modifiedBy &&
          other.deleted == this.deleted &&
          other.taskId == this.taskId &&
          other.name == this.name &&
          other.content == this.content &&
          other.digest == this.digest &&
          other.size == this.size);
}

class TaskFilesCompanion extends UpdateCompanion<TaskFile> {
  final Value<String> id;
  final Value<int> createdUs;
  final Value<int> updatedUs;
  final Value<int> version;
  final Value<String> modifiedBy;
  final Value<bool> deleted;
  final Value<String> taskId;
  final Value<String> name;
  final Value<String> content;
  final Value<String> digest;
  final Value<int> size;
  final Value<int> rowid;
  const TaskFilesCompanion({
    this.id = const Value.absent(),
    this.createdUs = const Value.absent(),
    this.updatedUs = const Value.absent(),
    this.version = const Value.absent(),
    this.modifiedBy = const Value.absent(),
    this.deleted = const Value.absent(),
    this.taskId = const Value.absent(),
    this.name = const Value.absent(),
    this.content = const Value.absent(),
    this.digest = const Value.absent(),
    this.size = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  TaskFilesCompanion.insert({
    required String id,
    required int createdUs,
    required int updatedUs,
    required int version,
    required String modifiedBy,
    this.deleted = const Value.absent(),
    required String taskId,
    required String name,
    required String content,
    required String digest,
    required int size,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       createdUs = Value(createdUs),
       updatedUs = Value(updatedUs),
       version = Value(version),
       modifiedBy = Value(modifiedBy),
       taskId = Value(taskId),
       name = Value(name),
       content = Value(content),
       digest = Value(digest),
       size = Value(size);
  static Insertable<TaskFile> custom({
    Expression<String>? id,
    Expression<int>? createdUs,
    Expression<int>? updatedUs,
    Expression<int>? version,
    Expression<String>? modifiedBy,
    Expression<bool>? deleted,
    Expression<String>? taskId,
    Expression<String>? name,
    Expression<String>? content,
    Expression<String>? digest,
    Expression<int>? size,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (createdUs != null) 'created_us': createdUs,
      if (updatedUs != null) 'updated_us': updatedUs,
      if (version != null) 'version': version,
      if (modifiedBy != null) 'modified_by': modifiedBy,
      if (deleted != null) 'deleted': deleted,
      if (taskId != null) 'task_id': taskId,
      if (name != null) 'name': name,
      if (content != null) 'content': content,
      if (digest != null) 'digest': digest,
      if (size != null) 'size': size,
      if (rowid != null) 'rowid': rowid,
    });
  }

  TaskFilesCompanion copyWith({
    Value<String>? id,
    Value<int>? createdUs,
    Value<int>? updatedUs,
    Value<int>? version,
    Value<String>? modifiedBy,
    Value<bool>? deleted,
    Value<String>? taskId,
    Value<String>? name,
    Value<String>? content,
    Value<String>? digest,
    Value<int>? size,
    Value<int>? rowid,
  }) {
    return TaskFilesCompanion(
      id: id ?? this.id,
      createdUs: createdUs ?? this.createdUs,
      updatedUs: updatedUs ?? this.updatedUs,
      version: version ?? this.version,
      modifiedBy: modifiedBy ?? this.modifiedBy,
      deleted: deleted ?? this.deleted,
      taskId: taskId ?? this.taskId,
      name: name ?? this.name,
      content: content ?? this.content,
      digest: digest ?? this.digest,
      size: size ?? this.size,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (createdUs.present) {
      map['created_us'] = Variable<int>(createdUs.value);
    }
    if (updatedUs.present) {
      map['updated_us'] = Variable<int>(updatedUs.value);
    }
    if (version.present) {
      map['version'] = Variable<int>(version.value);
    }
    if (modifiedBy.present) {
      map['modified_by'] = Variable<String>(modifiedBy.value);
    }
    if (deleted.present) {
      map['deleted'] = Variable<bool>(deleted.value);
    }
    if (taskId.present) {
      map['task_id'] = Variable<String>(taskId.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (content.present) {
      map['content'] = Variable<String>(content.value);
    }
    if (digest.present) {
      map['digest'] = Variable<String>(digest.value);
    }
    if (size.present) {
      map['size'] = Variable<int>(size.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TaskFilesCompanion(')
          ..write('id: $id, ')
          ..write('createdUs: $createdUs, ')
          ..write('updatedUs: $updatedUs, ')
          ..write('version: $version, ')
          ..write('modifiedBy: $modifiedBy, ')
          ..write('deleted: $deleted, ')
          ..write('taskId: $taskId, ')
          ..write('name: $name, ')
          ..write('content: $content, ')
          ..write('digest: $digest, ')
          ..write('size: $size, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AgendaDatabase extends GeneratedDatabase {
  _$AgendaDatabase(QueryExecutor e) : super(e);
  $AgendaDatabaseManager get managers => $AgendaDatabaseManager(this);
  late final $LocalMetadataTable localMetadata = $LocalMetadataTable(this);
  late final $TaskListsTable taskLists = $TaskListsTable(this);
  late final $TasksTable tasks = $TasksTable(this);
  late final $ChangesTable changes = $ChangesTable(this);
  late final $PreferencesTable preferences = $PreferencesTable(this);
  late final $PlannersTable planners = $PlannersTable(this);
  late final $AppointmentsTable appointments = $AppointmentsTable(this);
  late final $MilestonesTable milestones = $MilestonesTable(this);
  late final $CyclesTable cycles = $CyclesTable(this);
  late final $TaskEdgesTable taskEdges = $TaskEdgesTable(this);
  late final $WorkLogsTable workLogs = $WorkLogsTable(this);
  late final $RoutinesTable routines = $RoutinesTable(this);
  late final $AlarmMarksTable alarmMarks = $AlarmMarksTable(this);
  late final $SavedFiltersTable savedFilters = $SavedFiltersTable(this);
  late final $TaskFilesTable taskFiles = $TaskFilesTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    localMetadata,
    taskLists,
    tasks,
    changes,
    preferences,
    planners,
    appointments,
    milestones,
    cycles,
    taskEdges,
    workLogs,
    routines,
    alarmMarks,
    savedFilters,
    taskFiles,
  ];
}

typedef $$LocalMetadataTableCreateCompanionBuilder =
    LocalMetadataCompanion Function({
      Value<int> singleton,
      required String deviceId,
    });
typedef $$LocalMetadataTableUpdateCompanionBuilder =
    LocalMetadataCompanion Function({
      Value<int> singleton,
      Value<String> deviceId,
    });

class $$LocalMetadataTableFilterComposer
    extends Composer<_$AgendaDatabase, $LocalMetadataTable> {
  $$LocalMetadataTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get singleton => $composableBuilder(
    column: $table.singleton,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get deviceId => $composableBuilder(
    column: $table.deviceId,
    builder: (column) => ColumnFilters(column),
  );
}

class $$LocalMetadataTableOrderingComposer
    extends Composer<_$AgendaDatabase, $LocalMetadataTable> {
  $$LocalMetadataTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get singleton => $composableBuilder(
    column: $table.singleton,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get deviceId => $composableBuilder(
    column: $table.deviceId,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$LocalMetadataTableAnnotationComposer
    extends Composer<_$AgendaDatabase, $LocalMetadataTable> {
  $$LocalMetadataTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get singleton =>
      $composableBuilder(column: $table.singleton, builder: (column) => column);

  GeneratedColumn<String> get deviceId =>
      $composableBuilder(column: $table.deviceId, builder: (column) => column);
}

class $$LocalMetadataTableTableManager
    extends
        RootTableManager<
          _$AgendaDatabase,
          $LocalMetadataTable,
          LocalMetadataData,
          $$LocalMetadataTableFilterComposer,
          $$LocalMetadataTableOrderingComposer,
          $$LocalMetadataTableAnnotationComposer,
          $$LocalMetadataTableCreateCompanionBuilder,
          $$LocalMetadataTableUpdateCompanionBuilder,
          (
            LocalMetadataData,
            BaseReferences<
              _$AgendaDatabase,
              $LocalMetadataTable,
              LocalMetadataData
            >,
          ),
          LocalMetadataData,
          PrefetchHooks Function()
        > {
  $$LocalMetadataTableTableManager(
    _$AgendaDatabase db,
    $LocalMetadataTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LocalMetadataTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$LocalMetadataTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$LocalMetadataTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> singleton = const Value.absent(),
                Value<String> deviceId = const Value.absent(),
              }) => LocalMetadataCompanion(
                singleton: singleton,
                deviceId: deviceId,
              ),
          createCompanionCallback:
              ({
                Value<int> singleton = const Value.absent(),
                required String deviceId,
              }) => LocalMetadataCompanion.insert(
                singleton: singleton,
                deviceId: deviceId,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$LocalMetadataTable, LocalMetadataData>(table),
                  BaseReferences<
                    _$AgendaDatabase,
                    $LocalMetadataTable,
                    LocalMetadataData
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$LocalMetadataTableProcessedTableManager =
    ProcessedTableManager<
      _$AgendaDatabase,
      $LocalMetadataTable,
      LocalMetadataData,
      $$LocalMetadataTableFilterComposer,
      $$LocalMetadataTableOrderingComposer,
      $$LocalMetadataTableAnnotationComposer,
      $$LocalMetadataTableCreateCompanionBuilder,
      $$LocalMetadataTableUpdateCompanionBuilder,
      (
        LocalMetadataData,
        BaseReferences<
          _$AgendaDatabase,
          $LocalMetadataTable,
          LocalMetadataData
        >,
      ),
      LocalMetadataData,
      PrefetchHooks Function()
    >;
typedef $$TaskListsTableCreateCompanionBuilder = TaskListsCompanion Function({
  required String id,
  required int createdUs,
  required int updatedUs,
  required int version,
  required String modifiedBy,
  Value<bool> deleted,
  Value<String?> systemKey,
  required String name,
  Value<int> position,
  Value<int?> archivedUs,
  Value<int> rowid,
});
typedef $$TaskListsTableUpdateCompanionBuilder = TaskListsCompanion Function({
  Value<String> id,
  Value<int> createdUs,
  Value<int> updatedUs,
  Value<int> version,
  Value<String> modifiedBy,
  Value<bool> deleted,
  Value<String?> systemKey,
  Value<String> name,
  Value<int> position,
  Value<int?> archivedUs,
  Value<int> rowid,
});

final class $$TaskListsTableReferences
    extends BaseReferences<_$AgendaDatabase, $TaskListsTable, TaskList> {
  $$TaskListsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$TasksTable, List<Task>> _tasksRefsTable(
    _$AgendaDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.tasks,
    aliasName: 'task_lists__id__tasks__list_id',
  );

  $$TasksTableProcessedTableManager get tasksRefs {
    final manager = $$TasksTableTableManager(
      $_db,
      $_db.tasks,
    ).filter((f) => f.listId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_tasksRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$WorkLogsTable, List<WorkLog>> _workLogsRefsTable(
    _$AgendaDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.workLogs,
    aliasName: 'task_lists__id__work_logs__project_id',
  );

  $$WorkLogsTableProcessedTableManager get workLogsRefs {
    final manager = $$WorkLogsTableTableManager(
      $_db,
      $_db.workLogs,
    ).filter((f) => f.projectId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_workLogsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$SavedFiltersTable, List<SavedFilter>>
  _savedFiltersRefsTable(_$AgendaDatabase db) => MultiTypedResultKey.fromTable(
    db.savedFilters,
    aliasName: 'task_lists__id__saved_filters__list_id',
  );

  $$SavedFiltersTableProcessedTableManager get savedFiltersRefs {
    final manager = $$SavedFiltersTableTableManager(
      $_db,
      $_db.savedFilters,
    ).filter((f) => f.listId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_savedFiltersRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$TaskListsTableFilterComposer
    extends Composer<_$AgendaDatabase, $TaskListsTable> {
  $$TaskListsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdUs => $composableBuilder(
    column: $table.createdUs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedUs => $composableBuilder(
    column: $table.updatedUs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get modifiedBy => $composableBuilder(
    column: $table.modifiedBy,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get deleted => $composableBuilder(
    column: $table.deleted,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get systemKey => $composableBuilder(
    column: $table.systemKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get archivedUs => $composableBuilder(
    column: $table.archivedUs,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> tasksRefs(
    Expression<bool> Function($$TasksTableFilterComposer f) f,
  ) {
    final $$TasksTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.tasks,
      getReferencedColumn: (t) => t.listId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TasksTableFilterComposer(
            $db: $db,
            $table: $db.tasks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> workLogsRefs(
    Expression<bool> Function($$WorkLogsTableFilterComposer f) f,
  ) {
    final $$WorkLogsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.workLogs,
      getReferencedColumn: (t) => t.projectId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WorkLogsTableFilterComposer(
            $db: $db,
            $table: $db.workLogs,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> savedFiltersRefs(
    Expression<bool> Function($$SavedFiltersTableFilterComposer f) f,
  ) {
    final $$SavedFiltersTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.savedFilters,
      getReferencedColumn: (t) => t.listId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SavedFiltersTableFilterComposer(
            $db: $db,
            $table: $db.savedFilters,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$TaskListsTableOrderingComposer
    extends Composer<_$AgendaDatabase, $TaskListsTable> {
  $$TaskListsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdUs => $composableBuilder(
    column: $table.createdUs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedUs => $composableBuilder(
    column: $table.updatedUs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get modifiedBy => $composableBuilder(
    column: $table.modifiedBy,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get deleted => $composableBuilder(
    column: $table.deleted,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get systemKey => $composableBuilder(
    column: $table.systemKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get archivedUs => $composableBuilder(
    column: $table.archivedUs,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$TaskListsTableAnnotationComposer
    extends Composer<_$AgendaDatabase, $TaskListsTable> {
  $$TaskListsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get createdUs =>
      $composableBuilder(column: $table.createdUs, builder: (column) => column);

  GeneratedColumn<int> get updatedUs =>
      $composableBuilder(column: $table.updatedUs, builder: (column) => column);

  GeneratedColumn<int> get version =>
      $composableBuilder(column: $table.version, builder: (column) => column);

  GeneratedColumn<String> get modifiedBy => $composableBuilder(
    column: $table.modifiedBy,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get deleted =>
      $composableBuilder(column: $table.deleted, builder: (column) => column);

  GeneratedColumn<String> get systemKey =>
      $composableBuilder(column: $table.systemKey, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<int> get position =>
      $composableBuilder(column: $table.position, builder: (column) => column);

  GeneratedColumn<int> get archivedUs => $composableBuilder(
    column: $table.archivedUs,
    builder: (column) => column,
  );

  Expression<T> tasksRefs<T extends Object>(
    Expression<T> Function($$TasksTableAnnotationComposer a) f,
  ) {
    final $$TasksTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.tasks,
      getReferencedColumn: (t) => t.listId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TasksTableAnnotationComposer(
            $db: $db,
            $table: $db.tasks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> workLogsRefs<T extends Object>(
    Expression<T> Function($$WorkLogsTableAnnotationComposer a) f,
  ) {
    final $$WorkLogsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.workLogs,
      getReferencedColumn: (t) => t.projectId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WorkLogsTableAnnotationComposer(
            $db: $db,
            $table: $db.workLogs,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> savedFiltersRefs<T extends Object>(
    Expression<T> Function($$SavedFiltersTableAnnotationComposer a) f,
  ) {
    final $$SavedFiltersTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.savedFilters,
      getReferencedColumn: (t) => t.listId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SavedFiltersTableAnnotationComposer(
            $db: $db,
            $table: $db.savedFilters,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$TaskListsTableTableManager
    extends
        RootTableManager<
          _$AgendaDatabase,
          $TaskListsTable,
          TaskList,
          $$TaskListsTableFilterComposer,
          $$TaskListsTableOrderingComposer,
          $$TaskListsTableAnnotationComposer,
          $$TaskListsTableCreateCompanionBuilder,
          $$TaskListsTableUpdateCompanionBuilder,
          (TaskList, $$TaskListsTableReferences),
          TaskList,
          PrefetchHooks Function({
            bool tasksRefs,
            bool workLogsRefs,
            bool savedFiltersRefs,
          })
        > {
  $$TaskListsTableTableManager(_$AgendaDatabase db, $TaskListsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$TaskListsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$TaskListsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$TaskListsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<int> createdUs = const Value.absent(),
                Value<int> updatedUs = const Value.absent(),
                Value<int> version = const Value.absent(),
                Value<String> modifiedBy = const Value.absent(),
                Value<bool> deleted = const Value.absent(),
                Value<String?> systemKey = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<int> position = const Value.absent(),
                Value<int?> archivedUs = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => TaskListsCompanion(
                id: id,
                createdUs: createdUs,
                updatedUs: updatedUs,
                version: version,
                modifiedBy: modifiedBy,
                deleted: deleted,
                systemKey: systemKey,
                name: name,
                position: position,
                archivedUs: archivedUs,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required int createdUs,
                required int updatedUs,
                required int version,
                required String modifiedBy,
                Value<bool> deleted = const Value.absent(),
                Value<String?> systemKey = const Value.absent(),
                required String name,
                Value<int> position = const Value.absent(),
                Value<int?> archivedUs = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => TaskListsCompanion.insert(
                id: id,
                createdUs: createdUs,
                updatedUs: updatedUs,
                version: version,
                modifiedBy: modifiedBy,
                deleted: deleted,
                systemKey: systemKey,
                name: name,
                position: position,
                archivedUs: archivedUs,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$TaskListsTable, TaskList>(table),
                  $$TaskListsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                tasksRefs = false,
                workLogsRefs = false,
                savedFiltersRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (tasksRefs) db.tasks,
                    if (workLogsRefs) db.workLogs,
                    if (savedFiltersRefs) db.savedFilters,
                  ],
                  addJoins: null,
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (tasksRefs)
                        await $_getPrefetchedDataByColumns<
                          TaskList,
                          $TaskListsTable,
                          Task,
                          $TasksTable
                        >(
                          currentTable: table,
                          referencedTable: $$TaskListsTableReferences
                              ._tasksRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$TaskListsTableReferences(
                                db,
                                table,
                                p0,
                              ).tasksRefs,
                          currentColumn: 'id',
                          referencedColumn: 'list_id',
                          typedResults: items,
                        ),
                      if (workLogsRefs)
                        await $_getPrefetchedDataByColumns<
                          TaskList,
                          $TaskListsTable,
                          WorkLog,
                          $WorkLogsTable
                        >(
                          currentTable: table,
                          referencedTable: $$TaskListsTableReferences
                              ._workLogsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$TaskListsTableReferences(
                                db,
                                table,
                                p0,
                              ).workLogsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'project_id',
                          typedResults: items,
                        ),
                      if (savedFiltersRefs)
                        await $_getPrefetchedDataByColumns<
                          TaskList,
                          $TaskListsTable,
                          SavedFilter,
                          $SavedFiltersTable
                        >(
                          currentTable: table,
                          referencedTable: $$TaskListsTableReferences
                              ._savedFiltersRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$TaskListsTableReferences(
                                db,
                                table,
                                p0,
                              ).savedFiltersRefs,
                          currentColumn: 'id',
                          referencedColumn: 'list_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$TaskListsTableProcessedTableManager =
    ProcessedTableManager<
      _$AgendaDatabase,
      $TaskListsTable,
      TaskList,
      $$TaskListsTableFilterComposer,
      $$TaskListsTableOrderingComposer,
      $$TaskListsTableAnnotationComposer,
      $$TaskListsTableCreateCompanionBuilder,
      $$TaskListsTableUpdateCompanionBuilder,
      (TaskList, $$TaskListsTableReferences),
      TaskList,
      PrefetchHooks Function({
        bool tasksRefs,
        bool workLogsRefs,
        bool savedFiltersRefs,
      })
    >;
typedef $$TasksTableCreateCompanionBuilder = TasksCompanion Function({
  required String id,
  required int createdUs,
  required int updatedUs,
  required int version,
  required String modifiedBy,
  Value<bool> deleted,
  required String listId,
  required String title,
  Value<String?> parentId,
  Value<int> position,
  Value<String?> planned,
  Value<String?> due,
  Value<String?> dueTime,
  Value<String?> zone,
  Value<int> priority,
  Value<bool> important,
  Value<String> tags,
  Value<String> notes,
  Value<String> links,
  Value<int?> minutes,
  Value<int?> completedUs,
  Value<int?> archivedUs,
  Value<int?> deletedUs,
  Value<String?> deletionGroup,
  Value<String?> archiveGroup,
  Value<int> rowid,
});
typedef $$TasksTableUpdateCompanionBuilder = TasksCompanion Function({
  Value<String> id,
  Value<int> createdUs,
  Value<int> updatedUs,
  Value<int> version,
  Value<String> modifiedBy,
  Value<bool> deleted,
  Value<String> listId,
  Value<String> title,
  Value<String?> parentId,
  Value<int> position,
  Value<String?> planned,
  Value<String?> due,
  Value<String?> dueTime,
  Value<String?> zone,
  Value<int> priority,
  Value<bool> important,
  Value<String> tags,
  Value<String> notes,
  Value<String> links,
  Value<int?> minutes,
  Value<int?> completedUs,
  Value<int?> archivedUs,
  Value<int?> deletedUs,
  Value<String?> deletionGroup,
  Value<String?> archiveGroup,
  Value<int> rowid,
});

final class $$TasksTableReferences
    extends BaseReferences<_$AgendaDatabase, $TasksTable, Task> {
  $$TasksTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $TaskListsTable _listIdTable(_$AgendaDatabase db) =>
      db.taskLists.createAlias('tasks__list_id__task_lists__id');

  $$TaskListsTableProcessedTableManager get listId {
    final $_column = $_itemColumn<String>('list_id')!;

    final manager = $$TaskListsTableTableManager(
      $_db,
      $_db.taskLists,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_listIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $TasksTable _parentIdTable(_$AgendaDatabase db) =>
      db.tasks.createAlias('tasks__parent_id__tasks__id');

  $$TasksTableProcessedTableManager? get parentId {
    final $_column = $_itemColumn<String>('parent_id');
    if ($_column == null) return null;
    final manager = $$TasksTableTableManager(
      $_db,
      $_db.tasks,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_parentIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$AppointmentsTable, List<Appointment>>
  _appointmentsRefsTable(_$AgendaDatabase db) => MultiTypedResultKey.fromTable(
    db.appointments,
    aliasName: 'tasks__id__appointments__task_id',
  );

  $$AppointmentsTableProcessedTableManager get appointmentsRefs {
    final manager = $$AppointmentsTableTableManager(
      $_db,
      $_db.appointments,
    ).filter((f) => f.taskId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_appointmentsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$MilestonesTable, List<Milestone>>
  _milestonesRefsTable(_$AgendaDatabase db) => MultiTypedResultKey.fromTable(
    db.milestones,
    aliasName: 'tasks__id__milestones__task_id',
  );

  $$MilestonesTableProcessedTableManager get milestonesRefs {
    final manager = $$MilestonesTableTableManager(
      $_db,
      $_db.milestones,
    ).filter((f) => f.taskId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_milestonesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$TaskEdgesTable, List<TaskEdge>>
  _taskEdgesRefsTable(_$AgendaDatabase db) => MultiTypedResultKey.fromTable(
    db.taskEdges,
    aliasName: 'tasks__id__task_edges__target',
  );

  $$TaskEdgesTableProcessedTableManager get taskEdgesRefs {
    final manager = $$TaskEdgesTableTableManager(
      $_db,
      $_db.taskEdges,
    ).filter((f) => f.target.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_taskEdgesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$TaskEdgesTable, List<TaskEdge>>
  _dependentEdgesTable(_$AgendaDatabase db) => MultiTypedResultKey.fromTable(
    db.taskEdges,
    aliasName: 'tasks__id__task_edges__prerequisite',
  );

  $$TaskEdgesTableProcessedTableManager get dependentEdges {
    final manager = $$TaskEdgesTableTableManager(
      $_db,
      $_db.taskEdges,
    ).filter((f) => f.prerequisite.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_dependentEdgesTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$WorkLogsTable, List<WorkLog>> _workLogsRefsTable(
    _$AgendaDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.workLogs,
    aliasName: 'tasks__id__work_logs__task_id',
  );

  $$WorkLogsTableProcessedTableManager get workLogsRefs {
    final manager = $$WorkLogsTableTableManager(
      $_db,
      $_db.workLogs,
    ).filter((f) => f.taskId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_workLogsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$TaskFilesTable, List<TaskFile>>
  _taskFilesRefsTable(_$AgendaDatabase db) => MultiTypedResultKey.fromTable(
    db.taskFiles,
    aliasName: 'tasks__id__task_files__task_id',
  );

  $$TaskFilesTableProcessedTableManager get taskFilesRefs {
    final manager = $$TaskFilesTableTableManager(
      $_db,
      $_db.taskFiles,
    ).filter((f) => f.taskId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_taskFilesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$TasksTableFilterComposer
    extends Composer<_$AgendaDatabase, $TasksTable> {
  $$TasksTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdUs => $composableBuilder(
    column: $table.createdUs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedUs => $composableBuilder(
    column: $table.updatedUs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get modifiedBy => $composableBuilder(
    column: $table.modifiedBy,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get deleted => $composableBuilder(
    column: $table.deleted,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get planned => $composableBuilder(
    column: $table.planned,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get due => $composableBuilder(
    column: $table.due,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get dueTime => $composableBuilder(
    column: $table.dueTime,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get zone => $composableBuilder(
    column: $table.zone,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get priority => $composableBuilder(
    column: $table.priority,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get important => $composableBuilder(
    column: $table.important,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get tags => $composableBuilder(
    column: $table.tags,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get links => $composableBuilder(
    column: $table.links,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get minutes => $composableBuilder(
    column: $table.minutes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get completedUs => $composableBuilder(
    column: $table.completedUs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get archivedUs => $composableBuilder(
    column: $table.archivedUs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get deletedUs => $composableBuilder(
    column: $table.deletedUs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get deletionGroup => $composableBuilder(
    column: $table.deletionGroup,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get archiveGroup => $composableBuilder(
    column: $table.archiveGroup,
    builder: (column) => ColumnFilters(column),
  );

  $$TaskListsTableFilterComposer get listId {
    final $$TaskListsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.listId,
      referencedTable: $db.taskLists,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TaskListsTableFilterComposer(
            $db: $db,
            $table: $db.taskLists,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$TasksTableFilterComposer get parentId {
    final $$TasksTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.parentId,
      referencedTable: $db.tasks,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TasksTableFilterComposer(
            $db: $db,
            $table: $db.tasks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> appointmentsRefs(
    Expression<bool> Function($$AppointmentsTableFilterComposer f) f,
  ) {
    final $$AppointmentsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.appointments,
      getReferencedColumn: (t) => t.taskId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AppointmentsTableFilterComposer(
            $db: $db,
            $table: $db.appointments,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> milestonesRefs(
    Expression<bool> Function($$MilestonesTableFilterComposer f) f,
  ) {
    final $$MilestonesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.milestones,
      getReferencedColumn: (t) => t.taskId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MilestonesTableFilterComposer(
            $db: $db,
            $table: $db.milestones,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> taskEdgesRefs(
    Expression<bool> Function($$TaskEdgesTableFilterComposer f) f,
  ) {
    final $$TaskEdgesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.taskEdges,
      getReferencedColumn: (t) => t.target,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TaskEdgesTableFilterComposer(
            $db: $db,
            $table: $db.taskEdges,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> dependentEdges(
    Expression<bool> Function($$TaskEdgesTableFilterComposer f) f,
  ) {
    final $$TaskEdgesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.taskEdges,
      getReferencedColumn: (t) => t.prerequisite,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TaskEdgesTableFilterComposer(
            $db: $db,
            $table: $db.taskEdges,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> workLogsRefs(
    Expression<bool> Function($$WorkLogsTableFilterComposer f) f,
  ) {
    final $$WorkLogsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.workLogs,
      getReferencedColumn: (t) => t.taskId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WorkLogsTableFilterComposer(
            $db: $db,
            $table: $db.workLogs,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> taskFilesRefs(
    Expression<bool> Function($$TaskFilesTableFilterComposer f) f,
  ) {
    final $$TaskFilesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.taskFiles,
      getReferencedColumn: (t) => t.taskId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TaskFilesTableFilterComposer(
            $db: $db,
            $table: $db.taskFiles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$TasksTableOrderingComposer
    extends Composer<_$AgendaDatabase, $TasksTable> {
  $$TasksTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdUs => $composableBuilder(
    column: $table.createdUs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedUs => $composableBuilder(
    column: $table.updatedUs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get modifiedBy => $composableBuilder(
    column: $table.modifiedBy,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get deleted => $composableBuilder(
    column: $table.deleted,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get planned => $composableBuilder(
    column: $table.planned,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get due => $composableBuilder(
    column: $table.due,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get dueTime => $composableBuilder(
    column: $table.dueTime,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get zone => $composableBuilder(
    column: $table.zone,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get priority => $composableBuilder(
    column: $table.priority,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get important => $composableBuilder(
    column: $table.important,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get tags => $composableBuilder(
    column: $table.tags,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get links => $composableBuilder(
    column: $table.links,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get minutes => $composableBuilder(
    column: $table.minutes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get completedUs => $composableBuilder(
    column: $table.completedUs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get archivedUs => $composableBuilder(
    column: $table.archivedUs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get deletedUs => $composableBuilder(
    column: $table.deletedUs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get deletionGroup => $composableBuilder(
    column: $table.deletionGroup,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get archiveGroup => $composableBuilder(
    column: $table.archiveGroup,
    builder: (column) => ColumnOrderings(column),
  );

  $$TaskListsTableOrderingComposer get listId {
    final $$TaskListsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.listId,
      referencedTable: $db.taskLists,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TaskListsTableOrderingComposer(
            $db: $db,
            $table: $db.taskLists,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$TasksTableOrderingComposer get parentId {
    final $$TasksTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.parentId,
      referencedTable: $db.tasks,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TasksTableOrderingComposer(
            $db: $db,
            $table: $db.tasks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$TasksTableAnnotationComposer
    extends Composer<_$AgendaDatabase, $TasksTable> {
  $$TasksTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get createdUs =>
      $composableBuilder(column: $table.createdUs, builder: (column) => column);

  GeneratedColumn<int> get updatedUs =>
      $composableBuilder(column: $table.updatedUs, builder: (column) => column);

  GeneratedColumn<int> get version =>
      $composableBuilder(column: $table.version, builder: (column) => column);

  GeneratedColumn<String> get modifiedBy => $composableBuilder(
    column: $table.modifiedBy,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get deleted =>
      $composableBuilder(column: $table.deleted, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<int> get position =>
      $composableBuilder(column: $table.position, builder: (column) => column);

  GeneratedColumn<String> get planned =>
      $composableBuilder(column: $table.planned, builder: (column) => column);

  GeneratedColumn<String> get due =>
      $composableBuilder(column: $table.due, builder: (column) => column);

  GeneratedColumn<String> get dueTime =>
      $composableBuilder(column: $table.dueTime, builder: (column) => column);

  GeneratedColumn<String> get zone =>
      $composableBuilder(column: $table.zone, builder: (column) => column);

  GeneratedColumn<int> get priority =>
      $composableBuilder(column: $table.priority, builder: (column) => column);

  GeneratedColumn<bool> get important =>
      $composableBuilder(column: $table.important, builder: (column) => column);

  GeneratedColumn<String> get tags =>
      $composableBuilder(column: $table.tags, builder: (column) => column);

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);

  GeneratedColumn<String> get links =>
      $composableBuilder(column: $table.links, builder: (column) => column);

  GeneratedColumn<int> get minutes =>
      $composableBuilder(column: $table.minutes, builder: (column) => column);

  GeneratedColumn<int> get completedUs => $composableBuilder(
    column: $table.completedUs,
    builder: (column) => column,
  );

  GeneratedColumn<int> get archivedUs => $composableBuilder(
    column: $table.archivedUs,
    builder: (column) => column,
  );

  GeneratedColumn<int> get deletedUs =>
      $composableBuilder(column: $table.deletedUs, builder: (column) => column);

  GeneratedColumn<String> get deletionGroup => $composableBuilder(
    column: $table.deletionGroup,
    builder: (column) => column,
  );

  GeneratedColumn<String> get archiveGroup => $composableBuilder(
    column: $table.archiveGroup,
    builder: (column) => column,
  );

  $$TaskListsTableAnnotationComposer get listId {
    final $$TaskListsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.listId,
      referencedTable: $db.taskLists,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TaskListsTableAnnotationComposer(
            $db: $db,
            $table: $db.taskLists,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$TasksTableAnnotationComposer get parentId {
    final $$TasksTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.parentId,
      referencedTable: $db.tasks,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TasksTableAnnotationComposer(
            $db: $db,
            $table: $db.tasks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> appointmentsRefs<T extends Object>(
    Expression<T> Function($$AppointmentsTableAnnotationComposer a) f,
  ) {
    final $$AppointmentsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.appointments,
      getReferencedColumn: (t) => t.taskId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AppointmentsTableAnnotationComposer(
            $db: $db,
            $table: $db.appointments,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> milestonesRefs<T extends Object>(
    Expression<T> Function($$MilestonesTableAnnotationComposer a) f,
  ) {
    final $$MilestonesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.milestones,
      getReferencedColumn: (t) => t.taskId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MilestonesTableAnnotationComposer(
            $db: $db,
            $table: $db.milestones,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> taskEdgesRefs<T extends Object>(
    Expression<T> Function($$TaskEdgesTableAnnotationComposer a) f,
  ) {
    final $$TaskEdgesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.taskEdges,
      getReferencedColumn: (t) => t.target,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TaskEdgesTableAnnotationComposer(
            $db: $db,
            $table: $db.taskEdges,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> dependentEdges<T extends Object>(
    Expression<T> Function($$TaskEdgesTableAnnotationComposer a) f,
  ) {
    final $$TaskEdgesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.taskEdges,
      getReferencedColumn: (t) => t.prerequisite,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TaskEdgesTableAnnotationComposer(
            $db: $db,
            $table: $db.taskEdges,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> workLogsRefs<T extends Object>(
    Expression<T> Function($$WorkLogsTableAnnotationComposer a) f,
  ) {
    final $$WorkLogsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.workLogs,
      getReferencedColumn: (t) => t.taskId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WorkLogsTableAnnotationComposer(
            $db: $db,
            $table: $db.workLogs,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> taskFilesRefs<T extends Object>(
    Expression<T> Function($$TaskFilesTableAnnotationComposer a) f,
  ) {
    final $$TaskFilesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.taskFiles,
      getReferencedColumn: (t) => t.taskId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TaskFilesTableAnnotationComposer(
            $db: $db,
            $table: $db.taskFiles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$TasksTableTableManager
    extends
        RootTableManager<
          _$AgendaDatabase,
          $TasksTable,
          Task,
          $$TasksTableFilterComposer,
          $$TasksTableOrderingComposer,
          $$TasksTableAnnotationComposer,
          $$TasksTableCreateCompanionBuilder,
          $$TasksTableUpdateCompanionBuilder,
          (Task, $$TasksTableReferences),
          Task,
          PrefetchHooks Function({
            bool listId,
            bool parentId,
            bool appointmentsRefs,
            bool milestonesRefs,
            bool taskEdgesRefs,
            bool dependentEdges,
            bool workLogsRefs,
            bool taskFilesRefs,
          })
        > {
  $$TasksTableTableManager(_$AgendaDatabase db, $TasksTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$TasksTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$TasksTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$TasksTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<int> createdUs = const Value.absent(),
                Value<int> updatedUs = const Value.absent(),
                Value<int> version = const Value.absent(),
                Value<String> modifiedBy = const Value.absent(),
                Value<bool> deleted = const Value.absent(),
                Value<String> listId = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String?> parentId = const Value.absent(),
                Value<int> position = const Value.absent(),
                Value<String?> planned = const Value.absent(),
                Value<String?> due = const Value.absent(),
                Value<String?> dueTime = const Value.absent(),
                Value<String?> zone = const Value.absent(),
                Value<int> priority = const Value.absent(),
                Value<bool> important = const Value.absent(),
                Value<String> tags = const Value.absent(),
                Value<String> notes = const Value.absent(),
                Value<String> links = const Value.absent(),
                Value<int?> minutes = const Value.absent(),
                Value<int?> completedUs = const Value.absent(),
                Value<int?> archivedUs = const Value.absent(),
                Value<int?> deletedUs = const Value.absent(),
                Value<String?> deletionGroup = const Value.absent(),
                Value<String?> archiveGroup = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => TasksCompanion(
                id: id,
                createdUs: createdUs,
                updatedUs: updatedUs,
                version: version,
                modifiedBy: modifiedBy,
                deleted: deleted,
                listId: listId,
                title: title,
                parentId: parentId,
                position: position,
                planned: planned,
                due: due,
                dueTime: dueTime,
                zone: zone,
                priority: priority,
                important: important,
                tags: tags,
                notes: notes,
                links: links,
                minutes: minutes,
                completedUs: completedUs,
                archivedUs: archivedUs,
                deletedUs: deletedUs,
                deletionGroup: deletionGroup,
                archiveGroup: archiveGroup,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required int createdUs,
                required int updatedUs,
                required int version,
                required String modifiedBy,
                Value<bool> deleted = const Value.absent(),
                required String listId,
                required String title,
                Value<String?> parentId = const Value.absent(),
                Value<int> position = const Value.absent(),
                Value<String?> planned = const Value.absent(),
                Value<String?> due = const Value.absent(),
                Value<String?> dueTime = const Value.absent(),
                Value<String?> zone = const Value.absent(),
                Value<int> priority = const Value.absent(),
                Value<bool> important = const Value.absent(),
                Value<String> tags = const Value.absent(),
                Value<String> notes = const Value.absent(),
                Value<String> links = const Value.absent(),
                Value<int?> minutes = const Value.absent(),
                Value<int?> completedUs = const Value.absent(),
                Value<int?> archivedUs = const Value.absent(),
                Value<int?> deletedUs = const Value.absent(),
                Value<String?> deletionGroup = const Value.absent(),
                Value<String?> archiveGroup = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => TasksCompanion.insert(
                id: id,
                createdUs: createdUs,
                updatedUs: updatedUs,
                version: version,
                modifiedBy: modifiedBy,
                deleted: deleted,
                listId: listId,
                title: title,
                parentId: parentId,
                position: position,
                planned: planned,
                due: due,
                dueTime: dueTime,
                zone: zone,
                priority: priority,
                important: important,
                tags: tags,
                notes: notes,
                links: links,
                minutes: minutes,
                completedUs: completedUs,
                archivedUs: archivedUs,
                deletedUs: deletedUs,
                deletionGroup: deletionGroup,
                archiveGroup: archiveGroup,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$TasksTable, Task>(table),
                  $$TasksTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                listId = false,
                parentId = false,
                appointmentsRefs = false,
                milestonesRefs = false,
                taskEdgesRefs = false,
                dependentEdges = false,
                workLogsRefs = false,
                taskFilesRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (appointmentsRefs) db.appointments,
                    if (milestonesRefs) db.milestones,
                    if (taskEdgesRefs) db.taskEdges,
                    if (dependentEdges) db.taskEdges,
                    if (workLogsRefs) db.workLogs,
                    if (taskFilesRefs) db.taskFiles,
                  ],
                  addJoins:
                      <
                        T extends TableManagerState<
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic
                        >
                      >(state) {
                        if (listId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.listId,
                            referencedTable: $$TasksTableReferences
                                ._listIdTable(db),
                            referencedColumn: $$TasksTableReferences
                                ._listIdTable(db)
                                .id,
                          ) as T;
                        }
                        if (parentId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.parentId,
                            referencedTable: $$TasksTableReferences
                                ._parentIdTable(db),
                            referencedColumn: $$TasksTableReferences
                                ._parentIdTable(db)
                                .id,
                          ) as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (appointmentsRefs)
                        await $_getPrefetchedDataByColumns<
                          Task,
                          $TasksTable,
                          Appointment,
                          $AppointmentsTable
                        >(
                          currentTable: table,
                          referencedTable: $$TasksTableReferences
                              ._appointmentsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$TasksTableReferences(
                                db,
                                table,
                                p0,
                              ).appointmentsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'task_id',
                          typedResults: items,
                        ),
                      if (milestonesRefs)
                        await $_getPrefetchedDataByColumns<
                          Task,
                          $TasksTable,
                          Milestone,
                          $MilestonesTable
                        >(
                          currentTable: table,
                          referencedTable: $$TasksTableReferences
                              ._milestonesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$TasksTableReferences(
                                db,
                                table,
                                p0,
                              ).milestonesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'task_id',
                          typedResults: items,
                        ),
                      if (taskEdgesRefs)
                        await $_getPrefetchedDataByColumns<
                          Task,
                          $TasksTable,
                          TaskEdge,
                          $TaskEdgesTable
                        >(
                          currentTable: table,
                          referencedTable: $$TasksTableReferences
                              ._taskEdgesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$TasksTableReferences(
                                db,
                                table,
                                p0,
                              ).taskEdgesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'target',
                          typedResults: items,
                        ),
                      if (dependentEdges)
                        await $_getPrefetchedDataByColumns<
                          Task,
                          $TasksTable,
                          TaskEdge,
                          $TaskEdgesTable
                        >(
                          currentTable: table,
                          referencedTable: $$TasksTableReferences
                              ._dependentEdgesTable(db),
                          managerFromTypedResult: (p0) =>
                              $$TasksTableReferences(
                                db,
                                table,
                                p0,
                              ).dependentEdges,
                          currentColumn: 'id',
                          referencedColumn: 'prerequisite',
                          typedResults: items,
                        ),
                      if (workLogsRefs)
                        await $_getPrefetchedDataByColumns<
                          Task,
                          $TasksTable,
                          WorkLog,
                          $WorkLogsTable
                        >(
                          currentTable: table,
                          referencedTable: $$TasksTableReferences
                              ._workLogsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$TasksTableReferences(
                                db,
                                table,
                                p0,
                              ).workLogsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'task_id',
                          typedResults: items,
                        ),
                      if (taskFilesRefs)
                        await $_getPrefetchedDataByColumns<
                          Task,
                          $TasksTable,
                          TaskFile,
                          $TaskFilesTable
                        >(
                          currentTable: table,
                          referencedTable: $$TasksTableReferences
                              ._taskFilesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$TasksTableReferences(
                                db,
                                table,
                                p0,
                              ).taskFilesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'task_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$TasksTableProcessedTableManager =
    ProcessedTableManager<
      _$AgendaDatabase,
      $TasksTable,
      Task,
      $$TasksTableFilterComposer,
      $$TasksTableOrderingComposer,
      $$TasksTableAnnotationComposer,
      $$TasksTableCreateCompanionBuilder,
      $$TasksTableUpdateCompanionBuilder,
      (Task, $$TasksTableReferences),
      Task,
      PrefetchHooks Function({
        bool listId,
        bool parentId,
        bool appointmentsRefs,
        bool milestonesRefs,
        bool taskEdgesRefs,
        bool dependentEdges,
        bool workLogsRefs,
        bool taskFilesRefs,
      })
    >;
typedef $$ChangesTableCreateCompanionBuilder = ChangesCompanion Function({
  required String id,
  required String entityType,
  required String entityId,
  required String deviceId,
  required int occurredUs,
  Value<int?> baseVersion,
  required int version,
  Value<String?> beforeJson,
  required String afterJson,
  Value<int> rowid,
});
typedef $$ChangesTableUpdateCompanionBuilder = ChangesCompanion Function({
  Value<String> id,
  Value<String> entityType,
  Value<String> entityId,
  Value<String> deviceId,
  Value<int> occurredUs,
  Value<int?> baseVersion,
  Value<int> version,
  Value<String?> beforeJson,
  Value<String> afterJson,
  Value<int> rowid,
});

class $$ChangesTableFilterComposer
    extends Composer<_$AgendaDatabase, $ChangesTable> {
  $$ChangesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get entityType => $composableBuilder(
    column: $table.entityType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get entityId => $composableBuilder(
    column: $table.entityId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get deviceId => $composableBuilder(
    column: $table.deviceId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get occurredUs => $composableBuilder(
    column: $table.occurredUs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get baseVersion => $composableBuilder(
    column: $table.baseVersion,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get beforeJson => $composableBuilder(
    column: $table.beforeJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get afterJson => $composableBuilder(
    column: $table.afterJson,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ChangesTableOrderingComposer
    extends Composer<_$AgendaDatabase, $ChangesTable> {
  $$ChangesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get entityType => $composableBuilder(
    column: $table.entityType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get entityId => $composableBuilder(
    column: $table.entityId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get deviceId => $composableBuilder(
    column: $table.deviceId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get occurredUs => $composableBuilder(
    column: $table.occurredUs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get baseVersion => $composableBuilder(
    column: $table.baseVersion,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get beforeJson => $composableBuilder(
    column: $table.beforeJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get afterJson => $composableBuilder(
    column: $table.afterJson,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ChangesTableAnnotationComposer
    extends Composer<_$AgendaDatabase, $ChangesTable> {
  $$ChangesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get entityType => $composableBuilder(
    column: $table.entityType,
    builder: (column) => column,
  );

  GeneratedColumn<String> get entityId =>
      $composableBuilder(column: $table.entityId, builder: (column) => column);

  GeneratedColumn<String> get deviceId =>
      $composableBuilder(column: $table.deviceId, builder: (column) => column);

  GeneratedColumn<int> get occurredUs => $composableBuilder(
    column: $table.occurredUs,
    builder: (column) => column,
  );

  GeneratedColumn<int> get baseVersion => $composableBuilder(
    column: $table.baseVersion,
    builder: (column) => column,
  );

  GeneratedColumn<int> get version =>
      $composableBuilder(column: $table.version, builder: (column) => column);

  GeneratedColumn<String> get beforeJson => $composableBuilder(
    column: $table.beforeJson,
    builder: (column) => column,
  );

  GeneratedColumn<String> get afterJson =>
      $composableBuilder(column: $table.afterJson, builder: (column) => column);
}

class $$ChangesTableTableManager
    extends
        RootTableManager<
          _$AgendaDatabase,
          $ChangesTable,
          Change,
          $$ChangesTableFilterComposer,
          $$ChangesTableOrderingComposer,
          $$ChangesTableAnnotationComposer,
          $$ChangesTableCreateCompanionBuilder,
          $$ChangesTableUpdateCompanionBuilder,
          (Change, BaseReferences<_$AgendaDatabase, $ChangesTable, Change>),
          Change,
          PrefetchHooks Function()
        > {
  $$ChangesTableTableManager(_$AgendaDatabase db, $ChangesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ChangesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ChangesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ChangesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> entityType = const Value.absent(),
                Value<String> entityId = const Value.absent(),
                Value<String> deviceId = const Value.absent(),
                Value<int> occurredUs = const Value.absent(),
                Value<int?> baseVersion = const Value.absent(),
                Value<int> version = const Value.absent(),
                Value<String?> beforeJson = const Value.absent(),
                Value<String> afterJson = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ChangesCompanion(
                id: id,
                entityType: entityType,
                entityId: entityId,
                deviceId: deviceId,
                occurredUs: occurredUs,
                baseVersion: baseVersion,
                version: version,
                beforeJson: beforeJson,
                afterJson: afterJson,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String entityType,
                required String entityId,
                required String deviceId,
                required int occurredUs,
                Value<int?> baseVersion = const Value.absent(),
                required int version,
                Value<String?> beforeJson = const Value.absent(),
                required String afterJson,
                Value<int> rowid = const Value.absent(),
              }) => ChangesCompanion.insert(
                id: id,
                entityType: entityType,
                entityId: entityId,
                deviceId: deviceId,
                occurredUs: occurredUs,
                baseVersion: baseVersion,
                version: version,
                beforeJson: beforeJson,
                afterJson: afterJson,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ChangesTable, Change>(table),
                  BaseReferences<_$AgendaDatabase, $ChangesTable, Change>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ChangesTableProcessedTableManager =
    ProcessedTableManager<
      _$AgendaDatabase,
      $ChangesTable,
      Change,
      $$ChangesTableFilterComposer,
      $$ChangesTableOrderingComposer,
      $$ChangesTableAnnotationComposer,
      $$ChangesTableCreateCompanionBuilder,
      $$ChangesTableUpdateCompanionBuilder,
      (Change, BaseReferences<_$AgendaDatabase, $ChangesTable, Change>),
      Change,
      PrefetchHooks Function()
    >;
typedef $$PreferencesTableCreateCompanionBuilder =
    PreferencesCompanion Function({
      required String id,
      required int createdUs,
      required int updatedUs,
      required int version,
      required String modifiedBy,
      Value<bool> deleted,
      Value<bool> weighted,
      Value<int> scale,
      Value<bool> showDue,
      required int startDays,
      required int endDays,
      required int weekStart,
      required String zone,
      Value<int> rowid,
    });
typedef $$PreferencesTableUpdateCompanionBuilder =
    PreferencesCompanion Function({
      Value<String> id,
      Value<int> createdUs,
      Value<int> updatedUs,
      Value<int> version,
      Value<String> modifiedBy,
      Value<bool> deleted,
      Value<bool> weighted,
      Value<int> scale,
      Value<bool> showDue,
      Value<int> startDays,
      Value<int> endDays,
      Value<int> weekStart,
      Value<String> zone,
      Value<int> rowid,
    });

class $$PreferencesTableFilterComposer
    extends Composer<_$AgendaDatabase, $PreferencesTable> {
  $$PreferencesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdUs => $composableBuilder(
    column: $table.createdUs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedUs => $composableBuilder(
    column: $table.updatedUs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get modifiedBy => $composableBuilder(
    column: $table.modifiedBy,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get deleted => $composableBuilder(
    column: $table.deleted,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get weighted => $composableBuilder(
    column: $table.weighted,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get scale => $composableBuilder(
    column: $table.scale,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get showDue => $composableBuilder(
    column: $table.showDue,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get startDays => $composableBuilder(
    column: $table.startDays,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get endDays => $composableBuilder(
    column: $table.endDays,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get weekStart => $composableBuilder(
    column: $table.weekStart,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get zone => $composableBuilder(
    column: $table.zone,
    builder: (column) => ColumnFilters(column),
  );
}

class $$PreferencesTableOrderingComposer
    extends Composer<_$AgendaDatabase, $PreferencesTable> {
  $$PreferencesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdUs => $composableBuilder(
    column: $table.createdUs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedUs => $composableBuilder(
    column: $table.updatedUs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get modifiedBy => $composableBuilder(
    column: $table.modifiedBy,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get deleted => $composableBuilder(
    column: $table.deleted,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get weighted => $composableBuilder(
    column: $table.weighted,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get scale => $composableBuilder(
    column: $table.scale,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get showDue => $composableBuilder(
    column: $table.showDue,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get startDays => $composableBuilder(
    column: $table.startDays,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get endDays => $composableBuilder(
    column: $table.endDays,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get weekStart => $composableBuilder(
    column: $table.weekStart,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get zone => $composableBuilder(
    column: $table.zone,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$PreferencesTableAnnotationComposer
    extends Composer<_$AgendaDatabase, $PreferencesTable> {
  $$PreferencesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get createdUs =>
      $composableBuilder(column: $table.createdUs, builder: (column) => column);

  GeneratedColumn<int> get updatedUs =>
      $composableBuilder(column: $table.updatedUs, builder: (column) => column);

  GeneratedColumn<int> get version =>
      $composableBuilder(column: $table.version, builder: (column) => column);

  GeneratedColumn<String> get modifiedBy => $composableBuilder(
    column: $table.modifiedBy,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get deleted =>
      $composableBuilder(column: $table.deleted, builder: (column) => column);

  GeneratedColumn<bool> get weighted =>
      $composableBuilder(column: $table.weighted, builder: (column) => column);

  GeneratedColumn<int> get scale =>
      $composableBuilder(column: $table.scale, builder: (column) => column);

  GeneratedColumn<bool> get showDue =>
      $composableBuilder(column: $table.showDue, builder: (column) => column);

  GeneratedColumn<int> get startDays =>
      $composableBuilder(column: $table.startDays, builder: (column) => column);

  GeneratedColumn<int> get endDays =>
      $composableBuilder(column: $table.endDays, builder: (column) => column);

  GeneratedColumn<int> get weekStart =>
      $composableBuilder(column: $table.weekStart, builder: (column) => column);

  GeneratedColumn<String> get zone =>
      $composableBuilder(column: $table.zone, builder: (column) => column);
}

class $$PreferencesTableTableManager
    extends
        RootTableManager<
          _$AgendaDatabase,
          $PreferencesTable,
          Preference,
          $$PreferencesTableFilterComposer,
          $$PreferencesTableOrderingComposer,
          $$PreferencesTableAnnotationComposer,
          $$PreferencesTableCreateCompanionBuilder,
          $$PreferencesTableUpdateCompanionBuilder,
          (
            Preference,
            BaseReferences<_$AgendaDatabase, $PreferencesTable, Preference>,
          ),
          Preference,
          PrefetchHooks Function()
        > {
  $$PreferencesTableTableManager(_$AgendaDatabase db, $PreferencesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PreferencesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PreferencesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PreferencesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<int> createdUs = const Value.absent(),
                Value<int> updatedUs = const Value.absent(),
                Value<int> version = const Value.absent(),
                Value<String> modifiedBy = const Value.absent(),
                Value<bool> deleted = const Value.absent(),
                Value<bool> weighted = const Value.absent(),
                Value<int> scale = const Value.absent(),
                Value<bool> showDue = const Value.absent(),
                Value<int> startDays = const Value.absent(),
                Value<int> endDays = const Value.absent(),
                Value<int> weekStart = const Value.absent(),
                Value<String> zone = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PreferencesCompanion(
                id: id,
                createdUs: createdUs,
                updatedUs: updatedUs,
                version: version,
                modifiedBy: modifiedBy,
                deleted: deleted,
                weighted: weighted,
                scale: scale,
                showDue: showDue,
                startDays: startDays,
                endDays: endDays,
                weekStart: weekStart,
                zone: zone,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required int createdUs,
                required int updatedUs,
                required int version,
                required String modifiedBy,
                Value<bool> deleted = const Value.absent(),
                Value<bool> weighted = const Value.absent(),
                Value<int> scale = const Value.absent(),
                Value<bool> showDue = const Value.absent(),
                required int startDays,
                required int endDays,
                required int weekStart,
                required String zone,
                Value<int> rowid = const Value.absent(),
              }) => PreferencesCompanion.insert(
                id: id,
                createdUs: createdUs,
                updatedUs: updatedUs,
                version: version,
                modifiedBy: modifiedBy,
                deleted: deleted,
                weighted: weighted,
                scale: scale,
                showDue: showDue,
                startDays: startDays,
                endDays: endDays,
                weekStart: weekStart,
                zone: zone,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$PreferencesTable, Preference>(table),
                  BaseReferences<
                    _$AgendaDatabase,
                    $PreferencesTable,
                    Preference
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$PreferencesTableProcessedTableManager =
    ProcessedTableManager<
      _$AgendaDatabase,
      $PreferencesTable,
      Preference,
      $$PreferencesTableFilterComposer,
      $$PreferencesTableOrderingComposer,
      $$PreferencesTableAnnotationComposer,
      $$PreferencesTableCreateCompanionBuilder,
      $$PreferencesTableUpdateCompanionBuilder,
      (
        Preference,
        BaseReferences<_$AgendaDatabase, $PreferencesTable, Preference>,
      ),
      Preference,
      PrefetchHooks Function()
    >;
typedef $$PlannersTableCreateCompanionBuilder = PlannersCompanion Function({
  required String id,
  required int createdUs,
  required int updatedUs,
  required int version,
  required String modifiedBy,
  Value<bool> deleted,
  required String name,
  required int color,
  required bool visible,
  Value<int> rowid,
});
typedef $$PlannersTableUpdateCompanionBuilder = PlannersCompanion Function({
  Value<String> id,
  Value<int> createdUs,
  Value<int> updatedUs,
  Value<int> version,
  Value<String> modifiedBy,
  Value<bool> deleted,
  Value<String> name,
  Value<int> color,
  Value<bool> visible,
  Value<int> rowid,
});

final class $$PlannersTableReferences
    extends BaseReferences<_$AgendaDatabase, $PlannersTable, Planner> {
  $$PlannersTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$AppointmentsTable, List<Appointment>>
  _appointmentsRefsTable(_$AgendaDatabase db) => MultiTypedResultKey.fromTable(
    db.appointments,
    aliasName: 'planners__id__appointments__calendar_id',
  );

  $$AppointmentsTableProcessedTableManager get appointmentsRefs {
    final manager = $$AppointmentsTableTableManager(
      $_db,
      $_db.appointments,
    ).filter((f) => f.calendarId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_appointmentsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$PlannersTableFilterComposer
    extends Composer<_$AgendaDatabase, $PlannersTable> {
  $$PlannersTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdUs => $composableBuilder(
    column: $table.createdUs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedUs => $composableBuilder(
    column: $table.updatedUs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get modifiedBy => $composableBuilder(
    column: $table.modifiedBy,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get deleted => $composableBuilder(
    column: $table.deleted,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get color => $composableBuilder(
    column: $table.color,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get visible => $composableBuilder(
    column: $table.visible,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> appointmentsRefs(
    Expression<bool> Function($$AppointmentsTableFilterComposer f) f,
  ) {
    final $$AppointmentsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.appointments,
      getReferencedColumn: (t) => t.calendarId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AppointmentsTableFilterComposer(
            $db: $db,
            $table: $db.appointments,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$PlannersTableOrderingComposer
    extends Composer<_$AgendaDatabase, $PlannersTable> {
  $$PlannersTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdUs => $composableBuilder(
    column: $table.createdUs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedUs => $composableBuilder(
    column: $table.updatedUs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get modifiedBy => $composableBuilder(
    column: $table.modifiedBy,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get deleted => $composableBuilder(
    column: $table.deleted,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get color => $composableBuilder(
    column: $table.color,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get visible => $composableBuilder(
    column: $table.visible,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$PlannersTableAnnotationComposer
    extends Composer<_$AgendaDatabase, $PlannersTable> {
  $$PlannersTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get createdUs =>
      $composableBuilder(column: $table.createdUs, builder: (column) => column);

  GeneratedColumn<int> get updatedUs =>
      $composableBuilder(column: $table.updatedUs, builder: (column) => column);

  GeneratedColumn<int> get version =>
      $composableBuilder(column: $table.version, builder: (column) => column);

  GeneratedColumn<String> get modifiedBy => $composableBuilder(
    column: $table.modifiedBy,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get deleted =>
      $composableBuilder(column: $table.deleted, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<int> get color =>
      $composableBuilder(column: $table.color, builder: (column) => column);

  GeneratedColumn<bool> get visible =>
      $composableBuilder(column: $table.visible, builder: (column) => column);

  Expression<T> appointmentsRefs<T extends Object>(
    Expression<T> Function($$AppointmentsTableAnnotationComposer a) f,
  ) {
    final $$AppointmentsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.appointments,
      getReferencedColumn: (t) => t.calendarId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AppointmentsTableAnnotationComposer(
            $db: $db,
            $table: $db.appointments,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$PlannersTableTableManager
    extends
        RootTableManager<
          _$AgendaDatabase,
          $PlannersTable,
          Planner,
          $$PlannersTableFilterComposer,
          $$PlannersTableOrderingComposer,
          $$PlannersTableAnnotationComposer,
          $$PlannersTableCreateCompanionBuilder,
          $$PlannersTableUpdateCompanionBuilder,
          (Planner, $$PlannersTableReferences),
          Planner,
          PrefetchHooks Function({bool appointmentsRefs})
        > {
  $$PlannersTableTableManager(_$AgendaDatabase db, $PlannersTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PlannersTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PlannersTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PlannersTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<int> createdUs = const Value.absent(),
                Value<int> updatedUs = const Value.absent(),
                Value<int> version = const Value.absent(),
                Value<String> modifiedBy = const Value.absent(),
                Value<bool> deleted = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<int> color = const Value.absent(),
                Value<bool> visible = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PlannersCompanion(
                id: id,
                createdUs: createdUs,
                updatedUs: updatedUs,
                version: version,
                modifiedBy: modifiedBy,
                deleted: deleted,
                name: name,
                color: color,
                visible: visible,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required int createdUs,
                required int updatedUs,
                required int version,
                required String modifiedBy,
                Value<bool> deleted = const Value.absent(),
                required String name,
                required int color,
                required bool visible,
                Value<int> rowid = const Value.absent(),
              }) => PlannersCompanion.insert(
                id: id,
                createdUs: createdUs,
                updatedUs: updatedUs,
                version: version,
                modifiedBy: modifiedBy,
                deleted: deleted,
                name: name,
                color: color,
                visible: visible,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$PlannersTable, Planner>(table),
                  $$PlannersTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({appointmentsRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [if (appointmentsRefs) db.appointments],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (appointmentsRefs)
                    await $_getPrefetchedDataByColumns<
                      Planner,
                      $PlannersTable,
                      Appointment,
                      $AppointmentsTable
                    >(
                      currentTable: table,
                      referencedTable: $$PlannersTableReferences
                          ._appointmentsRefsTable(db),
                      managerFromTypedResult: (p0) => $$PlannersTableReferences(
                        db,
                        table,
                        p0,
                      ).appointmentsRefs,
                      currentColumn: 'id',
                      referencedColumn: 'calendar_id',
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$PlannersTableProcessedTableManager =
    ProcessedTableManager<
      _$AgendaDatabase,
      $PlannersTable,
      Planner,
      $$PlannersTableFilterComposer,
      $$PlannersTableOrderingComposer,
      $$PlannersTableAnnotationComposer,
      $$PlannersTableCreateCompanionBuilder,
      $$PlannersTableUpdateCompanionBuilder,
      (Planner, $$PlannersTableReferences),
      Planner,
      PrefetchHooks Function({bool appointmentsRefs})
    >;
typedef $$AppointmentsTableCreateCompanionBuilder =
    AppointmentsCompanion Function({
      required String id,
      required int createdUs,
      required int updatedUs,
      required int version,
      required String modifiedBy,
      Value<bool> deleted,
      required String calendarId,
      required String title,
      required String starts,
      required String ends,
      required String zone,
      required bool allDay,
      required String location,
      required String notes,
      Value<int?> color,
      Value<String?> taskId,
      Value<int> rowid,
    });
typedef $$AppointmentsTableUpdateCompanionBuilder =
    AppointmentsCompanion Function({
      Value<String> id,
      Value<int> createdUs,
      Value<int> updatedUs,
      Value<int> version,
      Value<String> modifiedBy,
      Value<bool> deleted,
      Value<String> calendarId,
      Value<String> title,
      Value<String> starts,
      Value<String> ends,
      Value<String> zone,
      Value<bool> allDay,
      Value<String> location,
      Value<String> notes,
      Value<int?> color,
      Value<String?> taskId,
      Value<int> rowid,
    });

final class $$AppointmentsTableReferences
    extends BaseReferences<_$AgendaDatabase, $AppointmentsTable, Appointment> {
  $$AppointmentsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $PlannersTable _calendarIdTable(_$AgendaDatabase db) =>
      db.planners.createAlias('appointments__calendar_id__planners__id');

  $$PlannersTableProcessedTableManager get calendarId {
    final $_column = $_itemColumn<String>('calendar_id')!;

    final manager = $$PlannersTableTableManager(
      $_db,
      $_db.planners,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_calendarIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $TasksTable _taskIdTable(_$AgendaDatabase db) =>
      db.tasks.createAlias('appointments__task_id__tasks__id');

  $$TasksTableProcessedTableManager? get taskId {
    final $_column = $_itemColumn<String>('task_id');
    if ($_column == null) return null;
    final manager = $$TasksTableTableManager(
      $_db,
      $_db.tasks,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_taskIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$MilestonesTable, List<Milestone>>
  _milestonesRefsTable(_$AgendaDatabase db) => MultiTypedResultKey.fromTable(
    db.milestones,
    aliasName: 'appointments__id__milestones__event_id',
  );

  $$MilestonesTableProcessedTableManager get milestonesRefs {
    final manager = $$MilestonesTableTableManager(
      $_db,
      $_db.milestones,
    ).filter((f) => f.eventId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_milestonesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$AppointmentsTableFilterComposer
    extends Composer<_$AgendaDatabase, $AppointmentsTable> {
  $$AppointmentsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdUs => $composableBuilder(
    column: $table.createdUs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedUs => $composableBuilder(
    column: $table.updatedUs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get modifiedBy => $composableBuilder(
    column: $table.modifiedBy,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get deleted => $composableBuilder(
    column: $table.deleted,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get starts => $composableBuilder(
    column: $table.starts,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get ends => $composableBuilder(
    column: $table.ends,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get zone => $composableBuilder(
    column: $table.zone,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get allDay => $composableBuilder(
    column: $table.allDay,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get location => $composableBuilder(
    column: $table.location,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get color => $composableBuilder(
    column: $table.color,
    builder: (column) => ColumnFilters(column),
  );

  $$PlannersTableFilterComposer get calendarId {
    final $$PlannersTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.calendarId,
      referencedTable: $db.planners,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PlannersTableFilterComposer(
            $db: $db,
            $table: $db.planners,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$TasksTableFilterComposer get taskId {
    final $$TasksTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.taskId,
      referencedTable: $db.tasks,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TasksTableFilterComposer(
            $db: $db,
            $table: $db.tasks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> milestonesRefs(
    Expression<bool> Function($$MilestonesTableFilterComposer f) f,
  ) {
    final $$MilestonesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.milestones,
      getReferencedColumn: (t) => t.eventId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MilestonesTableFilterComposer(
            $db: $db,
            $table: $db.milestones,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$AppointmentsTableOrderingComposer
    extends Composer<_$AgendaDatabase, $AppointmentsTable> {
  $$AppointmentsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdUs => $composableBuilder(
    column: $table.createdUs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedUs => $composableBuilder(
    column: $table.updatedUs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get modifiedBy => $composableBuilder(
    column: $table.modifiedBy,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get deleted => $composableBuilder(
    column: $table.deleted,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get starts => $composableBuilder(
    column: $table.starts,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get ends => $composableBuilder(
    column: $table.ends,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get zone => $composableBuilder(
    column: $table.zone,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get allDay => $composableBuilder(
    column: $table.allDay,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get location => $composableBuilder(
    column: $table.location,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get color => $composableBuilder(
    column: $table.color,
    builder: (column) => ColumnOrderings(column),
  );

  $$PlannersTableOrderingComposer get calendarId {
    final $$PlannersTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.calendarId,
      referencedTable: $db.planners,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PlannersTableOrderingComposer(
            $db: $db,
            $table: $db.planners,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$TasksTableOrderingComposer get taskId {
    final $$TasksTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.taskId,
      referencedTable: $db.tasks,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TasksTableOrderingComposer(
            $db: $db,
            $table: $db.tasks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$AppointmentsTableAnnotationComposer
    extends Composer<_$AgendaDatabase, $AppointmentsTable> {
  $$AppointmentsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get createdUs =>
      $composableBuilder(column: $table.createdUs, builder: (column) => column);

  GeneratedColumn<int> get updatedUs =>
      $composableBuilder(column: $table.updatedUs, builder: (column) => column);

  GeneratedColumn<int> get version =>
      $composableBuilder(column: $table.version, builder: (column) => column);

  GeneratedColumn<String> get modifiedBy => $composableBuilder(
    column: $table.modifiedBy,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get deleted =>
      $composableBuilder(column: $table.deleted, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get starts =>
      $composableBuilder(column: $table.starts, builder: (column) => column);

  GeneratedColumn<String> get ends =>
      $composableBuilder(column: $table.ends, builder: (column) => column);

  GeneratedColumn<String> get zone =>
      $composableBuilder(column: $table.zone, builder: (column) => column);

  GeneratedColumn<bool> get allDay =>
      $composableBuilder(column: $table.allDay, builder: (column) => column);

  GeneratedColumn<String> get location =>
      $composableBuilder(column: $table.location, builder: (column) => column);

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);

  GeneratedColumn<int> get color =>
      $composableBuilder(column: $table.color, builder: (column) => column);

  $$PlannersTableAnnotationComposer get calendarId {
    final $$PlannersTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.calendarId,
      referencedTable: $db.planners,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PlannersTableAnnotationComposer(
            $db: $db,
            $table: $db.planners,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$TasksTableAnnotationComposer get taskId {
    final $$TasksTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.taskId,
      referencedTable: $db.tasks,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TasksTableAnnotationComposer(
            $db: $db,
            $table: $db.tasks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> milestonesRefs<T extends Object>(
    Expression<T> Function($$MilestonesTableAnnotationComposer a) f,
  ) {
    final $$MilestonesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.milestones,
      getReferencedColumn: (t) => t.eventId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MilestonesTableAnnotationComposer(
            $db: $db,
            $table: $db.milestones,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$AppointmentsTableTableManager
    extends
        RootTableManager<
          _$AgendaDatabase,
          $AppointmentsTable,
          Appointment,
          $$AppointmentsTableFilterComposer,
          $$AppointmentsTableOrderingComposer,
          $$AppointmentsTableAnnotationComposer,
          $$AppointmentsTableCreateCompanionBuilder,
          $$AppointmentsTableUpdateCompanionBuilder,
          (Appointment, $$AppointmentsTableReferences),
          Appointment,
          PrefetchHooks Function({
            bool calendarId,
            bool taskId,
            bool milestonesRefs,
          })
        > {
  $$AppointmentsTableTableManager(_$AgendaDatabase db, $AppointmentsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AppointmentsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AppointmentsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AppointmentsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<int> createdUs = const Value.absent(),
                Value<int> updatedUs = const Value.absent(),
                Value<int> version = const Value.absent(),
                Value<String> modifiedBy = const Value.absent(),
                Value<bool> deleted = const Value.absent(),
                Value<String> calendarId = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String> starts = const Value.absent(),
                Value<String> ends = const Value.absent(),
                Value<String> zone = const Value.absent(),
                Value<bool> allDay = const Value.absent(),
                Value<String> location = const Value.absent(),
                Value<String> notes = const Value.absent(),
                Value<int?> color = const Value.absent(),
                Value<String?> taskId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AppointmentsCompanion(
                id: id,
                createdUs: createdUs,
                updatedUs: updatedUs,
                version: version,
                modifiedBy: modifiedBy,
                deleted: deleted,
                calendarId: calendarId,
                title: title,
                starts: starts,
                ends: ends,
                zone: zone,
                allDay: allDay,
                location: location,
                notes: notes,
                color: color,
                taskId: taskId,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required int createdUs,
                required int updatedUs,
                required int version,
                required String modifiedBy,
                Value<bool> deleted = const Value.absent(),
                required String calendarId,
                required String title,
                required String starts,
                required String ends,
                required String zone,
                required bool allDay,
                required String location,
                required String notes,
                Value<int?> color = const Value.absent(),
                Value<String?> taskId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AppointmentsCompanion.insert(
                id: id,
                createdUs: createdUs,
                updatedUs: updatedUs,
                version: version,
                modifiedBy: modifiedBy,
                deleted: deleted,
                calendarId: calendarId,
                title: title,
                starts: starts,
                ends: ends,
                zone: zone,
                allDay: allDay,
                location: location,
                notes: notes,
                color: color,
                taskId: taskId,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$AppointmentsTable, Appointment>(table),
                  $$AppointmentsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({calendarId = false, taskId = false, milestonesRefs = false}) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [if (milestonesRefs) db.milestones],
                  addJoins:
                      <
                        T extends TableManagerState<
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic
                        >
                      >(state) {
                        if (calendarId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.calendarId,
                            referencedTable: $$AppointmentsTableReferences
                                ._calendarIdTable(db),
                            referencedColumn: $$AppointmentsTableReferences
                                ._calendarIdTable(db)
                                .id,
                          ) as T;
                        }
                        if (taskId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.taskId,
                            referencedTable: $$AppointmentsTableReferences
                                ._taskIdTable(db),
                            referencedColumn: $$AppointmentsTableReferences
                                ._taskIdTable(db)
                                .id,
                          ) as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (milestonesRefs)
                        await $_getPrefetchedDataByColumns<
                          Appointment,
                          $AppointmentsTable,
                          Milestone,
                          $MilestonesTable
                        >(
                          currentTable: table,
                          referencedTable: $$AppointmentsTableReferences
                              ._milestonesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$AppointmentsTableReferences(
                                db,
                                table,
                                p0,
                              ).milestonesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'event_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$AppointmentsTableProcessedTableManager =
    ProcessedTableManager<
      _$AgendaDatabase,
      $AppointmentsTable,
      Appointment,
      $$AppointmentsTableFilterComposer,
      $$AppointmentsTableOrderingComposer,
      $$AppointmentsTableAnnotationComposer,
      $$AppointmentsTableCreateCompanionBuilder,
      $$AppointmentsTableUpdateCompanionBuilder,
      (Appointment, $$AppointmentsTableReferences),
      Appointment,
      PrefetchHooks Function({
        bool calendarId,
        bool taskId,
        bool milestonesRefs,
      })
    >;
typedef $$MilestonesTableCreateCompanionBuilder = MilestonesCompanion Function({
  required String id,
  required int createdUs,
  required int updatedUs,
  required int version,
  required String modifiedBy,
  Value<bool> deleted,
  Value<String?> eventId,
  required String name,
  Value<String?> target,
  Value<String?> taskId,
  required String notes,
  required int color,
  required bool pinned,
  required bool annual,
  Value<int?> archivedUs,
  Value<int> rowid,
});
typedef $$MilestonesTableUpdateCompanionBuilder = MilestonesCompanion Function({
  Value<String> id,
  Value<int> createdUs,
  Value<int> updatedUs,
  Value<int> version,
  Value<String> modifiedBy,
  Value<bool> deleted,
  Value<String?> eventId,
  Value<String> name,
  Value<String?> target,
  Value<String?> taskId,
  Value<String> notes,
  Value<int> color,
  Value<bool> pinned,
  Value<bool> annual,
  Value<int?> archivedUs,
  Value<int> rowid,
});

final class $$MilestonesTableReferences
    extends BaseReferences<_$AgendaDatabase, $MilestonesTable, Milestone> {
  $$MilestonesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $AppointmentsTable _eventIdTable(_$AgendaDatabase db) =>
      db.appointments.createAlias('milestones__event_id__appointments__id');

  $$AppointmentsTableProcessedTableManager? get eventId {
    final $_column = $_itemColumn<String>('event_id');
    if ($_column == null) return null;
    final manager = $$AppointmentsTableTableManager(
      $_db,
      $_db.appointments,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_eventIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $TasksTable _taskIdTable(_$AgendaDatabase db) =>
      db.tasks.createAlias('milestones__task_id__tasks__id');

  $$TasksTableProcessedTableManager? get taskId {
    final $_column = $_itemColumn<String>('task_id');
    if ($_column == null) return null;
    final manager = $$TasksTableTableManager(
      $_db,
      $_db.tasks,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_taskIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$MilestonesTableFilterComposer
    extends Composer<_$AgendaDatabase, $MilestonesTable> {
  $$MilestonesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdUs => $composableBuilder(
    column: $table.createdUs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedUs => $composableBuilder(
    column: $table.updatedUs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get modifiedBy => $composableBuilder(
    column: $table.modifiedBy,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get deleted => $composableBuilder(
    column: $table.deleted,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get target => $composableBuilder(
    column: $table.target,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get color => $composableBuilder(
    column: $table.color,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get pinned => $composableBuilder(
    column: $table.pinned,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get annual => $composableBuilder(
    column: $table.annual,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get archivedUs => $composableBuilder(
    column: $table.archivedUs,
    builder: (column) => ColumnFilters(column),
  );

  $$AppointmentsTableFilterComposer get eventId {
    final $$AppointmentsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.eventId,
      referencedTable: $db.appointments,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AppointmentsTableFilterComposer(
            $db: $db,
            $table: $db.appointments,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$TasksTableFilterComposer get taskId {
    final $$TasksTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.taskId,
      referencedTable: $db.tasks,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TasksTableFilterComposer(
            $db: $db,
            $table: $db.tasks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$MilestonesTableOrderingComposer
    extends Composer<_$AgendaDatabase, $MilestonesTable> {
  $$MilestonesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdUs => $composableBuilder(
    column: $table.createdUs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedUs => $composableBuilder(
    column: $table.updatedUs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get modifiedBy => $composableBuilder(
    column: $table.modifiedBy,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get deleted => $composableBuilder(
    column: $table.deleted,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get target => $composableBuilder(
    column: $table.target,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get color => $composableBuilder(
    column: $table.color,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get pinned => $composableBuilder(
    column: $table.pinned,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get annual => $composableBuilder(
    column: $table.annual,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get archivedUs => $composableBuilder(
    column: $table.archivedUs,
    builder: (column) => ColumnOrderings(column),
  );

  $$AppointmentsTableOrderingComposer get eventId {
    final $$AppointmentsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.eventId,
      referencedTable: $db.appointments,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AppointmentsTableOrderingComposer(
            $db: $db,
            $table: $db.appointments,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$TasksTableOrderingComposer get taskId {
    final $$TasksTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.taskId,
      referencedTable: $db.tasks,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TasksTableOrderingComposer(
            $db: $db,
            $table: $db.tasks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$MilestonesTableAnnotationComposer
    extends Composer<_$AgendaDatabase, $MilestonesTable> {
  $$MilestonesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get createdUs =>
      $composableBuilder(column: $table.createdUs, builder: (column) => column);

  GeneratedColumn<int> get updatedUs =>
      $composableBuilder(column: $table.updatedUs, builder: (column) => column);

  GeneratedColumn<int> get version =>
      $composableBuilder(column: $table.version, builder: (column) => column);

  GeneratedColumn<String> get modifiedBy => $composableBuilder(
    column: $table.modifiedBy,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get deleted =>
      $composableBuilder(column: $table.deleted, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get target =>
      $composableBuilder(column: $table.target, builder: (column) => column);

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);

  GeneratedColumn<int> get color =>
      $composableBuilder(column: $table.color, builder: (column) => column);

  GeneratedColumn<bool> get pinned =>
      $composableBuilder(column: $table.pinned, builder: (column) => column);

  GeneratedColumn<bool> get annual =>
      $composableBuilder(column: $table.annual, builder: (column) => column);

  GeneratedColumn<int> get archivedUs => $composableBuilder(
    column: $table.archivedUs,
    builder: (column) => column,
  );

  $$AppointmentsTableAnnotationComposer get eventId {
    final $$AppointmentsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.eventId,
      referencedTable: $db.appointments,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AppointmentsTableAnnotationComposer(
            $db: $db,
            $table: $db.appointments,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$TasksTableAnnotationComposer get taskId {
    final $$TasksTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.taskId,
      referencedTable: $db.tasks,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TasksTableAnnotationComposer(
            $db: $db,
            $table: $db.tasks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$MilestonesTableTableManager
    extends
        RootTableManager<
          _$AgendaDatabase,
          $MilestonesTable,
          Milestone,
          $$MilestonesTableFilterComposer,
          $$MilestonesTableOrderingComposer,
          $$MilestonesTableAnnotationComposer,
          $$MilestonesTableCreateCompanionBuilder,
          $$MilestonesTableUpdateCompanionBuilder,
          (Milestone, $$MilestonesTableReferences),
          Milestone,
          PrefetchHooks Function({bool eventId, bool taskId})
        > {
  $$MilestonesTableTableManager(_$AgendaDatabase db, $MilestonesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$MilestonesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$MilestonesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$MilestonesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<int> createdUs = const Value.absent(),
                Value<int> updatedUs = const Value.absent(),
                Value<int> version = const Value.absent(),
                Value<String> modifiedBy = const Value.absent(),
                Value<bool> deleted = const Value.absent(),
                Value<String?> eventId = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String?> target = const Value.absent(),
                Value<String?> taskId = const Value.absent(),
                Value<String> notes = const Value.absent(),
                Value<int> color = const Value.absent(),
                Value<bool> pinned = const Value.absent(),
                Value<bool> annual = const Value.absent(),
                Value<int?> archivedUs = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => MilestonesCompanion(
                id: id,
                createdUs: createdUs,
                updatedUs: updatedUs,
                version: version,
                modifiedBy: modifiedBy,
                deleted: deleted,
                eventId: eventId,
                name: name,
                target: target,
                taskId: taskId,
                notes: notes,
                color: color,
                pinned: pinned,
                annual: annual,
                archivedUs: archivedUs,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required int createdUs,
                required int updatedUs,
                required int version,
                required String modifiedBy,
                Value<bool> deleted = const Value.absent(),
                Value<String?> eventId = const Value.absent(),
                required String name,
                Value<String?> target = const Value.absent(),
                Value<String?> taskId = const Value.absent(),
                required String notes,
                required int color,
                required bool pinned,
                required bool annual,
                Value<int?> archivedUs = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => MilestonesCompanion.insert(
                id: id,
                createdUs: createdUs,
                updatedUs: updatedUs,
                version: version,
                modifiedBy: modifiedBy,
                deleted: deleted,
                eventId: eventId,
                name: name,
                target: target,
                taskId: taskId,
                notes: notes,
                color: color,
                pinned: pinned,
                annual: annual,
                archivedUs: archivedUs,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$MilestonesTable, Milestone>(table),
                  $$MilestonesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({eventId = false, taskId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (eventId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.eventId,
                        referencedTable: $$MilestonesTableReferences
                            ._eventIdTable(db),
                        referencedColumn: $$MilestonesTableReferences
                            ._eventIdTable(db)
                            .id,
                      ) as T;
                    }
                    if (taskId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.taskId,
                        referencedTable: $$MilestonesTableReferences
                            ._taskIdTable(db),
                        referencedColumn: $$MilestonesTableReferences
                            ._taskIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$MilestonesTableProcessedTableManager =
    ProcessedTableManager<
      _$AgendaDatabase,
      $MilestonesTable,
      Milestone,
      $$MilestonesTableFilterComposer,
      $$MilestonesTableOrderingComposer,
      $$MilestonesTableAnnotationComposer,
      $$MilestonesTableCreateCompanionBuilder,
      $$MilestonesTableUpdateCompanionBuilder,
      (Milestone, $$MilestonesTableReferences),
      Milestone,
      PrefetchHooks Function({bool eventId, bool taskId})
    >;
typedef $$CyclesTableCreateCompanionBuilder = CyclesCompanion Function({
  required String id,
  required int createdUs,
  required int updatedUs,
  required int version,
  required String modifiedBy,
  Value<bool> deleted,
  required String payload,
  Value<int> rowid,
});
typedef $$CyclesTableUpdateCompanionBuilder = CyclesCompanion Function({
  Value<String> id,
  Value<int> createdUs,
  Value<int> updatedUs,
  Value<int> version,
  Value<String> modifiedBy,
  Value<bool> deleted,
  Value<String> payload,
  Value<int> rowid,
});

class $$CyclesTableFilterComposer
    extends Composer<_$AgendaDatabase, $CyclesTable> {
  $$CyclesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdUs => $composableBuilder(
    column: $table.createdUs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedUs => $composableBuilder(
    column: $table.updatedUs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get modifiedBy => $composableBuilder(
    column: $table.modifiedBy,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get deleted => $composableBuilder(
    column: $table.deleted,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get payload => $composableBuilder(
    column: $table.payload,
    builder: (column) => ColumnFilters(column),
  );
}

class $$CyclesTableOrderingComposer
    extends Composer<_$AgendaDatabase, $CyclesTable> {
  $$CyclesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdUs => $composableBuilder(
    column: $table.createdUs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedUs => $composableBuilder(
    column: $table.updatedUs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get modifiedBy => $composableBuilder(
    column: $table.modifiedBy,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get deleted => $composableBuilder(
    column: $table.deleted,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get payload => $composableBuilder(
    column: $table.payload,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CyclesTableAnnotationComposer
    extends Composer<_$AgendaDatabase, $CyclesTable> {
  $$CyclesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get createdUs =>
      $composableBuilder(column: $table.createdUs, builder: (column) => column);

  GeneratedColumn<int> get updatedUs =>
      $composableBuilder(column: $table.updatedUs, builder: (column) => column);

  GeneratedColumn<int> get version =>
      $composableBuilder(column: $table.version, builder: (column) => column);

  GeneratedColumn<String> get modifiedBy => $composableBuilder(
    column: $table.modifiedBy,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get deleted =>
      $composableBuilder(column: $table.deleted, builder: (column) => column);

  GeneratedColumn<String> get payload =>
      $composableBuilder(column: $table.payload, builder: (column) => column);
}

class $$CyclesTableTableManager
    extends
        RootTableManager<
          _$AgendaDatabase,
          $CyclesTable,
          Cycle,
          $$CyclesTableFilterComposer,
          $$CyclesTableOrderingComposer,
          $$CyclesTableAnnotationComposer,
          $$CyclesTableCreateCompanionBuilder,
          $$CyclesTableUpdateCompanionBuilder,
          (Cycle, BaseReferences<_$AgendaDatabase, $CyclesTable, Cycle>),
          Cycle,
          PrefetchHooks Function()
        > {
  $$CyclesTableTableManager(_$AgendaDatabase db, $CyclesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CyclesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CyclesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CyclesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<int> createdUs = const Value.absent(),
                Value<int> updatedUs = const Value.absent(),
                Value<int> version = const Value.absent(),
                Value<String> modifiedBy = const Value.absent(),
                Value<bool> deleted = const Value.absent(),
                Value<String> payload = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CyclesCompanion(
                id: id,
                createdUs: createdUs,
                updatedUs: updatedUs,
                version: version,
                modifiedBy: modifiedBy,
                deleted: deleted,
                payload: payload,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required int createdUs,
                required int updatedUs,
                required int version,
                required String modifiedBy,
                Value<bool> deleted = const Value.absent(),
                required String payload,
                Value<int> rowid = const Value.absent(),
              }) => CyclesCompanion.insert(
                id: id,
                createdUs: createdUs,
                updatedUs: updatedUs,
                version: version,
                modifiedBy: modifiedBy,
                deleted: deleted,
                payload: payload,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$CyclesTable, Cycle>(table),
                  BaseReferences<_$AgendaDatabase, $CyclesTable, Cycle>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$CyclesTableProcessedTableManager =
    ProcessedTableManager<
      _$AgendaDatabase,
      $CyclesTable,
      Cycle,
      $$CyclesTableFilterComposer,
      $$CyclesTableOrderingComposer,
      $$CyclesTableAnnotationComposer,
      $$CyclesTableCreateCompanionBuilder,
      $$CyclesTableUpdateCompanionBuilder,
      (Cycle, BaseReferences<_$AgendaDatabase, $CyclesTable, Cycle>),
      Cycle,
      PrefetchHooks Function()
    >;
typedef $$TaskEdgesTableCreateCompanionBuilder = TaskEdgesCompanion Function({
  required String id,
  required int createdUs,
  required int updatedUs,
  required int version,
  required String modifiedBy,
  Value<bool> deleted,
  required String target,
  required String prerequisite,
  Value<int> rowid,
});
typedef $$TaskEdgesTableUpdateCompanionBuilder = TaskEdgesCompanion Function({
  Value<String> id,
  Value<int> createdUs,
  Value<int> updatedUs,
  Value<int> version,
  Value<String> modifiedBy,
  Value<bool> deleted,
  Value<String> target,
  Value<String> prerequisite,
  Value<int> rowid,
});

final class $$TaskEdgesTableReferences
    extends BaseReferences<_$AgendaDatabase, $TaskEdgesTable, TaskEdge> {
  $$TaskEdgesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $TasksTable _targetTable(_$AgendaDatabase db) =>
      db.tasks.createAlias('task_edges__target__tasks__id');

  $$TasksTableProcessedTableManager get target {
    final $_column = $_itemColumn<String>('target')!;

    final manager = $$TasksTableTableManager(
      $_db,
      $_db.tasks,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_targetTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $TasksTable _prerequisiteTable(_$AgendaDatabase db) =>
      db.tasks.createAlias('task_edges__prerequisite__tasks__id');

  $$TasksTableProcessedTableManager get prerequisite {
    final $_column = $_itemColumn<String>('prerequisite')!;

    final manager = $$TasksTableTableManager(
      $_db,
      $_db.tasks,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_prerequisiteTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$TaskEdgesTableFilterComposer
    extends Composer<_$AgendaDatabase, $TaskEdgesTable> {
  $$TaskEdgesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdUs => $composableBuilder(
    column: $table.createdUs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedUs => $composableBuilder(
    column: $table.updatedUs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get modifiedBy => $composableBuilder(
    column: $table.modifiedBy,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get deleted => $composableBuilder(
    column: $table.deleted,
    builder: (column) => ColumnFilters(column),
  );

  $$TasksTableFilterComposer get target {
    final $$TasksTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.target,
      referencedTable: $db.tasks,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TasksTableFilterComposer(
            $db: $db,
            $table: $db.tasks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$TasksTableFilterComposer get prerequisite {
    final $$TasksTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.prerequisite,
      referencedTable: $db.tasks,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TasksTableFilterComposer(
            $db: $db,
            $table: $db.tasks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$TaskEdgesTableOrderingComposer
    extends Composer<_$AgendaDatabase, $TaskEdgesTable> {
  $$TaskEdgesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdUs => $composableBuilder(
    column: $table.createdUs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedUs => $composableBuilder(
    column: $table.updatedUs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get modifiedBy => $composableBuilder(
    column: $table.modifiedBy,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get deleted => $composableBuilder(
    column: $table.deleted,
    builder: (column) => ColumnOrderings(column),
  );

  $$TasksTableOrderingComposer get target {
    final $$TasksTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.target,
      referencedTable: $db.tasks,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TasksTableOrderingComposer(
            $db: $db,
            $table: $db.tasks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$TasksTableOrderingComposer get prerequisite {
    final $$TasksTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.prerequisite,
      referencedTable: $db.tasks,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TasksTableOrderingComposer(
            $db: $db,
            $table: $db.tasks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$TaskEdgesTableAnnotationComposer
    extends Composer<_$AgendaDatabase, $TaskEdgesTable> {
  $$TaskEdgesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get createdUs =>
      $composableBuilder(column: $table.createdUs, builder: (column) => column);

  GeneratedColumn<int> get updatedUs =>
      $composableBuilder(column: $table.updatedUs, builder: (column) => column);

  GeneratedColumn<int> get version =>
      $composableBuilder(column: $table.version, builder: (column) => column);

  GeneratedColumn<String> get modifiedBy => $composableBuilder(
    column: $table.modifiedBy,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get deleted =>
      $composableBuilder(column: $table.deleted, builder: (column) => column);

  $$TasksTableAnnotationComposer get target {
    final $$TasksTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.target,
      referencedTable: $db.tasks,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TasksTableAnnotationComposer(
            $db: $db,
            $table: $db.tasks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$TasksTableAnnotationComposer get prerequisite {
    final $$TasksTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.prerequisite,
      referencedTable: $db.tasks,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TasksTableAnnotationComposer(
            $db: $db,
            $table: $db.tasks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$TaskEdgesTableTableManager
    extends
        RootTableManager<
          _$AgendaDatabase,
          $TaskEdgesTable,
          TaskEdge,
          $$TaskEdgesTableFilterComposer,
          $$TaskEdgesTableOrderingComposer,
          $$TaskEdgesTableAnnotationComposer,
          $$TaskEdgesTableCreateCompanionBuilder,
          $$TaskEdgesTableUpdateCompanionBuilder,
          (TaskEdge, $$TaskEdgesTableReferences),
          TaskEdge,
          PrefetchHooks Function({bool target, bool prerequisite})
        > {
  $$TaskEdgesTableTableManager(_$AgendaDatabase db, $TaskEdgesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$TaskEdgesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$TaskEdgesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$TaskEdgesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<int> createdUs = const Value.absent(),
                Value<int> updatedUs = const Value.absent(),
                Value<int> version = const Value.absent(),
                Value<String> modifiedBy = const Value.absent(),
                Value<bool> deleted = const Value.absent(),
                Value<String> target = const Value.absent(),
                Value<String> prerequisite = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => TaskEdgesCompanion(
                id: id,
                createdUs: createdUs,
                updatedUs: updatedUs,
                version: version,
                modifiedBy: modifiedBy,
                deleted: deleted,
                target: target,
                prerequisite: prerequisite,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required int createdUs,
                required int updatedUs,
                required int version,
                required String modifiedBy,
                Value<bool> deleted = const Value.absent(),
                required String target,
                required String prerequisite,
                Value<int> rowid = const Value.absent(),
              }) => TaskEdgesCompanion.insert(
                id: id,
                createdUs: createdUs,
                updatedUs: updatedUs,
                version: version,
                modifiedBy: modifiedBy,
                deleted: deleted,
                target: target,
                prerequisite: prerequisite,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$TaskEdgesTable, TaskEdge>(table),
                  $$TaskEdgesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({target = false, prerequisite = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (target) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.target,
                        referencedTable: $$TaskEdgesTableReferences
                            ._targetTable(db),
                        referencedColumn: $$TaskEdgesTableReferences
                            ._targetTable(db)
                            .id,
                      ) as T;
                    }
                    if (prerequisite) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.prerequisite,
                        referencedTable: $$TaskEdgesTableReferences
                            ._prerequisiteTable(db),
                        referencedColumn: $$TaskEdgesTableReferences
                            ._prerequisiteTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$TaskEdgesTableProcessedTableManager =
    ProcessedTableManager<
      _$AgendaDatabase,
      $TaskEdgesTable,
      TaskEdge,
      $$TaskEdgesTableFilterComposer,
      $$TaskEdgesTableOrderingComposer,
      $$TaskEdgesTableAnnotationComposer,
      $$TaskEdgesTableCreateCompanionBuilder,
      $$TaskEdgesTableUpdateCompanionBuilder,
      (TaskEdge, $$TaskEdgesTableReferences),
      TaskEdge,
      PrefetchHooks Function({bool target, bool prerequisite})
    >;
typedef $$WorkLogsTableCreateCompanionBuilder = WorkLogsCompanion Function({
  required String id,
  required int createdUs,
  required int updatedUs,
  required int version,
  required String modifiedBy,
  Value<bool> deleted,
  required String taskId,
  required String projectId,
  required int occurredUs,
  required int minutes,
  Value<int> rowid,
});
typedef $$WorkLogsTableUpdateCompanionBuilder = WorkLogsCompanion Function({
  Value<String> id,
  Value<int> createdUs,
  Value<int> updatedUs,
  Value<int> version,
  Value<String> modifiedBy,
  Value<bool> deleted,
  Value<String> taskId,
  Value<String> projectId,
  Value<int> occurredUs,
  Value<int> minutes,
  Value<int> rowid,
});

final class $$WorkLogsTableReferences
    extends BaseReferences<_$AgendaDatabase, $WorkLogsTable, WorkLog> {
  $$WorkLogsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $TasksTable _taskIdTable(_$AgendaDatabase db) =>
      db.tasks.createAlias('work_logs__task_id__tasks__id');

  $$TasksTableProcessedTableManager get taskId {
    final $_column = $_itemColumn<String>('task_id')!;

    final manager = $$TasksTableTableManager(
      $_db,
      $_db.tasks,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_taskIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $TaskListsTable _projectIdTable(_$AgendaDatabase db) =>
      db.taskLists.createAlias('work_logs__project_id__task_lists__id');

  $$TaskListsTableProcessedTableManager get projectId {
    final $_column = $_itemColumn<String>('project_id')!;

    final manager = $$TaskListsTableTableManager(
      $_db,
      $_db.taskLists,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_projectIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$WorkLogsTableFilterComposer
    extends Composer<_$AgendaDatabase, $WorkLogsTable> {
  $$WorkLogsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdUs => $composableBuilder(
    column: $table.createdUs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedUs => $composableBuilder(
    column: $table.updatedUs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get modifiedBy => $composableBuilder(
    column: $table.modifiedBy,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get deleted => $composableBuilder(
    column: $table.deleted,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get occurredUs => $composableBuilder(
    column: $table.occurredUs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get minutes => $composableBuilder(
    column: $table.minutes,
    builder: (column) => ColumnFilters(column),
  );

  $$TasksTableFilterComposer get taskId {
    final $$TasksTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.taskId,
      referencedTable: $db.tasks,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TasksTableFilterComposer(
            $db: $db,
            $table: $db.tasks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$TaskListsTableFilterComposer get projectId {
    final $$TaskListsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.projectId,
      referencedTable: $db.taskLists,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TaskListsTableFilterComposer(
            $db: $db,
            $table: $db.taskLists,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$WorkLogsTableOrderingComposer
    extends Composer<_$AgendaDatabase, $WorkLogsTable> {
  $$WorkLogsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdUs => $composableBuilder(
    column: $table.createdUs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedUs => $composableBuilder(
    column: $table.updatedUs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get modifiedBy => $composableBuilder(
    column: $table.modifiedBy,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get deleted => $composableBuilder(
    column: $table.deleted,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get occurredUs => $composableBuilder(
    column: $table.occurredUs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get minutes => $composableBuilder(
    column: $table.minutes,
    builder: (column) => ColumnOrderings(column),
  );

  $$TasksTableOrderingComposer get taskId {
    final $$TasksTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.taskId,
      referencedTable: $db.tasks,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TasksTableOrderingComposer(
            $db: $db,
            $table: $db.tasks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$TaskListsTableOrderingComposer get projectId {
    final $$TaskListsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.projectId,
      referencedTable: $db.taskLists,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TaskListsTableOrderingComposer(
            $db: $db,
            $table: $db.taskLists,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$WorkLogsTableAnnotationComposer
    extends Composer<_$AgendaDatabase, $WorkLogsTable> {
  $$WorkLogsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get createdUs =>
      $composableBuilder(column: $table.createdUs, builder: (column) => column);

  GeneratedColumn<int> get updatedUs =>
      $composableBuilder(column: $table.updatedUs, builder: (column) => column);

  GeneratedColumn<int> get version =>
      $composableBuilder(column: $table.version, builder: (column) => column);

  GeneratedColumn<String> get modifiedBy => $composableBuilder(
    column: $table.modifiedBy,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get deleted =>
      $composableBuilder(column: $table.deleted, builder: (column) => column);

  GeneratedColumn<int> get occurredUs => $composableBuilder(
    column: $table.occurredUs,
    builder: (column) => column,
  );

  GeneratedColumn<int> get minutes =>
      $composableBuilder(column: $table.minutes, builder: (column) => column);

  $$TasksTableAnnotationComposer get taskId {
    final $$TasksTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.taskId,
      referencedTable: $db.tasks,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TasksTableAnnotationComposer(
            $db: $db,
            $table: $db.tasks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$TaskListsTableAnnotationComposer get projectId {
    final $$TaskListsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.projectId,
      referencedTable: $db.taskLists,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TaskListsTableAnnotationComposer(
            $db: $db,
            $table: $db.taskLists,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$WorkLogsTableTableManager
    extends
        RootTableManager<
          _$AgendaDatabase,
          $WorkLogsTable,
          WorkLog,
          $$WorkLogsTableFilterComposer,
          $$WorkLogsTableOrderingComposer,
          $$WorkLogsTableAnnotationComposer,
          $$WorkLogsTableCreateCompanionBuilder,
          $$WorkLogsTableUpdateCompanionBuilder,
          (WorkLog, $$WorkLogsTableReferences),
          WorkLog,
          PrefetchHooks Function({bool taskId, bool projectId})
        > {
  $$WorkLogsTableTableManager(_$AgendaDatabase db, $WorkLogsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$WorkLogsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$WorkLogsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$WorkLogsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<int> createdUs = const Value.absent(),
                Value<int> updatedUs = const Value.absent(),
                Value<int> version = const Value.absent(),
                Value<String> modifiedBy = const Value.absent(),
                Value<bool> deleted = const Value.absent(),
                Value<String> taskId = const Value.absent(),
                Value<String> projectId = const Value.absent(),
                Value<int> occurredUs = const Value.absent(),
                Value<int> minutes = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => WorkLogsCompanion(
                id: id,
                createdUs: createdUs,
                updatedUs: updatedUs,
                version: version,
                modifiedBy: modifiedBy,
                deleted: deleted,
                taskId: taskId,
                projectId: projectId,
                occurredUs: occurredUs,
                minutes: minutes,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required int createdUs,
                required int updatedUs,
                required int version,
                required String modifiedBy,
                Value<bool> deleted = const Value.absent(),
                required String taskId,
                required String projectId,
                required int occurredUs,
                required int minutes,
                Value<int> rowid = const Value.absent(),
              }) => WorkLogsCompanion.insert(
                id: id,
                createdUs: createdUs,
                updatedUs: updatedUs,
                version: version,
                modifiedBy: modifiedBy,
                deleted: deleted,
                taskId: taskId,
                projectId: projectId,
                occurredUs: occurredUs,
                minutes: minutes,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$WorkLogsTable, WorkLog>(table),
                  $$WorkLogsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({taskId = false, projectId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (taskId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.taskId,
                        referencedTable: $$WorkLogsTableReferences._taskIdTable(
                          db,
                        ),
                        referencedColumn: $$WorkLogsTableReferences
                            ._taskIdTable(db)
                            .id,
                      ) as T;
                    }
                    if (projectId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.projectId,
                        referencedTable: $$WorkLogsTableReferences
                            ._projectIdTable(db),
                        referencedColumn: $$WorkLogsTableReferences
                            ._projectIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$WorkLogsTableProcessedTableManager =
    ProcessedTableManager<
      _$AgendaDatabase,
      $WorkLogsTable,
      WorkLog,
      $$WorkLogsTableFilterComposer,
      $$WorkLogsTableOrderingComposer,
      $$WorkLogsTableAnnotationComposer,
      $$WorkLogsTableCreateCompanionBuilder,
      $$WorkLogsTableUpdateCompanionBuilder,
      (WorkLog, $$WorkLogsTableReferences),
      WorkLog,
      PrefetchHooks Function({bool taskId, bool projectId})
    >;
typedef $$RoutinesTableCreateCompanionBuilder = RoutinesCompanion Function({
  required String id,
  required int createdUs,
  required int updatedUs,
  required int version,
  required String modifiedBy,
  Value<bool> deleted,
  required String payload,
  Value<int> rowid,
});
typedef $$RoutinesTableUpdateCompanionBuilder = RoutinesCompanion Function({
  Value<String> id,
  Value<int> createdUs,
  Value<int> updatedUs,
  Value<int> version,
  Value<String> modifiedBy,
  Value<bool> deleted,
  Value<String> payload,
  Value<int> rowid,
});

class $$RoutinesTableFilterComposer
    extends Composer<_$AgendaDatabase, $RoutinesTable> {
  $$RoutinesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdUs => $composableBuilder(
    column: $table.createdUs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedUs => $composableBuilder(
    column: $table.updatedUs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get modifiedBy => $composableBuilder(
    column: $table.modifiedBy,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get deleted => $composableBuilder(
    column: $table.deleted,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get payload => $composableBuilder(
    column: $table.payload,
    builder: (column) => ColumnFilters(column),
  );
}

class $$RoutinesTableOrderingComposer
    extends Composer<_$AgendaDatabase, $RoutinesTable> {
  $$RoutinesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdUs => $composableBuilder(
    column: $table.createdUs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedUs => $composableBuilder(
    column: $table.updatedUs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get modifiedBy => $composableBuilder(
    column: $table.modifiedBy,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get deleted => $composableBuilder(
    column: $table.deleted,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get payload => $composableBuilder(
    column: $table.payload,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$RoutinesTableAnnotationComposer
    extends Composer<_$AgendaDatabase, $RoutinesTable> {
  $$RoutinesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get createdUs =>
      $composableBuilder(column: $table.createdUs, builder: (column) => column);

  GeneratedColumn<int> get updatedUs =>
      $composableBuilder(column: $table.updatedUs, builder: (column) => column);

  GeneratedColumn<int> get version =>
      $composableBuilder(column: $table.version, builder: (column) => column);

  GeneratedColumn<String> get modifiedBy => $composableBuilder(
    column: $table.modifiedBy,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get deleted =>
      $composableBuilder(column: $table.deleted, builder: (column) => column);

  GeneratedColumn<String> get payload =>
      $composableBuilder(column: $table.payload, builder: (column) => column);
}

class $$RoutinesTableTableManager
    extends
        RootTableManager<
          _$AgendaDatabase,
          $RoutinesTable,
          RoutineRow,
          $$RoutinesTableFilterComposer,
          $$RoutinesTableOrderingComposer,
          $$RoutinesTableAnnotationComposer,
          $$RoutinesTableCreateCompanionBuilder,
          $$RoutinesTableUpdateCompanionBuilder,
          (
            RoutineRow,
            BaseReferences<_$AgendaDatabase, $RoutinesTable, RoutineRow>,
          ),
          RoutineRow,
          PrefetchHooks Function()
        > {
  $$RoutinesTableTableManager(_$AgendaDatabase db, $RoutinesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$RoutinesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$RoutinesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$RoutinesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<int> createdUs = const Value.absent(),
                Value<int> updatedUs = const Value.absent(),
                Value<int> version = const Value.absent(),
                Value<String> modifiedBy = const Value.absent(),
                Value<bool> deleted = const Value.absent(),
                Value<String> payload = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => RoutinesCompanion(
                id: id,
                createdUs: createdUs,
                updatedUs: updatedUs,
                version: version,
                modifiedBy: modifiedBy,
                deleted: deleted,
                payload: payload,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required int createdUs,
                required int updatedUs,
                required int version,
                required String modifiedBy,
                Value<bool> deleted = const Value.absent(),
                required String payload,
                Value<int> rowid = const Value.absent(),
              }) => RoutinesCompanion.insert(
                id: id,
                createdUs: createdUs,
                updatedUs: updatedUs,
                version: version,
                modifiedBy: modifiedBy,
                deleted: deleted,
                payload: payload,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$RoutinesTable, RoutineRow>(table),
                  BaseReferences<_$AgendaDatabase, $RoutinesTable, RoutineRow>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$RoutinesTableProcessedTableManager =
    ProcessedTableManager<
      _$AgendaDatabase,
      $RoutinesTable,
      RoutineRow,
      $$RoutinesTableFilterComposer,
      $$RoutinesTableOrderingComposer,
      $$RoutinesTableAnnotationComposer,
      $$RoutinesTableCreateCompanionBuilder,
      $$RoutinesTableUpdateCompanionBuilder,
      (
        RoutineRow,
        BaseReferences<_$AgendaDatabase, $RoutinesTable, RoutineRow>,
      ),
      RoutineRow,
      PrefetchHooks Function()
    >;
typedef $$AlarmMarksTableCreateCompanionBuilder = AlarmMarksCompanion Function({
  required String id,
  required int createdUs,
  required int updatedUs,
  required int version,
  required String modifiedBy,
  Value<bool> deleted,
  required String fingerprint,
  Value<int?> snoozeUs,
  Value<int> rowid,
});
typedef $$AlarmMarksTableUpdateCompanionBuilder = AlarmMarksCompanion Function({
  Value<String> id,
  Value<int> createdUs,
  Value<int> updatedUs,
  Value<int> version,
  Value<String> modifiedBy,
  Value<bool> deleted,
  Value<String> fingerprint,
  Value<int?> snoozeUs,
  Value<int> rowid,
});

class $$AlarmMarksTableFilterComposer
    extends Composer<_$AgendaDatabase, $AlarmMarksTable> {
  $$AlarmMarksTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdUs => $composableBuilder(
    column: $table.createdUs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedUs => $composableBuilder(
    column: $table.updatedUs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get modifiedBy => $composableBuilder(
    column: $table.modifiedBy,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get deleted => $composableBuilder(
    column: $table.deleted,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get fingerprint => $composableBuilder(
    column: $table.fingerprint,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get snoozeUs => $composableBuilder(
    column: $table.snoozeUs,
    builder: (column) => ColumnFilters(column),
  );
}

class $$AlarmMarksTableOrderingComposer
    extends Composer<_$AgendaDatabase, $AlarmMarksTable> {
  $$AlarmMarksTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdUs => $composableBuilder(
    column: $table.createdUs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedUs => $composableBuilder(
    column: $table.updatedUs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get modifiedBy => $composableBuilder(
    column: $table.modifiedBy,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get deleted => $composableBuilder(
    column: $table.deleted,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get fingerprint => $composableBuilder(
    column: $table.fingerprint,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get snoozeUs => $composableBuilder(
    column: $table.snoozeUs,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$AlarmMarksTableAnnotationComposer
    extends Composer<_$AgendaDatabase, $AlarmMarksTable> {
  $$AlarmMarksTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get createdUs =>
      $composableBuilder(column: $table.createdUs, builder: (column) => column);

  GeneratedColumn<int> get updatedUs =>
      $composableBuilder(column: $table.updatedUs, builder: (column) => column);

  GeneratedColumn<int> get version =>
      $composableBuilder(column: $table.version, builder: (column) => column);

  GeneratedColumn<String> get modifiedBy => $composableBuilder(
    column: $table.modifiedBy,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get deleted =>
      $composableBuilder(column: $table.deleted, builder: (column) => column);

  GeneratedColumn<String> get fingerprint => $composableBuilder(
    column: $table.fingerprint,
    builder: (column) => column,
  );

  GeneratedColumn<int> get snoozeUs =>
      $composableBuilder(column: $table.snoozeUs, builder: (column) => column);
}

class $$AlarmMarksTableTableManager
    extends
        RootTableManager<
          _$AgendaDatabase,
          $AlarmMarksTable,
          AlarmMark,
          $$AlarmMarksTableFilterComposer,
          $$AlarmMarksTableOrderingComposer,
          $$AlarmMarksTableAnnotationComposer,
          $$AlarmMarksTableCreateCompanionBuilder,
          $$AlarmMarksTableUpdateCompanionBuilder,
          (
            AlarmMark,
            BaseReferences<_$AgendaDatabase, $AlarmMarksTable, AlarmMark>,
          ),
          AlarmMark,
          PrefetchHooks Function()
        > {
  $$AlarmMarksTableTableManager(_$AgendaDatabase db, $AlarmMarksTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AlarmMarksTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AlarmMarksTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AlarmMarksTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<int> createdUs = const Value.absent(),
                Value<int> updatedUs = const Value.absent(),
                Value<int> version = const Value.absent(),
                Value<String> modifiedBy = const Value.absent(),
                Value<bool> deleted = const Value.absent(),
                Value<String> fingerprint = const Value.absent(),
                Value<int?> snoozeUs = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AlarmMarksCompanion(
                id: id,
                createdUs: createdUs,
                updatedUs: updatedUs,
                version: version,
                modifiedBy: modifiedBy,
                deleted: deleted,
                fingerprint: fingerprint,
                snoozeUs: snoozeUs,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required int createdUs,
                required int updatedUs,
                required int version,
                required String modifiedBy,
                Value<bool> deleted = const Value.absent(),
                required String fingerprint,
                Value<int?> snoozeUs = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AlarmMarksCompanion.insert(
                id: id,
                createdUs: createdUs,
                updatedUs: updatedUs,
                version: version,
                modifiedBy: modifiedBy,
                deleted: deleted,
                fingerprint: fingerprint,
                snoozeUs: snoozeUs,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$AlarmMarksTable, AlarmMark>(table),
                  BaseReferences<_$AgendaDatabase, $AlarmMarksTable, AlarmMark>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$AlarmMarksTableProcessedTableManager =
    ProcessedTableManager<
      _$AgendaDatabase,
      $AlarmMarksTable,
      AlarmMark,
      $$AlarmMarksTableFilterComposer,
      $$AlarmMarksTableOrderingComposer,
      $$AlarmMarksTableAnnotationComposer,
      $$AlarmMarksTableCreateCompanionBuilder,
      $$AlarmMarksTableUpdateCompanionBuilder,
      (
        AlarmMark,
        BaseReferences<_$AgendaDatabase, $AlarmMarksTable, AlarmMark>,
      ),
      AlarmMark,
      PrefetchHooks Function()
    >;
typedef $$SavedFiltersTableCreateCompanionBuilder =
    SavedFiltersCompanion Function({
      required String id,
      required int createdUs,
      required int updatedUs,
      required int version,
      required String modifiedBy,
      Value<bool> deleted,
      required String name,
      Value<String?> listId,
      required String query,
      Value<int?> horizon,
      required bool finished,
      required bool starred,
      Value<int?> priority,
      Value<int> rowid,
    });
typedef $$SavedFiltersTableUpdateCompanionBuilder =
    SavedFiltersCompanion Function({
      Value<String> id,
      Value<int> createdUs,
      Value<int> updatedUs,
      Value<int> version,
      Value<String> modifiedBy,
      Value<bool> deleted,
      Value<String> name,
      Value<String?> listId,
      Value<String> query,
      Value<int?> horizon,
      Value<bool> finished,
      Value<bool> starred,
      Value<int?> priority,
      Value<int> rowid,
    });

final class $$SavedFiltersTableReferences
    extends BaseReferences<_$AgendaDatabase, $SavedFiltersTable, SavedFilter> {
  $$SavedFiltersTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $TaskListsTable _listIdTable(_$AgendaDatabase db) =>
      db.taskLists.createAlias('saved_filters__list_id__task_lists__id');

  $$TaskListsTableProcessedTableManager? get listId {
    final $_column = $_itemColumn<String>('list_id');
    if ($_column == null) return null;
    final manager = $$TaskListsTableTableManager(
      $_db,
      $_db.taskLists,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_listIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$SavedFiltersTableFilterComposer
    extends Composer<_$AgendaDatabase, $SavedFiltersTable> {
  $$SavedFiltersTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdUs => $composableBuilder(
    column: $table.createdUs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedUs => $composableBuilder(
    column: $table.updatedUs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get modifiedBy => $composableBuilder(
    column: $table.modifiedBy,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get deleted => $composableBuilder(
    column: $table.deleted,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get query => $composableBuilder(
    column: $table.query,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get horizon => $composableBuilder(
    column: $table.horizon,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get finished => $composableBuilder(
    column: $table.finished,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get starred => $composableBuilder(
    column: $table.starred,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get priority => $composableBuilder(
    column: $table.priority,
    builder: (column) => ColumnFilters(column),
  );

  $$TaskListsTableFilterComposer get listId {
    final $$TaskListsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.listId,
      referencedTable: $db.taskLists,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TaskListsTableFilterComposer(
            $db: $db,
            $table: $db.taskLists,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$SavedFiltersTableOrderingComposer
    extends Composer<_$AgendaDatabase, $SavedFiltersTable> {
  $$SavedFiltersTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdUs => $composableBuilder(
    column: $table.createdUs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedUs => $composableBuilder(
    column: $table.updatedUs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get modifiedBy => $composableBuilder(
    column: $table.modifiedBy,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get deleted => $composableBuilder(
    column: $table.deleted,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get query => $composableBuilder(
    column: $table.query,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get horizon => $composableBuilder(
    column: $table.horizon,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get finished => $composableBuilder(
    column: $table.finished,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get starred => $composableBuilder(
    column: $table.starred,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get priority => $composableBuilder(
    column: $table.priority,
    builder: (column) => ColumnOrderings(column),
  );

  $$TaskListsTableOrderingComposer get listId {
    final $$TaskListsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.listId,
      referencedTable: $db.taskLists,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TaskListsTableOrderingComposer(
            $db: $db,
            $table: $db.taskLists,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$SavedFiltersTableAnnotationComposer
    extends Composer<_$AgendaDatabase, $SavedFiltersTable> {
  $$SavedFiltersTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get createdUs =>
      $composableBuilder(column: $table.createdUs, builder: (column) => column);

  GeneratedColumn<int> get updatedUs =>
      $composableBuilder(column: $table.updatedUs, builder: (column) => column);

  GeneratedColumn<int> get version =>
      $composableBuilder(column: $table.version, builder: (column) => column);

  GeneratedColumn<String> get modifiedBy => $composableBuilder(
    column: $table.modifiedBy,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get deleted =>
      $composableBuilder(column: $table.deleted, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get query =>
      $composableBuilder(column: $table.query, builder: (column) => column);

  GeneratedColumn<int> get horizon =>
      $composableBuilder(column: $table.horizon, builder: (column) => column);

  GeneratedColumn<bool> get finished =>
      $composableBuilder(column: $table.finished, builder: (column) => column);

  GeneratedColumn<bool> get starred =>
      $composableBuilder(column: $table.starred, builder: (column) => column);

  GeneratedColumn<int> get priority =>
      $composableBuilder(column: $table.priority, builder: (column) => column);

  $$TaskListsTableAnnotationComposer get listId {
    final $$TaskListsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.listId,
      referencedTable: $db.taskLists,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TaskListsTableAnnotationComposer(
            $db: $db,
            $table: $db.taskLists,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$SavedFiltersTableTableManager
    extends
        RootTableManager<
          _$AgendaDatabase,
          $SavedFiltersTable,
          SavedFilter,
          $$SavedFiltersTableFilterComposer,
          $$SavedFiltersTableOrderingComposer,
          $$SavedFiltersTableAnnotationComposer,
          $$SavedFiltersTableCreateCompanionBuilder,
          $$SavedFiltersTableUpdateCompanionBuilder,
          (SavedFilter, $$SavedFiltersTableReferences),
          SavedFilter,
          PrefetchHooks Function({bool listId})
        > {
  $$SavedFiltersTableTableManager(_$AgendaDatabase db, $SavedFiltersTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SavedFiltersTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SavedFiltersTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SavedFiltersTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<int> createdUs = const Value.absent(),
                Value<int> updatedUs = const Value.absent(),
                Value<int> version = const Value.absent(),
                Value<String> modifiedBy = const Value.absent(),
                Value<bool> deleted = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String?> listId = const Value.absent(),
                Value<String> query = const Value.absent(),
                Value<int?> horizon = const Value.absent(),
                Value<bool> finished = const Value.absent(),
                Value<bool> starred = const Value.absent(),
                Value<int?> priority = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SavedFiltersCompanion(
                id: id,
                createdUs: createdUs,
                updatedUs: updatedUs,
                version: version,
                modifiedBy: modifiedBy,
                deleted: deleted,
                name: name,
                listId: listId,
                query: query,
                horizon: horizon,
                finished: finished,
                starred: starred,
                priority: priority,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required int createdUs,
                required int updatedUs,
                required int version,
                required String modifiedBy,
                Value<bool> deleted = const Value.absent(),
                required String name,
                Value<String?> listId = const Value.absent(),
                required String query,
                Value<int?> horizon = const Value.absent(),
                required bool finished,
                required bool starred,
                Value<int?> priority = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SavedFiltersCompanion.insert(
                id: id,
                createdUs: createdUs,
                updatedUs: updatedUs,
                version: version,
                modifiedBy: modifiedBy,
                deleted: deleted,
                name: name,
                listId: listId,
                query: query,
                horizon: horizon,
                finished: finished,
                starred: starred,
                priority: priority,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SavedFiltersTable, SavedFilter>(table),
                  $$SavedFiltersTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({listId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (listId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.listId,
                        referencedTable: $$SavedFiltersTableReferences
                            ._listIdTable(db),
                        referencedColumn: $$SavedFiltersTableReferences
                            ._listIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$SavedFiltersTableProcessedTableManager =
    ProcessedTableManager<
      _$AgendaDatabase,
      $SavedFiltersTable,
      SavedFilter,
      $$SavedFiltersTableFilterComposer,
      $$SavedFiltersTableOrderingComposer,
      $$SavedFiltersTableAnnotationComposer,
      $$SavedFiltersTableCreateCompanionBuilder,
      $$SavedFiltersTableUpdateCompanionBuilder,
      (SavedFilter, $$SavedFiltersTableReferences),
      SavedFilter,
      PrefetchHooks Function({bool listId})
    >;
typedef $$TaskFilesTableCreateCompanionBuilder = TaskFilesCompanion Function({
  required String id,
  required int createdUs,
  required int updatedUs,
  required int version,
  required String modifiedBy,
  Value<bool> deleted,
  required String taskId,
  required String name,
  required String content,
  required String digest,
  required int size,
  Value<int> rowid,
});
typedef $$TaskFilesTableUpdateCompanionBuilder = TaskFilesCompanion Function({
  Value<String> id,
  Value<int> createdUs,
  Value<int> updatedUs,
  Value<int> version,
  Value<String> modifiedBy,
  Value<bool> deleted,
  Value<String> taskId,
  Value<String> name,
  Value<String> content,
  Value<String> digest,
  Value<int> size,
  Value<int> rowid,
});

final class $$TaskFilesTableReferences
    extends BaseReferences<_$AgendaDatabase, $TaskFilesTable, TaskFile> {
  $$TaskFilesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $TasksTable _taskIdTable(_$AgendaDatabase db) =>
      db.tasks.createAlias('task_files__task_id__tasks__id');

  $$TasksTableProcessedTableManager get taskId {
    final $_column = $_itemColumn<String>('task_id')!;

    final manager = $$TasksTableTableManager(
      $_db,
      $_db.tasks,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_taskIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$TaskFilesTableFilterComposer
    extends Composer<_$AgendaDatabase, $TaskFilesTable> {
  $$TaskFilesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdUs => $composableBuilder(
    column: $table.createdUs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedUs => $composableBuilder(
    column: $table.updatedUs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get modifiedBy => $composableBuilder(
    column: $table.modifiedBy,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get deleted => $composableBuilder(
    column: $table.deleted,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get content => $composableBuilder(
    column: $table.content,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get digest => $composableBuilder(
    column: $table.digest,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get size => $composableBuilder(
    column: $table.size,
    builder: (column) => ColumnFilters(column),
  );

  $$TasksTableFilterComposer get taskId {
    final $$TasksTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.taskId,
      referencedTable: $db.tasks,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TasksTableFilterComposer(
            $db: $db,
            $table: $db.tasks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$TaskFilesTableOrderingComposer
    extends Composer<_$AgendaDatabase, $TaskFilesTable> {
  $$TaskFilesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdUs => $composableBuilder(
    column: $table.createdUs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedUs => $composableBuilder(
    column: $table.updatedUs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get modifiedBy => $composableBuilder(
    column: $table.modifiedBy,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get deleted => $composableBuilder(
    column: $table.deleted,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get content => $composableBuilder(
    column: $table.content,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get digest => $composableBuilder(
    column: $table.digest,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get size => $composableBuilder(
    column: $table.size,
    builder: (column) => ColumnOrderings(column),
  );

  $$TasksTableOrderingComposer get taskId {
    final $$TasksTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.taskId,
      referencedTable: $db.tasks,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TasksTableOrderingComposer(
            $db: $db,
            $table: $db.tasks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$TaskFilesTableAnnotationComposer
    extends Composer<_$AgendaDatabase, $TaskFilesTable> {
  $$TaskFilesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get createdUs =>
      $composableBuilder(column: $table.createdUs, builder: (column) => column);

  GeneratedColumn<int> get updatedUs =>
      $composableBuilder(column: $table.updatedUs, builder: (column) => column);

  GeneratedColumn<int> get version =>
      $composableBuilder(column: $table.version, builder: (column) => column);

  GeneratedColumn<String> get modifiedBy => $composableBuilder(
    column: $table.modifiedBy,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get deleted =>
      $composableBuilder(column: $table.deleted, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get content =>
      $composableBuilder(column: $table.content, builder: (column) => column);

  GeneratedColumn<String> get digest =>
      $composableBuilder(column: $table.digest, builder: (column) => column);

  GeneratedColumn<int> get size =>
      $composableBuilder(column: $table.size, builder: (column) => column);

  $$TasksTableAnnotationComposer get taskId {
    final $$TasksTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.taskId,
      referencedTable: $db.tasks,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TasksTableAnnotationComposer(
            $db: $db,
            $table: $db.tasks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$TaskFilesTableTableManager
    extends
        RootTableManager<
          _$AgendaDatabase,
          $TaskFilesTable,
          TaskFile,
          $$TaskFilesTableFilterComposer,
          $$TaskFilesTableOrderingComposer,
          $$TaskFilesTableAnnotationComposer,
          $$TaskFilesTableCreateCompanionBuilder,
          $$TaskFilesTableUpdateCompanionBuilder,
          (TaskFile, $$TaskFilesTableReferences),
          TaskFile,
          PrefetchHooks Function({bool taskId})
        > {
  $$TaskFilesTableTableManager(_$AgendaDatabase db, $TaskFilesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$TaskFilesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$TaskFilesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$TaskFilesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<int> createdUs = const Value.absent(),
                Value<int> updatedUs = const Value.absent(),
                Value<int> version = const Value.absent(),
                Value<String> modifiedBy = const Value.absent(),
                Value<bool> deleted = const Value.absent(),
                Value<String> taskId = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> content = const Value.absent(),
                Value<String> digest = const Value.absent(),
                Value<int> size = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => TaskFilesCompanion(
                id: id,
                createdUs: createdUs,
                updatedUs: updatedUs,
                version: version,
                modifiedBy: modifiedBy,
                deleted: deleted,
                taskId: taskId,
                name: name,
                content: content,
                digest: digest,
                size: size,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required int createdUs,
                required int updatedUs,
                required int version,
                required String modifiedBy,
                Value<bool> deleted = const Value.absent(),
                required String taskId,
                required String name,
                required String content,
                required String digest,
                required int size,
                Value<int> rowid = const Value.absent(),
              }) => TaskFilesCompanion.insert(
                id: id,
                createdUs: createdUs,
                updatedUs: updatedUs,
                version: version,
                modifiedBy: modifiedBy,
                deleted: deleted,
                taskId: taskId,
                name: name,
                content: content,
                digest: digest,
                size: size,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$TaskFilesTable, TaskFile>(table),
                  $$TaskFilesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({taskId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (taskId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.taskId,
                        referencedTable: $$TaskFilesTableReferences
                            ._taskIdTable(db),
                        referencedColumn: $$TaskFilesTableReferences
                            ._taskIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$TaskFilesTableProcessedTableManager =
    ProcessedTableManager<
      _$AgendaDatabase,
      $TaskFilesTable,
      TaskFile,
      $$TaskFilesTableFilterComposer,
      $$TaskFilesTableOrderingComposer,
      $$TaskFilesTableAnnotationComposer,
      $$TaskFilesTableCreateCompanionBuilder,
      $$TaskFilesTableUpdateCompanionBuilder,
      (TaskFile, $$TaskFilesTableReferences),
      TaskFile,
      PrefetchHooks Function({bool taskId})
    >;

class $AgendaDatabaseManager {
  final _$AgendaDatabase _db;
  $AgendaDatabaseManager(this._db);
  $$LocalMetadataTableTableManager get localMetadata =>
      $$LocalMetadataTableTableManager(_db, _db.localMetadata);
  $$TaskListsTableTableManager get taskLists =>
      $$TaskListsTableTableManager(_db, _db.taskLists);
  $$TasksTableTableManager get tasks =>
      $$TasksTableTableManager(_db, _db.tasks);
  $$ChangesTableTableManager get changes =>
      $$ChangesTableTableManager(_db, _db.changes);
  $$PreferencesTableTableManager get preferences =>
      $$PreferencesTableTableManager(_db, _db.preferences);
  $$PlannersTableTableManager get planners =>
      $$PlannersTableTableManager(_db, _db.planners);
  $$AppointmentsTableTableManager get appointments =>
      $$AppointmentsTableTableManager(_db, _db.appointments);
  $$MilestonesTableTableManager get milestones =>
      $$MilestonesTableTableManager(_db, _db.milestones);
  $$CyclesTableTableManager get cycles =>
      $$CyclesTableTableManager(_db, _db.cycles);
  $$TaskEdgesTableTableManager get taskEdges =>
      $$TaskEdgesTableTableManager(_db, _db.taskEdges);
  $$WorkLogsTableTableManager get workLogs =>
      $$WorkLogsTableTableManager(_db, _db.workLogs);
  $$RoutinesTableTableManager get routines =>
      $$RoutinesTableTableManager(_db, _db.routines);
  $$AlarmMarksTableTableManager get alarmMarks =>
      $$AlarmMarksTableTableManager(_db, _db.alarmMarks);
  $$SavedFiltersTableTableManager get savedFilters =>
      $$SavedFiltersTableTableManager(_db, _db.savedFilters);
  $$TaskFilesTableTableManager get taskFiles =>
      $$TaskFilesTableTableManager(_db, _db.taskFiles);
}
