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

abstract class _$AgendaDatabase extends GeneratedDatabase {
  _$AgendaDatabase(QueryExecutor e) : super(e);
  $AgendaDatabaseManager get managers => $AgendaDatabaseManager(this);
  late final $LocalMetadataTable localMetadata = $LocalMetadataTable(this);
  late final $TaskListsTable taskLists = $TaskListsTable(this);
  late final $TasksTable tasks = $TasksTable(this);
  late final $ChangesTable changes = $ChangesTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    localMetadata,
    taskLists,
    tasks,
    changes,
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
          PrefetchHooks Function({bool tasksRefs})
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
          prefetchHooksCallback: ({tasksRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [if (tasksRefs) db.tasks],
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
                          $$TaskListsTableReferences(db, table, p0).tasksRefs,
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
      PrefetchHooks Function({bool tasksRefs})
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
          PrefetchHooks Function({bool listId, bool parentId})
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
          prefetchHooksCallback: ({listId = false, parentId = false}) {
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
                        referencedTable: $$TasksTableReferences._listIdTable(
                          db,
                        ),
                        referencedColumn: $$TasksTableReferences
                            ._listIdTable(db)
                            .id,
                      ) as T;
                    }
                    if (parentId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.parentId,
                        referencedTable: $$TasksTableReferences._parentIdTable(
                          db,
                        ),
                        referencedColumn: $$TasksTableReferences
                            ._parentIdTable(db)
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
      PrefetchHooks Function({bool listId, bool parentId})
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
}
