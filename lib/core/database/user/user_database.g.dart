// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'user_database.dart';

// ignore_for_file: type=lint
class $ListsTable extends Lists with TableInfo<$ListsTable, UserList> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ListsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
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
  @override
  late final GeneratedColumnWithTypeConverter<ListKind, String> kind =
      GeneratedColumn<String>(
        'kind',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<ListKind>($ListsTable.$converterkind);
  static const VerificationMeta _sortOrderMeta = const VerificationMeta(
    'sortOrder',
  );
  @override
  late final GeneratedColumn<int> sortOrder = GeneratedColumn<int>(
    'sort_order',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [id, name, kind, sortOrder, createdAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'lists';
  @override
  VerificationContext validateIntegrity(
    Insertable<UserList> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('sort_order')) {
      context.handle(
        _sortOrderMeta,
        sortOrder.isAcceptableOrUnknown(data['sort_order']!, _sortOrderMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  UserList map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return UserList(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      kind: $ListsTable.$converterkind.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}kind'],
        )!,
      ),
      sortOrder: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sort_order'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $ListsTable createAlias(String alias) {
    return $ListsTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<ListKind, String, String> $converterkind =
      const EnumNameConverter<ListKind>(ListKind.values);
}

class UserList extends DataClass implements Insertable<UserList> {
  final int id;
  final String name;
  final ListKind kind;
  final int sortOrder;
  final DateTime createdAt;
  const UserList({
    required this.id,
    required this.name,
    required this.kind,
    required this.sortOrder,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['name'] = Variable<String>(name);
    {
      map['kind'] = Variable<String>($ListsTable.$converterkind.toSql(kind));
    }
    map['sort_order'] = Variable<int>(sortOrder);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  ListsCompanion toCompanion(bool nullToAbsent) {
    return ListsCompanion(
      id: Value(id),
      name: Value(name),
      kind: Value(kind),
      sortOrder: Value(sortOrder),
      createdAt: Value(createdAt),
    );
  }

  factory UserList.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return UserList(
      id: serializer.fromJson<int>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      kind: $ListsTable.$converterkind.fromJson(
        serializer.fromJson<String>(json['kind']),
      ),
      sortOrder: serializer.fromJson<int>(json['sortOrder']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'name': serializer.toJson<String>(name),
      'kind': serializer.toJson<String>(
        $ListsTable.$converterkind.toJson(kind),
      ),
      'sortOrder': serializer.toJson<int>(sortOrder),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  UserList copyWith({
    int? id,
    String? name,
    ListKind? kind,
    int? sortOrder,
    DateTime? createdAt,
  }) => UserList(
    id: id ?? this.id,
    name: name ?? this.name,
    kind: kind ?? this.kind,
    sortOrder: sortOrder ?? this.sortOrder,
    createdAt: createdAt ?? this.createdAt,
  );
  UserList copyWithCompanion(ListsCompanion data) {
    return UserList(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      kind: data.kind.present ? data.kind.value : this.kind,
      sortOrder: data.sortOrder.present ? data.sortOrder.value : this.sortOrder,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('UserList(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('kind: $kind, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, name, kind, sortOrder, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is UserList &&
          other.id == this.id &&
          other.name == this.name &&
          other.kind == this.kind &&
          other.sortOrder == this.sortOrder &&
          other.createdAt == this.createdAt);
}

class ListsCompanion extends UpdateCompanion<UserList> {
  final Value<int> id;
  final Value<String> name;
  final Value<ListKind> kind;
  final Value<int> sortOrder;
  final Value<DateTime> createdAt;
  const ListsCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.kind = const Value.absent(),
    this.sortOrder = const Value.absent(),
    this.createdAt = const Value.absent(),
  });
  ListsCompanion.insert({
    this.id = const Value.absent(),
    required String name,
    required ListKind kind,
    this.sortOrder = const Value.absent(),
    this.createdAt = const Value.absent(),
  }) : name = Value(name),
       kind = Value(kind);
  static Insertable<UserList> custom({
    Expression<int>? id,
    Expression<String>? name,
    Expression<String>? kind,
    Expression<int>? sortOrder,
    Expression<DateTime>? createdAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (kind != null) 'kind': kind,
      if (sortOrder != null) 'sort_order': sortOrder,
      if (createdAt != null) 'created_at': createdAt,
    });
  }

  ListsCompanion copyWith({
    Value<int>? id,
    Value<String>? name,
    Value<ListKind>? kind,
    Value<int>? sortOrder,
    Value<DateTime>? createdAt,
  }) {
    return ListsCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      kind: kind ?? this.kind,
      sortOrder: sortOrder ?? this.sortOrder,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(
        $ListsTable.$converterkind.toSql(kind.value),
      );
    }
    if (sortOrder.present) {
      map['sort_order'] = Variable<int>(sortOrder.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ListsCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('kind: $kind, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }
}

class $ListItemsTable extends ListItems
    with TableInfo<$ListItemsTable, ListItem> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ListItemsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _scryfallUuidMeta = const VerificationMeta(
    'scryfallUuid',
  );
  @override
  late final GeneratedColumn<String> scryfallUuid = GeneratedColumn<String>(
    'scryfall_uuid',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _oracleUuidMeta = const VerificationMeta(
    'oracleUuid',
  );
  @override
  late final GeneratedColumn<String> oracleUuid = GeneratedColumn<String>(
    'oracle_uuid',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _setCodeMeta = const VerificationMeta(
    'setCode',
  );
  @override
  late final GeneratedColumn<String> setCode = GeneratedColumn<String>(
    'set_code',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _collectorNumberMeta = const VerificationMeta(
    'collectorNumber',
  );
  @override
  late final GeneratedColumn<String> collectorNumber = GeneratedColumn<String>(
    'collector_number',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _isOrphanMeta = const VerificationMeta(
    'isOrphan',
  );
  @override
  late final GeneratedColumn<bool> isOrphan = GeneratedColumn<bool>(
    'is_orphan',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_orphan" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _listIdMeta = const VerificationMeta('listId');
  @override
  late final GeneratedColumn<int> listId = GeneratedColumn<int>(
    'list_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES lists (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _quantityMeta = const VerificationMeta(
    'quantity',
  );
  @override
  late final GeneratedColumn<int> quantity = GeneratedColumn<int>(
    'quantity',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  @override
  late final GeneratedColumnWithTypeConverter<CardFinish, String> finish =
      GeneratedColumn<String>(
        'finish',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: Constant(CardFinish.nonfoil.name),
      ).withConverter<CardFinish>($ListItemsTable.$converterfinish);
  @override
  late final GeneratedColumnWithTypeConverter<CardCondition, String> condition =
      GeneratedColumn<String>(
        'condition',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: Constant(CardCondition.nm.name),
      ).withConverter<CardCondition>($ListItemsTable.$convertercondition);
  static const VerificationMeta _languageMeta = const VerificationMeta(
    'language',
  );
  @override
  late final GeneratedColumn<String> language = GeneratedColumn<String>(
    'language',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('en'),
  );
  static const VerificationMeta _addedAtMeta = const VerificationMeta(
    'addedAt',
  );
  @override
  late final GeneratedColumn<DateTime> addedAt = GeneratedColumn<DateTime>(
    'added_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [
    scryfallUuid,
    oracleUuid,
    setCode,
    collectorNumber,
    isOrphan,
    id,
    listId,
    quantity,
    finish,
    condition,
    language,
    addedAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'list_items';
  @override
  VerificationContext validateIntegrity(
    Insertable<ListItem> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('scryfall_uuid')) {
      context.handle(
        _scryfallUuidMeta,
        scryfallUuid.isAcceptableOrUnknown(
          data['scryfall_uuid']!,
          _scryfallUuidMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_scryfallUuidMeta);
    }
    if (data.containsKey('oracle_uuid')) {
      context.handle(
        _oracleUuidMeta,
        oracleUuid.isAcceptableOrUnknown(data['oracle_uuid']!, _oracleUuidMeta),
      );
    } else if (isInserting) {
      context.missing(_oracleUuidMeta);
    }
    if (data.containsKey('set_code')) {
      context.handle(
        _setCodeMeta,
        setCode.isAcceptableOrUnknown(data['set_code']!, _setCodeMeta),
      );
    } else if (isInserting) {
      context.missing(_setCodeMeta);
    }
    if (data.containsKey('collector_number')) {
      context.handle(
        _collectorNumberMeta,
        collectorNumber.isAcceptableOrUnknown(
          data['collector_number']!,
          _collectorNumberMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_collectorNumberMeta);
    }
    if (data.containsKey('is_orphan')) {
      context.handle(
        _isOrphanMeta,
        isOrphan.isAcceptableOrUnknown(data['is_orphan']!, _isOrphanMeta),
      );
    }
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('list_id')) {
      context.handle(
        _listIdMeta,
        listId.isAcceptableOrUnknown(data['list_id']!, _listIdMeta),
      );
    } else if (isInserting) {
      context.missing(_listIdMeta);
    }
    if (data.containsKey('quantity')) {
      context.handle(
        _quantityMeta,
        quantity.isAcceptableOrUnknown(data['quantity']!, _quantityMeta),
      );
    }
    if (data.containsKey('language')) {
      context.handle(
        _languageMeta,
        language.isAcceptableOrUnknown(data['language']!, _languageMeta),
      );
    }
    if (data.containsKey('added_at')) {
      context.handle(
        _addedAtMeta,
        addedAt.isAcceptableOrUnknown(data['added_at']!, _addedAtMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {listId, scryfallUuid, finish, condition, language},
  ];
  @override
  ListItem map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ListItem(
      scryfallUuid: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}scryfall_uuid'],
      )!,
      oracleUuid: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}oracle_uuid'],
      )!,
      setCode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}set_code'],
      )!,
      collectorNumber: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}collector_number'],
      )!,
      isOrphan: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_orphan'],
      )!,
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      listId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}list_id'],
      )!,
      quantity: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}quantity'],
      )!,
      finish: $ListItemsTable.$converterfinish.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}finish'],
        )!,
      ),
      condition: $ListItemsTable.$convertercondition.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}condition'],
        )!,
      ),
      language: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}language'],
      )!,
      addedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}added_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $ListItemsTable createAlias(String alias) {
    return $ListItemsTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<CardFinish, String, String> $converterfinish =
      const EnumNameConverter<CardFinish>(CardFinish.values);
  static JsonTypeConverter2<CardCondition, String, String> $convertercondition =
      const EnumNameConverter<CardCondition>(CardCondition.values);
}

class ListItem extends DataClass implements Insertable<ListItem> {
  final String scryfallUuid;
  final String oracleUuid;
  final String setCode;
  final String collectorNumber;

  /// true se la carta non è più presente nel catalogo dopo un aggiornamento.
  final bool isOrphan;
  final int id;
  final int listId;
  final int quantity;
  final CardFinish finish;
  final CardCondition condition;
  final String language;
  final DateTime addedAt;
  final DateTime updatedAt;
  const ListItem({
    required this.scryfallUuid,
    required this.oracleUuid,
    required this.setCode,
    required this.collectorNumber,
    required this.isOrphan,
    required this.id,
    required this.listId,
    required this.quantity,
    required this.finish,
    required this.condition,
    required this.language,
    required this.addedAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['scryfall_uuid'] = Variable<String>(scryfallUuid);
    map['oracle_uuid'] = Variable<String>(oracleUuid);
    map['set_code'] = Variable<String>(setCode);
    map['collector_number'] = Variable<String>(collectorNumber);
    map['is_orphan'] = Variable<bool>(isOrphan);
    map['id'] = Variable<int>(id);
    map['list_id'] = Variable<int>(listId);
    map['quantity'] = Variable<int>(quantity);
    {
      map['finish'] = Variable<String>(
        $ListItemsTable.$converterfinish.toSql(finish),
      );
    }
    {
      map['condition'] = Variable<String>(
        $ListItemsTable.$convertercondition.toSql(condition),
      );
    }
    map['language'] = Variable<String>(language);
    map['added_at'] = Variable<DateTime>(addedAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  ListItemsCompanion toCompanion(bool nullToAbsent) {
    return ListItemsCompanion(
      scryfallUuid: Value(scryfallUuid),
      oracleUuid: Value(oracleUuid),
      setCode: Value(setCode),
      collectorNumber: Value(collectorNumber),
      isOrphan: Value(isOrphan),
      id: Value(id),
      listId: Value(listId),
      quantity: Value(quantity),
      finish: Value(finish),
      condition: Value(condition),
      language: Value(language),
      addedAt: Value(addedAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory ListItem.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ListItem(
      scryfallUuid: serializer.fromJson<String>(json['scryfallUuid']),
      oracleUuid: serializer.fromJson<String>(json['oracleUuid']),
      setCode: serializer.fromJson<String>(json['setCode']),
      collectorNumber: serializer.fromJson<String>(json['collectorNumber']),
      isOrphan: serializer.fromJson<bool>(json['isOrphan']),
      id: serializer.fromJson<int>(json['id']),
      listId: serializer.fromJson<int>(json['listId']),
      quantity: serializer.fromJson<int>(json['quantity']),
      finish: $ListItemsTable.$converterfinish.fromJson(
        serializer.fromJson<String>(json['finish']),
      ),
      condition: $ListItemsTable.$convertercondition.fromJson(
        serializer.fromJson<String>(json['condition']),
      ),
      language: serializer.fromJson<String>(json['language']),
      addedAt: serializer.fromJson<DateTime>(json['addedAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'scryfallUuid': serializer.toJson<String>(scryfallUuid),
      'oracleUuid': serializer.toJson<String>(oracleUuid),
      'setCode': serializer.toJson<String>(setCode),
      'collectorNumber': serializer.toJson<String>(collectorNumber),
      'isOrphan': serializer.toJson<bool>(isOrphan),
      'id': serializer.toJson<int>(id),
      'listId': serializer.toJson<int>(listId),
      'quantity': serializer.toJson<int>(quantity),
      'finish': serializer.toJson<String>(
        $ListItemsTable.$converterfinish.toJson(finish),
      ),
      'condition': serializer.toJson<String>(
        $ListItemsTable.$convertercondition.toJson(condition),
      ),
      'language': serializer.toJson<String>(language),
      'addedAt': serializer.toJson<DateTime>(addedAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  ListItem copyWith({
    String? scryfallUuid,
    String? oracleUuid,
    String? setCode,
    String? collectorNumber,
    bool? isOrphan,
    int? id,
    int? listId,
    int? quantity,
    CardFinish? finish,
    CardCondition? condition,
    String? language,
    DateTime? addedAt,
    DateTime? updatedAt,
  }) => ListItem(
    scryfallUuid: scryfallUuid ?? this.scryfallUuid,
    oracleUuid: oracleUuid ?? this.oracleUuid,
    setCode: setCode ?? this.setCode,
    collectorNumber: collectorNumber ?? this.collectorNumber,
    isOrphan: isOrphan ?? this.isOrphan,
    id: id ?? this.id,
    listId: listId ?? this.listId,
    quantity: quantity ?? this.quantity,
    finish: finish ?? this.finish,
    condition: condition ?? this.condition,
    language: language ?? this.language,
    addedAt: addedAt ?? this.addedAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  ListItem copyWithCompanion(ListItemsCompanion data) {
    return ListItem(
      scryfallUuid: data.scryfallUuid.present
          ? data.scryfallUuid.value
          : this.scryfallUuid,
      oracleUuid: data.oracleUuid.present
          ? data.oracleUuid.value
          : this.oracleUuid,
      setCode: data.setCode.present ? data.setCode.value : this.setCode,
      collectorNumber: data.collectorNumber.present
          ? data.collectorNumber.value
          : this.collectorNumber,
      isOrphan: data.isOrphan.present ? data.isOrphan.value : this.isOrphan,
      id: data.id.present ? data.id.value : this.id,
      listId: data.listId.present ? data.listId.value : this.listId,
      quantity: data.quantity.present ? data.quantity.value : this.quantity,
      finish: data.finish.present ? data.finish.value : this.finish,
      condition: data.condition.present ? data.condition.value : this.condition,
      language: data.language.present ? data.language.value : this.language,
      addedAt: data.addedAt.present ? data.addedAt.value : this.addedAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ListItem(')
          ..write('scryfallUuid: $scryfallUuid, ')
          ..write('oracleUuid: $oracleUuid, ')
          ..write('setCode: $setCode, ')
          ..write('collectorNumber: $collectorNumber, ')
          ..write('isOrphan: $isOrphan, ')
          ..write('id: $id, ')
          ..write('listId: $listId, ')
          ..write('quantity: $quantity, ')
          ..write('finish: $finish, ')
          ..write('condition: $condition, ')
          ..write('language: $language, ')
          ..write('addedAt: $addedAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    scryfallUuid,
    oracleUuid,
    setCode,
    collectorNumber,
    isOrphan,
    id,
    listId,
    quantity,
    finish,
    condition,
    language,
    addedAt,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ListItem &&
          other.scryfallUuid == this.scryfallUuid &&
          other.oracleUuid == this.oracleUuid &&
          other.setCode == this.setCode &&
          other.collectorNumber == this.collectorNumber &&
          other.isOrphan == this.isOrphan &&
          other.id == this.id &&
          other.listId == this.listId &&
          other.quantity == this.quantity &&
          other.finish == this.finish &&
          other.condition == this.condition &&
          other.language == this.language &&
          other.addedAt == this.addedAt &&
          other.updatedAt == this.updatedAt);
}

class ListItemsCompanion extends UpdateCompanion<ListItem> {
  final Value<String> scryfallUuid;
  final Value<String> oracleUuid;
  final Value<String> setCode;
  final Value<String> collectorNumber;
  final Value<bool> isOrphan;
  final Value<int> id;
  final Value<int> listId;
  final Value<int> quantity;
  final Value<CardFinish> finish;
  final Value<CardCondition> condition;
  final Value<String> language;
  final Value<DateTime> addedAt;
  final Value<DateTime> updatedAt;
  const ListItemsCompanion({
    this.scryfallUuid = const Value.absent(),
    this.oracleUuid = const Value.absent(),
    this.setCode = const Value.absent(),
    this.collectorNumber = const Value.absent(),
    this.isOrphan = const Value.absent(),
    this.id = const Value.absent(),
    this.listId = const Value.absent(),
    this.quantity = const Value.absent(),
    this.finish = const Value.absent(),
    this.condition = const Value.absent(),
    this.language = const Value.absent(),
    this.addedAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
  });
  ListItemsCompanion.insert({
    required String scryfallUuid,
    required String oracleUuid,
    required String setCode,
    required String collectorNumber,
    this.isOrphan = const Value.absent(),
    this.id = const Value.absent(),
    required int listId,
    this.quantity = const Value.absent(),
    this.finish = const Value.absent(),
    this.condition = const Value.absent(),
    this.language = const Value.absent(),
    this.addedAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
  }) : scryfallUuid = Value(scryfallUuid),
       oracleUuid = Value(oracleUuid),
       setCode = Value(setCode),
       collectorNumber = Value(collectorNumber),
       listId = Value(listId);
  static Insertable<ListItem> custom({
    Expression<String>? scryfallUuid,
    Expression<String>? oracleUuid,
    Expression<String>? setCode,
    Expression<String>? collectorNumber,
    Expression<bool>? isOrphan,
    Expression<int>? id,
    Expression<int>? listId,
    Expression<int>? quantity,
    Expression<String>? finish,
    Expression<String>? condition,
    Expression<String>? language,
    Expression<DateTime>? addedAt,
    Expression<DateTime>? updatedAt,
  }) {
    return RawValuesInsertable({
      if (scryfallUuid != null) 'scryfall_uuid': scryfallUuid,
      if (oracleUuid != null) 'oracle_uuid': oracleUuid,
      if (setCode != null) 'set_code': setCode,
      if (collectorNumber != null) 'collector_number': collectorNumber,
      if (isOrphan != null) 'is_orphan': isOrphan,
      if (id != null) 'id': id,
      if (listId != null) 'list_id': listId,
      if (quantity != null) 'quantity': quantity,
      if (finish != null) 'finish': finish,
      if (condition != null) 'condition': condition,
      if (language != null) 'language': language,
      if (addedAt != null) 'added_at': addedAt,
      if (updatedAt != null) 'updated_at': updatedAt,
    });
  }

  ListItemsCompanion copyWith({
    Value<String>? scryfallUuid,
    Value<String>? oracleUuid,
    Value<String>? setCode,
    Value<String>? collectorNumber,
    Value<bool>? isOrphan,
    Value<int>? id,
    Value<int>? listId,
    Value<int>? quantity,
    Value<CardFinish>? finish,
    Value<CardCondition>? condition,
    Value<String>? language,
    Value<DateTime>? addedAt,
    Value<DateTime>? updatedAt,
  }) {
    return ListItemsCompanion(
      scryfallUuid: scryfallUuid ?? this.scryfallUuid,
      oracleUuid: oracleUuid ?? this.oracleUuid,
      setCode: setCode ?? this.setCode,
      collectorNumber: collectorNumber ?? this.collectorNumber,
      isOrphan: isOrphan ?? this.isOrphan,
      id: id ?? this.id,
      listId: listId ?? this.listId,
      quantity: quantity ?? this.quantity,
      finish: finish ?? this.finish,
      condition: condition ?? this.condition,
      language: language ?? this.language,
      addedAt: addedAt ?? this.addedAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (scryfallUuid.present) {
      map['scryfall_uuid'] = Variable<String>(scryfallUuid.value);
    }
    if (oracleUuid.present) {
      map['oracle_uuid'] = Variable<String>(oracleUuid.value);
    }
    if (setCode.present) {
      map['set_code'] = Variable<String>(setCode.value);
    }
    if (collectorNumber.present) {
      map['collector_number'] = Variable<String>(collectorNumber.value);
    }
    if (isOrphan.present) {
      map['is_orphan'] = Variable<bool>(isOrphan.value);
    }
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (listId.present) {
      map['list_id'] = Variable<int>(listId.value);
    }
    if (quantity.present) {
      map['quantity'] = Variable<int>(quantity.value);
    }
    if (finish.present) {
      map['finish'] = Variable<String>(
        $ListItemsTable.$converterfinish.toSql(finish.value),
      );
    }
    if (condition.present) {
      map['condition'] = Variable<String>(
        $ListItemsTable.$convertercondition.toSql(condition.value),
      );
    }
    if (language.present) {
      map['language'] = Variable<String>(language.value);
    }
    if (addedAt.present) {
      map['added_at'] = Variable<DateTime>(addedAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ListItemsCompanion(')
          ..write('scryfallUuid: $scryfallUuid, ')
          ..write('oracleUuid: $oracleUuid, ')
          ..write('setCode: $setCode, ')
          ..write('collectorNumber: $collectorNumber, ')
          ..write('isOrphan: $isOrphan, ')
          ..write('id: $id, ')
          ..write('listId: $listId, ')
          ..write('quantity: $quantity, ')
          ..write('finish: $finish, ')
          ..write('condition: $condition, ')
          ..write('language: $language, ')
          ..write('addedAt: $addedAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }
}

class $DeckFoldersTable extends DeckFolders
    with TableInfo<$DeckFoldersTable, DeckFolder> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DeckFoldersTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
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
  static const VerificationMeta _parentIdMeta = const VerificationMeta(
    'parentId',
  );
  @override
  late final GeneratedColumn<int> parentId = GeneratedColumn<int>(
    'parent_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES deck_folders (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [id, name, parentId, createdAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'deck_folders';
  @override
  VerificationContext validateIntegrity(
    Insertable<DeckFolder> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('parent_id')) {
      context.handle(
        _parentIdMeta,
        parentId.isAcceptableOrUnknown(data['parent_id']!, _parentIdMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  DeckFolder map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DeckFolder(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      parentId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}parent_id'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $DeckFoldersTable createAlias(String alias) {
    return $DeckFoldersTable(attachedDatabase, alias);
  }
}

class DeckFolder extends DataClass implements Insertable<DeckFolder> {
  final int id;
  final String name;

  /// Cartella che la contiene (null = radice).
  final int? parentId;
  final DateTime createdAt;
  const DeckFolder({
    required this.id,
    required this.name,
    this.parentId,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['name'] = Variable<String>(name);
    if (!nullToAbsent || parentId != null) {
      map['parent_id'] = Variable<int>(parentId);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  DeckFoldersCompanion toCompanion(bool nullToAbsent) {
    return DeckFoldersCompanion(
      id: Value(id),
      name: Value(name),
      parentId: parentId == null && nullToAbsent
          ? const Value.absent()
          : Value(parentId),
      createdAt: Value(createdAt),
    );
  }

  factory DeckFolder.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DeckFolder(
      id: serializer.fromJson<int>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      parentId: serializer.fromJson<int?>(json['parentId']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'name': serializer.toJson<String>(name),
      'parentId': serializer.toJson<int?>(parentId),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  DeckFolder copyWith({
    int? id,
    String? name,
    Value<int?> parentId = const Value.absent(),
    DateTime? createdAt,
  }) => DeckFolder(
    id: id ?? this.id,
    name: name ?? this.name,
    parentId: parentId.present ? parentId.value : this.parentId,
    createdAt: createdAt ?? this.createdAt,
  );
  DeckFolder copyWithCompanion(DeckFoldersCompanion data) {
    return DeckFolder(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      parentId: data.parentId.present ? data.parentId.value : this.parentId,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DeckFolder(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('parentId: $parentId, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, name, parentId, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DeckFolder &&
          other.id == this.id &&
          other.name == this.name &&
          other.parentId == this.parentId &&
          other.createdAt == this.createdAt);
}

class DeckFoldersCompanion extends UpdateCompanion<DeckFolder> {
  final Value<int> id;
  final Value<String> name;
  final Value<int?> parentId;
  final Value<DateTime> createdAt;
  const DeckFoldersCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.parentId = const Value.absent(),
    this.createdAt = const Value.absent(),
  });
  DeckFoldersCompanion.insert({
    this.id = const Value.absent(),
    required String name,
    this.parentId = const Value.absent(),
    this.createdAt = const Value.absent(),
  }) : name = Value(name);
  static Insertable<DeckFolder> custom({
    Expression<int>? id,
    Expression<String>? name,
    Expression<int>? parentId,
    Expression<DateTime>? createdAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (parentId != null) 'parent_id': parentId,
      if (createdAt != null) 'created_at': createdAt,
    });
  }

  DeckFoldersCompanion copyWith({
    Value<int>? id,
    Value<String>? name,
    Value<int?>? parentId,
    Value<DateTime>? createdAt,
  }) {
    return DeckFoldersCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      parentId: parentId ?? this.parentId,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (parentId.present) {
      map['parent_id'] = Variable<int>(parentId.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DeckFoldersCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('parentId: $parentId, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }
}

class $DecksTable extends Decks with TableInfo<$DecksTable, Deck> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DecksTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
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
  static const VerificationMeta _formatMeta = const VerificationMeta('format');
  @override
  late final GeneratedColumn<String> format = GeneratedColumn<String>(
    'format',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _folderIdMeta = const VerificationMeta(
    'folderId',
  );
  @override
  late final GeneratedColumn<int> folderId = GeneratedColumn<int>(
    'folder_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES deck_folders (id) ON DELETE SET NULL',
    ),
  );
  static const VerificationMeta _descriptionMeta = const VerificationMeta(
    'description',
  );
  @override
  late final GeneratedColumn<String> description = GeneratedColumn<String>(
    'description',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _coverScryfallUuidMeta = const VerificationMeta(
    'coverScryfallUuid',
  );
  @override
  late final GeneratedColumn<String> coverScryfallUuid =
      GeneratedColumn<String>(
        'cover_scryfall_uuid',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _sortOrderMeta = const VerificationMeta(
    'sortOrder',
  );
  @override
  late final GeneratedColumn<int> sortOrder = GeneratedColumn<int>(
    'sort_order',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    format,
    folderId,
    description,
    coverScryfallUuid,
    sortOrder,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'decks';
  @override
  VerificationContext validateIntegrity(
    Insertable<Deck> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('format')) {
      context.handle(
        _formatMeta,
        format.isAcceptableOrUnknown(data['format']!, _formatMeta),
      );
    } else if (isInserting) {
      context.missing(_formatMeta);
    }
    if (data.containsKey('folder_id')) {
      context.handle(
        _folderIdMeta,
        folderId.isAcceptableOrUnknown(data['folder_id']!, _folderIdMeta),
      );
    }
    if (data.containsKey('description')) {
      context.handle(
        _descriptionMeta,
        description.isAcceptableOrUnknown(
          data['description']!,
          _descriptionMeta,
        ),
      );
    }
    if (data.containsKey('cover_scryfall_uuid')) {
      context.handle(
        _coverScryfallUuidMeta,
        coverScryfallUuid.isAcceptableOrUnknown(
          data['cover_scryfall_uuid']!,
          _coverScryfallUuidMeta,
        ),
      );
    }
    if (data.containsKey('sort_order')) {
      context.handle(
        _sortOrderMeta,
        sortOrder.isAcceptableOrUnknown(data['sort_order']!, _sortOrderMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Deck map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Deck(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      format: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}format'],
      )!,
      folderId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}folder_id'],
      ),
      description: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}description'],
      ),
      coverScryfallUuid: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}cover_scryfall_uuid'],
      ),
      sortOrder: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sort_order'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $DecksTable createAlias(String alias) {
    return $DecksTable(attachedDatabase, alias);
  }
}

class Deck extends DataClass implements Insertable<Deck> {
  final int id;
  final String name;
  final String format;

  /// Cartella del mazzo (null = radice).
  final int? folderId;
  final String? description;
  final String? coverScryfallUuid;
  final int sortOrder;
  final DateTime createdAt;
  final DateTime updatedAt;
  const Deck({
    required this.id,
    required this.name,
    required this.format,
    this.folderId,
    this.description,
    this.coverScryfallUuid,
    required this.sortOrder,
    required this.createdAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['name'] = Variable<String>(name);
    map['format'] = Variable<String>(format);
    if (!nullToAbsent || folderId != null) {
      map['folder_id'] = Variable<int>(folderId);
    }
    if (!nullToAbsent || description != null) {
      map['description'] = Variable<String>(description);
    }
    if (!nullToAbsent || coverScryfallUuid != null) {
      map['cover_scryfall_uuid'] = Variable<String>(coverScryfallUuid);
    }
    map['sort_order'] = Variable<int>(sortOrder);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  DecksCompanion toCompanion(bool nullToAbsent) {
    return DecksCompanion(
      id: Value(id),
      name: Value(name),
      format: Value(format),
      folderId: folderId == null && nullToAbsent
          ? const Value.absent()
          : Value(folderId),
      description: description == null && nullToAbsent
          ? const Value.absent()
          : Value(description),
      coverScryfallUuid: coverScryfallUuid == null && nullToAbsent
          ? const Value.absent()
          : Value(coverScryfallUuid),
      sortOrder: Value(sortOrder),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory Deck.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Deck(
      id: serializer.fromJson<int>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      format: serializer.fromJson<String>(json['format']),
      folderId: serializer.fromJson<int?>(json['folderId']),
      description: serializer.fromJson<String?>(json['description']),
      coverScryfallUuid: serializer.fromJson<String?>(
        json['coverScryfallUuid'],
      ),
      sortOrder: serializer.fromJson<int>(json['sortOrder']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'name': serializer.toJson<String>(name),
      'format': serializer.toJson<String>(format),
      'folderId': serializer.toJson<int?>(folderId),
      'description': serializer.toJson<String?>(description),
      'coverScryfallUuid': serializer.toJson<String?>(coverScryfallUuid),
      'sortOrder': serializer.toJson<int>(sortOrder),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  Deck copyWith({
    int? id,
    String? name,
    String? format,
    Value<int?> folderId = const Value.absent(),
    Value<String?> description = const Value.absent(),
    Value<String?> coverScryfallUuid = const Value.absent(),
    int? sortOrder,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) => Deck(
    id: id ?? this.id,
    name: name ?? this.name,
    format: format ?? this.format,
    folderId: folderId.present ? folderId.value : this.folderId,
    description: description.present ? description.value : this.description,
    coverScryfallUuid: coverScryfallUuid.present
        ? coverScryfallUuid.value
        : this.coverScryfallUuid,
    sortOrder: sortOrder ?? this.sortOrder,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  Deck copyWithCompanion(DecksCompanion data) {
    return Deck(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      format: data.format.present ? data.format.value : this.format,
      folderId: data.folderId.present ? data.folderId.value : this.folderId,
      description: data.description.present
          ? data.description.value
          : this.description,
      coverScryfallUuid: data.coverScryfallUuid.present
          ? data.coverScryfallUuid.value
          : this.coverScryfallUuid,
      sortOrder: data.sortOrder.present ? data.sortOrder.value : this.sortOrder,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Deck(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('format: $format, ')
          ..write('folderId: $folderId, ')
          ..write('description: $description, ')
          ..write('coverScryfallUuid: $coverScryfallUuid, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    name,
    format,
    folderId,
    description,
    coverScryfallUuid,
    sortOrder,
    createdAt,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Deck &&
          other.id == this.id &&
          other.name == this.name &&
          other.format == this.format &&
          other.folderId == this.folderId &&
          other.description == this.description &&
          other.coverScryfallUuid == this.coverScryfallUuid &&
          other.sortOrder == this.sortOrder &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class DecksCompanion extends UpdateCompanion<Deck> {
  final Value<int> id;
  final Value<String> name;
  final Value<String> format;
  final Value<int?> folderId;
  final Value<String?> description;
  final Value<String?> coverScryfallUuid;
  final Value<int> sortOrder;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  const DecksCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.format = const Value.absent(),
    this.folderId = const Value.absent(),
    this.description = const Value.absent(),
    this.coverScryfallUuid = const Value.absent(),
    this.sortOrder = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
  });
  DecksCompanion.insert({
    this.id = const Value.absent(),
    required String name,
    required String format,
    this.folderId = const Value.absent(),
    this.description = const Value.absent(),
    this.coverScryfallUuid = const Value.absent(),
    this.sortOrder = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
  }) : name = Value(name),
       format = Value(format);
  static Insertable<Deck> custom({
    Expression<int>? id,
    Expression<String>? name,
    Expression<String>? format,
    Expression<int>? folderId,
    Expression<String>? description,
    Expression<String>? coverScryfallUuid,
    Expression<int>? sortOrder,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (format != null) 'format': format,
      if (folderId != null) 'folder_id': folderId,
      if (description != null) 'description': description,
      if (coverScryfallUuid != null) 'cover_scryfall_uuid': coverScryfallUuid,
      if (sortOrder != null) 'sort_order': sortOrder,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
    });
  }

  DecksCompanion copyWith({
    Value<int>? id,
    Value<String>? name,
    Value<String>? format,
    Value<int?>? folderId,
    Value<String?>? description,
    Value<String?>? coverScryfallUuid,
    Value<int>? sortOrder,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
  }) {
    return DecksCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      format: format ?? this.format,
      folderId: folderId ?? this.folderId,
      description: description ?? this.description,
      coverScryfallUuid: coverScryfallUuid ?? this.coverScryfallUuid,
      sortOrder: sortOrder ?? this.sortOrder,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (format.present) {
      map['format'] = Variable<String>(format.value);
    }
    if (folderId.present) {
      map['folder_id'] = Variable<int>(folderId.value);
    }
    if (description.present) {
      map['description'] = Variable<String>(description.value);
    }
    if (coverScryfallUuid.present) {
      map['cover_scryfall_uuid'] = Variable<String>(coverScryfallUuid.value);
    }
    if (sortOrder.present) {
      map['sort_order'] = Variable<int>(sortOrder.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DecksCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('format: $format, ')
          ..write('folderId: $folderId, ')
          ..write('description: $description, ')
          ..write('coverScryfallUuid: $coverScryfallUuid, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }
}

class $DeckCardsTable extends DeckCards
    with TableInfo<$DeckCardsTable, DeckCard> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DeckCardsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _scryfallUuidMeta = const VerificationMeta(
    'scryfallUuid',
  );
  @override
  late final GeneratedColumn<String> scryfallUuid = GeneratedColumn<String>(
    'scryfall_uuid',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _oracleUuidMeta = const VerificationMeta(
    'oracleUuid',
  );
  @override
  late final GeneratedColumn<String> oracleUuid = GeneratedColumn<String>(
    'oracle_uuid',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _setCodeMeta = const VerificationMeta(
    'setCode',
  );
  @override
  late final GeneratedColumn<String> setCode = GeneratedColumn<String>(
    'set_code',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _collectorNumberMeta = const VerificationMeta(
    'collectorNumber',
  );
  @override
  late final GeneratedColumn<String> collectorNumber = GeneratedColumn<String>(
    'collector_number',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _isOrphanMeta = const VerificationMeta(
    'isOrphan',
  );
  @override
  late final GeneratedColumn<bool> isOrphan = GeneratedColumn<bool>(
    'is_orphan',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_orphan" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _deckIdMeta = const VerificationMeta('deckId');
  @override
  late final GeneratedColumn<int> deckId = GeneratedColumn<int>(
    'deck_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES decks (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _quantityMeta = const VerificationMeta(
    'quantity',
  );
  @override
  late final GeneratedColumn<int> quantity = GeneratedColumn<int>(
    'quantity',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  @override
  late final GeneratedColumnWithTypeConverter<CardFinish, String> finish =
      GeneratedColumn<String>(
        'finish',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: Constant(CardFinish.nonfoil.name),
      ).withConverter<CardFinish>($DeckCardsTable.$converterfinish);
  @override
  late final GeneratedColumnWithTypeConverter<DeckBoard, String> board =
      GeneratedColumn<String>(
        'board',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: Constant(DeckBoard.main.name),
      ).withConverter<DeckBoard>($DeckCardsTable.$converterboard);
  @override
  late final GeneratedColumnWithTypeConverter<List<String>, String> tags =
      GeneratedColumn<String>(
        'tags',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: const Constant('[]'),
      ).withConverter<List<String>>($DeckCardsTable.$convertertags);
  @override
  List<GeneratedColumn> get $columns => [
    scryfallUuid,
    oracleUuid,
    setCode,
    collectorNumber,
    isOrphan,
    id,
    deckId,
    quantity,
    finish,
    board,
    tags,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'deck_cards';
  @override
  VerificationContext validateIntegrity(
    Insertable<DeckCard> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('scryfall_uuid')) {
      context.handle(
        _scryfallUuidMeta,
        scryfallUuid.isAcceptableOrUnknown(
          data['scryfall_uuid']!,
          _scryfallUuidMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_scryfallUuidMeta);
    }
    if (data.containsKey('oracle_uuid')) {
      context.handle(
        _oracleUuidMeta,
        oracleUuid.isAcceptableOrUnknown(data['oracle_uuid']!, _oracleUuidMeta),
      );
    } else if (isInserting) {
      context.missing(_oracleUuidMeta);
    }
    if (data.containsKey('set_code')) {
      context.handle(
        _setCodeMeta,
        setCode.isAcceptableOrUnknown(data['set_code']!, _setCodeMeta),
      );
    } else if (isInserting) {
      context.missing(_setCodeMeta);
    }
    if (data.containsKey('collector_number')) {
      context.handle(
        _collectorNumberMeta,
        collectorNumber.isAcceptableOrUnknown(
          data['collector_number']!,
          _collectorNumberMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_collectorNumberMeta);
    }
    if (data.containsKey('is_orphan')) {
      context.handle(
        _isOrphanMeta,
        isOrphan.isAcceptableOrUnknown(data['is_orphan']!, _isOrphanMeta),
      );
    }
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('deck_id')) {
      context.handle(
        _deckIdMeta,
        deckId.isAcceptableOrUnknown(data['deck_id']!, _deckIdMeta),
      );
    } else if (isInserting) {
      context.missing(_deckIdMeta);
    }
    if (data.containsKey('quantity')) {
      context.handle(
        _quantityMeta,
        quantity.isAcceptableOrUnknown(data['quantity']!, _quantityMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {deckId, scryfallUuid, board, finish},
  ];
  @override
  DeckCard map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DeckCard(
      scryfallUuid: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}scryfall_uuid'],
      )!,
      oracleUuid: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}oracle_uuid'],
      )!,
      setCode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}set_code'],
      )!,
      collectorNumber: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}collector_number'],
      )!,
      isOrphan: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_orphan'],
      )!,
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      deckId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}deck_id'],
      )!,
      quantity: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}quantity'],
      )!,
      finish: $DeckCardsTable.$converterfinish.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}finish'],
        )!,
      ),
      board: $DeckCardsTable.$converterboard.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}board'],
        )!,
      ),
      tags: $DeckCardsTable.$convertertags.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}tags'],
        )!,
      ),
    );
  }

  @override
  $DeckCardsTable createAlias(String alias) {
    return $DeckCardsTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<CardFinish, String, String> $converterfinish =
      const EnumNameConverter<CardFinish>(CardFinish.values);
  static JsonTypeConverter2<DeckBoard, String, String> $converterboard =
      const EnumNameConverter<DeckBoard>(DeckBoard.values);
  static TypeConverter<List<String>, String> $convertertags =
      const TagListConverter();
}

class DeckCard extends DataClass implements Insertable<DeckCard> {
  final String scryfallUuid;
  final String oracleUuid;
  final String setCode;
  final String collectorNumber;

  /// true se la carta non è più presente nel catalogo dopo un aggiornamento.
  final bool isOrphan;
  final int id;
  final int deckId;
  final int quantity;
  final CardFinish finish;
  final DeckBoard board;

  /// Tag della carta nel mazzo (es. Ramp, Draw), salvati come array JSON.
  final List<String> tags;
  const DeckCard({
    required this.scryfallUuid,
    required this.oracleUuid,
    required this.setCode,
    required this.collectorNumber,
    required this.isOrphan,
    required this.id,
    required this.deckId,
    required this.quantity,
    required this.finish,
    required this.board,
    required this.tags,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['scryfall_uuid'] = Variable<String>(scryfallUuid);
    map['oracle_uuid'] = Variable<String>(oracleUuid);
    map['set_code'] = Variable<String>(setCode);
    map['collector_number'] = Variable<String>(collectorNumber);
    map['is_orphan'] = Variable<bool>(isOrphan);
    map['id'] = Variable<int>(id);
    map['deck_id'] = Variable<int>(deckId);
    map['quantity'] = Variable<int>(quantity);
    {
      map['finish'] = Variable<String>(
        $DeckCardsTable.$converterfinish.toSql(finish),
      );
    }
    {
      map['board'] = Variable<String>(
        $DeckCardsTable.$converterboard.toSql(board),
      );
    }
    {
      map['tags'] = Variable<String>(
        $DeckCardsTable.$convertertags.toSql(tags),
      );
    }
    return map;
  }

  DeckCardsCompanion toCompanion(bool nullToAbsent) {
    return DeckCardsCompanion(
      scryfallUuid: Value(scryfallUuid),
      oracleUuid: Value(oracleUuid),
      setCode: Value(setCode),
      collectorNumber: Value(collectorNumber),
      isOrphan: Value(isOrphan),
      id: Value(id),
      deckId: Value(deckId),
      quantity: Value(quantity),
      finish: Value(finish),
      board: Value(board),
      tags: Value(tags),
    );
  }

  factory DeckCard.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DeckCard(
      scryfallUuid: serializer.fromJson<String>(json['scryfallUuid']),
      oracleUuid: serializer.fromJson<String>(json['oracleUuid']),
      setCode: serializer.fromJson<String>(json['setCode']),
      collectorNumber: serializer.fromJson<String>(json['collectorNumber']),
      isOrphan: serializer.fromJson<bool>(json['isOrphan']),
      id: serializer.fromJson<int>(json['id']),
      deckId: serializer.fromJson<int>(json['deckId']),
      quantity: serializer.fromJson<int>(json['quantity']),
      finish: $DeckCardsTable.$converterfinish.fromJson(
        serializer.fromJson<String>(json['finish']),
      ),
      board: $DeckCardsTable.$converterboard.fromJson(
        serializer.fromJson<String>(json['board']),
      ),
      tags: serializer.fromJson<List<String>>(json['tags']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'scryfallUuid': serializer.toJson<String>(scryfallUuid),
      'oracleUuid': serializer.toJson<String>(oracleUuid),
      'setCode': serializer.toJson<String>(setCode),
      'collectorNumber': serializer.toJson<String>(collectorNumber),
      'isOrphan': serializer.toJson<bool>(isOrphan),
      'id': serializer.toJson<int>(id),
      'deckId': serializer.toJson<int>(deckId),
      'quantity': serializer.toJson<int>(quantity),
      'finish': serializer.toJson<String>(
        $DeckCardsTable.$converterfinish.toJson(finish),
      ),
      'board': serializer.toJson<String>(
        $DeckCardsTable.$converterboard.toJson(board),
      ),
      'tags': serializer.toJson<List<String>>(tags),
    };
  }

  DeckCard copyWith({
    String? scryfallUuid,
    String? oracleUuid,
    String? setCode,
    String? collectorNumber,
    bool? isOrphan,
    int? id,
    int? deckId,
    int? quantity,
    CardFinish? finish,
    DeckBoard? board,
    List<String>? tags,
  }) => DeckCard(
    scryfallUuid: scryfallUuid ?? this.scryfallUuid,
    oracleUuid: oracleUuid ?? this.oracleUuid,
    setCode: setCode ?? this.setCode,
    collectorNumber: collectorNumber ?? this.collectorNumber,
    isOrphan: isOrphan ?? this.isOrphan,
    id: id ?? this.id,
    deckId: deckId ?? this.deckId,
    quantity: quantity ?? this.quantity,
    finish: finish ?? this.finish,
    board: board ?? this.board,
    tags: tags ?? this.tags,
  );
  DeckCard copyWithCompanion(DeckCardsCompanion data) {
    return DeckCard(
      scryfallUuid: data.scryfallUuid.present
          ? data.scryfallUuid.value
          : this.scryfallUuid,
      oracleUuid: data.oracleUuid.present
          ? data.oracleUuid.value
          : this.oracleUuid,
      setCode: data.setCode.present ? data.setCode.value : this.setCode,
      collectorNumber: data.collectorNumber.present
          ? data.collectorNumber.value
          : this.collectorNumber,
      isOrphan: data.isOrphan.present ? data.isOrphan.value : this.isOrphan,
      id: data.id.present ? data.id.value : this.id,
      deckId: data.deckId.present ? data.deckId.value : this.deckId,
      quantity: data.quantity.present ? data.quantity.value : this.quantity,
      finish: data.finish.present ? data.finish.value : this.finish,
      board: data.board.present ? data.board.value : this.board,
      tags: data.tags.present ? data.tags.value : this.tags,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DeckCard(')
          ..write('scryfallUuid: $scryfallUuid, ')
          ..write('oracleUuid: $oracleUuid, ')
          ..write('setCode: $setCode, ')
          ..write('collectorNumber: $collectorNumber, ')
          ..write('isOrphan: $isOrphan, ')
          ..write('id: $id, ')
          ..write('deckId: $deckId, ')
          ..write('quantity: $quantity, ')
          ..write('finish: $finish, ')
          ..write('board: $board, ')
          ..write('tags: $tags')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    scryfallUuid,
    oracleUuid,
    setCode,
    collectorNumber,
    isOrphan,
    id,
    deckId,
    quantity,
    finish,
    board,
    tags,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DeckCard &&
          other.scryfallUuid == this.scryfallUuid &&
          other.oracleUuid == this.oracleUuid &&
          other.setCode == this.setCode &&
          other.collectorNumber == this.collectorNumber &&
          other.isOrphan == this.isOrphan &&
          other.id == this.id &&
          other.deckId == this.deckId &&
          other.quantity == this.quantity &&
          other.finish == this.finish &&
          other.board == this.board &&
          other.tags == this.tags);
}

class DeckCardsCompanion extends UpdateCompanion<DeckCard> {
  final Value<String> scryfallUuid;
  final Value<String> oracleUuid;
  final Value<String> setCode;
  final Value<String> collectorNumber;
  final Value<bool> isOrphan;
  final Value<int> id;
  final Value<int> deckId;
  final Value<int> quantity;
  final Value<CardFinish> finish;
  final Value<DeckBoard> board;
  final Value<List<String>> tags;
  const DeckCardsCompanion({
    this.scryfallUuid = const Value.absent(),
    this.oracleUuid = const Value.absent(),
    this.setCode = const Value.absent(),
    this.collectorNumber = const Value.absent(),
    this.isOrphan = const Value.absent(),
    this.id = const Value.absent(),
    this.deckId = const Value.absent(),
    this.quantity = const Value.absent(),
    this.finish = const Value.absent(),
    this.board = const Value.absent(),
    this.tags = const Value.absent(),
  });
  DeckCardsCompanion.insert({
    required String scryfallUuid,
    required String oracleUuid,
    required String setCode,
    required String collectorNumber,
    this.isOrphan = const Value.absent(),
    this.id = const Value.absent(),
    required int deckId,
    this.quantity = const Value.absent(),
    this.finish = const Value.absent(),
    this.board = const Value.absent(),
    this.tags = const Value.absent(),
  }) : scryfallUuid = Value(scryfallUuid),
       oracleUuid = Value(oracleUuid),
       setCode = Value(setCode),
       collectorNumber = Value(collectorNumber),
       deckId = Value(deckId);
  static Insertable<DeckCard> custom({
    Expression<String>? scryfallUuid,
    Expression<String>? oracleUuid,
    Expression<String>? setCode,
    Expression<String>? collectorNumber,
    Expression<bool>? isOrphan,
    Expression<int>? id,
    Expression<int>? deckId,
    Expression<int>? quantity,
    Expression<String>? finish,
    Expression<String>? board,
    Expression<String>? tags,
  }) {
    return RawValuesInsertable({
      if (scryfallUuid != null) 'scryfall_uuid': scryfallUuid,
      if (oracleUuid != null) 'oracle_uuid': oracleUuid,
      if (setCode != null) 'set_code': setCode,
      if (collectorNumber != null) 'collector_number': collectorNumber,
      if (isOrphan != null) 'is_orphan': isOrphan,
      if (id != null) 'id': id,
      if (deckId != null) 'deck_id': deckId,
      if (quantity != null) 'quantity': quantity,
      if (finish != null) 'finish': finish,
      if (board != null) 'board': board,
      if (tags != null) 'tags': tags,
    });
  }

  DeckCardsCompanion copyWith({
    Value<String>? scryfallUuid,
    Value<String>? oracleUuid,
    Value<String>? setCode,
    Value<String>? collectorNumber,
    Value<bool>? isOrphan,
    Value<int>? id,
    Value<int>? deckId,
    Value<int>? quantity,
    Value<CardFinish>? finish,
    Value<DeckBoard>? board,
    Value<List<String>>? tags,
  }) {
    return DeckCardsCompanion(
      scryfallUuid: scryfallUuid ?? this.scryfallUuid,
      oracleUuid: oracleUuid ?? this.oracleUuid,
      setCode: setCode ?? this.setCode,
      collectorNumber: collectorNumber ?? this.collectorNumber,
      isOrphan: isOrphan ?? this.isOrphan,
      id: id ?? this.id,
      deckId: deckId ?? this.deckId,
      quantity: quantity ?? this.quantity,
      finish: finish ?? this.finish,
      board: board ?? this.board,
      tags: tags ?? this.tags,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (scryfallUuid.present) {
      map['scryfall_uuid'] = Variable<String>(scryfallUuid.value);
    }
    if (oracleUuid.present) {
      map['oracle_uuid'] = Variable<String>(oracleUuid.value);
    }
    if (setCode.present) {
      map['set_code'] = Variable<String>(setCode.value);
    }
    if (collectorNumber.present) {
      map['collector_number'] = Variable<String>(collectorNumber.value);
    }
    if (isOrphan.present) {
      map['is_orphan'] = Variable<bool>(isOrphan.value);
    }
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (deckId.present) {
      map['deck_id'] = Variable<int>(deckId.value);
    }
    if (quantity.present) {
      map['quantity'] = Variable<int>(quantity.value);
    }
    if (finish.present) {
      map['finish'] = Variable<String>(
        $DeckCardsTable.$converterfinish.toSql(finish.value),
      );
    }
    if (board.present) {
      map['board'] = Variable<String>(
        $DeckCardsTable.$converterboard.toSql(board.value),
      );
    }
    if (tags.present) {
      map['tags'] = Variable<String>(
        $DeckCardsTable.$convertertags.toSql(tags.value),
      );
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DeckCardsCompanion(')
          ..write('scryfallUuid: $scryfallUuid, ')
          ..write('oracleUuid: $oracleUuid, ')
          ..write('setCode: $setCode, ')
          ..write('collectorNumber: $collectorNumber, ')
          ..write('isOrphan: $isOrphan, ')
          ..write('id: $id, ')
          ..write('deckId: $deckId, ')
          ..write('quantity: $quantity, ')
          ..write('finish: $finish, ')
          ..write('board: $board, ')
          ..write('tags: $tags')
          ..write(')'))
        .toString();
  }
}

class $DeckTagsTable extends DeckTags with TableInfo<$DeckTagsTable, DeckTag> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DeckTagsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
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
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _sortOrderMeta = const VerificationMeta(
    'sortOrder',
  );
  @override
  late final GeneratedColumn<int> sortOrder = GeneratedColumn<int>(
    'sort_order',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  @override
  List<GeneratedColumn> get $columns => [id, name, sortOrder];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'deck_tags';
  @override
  VerificationContext validateIntegrity(
    Insertable<DeckTag> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('sort_order')) {
      context.handle(
        _sortOrderMeta,
        sortOrder.isAcceptableOrUnknown(data['sort_order']!, _sortOrderMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  DeckTag map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DeckTag(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      sortOrder: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sort_order'],
      )!,
    );
  }

  @override
  $DeckTagsTable createAlias(String alias) {
    return $DeckTagsTable(attachedDatabase, alias);
  }
}

class DeckTag extends DataClass implements Insertable<DeckTag> {
  final int id;
  final String name;
  final int sortOrder;
  const DeckTag({
    required this.id,
    required this.name,
    required this.sortOrder,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['name'] = Variable<String>(name);
    map['sort_order'] = Variable<int>(sortOrder);
    return map;
  }

  DeckTagsCompanion toCompanion(bool nullToAbsent) {
    return DeckTagsCompanion(
      id: Value(id),
      name: Value(name),
      sortOrder: Value(sortOrder),
    );
  }

  factory DeckTag.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DeckTag(
      id: serializer.fromJson<int>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      sortOrder: serializer.fromJson<int>(json['sortOrder']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'name': serializer.toJson<String>(name),
      'sortOrder': serializer.toJson<int>(sortOrder),
    };
  }

  DeckTag copyWith({int? id, String? name, int? sortOrder}) => DeckTag(
    id: id ?? this.id,
    name: name ?? this.name,
    sortOrder: sortOrder ?? this.sortOrder,
  );
  DeckTag copyWithCompanion(DeckTagsCompanion data) {
    return DeckTag(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      sortOrder: data.sortOrder.present ? data.sortOrder.value : this.sortOrder,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DeckTag(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('sortOrder: $sortOrder')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, name, sortOrder);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DeckTag &&
          other.id == this.id &&
          other.name == this.name &&
          other.sortOrder == this.sortOrder);
}

class DeckTagsCompanion extends UpdateCompanion<DeckTag> {
  final Value<int> id;
  final Value<String> name;
  final Value<int> sortOrder;
  const DeckTagsCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.sortOrder = const Value.absent(),
  });
  DeckTagsCompanion.insert({
    this.id = const Value.absent(),
    required String name,
    this.sortOrder = const Value.absent(),
  }) : name = Value(name);
  static Insertable<DeckTag> custom({
    Expression<int>? id,
    Expression<String>? name,
    Expression<int>? sortOrder,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (sortOrder != null) 'sort_order': sortOrder,
    });
  }

  DeckTagsCompanion copyWith({
    Value<int>? id,
    Value<String>? name,
    Value<int>? sortOrder,
  }) {
    return DeckTagsCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      sortOrder: sortOrder ?? this.sortOrder,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (sortOrder.present) {
      map['sort_order'] = Variable<int>(sortOrder.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DeckTagsCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('sortOrder: $sortOrder')
          ..write(')'))
        .toString();
  }
}

class $PlayersTable extends Players with TableInfo<$PlayersTable, Player> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PlayersTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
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
  static const VerificationMeta _photoFileMeta = const VerificationMeta(
    'photoFile',
  );
  @override
  late final GeneratedColumn<String> photoFile = GeneratedColumn<String>(
    'photo_file',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _colorIndexMeta = const VerificationMeta(
    'colorIndex',
  );
  @override
  late final GeneratedColumn<int> colorIndex = GeneratedColumn<int>(
    'color_index',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _ttsPitchMeta = const VerificationMeta(
    'ttsPitch',
  );
  @override
  late final GeneratedColumn<double> ttsPitch = GeneratedColumn<double>(
    'tts_pitch',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(1.0),
  );
  static const VerificationMeta _ttsRateMeta = const VerificationMeta(
    'ttsRate',
  );
  @override
  late final GeneratedColumn<double> ttsRate = GeneratedColumn<double>(
    'tts_rate',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0.5),
  );
  static const VerificationMeta _ttsVoiceMeta = const VerificationMeta(
    'ttsVoice',
  );
  @override
  late final GeneratedColumn<String> ttsVoice = GeneratedColumn<String>(
    'tts_voice',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    photoFile,
    colorIndex,
    ttsPitch,
    ttsRate,
    ttsVoice,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'players';
  @override
  VerificationContext validateIntegrity(
    Insertable<Player> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('photo_file')) {
      context.handle(
        _photoFileMeta,
        photoFile.isAcceptableOrUnknown(data['photo_file']!, _photoFileMeta),
      );
    }
    if (data.containsKey('color_index')) {
      context.handle(
        _colorIndexMeta,
        colorIndex.isAcceptableOrUnknown(data['color_index']!, _colorIndexMeta),
      );
    }
    if (data.containsKey('tts_pitch')) {
      context.handle(
        _ttsPitchMeta,
        ttsPitch.isAcceptableOrUnknown(data['tts_pitch']!, _ttsPitchMeta),
      );
    }
    if (data.containsKey('tts_rate')) {
      context.handle(
        _ttsRateMeta,
        ttsRate.isAcceptableOrUnknown(data['tts_rate']!, _ttsRateMeta),
      );
    }
    if (data.containsKey('tts_voice')) {
      context.handle(
        _ttsVoiceMeta,
        ttsVoice.isAcceptableOrUnknown(data['tts_voice']!, _ttsVoiceMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Player map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Player(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      photoFile: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}photo_file'],
      ),
      colorIndex: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}color_index'],
      )!,
      ttsPitch: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}tts_pitch'],
      )!,
      ttsRate: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}tts_rate'],
      )!,
      ttsVoice: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}tts_voice'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $PlayersTable createAlias(String alias) {
    return $PlayersTable(attachedDatabase, alias);
  }
}

class Player extends DataClass implements Insertable<Player> {
  final int id;
  final String name;

  /// Nome del file della foto nella cartella media dell'app.
  final String? photoFile;
  final int colorIndex;

  /// Voce della sintesi vocale: tono (0,5–2) e velocità (0,1–1, 0,5 normale).
  final double ttsPitch;
  final double ttsRate;

  /// Voce della sintesi vocale (nome della voce di sistema); null = voce predefinita.
  final String? ttsVoice;
  final DateTime createdAt;
  const Player({
    required this.id,
    required this.name,
    this.photoFile,
    required this.colorIndex,
    required this.ttsPitch,
    required this.ttsRate,
    this.ttsVoice,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['name'] = Variable<String>(name);
    if (!nullToAbsent || photoFile != null) {
      map['photo_file'] = Variable<String>(photoFile);
    }
    map['color_index'] = Variable<int>(colorIndex);
    map['tts_pitch'] = Variable<double>(ttsPitch);
    map['tts_rate'] = Variable<double>(ttsRate);
    if (!nullToAbsent || ttsVoice != null) {
      map['tts_voice'] = Variable<String>(ttsVoice);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  PlayersCompanion toCompanion(bool nullToAbsent) {
    return PlayersCompanion(
      id: Value(id),
      name: Value(name),
      photoFile: photoFile == null && nullToAbsent
          ? const Value.absent()
          : Value(photoFile),
      colorIndex: Value(colorIndex),
      ttsPitch: Value(ttsPitch),
      ttsRate: Value(ttsRate),
      ttsVoice: ttsVoice == null && nullToAbsent
          ? const Value.absent()
          : Value(ttsVoice),
      createdAt: Value(createdAt),
    );
  }

  factory Player.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Player(
      id: serializer.fromJson<int>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      photoFile: serializer.fromJson<String?>(json['photoFile']),
      colorIndex: serializer.fromJson<int>(json['colorIndex']),
      ttsPitch: serializer.fromJson<double>(json['ttsPitch']),
      ttsRate: serializer.fromJson<double>(json['ttsRate']),
      ttsVoice: serializer.fromJson<String?>(json['ttsVoice']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'name': serializer.toJson<String>(name),
      'photoFile': serializer.toJson<String?>(photoFile),
      'colorIndex': serializer.toJson<int>(colorIndex),
      'ttsPitch': serializer.toJson<double>(ttsPitch),
      'ttsRate': serializer.toJson<double>(ttsRate),
      'ttsVoice': serializer.toJson<String?>(ttsVoice),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  Player copyWith({
    int? id,
    String? name,
    Value<String?> photoFile = const Value.absent(),
    int? colorIndex,
    double? ttsPitch,
    double? ttsRate,
    Value<String?> ttsVoice = const Value.absent(),
    DateTime? createdAt,
  }) => Player(
    id: id ?? this.id,
    name: name ?? this.name,
    photoFile: photoFile.present ? photoFile.value : this.photoFile,
    colorIndex: colorIndex ?? this.colorIndex,
    ttsPitch: ttsPitch ?? this.ttsPitch,
    ttsRate: ttsRate ?? this.ttsRate,
    ttsVoice: ttsVoice.present ? ttsVoice.value : this.ttsVoice,
    createdAt: createdAt ?? this.createdAt,
  );
  Player copyWithCompanion(PlayersCompanion data) {
    return Player(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      photoFile: data.photoFile.present ? data.photoFile.value : this.photoFile,
      colorIndex: data.colorIndex.present
          ? data.colorIndex.value
          : this.colorIndex,
      ttsPitch: data.ttsPitch.present ? data.ttsPitch.value : this.ttsPitch,
      ttsRate: data.ttsRate.present ? data.ttsRate.value : this.ttsRate,
      ttsVoice: data.ttsVoice.present ? data.ttsVoice.value : this.ttsVoice,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Player(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('photoFile: $photoFile, ')
          ..write('colorIndex: $colorIndex, ')
          ..write('ttsPitch: $ttsPitch, ')
          ..write('ttsRate: $ttsRate, ')
          ..write('ttsVoice: $ttsVoice, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    name,
    photoFile,
    colorIndex,
    ttsPitch,
    ttsRate,
    ttsVoice,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Player &&
          other.id == this.id &&
          other.name == this.name &&
          other.photoFile == this.photoFile &&
          other.colorIndex == this.colorIndex &&
          other.ttsPitch == this.ttsPitch &&
          other.ttsRate == this.ttsRate &&
          other.ttsVoice == this.ttsVoice &&
          other.createdAt == this.createdAt);
}

class PlayersCompanion extends UpdateCompanion<Player> {
  final Value<int> id;
  final Value<String> name;
  final Value<String?> photoFile;
  final Value<int> colorIndex;
  final Value<double> ttsPitch;
  final Value<double> ttsRate;
  final Value<String?> ttsVoice;
  final Value<DateTime> createdAt;
  const PlayersCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.photoFile = const Value.absent(),
    this.colorIndex = const Value.absent(),
    this.ttsPitch = const Value.absent(),
    this.ttsRate = const Value.absent(),
    this.ttsVoice = const Value.absent(),
    this.createdAt = const Value.absent(),
  });
  PlayersCompanion.insert({
    this.id = const Value.absent(),
    required String name,
    this.photoFile = const Value.absent(),
    this.colorIndex = const Value.absent(),
    this.ttsPitch = const Value.absent(),
    this.ttsRate = const Value.absent(),
    this.ttsVoice = const Value.absent(),
    this.createdAt = const Value.absent(),
  }) : name = Value(name);
  static Insertable<Player> custom({
    Expression<int>? id,
    Expression<String>? name,
    Expression<String>? photoFile,
    Expression<int>? colorIndex,
    Expression<double>? ttsPitch,
    Expression<double>? ttsRate,
    Expression<String>? ttsVoice,
    Expression<DateTime>? createdAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (photoFile != null) 'photo_file': photoFile,
      if (colorIndex != null) 'color_index': colorIndex,
      if (ttsPitch != null) 'tts_pitch': ttsPitch,
      if (ttsRate != null) 'tts_rate': ttsRate,
      if (ttsVoice != null) 'tts_voice': ttsVoice,
      if (createdAt != null) 'created_at': createdAt,
    });
  }

  PlayersCompanion copyWith({
    Value<int>? id,
    Value<String>? name,
    Value<String?>? photoFile,
    Value<int>? colorIndex,
    Value<double>? ttsPitch,
    Value<double>? ttsRate,
    Value<String?>? ttsVoice,
    Value<DateTime>? createdAt,
  }) {
    return PlayersCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      photoFile: photoFile ?? this.photoFile,
      colorIndex: colorIndex ?? this.colorIndex,
      ttsPitch: ttsPitch ?? this.ttsPitch,
      ttsRate: ttsRate ?? this.ttsRate,
      ttsVoice: ttsVoice ?? this.ttsVoice,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (photoFile.present) {
      map['photo_file'] = Variable<String>(photoFile.value);
    }
    if (colorIndex.present) {
      map['color_index'] = Variable<int>(colorIndex.value);
    }
    if (ttsPitch.present) {
      map['tts_pitch'] = Variable<double>(ttsPitch.value);
    }
    if (ttsRate.present) {
      map['tts_rate'] = Variable<double>(ttsRate.value);
    }
    if (ttsVoice.present) {
      map['tts_voice'] = Variable<String>(ttsVoice.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PlayersCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('photoFile: $photoFile, ')
          ..write('colorIndex: $colorIndex, ')
          ..write('ttsPitch: $ttsPitch, ')
          ..write('ttsRate: $ttsRate, ')
          ..write('ttsVoice: $ttsVoice, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }
}

class $PlayerDecksTable extends PlayerDecks
    with TableInfo<$PlayerDecksTable, PlayerDeck> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PlayerDecksTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _playerIdMeta = const VerificationMeta(
    'playerId',
  );
  @override
  late final GeneratedColumn<int> playerId = GeneratedColumn<int>(
    'player_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES players (id) ON DELETE CASCADE',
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
  static const VerificationMeta _scryfallUuidMeta = const VerificationMeta(
    'scryfallUuid',
  );
  @override
  late final GeneratedColumn<String> scryfallUuid = GeneratedColumn<String>(
    'scryfall_uuid',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _partnerScryfallUuidMeta =
      const VerificationMeta('partnerScryfallUuid');
  @override
  late final GeneratedColumn<String> partnerScryfallUuid =
      GeneratedColumn<String>(
        'partner_scryfall_uuid',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _imageFileMeta = const VerificationMeta(
    'imageFile',
  );
  @override
  late final GeneratedColumn<String> imageFile = GeneratedColumn<String>(
    'image_file',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _deckIdMeta = const VerificationMeta('deckId');
  @override
  late final GeneratedColumn<int> deckId = GeneratedColumn<int>(
    'deck_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES decks (id) ON DELETE SET NULL',
    ),
  );
  static const VerificationMeta _lastUsedAtMeta = const VerificationMeta(
    'lastUsedAt',
  );
  @override
  late final GeneratedColumn<DateTime> lastUsedAt = GeneratedColumn<DateTime>(
    'last_used_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _useCountMeta = const VerificationMeta(
    'useCount',
  );
  @override
  late final GeneratedColumn<int> useCount = GeneratedColumn<int>(
    'use_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    playerId,
    name,
    scryfallUuid,
    partnerScryfallUuid,
    imageFile,
    deckId,
    lastUsedAt,
    useCount,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'player_decks';
  @override
  VerificationContext validateIntegrity(
    Insertable<PlayerDeck> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('player_id')) {
      context.handle(
        _playerIdMeta,
        playerId.isAcceptableOrUnknown(data['player_id']!, _playerIdMeta),
      );
    } else if (isInserting) {
      context.missing(_playerIdMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('scryfall_uuid')) {
      context.handle(
        _scryfallUuidMeta,
        scryfallUuid.isAcceptableOrUnknown(
          data['scryfall_uuid']!,
          _scryfallUuidMeta,
        ),
      );
    }
    if (data.containsKey('partner_scryfall_uuid')) {
      context.handle(
        _partnerScryfallUuidMeta,
        partnerScryfallUuid.isAcceptableOrUnknown(
          data['partner_scryfall_uuid']!,
          _partnerScryfallUuidMeta,
        ),
      );
    }
    if (data.containsKey('image_file')) {
      context.handle(
        _imageFileMeta,
        imageFile.isAcceptableOrUnknown(data['image_file']!, _imageFileMeta),
      );
    }
    if (data.containsKey('deck_id')) {
      context.handle(
        _deckIdMeta,
        deckId.isAcceptableOrUnknown(data['deck_id']!, _deckIdMeta),
      );
    }
    if (data.containsKey('last_used_at')) {
      context.handle(
        _lastUsedAtMeta,
        lastUsedAt.isAcceptableOrUnknown(
          data['last_used_at']!,
          _lastUsedAtMeta,
        ),
      );
    }
    if (data.containsKey('use_count')) {
      context.handle(
        _useCountMeta,
        useCount.isAcceptableOrUnknown(data['use_count']!, _useCountMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  PlayerDeck map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PlayerDeck(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      playerId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}player_id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      scryfallUuid: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}scryfall_uuid'],
      ),
      partnerScryfallUuid: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}partner_scryfall_uuid'],
      ),
      imageFile: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}image_file'],
      ),
      deckId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}deck_id'],
      ),
      lastUsedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}last_used_at'],
      ),
      useCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}use_count'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $PlayerDecksTable createAlias(String alias) {
    return $PlayerDecksTable(attachedDatabase, alias);
  }
}

class PlayerDeck extends DataClass implements Insertable<PlayerDeck> {
  final int id;
  final int playerId;
  final String name;

  /// Illustrazione di una carta del catalogo (es. il comandante) ed eventuale partner.
  final String? scryfallUuid;
  final String? partnerScryfallUuid;

  /// In alternativa, un'immagine caricata (file nella cartella media).
  final String? imageFile;

  /// Mazzo dell'app collegato.
  final int? deckId;
  final DateTime? lastUsedAt;
  final int useCount;
  final DateTime createdAt;
  const PlayerDeck({
    required this.id,
    required this.playerId,
    required this.name,
    this.scryfallUuid,
    this.partnerScryfallUuid,
    this.imageFile,
    this.deckId,
    this.lastUsedAt,
    required this.useCount,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['player_id'] = Variable<int>(playerId);
    map['name'] = Variable<String>(name);
    if (!nullToAbsent || scryfallUuid != null) {
      map['scryfall_uuid'] = Variable<String>(scryfallUuid);
    }
    if (!nullToAbsent || partnerScryfallUuid != null) {
      map['partner_scryfall_uuid'] = Variable<String>(partnerScryfallUuid);
    }
    if (!nullToAbsent || imageFile != null) {
      map['image_file'] = Variable<String>(imageFile);
    }
    if (!nullToAbsent || deckId != null) {
      map['deck_id'] = Variable<int>(deckId);
    }
    if (!nullToAbsent || lastUsedAt != null) {
      map['last_used_at'] = Variable<DateTime>(lastUsedAt);
    }
    map['use_count'] = Variable<int>(useCount);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  PlayerDecksCompanion toCompanion(bool nullToAbsent) {
    return PlayerDecksCompanion(
      id: Value(id),
      playerId: Value(playerId),
      name: Value(name),
      scryfallUuid: scryfallUuid == null && nullToAbsent
          ? const Value.absent()
          : Value(scryfallUuid),
      partnerScryfallUuid: partnerScryfallUuid == null && nullToAbsent
          ? const Value.absent()
          : Value(partnerScryfallUuid),
      imageFile: imageFile == null && nullToAbsent
          ? const Value.absent()
          : Value(imageFile),
      deckId: deckId == null && nullToAbsent
          ? const Value.absent()
          : Value(deckId),
      lastUsedAt: lastUsedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(lastUsedAt),
      useCount: Value(useCount),
      createdAt: Value(createdAt),
    );
  }

  factory PlayerDeck.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PlayerDeck(
      id: serializer.fromJson<int>(json['id']),
      playerId: serializer.fromJson<int>(json['playerId']),
      name: serializer.fromJson<String>(json['name']),
      scryfallUuid: serializer.fromJson<String?>(json['scryfallUuid']),
      partnerScryfallUuid: serializer.fromJson<String?>(
        json['partnerScryfallUuid'],
      ),
      imageFile: serializer.fromJson<String?>(json['imageFile']),
      deckId: serializer.fromJson<int?>(json['deckId']),
      lastUsedAt: serializer.fromJson<DateTime?>(json['lastUsedAt']),
      useCount: serializer.fromJson<int>(json['useCount']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'playerId': serializer.toJson<int>(playerId),
      'name': serializer.toJson<String>(name),
      'scryfallUuid': serializer.toJson<String?>(scryfallUuid),
      'partnerScryfallUuid': serializer.toJson<String?>(partnerScryfallUuid),
      'imageFile': serializer.toJson<String?>(imageFile),
      'deckId': serializer.toJson<int?>(deckId),
      'lastUsedAt': serializer.toJson<DateTime?>(lastUsedAt),
      'useCount': serializer.toJson<int>(useCount),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  PlayerDeck copyWith({
    int? id,
    int? playerId,
    String? name,
    Value<String?> scryfallUuid = const Value.absent(),
    Value<String?> partnerScryfallUuid = const Value.absent(),
    Value<String?> imageFile = const Value.absent(),
    Value<int?> deckId = const Value.absent(),
    Value<DateTime?> lastUsedAt = const Value.absent(),
    int? useCount,
    DateTime? createdAt,
  }) => PlayerDeck(
    id: id ?? this.id,
    playerId: playerId ?? this.playerId,
    name: name ?? this.name,
    scryfallUuid: scryfallUuid.present ? scryfallUuid.value : this.scryfallUuid,
    partnerScryfallUuid: partnerScryfallUuid.present
        ? partnerScryfallUuid.value
        : this.partnerScryfallUuid,
    imageFile: imageFile.present ? imageFile.value : this.imageFile,
    deckId: deckId.present ? deckId.value : this.deckId,
    lastUsedAt: lastUsedAt.present ? lastUsedAt.value : this.lastUsedAt,
    useCount: useCount ?? this.useCount,
    createdAt: createdAt ?? this.createdAt,
  );
  PlayerDeck copyWithCompanion(PlayerDecksCompanion data) {
    return PlayerDeck(
      id: data.id.present ? data.id.value : this.id,
      playerId: data.playerId.present ? data.playerId.value : this.playerId,
      name: data.name.present ? data.name.value : this.name,
      scryfallUuid: data.scryfallUuid.present
          ? data.scryfallUuid.value
          : this.scryfallUuid,
      partnerScryfallUuid: data.partnerScryfallUuid.present
          ? data.partnerScryfallUuid.value
          : this.partnerScryfallUuid,
      imageFile: data.imageFile.present ? data.imageFile.value : this.imageFile,
      deckId: data.deckId.present ? data.deckId.value : this.deckId,
      lastUsedAt: data.lastUsedAt.present
          ? data.lastUsedAt.value
          : this.lastUsedAt,
      useCount: data.useCount.present ? data.useCount.value : this.useCount,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PlayerDeck(')
          ..write('id: $id, ')
          ..write('playerId: $playerId, ')
          ..write('name: $name, ')
          ..write('scryfallUuid: $scryfallUuid, ')
          ..write('partnerScryfallUuid: $partnerScryfallUuid, ')
          ..write('imageFile: $imageFile, ')
          ..write('deckId: $deckId, ')
          ..write('lastUsedAt: $lastUsedAt, ')
          ..write('useCount: $useCount, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    playerId,
    name,
    scryfallUuid,
    partnerScryfallUuid,
    imageFile,
    deckId,
    lastUsedAt,
    useCount,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PlayerDeck &&
          other.id == this.id &&
          other.playerId == this.playerId &&
          other.name == this.name &&
          other.scryfallUuid == this.scryfallUuid &&
          other.partnerScryfallUuid == this.partnerScryfallUuid &&
          other.imageFile == this.imageFile &&
          other.deckId == this.deckId &&
          other.lastUsedAt == this.lastUsedAt &&
          other.useCount == this.useCount &&
          other.createdAt == this.createdAt);
}

class PlayerDecksCompanion extends UpdateCompanion<PlayerDeck> {
  final Value<int> id;
  final Value<int> playerId;
  final Value<String> name;
  final Value<String?> scryfallUuid;
  final Value<String?> partnerScryfallUuid;
  final Value<String?> imageFile;
  final Value<int?> deckId;
  final Value<DateTime?> lastUsedAt;
  final Value<int> useCount;
  final Value<DateTime> createdAt;
  const PlayerDecksCompanion({
    this.id = const Value.absent(),
    this.playerId = const Value.absent(),
    this.name = const Value.absent(),
    this.scryfallUuid = const Value.absent(),
    this.partnerScryfallUuid = const Value.absent(),
    this.imageFile = const Value.absent(),
    this.deckId = const Value.absent(),
    this.lastUsedAt = const Value.absent(),
    this.useCount = const Value.absent(),
    this.createdAt = const Value.absent(),
  });
  PlayerDecksCompanion.insert({
    this.id = const Value.absent(),
    required int playerId,
    required String name,
    this.scryfallUuid = const Value.absent(),
    this.partnerScryfallUuid = const Value.absent(),
    this.imageFile = const Value.absent(),
    this.deckId = const Value.absent(),
    this.lastUsedAt = const Value.absent(),
    this.useCount = const Value.absent(),
    this.createdAt = const Value.absent(),
  }) : playerId = Value(playerId),
       name = Value(name);
  static Insertable<PlayerDeck> custom({
    Expression<int>? id,
    Expression<int>? playerId,
    Expression<String>? name,
    Expression<String>? scryfallUuid,
    Expression<String>? partnerScryfallUuid,
    Expression<String>? imageFile,
    Expression<int>? deckId,
    Expression<DateTime>? lastUsedAt,
    Expression<int>? useCount,
    Expression<DateTime>? createdAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (playerId != null) 'player_id': playerId,
      if (name != null) 'name': name,
      if (scryfallUuid != null) 'scryfall_uuid': scryfallUuid,
      if (partnerScryfallUuid != null)
        'partner_scryfall_uuid': partnerScryfallUuid,
      if (imageFile != null) 'image_file': imageFile,
      if (deckId != null) 'deck_id': deckId,
      if (lastUsedAt != null) 'last_used_at': lastUsedAt,
      if (useCount != null) 'use_count': useCount,
      if (createdAt != null) 'created_at': createdAt,
    });
  }

  PlayerDecksCompanion copyWith({
    Value<int>? id,
    Value<int>? playerId,
    Value<String>? name,
    Value<String?>? scryfallUuid,
    Value<String?>? partnerScryfallUuid,
    Value<String?>? imageFile,
    Value<int?>? deckId,
    Value<DateTime?>? lastUsedAt,
    Value<int>? useCount,
    Value<DateTime>? createdAt,
  }) {
    return PlayerDecksCompanion(
      id: id ?? this.id,
      playerId: playerId ?? this.playerId,
      name: name ?? this.name,
      scryfallUuid: scryfallUuid ?? this.scryfallUuid,
      partnerScryfallUuid: partnerScryfallUuid ?? this.partnerScryfallUuid,
      imageFile: imageFile ?? this.imageFile,
      deckId: deckId ?? this.deckId,
      lastUsedAt: lastUsedAt ?? this.lastUsedAt,
      useCount: useCount ?? this.useCount,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (playerId.present) {
      map['player_id'] = Variable<int>(playerId.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (scryfallUuid.present) {
      map['scryfall_uuid'] = Variable<String>(scryfallUuid.value);
    }
    if (partnerScryfallUuid.present) {
      map['partner_scryfall_uuid'] = Variable<String>(
        partnerScryfallUuid.value,
      );
    }
    if (imageFile.present) {
      map['image_file'] = Variable<String>(imageFile.value);
    }
    if (deckId.present) {
      map['deck_id'] = Variable<int>(deckId.value);
    }
    if (lastUsedAt.present) {
      map['last_used_at'] = Variable<DateTime>(lastUsedAt.value);
    }
    if (useCount.present) {
      map['use_count'] = Variable<int>(useCount.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PlayerDecksCompanion(')
          ..write('id: $id, ')
          ..write('playerId: $playerId, ')
          ..write('name: $name, ')
          ..write('scryfallUuid: $scryfallUuid, ')
          ..write('partnerScryfallUuid: $partnerScryfallUuid, ')
          ..write('imageFile: $imageFile, ')
          ..write('deckId: $deckId, ')
          ..write('lastUsedAt: $lastUsedAt, ')
          ..write('useCount: $useCount, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }
}

class $PlayerMediaItemsTable extends PlayerMediaItems
    with TableInfo<$PlayerMediaItemsTable, PlayerMedia> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PlayerMediaItemsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _playerIdMeta = const VerificationMeta(
    'playerId',
  );
  @override
  late final GeneratedColumn<int> playerId = GeneratedColumn<int>(
    'player_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES players (id) ON DELETE CASCADE',
    ),
  );
  @override
  late final GeneratedColumnWithTypeConverter<PlayerMediaKind, String> kind =
      GeneratedColumn<String>(
        'kind',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<PlayerMediaKind>($PlayerMediaItemsTable.$converterkind);
  static const VerificationMeta _bodyMeta = const VerificationMeta('body');
  @override
  late final GeneratedColumn<String> body = GeneratedColumn<String>(
    'text',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _fileMeta = const VerificationMeta('file');
  @override
  late final GeneratedColumn<String> file = GeneratedColumn<String>(
    'file',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _imageIdMeta = const VerificationMeta(
    'imageId',
  );
  @override
  late final GeneratedColumn<int> imageId = GeneratedColumn<int>(
    'image_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES player_media (id) ON DELETE SET NULL',
    ),
  );
  @override
  late final GeneratedColumnWithTypeConverter<List<String>, String> moments =
      GeneratedColumn<String>(
        'moments',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: const Constant('[]'),
      ).withConverter<List<String>>($PlayerMediaItemsTable.$convertermoments);
  @override
  late final GeneratedColumnWithTypeConverter<Mood?, String> mood =
      GeneratedColumn<String>(
        'mood',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      ).withConverter<Mood?>($PlayerMediaItemsTable.$convertermoodn);
  static const VerificationMeta _targetPlayerIdMeta = const VerificationMeta(
    'targetPlayerId',
  );
  @override
  late final GeneratedColumn<int> targetPlayerId = GeneratedColumn<int>(
    'target_player_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES players (id) ON DELETE SET NULL',
    ),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    playerId,
    kind,
    body,
    file,
    imageId,
    moments,
    mood,
    targetPlayerId,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'player_media';
  @override
  VerificationContext validateIntegrity(
    Insertable<PlayerMedia> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('player_id')) {
      context.handle(
        _playerIdMeta,
        playerId.isAcceptableOrUnknown(data['player_id']!, _playerIdMeta),
      );
    } else if (isInserting) {
      context.missing(_playerIdMeta);
    }
    if (data.containsKey('text')) {
      context.handle(
        _bodyMeta,
        body.isAcceptableOrUnknown(data['text']!, _bodyMeta),
      );
    }
    if (data.containsKey('file')) {
      context.handle(
        _fileMeta,
        file.isAcceptableOrUnknown(data['file']!, _fileMeta),
      );
    }
    if (data.containsKey('image_id')) {
      context.handle(
        _imageIdMeta,
        imageId.isAcceptableOrUnknown(data['image_id']!, _imageIdMeta),
      );
    }
    if (data.containsKey('target_player_id')) {
      context.handle(
        _targetPlayerIdMeta,
        targetPlayerId.isAcceptableOrUnknown(
          data['target_player_id']!,
          _targetPlayerIdMeta,
        ),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  PlayerMedia map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PlayerMedia(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      playerId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}player_id'],
      )!,
      kind: $PlayerMediaItemsTable.$converterkind.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}kind'],
        )!,
      ),
      body: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}text'],
      ),
      file: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}file'],
      ),
      imageId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}image_id'],
      ),
      moments: $PlayerMediaItemsTable.$convertermoments.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}moments'],
        )!,
      ),
      mood: $PlayerMediaItemsTable.$convertermoodn.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}mood'],
        ),
      ),
      targetPlayerId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}target_player_id'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $PlayerMediaItemsTable createAlias(String alias) {
    return $PlayerMediaItemsTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<PlayerMediaKind, String, String> $converterkind =
      const EnumNameConverter<PlayerMediaKind>(PlayerMediaKind.values);
  static TypeConverter<List<String>, String> $convertermoments =
      const TagListConverter();
  static JsonTypeConverter2<Mood, String, String> $convertermood =
      const EnumNameConverter<Mood>(Mood.values);
  static JsonTypeConverter2<Mood?, String?, String?> $convertermoodn =
      JsonTypeConverter2.asNullable($convertermood);
}

class PlayerMedia extends DataClass implements Insertable<PlayerMedia> {
  final int id;
  final int playerId;
  final PlayerMediaKind kind;

  /// Testo della frase (letto dalla sintesi vocale, o didascalia di un audio).
  final String? body;

  /// File nella cartella media: l'immagine, o l'audio di una frase.
  final String? file;

  /// Non più usato (da v5 le immagini si scelgono per categoria): resta per compatibilità.
  final int? imageId;

  /// Solo per le frasi: momenti (chiavi di `Moment`), array JSON.
  final List<String> moments;

  /// Solo per le immagini: categoria (v5).
  final Mood? mood;

  /// Solo per le frasi: la frase parte solo contro (o a causa di) questo giocatore (v5).
  final int? targetPlayerId;
  final DateTime createdAt;
  const PlayerMedia({
    required this.id,
    required this.playerId,
    required this.kind,
    this.body,
    this.file,
    this.imageId,
    required this.moments,
    this.mood,
    this.targetPlayerId,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['player_id'] = Variable<int>(playerId);
    {
      map['kind'] = Variable<String>(
        $PlayerMediaItemsTable.$converterkind.toSql(kind),
      );
    }
    if (!nullToAbsent || body != null) {
      map['text'] = Variable<String>(body);
    }
    if (!nullToAbsent || file != null) {
      map['file'] = Variable<String>(file);
    }
    if (!nullToAbsent || imageId != null) {
      map['image_id'] = Variable<int>(imageId);
    }
    {
      map['moments'] = Variable<String>(
        $PlayerMediaItemsTable.$convertermoments.toSql(moments),
      );
    }
    if (!nullToAbsent || mood != null) {
      map['mood'] = Variable<String>(
        $PlayerMediaItemsTable.$convertermoodn.toSql(mood),
      );
    }
    if (!nullToAbsent || targetPlayerId != null) {
      map['target_player_id'] = Variable<int>(targetPlayerId);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  PlayerMediaItemsCompanion toCompanion(bool nullToAbsent) {
    return PlayerMediaItemsCompanion(
      id: Value(id),
      playerId: Value(playerId),
      kind: Value(kind),
      body: body == null && nullToAbsent ? const Value.absent() : Value(body),
      file: file == null && nullToAbsent ? const Value.absent() : Value(file),
      imageId: imageId == null && nullToAbsent
          ? const Value.absent()
          : Value(imageId),
      moments: Value(moments),
      mood: mood == null && nullToAbsent ? const Value.absent() : Value(mood),
      targetPlayerId: targetPlayerId == null && nullToAbsent
          ? const Value.absent()
          : Value(targetPlayerId),
      createdAt: Value(createdAt),
    );
  }

  factory PlayerMedia.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PlayerMedia(
      id: serializer.fromJson<int>(json['id']),
      playerId: serializer.fromJson<int>(json['playerId']),
      kind: $PlayerMediaItemsTable.$converterkind.fromJson(
        serializer.fromJson<String>(json['kind']),
      ),
      body: serializer.fromJson<String?>(json['body']),
      file: serializer.fromJson<String?>(json['file']),
      imageId: serializer.fromJson<int?>(json['imageId']),
      moments: serializer.fromJson<List<String>>(json['moments']),
      mood: $PlayerMediaItemsTable.$convertermoodn.fromJson(
        serializer.fromJson<String?>(json['mood']),
      ),
      targetPlayerId: serializer.fromJson<int?>(json['targetPlayerId']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'playerId': serializer.toJson<int>(playerId),
      'kind': serializer.toJson<String>(
        $PlayerMediaItemsTable.$converterkind.toJson(kind),
      ),
      'body': serializer.toJson<String?>(body),
      'file': serializer.toJson<String?>(file),
      'imageId': serializer.toJson<int?>(imageId),
      'moments': serializer.toJson<List<String>>(moments),
      'mood': serializer.toJson<String?>(
        $PlayerMediaItemsTable.$convertermoodn.toJson(mood),
      ),
      'targetPlayerId': serializer.toJson<int?>(targetPlayerId),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  PlayerMedia copyWith({
    int? id,
    int? playerId,
    PlayerMediaKind? kind,
    Value<String?> body = const Value.absent(),
    Value<String?> file = const Value.absent(),
    Value<int?> imageId = const Value.absent(),
    List<String>? moments,
    Value<Mood?> mood = const Value.absent(),
    Value<int?> targetPlayerId = const Value.absent(),
    DateTime? createdAt,
  }) => PlayerMedia(
    id: id ?? this.id,
    playerId: playerId ?? this.playerId,
    kind: kind ?? this.kind,
    body: body.present ? body.value : this.body,
    file: file.present ? file.value : this.file,
    imageId: imageId.present ? imageId.value : this.imageId,
    moments: moments ?? this.moments,
    mood: mood.present ? mood.value : this.mood,
    targetPlayerId: targetPlayerId.present
        ? targetPlayerId.value
        : this.targetPlayerId,
    createdAt: createdAt ?? this.createdAt,
  );
  PlayerMedia copyWithCompanion(PlayerMediaItemsCompanion data) {
    return PlayerMedia(
      id: data.id.present ? data.id.value : this.id,
      playerId: data.playerId.present ? data.playerId.value : this.playerId,
      kind: data.kind.present ? data.kind.value : this.kind,
      body: data.body.present ? data.body.value : this.body,
      file: data.file.present ? data.file.value : this.file,
      imageId: data.imageId.present ? data.imageId.value : this.imageId,
      moments: data.moments.present ? data.moments.value : this.moments,
      mood: data.mood.present ? data.mood.value : this.mood,
      targetPlayerId: data.targetPlayerId.present
          ? data.targetPlayerId.value
          : this.targetPlayerId,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PlayerMedia(')
          ..write('id: $id, ')
          ..write('playerId: $playerId, ')
          ..write('kind: $kind, ')
          ..write('body: $body, ')
          ..write('file: $file, ')
          ..write('imageId: $imageId, ')
          ..write('moments: $moments, ')
          ..write('mood: $mood, ')
          ..write('targetPlayerId: $targetPlayerId, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    playerId,
    kind,
    body,
    file,
    imageId,
    moments,
    mood,
    targetPlayerId,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PlayerMedia &&
          other.id == this.id &&
          other.playerId == this.playerId &&
          other.kind == this.kind &&
          other.body == this.body &&
          other.file == this.file &&
          other.imageId == this.imageId &&
          other.moments == this.moments &&
          other.mood == this.mood &&
          other.targetPlayerId == this.targetPlayerId &&
          other.createdAt == this.createdAt);
}

class PlayerMediaItemsCompanion extends UpdateCompanion<PlayerMedia> {
  final Value<int> id;
  final Value<int> playerId;
  final Value<PlayerMediaKind> kind;
  final Value<String?> body;
  final Value<String?> file;
  final Value<int?> imageId;
  final Value<List<String>> moments;
  final Value<Mood?> mood;
  final Value<int?> targetPlayerId;
  final Value<DateTime> createdAt;
  const PlayerMediaItemsCompanion({
    this.id = const Value.absent(),
    this.playerId = const Value.absent(),
    this.kind = const Value.absent(),
    this.body = const Value.absent(),
    this.file = const Value.absent(),
    this.imageId = const Value.absent(),
    this.moments = const Value.absent(),
    this.mood = const Value.absent(),
    this.targetPlayerId = const Value.absent(),
    this.createdAt = const Value.absent(),
  });
  PlayerMediaItemsCompanion.insert({
    this.id = const Value.absent(),
    required int playerId,
    required PlayerMediaKind kind,
    this.body = const Value.absent(),
    this.file = const Value.absent(),
    this.imageId = const Value.absent(),
    this.moments = const Value.absent(),
    this.mood = const Value.absent(),
    this.targetPlayerId = const Value.absent(),
    this.createdAt = const Value.absent(),
  }) : playerId = Value(playerId),
       kind = Value(kind);
  static Insertable<PlayerMedia> custom({
    Expression<int>? id,
    Expression<int>? playerId,
    Expression<String>? kind,
    Expression<String>? body,
    Expression<String>? file,
    Expression<int>? imageId,
    Expression<String>? moments,
    Expression<String>? mood,
    Expression<int>? targetPlayerId,
    Expression<DateTime>? createdAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (playerId != null) 'player_id': playerId,
      if (kind != null) 'kind': kind,
      if (body != null) 'text': body,
      if (file != null) 'file': file,
      if (imageId != null) 'image_id': imageId,
      if (moments != null) 'moments': moments,
      if (mood != null) 'mood': mood,
      if (targetPlayerId != null) 'target_player_id': targetPlayerId,
      if (createdAt != null) 'created_at': createdAt,
    });
  }

  PlayerMediaItemsCompanion copyWith({
    Value<int>? id,
    Value<int>? playerId,
    Value<PlayerMediaKind>? kind,
    Value<String?>? body,
    Value<String?>? file,
    Value<int?>? imageId,
    Value<List<String>>? moments,
    Value<Mood?>? mood,
    Value<int?>? targetPlayerId,
    Value<DateTime>? createdAt,
  }) {
    return PlayerMediaItemsCompanion(
      id: id ?? this.id,
      playerId: playerId ?? this.playerId,
      kind: kind ?? this.kind,
      body: body ?? this.body,
      file: file ?? this.file,
      imageId: imageId ?? this.imageId,
      moments: moments ?? this.moments,
      mood: mood ?? this.mood,
      targetPlayerId: targetPlayerId ?? this.targetPlayerId,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (playerId.present) {
      map['player_id'] = Variable<int>(playerId.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(
        $PlayerMediaItemsTable.$converterkind.toSql(kind.value),
      );
    }
    if (body.present) {
      map['text'] = Variable<String>(body.value);
    }
    if (file.present) {
      map['file'] = Variable<String>(file.value);
    }
    if (imageId.present) {
      map['image_id'] = Variable<int>(imageId.value);
    }
    if (moments.present) {
      map['moments'] = Variable<String>(
        $PlayerMediaItemsTable.$convertermoments.toSql(moments.value),
      );
    }
    if (mood.present) {
      map['mood'] = Variable<String>(
        $PlayerMediaItemsTable.$convertermoodn.toSql(mood.value),
      );
    }
    if (targetPlayerId.present) {
      map['target_player_id'] = Variable<int>(targetPlayerId.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PlayerMediaItemsCompanion(')
          ..write('id: $id, ')
          ..write('playerId: $playerId, ')
          ..write('kind: $kind, ')
          ..write('body: $body, ')
          ..write('file: $file, ')
          ..write('imageId: $imageId, ')
          ..write('moments: $moments, ')
          ..write('mood: $mood, ')
          ..write('targetPlayerId: $targetPlayerId, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }
}

abstract class _$UserDatabase extends GeneratedDatabase {
  _$UserDatabase(QueryExecutor e) : super(e);
  $UserDatabaseManager get managers => $UserDatabaseManager(this);
  late final $ListsTable lists = $ListsTable(this);
  late final $ListItemsTable listItems = $ListItemsTable(this);
  late final $DeckFoldersTable deckFolders = $DeckFoldersTable(this);
  late final $DecksTable decks = $DecksTable(this);
  late final $DeckCardsTable deckCards = $DeckCardsTable(this);
  late final $DeckTagsTable deckTags = $DeckTagsTable(this);
  late final $PlayersTable players = $PlayersTable(this);
  late final $PlayerDecksTable playerDecks = $PlayerDecksTable(this);
  late final $PlayerMediaItemsTable playerMediaItems = $PlayerMediaItemsTable(
    this,
  );
  late final Index idxListItemsOracle = Index(
    'idx_list_items_oracle',
    'CREATE INDEX idx_list_items_oracle ON list_items (oracle_uuid)',
  );
  late final Index idxDeckCardsOracle = Index(
    'idx_deck_cards_oracle',
    'CREATE INDEX idx_deck_cards_oracle ON deck_cards (oracle_uuid)',
  );
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    lists,
    listItems,
    deckFolders,
    decks,
    deckCards,
    deckTags,
    players,
    playerDecks,
    playerMediaItems,
    idxListItemsOracle,
    idxDeckCardsOracle,
  ];
  @override
  StreamQueryUpdateRules get streamUpdateRules => const StreamQueryUpdateRules([
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'lists',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('list_items', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'deck_folders',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('deck_folders', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'deck_folders',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('decks', kind: UpdateKind.update)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'decks',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('deck_cards', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'players',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('player_decks', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'decks',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('player_decks', kind: UpdateKind.update)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'players',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('player_media', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'player_media',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('player_media', kind: UpdateKind.update)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'players',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('player_media', kind: UpdateKind.update)],
    ),
  ]);
  @override
  DriftDatabaseOptions get options =>
      const DriftDatabaseOptions(storeDateTimeAsText: true);
}

typedef $$ListsTableCreateCompanionBuilder = ListsCompanion Function({
  Value<int> id,
  required String name,
  required ListKind kind,
  Value<int> sortOrder,
  Value<DateTime> createdAt,
});
typedef $$ListsTableUpdateCompanionBuilder = ListsCompanion Function({
  Value<int> id,
  Value<String> name,
  Value<ListKind> kind,
  Value<int> sortOrder,
  Value<DateTime> createdAt,
});

final class $$ListsTableReferences
    extends BaseReferences<_$UserDatabase, $ListsTable, UserList> {
  $$ListsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$ListItemsTable, List<ListItem>>
  _listItemsRefsTable(_$UserDatabase db) => MultiTypedResultKey.fromTable(
    db.listItems,
    aliasName: 'lists__id__list_items__list_id',
  );

  $$ListItemsTableProcessedTableManager get listItemsRefs {
    final manager = $$ListItemsTableTableManager(
      $_db,
      $_db.listItems,
    ).filter((f) => f.listId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_listItemsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$ListsTableFilterComposer extends Composer<_$UserDatabase, $ListsTable> {
  $$ListsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<ListKind, ListKind, String> get kind =>
      $composableBuilder(
        column: $table.kind,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> listItemsRefs(
    Expression<bool> Function($$ListItemsTableFilterComposer f) f,
  ) {
    final $$ListItemsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.listItems,
      getReferencedColumn: (t) => t.listId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ListItemsTableFilterComposer(
            $db: $db,
            $table: $db.listItems,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$ListsTableOrderingComposer
    extends Composer<_$UserDatabase, $ListsTable> {
  $$ListsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ListsTableAnnotationComposer
    extends Composer<_$UserDatabase, $ListsTable> {
  $$ListsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumnWithTypeConverter<ListKind, String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<int> get sortOrder =>
      $composableBuilder(column: $table.sortOrder, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  Expression<T> listItemsRefs<T extends Object>(
    Expression<T> Function($$ListItemsTableAnnotationComposer a) f,
  ) {
    final $$ListItemsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.listItems,
      getReferencedColumn: (t) => t.listId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ListItemsTableAnnotationComposer(
            $db: $db,
            $table: $db.listItems,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$ListsTableTableManager
    extends
        RootTableManager<
          _$UserDatabase,
          $ListsTable,
          UserList,
          $$ListsTableFilterComposer,
          $$ListsTableOrderingComposer,
          $$ListsTableAnnotationComposer,
          $$ListsTableCreateCompanionBuilder,
          $$ListsTableUpdateCompanionBuilder,
          (UserList, $$ListsTableReferences),
          UserList,
          PrefetchHooks Function({bool listItemsRefs})
        > {
  $$ListsTableTableManager(_$UserDatabase db, $ListsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ListsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ListsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ListsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<ListKind> kind = const Value.absent(),
                Value<int> sortOrder = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => ListsCompanion(
                id: id,
                name: name,
                kind: kind,
                sortOrder: sortOrder,
                createdAt: createdAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String name,
                required ListKind kind,
                Value<int> sortOrder = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => ListsCompanion.insert(
                id: id,
                name: name,
                kind: kind,
                sortOrder: sortOrder,
                createdAt: createdAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ListsTable, UserList>(table),
                  $$ListsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({listItemsRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [if (listItemsRefs) db.listItems],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (listItemsRefs)
                    await $_getPrefetchedDataByColumns<
                      UserList,
                      $ListsTable,
                      ListItem,
                      $ListItemsTable
                    >(
                      currentTable: table,
                      referencedTable: $$ListsTableReferences
                          ._listItemsRefsTable(db),
                      managerFromTypedResult: (p0) =>
                          $$ListsTableReferences(db, table, p0).listItemsRefs,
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

typedef $$ListsTableProcessedTableManager =
    ProcessedTableManager<
      _$UserDatabase,
      $ListsTable,
      UserList,
      $$ListsTableFilterComposer,
      $$ListsTableOrderingComposer,
      $$ListsTableAnnotationComposer,
      $$ListsTableCreateCompanionBuilder,
      $$ListsTableUpdateCompanionBuilder,
      (UserList, $$ListsTableReferences),
      UserList,
      PrefetchHooks Function({bool listItemsRefs})
    >;
typedef $$ListItemsTableCreateCompanionBuilder = ListItemsCompanion Function({
  required String scryfallUuid,
  required String oracleUuid,
  required String setCode,
  required String collectorNumber,
  Value<bool> isOrphan,
  Value<int> id,
  required int listId,
  Value<int> quantity,
  Value<CardFinish> finish,
  Value<CardCondition> condition,
  Value<String> language,
  Value<DateTime> addedAt,
  Value<DateTime> updatedAt,
});
typedef $$ListItemsTableUpdateCompanionBuilder = ListItemsCompanion Function({
  Value<String> scryfallUuid,
  Value<String> oracleUuid,
  Value<String> setCode,
  Value<String> collectorNumber,
  Value<bool> isOrphan,
  Value<int> id,
  Value<int> listId,
  Value<int> quantity,
  Value<CardFinish> finish,
  Value<CardCondition> condition,
  Value<String> language,
  Value<DateTime> addedAt,
  Value<DateTime> updatedAt,
});

final class $$ListItemsTableReferences
    extends BaseReferences<_$UserDatabase, $ListItemsTable, ListItem> {
  $$ListItemsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $ListsTable _listIdTable(_$UserDatabase db) =>
      db.lists.createAlias('list_items__list_id__lists__id');

  $$ListsTableProcessedTableManager get listId {
    final $_column = $_itemColumn<int>('list_id')!;

    final manager = $$ListsTableTableManager(
      $_db,
      $_db.lists,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_listIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$ListItemsTableFilterComposer
    extends Composer<_$UserDatabase, $ListItemsTable> {
  $$ListItemsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get scryfallUuid => $composableBuilder(
    column: $table.scryfallUuid,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get oracleUuid => $composableBuilder(
    column: $table.oracleUuid,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get setCode => $composableBuilder(
    column: $table.setCode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get collectorNumber => $composableBuilder(
    column: $table.collectorNumber,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isOrphan => $composableBuilder(
    column: $table.isOrphan,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get quantity => $composableBuilder(
    column: $table.quantity,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<CardFinish, CardFinish, String> get finish =>
      $composableBuilder(
        column: $table.finish,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnWithTypeConverterFilters<CardCondition, CardCondition, String>
  get condition => $composableBuilder(
    column: $table.condition,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<String> get language => $composableBuilder(
    column: $table.language,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get addedAt => $composableBuilder(
    column: $table.addedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  $$ListsTableFilterComposer get listId {
    final $$ListsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.listId,
      referencedTable: $db.lists,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ListsTableFilterComposer(
            $db: $db,
            $table: $db.lists,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ListItemsTableOrderingComposer
    extends Composer<_$UserDatabase, $ListItemsTable> {
  $$ListItemsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get scryfallUuid => $composableBuilder(
    column: $table.scryfallUuid,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get oracleUuid => $composableBuilder(
    column: $table.oracleUuid,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get setCode => $composableBuilder(
    column: $table.setCode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get collectorNumber => $composableBuilder(
    column: $table.collectorNumber,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isOrphan => $composableBuilder(
    column: $table.isOrphan,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get quantity => $composableBuilder(
    column: $table.quantity,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get finish => $composableBuilder(
    column: $table.finish,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get condition => $composableBuilder(
    column: $table.condition,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get language => $composableBuilder(
    column: $table.language,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get addedAt => $composableBuilder(
    column: $table.addedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$ListsTableOrderingComposer get listId {
    final $$ListsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.listId,
      referencedTable: $db.lists,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ListsTableOrderingComposer(
            $db: $db,
            $table: $db.lists,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ListItemsTableAnnotationComposer
    extends Composer<_$UserDatabase, $ListItemsTable> {
  $$ListItemsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get scryfallUuid => $composableBuilder(
    column: $table.scryfallUuid,
    builder: (column) => column,
  );

  GeneratedColumn<String> get oracleUuid => $composableBuilder(
    column: $table.oracleUuid,
    builder: (column) => column,
  );

  GeneratedColumn<String> get setCode =>
      $composableBuilder(column: $table.setCode, builder: (column) => column);

  GeneratedColumn<String> get collectorNumber => $composableBuilder(
    column: $table.collectorNumber,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isOrphan =>
      $composableBuilder(column: $table.isOrphan, builder: (column) => column);

  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get quantity =>
      $composableBuilder(column: $table.quantity, builder: (column) => column);

  GeneratedColumnWithTypeConverter<CardFinish, String> get finish =>
      $composableBuilder(column: $table.finish, builder: (column) => column);

  GeneratedColumnWithTypeConverter<CardCondition, String> get condition =>
      $composableBuilder(column: $table.condition, builder: (column) => column);

  GeneratedColumn<String> get language =>
      $composableBuilder(column: $table.language, builder: (column) => column);

  GeneratedColumn<DateTime> get addedAt =>
      $composableBuilder(column: $table.addedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  $$ListsTableAnnotationComposer get listId {
    final $$ListsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.listId,
      referencedTable: $db.lists,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ListsTableAnnotationComposer(
            $db: $db,
            $table: $db.lists,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ListItemsTableTableManager
    extends
        RootTableManager<
          _$UserDatabase,
          $ListItemsTable,
          ListItem,
          $$ListItemsTableFilterComposer,
          $$ListItemsTableOrderingComposer,
          $$ListItemsTableAnnotationComposer,
          $$ListItemsTableCreateCompanionBuilder,
          $$ListItemsTableUpdateCompanionBuilder,
          (ListItem, $$ListItemsTableReferences),
          ListItem,
          PrefetchHooks Function({bool listId})
        > {
  $$ListItemsTableTableManager(_$UserDatabase db, $ListItemsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ListItemsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ListItemsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ListItemsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> scryfallUuid = const Value.absent(),
                Value<String> oracleUuid = const Value.absent(),
                Value<String> setCode = const Value.absent(),
                Value<String> collectorNumber = const Value.absent(),
                Value<bool> isOrphan = const Value.absent(),
                Value<int> id = const Value.absent(),
                Value<int> listId = const Value.absent(),
                Value<int> quantity = const Value.absent(),
                Value<CardFinish> finish = const Value.absent(),
                Value<CardCondition> condition = const Value.absent(),
                Value<String> language = const Value.absent(),
                Value<DateTime> addedAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
              }) => ListItemsCompanion(
                scryfallUuid: scryfallUuid,
                oracleUuid: oracleUuid,
                setCode: setCode,
                collectorNumber: collectorNumber,
                isOrphan: isOrphan,
                id: id,
                listId: listId,
                quantity: quantity,
                finish: finish,
                condition: condition,
                language: language,
                addedAt: addedAt,
                updatedAt: updatedAt,
              ),
          createCompanionCallback:
              ({
                required String scryfallUuid,
                required String oracleUuid,
                required String setCode,
                required String collectorNumber,
                Value<bool> isOrphan = const Value.absent(),
                Value<int> id = const Value.absent(),
                required int listId,
                Value<int> quantity = const Value.absent(),
                Value<CardFinish> finish = const Value.absent(),
                Value<CardCondition> condition = const Value.absent(),
                Value<String> language = const Value.absent(),
                Value<DateTime> addedAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
              }) => ListItemsCompanion.insert(
                scryfallUuid: scryfallUuid,
                oracleUuid: oracleUuid,
                setCode: setCode,
                collectorNumber: collectorNumber,
                isOrphan: isOrphan,
                id: id,
                listId: listId,
                quantity: quantity,
                finish: finish,
                condition: condition,
                language: language,
                addedAt: addedAt,
                updatedAt: updatedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ListItemsTable, ListItem>(table),
                  $$ListItemsTableReferences(db, table, e),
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
                        referencedTable: $$ListItemsTableReferences
                            ._listIdTable(db),
                        referencedColumn: $$ListItemsTableReferences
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

typedef $$ListItemsTableProcessedTableManager =
    ProcessedTableManager<
      _$UserDatabase,
      $ListItemsTable,
      ListItem,
      $$ListItemsTableFilterComposer,
      $$ListItemsTableOrderingComposer,
      $$ListItemsTableAnnotationComposer,
      $$ListItemsTableCreateCompanionBuilder,
      $$ListItemsTableUpdateCompanionBuilder,
      (ListItem, $$ListItemsTableReferences),
      ListItem,
      PrefetchHooks Function({bool listId})
    >;
typedef $$DeckFoldersTableCreateCompanionBuilder =
    DeckFoldersCompanion Function({
      Value<int> id,
      required String name,
      Value<int?> parentId,
      Value<DateTime> createdAt,
    });
typedef $$DeckFoldersTableUpdateCompanionBuilder =
    DeckFoldersCompanion Function({
      Value<int> id,
      Value<String> name,
      Value<int?> parentId,
      Value<DateTime> createdAt,
    });

final class $$DeckFoldersTableReferences
    extends BaseReferences<_$UserDatabase, $DeckFoldersTable, DeckFolder> {
  $$DeckFoldersTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $DeckFoldersTable _parentIdTable(_$UserDatabase db) =>
      db.deckFolders.createAlias('deck_folders__parent_id__deck_folders__id');

  $$DeckFoldersTableProcessedTableManager? get parentId {
    final $_column = $_itemColumn<int>('parent_id');
    if ($_column == null) return null;
    final manager = $$DeckFoldersTableTableManager(
      $_db,
      $_db.deckFolders,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_parentIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$DecksTable, List<Deck>> _decksRefsTable(
    _$UserDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.decks,
    aliasName: 'deck_folders__id__decks__folder_id',
  );

  $$DecksTableProcessedTableManager get decksRefs {
    final manager = $$DecksTableTableManager(
      $_db,
      $_db.decks,
    ).filter((f) => f.folderId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_decksRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$DeckFoldersTableFilterComposer
    extends Composer<_$UserDatabase, $DeckFoldersTable> {
  $$DeckFoldersTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  $$DeckFoldersTableFilterComposer get parentId {
    final $$DeckFoldersTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.parentId,
      referencedTable: $db.deckFolders,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DeckFoldersTableFilterComposer(
            $db: $db,
            $table: $db.deckFolders,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> decksRefs(
    Expression<bool> Function($$DecksTableFilterComposer f) f,
  ) {
    final $$DecksTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.decks,
      getReferencedColumn: (t) => t.folderId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DecksTableFilterComposer(
            $db: $db,
            $table: $db.decks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$DeckFoldersTableOrderingComposer
    extends Composer<_$UserDatabase, $DeckFoldersTable> {
  $$DeckFoldersTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$DeckFoldersTableOrderingComposer get parentId {
    final $$DeckFoldersTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.parentId,
      referencedTable: $db.deckFolders,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DeckFoldersTableOrderingComposer(
            $db: $db,
            $table: $db.deckFolders,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$DeckFoldersTableAnnotationComposer
    extends Composer<_$UserDatabase, $DeckFoldersTable> {
  $$DeckFoldersTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  $$DeckFoldersTableAnnotationComposer get parentId {
    final $$DeckFoldersTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.parentId,
      referencedTable: $db.deckFolders,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DeckFoldersTableAnnotationComposer(
            $db: $db,
            $table: $db.deckFolders,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> decksRefs<T extends Object>(
    Expression<T> Function($$DecksTableAnnotationComposer a) f,
  ) {
    final $$DecksTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.decks,
      getReferencedColumn: (t) => t.folderId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DecksTableAnnotationComposer(
            $db: $db,
            $table: $db.decks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$DeckFoldersTableTableManager
    extends
        RootTableManager<
          _$UserDatabase,
          $DeckFoldersTable,
          DeckFolder,
          $$DeckFoldersTableFilterComposer,
          $$DeckFoldersTableOrderingComposer,
          $$DeckFoldersTableAnnotationComposer,
          $$DeckFoldersTableCreateCompanionBuilder,
          $$DeckFoldersTableUpdateCompanionBuilder,
          (DeckFolder, $$DeckFoldersTableReferences),
          DeckFolder,
          PrefetchHooks Function({bool parentId, bool decksRefs})
        > {
  $$DeckFoldersTableTableManager(_$UserDatabase db, $DeckFoldersTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$DeckFoldersTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$DeckFoldersTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$DeckFoldersTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<int?> parentId = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => DeckFoldersCompanion(
                id: id,
                name: name,
                parentId: parentId,
                createdAt: createdAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String name,
                Value<int?> parentId = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => DeckFoldersCompanion.insert(
                id: id,
                name: name,
                parentId: parentId,
                createdAt: createdAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$DeckFoldersTable, DeckFolder>(table),
                  $$DeckFoldersTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({parentId = false, decksRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [if (decksRefs) db.decks],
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
                    if (parentId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.parentId,
                        referencedTable: $$DeckFoldersTableReferences
                            ._parentIdTable(db),
                        referencedColumn: $$DeckFoldersTableReferences
                            ._parentIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [
                  if (decksRefs)
                    await $_getPrefetchedDataByColumns<
                      DeckFolder,
                      $DeckFoldersTable,
                      Deck,
                      $DecksTable
                    >(
                      currentTable: table,
                      referencedTable: $$DeckFoldersTableReferences
                          ._decksRefsTable(db),
                      managerFromTypedResult: (p0) =>
                          $$DeckFoldersTableReferences(db, table, p0).decksRefs,
                      currentColumn: 'id',
                      referencedColumn: 'folder_id',
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$DeckFoldersTableProcessedTableManager =
    ProcessedTableManager<
      _$UserDatabase,
      $DeckFoldersTable,
      DeckFolder,
      $$DeckFoldersTableFilterComposer,
      $$DeckFoldersTableOrderingComposer,
      $$DeckFoldersTableAnnotationComposer,
      $$DeckFoldersTableCreateCompanionBuilder,
      $$DeckFoldersTableUpdateCompanionBuilder,
      (DeckFolder, $$DeckFoldersTableReferences),
      DeckFolder,
      PrefetchHooks Function({bool parentId, bool decksRefs})
    >;
typedef $$DecksTableCreateCompanionBuilder = DecksCompanion Function({
  Value<int> id,
  required String name,
  required String format,
  Value<int?> folderId,
  Value<String?> description,
  Value<String?> coverScryfallUuid,
  Value<int> sortOrder,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
});
typedef $$DecksTableUpdateCompanionBuilder = DecksCompanion Function({
  Value<int> id,
  Value<String> name,
  Value<String> format,
  Value<int?> folderId,
  Value<String?> description,
  Value<String?> coverScryfallUuid,
  Value<int> sortOrder,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
});

final class $$DecksTableReferences
    extends BaseReferences<_$UserDatabase, $DecksTable, Deck> {
  $$DecksTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $DeckFoldersTable _folderIdTable(_$UserDatabase db) =>
      db.deckFolders.createAlias('decks__folder_id__deck_folders__id');

  $$DeckFoldersTableProcessedTableManager? get folderId {
    final $_column = $_itemColumn<int>('folder_id');
    if ($_column == null) return null;
    final manager = $$DeckFoldersTableTableManager(
      $_db,
      $_db.deckFolders,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_folderIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$DeckCardsTable, List<DeckCard>>
  _deckCardsRefsTable(_$UserDatabase db) => MultiTypedResultKey.fromTable(
    db.deckCards,
    aliasName: 'decks__id__deck_cards__deck_id',
  );

  $$DeckCardsTableProcessedTableManager get deckCardsRefs {
    final manager = $$DeckCardsTableTableManager(
      $_db,
      $_db.deckCards,
    ).filter((f) => f.deckId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_deckCardsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$PlayerDecksTable, List<PlayerDeck>>
  _playerDecksRefsTable(_$UserDatabase db) => MultiTypedResultKey.fromTable(
    db.playerDecks,
    aliasName: 'decks__id__player_decks__deck_id',
  );

  $$PlayerDecksTableProcessedTableManager get playerDecksRefs {
    final manager = $$PlayerDecksTableTableManager(
      $_db,
      $_db.playerDecks,
    ).filter((f) => f.deckId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_playerDecksRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$DecksTableFilterComposer extends Composer<_$UserDatabase, $DecksTable> {
  $$DecksTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get format => $composableBuilder(
    column: $table.format,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get coverScryfallUuid => $composableBuilder(
    column: $table.coverScryfallUuid,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  $$DeckFoldersTableFilterComposer get folderId {
    final $$DeckFoldersTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.folderId,
      referencedTable: $db.deckFolders,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DeckFoldersTableFilterComposer(
            $db: $db,
            $table: $db.deckFolders,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> deckCardsRefs(
    Expression<bool> Function($$DeckCardsTableFilterComposer f) f,
  ) {
    final $$DeckCardsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.deckCards,
      getReferencedColumn: (t) => t.deckId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DeckCardsTableFilterComposer(
            $db: $db,
            $table: $db.deckCards,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> playerDecksRefs(
    Expression<bool> Function($$PlayerDecksTableFilterComposer f) f,
  ) {
    final $$PlayerDecksTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.playerDecks,
      getReferencedColumn: (t) => t.deckId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PlayerDecksTableFilterComposer(
            $db: $db,
            $table: $db.playerDecks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$DecksTableOrderingComposer
    extends Composer<_$UserDatabase, $DecksTable> {
  $$DecksTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get format => $composableBuilder(
    column: $table.format,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get coverScryfallUuid => $composableBuilder(
    column: $table.coverScryfallUuid,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$DeckFoldersTableOrderingComposer get folderId {
    final $$DeckFoldersTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.folderId,
      referencedTable: $db.deckFolders,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DeckFoldersTableOrderingComposer(
            $db: $db,
            $table: $db.deckFolders,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$DecksTableAnnotationComposer
    extends Composer<_$UserDatabase, $DecksTable> {
  $$DecksTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get format =>
      $composableBuilder(column: $table.format, builder: (column) => column);

  GeneratedColumn<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => column,
  );

  GeneratedColumn<String> get coverScryfallUuid => $composableBuilder(
    column: $table.coverScryfallUuid,
    builder: (column) => column,
  );

  GeneratedColumn<int> get sortOrder =>
      $composableBuilder(column: $table.sortOrder, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  $$DeckFoldersTableAnnotationComposer get folderId {
    final $$DeckFoldersTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.folderId,
      referencedTable: $db.deckFolders,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DeckFoldersTableAnnotationComposer(
            $db: $db,
            $table: $db.deckFolders,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> deckCardsRefs<T extends Object>(
    Expression<T> Function($$DeckCardsTableAnnotationComposer a) f,
  ) {
    final $$DeckCardsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.deckCards,
      getReferencedColumn: (t) => t.deckId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DeckCardsTableAnnotationComposer(
            $db: $db,
            $table: $db.deckCards,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> playerDecksRefs<T extends Object>(
    Expression<T> Function($$PlayerDecksTableAnnotationComposer a) f,
  ) {
    final $$PlayerDecksTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.playerDecks,
      getReferencedColumn: (t) => t.deckId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PlayerDecksTableAnnotationComposer(
            $db: $db,
            $table: $db.playerDecks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$DecksTableTableManager
    extends
        RootTableManager<
          _$UserDatabase,
          $DecksTable,
          Deck,
          $$DecksTableFilterComposer,
          $$DecksTableOrderingComposer,
          $$DecksTableAnnotationComposer,
          $$DecksTableCreateCompanionBuilder,
          $$DecksTableUpdateCompanionBuilder,
          (Deck, $$DecksTableReferences),
          Deck,
          PrefetchHooks Function({
            bool folderId,
            bool deckCardsRefs,
            bool playerDecksRefs,
          })
        > {
  $$DecksTableTableManager(_$UserDatabase db, $DecksTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$DecksTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$DecksTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$DecksTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> format = const Value.absent(),
                Value<int?> folderId = const Value.absent(),
                Value<String?> description = const Value.absent(),
                Value<String?> coverScryfallUuid = const Value.absent(),
                Value<int> sortOrder = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
              }) => DecksCompanion(
                id: id,
                name: name,
                format: format,
                folderId: folderId,
                description: description,
                coverScryfallUuid: coverScryfallUuid,
                sortOrder: sortOrder,
                createdAt: createdAt,
                updatedAt: updatedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String name,
                required String format,
                Value<int?> folderId = const Value.absent(),
                Value<String?> description = const Value.absent(),
                Value<String?> coverScryfallUuid = const Value.absent(),
                Value<int> sortOrder = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
              }) => DecksCompanion.insert(
                id: id,
                name: name,
                format: format,
                folderId: folderId,
                description: description,
                coverScryfallUuid: coverScryfallUuid,
                sortOrder: sortOrder,
                createdAt: createdAt,
                updatedAt: updatedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$DecksTable, Deck>(table),
                  $$DecksTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                folderId = false,
                deckCardsRefs = false,
                playerDecksRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (deckCardsRefs) db.deckCards,
                    if (playerDecksRefs) db.playerDecks,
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
                        if (folderId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.folderId,
                            referencedTable: $$DecksTableReferences
                                ._folderIdTable(db),
                            referencedColumn: $$DecksTableReferences
                                ._folderIdTable(db)
                                .id,
                          ) as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (deckCardsRefs)
                        await $_getPrefetchedDataByColumns<
                          Deck,
                          $DecksTable,
                          DeckCard,
                          $DeckCardsTable
                        >(
                          currentTable: table,
                          referencedTable: $$DecksTableReferences
                              ._deckCardsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$DecksTableReferences(
                                db,
                                table,
                                p0,
                              ).deckCardsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'deck_id',
                          typedResults: items,
                        ),
                      if (playerDecksRefs)
                        await $_getPrefetchedDataByColumns<
                          Deck,
                          $DecksTable,
                          PlayerDeck,
                          $PlayerDecksTable
                        >(
                          currentTable: table,
                          referencedTable: $$DecksTableReferences
                              ._playerDecksRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$DecksTableReferences(
                                db,
                                table,
                                p0,
                              ).playerDecksRefs,
                          currentColumn: 'id',
                          referencedColumn: 'deck_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$DecksTableProcessedTableManager =
    ProcessedTableManager<
      _$UserDatabase,
      $DecksTable,
      Deck,
      $$DecksTableFilterComposer,
      $$DecksTableOrderingComposer,
      $$DecksTableAnnotationComposer,
      $$DecksTableCreateCompanionBuilder,
      $$DecksTableUpdateCompanionBuilder,
      (Deck, $$DecksTableReferences),
      Deck,
      PrefetchHooks Function({
        bool folderId,
        bool deckCardsRefs,
        bool playerDecksRefs,
      })
    >;
typedef $$DeckCardsTableCreateCompanionBuilder = DeckCardsCompanion Function({
  required String scryfallUuid,
  required String oracleUuid,
  required String setCode,
  required String collectorNumber,
  Value<bool> isOrphan,
  Value<int> id,
  required int deckId,
  Value<int> quantity,
  Value<CardFinish> finish,
  Value<DeckBoard> board,
  Value<List<String>> tags,
});
typedef $$DeckCardsTableUpdateCompanionBuilder = DeckCardsCompanion Function({
  Value<String> scryfallUuid,
  Value<String> oracleUuid,
  Value<String> setCode,
  Value<String> collectorNumber,
  Value<bool> isOrphan,
  Value<int> id,
  Value<int> deckId,
  Value<int> quantity,
  Value<CardFinish> finish,
  Value<DeckBoard> board,
  Value<List<String>> tags,
});

final class $$DeckCardsTableReferences
    extends BaseReferences<_$UserDatabase, $DeckCardsTable, DeckCard> {
  $$DeckCardsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $DecksTable _deckIdTable(_$UserDatabase db) =>
      db.decks.createAlias('deck_cards__deck_id__decks__id');

  $$DecksTableProcessedTableManager get deckId {
    final $_column = $_itemColumn<int>('deck_id')!;

    final manager = $$DecksTableTableManager(
      $_db,
      $_db.decks,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_deckIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$DeckCardsTableFilterComposer
    extends Composer<_$UserDatabase, $DeckCardsTable> {
  $$DeckCardsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get scryfallUuid => $composableBuilder(
    column: $table.scryfallUuid,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get oracleUuid => $composableBuilder(
    column: $table.oracleUuid,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get setCode => $composableBuilder(
    column: $table.setCode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get collectorNumber => $composableBuilder(
    column: $table.collectorNumber,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isOrphan => $composableBuilder(
    column: $table.isOrphan,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get quantity => $composableBuilder(
    column: $table.quantity,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<CardFinish, CardFinish, String> get finish =>
      $composableBuilder(
        column: $table.finish,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnWithTypeConverterFilters<DeckBoard, DeckBoard, String> get board =>
      $composableBuilder(
        column: $table.board,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnWithTypeConverterFilters<List<String>, List<String>, String> get tags =>
      $composableBuilder(
        column: $table.tags,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  $$DecksTableFilterComposer get deckId {
    final $$DecksTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.deckId,
      referencedTable: $db.decks,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DecksTableFilterComposer(
            $db: $db,
            $table: $db.decks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$DeckCardsTableOrderingComposer
    extends Composer<_$UserDatabase, $DeckCardsTable> {
  $$DeckCardsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get scryfallUuid => $composableBuilder(
    column: $table.scryfallUuid,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get oracleUuid => $composableBuilder(
    column: $table.oracleUuid,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get setCode => $composableBuilder(
    column: $table.setCode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get collectorNumber => $composableBuilder(
    column: $table.collectorNumber,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isOrphan => $composableBuilder(
    column: $table.isOrphan,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get quantity => $composableBuilder(
    column: $table.quantity,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get finish => $composableBuilder(
    column: $table.finish,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get board => $composableBuilder(
    column: $table.board,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get tags => $composableBuilder(
    column: $table.tags,
    builder: (column) => ColumnOrderings(column),
  );

  $$DecksTableOrderingComposer get deckId {
    final $$DecksTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.deckId,
      referencedTable: $db.decks,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DecksTableOrderingComposer(
            $db: $db,
            $table: $db.decks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$DeckCardsTableAnnotationComposer
    extends Composer<_$UserDatabase, $DeckCardsTable> {
  $$DeckCardsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get scryfallUuid => $composableBuilder(
    column: $table.scryfallUuid,
    builder: (column) => column,
  );

  GeneratedColumn<String> get oracleUuid => $composableBuilder(
    column: $table.oracleUuid,
    builder: (column) => column,
  );

  GeneratedColumn<String> get setCode =>
      $composableBuilder(column: $table.setCode, builder: (column) => column);

  GeneratedColumn<String> get collectorNumber => $composableBuilder(
    column: $table.collectorNumber,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isOrphan =>
      $composableBuilder(column: $table.isOrphan, builder: (column) => column);

  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get quantity =>
      $composableBuilder(column: $table.quantity, builder: (column) => column);

  GeneratedColumnWithTypeConverter<CardFinish, String> get finish =>
      $composableBuilder(column: $table.finish, builder: (column) => column);

  GeneratedColumnWithTypeConverter<DeckBoard, String> get board =>
      $composableBuilder(column: $table.board, builder: (column) => column);

  GeneratedColumnWithTypeConverter<List<String>, String> get tags =>
      $composableBuilder(column: $table.tags, builder: (column) => column);

  $$DecksTableAnnotationComposer get deckId {
    final $$DecksTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.deckId,
      referencedTable: $db.decks,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DecksTableAnnotationComposer(
            $db: $db,
            $table: $db.decks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$DeckCardsTableTableManager
    extends
        RootTableManager<
          _$UserDatabase,
          $DeckCardsTable,
          DeckCard,
          $$DeckCardsTableFilterComposer,
          $$DeckCardsTableOrderingComposer,
          $$DeckCardsTableAnnotationComposer,
          $$DeckCardsTableCreateCompanionBuilder,
          $$DeckCardsTableUpdateCompanionBuilder,
          (DeckCard, $$DeckCardsTableReferences),
          DeckCard,
          PrefetchHooks Function({bool deckId})
        > {
  $$DeckCardsTableTableManager(_$UserDatabase db, $DeckCardsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$DeckCardsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$DeckCardsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$DeckCardsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> scryfallUuid = const Value.absent(),
                Value<String> oracleUuid = const Value.absent(),
                Value<String> setCode = const Value.absent(),
                Value<String> collectorNumber = const Value.absent(),
                Value<bool> isOrphan = const Value.absent(),
                Value<int> id = const Value.absent(),
                Value<int> deckId = const Value.absent(),
                Value<int> quantity = const Value.absent(),
                Value<CardFinish> finish = const Value.absent(),
                Value<DeckBoard> board = const Value.absent(),
                Value<List<String>> tags = const Value.absent(),
              }) => DeckCardsCompanion(
                scryfallUuid: scryfallUuid,
                oracleUuid: oracleUuid,
                setCode: setCode,
                collectorNumber: collectorNumber,
                isOrphan: isOrphan,
                id: id,
                deckId: deckId,
                quantity: quantity,
                finish: finish,
                board: board,
                tags: tags,
              ),
          createCompanionCallback:
              ({
                required String scryfallUuid,
                required String oracleUuid,
                required String setCode,
                required String collectorNumber,
                Value<bool> isOrphan = const Value.absent(),
                Value<int> id = const Value.absent(),
                required int deckId,
                Value<int> quantity = const Value.absent(),
                Value<CardFinish> finish = const Value.absent(),
                Value<DeckBoard> board = const Value.absent(),
                Value<List<String>> tags = const Value.absent(),
              }) => DeckCardsCompanion.insert(
                scryfallUuid: scryfallUuid,
                oracleUuid: oracleUuid,
                setCode: setCode,
                collectorNumber: collectorNumber,
                isOrphan: isOrphan,
                id: id,
                deckId: deckId,
                quantity: quantity,
                finish: finish,
                board: board,
                tags: tags,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$DeckCardsTable, DeckCard>(table),
                  $$DeckCardsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({deckId = false}) {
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
                    if (deckId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.deckId,
                        referencedTable: $$DeckCardsTableReferences
                            ._deckIdTable(db),
                        referencedColumn: $$DeckCardsTableReferences
                            ._deckIdTable(db)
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

typedef $$DeckCardsTableProcessedTableManager =
    ProcessedTableManager<
      _$UserDatabase,
      $DeckCardsTable,
      DeckCard,
      $$DeckCardsTableFilterComposer,
      $$DeckCardsTableOrderingComposer,
      $$DeckCardsTableAnnotationComposer,
      $$DeckCardsTableCreateCompanionBuilder,
      $$DeckCardsTableUpdateCompanionBuilder,
      (DeckCard, $$DeckCardsTableReferences),
      DeckCard,
      PrefetchHooks Function({bool deckId})
    >;
typedef $$DeckTagsTableCreateCompanionBuilder = DeckTagsCompanion Function({
  Value<int> id,
  required String name,
  Value<int> sortOrder,
});
typedef $$DeckTagsTableUpdateCompanionBuilder = DeckTagsCompanion Function({
  Value<int> id,
  Value<String> name,
  Value<int> sortOrder,
});

class $$DeckTagsTableFilterComposer
    extends Composer<_$UserDatabase, $DeckTagsTable> {
  $$DeckTagsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnFilters(column),
  );
}

class $$DeckTagsTableOrderingComposer
    extends Composer<_$UserDatabase, $DeckTagsTable> {
  $$DeckTagsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$DeckTagsTableAnnotationComposer
    extends Composer<_$UserDatabase, $DeckTagsTable> {
  $$DeckTagsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<int> get sortOrder =>
      $composableBuilder(column: $table.sortOrder, builder: (column) => column);
}

class $$DeckTagsTableTableManager
    extends
        RootTableManager<
          _$UserDatabase,
          $DeckTagsTable,
          DeckTag,
          $$DeckTagsTableFilterComposer,
          $$DeckTagsTableOrderingComposer,
          $$DeckTagsTableAnnotationComposer,
          $$DeckTagsTableCreateCompanionBuilder,
          $$DeckTagsTableUpdateCompanionBuilder,
          (DeckTag, BaseReferences<_$UserDatabase, $DeckTagsTable, DeckTag>),
          DeckTag,
          PrefetchHooks Function()
        > {
  $$DeckTagsTableTableManager(_$UserDatabase db, $DeckTagsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$DeckTagsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$DeckTagsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$DeckTagsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<String> name = const Value.absent(),
            Value<int> sortOrder = const Value.absent(),
          }) => DeckTagsCompanion(id: id, name: name, sortOrder: sortOrder),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String name,
                Value<int> sortOrder = const Value.absent(),
              }) => DeckTagsCompanion.insert(
                id: id,
                name: name,
                sortOrder: sortOrder,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$DeckTagsTable, DeckTag>(table),
                  BaseReferences<_$UserDatabase, $DeckTagsTable, DeckTag>(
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

typedef $$DeckTagsTableProcessedTableManager =
    ProcessedTableManager<
      _$UserDatabase,
      $DeckTagsTable,
      DeckTag,
      $$DeckTagsTableFilterComposer,
      $$DeckTagsTableOrderingComposer,
      $$DeckTagsTableAnnotationComposer,
      $$DeckTagsTableCreateCompanionBuilder,
      $$DeckTagsTableUpdateCompanionBuilder,
      (DeckTag, BaseReferences<_$UserDatabase, $DeckTagsTable, DeckTag>),
      DeckTag,
      PrefetchHooks Function()
    >;
typedef $$PlayersTableCreateCompanionBuilder = PlayersCompanion Function({
  Value<int> id,
  required String name,
  Value<String?> photoFile,
  Value<int> colorIndex,
  Value<double> ttsPitch,
  Value<double> ttsRate,
  Value<String?> ttsVoice,
  Value<DateTime> createdAt,
});
typedef $$PlayersTableUpdateCompanionBuilder = PlayersCompanion Function({
  Value<int> id,
  Value<String> name,
  Value<String?> photoFile,
  Value<int> colorIndex,
  Value<double> ttsPitch,
  Value<double> ttsRate,
  Value<String?> ttsVoice,
  Value<DateTime> createdAt,
});

final class $$PlayersTableReferences
    extends BaseReferences<_$UserDatabase, $PlayersTable, Player> {
  $$PlayersTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$PlayerDecksTable, List<PlayerDeck>>
  _playerDecksRefsTable(_$UserDatabase db) => MultiTypedResultKey.fromTable(
    db.playerDecks,
    aliasName: 'players__id__player_decks__player_id',
  );

  $$PlayerDecksTableProcessedTableManager get playerDecksRefs {
    final manager = $$PlayerDecksTableTableManager(
      $_db,
      $_db.playerDecks,
    ).filter((f) => f.playerId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_playerDecksRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$PlayersTableFilterComposer
    extends Composer<_$UserDatabase, $PlayersTable> {
  $$PlayersTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get photoFile => $composableBuilder(
    column: $table.photoFile,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get colorIndex => $composableBuilder(
    column: $table.colorIndex,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get ttsPitch => $composableBuilder(
    column: $table.ttsPitch,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get ttsRate => $composableBuilder(
    column: $table.ttsRate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get ttsVoice => $composableBuilder(
    column: $table.ttsVoice,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> playerDecksRefs(
    Expression<bool> Function($$PlayerDecksTableFilterComposer f) f,
  ) {
    final $$PlayerDecksTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.playerDecks,
      getReferencedColumn: (t) => t.playerId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PlayerDecksTableFilterComposer(
            $db: $db,
            $table: $db.playerDecks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$PlayersTableOrderingComposer
    extends Composer<_$UserDatabase, $PlayersTable> {
  $$PlayersTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get photoFile => $composableBuilder(
    column: $table.photoFile,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get colorIndex => $composableBuilder(
    column: $table.colorIndex,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get ttsPitch => $composableBuilder(
    column: $table.ttsPitch,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get ttsRate => $composableBuilder(
    column: $table.ttsRate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get ttsVoice => $composableBuilder(
    column: $table.ttsVoice,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$PlayersTableAnnotationComposer
    extends Composer<_$UserDatabase, $PlayersTable> {
  $$PlayersTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get photoFile =>
      $composableBuilder(column: $table.photoFile, builder: (column) => column);

  GeneratedColumn<int> get colorIndex => $composableBuilder(
    column: $table.colorIndex,
    builder: (column) => column,
  );

  GeneratedColumn<double> get ttsPitch =>
      $composableBuilder(column: $table.ttsPitch, builder: (column) => column);

  GeneratedColumn<double> get ttsRate =>
      $composableBuilder(column: $table.ttsRate, builder: (column) => column);

  GeneratedColumn<String> get ttsVoice =>
      $composableBuilder(column: $table.ttsVoice, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  Expression<T> playerDecksRefs<T extends Object>(
    Expression<T> Function($$PlayerDecksTableAnnotationComposer a) f,
  ) {
    final $$PlayerDecksTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.playerDecks,
      getReferencedColumn: (t) => t.playerId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PlayerDecksTableAnnotationComposer(
            $db: $db,
            $table: $db.playerDecks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$PlayersTableTableManager
    extends
        RootTableManager<
          _$UserDatabase,
          $PlayersTable,
          Player,
          $$PlayersTableFilterComposer,
          $$PlayersTableOrderingComposer,
          $$PlayersTableAnnotationComposer,
          $$PlayersTableCreateCompanionBuilder,
          $$PlayersTableUpdateCompanionBuilder,
          (Player, $$PlayersTableReferences),
          Player,
          PrefetchHooks Function({bool playerDecksRefs})
        > {
  $$PlayersTableTableManager(_$UserDatabase db, $PlayersTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PlayersTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PlayersTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PlayersTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String?> photoFile = const Value.absent(),
                Value<int> colorIndex = const Value.absent(),
                Value<double> ttsPitch = const Value.absent(),
                Value<double> ttsRate = const Value.absent(),
                Value<String?> ttsVoice = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => PlayersCompanion(
                id: id,
                name: name,
                photoFile: photoFile,
                colorIndex: colorIndex,
                ttsPitch: ttsPitch,
                ttsRate: ttsRate,
                ttsVoice: ttsVoice,
                createdAt: createdAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String name,
                Value<String?> photoFile = const Value.absent(),
                Value<int> colorIndex = const Value.absent(),
                Value<double> ttsPitch = const Value.absent(),
                Value<double> ttsRate = const Value.absent(),
                Value<String?> ttsVoice = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => PlayersCompanion.insert(
                id: id,
                name: name,
                photoFile: photoFile,
                colorIndex: colorIndex,
                ttsPitch: ttsPitch,
                ttsRate: ttsRate,
                ttsVoice: ttsVoice,
                createdAt: createdAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$PlayersTable, Player>(table),
                  $$PlayersTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({playerDecksRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [if (playerDecksRefs) db.playerDecks],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (playerDecksRefs)
                    await $_getPrefetchedDataByColumns<
                      Player,
                      $PlayersTable,
                      PlayerDeck,
                      $PlayerDecksTable
                    >(
                      currentTable: table,
                      referencedTable: $$PlayersTableReferences
                          ._playerDecksRefsTable(db),
                      managerFromTypedResult: (p0) => $$PlayersTableReferences(
                        db,
                        table,
                        p0,
                      ).playerDecksRefs,
                      currentColumn: 'id',
                      referencedColumn: 'player_id',
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$PlayersTableProcessedTableManager =
    ProcessedTableManager<
      _$UserDatabase,
      $PlayersTable,
      Player,
      $$PlayersTableFilterComposer,
      $$PlayersTableOrderingComposer,
      $$PlayersTableAnnotationComposer,
      $$PlayersTableCreateCompanionBuilder,
      $$PlayersTableUpdateCompanionBuilder,
      (Player, $$PlayersTableReferences),
      Player,
      PrefetchHooks Function({bool playerDecksRefs})
    >;
typedef $$PlayerDecksTableCreateCompanionBuilder =
    PlayerDecksCompanion Function({
      Value<int> id,
      required int playerId,
      required String name,
      Value<String?> scryfallUuid,
      Value<String?> partnerScryfallUuid,
      Value<String?> imageFile,
      Value<int?> deckId,
      Value<DateTime?> lastUsedAt,
      Value<int> useCount,
      Value<DateTime> createdAt,
    });
typedef $$PlayerDecksTableUpdateCompanionBuilder =
    PlayerDecksCompanion Function({
      Value<int> id,
      Value<int> playerId,
      Value<String> name,
      Value<String?> scryfallUuid,
      Value<String?> partnerScryfallUuid,
      Value<String?> imageFile,
      Value<int?> deckId,
      Value<DateTime?> lastUsedAt,
      Value<int> useCount,
      Value<DateTime> createdAt,
    });

final class $$PlayerDecksTableReferences
    extends BaseReferences<_$UserDatabase, $PlayerDecksTable, PlayerDeck> {
  $$PlayerDecksTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $PlayersTable _playerIdTable(_$UserDatabase db) =>
      db.players.createAlias('player_decks__player_id__players__id');

  $$PlayersTableProcessedTableManager get playerId {
    final $_column = $_itemColumn<int>('player_id')!;

    final manager = $$PlayersTableTableManager(
      $_db,
      $_db.players,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_playerIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $DecksTable _deckIdTable(_$UserDatabase db) =>
      db.decks.createAlias('player_decks__deck_id__decks__id');

  $$DecksTableProcessedTableManager? get deckId {
    final $_column = $_itemColumn<int>('deck_id');
    if ($_column == null) return null;
    final manager = $$DecksTableTableManager(
      $_db,
      $_db.decks,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_deckIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$PlayerDecksTableFilterComposer
    extends Composer<_$UserDatabase, $PlayerDecksTable> {
  $$PlayerDecksTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get scryfallUuid => $composableBuilder(
    column: $table.scryfallUuid,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get partnerScryfallUuid => $composableBuilder(
    column: $table.partnerScryfallUuid,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get imageFile => $composableBuilder(
    column: $table.imageFile,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get lastUsedAt => $composableBuilder(
    column: $table.lastUsedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get useCount => $composableBuilder(
    column: $table.useCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  $$PlayersTableFilterComposer get playerId {
    final $$PlayersTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.playerId,
      referencedTable: $db.players,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PlayersTableFilterComposer(
            $db: $db,
            $table: $db.players,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$DecksTableFilterComposer get deckId {
    final $$DecksTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.deckId,
      referencedTable: $db.decks,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DecksTableFilterComposer(
            $db: $db,
            $table: $db.decks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PlayerDecksTableOrderingComposer
    extends Composer<_$UserDatabase, $PlayerDecksTable> {
  $$PlayerDecksTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get scryfallUuid => $composableBuilder(
    column: $table.scryfallUuid,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get partnerScryfallUuid => $composableBuilder(
    column: $table.partnerScryfallUuid,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get imageFile => $composableBuilder(
    column: $table.imageFile,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get lastUsedAt => $composableBuilder(
    column: $table.lastUsedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get useCount => $composableBuilder(
    column: $table.useCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$PlayersTableOrderingComposer get playerId {
    final $$PlayersTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.playerId,
      referencedTable: $db.players,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PlayersTableOrderingComposer(
            $db: $db,
            $table: $db.players,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$DecksTableOrderingComposer get deckId {
    final $$DecksTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.deckId,
      referencedTable: $db.decks,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DecksTableOrderingComposer(
            $db: $db,
            $table: $db.decks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PlayerDecksTableAnnotationComposer
    extends Composer<_$UserDatabase, $PlayerDecksTable> {
  $$PlayerDecksTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get scryfallUuid => $composableBuilder(
    column: $table.scryfallUuid,
    builder: (column) => column,
  );

  GeneratedColumn<String> get partnerScryfallUuid => $composableBuilder(
    column: $table.partnerScryfallUuid,
    builder: (column) => column,
  );

  GeneratedColumn<String> get imageFile =>
      $composableBuilder(column: $table.imageFile, builder: (column) => column);

  GeneratedColumn<DateTime> get lastUsedAt => $composableBuilder(
    column: $table.lastUsedAt,
    builder: (column) => column,
  );

  GeneratedColumn<int> get useCount =>
      $composableBuilder(column: $table.useCount, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  $$PlayersTableAnnotationComposer get playerId {
    final $$PlayersTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.playerId,
      referencedTable: $db.players,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PlayersTableAnnotationComposer(
            $db: $db,
            $table: $db.players,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$DecksTableAnnotationComposer get deckId {
    final $$DecksTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.deckId,
      referencedTable: $db.decks,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DecksTableAnnotationComposer(
            $db: $db,
            $table: $db.decks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PlayerDecksTableTableManager
    extends
        RootTableManager<
          _$UserDatabase,
          $PlayerDecksTable,
          PlayerDeck,
          $$PlayerDecksTableFilterComposer,
          $$PlayerDecksTableOrderingComposer,
          $$PlayerDecksTableAnnotationComposer,
          $$PlayerDecksTableCreateCompanionBuilder,
          $$PlayerDecksTableUpdateCompanionBuilder,
          (PlayerDeck, $$PlayerDecksTableReferences),
          PlayerDeck,
          PrefetchHooks Function({bool playerId, bool deckId})
        > {
  $$PlayerDecksTableTableManager(_$UserDatabase db, $PlayerDecksTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PlayerDecksTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PlayerDecksTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PlayerDecksTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> playerId = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String?> scryfallUuid = const Value.absent(),
                Value<String?> partnerScryfallUuid = const Value.absent(),
                Value<String?> imageFile = const Value.absent(),
                Value<int?> deckId = const Value.absent(),
                Value<DateTime?> lastUsedAt = const Value.absent(),
                Value<int> useCount = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => PlayerDecksCompanion(
                id: id,
                playerId: playerId,
                name: name,
                scryfallUuid: scryfallUuid,
                partnerScryfallUuid: partnerScryfallUuid,
                imageFile: imageFile,
                deckId: deckId,
                lastUsedAt: lastUsedAt,
                useCount: useCount,
                createdAt: createdAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int playerId,
                required String name,
                Value<String?> scryfallUuid = const Value.absent(),
                Value<String?> partnerScryfallUuid = const Value.absent(),
                Value<String?> imageFile = const Value.absent(),
                Value<int?> deckId = const Value.absent(),
                Value<DateTime?> lastUsedAt = const Value.absent(),
                Value<int> useCount = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => PlayerDecksCompanion.insert(
                id: id,
                playerId: playerId,
                name: name,
                scryfallUuid: scryfallUuid,
                partnerScryfallUuid: partnerScryfallUuid,
                imageFile: imageFile,
                deckId: deckId,
                lastUsedAt: lastUsedAt,
                useCount: useCount,
                createdAt: createdAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$PlayerDecksTable, PlayerDeck>(table),
                  $$PlayerDecksTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({playerId = false, deckId = false}) {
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
                    if (playerId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.playerId,
                        referencedTable: $$PlayerDecksTableReferences
                            ._playerIdTable(db),
                        referencedColumn: $$PlayerDecksTableReferences
                            ._playerIdTable(db)
                            .id,
                      ) as T;
                    }
                    if (deckId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.deckId,
                        referencedTable: $$PlayerDecksTableReferences
                            ._deckIdTable(db),
                        referencedColumn: $$PlayerDecksTableReferences
                            ._deckIdTable(db)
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

typedef $$PlayerDecksTableProcessedTableManager =
    ProcessedTableManager<
      _$UserDatabase,
      $PlayerDecksTable,
      PlayerDeck,
      $$PlayerDecksTableFilterComposer,
      $$PlayerDecksTableOrderingComposer,
      $$PlayerDecksTableAnnotationComposer,
      $$PlayerDecksTableCreateCompanionBuilder,
      $$PlayerDecksTableUpdateCompanionBuilder,
      (PlayerDeck, $$PlayerDecksTableReferences),
      PlayerDeck,
      PrefetchHooks Function({bool playerId, bool deckId})
    >;
typedef $$PlayerMediaItemsTableCreateCompanionBuilder =
    PlayerMediaItemsCompanion Function({
      Value<int> id,
      required int playerId,
      required PlayerMediaKind kind,
      Value<String?> body,
      Value<String?> file,
      Value<int?> imageId,
      Value<List<String>> moments,
      Value<Mood?> mood,
      Value<int?> targetPlayerId,
      Value<DateTime> createdAt,
    });
typedef $$PlayerMediaItemsTableUpdateCompanionBuilder =
    PlayerMediaItemsCompanion Function({
      Value<int> id,
      Value<int> playerId,
      Value<PlayerMediaKind> kind,
      Value<String?> body,
      Value<String?> file,
      Value<int?> imageId,
      Value<List<String>> moments,
      Value<Mood?> mood,
      Value<int?> targetPlayerId,
      Value<DateTime> createdAt,
    });

final class $$PlayerMediaItemsTableReferences
    extends
        BaseReferences<_$UserDatabase, $PlayerMediaItemsTable, PlayerMedia> {
  $$PlayerMediaItemsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $PlayersTable _playerIdTable(_$UserDatabase db) =>
      db.players.createAlias('player_media__player_id__players__id');

  $$PlayersTableProcessedTableManager get playerId {
    final $_column = $_itemColumn<int>('player_id')!;

    final manager = $$PlayersTableTableManager(
      $_db,
      $_db.players,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_playerIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $PlayerMediaItemsTable _imageIdTable(_$UserDatabase db) => db
      .playerMediaItems
      .createAlias('player_media__image_id__player_media__id');

  $$PlayerMediaItemsTableProcessedTableManager? get imageId {
    final $_column = $_itemColumn<int>('image_id');
    if ($_column == null) return null;
    final manager = $$PlayerMediaItemsTableTableManager(
      $_db,
      $_db.playerMediaItems,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_imageIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $PlayersTable _targetPlayerIdTable(_$UserDatabase db) =>
      db.players.createAlias('player_media__target_player_id__players__id');

  $$PlayersTableProcessedTableManager? get targetPlayerId {
    final $_column = $_itemColumn<int>('target_player_id');
    if ($_column == null) return null;
    final manager = $$PlayersTableTableManager(
      $_db,
      $_db.players,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_targetPlayerIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$PlayerMediaItemsTableFilterComposer
    extends Composer<_$UserDatabase, $PlayerMediaItemsTable> {
  $$PlayerMediaItemsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<PlayerMediaKind, PlayerMediaKind, String>
  get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<String> get body => $composableBuilder(
    column: $table.body,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get file => $composableBuilder(
    column: $table.file,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<List<String>, List<String>, String>
  get moments => $composableBuilder(
    column: $table.moments,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnWithTypeConverterFilters<Mood?, Mood, String> get mood =>
      $composableBuilder(
        column: $table.mood,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  $$PlayersTableFilterComposer get playerId {
    final $$PlayersTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.playerId,
      referencedTable: $db.players,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PlayersTableFilterComposer(
            $db: $db,
            $table: $db.players,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$PlayerMediaItemsTableFilterComposer get imageId {
    final $$PlayerMediaItemsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.imageId,
      referencedTable: $db.playerMediaItems,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PlayerMediaItemsTableFilterComposer(
            $db: $db,
            $table: $db.playerMediaItems,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$PlayersTableFilterComposer get targetPlayerId {
    final $$PlayersTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.targetPlayerId,
      referencedTable: $db.players,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PlayersTableFilterComposer(
            $db: $db,
            $table: $db.players,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PlayerMediaItemsTableOrderingComposer
    extends Composer<_$UserDatabase, $PlayerMediaItemsTable> {
  $$PlayerMediaItemsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get body => $composableBuilder(
    column: $table.body,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get file => $composableBuilder(
    column: $table.file,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get moments => $composableBuilder(
    column: $table.moments,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get mood => $composableBuilder(
    column: $table.mood,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$PlayersTableOrderingComposer get playerId {
    final $$PlayersTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.playerId,
      referencedTable: $db.players,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PlayersTableOrderingComposer(
            $db: $db,
            $table: $db.players,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$PlayerMediaItemsTableOrderingComposer get imageId {
    final $$PlayerMediaItemsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.imageId,
      referencedTable: $db.playerMediaItems,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PlayerMediaItemsTableOrderingComposer(
            $db: $db,
            $table: $db.playerMediaItems,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$PlayersTableOrderingComposer get targetPlayerId {
    final $$PlayersTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.targetPlayerId,
      referencedTable: $db.players,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PlayersTableOrderingComposer(
            $db: $db,
            $table: $db.players,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PlayerMediaItemsTableAnnotationComposer
    extends Composer<_$UserDatabase, $PlayerMediaItemsTable> {
  $$PlayerMediaItemsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumnWithTypeConverter<PlayerMediaKind, String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<String> get body =>
      $composableBuilder(column: $table.body, builder: (column) => column);

  GeneratedColumn<String> get file =>
      $composableBuilder(column: $table.file, builder: (column) => column);

  GeneratedColumnWithTypeConverter<List<String>, String> get moments =>
      $composableBuilder(column: $table.moments, builder: (column) => column);

  GeneratedColumnWithTypeConverter<Mood?, String> get mood =>
      $composableBuilder(column: $table.mood, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  $$PlayersTableAnnotationComposer get playerId {
    final $$PlayersTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.playerId,
      referencedTable: $db.players,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PlayersTableAnnotationComposer(
            $db: $db,
            $table: $db.players,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$PlayerMediaItemsTableAnnotationComposer get imageId {
    final $$PlayerMediaItemsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.imageId,
      referencedTable: $db.playerMediaItems,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PlayerMediaItemsTableAnnotationComposer(
            $db: $db,
            $table: $db.playerMediaItems,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$PlayersTableAnnotationComposer get targetPlayerId {
    final $$PlayersTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.targetPlayerId,
      referencedTable: $db.players,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PlayersTableAnnotationComposer(
            $db: $db,
            $table: $db.players,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PlayerMediaItemsTableTableManager
    extends
        RootTableManager<
          _$UserDatabase,
          $PlayerMediaItemsTable,
          PlayerMedia,
          $$PlayerMediaItemsTableFilterComposer,
          $$PlayerMediaItemsTableOrderingComposer,
          $$PlayerMediaItemsTableAnnotationComposer,
          $$PlayerMediaItemsTableCreateCompanionBuilder,
          $$PlayerMediaItemsTableUpdateCompanionBuilder,
          (PlayerMedia, $$PlayerMediaItemsTableReferences),
          PlayerMedia,
          PrefetchHooks Function({
            bool playerId,
            bool imageId,
            bool targetPlayerId,
          })
        > {
  $$PlayerMediaItemsTableTableManager(
    _$UserDatabase db,
    $PlayerMediaItemsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PlayerMediaItemsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PlayerMediaItemsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PlayerMediaItemsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> playerId = const Value.absent(),
                Value<PlayerMediaKind> kind = const Value.absent(),
                Value<String?> body = const Value.absent(),
                Value<String?> file = const Value.absent(),
                Value<int?> imageId = const Value.absent(),
                Value<List<String>> moments = const Value.absent(),
                Value<Mood?> mood = const Value.absent(),
                Value<int?> targetPlayerId = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => PlayerMediaItemsCompanion(
                id: id,
                playerId: playerId,
                kind: kind,
                body: body,
                file: file,
                imageId: imageId,
                moments: moments,
                mood: mood,
                targetPlayerId: targetPlayerId,
                createdAt: createdAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int playerId,
                required PlayerMediaKind kind,
                Value<String?> body = const Value.absent(),
                Value<String?> file = const Value.absent(),
                Value<int?> imageId = const Value.absent(),
                Value<List<String>> moments = const Value.absent(),
                Value<Mood?> mood = const Value.absent(),
                Value<int?> targetPlayerId = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => PlayerMediaItemsCompanion.insert(
                id: id,
                playerId: playerId,
                kind: kind,
                body: body,
                file: file,
                imageId: imageId,
                moments: moments,
                mood: mood,
                targetPlayerId: targetPlayerId,
                createdAt: createdAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$PlayerMediaItemsTable, PlayerMedia>(table),
                  $$PlayerMediaItemsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({playerId = false, imageId = false, targetPlayerId = false}) {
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
                        if (playerId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.playerId,
                            referencedTable: $$PlayerMediaItemsTableReferences
                                ._playerIdTable(db),
                            referencedColumn: $$PlayerMediaItemsTableReferences
                                ._playerIdTable(db)
                                .id,
                          ) as T;
                        }
                        if (imageId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.imageId,
                            referencedTable: $$PlayerMediaItemsTableReferences
                                ._imageIdTable(db),
                            referencedColumn: $$PlayerMediaItemsTableReferences
                                ._imageIdTable(db)
                                .id,
                          ) as T;
                        }
                        if (targetPlayerId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.targetPlayerId,
                            referencedTable: $$PlayerMediaItemsTableReferences
                                ._targetPlayerIdTable(db),
                            referencedColumn: $$PlayerMediaItemsTableReferences
                                ._targetPlayerIdTable(db)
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

typedef $$PlayerMediaItemsTableProcessedTableManager =
    ProcessedTableManager<
      _$UserDatabase,
      $PlayerMediaItemsTable,
      PlayerMedia,
      $$PlayerMediaItemsTableFilterComposer,
      $$PlayerMediaItemsTableOrderingComposer,
      $$PlayerMediaItemsTableAnnotationComposer,
      $$PlayerMediaItemsTableCreateCompanionBuilder,
      $$PlayerMediaItemsTableUpdateCompanionBuilder,
      (PlayerMedia, $$PlayerMediaItemsTableReferences),
      PlayerMedia,
      PrefetchHooks Function({bool playerId, bool imageId, bool targetPlayerId})
    >;

class $UserDatabaseManager {
  final _$UserDatabase _db;
  $UserDatabaseManager(this._db);
  $$ListsTableTableManager get lists =>
      $$ListsTableTableManager(_db, _db.lists);
  $$ListItemsTableTableManager get listItems =>
      $$ListItemsTableTableManager(_db, _db.listItems);
  $$DeckFoldersTableTableManager get deckFolders =>
      $$DeckFoldersTableTableManager(_db, _db.deckFolders);
  $$DecksTableTableManager get decks =>
      $$DecksTableTableManager(_db, _db.decks);
  $$DeckCardsTableTableManager get deckCards =>
      $$DeckCardsTableTableManager(_db, _db.deckCards);
  $$DeckTagsTableTableManager get deckTags =>
      $$DeckTagsTableTableManager(_db, _db.deckTags);
  $$PlayersTableTableManager get players =>
      $$PlayersTableTableManager(_db, _db.players);
  $$PlayerDecksTableTableManager get playerDecks =>
      $$PlayerDecksTableTableManager(_db, _db.playerDecks);
  $$PlayerMediaItemsTableTableManager get playerMediaItems =>
      $$PlayerMediaItemsTableTableManager(_db, _db.playerMediaItems);
}
