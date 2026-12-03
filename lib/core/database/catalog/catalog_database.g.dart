// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'catalog_database.dart';

// ignore_for_file: type=lint
class Meta extends Table with TableInfo<Meta, CatalogMetaEntry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  Meta(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _keyMeta = const VerificationMeta('key');
  late final GeneratedColumn<String> key = GeneratedColumn<String>(
    'key',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: 'PRIMARY KEY',
  );
  static const VerificationMeta _valueMeta = const VerificationMeta('value');
  late final GeneratedColumn<String> value = GeneratedColumn<String>(
    'value',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  @override
  List<GeneratedColumn> get $columns => [key, value];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'meta';
  @override
  VerificationContext validateIntegrity(
    Insertable<CatalogMetaEntry> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('key')) {
      context.handle(
        _keyMeta,
        key.isAcceptableOrUnknown(data['key']!, _keyMeta),
      );
    }
    if (data.containsKey('value')) {
      context.handle(
        _valueMeta,
        value.isAcceptableOrUnknown(data['value']!, _valueMeta),
      );
    } else if (isInserting) {
      context.missing(_valueMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {key};
  @override
  CatalogMetaEntry map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CatalogMetaEntry(
      key: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}key'],
      ),
      value: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}value'],
      )!,
    );
  }

  @override
  Meta createAlias(String alias) {
    return Meta(attachedDatabase, alias);
  }

  @override
  bool get withoutRowId => true;
  @override
  bool get dontWriteConstraints => true;
}

class CatalogMetaEntry extends DataClass
    implements Insertable<CatalogMetaEntry> {
  final String? key;
  final String value;
  const CatalogMetaEntry({this.key, required this.value});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (!nullToAbsent || key != null) {
      map['key'] = Variable<String>(key);
    }
    map['value'] = Variable<String>(value);
    return map;
  }

  MetaCompanion toCompanion(bool nullToAbsent) {
    return MetaCompanion(
      key: key == null && nullToAbsent ? const Value.absent() : Value(key),
      value: Value(value),
    );
  }

  factory CatalogMetaEntry.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CatalogMetaEntry(
      key: serializer.fromJson<String?>(json['key']),
      value: serializer.fromJson<String>(json['value']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'key': serializer.toJson<String?>(key),
      'value': serializer.toJson<String>(value),
    };
  }

  CatalogMetaEntry copyWith({
    Value<String?> key = const Value.absent(),
    String? value,
  }) => CatalogMetaEntry(
    key: key.present ? key.value : this.key,
    value: value ?? this.value,
  );
  CatalogMetaEntry copyWithCompanion(MetaCompanion data) {
    return CatalogMetaEntry(
      key: data.key.present ? data.key.value : this.key,
      value: data.value.present ? data.value.value : this.value,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CatalogMetaEntry(')
          ..write('key: $key, ')
          ..write('value: $value')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(key, value);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CatalogMetaEntry &&
          other.key == this.key &&
          other.value == this.value);
}

class MetaCompanion extends UpdateCompanion<CatalogMetaEntry> {
  final Value<String?> key;
  final Value<String> value;
  const MetaCompanion({
    this.key = const Value.absent(),
    this.value = const Value.absent(),
  });
  MetaCompanion.insert({this.key = const Value.absent(), required String value})
    : value = Value(value);
  static Insertable<CatalogMetaEntry> custom({
    Expression<String>? key,
    Expression<String>? value,
  }) {
    return RawValuesInsertable({
      if (key != null) 'key': key,
      if (value != null) 'value': value,
    });
  }

  MetaCompanion copyWith({Value<String?>? key, Value<String>? value}) {
    return MetaCompanion(key: key ?? this.key, value: value ?? this.value);
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (key.present) {
      map['key'] = Variable<String>(key.value);
    }
    if (value.present) {
      map['value'] = Variable<String>(value.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MetaCompanion(')
          ..write('key: $key, ')
          ..write('value: $value')
          ..write(')'))
        .toString();
  }
}

class Sets extends Table with TableInfo<Sets, CardSet> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  Sets(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _codeMeta = const VerificationMeta('code');
  late final GeneratedColumn<String> code = GeneratedColumn<String>(
    'code',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: 'PRIMARY KEY',
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _setTypeMeta = const VerificationMeta(
    'setType',
  );
  late final GeneratedColumn<String> setType = GeneratedColumn<String>(
    'set_type',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _releasedAtMeta = const VerificationMeta(
    'releasedAt',
  );
  late final GeneratedColumn<String> releasedAt = GeneratedColumn<String>(
    'released_at',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _cardCountMeta = const VerificationMeta(
    'cardCount',
  );
  late final GeneratedColumn<int> cardCount = GeneratedColumn<int>(
    'card_count',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _iconSvgUriMeta = const VerificationMeta(
    'iconSvgUri',
  );
  late final GeneratedColumn<String> iconSvgUri = GeneratedColumn<String>(
    'icon_svg_uri',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  @override
  List<GeneratedColumn> get $columns => [
    code,
    name,
    setType,
    releasedAt,
    cardCount,
    iconSvgUri,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'sets';
  @override
  VerificationContext validateIntegrity(
    Insertable<CardSet> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('code')) {
      context.handle(
        _codeMeta,
        code.isAcceptableOrUnknown(data['code']!, _codeMeta),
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
    if (data.containsKey('set_type')) {
      context.handle(
        _setTypeMeta,
        setType.isAcceptableOrUnknown(data['set_type']!, _setTypeMeta),
      );
    }
    if (data.containsKey('released_at')) {
      context.handle(
        _releasedAtMeta,
        releasedAt.isAcceptableOrUnknown(data['released_at']!, _releasedAtMeta),
      );
    }
    if (data.containsKey('card_count')) {
      context.handle(
        _cardCountMeta,
        cardCount.isAcceptableOrUnknown(data['card_count']!, _cardCountMeta),
      );
    }
    if (data.containsKey('icon_svg_uri')) {
      context.handle(
        _iconSvgUriMeta,
        iconSvgUri.isAcceptableOrUnknown(
          data['icon_svg_uri']!,
          _iconSvgUriMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {code};
  @override
  CardSet map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CardSet(
      code: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}code'],
      ),
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      setType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}set_type'],
      ),
      releasedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}released_at'],
      ),
      cardCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}card_count'],
      ),
      iconSvgUri: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}icon_svg_uri'],
      ),
    );
  }

  @override
  Sets createAlias(String alias) {
    return Sets(attachedDatabase, alias);
  }

  @override
  bool get withoutRowId => true;
  @override
  bool get dontWriteConstraints => true;
}

class CardSet extends DataClass implements Insertable<CardSet> {
  final String? code;
  final String name;
  final String? setType;
  final String? releasedAt;
  final int? cardCount;
  final String? iconSvgUri;
  const CardSet({
    this.code,
    required this.name,
    this.setType,
    this.releasedAt,
    this.cardCount,
    this.iconSvgUri,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (!nullToAbsent || code != null) {
      map['code'] = Variable<String>(code);
    }
    map['name'] = Variable<String>(name);
    if (!nullToAbsent || setType != null) {
      map['set_type'] = Variable<String>(setType);
    }
    if (!nullToAbsent || releasedAt != null) {
      map['released_at'] = Variable<String>(releasedAt);
    }
    if (!nullToAbsent || cardCount != null) {
      map['card_count'] = Variable<int>(cardCount);
    }
    if (!nullToAbsent || iconSvgUri != null) {
      map['icon_svg_uri'] = Variable<String>(iconSvgUri);
    }
    return map;
  }

  SetsCompanion toCompanion(bool nullToAbsent) {
    return SetsCompanion(
      code: code == null && nullToAbsent ? const Value.absent() : Value(code),
      name: Value(name),
      setType: setType == null && nullToAbsent
          ? const Value.absent()
          : Value(setType),
      releasedAt: releasedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(releasedAt),
      cardCount: cardCount == null && nullToAbsent
          ? const Value.absent()
          : Value(cardCount),
      iconSvgUri: iconSvgUri == null && nullToAbsent
          ? const Value.absent()
          : Value(iconSvgUri),
    );
  }

  factory CardSet.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CardSet(
      code: serializer.fromJson<String?>(json['code']),
      name: serializer.fromJson<String>(json['name']),
      setType: serializer.fromJson<String?>(json['set_type']),
      releasedAt: serializer.fromJson<String?>(json['released_at']),
      cardCount: serializer.fromJson<int?>(json['card_count']),
      iconSvgUri: serializer.fromJson<String?>(json['icon_svg_uri']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'code': serializer.toJson<String?>(code),
      'name': serializer.toJson<String>(name),
      'set_type': serializer.toJson<String?>(setType),
      'released_at': serializer.toJson<String?>(releasedAt),
      'card_count': serializer.toJson<int?>(cardCount),
      'icon_svg_uri': serializer.toJson<String?>(iconSvgUri),
    };
  }

  CardSet copyWith({
    Value<String?> code = const Value.absent(),
    String? name,
    Value<String?> setType = const Value.absent(),
    Value<String?> releasedAt = const Value.absent(),
    Value<int?> cardCount = const Value.absent(),
    Value<String?> iconSvgUri = const Value.absent(),
  }) => CardSet(
    code: code.present ? code.value : this.code,
    name: name ?? this.name,
    setType: setType.present ? setType.value : this.setType,
    releasedAt: releasedAt.present ? releasedAt.value : this.releasedAt,
    cardCount: cardCount.present ? cardCount.value : this.cardCount,
    iconSvgUri: iconSvgUri.present ? iconSvgUri.value : this.iconSvgUri,
  );
  CardSet copyWithCompanion(SetsCompanion data) {
    return CardSet(
      code: data.code.present ? data.code.value : this.code,
      name: data.name.present ? data.name.value : this.name,
      setType: data.setType.present ? data.setType.value : this.setType,
      releasedAt: data.releasedAt.present
          ? data.releasedAt.value
          : this.releasedAt,
      cardCount: data.cardCount.present ? data.cardCount.value : this.cardCount,
      iconSvgUri: data.iconSvgUri.present
          ? data.iconSvgUri.value
          : this.iconSvgUri,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CardSet(')
          ..write('code: $code, ')
          ..write('name: $name, ')
          ..write('setType: $setType, ')
          ..write('releasedAt: $releasedAt, ')
          ..write('cardCount: $cardCount, ')
          ..write('iconSvgUri: $iconSvgUri')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(code, name, setType, releasedAt, cardCount, iconSvgUri);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CardSet &&
          other.code == this.code &&
          other.name == this.name &&
          other.setType == this.setType &&
          other.releasedAt == this.releasedAt &&
          other.cardCount == this.cardCount &&
          other.iconSvgUri == this.iconSvgUri);
}

class SetsCompanion extends UpdateCompanion<CardSet> {
  final Value<String?> code;
  final Value<String> name;
  final Value<String?> setType;
  final Value<String?> releasedAt;
  final Value<int?> cardCount;
  final Value<String?> iconSvgUri;
  const SetsCompanion({
    this.code = const Value.absent(),
    this.name = const Value.absent(),
    this.setType = const Value.absent(),
    this.releasedAt = const Value.absent(),
    this.cardCount = const Value.absent(),
    this.iconSvgUri = const Value.absent(),
  });
  SetsCompanion.insert({
    this.code = const Value.absent(),
    required String name,
    this.setType = const Value.absent(),
    this.releasedAt = const Value.absent(),
    this.cardCount = const Value.absent(),
    this.iconSvgUri = const Value.absent(),
  }) : name = Value(name);
  static Insertable<CardSet> custom({
    Expression<String>? code,
    Expression<String>? name,
    Expression<String>? setType,
    Expression<String>? releasedAt,
    Expression<int>? cardCount,
    Expression<String>? iconSvgUri,
  }) {
    return RawValuesInsertable({
      if (code != null) 'code': code,
      if (name != null) 'name': name,
      if (setType != null) 'set_type': setType,
      if (releasedAt != null) 'released_at': releasedAt,
      if (cardCount != null) 'card_count': cardCount,
      if (iconSvgUri != null) 'icon_svg_uri': iconSvgUri,
    });
  }

  SetsCompanion copyWith({
    Value<String?>? code,
    Value<String>? name,
    Value<String?>? setType,
    Value<String?>? releasedAt,
    Value<int?>? cardCount,
    Value<String?>? iconSvgUri,
  }) {
    return SetsCompanion(
      code: code ?? this.code,
      name: name ?? this.name,
      setType: setType ?? this.setType,
      releasedAt: releasedAt ?? this.releasedAt,
      cardCount: cardCount ?? this.cardCount,
      iconSvgUri: iconSvgUri ?? this.iconSvgUri,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (code.present) {
      map['code'] = Variable<String>(code.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (setType.present) {
      map['set_type'] = Variable<String>(setType.value);
    }
    if (releasedAt.present) {
      map['released_at'] = Variable<String>(releasedAt.value);
    }
    if (cardCount.present) {
      map['card_count'] = Variable<int>(cardCount.value);
    }
    if (iconSvgUri.present) {
      map['icon_svg_uri'] = Variable<String>(iconSvgUri.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SetsCompanion(')
          ..write('code: $code, ')
          ..write('name: $name, ')
          ..write('setType: $setType, ')
          ..write('releasedAt: $releasedAt, ')
          ..write('cardCount: $cardCount, ')
          ..write('iconSvgUri: $iconSvgUri')
          ..write(')'))
        .toString();
  }
}

class OracleCards extends Table with TableInfo<OracleCards, OracleCard> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  OracleCards(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: 'PRIMARY KEY',
  );
  static const VerificationMeta _oracleUuidMeta = const VerificationMeta(
    'oracleUuid',
  );
  late final GeneratedColumn<String> oracleUuid = GeneratedColumn<String>(
    'oracle_uuid',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL UNIQUE',
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL COLLATE NOCASE',
  );
  static const VerificationMeta _layoutMeta = const VerificationMeta('layout');
  late final GeneratedColumn<String> layout = GeneratedColumn<String>(
    'layout',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _manaCostMeta = const VerificationMeta(
    'manaCost',
  );
  late final GeneratedColumn<String> manaCost = GeneratedColumn<String>(
    'mana_cost',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _cmcMeta = const VerificationMeta('cmc');
  late final GeneratedColumn<double> cmc = GeneratedColumn<double>(
    'cmc',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    $customConstraints: 'NOT NULL DEFAULT 0',
    defaultValue: const CustomExpression('0'),
  );
  static const VerificationMeta _typeLineMeta = const VerificationMeta(
    'typeLine',
  );
  late final GeneratedColumn<String> typeLine = GeneratedColumn<String>(
    'type_line',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: 'NOT NULL DEFAULT \'\'',
    defaultValue: const CustomExpression('\'\''),
  );
  static const VerificationMeta _oracleTextMeta = const VerificationMeta(
    'oracleText',
  );
  late final GeneratedColumn<String> oracleText = GeneratedColumn<String>(
    'oracle_text',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _powerMeta = const VerificationMeta('power');
  late final GeneratedColumn<String> power = GeneratedColumn<String>(
    'power',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _toughnessMeta = const VerificationMeta(
    'toughness',
  );
  late final GeneratedColumn<String> toughness = GeneratedColumn<String>(
    'toughness',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _loyaltyMeta = const VerificationMeta(
    'loyalty',
  );
  late final GeneratedColumn<String> loyalty = GeneratedColumn<String>(
    'loyalty',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _defenseMeta = const VerificationMeta(
    'defense',
  );
  late final GeneratedColumn<String> defense = GeneratedColumn<String>(
    'defense',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _colorsMeta = const VerificationMeta('colors');
  late final GeneratedColumn<int> colors = GeneratedColumn<int>(
    'colors',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: 'NOT NULL DEFAULT 0',
    defaultValue: const CustomExpression('0'),
  );
  static const VerificationMeta _colorIdentityMeta = const VerificationMeta(
    'colorIdentity',
  );
  late final GeneratedColumn<int> colorIdentity = GeneratedColumn<int>(
    'color_identity',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: 'NOT NULL DEFAULT 0',
    defaultValue: const CustomExpression('0'),
  );
  static const VerificationMeta _keywordsMeta = const VerificationMeta(
    'keywords',
  );
  late final GeneratedColumn<String> keywords = GeneratedColumn<String>(
    'keywords',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _legalMaskMeta = const VerificationMeta(
    'legalMask',
  );
  late final GeneratedColumn<int> legalMask = GeneratedColumn<int>(
    'legal_mask',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: 'NOT NULL DEFAULT 0',
    defaultValue: const CustomExpression('0'),
  );
  static const VerificationMeta _restrictedMaskMeta = const VerificationMeta(
    'restrictedMask',
  );
  late final GeneratedColumn<int> restrictedMask = GeneratedColumn<int>(
    'restricted_mask',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: 'NOT NULL DEFAULT 0',
    defaultValue: const CustomExpression('0'),
  );
  static const VerificationMeta _edhrecRankMeta = const VerificationMeta(
    'edhrecRank',
  );
  late final GeneratedColumn<int> edhrecRank = GeneratedColumn<int>(
    'edhrec_rank',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _isReservedMeta = const VerificationMeta(
    'isReserved',
  );
  late final GeneratedColumn<int> isReserved = GeneratedColumn<int>(
    'is_reserved',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: 'NOT NULL DEFAULT 0',
    defaultValue: const CustomExpression('0'),
  );
  static const VerificationMeta _isGameChangerMeta = const VerificationMeta(
    'isGameChanger',
  );
  late final GeneratedColumn<int> isGameChanger = GeneratedColumn<int>(
    'is_game_changer',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: 'NOT NULL DEFAULT 0',
    defaultValue: const CustomExpression('0'),
  );
  static const VerificationMeta _defaultPrintingIdMeta = const VerificationMeta(
    'defaultPrintingId',
  );
  late final GeneratedColumn<int> defaultPrintingId = GeneratedColumn<int>(
    'default_printing_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _minPriceEurCentsMeta = const VerificationMeta(
    'minPriceEurCents',
  );
  late final GeneratedColumn<int> minPriceEurCents = GeneratedColumn<int>(
    'min_price_eur_cents',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    oracleUuid,
    name,
    layout,
    manaCost,
    cmc,
    typeLine,
    oracleText,
    power,
    toughness,
    loyalty,
    defense,
    colors,
    colorIdentity,
    keywords,
    legalMask,
    restrictedMask,
    edhrecRank,
    isReserved,
    isGameChanger,
    defaultPrintingId,
    minPriceEurCents,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'oracle_cards';
  @override
  VerificationContext validateIntegrity(
    Insertable<OracleCard> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('oracle_uuid')) {
      context.handle(
        _oracleUuidMeta,
        oracleUuid.isAcceptableOrUnknown(data['oracle_uuid']!, _oracleUuidMeta),
      );
    } else if (isInserting) {
      context.missing(_oracleUuidMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('layout')) {
      context.handle(
        _layoutMeta,
        layout.isAcceptableOrUnknown(data['layout']!, _layoutMeta),
      );
    } else if (isInserting) {
      context.missing(_layoutMeta);
    }
    if (data.containsKey('mana_cost')) {
      context.handle(
        _manaCostMeta,
        manaCost.isAcceptableOrUnknown(data['mana_cost']!, _manaCostMeta),
      );
    }
    if (data.containsKey('cmc')) {
      context.handle(
        _cmcMeta,
        cmc.isAcceptableOrUnknown(data['cmc']!, _cmcMeta),
      );
    }
    if (data.containsKey('type_line')) {
      context.handle(
        _typeLineMeta,
        typeLine.isAcceptableOrUnknown(data['type_line']!, _typeLineMeta),
      );
    }
    if (data.containsKey('oracle_text')) {
      context.handle(
        _oracleTextMeta,
        oracleText.isAcceptableOrUnknown(data['oracle_text']!, _oracleTextMeta),
      );
    }
    if (data.containsKey('power')) {
      context.handle(
        _powerMeta,
        power.isAcceptableOrUnknown(data['power']!, _powerMeta),
      );
    }
    if (data.containsKey('toughness')) {
      context.handle(
        _toughnessMeta,
        toughness.isAcceptableOrUnknown(data['toughness']!, _toughnessMeta),
      );
    }
    if (data.containsKey('loyalty')) {
      context.handle(
        _loyaltyMeta,
        loyalty.isAcceptableOrUnknown(data['loyalty']!, _loyaltyMeta),
      );
    }
    if (data.containsKey('defense')) {
      context.handle(
        _defenseMeta,
        defense.isAcceptableOrUnknown(data['defense']!, _defenseMeta),
      );
    }
    if (data.containsKey('colors')) {
      context.handle(
        _colorsMeta,
        colors.isAcceptableOrUnknown(data['colors']!, _colorsMeta),
      );
    }
    if (data.containsKey('color_identity')) {
      context.handle(
        _colorIdentityMeta,
        colorIdentity.isAcceptableOrUnknown(
          data['color_identity']!,
          _colorIdentityMeta,
        ),
      );
    }
    if (data.containsKey('keywords')) {
      context.handle(
        _keywordsMeta,
        keywords.isAcceptableOrUnknown(data['keywords']!, _keywordsMeta),
      );
    }
    if (data.containsKey('legal_mask')) {
      context.handle(
        _legalMaskMeta,
        legalMask.isAcceptableOrUnknown(data['legal_mask']!, _legalMaskMeta),
      );
    }
    if (data.containsKey('restricted_mask')) {
      context.handle(
        _restrictedMaskMeta,
        restrictedMask.isAcceptableOrUnknown(
          data['restricted_mask']!,
          _restrictedMaskMeta,
        ),
      );
    }
    if (data.containsKey('edhrec_rank')) {
      context.handle(
        _edhrecRankMeta,
        edhrecRank.isAcceptableOrUnknown(data['edhrec_rank']!, _edhrecRankMeta),
      );
    }
    if (data.containsKey('is_reserved')) {
      context.handle(
        _isReservedMeta,
        isReserved.isAcceptableOrUnknown(data['is_reserved']!, _isReservedMeta),
      );
    }
    if (data.containsKey('is_game_changer')) {
      context.handle(
        _isGameChangerMeta,
        isGameChanger.isAcceptableOrUnknown(
          data['is_game_changer']!,
          _isGameChangerMeta,
        ),
      );
    }
    if (data.containsKey('default_printing_id')) {
      context.handle(
        _defaultPrintingIdMeta,
        defaultPrintingId.isAcceptableOrUnknown(
          data['default_printing_id']!,
          _defaultPrintingIdMeta,
        ),
      );
    }
    if (data.containsKey('min_price_eur_cents')) {
      context.handle(
        _minPriceEurCentsMeta,
        minPriceEurCents.isAcceptableOrUnknown(
          data['min_price_eur_cents']!,
          _minPriceEurCentsMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  OracleCard map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return OracleCard(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      oracleUuid: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}oracle_uuid'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      layout: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}layout'],
      )!,
      manaCost: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}mana_cost'],
      ),
      cmc: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}cmc'],
      )!,
      typeLine: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}type_line'],
      )!,
      oracleText: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}oracle_text'],
      ),
      power: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}power'],
      ),
      toughness: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}toughness'],
      ),
      loyalty: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}loyalty'],
      ),
      defense: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}defense'],
      ),
      colors: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}colors'],
      )!,
      colorIdentity: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}color_identity'],
      )!,
      keywords: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}keywords'],
      ),
      legalMask: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}legal_mask'],
      )!,
      restrictedMask: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}restricted_mask'],
      )!,
      edhrecRank: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}edhrec_rank'],
      ),
      isReserved: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}is_reserved'],
      )!,
      isGameChanger: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}is_game_changer'],
      )!,
      defaultPrintingId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}default_printing_id'],
      ),
      minPriceEurCents: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}min_price_eur_cents'],
      ),
    );
  }

  @override
  OracleCards createAlias(String alias) {
    return OracleCards(attachedDatabase, alias);
  }

  @override
  bool get dontWriteConstraints => true;
}

class OracleCard extends DataClass implements Insertable<OracleCard> {
  final int id;
  final String oracleUuid;
  final String name;
  final String layout;
  final String? manaCost;
  final double cmc;
  final String typeLine;
  final String? oracleText;
  final String? power;
  final String? toughness;
  final String? loyalty;
  final String? defense;
  final int colors;
  final int colorIdentity;
  final String? keywords;
  final int legalMask;
  final int restrictedMask;
  final int? edhrecRank;
  final int isReserved;
  final int isGameChanger;
  final int? defaultPrintingId;
  final int? minPriceEurCents;
  const OracleCard({
    required this.id,
    required this.oracleUuid,
    required this.name,
    required this.layout,
    this.manaCost,
    required this.cmc,
    required this.typeLine,
    this.oracleText,
    this.power,
    this.toughness,
    this.loyalty,
    this.defense,
    required this.colors,
    required this.colorIdentity,
    this.keywords,
    required this.legalMask,
    required this.restrictedMask,
    this.edhrecRank,
    required this.isReserved,
    required this.isGameChanger,
    this.defaultPrintingId,
    this.minPriceEurCents,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['oracle_uuid'] = Variable<String>(oracleUuid);
    map['name'] = Variable<String>(name);
    map['layout'] = Variable<String>(layout);
    if (!nullToAbsent || manaCost != null) {
      map['mana_cost'] = Variable<String>(manaCost);
    }
    map['cmc'] = Variable<double>(cmc);
    map['type_line'] = Variable<String>(typeLine);
    if (!nullToAbsent || oracleText != null) {
      map['oracle_text'] = Variable<String>(oracleText);
    }
    if (!nullToAbsent || power != null) {
      map['power'] = Variable<String>(power);
    }
    if (!nullToAbsent || toughness != null) {
      map['toughness'] = Variable<String>(toughness);
    }
    if (!nullToAbsent || loyalty != null) {
      map['loyalty'] = Variable<String>(loyalty);
    }
    if (!nullToAbsent || defense != null) {
      map['defense'] = Variable<String>(defense);
    }
    map['colors'] = Variable<int>(colors);
    map['color_identity'] = Variable<int>(colorIdentity);
    if (!nullToAbsent || keywords != null) {
      map['keywords'] = Variable<String>(keywords);
    }
    map['legal_mask'] = Variable<int>(legalMask);
    map['restricted_mask'] = Variable<int>(restrictedMask);
    if (!nullToAbsent || edhrecRank != null) {
      map['edhrec_rank'] = Variable<int>(edhrecRank);
    }
    map['is_reserved'] = Variable<int>(isReserved);
    map['is_game_changer'] = Variable<int>(isGameChanger);
    if (!nullToAbsent || defaultPrintingId != null) {
      map['default_printing_id'] = Variable<int>(defaultPrintingId);
    }
    if (!nullToAbsent || minPriceEurCents != null) {
      map['min_price_eur_cents'] = Variable<int>(minPriceEurCents);
    }
    return map;
  }

  OracleCardsCompanion toCompanion(bool nullToAbsent) {
    return OracleCardsCompanion(
      id: Value(id),
      oracleUuid: Value(oracleUuid),
      name: Value(name),
      layout: Value(layout),
      manaCost: manaCost == null && nullToAbsent
          ? const Value.absent()
          : Value(manaCost),
      cmc: Value(cmc),
      typeLine: Value(typeLine),
      oracleText: oracleText == null && nullToAbsent
          ? const Value.absent()
          : Value(oracleText),
      power: power == null && nullToAbsent
          ? const Value.absent()
          : Value(power),
      toughness: toughness == null && nullToAbsent
          ? const Value.absent()
          : Value(toughness),
      loyalty: loyalty == null && nullToAbsent
          ? const Value.absent()
          : Value(loyalty),
      defense: defense == null && nullToAbsent
          ? const Value.absent()
          : Value(defense),
      colors: Value(colors),
      colorIdentity: Value(colorIdentity),
      keywords: keywords == null && nullToAbsent
          ? const Value.absent()
          : Value(keywords),
      legalMask: Value(legalMask),
      restrictedMask: Value(restrictedMask),
      edhrecRank: edhrecRank == null && nullToAbsent
          ? const Value.absent()
          : Value(edhrecRank),
      isReserved: Value(isReserved),
      isGameChanger: Value(isGameChanger),
      defaultPrintingId: defaultPrintingId == null && nullToAbsent
          ? const Value.absent()
          : Value(defaultPrintingId),
      minPriceEurCents: minPriceEurCents == null && nullToAbsent
          ? const Value.absent()
          : Value(minPriceEurCents),
    );
  }

  factory OracleCard.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return OracleCard(
      id: serializer.fromJson<int>(json['id']),
      oracleUuid: serializer.fromJson<String>(json['oracle_uuid']),
      name: serializer.fromJson<String>(json['name']),
      layout: serializer.fromJson<String>(json['layout']),
      manaCost: serializer.fromJson<String?>(json['mana_cost']),
      cmc: serializer.fromJson<double>(json['cmc']),
      typeLine: serializer.fromJson<String>(json['type_line']),
      oracleText: serializer.fromJson<String?>(json['oracle_text']),
      power: serializer.fromJson<String?>(json['power']),
      toughness: serializer.fromJson<String?>(json['toughness']),
      loyalty: serializer.fromJson<String?>(json['loyalty']),
      defense: serializer.fromJson<String?>(json['defense']),
      colors: serializer.fromJson<int>(json['colors']),
      colorIdentity: serializer.fromJson<int>(json['color_identity']),
      keywords: serializer.fromJson<String?>(json['keywords']),
      legalMask: serializer.fromJson<int>(json['legal_mask']),
      restrictedMask: serializer.fromJson<int>(json['restricted_mask']),
      edhrecRank: serializer.fromJson<int?>(json['edhrec_rank']),
      isReserved: serializer.fromJson<int>(json['is_reserved']),
      isGameChanger: serializer.fromJson<int>(json['is_game_changer']),
      defaultPrintingId: serializer.fromJson<int?>(json['default_printing_id']),
      minPriceEurCents: serializer.fromJson<int?>(json['min_price_eur_cents']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'oracle_uuid': serializer.toJson<String>(oracleUuid),
      'name': serializer.toJson<String>(name),
      'layout': serializer.toJson<String>(layout),
      'mana_cost': serializer.toJson<String?>(manaCost),
      'cmc': serializer.toJson<double>(cmc),
      'type_line': serializer.toJson<String>(typeLine),
      'oracle_text': serializer.toJson<String?>(oracleText),
      'power': serializer.toJson<String?>(power),
      'toughness': serializer.toJson<String?>(toughness),
      'loyalty': serializer.toJson<String?>(loyalty),
      'defense': serializer.toJson<String?>(defense),
      'colors': serializer.toJson<int>(colors),
      'color_identity': serializer.toJson<int>(colorIdentity),
      'keywords': serializer.toJson<String?>(keywords),
      'legal_mask': serializer.toJson<int>(legalMask),
      'restricted_mask': serializer.toJson<int>(restrictedMask),
      'edhrec_rank': serializer.toJson<int?>(edhrecRank),
      'is_reserved': serializer.toJson<int>(isReserved),
      'is_game_changer': serializer.toJson<int>(isGameChanger),
      'default_printing_id': serializer.toJson<int?>(defaultPrintingId),
      'min_price_eur_cents': serializer.toJson<int?>(minPriceEurCents),
    };
  }

  OracleCard copyWith({
    int? id,
    String? oracleUuid,
    String? name,
    String? layout,
    Value<String?> manaCost = const Value.absent(),
    double? cmc,
    String? typeLine,
    Value<String?> oracleText = const Value.absent(),
    Value<String?> power = const Value.absent(),
    Value<String?> toughness = const Value.absent(),
    Value<String?> loyalty = const Value.absent(),
    Value<String?> defense = const Value.absent(),
    int? colors,
    int? colorIdentity,
    Value<String?> keywords = const Value.absent(),
    int? legalMask,
    int? restrictedMask,
    Value<int?> edhrecRank = const Value.absent(),
    int? isReserved,
    int? isGameChanger,
    Value<int?> defaultPrintingId = const Value.absent(),
    Value<int?> minPriceEurCents = const Value.absent(),
  }) => OracleCard(
    id: id ?? this.id,
    oracleUuid: oracleUuid ?? this.oracleUuid,
    name: name ?? this.name,
    layout: layout ?? this.layout,
    manaCost: manaCost.present ? manaCost.value : this.manaCost,
    cmc: cmc ?? this.cmc,
    typeLine: typeLine ?? this.typeLine,
    oracleText: oracleText.present ? oracleText.value : this.oracleText,
    power: power.present ? power.value : this.power,
    toughness: toughness.present ? toughness.value : this.toughness,
    loyalty: loyalty.present ? loyalty.value : this.loyalty,
    defense: defense.present ? defense.value : this.defense,
    colors: colors ?? this.colors,
    colorIdentity: colorIdentity ?? this.colorIdentity,
    keywords: keywords.present ? keywords.value : this.keywords,
    legalMask: legalMask ?? this.legalMask,
    restrictedMask: restrictedMask ?? this.restrictedMask,
    edhrecRank: edhrecRank.present ? edhrecRank.value : this.edhrecRank,
    isReserved: isReserved ?? this.isReserved,
    isGameChanger: isGameChanger ?? this.isGameChanger,
    defaultPrintingId: defaultPrintingId.present
        ? defaultPrintingId.value
        : this.defaultPrintingId,
    minPriceEurCents: minPriceEurCents.present
        ? minPriceEurCents.value
        : this.minPriceEurCents,
  );
  OracleCard copyWithCompanion(OracleCardsCompanion data) {
    return OracleCard(
      id: data.id.present ? data.id.value : this.id,
      oracleUuid: data.oracleUuid.present
          ? data.oracleUuid.value
          : this.oracleUuid,
      name: data.name.present ? data.name.value : this.name,
      layout: data.layout.present ? data.layout.value : this.layout,
      manaCost: data.manaCost.present ? data.manaCost.value : this.manaCost,
      cmc: data.cmc.present ? data.cmc.value : this.cmc,
      typeLine: data.typeLine.present ? data.typeLine.value : this.typeLine,
      oracleText: data.oracleText.present
          ? data.oracleText.value
          : this.oracleText,
      power: data.power.present ? data.power.value : this.power,
      toughness: data.toughness.present ? data.toughness.value : this.toughness,
      loyalty: data.loyalty.present ? data.loyalty.value : this.loyalty,
      defense: data.defense.present ? data.defense.value : this.defense,
      colors: data.colors.present ? data.colors.value : this.colors,
      colorIdentity: data.colorIdentity.present
          ? data.colorIdentity.value
          : this.colorIdentity,
      keywords: data.keywords.present ? data.keywords.value : this.keywords,
      legalMask: data.legalMask.present ? data.legalMask.value : this.legalMask,
      restrictedMask: data.restrictedMask.present
          ? data.restrictedMask.value
          : this.restrictedMask,
      edhrecRank: data.edhrecRank.present
          ? data.edhrecRank.value
          : this.edhrecRank,
      isReserved: data.isReserved.present
          ? data.isReserved.value
          : this.isReserved,
      isGameChanger: data.isGameChanger.present
          ? data.isGameChanger.value
          : this.isGameChanger,
      defaultPrintingId: data.defaultPrintingId.present
          ? data.defaultPrintingId.value
          : this.defaultPrintingId,
      minPriceEurCents: data.minPriceEurCents.present
          ? data.minPriceEurCents.value
          : this.minPriceEurCents,
    );
  }

  @override
  String toString() {
    return (StringBuffer('OracleCard(')
          ..write('id: $id, ')
          ..write('oracleUuid: $oracleUuid, ')
          ..write('name: $name, ')
          ..write('layout: $layout, ')
          ..write('manaCost: $manaCost, ')
          ..write('cmc: $cmc, ')
          ..write('typeLine: $typeLine, ')
          ..write('oracleText: $oracleText, ')
          ..write('power: $power, ')
          ..write('toughness: $toughness, ')
          ..write('loyalty: $loyalty, ')
          ..write('defense: $defense, ')
          ..write('colors: $colors, ')
          ..write('colorIdentity: $colorIdentity, ')
          ..write('keywords: $keywords, ')
          ..write('legalMask: $legalMask, ')
          ..write('restrictedMask: $restrictedMask, ')
          ..write('edhrecRank: $edhrecRank, ')
          ..write('isReserved: $isReserved, ')
          ..write('isGameChanger: $isGameChanger, ')
          ..write('defaultPrintingId: $defaultPrintingId, ')
          ..write('minPriceEurCents: $minPriceEurCents')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hashAll([
    id,
    oracleUuid,
    name,
    layout,
    manaCost,
    cmc,
    typeLine,
    oracleText,
    power,
    toughness,
    loyalty,
    defense,
    colors,
    colorIdentity,
    keywords,
    legalMask,
    restrictedMask,
    edhrecRank,
    isReserved,
    isGameChanger,
    defaultPrintingId,
    minPriceEurCents,
  ]);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is OracleCard &&
          other.id == this.id &&
          other.oracleUuid == this.oracleUuid &&
          other.name == this.name &&
          other.layout == this.layout &&
          other.manaCost == this.manaCost &&
          other.cmc == this.cmc &&
          other.typeLine == this.typeLine &&
          other.oracleText == this.oracleText &&
          other.power == this.power &&
          other.toughness == this.toughness &&
          other.loyalty == this.loyalty &&
          other.defense == this.defense &&
          other.colors == this.colors &&
          other.colorIdentity == this.colorIdentity &&
          other.keywords == this.keywords &&
          other.legalMask == this.legalMask &&
          other.restrictedMask == this.restrictedMask &&
          other.edhrecRank == this.edhrecRank &&
          other.isReserved == this.isReserved &&
          other.isGameChanger == this.isGameChanger &&
          other.defaultPrintingId == this.defaultPrintingId &&
          other.minPriceEurCents == this.minPriceEurCents);
}

class OracleCardsCompanion extends UpdateCompanion<OracleCard> {
  final Value<int> id;
  final Value<String> oracleUuid;
  final Value<String> name;
  final Value<String> layout;
  final Value<String?> manaCost;
  final Value<double> cmc;
  final Value<String> typeLine;
  final Value<String?> oracleText;
  final Value<String?> power;
  final Value<String?> toughness;
  final Value<String?> loyalty;
  final Value<String?> defense;
  final Value<int> colors;
  final Value<int> colorIdentity;
  final Value<String?> keywords;
  final Value<int> legalMask;
  final Value<int> restrictedMask;
  final Value<int?> edhrecRank;
  final Value<int> isReserved;
  final Value<int> isGameChanger;
  final Value<int?> defaultPrintingId;
  final Value<int?> minPriceEurCents;
  const OracleCardsCompanion({
    this.id = const Value.absent(),
    this.oracleUuid = const Value.absent(),
    this.name = const Value.absent(),
    this.layout = const Value.absent(),
    this.manaCost = const Value.absent(),
    this.cmc = const Value.absent(),
    this.typeLine = const Value.absent(),
    this.oracleText = const Value.absent(),
    this.power = const Value.absent(),
    this.toughness = const Value.absent(),
    this.loyalty = const Value.absent(),
    this.defense = const Value.absent(),
    this.colors = const Value.absent(),
    this.colorIdentity = const Value.absent(),
    this.keywords = const Value.absent(),
    this.legalMask = const Value.absent(),
    this.restrictedMask = const Value.absent(),
    this.edhrecRank = const Value.absent(),
    this.isReserved = const Value.absent(),
    this.isGameChanger = const Value.absent(),
    this.defaultPrintingId = const Value.absent(),
    this.minPriceEurCents = const Value.absent(),
  });
  OracleCardsCompanion.insert({
    this.id = const Value.absent(),
    required String oracleUuid,
    required String name,
    required String layout,
    this.manaCost = const Value.absent(),
    this.cmc = const Value.absent(),
    this.typeLine = const Value.absent(),
    this.oracleText = const Value.absent(),
    this.power = const Value.absent(),
    this.toughness = const Value.absent(),
    this.loyalty = const Value.absent(),
    this.defense = const Value.absent(),
    this.colors = const Value.absent(),
    this.colorIdentity = const Value.absent(),
    this.keywords = const Value.absent(),
    this.legalMask = const Value.absent(),
    this.restrictedMask = const Value.absent(),
    this.edhrecRank = const Value.absent(),
    this.isReserved = const Value.absent(),
    this.isGameChanger = const Value.absent(),
    this.defaultPrintingId = const Value.absent(),
    this.minPriceEurCents = const Value.absent(),
  }) : oracleUuid = Value(oracleUuid),
       name = Value(name),
       layout = Value(layout);
  static Insertable<OracleCard> custom({
    Expression<int>? id,
    Expression<String>? oracleUuid,
    Expression<String>? name,
    Expression<String>? layout,
    Expression<String>? manaCost,
    Expression<double>? cmc,
    Expression<String>? typeLine,
    Expression<String>? oracleText,
    Expression<String>? power,
    Expression<String>? toughness,
    Expression<String>? loyalty,
    Expression<String>? defense,
    Expression<int>? colors,
    Expression<int>? colorIdentity,
    Expression<String>? keywords,
    Expression<int>? legalMask,
    Expression<int>? restrictedMask,
    Expression<int>? edhrecRank,
    Expression<int>? isReserved,
    Expression<int>? isGameChanger,
    Expression<int>? defaultPrintingId,
    Expression<int>? minPriceEurCents,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (oracleUuid != null) 'oracle_uuid': oracleUuid,
      if (name != null) 'name': name,
      if (layout != null) 'layout': layout,
      if (manaCost != null) 'mana_cost': manaCost,
      if (cmc != null) 'cmc': cmc,
      if (typeLine != null) 'type_line': typeLine,
      if (oracleText != null) 'oracle_text': oracleText,
      if (power != null) 'power': power,
      if (toughness != null) 'toughness': toughness,
      if (loyalty != null) 'loyalty': loyalty,
      if (defense != null) 'defense': defense,
      if (colors != null) 'colors': colors,
      if (colorIdentity != null) 'color_identity': colorIdentity,
      if (keywords != null) 'keywords': keywords,
      if (legalMask != null) 'legal_mask': legalMask,
      if (restrictedMask != null) 'restricted_mask': restrictedMask,
      if (edhrecRank != null) 'edhrec_rank': edhrecRank,
      if (isReserved != null) 'is_reserved': isReserved,
      if (isGameChanger != null) 'is_game_changer': isGameChanger,
      if (defaultPrintingId != null) 'default_printing_id': defaultPrintingId,
      if (minPriceEurCents != null) 'min_price_eur_cents': minPriceEurCents,
    });
  }

  OracleCardsCompanion copyWith({
    Value<int>? id,
    Value<String>? oracleUuid,
    Value<String>? name,
    Value<String>? layout,
    Value<String?>? manaCost,
    Value<double>? cmc,
    Value<String>? typeLine,
    Value<String?>? oracleText,
    Value<String?>? power,
    Value<String?>? toughness,
    Value<String?>? loyalty,
    Value<String?>? defense,
    Value<int>? colors,
    Value<int>? colorIdentity,
    Value<String?>? keywords,
    Value<int>? legalMask,
    Value<int>? restrictedMask,
    Value<int?>? edhrecRank,
    Value<int>? isReserved,
    Value<int>? isGameChanger,
    Value<int?>? defaultPrintingId,
    Value<int?>? minPriceEurCents,
  }) {
    return OracleCardsCompanion(
      id: id ?? this.id,
      oracleUuid: oracleUuid ?? this.oracleUuid,
      name: name ?? this.name,
      layout: layout ?? this.layout,
      manaCost: manaCost ?? this.manaCost,
      cmc: cmc ?? this.cmc,
      typeLine: typeLine ?? this.typeLine,
      oracleText: oracleText ?? this.oracleText,
      power: power ?? this.power,
      toughness: toughness ?? this.toughness,
      loyalty: loyalty ?? this.loyalty,
      defense: defense ?? this.defense,
      colors: colors ?? this.colors,
      colorIdentity: colorIdentity ?? this.colorIdentity,
      keywords: keywords ?? this.keywords,
      legalMask: legalMask ?? this.legalMask,
      restrictedMask: restrictedMask ?? this.restrictedMask,
      edhrecRank: edhrecRank ?? this.edhrecRank,
      isReserved: isReserved ?? this.isReserved,
      isGameChanger: isGameChanger ?? this.isGameChanger,
      defaultPrintingId: defaultPrintingId ?? this.defaultPrintingId,
      minPriceEurCents: minPriceEurCents ?? this.minPriceEurCents,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (oracleUuid.present) {
      map['oracle_uuid'] = Variable<String>(oracleUuid.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (layout.present) {
      map['layout'] = Variable<String>(layout.value);
    }
    if (manaCost.present) {
      map['mana_cost'] = Variable<String>(manaCost.value);
    }
    if (cmc.present) {
      map['cmc'] = Variable<double>(cmc.value);
    }
    if (typeLine.present) {
      map['type_line'] = Variable<String>(typeLine.value);
    }
    if (oracleText.present) {
      map['oracle_text'] = Variable<String>(oracleText.value);
    }
    if (power.present) {
      map['power'] = Variable<String>(power.value);
    }
    if (toughness.present) {
      map['toughness'] = Variable<String>(toughness.value);
    }
    if (loyalty.present) {
      map['loyalty'] = Variable<String>(loyalty.value);
    }
    if (defense.present) {
      map['defense'] = Variable<String>(defense.value);
    }
    if (colors.present) {
      map['colors'] = Variable<int>(colors.value);
    }
    if (colorIdentity.present) {
      map['color_identity'] = Variable<int>(colorIdentity.value);
    }
    if (keywords.present) {
      map['keywords'] = Variable<String>(keywords.value);
    }
    if (legalMask.present) {
      map['legal_mask'] = Variable<int>(legalMask.value);
    }
    if (restrictedMask.present) {
      map['restricted_mask'] = Variable<int>(restrictedMask.value);
    }
    if (edhrecRank.present) {
      map['edhrec_rank'] = Variable<int>(edhrecRank.value);
    }
    if (isReserved.present) {
      map['is_reserved'] = Variable<int>(isReserved.value);
    }
    if (isGameChanger.present) {
      map['is_game_changer'] = Variable<int>(isGameChanger.value);
    }
    if (defaultPrintingId.present) {
      map['default_printing_id'] = Variable<int>(defaultPrintingId.value);
    }
    if (minPriceEurCents.present) {
      map['min_price_eur_cents'] = Variable<int>(minPriceEurCents.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('OracleCardsCompanion(')
          ..write('id: $id, ')
          ..write('oracleUuid: $oracleUuid, ')
          ..write('name: $name, ')
          ..write('layout: $layout, ')
          ..write('manaCost: $manaCost, ')
          ..write('cmc: $cmc, ')
          ..write('typeLine: $typeLine, ')
          ..write('oracleText: $oracleText, ')
          ..write('power: $power, ')
          ..write('toughness: $toughness, ')
          ..write('loyalty: $loyalty, ')
          ..write('defense: $defense, ')
          ..write('colors: $colors, ')
          ..write('colorIdentity: $colorIdentity, ')
          ..write('keywords: $keywords, ')
          ..write('legalMask: $legalMask, ')
          ..write('restrictedMask: $restrictedMask, ')
          ..write('edhrecRank: $edhrecRank, ')
          ..write('isReserved: $isReserved, ')
          ..write('isGameChanger: $isGameChanger, ')
          ..write('defaultPrintingId: $defaultPrintingId, ')
          ..write('minPriceEurCents: $minPriceEurCents')
          ..write(')'))
        .toString();
  }
}

class CardFaces extends Table with TableInfo<CardFaces, CardFace> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  CardFaces(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _oracleIdMeta = const VerificationMeta(
    'oracleId',
  );
  late final GeneratedColumn<int> oracleId = GeneratedColumn<int>(
    'oracle_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL REFERENCES oracle_cards(id)',
  );
  static const VerificationMeta _faceIndexMeta = const VerificationMeta(
    'faceIndex',
  );
  late final GeneratedColumn<int> faceIndex = GeneratedColumn<int>(
    'face_index',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _manaCostMeta = const VerificationMeta(
    'manaCost',
  );
  late final GeneratedColumn<String> manaCost = GeneratedColumn<String>(
    'mana_cost',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _typeLineMeta = const VerificationMeta(
    'typeLine',
  );
  late final GeneratedColumn<String> typeLine = GeneratedColumn<String>(
    'type_line',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _oracleTextMeta = const VerificationMeta(
    'oracleText',
  );
  late final GeneratedColumn<String> oracleText = GeneratedColumn<String>(
    'oracle_text',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _powerMeta = const VerificationMeta('power');
  late final GeneratedColumn<String> power = GeneratedColumn<String>(
    'power',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _toughnessMeta = const VerificationMeta(
    'toughness',
  );
  late final GeneratedColumn<String> toughness = GeneratedColumn<String>(
    'toughness',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _loyaltyMeta = const VerificationMeta(
    'loyalty',
  );
  late final GeneratedColumn<String> loyalty = GeneratedColumn<String>(
    'loyalty',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _defenseMeta = const VerificationMeta(
    'defense',
  );
  late final GeneratedColumn<String> defense = GeneratedColumn<String>(
    'defense',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _colorsMeta = const VerificationMeta('colors');
  late final GeneratedColumn<int> colors = GeneratedColumn<int>(
    'colors',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: 'NOT NULL DEFAULT 0',
    defaultValue: const CustomExpression('0'),
  );
  @override
  List<GeneratedColumn> get $columns => [
    oracleId,
    faceIndex,
    name,
    manaCost,
    typeLine,
    oracleText,
    power,
    toughness,
    loyalty,
    defense,
    colors,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'card_faces';
  @override
  VerificationContext validateIntegrity(
    Insertable<CardFace> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('oracle_id')) {
      context.handle(
        _oracleIdMeta,
        oracleId.isAcceptableOrUnknown(data['oracle_id']!, _oracleIdMeta),
      );
    } else if (isInserting) {
      context.missing(_oracleIdMeta);
    }
    if (data.containsKey('face_index')) {
      context.handle(
        _faceIndexMeta,
        faceIndex.isAcceptableOrUnknown(data['face_index']!, _faceIndexMeta),
      );
    } else if (isInserting) {
      context.missing(_faceIndexMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('mana_cost')) {
      context.handle(
        _manaCostMeta,
        manaCost.isAcceptableOrUnknown(data['mana_cost']!, _manaCostMeta),
      );
    }
    if (data.containsKey('type_line')) {
      context.handle(
        _typeLineMeta,
        typeLine.isAcceptableOrUnknown(data['type_line']!, _typeLineMeta),
      );
    }
    if (data.containsKey('oracle_text')) {
      context.handle(
        _oracleTextMeta,
        oracleText.isAcceptableOrUnknown(data['oracle_text']!, _oracleTextMeta),
      );
    }
    if (data.containsKey('power')) {
      context.handle(
        _powerMeta,
        power.isAcceptableOrUnknown(data['power']!, _powerMeta),
      );
    }
    if (data.containsKey('toughness')) {
      context.handle(
        _toughnessMeta,
        toughness.isAcceptableOrUnknown(data['toughness']!, _toughnessMeta),
      );
    }
    if (data.containsKey('loyalty')) {
      context.handle(
        _loyaltyMeta,
        loyalty.isAcceptableOrUnknown(data['loyalty']!, _loyaltyMeta),
      );
    }
    if (data.containsKey('defense')) {
      context.handle(
        _defenseMeta,
        defense.isAcceptableOrUnknown(data['defense']!, _defenseMeta),
      );
    }
    if (data.containsKey('colors')) {
      context.handle(
        _colorsMeta,
        colors.isAcceptableOrUnknown(data['colors']!, _colorsMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {oracleId, faceIndex};
  @override
  CardFace map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CardFace(
      oracleId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}oracle_id'],
      )!,
      faceIndex: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}face_index'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      manaCost: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}mana_cost'],
      ),
      typeLine: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}type_line'],
      ),
      oracleText: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}oracle_text'],
      ),
      power: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}power'],
      ),
      toughness: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}toughness'],
      ),
      loyalty: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}loyalty'],
      ),
      defense: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}defense'],
      ),
      colors: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}colors'],
      )!,
    );
  }

  @override
  CardFaces createAlias(String alias) {
    return CardFaces(attachedDatabase, alias);
  }

  @override
  bool get withoutRowId => true;
  @override
  List<String> get customConstraints => const [
    'PRIMARY KEY(oracle_id, face_index)',
  ];
  @override
  bool get dontWriteConstraints => true;
}

class CardFace extends DataClass implements Insertable<CardFace> {
  final int oracleId;
  final int faceIndex;
  final String name;
  final String? manaCost;
  final String? typeLine;
  final String? oracleText;
  final String? power;
  final String? toughness;
  final String? loyalty;
  final String? defense;
  final int colors;
  const CardFace({
    required this.oracleId,
    required this.faceIndex,
    required this.name,
    this.manaCost,
    this.typeLine,
    this.oracleText,
    this.power,
    this.toughness,
    this.loyalty,
    this.defense,
    required this.colors,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['oracle_id'] = Variable<int>(oracleId);
    map['face_index'] = Variable<int>(faceIndex);
    map['name'] = Variable<String>(name);
    if (!nullToAbsent || manaCost != null) {
      map['mana_cost'] = Variable<String>(manaCost);
    }
    if (!nullToAbsent || typeLine != null) {
      map['type_line'] = Variable<String>(typeLine);
    }
    if (!nullToAbsent || oracleText != null) {
      map['oracle_text'] = Variable<String>(oracleText);
    }
    if (!nullToAbsent || power != null) {
      map['power'] = Variable<String>(power);
    }
    if (!nullToAbsent || toughness != null) {
      map['toughness'] = Variable<String>(toughness);
    }
    if (!nullToAbsent || loyalty != null) {
      map['loyalty'] = Variable<String>(loyalty);
    }
    if (!nullToAbsent || defense != null) {
      map['defense'] = Variable<String>(defense);
    }
    map['colors'] = Variable<int>(colors);
    return map;
  }

  CardFacesCompanion toCompanion(bool nullToAbsent) {
    return CardFacesCompanion(
      oracleId: Value(oracleId),
      faceIndex: Value(faceIndex),
      name: Value(name),
      manaCost: manaCost == null && nullToAbsent
          ? const Value.absent()
          : Value(manaCost),
      typeLine: typeLine == null && nullToAbsent
          ? const Value.absent()
          : Value(typeLine),
      oracleText: oracleText == null && nullToAbsent
          ? const Value.absent()
          : Value(oracleText),
      power: power == null && nullToAbsent
          ? const Value.absent()
          : Value(power),
      toughness: toughness == null && nullToAbsent
          ? const Value.absent()
          : Value(toughness),
      loyalty: loyalty == null && nullToAbsent
          ? const Value.absent()
          : Value(loyalty),
      defense: defense == null && nullToAbsent
          ? const Value.absent()
          : Value(defense),
      colors: Value(colors),
    );
  }

  factory CardFace.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CardFace(
      oracleId: serializer.fromJson<int>(json['oracle_id']),
      faceIndex: serializer.fromJson<int>(json['face_index']),
      name: serializer.fromJson<String>(json['name']),
      manaCost: serializer.fromJson<String?>(json['mana_cost']),
      typeLine: serializer.fromJson<String?>(json['type_line']),
      oracleText: serializer.fromJson<String?>(json['oracle_text']),
      power: serializer.fromJson<String?>(json['power']),
      toughness: serializer.fromJson<String?>(json['toughness']),
      loyalty: serializer.fromJson<String?>(json['loyalty']),
      defense: serializer.fromJson<String?>(json['defense']),
      colors: serializer.fromJson<int>(json['colors']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'oracle_id': serializer.toJson<int>(oracleId),
      'face_index': serializer.toJson<int>(faceIndex),
      'name': serializer.toJson<String>(name),
      'mana_cost': serializer.toJson<String?>(manaCost),
      'type_line': serializer.toJson<String?>(typeLine),
      'oracle_text': serializer.toJson<String?>(oracleText),
      'power': serializer.toJson<String?>(power),
      'toughness': serializer.toJson<String?>(toughness),
      'loyalty': serializer.toJson<String?>(loyalty),
      'defense': serializer.toJson<String?>(defense),
      'colors': serializer.toJson<int>(colors),
    };
  }

  CardFace copyWith({
    int? oracleId,
    int? faceIndex,
    String? name,
    Value<String?> manaCost = const Value.absent(),
    Value<String?> typeLine = const Value.absent(),
    Value<String?> oracleText = const Value.absent(),
    Value<String?> power = const Value.absent(),
    Value<String?> toughness = const Value.absent(),
    Value<String?> loyalty = const Value.absent(),
    Value<String?> defense = const Value.absent(),
    int? colors,
  }) => CardFace(
    oracleId: oracleId ?? this.oracleId,
    faceIndex: faceIndex ?? this.faceIndex,
    name: name ?? this.name,
    manaCost: manaCost.present ? manaCost.value : this.manaCost,
    typeLine: typeLine.present ? typeLine.value : this.typeLine,
    oracleText: oracleText.present ? oracleText.value : this.oracleText,
    power: power.present ? power.value : this.power,
    toughness: toughness.present ? toughness.value : this.toughness,
    loyalty: loyalty.present ? loyalty.value : this.loyalty,
    defense: defense.present ? defense.value : this.defense,
    colors: colors ?? this.colors,
  );
  CardFace copyWithCompanion(CardFacesCompanion data) {
    return CardFace(
      oracleId: data.oracleId.present ? data.oracleId.value : this.oracleId,
      faceIndex: data.faceIndex.present ? data.faceIndex.value : this.faceIndex,
      name: data.name.present ? data.name.value : this.name,
      manaCost: data.manaCost.present ? data.manaCost.value : this.manaCost,
      typeLine: data.typeLine.present ? data.typeLine.value : this.typeLine,
      oracleText: data.oracleText.present
          ? data.oracleText.value
          : this.oracleText,
      power: data.power.present ? data.power.value : this.power,
      toughness: data.toughness.present ? data.toughness.value : this.toughness,
      loyalty: data.loyalty.present ? data.loyalty.value : this.loyalty,
      defense: data.defense.present ? data.defense.value : this.defense,
      colors: data.colors.present ? data.colors.value : this.colors,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CardFace(')
          ..write('oracleId: $oracleId, ')
          ..write('faceIndex: $faceIndex, ')
          ..write('name: $name, ')
          ..write('manaCost: $manaCost, ')
          ..write('typeLine: $typeLine, ')
          ..write('oracleText: $oracleText, ')
          ..write('power: $power, ')
          ..write('toughness: $toughness, ')
          ..write('loyalty: $loyalty, ')
          ..write('defense: $defense, ')
          ..write('colors: $colors')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    oracleId,
    faceIndex,
    name,
    manaCost,
    typeLine,
    oracleText,
    power,
    toughness,
    loyalty,
    defense,
    colors,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CardFace &&
          other.oracleId == this.oracleId &&
          other.faceIndex == this.faceIndex &&
          other.name == this.name &&
          other.manaCost == this.manaCost &&
          other.typeLine == this.typeLine &&
          other.oracleText == this.oracleText &&
          other.power == this.power &&
          other.toughness == this.toughness &&
          other.loyalty == this.loyalty &&
          other.defense == this.defense &&
          other.colors == this.colors);
}

class CardFacesCompanion extends UpdateCompanion<CardFace> {
  final Value<int> oracleId;
  final Value<int> faceIndex;
  final Value<String> name;
  final Value<String?> manaCost;
  final Value<String?> typeLine;
  final Value<String?> oracleText;
  final Value<String?> power;
  final Value<String?> toughness;
  final Value<String?> loyalty;
  final Value<String?> defense;
  final Value<int> colors;
  const CardFacesCompanion({
    this.oracleId = const Value.absent(),
    this.faceIndex = const Value.absent(),
    this.name = const Value.absent(),
    this.manaCost = const Value.absent(),
    this.typeLine = const Value.absent(),
    this.oracleText = const Value.absent(),
    this.power = const Value.absent(),
    this.toughness = const Value.absent(),
    this.loyalty = const Value.absent(),
    this.defense = const Value.absent(),
    this.colors = const Value.absent(),
  });
  CardFacesCompanion.insert({
    required int oracleId,
    required int faceIndex,
    required String name,
    this.manaCost = const Value.absent(),
    this.typeLine = const Value.absent(),
    this.oracleText = const Value.absent(),
    this.power = const Value.absent(),
    this.toughness = const Value.absent(),
    this.loyalty = const Value.absent(),
    this.defense = const Value.absent(),
    this.colors = const Value.absent(),
  }) : oracleId = Value(oracleId),
       faceIndex = Value(faceIndex),
       name = Value(name);
  static Insertable<CardFace> custom({
    Expression<int>? oracleId,
    Expression<int>? faceIndex,
    Expression<String>? name,
    Expression<String>? manaCost,
    Expression<String>? typeLine,
    Expression<String>? oracleText,
    Expression<String>? power,
    Expression<String>? toughness,
    Expression<String>? loyalty,
    Expression<String>? defense,
    Expression<int>? colors,
  }) {
    return RawValuesInsertable({
      if (oracleId != null) 'oracle_id': oracleId,
      if (faceIndex != null) 'face_index': faceIndex,
      if (name != null) 'name': name,
      if (manaCost != null) 'mana_cost': manaCost,
      if (typeLine != null) 'type_line': typeLine,
      if (oracleText != null) 'oracle_text': oracleText,
      if (power != null) 'power': power,
      if (toughness != null) 'toughness': toughness,
      if (loyalty != null) 'loyalty': loyalty,
      if (defense != null) 'defense': defense,
      if (colors != null) 'colors': colors,
    });
  }

  CardFacesCompanion copyWith({
    Value<int>? oracleId,
    Value<int>? faceIndex,
    Value<String>? name,
    Value<String?>? manaCost,
    Value<String?>? typeLine,
    Value<String?>? oracleText,
    Value<String?>? power,
    Value<String?>? toughness,
    Value<String?>? loyalty,
    Value<String?>? defense,
    Value<int>? colors,
  }) {
    return CardFacesCompanion(
      oracleId: oracleId ?? this.oracleId,
      faceIndex: faceIndex ?? this.faceIndex,
      name: name ?? this.name,
      manaCost: manaCost ?? this.manaCost,
      typeLine: typeLine ?? this.typeLine,
      oracleText: oracleText ?? this.oracleText,
      power: power ?? this.power,
      toughness: toughness ?? this.toughness,
      loyalty: loyalty ?? this.loyalty,
      defense: defense ?? this.defense,
      colors: colors ?? this.colors,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (oracleId.present) {
      map['oracle_id'] = Variable<int>(oracleId.value);
    }
    if (faceIndex.present) {
      map['face_index'] = Variable<int>(faceIndex.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (manaCost.present) {
      map['mana_cost'] = Variable<String>(manaCost.value);
    }
    if (typeLine.present) {
      map['type_line'] = Variable<String>(typeLine.value);
    }
    if (oracleText.present) {
      map['oracle_text'] = Variable<String>(oracleText.value);
    }
    if (power.present) {
      map['power'] = Variable<String>(power.value);
    }
    if (toughness.present) {
      map['toughness'] = Variable<String>(toughness.value);
    }
    if (loyalty.present) {
      map['loyalty'] = Variable<String>(loyalty.value);
    }
    if (defense.present) {
      map['defense'] = Variable<String>(defense.value);
    }
    if (colors.present) {
      map['colors'] = Variable<int>(colors.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CardFacesCompanion(')
          ..write('oracleId: $oracleId, ')
          ..write('faceIndex: $faceIndex, ')
          ..write('name: $name, ')
          ..write('manaCost: $manaCost, ')
          ..write('typeLine: $typeLine, ')
          ..write('oracleText: $oracleText, ')
          ..write('power: $power, ')
          ..write('toughness: $toughness, ')
          ..write('loyalty: $loyalty, ')
          ..write('defense: $defense, ')
          ..write('colors: $colors')
          ..write(')'))
        .toString();
  }
}

class Printings extends Table with TableInfo<Printings, Printing> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  Printings(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: 'PRIMARY KEY',
  );
  static const VerificationMeta _scryfallUuidMeta = const VerificationMeta(
    'scryfallUuid',
  );
  late final GeneratedColumn<String> scryfallUuid = GeneratedColumn<String>(
    'scryfall_uuid',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL UNIQUE',
  );
  static const VerificationMeta _oracleIdMeta = const VerificationMeta(
    'oracleId',
  );
  late final GeneratedColumn<int> oracleId = GeneratedColumn<int>(
    'oracle_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL REFERENCES oracle_cards(id)',
  );
  static const VerificationMeta _setCodeMeta = const VerificationMeta(
    'setCode',
  );
  late final GeneratedColumn<String> setCode = GeneratedColumn<String>(
    'set_code',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _collectorNumberMeta = const VerificationMeta(
    'collectorNumber',
  );
  late final GeneratedColumn<String> collectorNumber = GeneratedColumn<String>(
    'collector_number',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _langMeta = const VerificationMeta('lang');
  late final GeneratedColumn<String> lang = GeneratedColumn<String>(
    'lang',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _rarityMeta = const VerificationMeta('rarity');
  late final GeneratedColumn<String> rarity = GeneratedColumn<String>(
    'rarity',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _releasedAtMeta = const VerificationMeta(
    'releasedAt',
  );
  late final GeneratedColumn<String> releasedAt = GeneratedColumn<String>(
    'released_at',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _artistMeta = const VerificationMeta('artist');
  late final GeneratedColumn<String> artist = GeneratedColumn<String>(
    'artist',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _finishesMeta = const VerificationMeta(
    'finishes',
  );
  late final GeneratedColumn<int> finishes = GeneratedColumn<int>(
    'finishes',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: 'NOT NULL DEFAULT 0',
    defaultValue: const CustomExpression('0'),
  );
  static const VerificationMeta _hasImageMeta = const VerificationMeta(
    'hasImage',
  );
  late final GeneratedColumn<int> hasImage = GeneratedColumn<int>(
    'has_image',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: 'NOT NULL DEFAULT 1',
    defaultValue: const CustomExpression('1'),
  );
  static const VerificationMeta _hasBackImageMeta = const VerificationMeta(
    'hasBackImage',
  );
  late final GeneratedColumn<int> hasBackImage = GeneratedColumn<int>(
    'has_back_image',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: 'NOT NULL DEFAULT 0',
    defaultValue: const CustomExpression('0'),
  );
  static const VerificationMeta _isPromoMeta = const VerificationMeta(
    'isPromo',
  );
  late final GeneratedColumn<int> isPromo = GeneratedColumn<int>(
    'is_promo',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: 'NOT NULL DEFAULT 0',
    defaultValue: const CustomExpression('0'),
  );
  static const VerificationMeta _isFullArtMeta = const VerificationMeta(
    'isFullArt',
  );
  late final GeneratedColumn<int> isFullArt = GeneratedColumn<int>(
    'is_full_art',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: 'NOT NULL DEFAULT 0',
    defaultValue: const CustomExpression('0'),
  );
  static const VerificationMeta _isTextlessMeta = const VerificationMeta(
    'isTextless',
  );
  late final GeneratedColumn<int> isTextless = GeneratedColumn<int>(
    'is_textless',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: 'NOT NULL DEFAULT 0',
    defaultValue: const CustomExpression('0'),
  );
  static const VerificationMeta _priceEurCentsMeta = const VerificationMeta(
    'priceEurCents',
  );
  late final GeneratedColumn<int> priceEurCents = GeneratedColumn<int>(
    'price_eur_cents',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _priceEurFoilCentsMeta = const VerificationMeta(
    'priceEurFoilCents',
  );
  late final GeneratedColumn<int> priceEurFoilCents = GeneratedColumn<int>(
    'price_eur_foil_cents',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _priceCardtraderCentsMeta =
      const VerificationMeta('priceCardtraderCents');
  late final GeneratedColumn<int> priceCardtraderCents = GeneratedColumn<int>(
    'price_cardtrader_cents',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _cardmarketIdMeta = const VerificationMeta(
    'cardmarketId',
  );
  late final GeneratedColumn<int> cardmarketId = GeneratedColumn<int>(
    'cardmarket_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    scryfallUuid,
    oracleId,
    setCode,
    collectorNumber,
    lang,
    rarity,
    releasedAt,
    artist,
    finishes,
    hasImage,
    hasBackImage,
    isPromo,
    isFullArt,
    isTextless,
    priceEurCents,
    priceEurFoilCents,
    priceCardtraderCents,
    cardmarketId,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'printings';
  @override
  VerificationContext validateIntegrity(
    Insertable<Printing> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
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
    if (data.containsKey('oracle_id')) {
      context.handle(
        _oracleIdMeta,
        oracleId.isAcceptableOrUnknown(data['oracle_id']!, _oracleIdMeta),
      );
    } else if (isInserting) {
      context.missing(_oracleIdMeta);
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
    if (data.containsKey('lang')) {
      context.handle(
        _langMeta,
        lang.isAcceptableOrUnknown(data['lang']!, _langMeta),
      );
    } else if (isInserting) {
      context.missing(_langMeta);
    }
    if (data.containsKey('rarity')) {
      context.handle(
        _rarityMeta,
        rarity.isAcceptableOrUnknown(data['rarity']!, _rarityMeta),
      );
    }
    if (data.containsKey('released_at')) {
      context.handle(
        _releasedAtMeta,
        releasedAt.isAcceptableOrUnknown(data['released_at']!, _releasedAtMeta),
      );
    }
    if (data.containsKey('artist')) {
      context.handle(
        _artistMeta,
        artist.isAcceptableOrUnknown(data['artist']!, _artistMeta),
      );
    }
    if (data.containsKey('finishes')) {
      context.handle(
        _finishesMeta,
        finishes.isAcceptableOrUnknown(data['finishes']!, _finishesMeta),
      );
    }
    if (data.containsKey('has_image')) {
      context.handle(
        _hasImageMeta,
        hasImage.isAcceptableOrUnknown(data['has_image']!, _hasImageMeta),
      );
    }
    if (data.containsKey('has_back_image')) {
      context.handle(
        _hasBackImageMeta,
        hasBackImage.isAcceptableOrUnknown(
          data['has_back_image']!,
          _hasBackImageMeta,
        ),
      );
    }
    if (data.containsKey('is_promo')) {
      context.handle(
        _isPromoMeta,
        isPromo.isAcceptableOrUnknown(data['is_promo']!, _isPromoMeta),
      );
    }
    if (data.containsKey('is_full_art')) {
      context.handle(
        _isFullArtMeta,
        isFullArt.isAcceptableOrUnknown(data['is_full_art']!, _isFullArtMeta),
      );
    }
    if (data.containsKey('is_textless')) {
      context.handle(
        _isTextlessMeta,
        isTextless.isAcceptableOrUnknown(data['is_textless']!, _isTextlessMeta),
      );
    }
    if (data.containsKey('price_eur_cents')) {
      context.handle(
        _priceEurCentsMeta,
        priceEurCents.isAcceptableOrUnknown(
          data['price_eur_cents']!,
          _priceEurCentsMeta,
        ),
      );
    }
    if (data.containsKey('price_eur_foil_cents')) {
      context.handle(
        _priceEurFoilCentsMeta,
        priceEurFoilCents.isAcceptableOrUnknown(
          data['price_eur_foil_cents']!,
          _priceEurFoilCentsMeta,
        ),
      );
    }
    if (data.containsKey('price_cardtrader_cents')) {
      context.handle(
        _priceCardtraderCentsMeta,
        priceCardtraderCents.isAcceptableOrUnknown(
          data['price_cardtrader_cents']!,
          _priceCardtraderCentsMeta,
        ),
      );
    }
    if (data.containsKey('cardmarket_id')) {
      context.handle(
        _cardmarketIdMeta,
        cardmarketId.isAcceptableOrUnknown(
          data['cardmarket_id']!,
          _cardmarketIdMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Printing map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Printing(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      scryfallUuid: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}scryfall_uuid'],
      )!,
      oracleId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}oracle_id'],
      )!,
      setCode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}set_code'],
      )!,
      collectorNumber: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}collector_number'],
      )!,
      lang: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}lang'],
      )!,
      rarity: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}rarity'],
      ),
      releasedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}released_at'],
      ),
      artist: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}artist'],
      ),
      finishes: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}finishes'],
      )!,
      hasImage: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}has_image'],
      )!,
      hasBackImage: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}has_back_image'],
      )!,
      isPromo: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}is_promo'],
      )!,
      isFullArt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}is_full_art'],
      )!,
      isTextless: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}is_textless'],
      )!,
      priceEurCents: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}price_eur_cents'],
      ),
      priceEurFoilCents: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}price_eur_foil_cents'],
      ),
      priceCardtraderCents: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}price_cardtrader_cents'],
      ),
      cardmarketId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}cardmarket_id'],
      ),
    );
  }

  @override
  Printings createAlias(String alias) {
    return Printings(attachedDatabase, alias);
  }

  @override
  bool get dontWriteConstraints => true;
}

class Printing extends DataClass implements Insertable<Printing> {
  final int id;
  final String scryfallUuid;
  final int oracleId;
  final String setCode;
  final String collectorNumber;
  final String lang;
  final String? rarity;
  final String? releasedAt;
  final String? artist;
  final int finishes;
  final int hasImage;
  final int hasBackImage;
  final int isPromo;
  final int isFullArt;
  final int isTextless;
  final int? priceEurCents;
  final int? priceEurFoilCents;
  final int? priceCardtraderCents;
  final int? cardmarketId;
  const Printing({
    required this.id,
    required this.scryfallUuid,
    required this.oracleId,
    required this.setCode,
    required this.collectorNumber,
    required this.lang,
    this.rarity,
    this.releasedAt,
    this.artist,
    required this.finishes,
    required this.hasImage,
    required this.hasBackImage,
    required this.isPromo,
    required this.isFullArt,
    required this.isTextless,
    this.priceEurCents,
    this.priceEurFoilCents,
    this.priceCardtraderCents,
    this.cardmarketId,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['scryfall_uuid'] = Variable<String>(scryfallUuid);
    map['oracle_id'] = Variable<int>(oracleId);
    map['set_code'] = Variable<String>(setCode);
    map['collector_number'] = Variable<String>(collectorNumber);
    map['lang'] = Variable<String>(lang);
    if (!nullToAbsent || rarity != null) {
      map['rarity'] = Variable<String>(rarity);
    }
    if (!nullToAbsent || releasedAt != null) {
      map['released_at'] = Variable<String>(releasedAt);
    }
    if (!nullToAbsent || artist != null) {
      map['artist'] = Variable<String>(artist);
    }
    map['finishes'] = Variable<int>(finishes);
    map['has_image'] = Variable<int>(hasImage);
    map['has_back_image'] = Variable<int>(hasBackImage);
    map['is_promo'] = Variable<int>(isPromo);
    map['is_full_art'] = Variable<int>(isFullArt);
    map['is_textless'] = Variable<int>(isTextless);
    if (!nullToAbsent || priceEurCents != null) {
      map['price_eur_cents'] = Variable<int>(priceEurCents);
    }
    if (!nullToAbsent || priceEurFoilCents != null) {
      map['price_eur_foil_cents'] = Variable<int>(priceEurFoilCents);
    }
    if (!nullToAbsent || priceCardtraderCents != null) {
      map['price_cardtrader_cents'] = Variable<int>(priceCardtraderCents);
    }
    if (!nullToAbsent || cardmarketId != null) {
      map['cardmarket_id'] = Variable<int>(cardmarketId);
    }
    return map;
  }

  PrintingsCompanion toCompanion(bool nullToAbsent) {
    return PrintingsCompanion(
      id: Value(id),
      scryfallUuid: Value(scryfallUuid),
      oracleId: Value(oracleId),
      setCode: Value(setCode),
      collectorNumber: Value(collectorNumber),
      lang: Value(lang),
      rarity: rarity == null && nullToAbsent
          ? const Value.absent()
          : Value(rarity),
      releasedAt: releasedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(releasedAt),
      artist: artist == null && nullToAbsent
          ? const Value.absent()
          : Value(artist),
      finishes: Value(finishes),
      hasImage: Value(hasImage),
      hasBackImage: Value(hasBackImage),
      isPromo: Value(isPromo),
      isFullArt: Value(isFullArt),
      isTextless: Value(isTextless),
      priceEurCents: priceEurCents == null && nullToAbsent
          ? const Value.absent()
          : Value(priceEurCents),
      priceEurFoilCents: priceEurFoilCents == null && nullToAbsent
          ? const Value.absent()
          : Value(priceEurFoilCents),
      priceCardtraderCents: priceCardtraderCents == null && nullToAbsent
          ? const Value.absent()
          : Value(priceCardtraderCents),
      cardmarketId: cardmarketId == null && nullToAbsent
          ? const Value.absent()
          : Value(cardmarketId),
    );
  }

  factory Printing.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Printing(
      id: serializer.fromJson<int>(json['id']),
      scryfallUuid: serializer.fromJson<String>(json['scryfall_uuid']),
      oracleId: serializer.fromJson<int>(json['oracle_id']),
      setCode: serializer.fromJson<String>(json['set_code']),
      collectorNumber: serializer.fromJson<String>(json['collector_number']),
      lang: serializer.fromJson<String>(json['lang']),
      rarity: serializer.fromJson<String?>(json['rarity']),
      releasedAt: serializer.fromJson<String?>(json['released_at']),
      artist: serializer.fromJson<String?>(json['artist']),
      finishes: serializer.fromJson<int>(json['finishes']),
      hasImage: serializer.fromJson<int>(json['has_image']),
      hasBackImage: serializer.fromJson<int>(json['has_back_image']),
      isPromo: serializer.fromJson<int>(json['is_promo']),
      isFullArt: serializer.fromJson<int>(json['is_full_art']),
      isTextless: serializer.fromJson<int>(json['is_textless']),
      priceEurCents: serializer.fromJson<int?>(json['price_eur_cents']),
      priceEurFoilCents: serializer.fromJson<int?>(
        json['price_eur_foil_cents'],
      ),
      priceCardtraderCents: serializer.fromJson<int?>(
        json['price_cardtrader_cents'],
      ),
      cardmarketId: serializer.fromJson<int?>(json['cardmarket_id']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'scryfall_uuid': serializer.toJson<String>(scryfallUuid),
      'oracle_id': serializer.toJson<int>(oracleId),
      'set_code': serializer.toJson<String>(setCode),
      'collector_number': serializer.toJson<String>(collectorNumber),
      'lang': serializer.toJson<String>(lang),
      'rarity': serializer.toJson<String?>(rarity),
      'released_at': serializer.toJson<String?>(releasedAt),
      'artist': serializer.toJson<String?>(artist),
      'finishes': serializer.toJson<int>(finishes),
      'has_image': serializer.toJson<int>(hasImage),
      'has_back_image': serializer.toJson<int>(hasBackImage),
      'is_promo': serializer.toJson<int>(isPromo),
      'is_full_art': serializer.toJson<int>(isFullArt),
      'is_textless': serializer.toJson<int>(isTextless),
      'price_eur_cents': serializer.toJson<int?>(priceEurCents),
      'price_eur_foil_cents': serializer.toJson<int?>(priceEurFoilCents),
      'price_cardtrader_cents': serializer.toJson<int?>(priceCardtraderCents),
      'cardmarket_id': serializer.toJson<int?>(cardmarketId),
    };
  }

  Printing copyWith({
    int? id,
    String? scryfallUuid,
    int? oracleId,
    String? setCode,
    String? collectorNumber,
    String? lang,
    Value<String?> rarity = const Value.absent(),
    Value<String?> releasedAt = const Value.absent(),
    Value<String?> artist = const Value.absent(),
    int? finishes,
    int? hasImage,
    int? hasBackImage,
    int? isPromo,
    int? isFullArt,
    int? isTextless,
    Value<int?> priceEurCents = const Value.absent(),
    Value<int?> priceEurFoilCents = const Value.absent(),
    Value<int?> priceCardtraderCents = const Value.absent(),
    Value<int?> cardmarketId = const Value.absent(),
  }) => Printing(
    id: id ?? this.id,
    scryfallUuid: scryfallUuid ?? this.scryfallUuid,
    oracleId: oracleId ?? this.oracleId,
    setCode: setCode ?? this.setCode,
    collectorNumber: collectorNumber ?? this.collectorNumber,
    lang: lang ?? this.lang,
    rarity: rarity.present ? rarity.value : this.rarity,
    releasedAt: releasedAt.present ? releasedAt.value : this.releasedAt,
    artist: artist.present ? artist.value : this.artist,
    finishes: finishes ?? this.finishes,
    hasImage: hasImage ?? this.hasImage,
    hasBackImage: hasBackImage ?? this.hasBackImage,
    isPromo: isPromo ?? this.isPromo,
    isFullArt: isFullArt ?? this.isFullArt,
    isTextless: isTextless ?? this.isTextless,
    priceEurCents: priceEurCents.present
        ? priceEurCents.value
        : this.priceEurCents,
    priceEurFoilCents: priceEurFoilCents.present
        ? priceEurFoilCents.value
        : this.priceEurFoilCents,
    priceCardtraderCents: priceCardtraderCents.present
        ? priceCardtraderCents.value
        : this.priceCardtraderCents,
    cardmarketId: cardmarketId.present ? cardmarketId.value : this.cardmarketId,
  );
  Printing copyWithCompanion(PrintingsCompanion data) {
    return Printing(
      id: data.id.present ? data.id.value : this.id,
      scryfallUuid: data.scryfallUuid.present
          ? data.scryfallUuid.value
          : this.scryfallUuid,
      oracleId: data.oracleId.present ? data.oracleId.value : this.oracleId,
      setCode: data.setCode.present ? data.setCode.value : this.setCode,
      collectorNumber: data.collectorNumber.present
          ? data.collectorNumber.value
          : this.collectorNumber,
      lang: data.lang.present ? data.lang.value : this.lang,
      rarity: data.rarity.present ? data.rarity.value : this.rarity,
      releasedAt: data.releasedAt.present
          ? data.releasedAt.value
          : this.releasedAt,
      artist: data.artist.present ? data.artist.value : this.artist,
      finishes: data.finishes.present ? data.finishes.value : this.finishes,
      hasImage: data.hasImage.present ? data.hasImage.value : this.hasImage,
      hasBackImage: data.hasBackImage.present
          ? data.hasBackImage.value
          : this.hasBackImage,
      isPromo: data.isPromo.present ? data.isPromo.value : this.isPromo,
      isFullArt: data.isFullArt.present ? data.isFullArt.value : this.isFullArt,
      isTextless: data.isTextless.present
          ? data.isTextless.value
          : this.isTextless,
      priceEurCents: data.priceEurCents.present
          ? data.priceEurCents.value
          : this.priceEurCents,
      priceEurFoilCents: data.priceEurFoilCents.present
          ? data.priceEurFoilCents.value
          : this.priceEurFoilCents,
      priceCardtraderCents: data.priceCardtraderCents.present
          ? data.priceCardtraderCents.value
          : this.priceCardtraderCents,
      cardmarketId: data.cardmarketId.present
          ? data.cardmarketId.value
          : this.cardmarketId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Printing(')
          ..write('id: $id, ')
          ..write('scryfallUuid: $scryfallUuid, ')
          ..write('oracleId: $oracleId, ')
          ..write('setCode: $setCode, ')
          ..write('collectorNumber: $collectorNumber, ')
          ..write('lang: $lang, ')
          ..write('rarity: $rarity, ')
          ..write('releasedAt: $releasedAt, ')
          ..write('artist: $artist, ')
          ..write('finishes: $finishes, ')
          ..write('hasImage: $hasImage, ')
          ..write('hasBackImage: $hasBackImage, ')
          ..write('isPromo: $isPromo, ')
          ..write('isFullArt: $isFullArt, ')
          ..write('isTextless: $isTextless, ')
          ..write('priceEurCents: $priceEurCents, ')
          ..write('priceEurFoilCents: $priceEurFoilCents, ')
          ..write('priceCardtraderCents: $priceCardtraderCents, ')
          ..write('cardmarketId: $cardmarketId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    scryfallUuid,
    oracleId,
    setCode,
    collectorNumber,
    lang,
    rarity,
    releasedAt,
    artist,
    finishes,
    hasImage,
    hasBackImage,
    isPromo,
    isFullArt,
    isTextless,
    priceEurCents,
    priceEurFoilCents,
    priceCardtraderCents,
    cardmarketId,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Printing &&
          other.id == this.id &&
          other.scryfallUuid == this.scryfallUuid &&
          other.oracleId == this.oracleId &&
          other.setCode == this.setCode &&
          other.collectorNumber == this.collectorNumber &&
          other.lang == this.lang &&
          other.rarity == this.rarity &&
          other.releasedAt == this.releasedAt &&
          other.artist == this.artist &&
          other.finishes == this.finishes &&
          other.hasImage == this.hasImage &&
          other.hasBackImage == this.hasBackImage &&
          other.isPromo == this.isPromo &&
          other.isFullArt == this.isFullArt &&
          other.isTextless == this.isTextless &&
          other.priceEurCents == this.priceEurCents &&
          other.priceEurFoilCents == this.priceEurFoilCents &&
          other.priceCardtraderCents == this.priceCardtraderCents &&
          other.cardmarketId == this.cardmarketId);
}

class PrintingsCompanion extends UpdateCompanion<Printing> {
  final Value<int> id;
  final Value<String> scryfallUuid;
  final Value<int> oracleId;
  final Value<String> setCode;
  final Value<String> collectorNumber;
  final Value<String> lang;
  final Value<String?> rarity;
  final Value<String?> releasedAt;
  final Value<String?> artist;
  final Value<int> finishes;
  final Value<int> hasImage;
  final Value<int> hasBackImage;
  final Value<int> isPromo;
  final Value<int> isFullArt;
  final Value<int> isTextless;
  final Value<int?> priceEurCents;
  final Value<int?> priceEurFoilCents;
  final Value<int?> priceCardtraderCents;
  final Value<int?> cardmarketId;
  const PrintingsCompanion({
    this.id = const Value.absent(),
    this.scryfallUuid = const Value.absent(),
    this.oracleId = const Value.absent(),
    this.setCode = const Value.absent(),
    this.collectorNumber = const Value.absent(),
    this.lang = const Value.absent(),
    this.rarity = const Value.absent(),
    this.releasedAt = const Value.absent(),
    this.artist = const Value.absent(),
    this.finishes = const Value.absent(),
    this.hasImage = const Value.absent(),
    this.hasBackImage = const Value.absent(),
    this.isPromo = const Value.absent(),
    this.isFullArt = const Value.absent(),
    this.isTextless = const Value.absent(),
    this.priceEurCents = const Value.absent(),
    this.priceEurFoilCents = const Value.absent(),
    this.priceCardtraderCents = const Value.absent(),
    this.cardmarketId = const Value.absent(),
  });
  PrintingsCompanion.insert({
    this.id = const Value.absent(),
    required String scryfallUuid,
    required int oracleId,
    required String setCode,
    required String collectorNumber,
    required String lang,
    this.rarity = const Value.absent(),
    this.releasedAt = const Value.absent(),
    this.artist = const Value.absent(),
    this.finishes = const Value.absent(),
    this.hasImage = const Value.absent(),
    this.hasBackImage = const Value.absent(),
    this.isPromo = const Value.absent(),
    this.isFullArt = const Value.absent(),
    this.isTextless = const Value.absent(),
    this.priceEurCents = const Value.absent(),
    this.priceEurFoilCents = const Value.absent(),
    this.priceCardtraderCents = const Value.absent(),
    this.cardmarketId = const Value.absent(),
  }) : scryfallUuid = Value(scryfallUuid),
       oracleId = Value(oracleId),
       setCode = Value(setCode),
       collectorNumber = Value(collectorNumber),
       lang = Value(lang);
  static Insertable<Printing> custom({
    Expression<int>? id,
    Expression<String>? scryfallUuid,
    Expression<int>? oracleId,
    Expression<String>? setCode,
    Expression<String>? collectorNumber,
    Expression<String>? lang,
    Expression<String>? rarity,
    Expression<String>? releasedAt,
    Expression<String>? artist,
    Expression<int>? finishes,
    Expression<int>? hasImage,
    Expression<int>? hasBackImage,
    Expression<int>? isPromo,
    Expression<int>? isFullArt,
    Expression<int>? isTextless,
    Expression<int>? priceEurCents,
    Expression<int>? priceEurFoilCents,
    Expression<int>? priceCardtraderCents,
    Expression<int>? cardmarketId,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (scryfallUuid != null) 'scryfall_uuid': scryfallUuid,
      if (oracleId != null) 'oracle_id': oracleId,
      if (setCode != null) 'set_code': setCode,
      if (collectorNumber != null) 'collector_number': collectorNumber,
      if (lang != null) 'lang': lang,
      if (rarity != null) 'rarity': rarity,
      if (releasedAt != null) 'released_at': releasedAt,
      if (artist != null) 'artist': artist,
      if (finishes != null) 'finishes': finishes,
      if (hasImage != null) 'has_image': hasImage,
      if (hasBackImage != null) 'has_back_image': hasBackImage,
      if (isPromo != null) 'is_promo': isPromo,
      if (isFullArt != null) 'is_full_art': isFullArt,
      if (isTextless != null) 'is_textless': isTextless,
      if (priceEurCents != null) 'price_eur_cents': priceEurCents,
      if (priceEurFoilCents != null) 'price_eur_foil_cents': priceEurFoilCents,
      if (priceCardtraderCents != null)
        'price_cardtrader_cents': priceCardtraderCents,
      if (cardmarketId != null) 'cardmarket_id': cardmarketId,
    });
  }

  PrintingsCompanion copyWith({
    Value<int>? id,
    Value<String>? scryfallUuid,
    Value<int>? oracleId,
    Value<String>? setCode,
    Value<String>? collectorNumber,
    Value<String>? lang,
    Value<String?>? rarity,
    Value<String?>? releasedAt,
    Value<String?>? artist,
    Value<int>? finishes,
    Value<int>? hasImage,
    Value<int>? hasBackImage,
    Value<int>? isPromo,
    Value<int>? isFullArt,
    Value<int>? isTextless,
    Value<int?>? priceEurCents,
    Value<int?>? priceEurFoilCents,
    Value<int?>? priceCardtraderCents,
    Value<int?>? cardmarketId,
  }) {
    return PrintingsCompanion(
      id: id ?? this.id,
      scryfallUuid: scryfallUuid ?? this.scryfallUuid,
      oracleId: oracleId ?? this.oracleId,
      setCode: setCode ?? this.setCode,
      collectorNumber: collectorNumber ?? this.collectorNumber,
      lang: lang ?? this.lang,
      rarity: rarity ?? this.rarity,
      releasedAt: releasedAt ?? this.releasedAt,
      artist: artist ?? this.artist,
      finishes: finishes ?? this.finishes,
      hasImage: hasImage ?? this.hasImage,
      hasBackImage: hasBackImage ?? this.hasBackImage,
      isPromo: isPromo ?? this.isPromo,
      isFullArt: isFullArt ?? this.isFullArt,
      isTextless: isTextless ?? this.isTextless,
      priceEurCents: priceEurCents ?? this.priceEurCents,
      priceEurFoilCents: priceEurFoilCents ?? this.priceEurFoilCents,
      priceCardtraderCents: priceCardtraderCents ?? this.priceCardtraderCents,
      cardmarketId: cardmarketId ?? this.cardmarketId,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (scryfallUuid.present) {
      map['scryfall_uuid'] = Variable<String>(scryfallUuid.value);
    }
    if (oracleId.present) {
      map['oracle_id'] = Variable<int>(oracleId.value);
    }
    if (setCode.present) {
      map['set_code'] = Variable<String>(setCode.value);
    }
    if (collectorNumber.present) {
      map['collector_number'] = Variable<String>(collectorNumber.value);
    }
    if (lang.present) {
      map['lang'] = Variable<String>(lang.value);
    }
    if (rarity.present) {
      map['rarity'] = Variable<String>(rarity.value);
    }
    if (releasedAt.present) {
      map['released_at'] = Variable<String>(releasedAt.value);
    }
    if (artist.present) {
      map['artist'] = Variable<String>(artist.value);
    }
    if (finishes.present) {
      map['finishes'] = Variable<int>(finishes.value);
    }
    if (hasImage.present) {
      map['has_image'] = Variable<int>(hasImage.value);
    }
    if (hasBackImage.present) {
      map['has_back_image'] = Variable<int>(hasBackImage.value);
    }
    if (isPromo.present) {
      map['is_promo'] = Variable<int>(isPromo.value);
    }
    if (isFullArt.present) {
      map['is_full_art'] = Variable<int>(isFullArt.value);
    }
    if (isTextless.present) {
      map['is_textless'] = Variable<int>(isTextless.value);
    }
    if (priceEurCents.present) {
      map['price_eur_cents'] = Variable<int>(priceEurCents.value);
    }
    if (priceEurFoilCents.present) {
      map['price_eur_foil_cents'] = Variable<int>(priceEurFoilCents.value);
    }
    if (priceCardtraderCents.present) {
      map['price_cardtrader_cents'] = Variable<int>(priceCardtraderCents.value);
    }
    if (cardmarketId.present) {
      map['cardmarket_id'] = Variable<int>(cardmarketId.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PrintingsCompanion(')
          ..write('id: $id, ')
          ..write('scryfallUuid: $scryfallUuid, ')
          ..write('oracleId: $oracleId, ')
          ..write('setCode: $setCode, ')
          ..write('collectorNumber: $collectorNumber, ')
          ..write('lang: $lang, ')
          ..write('rarity: $rarity, ')
          ..write('releasedAt: $releasedAt, ')
          ..write('artist: $artist, ')
          ..write('finishes: $finishes, ')
          ..write('hasImage: $hasImage, ')
          ..write('hasBackImage: $hasBackImage, ')
          ..write('isPromo: $isPromo, ')
          ..write('isFullArt: $isFullArt, ')
          ..write('isTextless: $isTextless, ')
          ..write('priceEurCents: $priceEurCents, ')
          ..write('priceEurFoilCents: $priceEurFoilCents, ')
          ..write('priceCardtraderCents: $priceCardtraderCents, ')
          ..write('cardmarketId: $cardmarketId')
          ..write(')'))
        .toString();
  }
}

class CardTranslations extends Table
    with TableInfo<CardTranslations, CardTranslation> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  CardTranslations(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _oracleIdMeta = const VerificationMeta(
    'oracleId',
  );
  late final GeneratedColumn<int> oracleId = GeneratedColumn<int>(
    'oracle_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL REFERENCES oracle_cards(id)',
  );
  static const VerificationMeta _langMeta = const VerificationMeta('lang');
  late final GeneratedColumn<String> lang = GeneratedColumn<String>(
    'lang',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _typeLineMeta = const VerificationMeta(
    'typeLine',
  );
  late final GeneratedColumn<String> typeLine = GeneratedColumn<String>(
    'type_line',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _text$Meta = const VerificationMeta('text\$');
  late final GeneratedColumn<String> text$ = GeneratedColumn<String>(
    'text',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  @override
  List<GeneratedColumn> get $columns => [oracleId, lang, name, typeLine, text$];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'card_translations';
  @override
  VerificationContext validateIntegrity(
    Insertable<CardTranslation> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('oracle_id')) {
      context.handle(
        _oracleIdMeta,
        oracleId.isAcceptableOrUnknown(data['oracle_id']!, _oracleIdMeta),
      );
    } else if (isInserting) {
      context.missing(_oracleIdMeta);
    }
    if (data.containsKey('lang')) {
      context.handle(
        _langMeta,
        lang.isAcceptableOrUnknown(data['lang']!, _langMeta),
      );
    } else if (isInserting) {
      context.missing(_langMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('type_line')) {
      context.handle(
        _typeLineMeta,
        typeLine.isAcceptableOrUnknown(data['type_line']!, _typeLineMeta),
      );
    }
    if (data.containsKey('text')) {
      context.handle(
        _text$Meta,
        text$.isAcceptableOrUnknown(data['text']!, _text$Meta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {oracleId, lang};
  @override
  CardTranslation map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CardTranslation(
      oracleId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}oracle_id'],
      )!,
      lang: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}lang'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      typeLine: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}type_line'],
      ),
      text$: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}text'],
      ),
    );
  }

  @override
  CardTranslations createAlias(String alias) {
    return CardTranslations(attachedDatabase, alias);
  }

  @override
  bool get withoutRowId => true;
  @override
  List<String> get customConstraints => const ['PRIMARY KEY(oracle_id, lang)'];
  @override
  bool get dontWriteConstraints => true;
}

class CardTranslation extends DataClass implements Insertable<CardTranslation> {
  final int oracleId;
  final String lang;
  final String name;
  final String? typeLine;
  final String? text$;
  const CardTranslation({
    required this.oracleId,
    required this.lang,
    required this.name,
    this.typeLine,
    this.text$,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['oracle_id'] = Variable<int>(oracleId);
    map['lang'] = Variable<String>(lang);
    map['name'] = Variable<String>(name);
    if (!nullToAbsent || typeLine != null) {
      map['type_line'] = Variable<String>(typeLine);
    }
    if (!nullToAbsent || text$ != null) {
      map['text'] = Variable<String>(text$);
    }
    return map;
  }

  CardTranslationsCompanion toCompanion(bool nullToAbsent) {
    return CardTranslationsCompanion(
      oracleId: Value(oracleId),
      lang: Value(lang),
      name: Value(name),
      typeLine: typeLine == null && nullToAbsent
          ? const Value.absent()
          : Value(typeLine),
      text$: text$ == null && nullToAbsent
          ? const Value.absent()
          : Value(text$),
    );
  }

  factory CardTranslation.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CardTranslation(
      oracleId: serializer.fromJson<int>(json['oracle_id']),
      lang: serializer.fromJson<String>(json['lang']),
      name: serializer.fromJson<String>(json['name']),
      typeLine: serializer.fromJson<String?>(json['type_line']),
      text$: serializer.fromJson<String?>(json['text']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'oracle_id': serializer.toJson<int>(oracleId),
      'lang': serializer.toJson<String>(lang),
      'name': serializer.toJson<String>(name),
      'type_line': serializer.toJson<String?>(typeLine),
      'text': serializer.toJson<String?>(text$),
    };
  }

  CardTranslation copyWith({
    int? oracleId,
    String? lang,
    String? name,
    Value<String?> typeLine = const Value.absent(),
    Value<String?> text$ = const Value.absent(),
  }) => CardTranslation(
    oracleId: oracleId ?? this.oracleId,
    lang: lang ?? this.lang,
    name: name ?? this.name,
    typeLine: typeLine.present ? typeLine.value : this.typeLine,
    text$: text$.present ? text$.value : this.text$,
  );
  CardTranslation copyWithCompanion(CardTranslationsCompanion data) {
    return CardTranslation(
      oracleId: data.oracleId.present ? data.oracleId.value : this.oracleId,
      lang: data.lang.present ? data.lang.value : this.lang,
      name: data.name.present ? data.name.value : this.name,
      typeLine: data.typeLine.present ? data.typeLine.value : this.typeLine,
      text$: data.text$.present ? data.text$.value : this.text$,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CardTranslation(')
          ..write('oracleId: $oracleId, ')
          ..write('lang: $lang, ')
          ..write('name: $name, ')
          ..write('typeLine: $typeLine, ')
          ..write('text\$: ${text$}')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(oracleId, lang, name, typeLine, text$);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CardTranslation &&
          other.oracleId == this.oracleId &&
          other.lang == this.lang &&
          other.name == this.name &&
          other.typeLine == this.typeLine &&
          other.text$ == this.text$);
}

class CardTranslationsCompanion extends UpdateCompanion<CardTranslation> {
  final Value<int> oracleId;
  final Value<String> lang;
  final Value<String> name;
  final Value<String?> typeLine;
  final Value<String?> text$;
  const CardTranslationsCompanion({
    this.oracleId = const Value.absent(),
    this.lang = const Value.absent(),
    this.name = const Value.absent(),
    this.typeLine = const Value.absent(),
    this.text$ = const Value.absent(),
  });
  CardTranslationsCompanion.insert({
    required int oracleId,
    required String lang,
    required String name,
    this.typeLine = const Value.absent(),
    this.text$ = const Value.absent(),
  }) : oracleId = Value(oracleId),
       lang = Value(lang),
       name = Value(name);
  static Insertable<CardTranslation> custom({
    Expression<int>? oracleId,
    Expression<String>? lang,
    Expression<String>? name,
    Expression<String>? typeLine,
    Expression<String>? text$,
  }) {
    return RawValuesInsertable({
      if (oracleId != null) 'oracle_id': oracleId,
      if (lang != null) 'lang': lang,
      if (name != null) 'name': name,
      if (typeLine != null) 'type_line': typeLine,
      if (text$ != null) 'text': text$,
    });
  }

  CardTranslationsCompanion copyWith({
    Value<int>? oracleId,
    Value<String>? lang,
    Value<String>? name,
    Value<String?>? typeLine,
    Value<String?>? text$,
  }) {
    return CardTranslationsCompanion(
      oracleId: oracleId ?? this.oracleId,
      lang: lang ?? this.lang,
      name: name ?? this.name,
      typeLine: typeLine ?? this.typeLine,
      text$: text$ ?? this.text$,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (oracleId.present) {
      map['oracle_id'] = Variable<int>(oracleId.value);
    }
    if (lang.present) {
      map['lang'] = Variable<String>(lang.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (typeLine.present) {
      map['type_line'] = Variable<String>(typeLine.value);
    }
    if (text$.present) {
      map['text'] = Variable<String>(text$.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CardTranslationsCompanion(')
          ..write('oracleId: $oracleId, ')
          ..write('lang: $lang, ')
          ..write('name: $name, ')
          ..write('typeLine: $typeLine, ')
          ..write('text\$: ${text$}')
          ..write(')'))
        .toString();
  }
}

class CardFaceTranslations extends Table
    with TableInfo<CardFaceTranslations, CardFaceTranslation> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  CardFaceTranslations(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _oracleIdMeta = const VerificationMeta(
    'oracleId',
  );
  late final GeneratedColumn<int> oracleId = GeneratedColumn<int>(
    'oracle_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL REFERENCES oracle_cards(id)',
  );
  static const VerificationMeta _langMeta = const VerificationMeta('lang');
  late final GeneratedColumn<String> lang = GeneratedColumn<String>(
    'lang',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _faceIndexMeta = const VerificationMeta(
    'faceIndex',
  );
  late final GeneratedColumn<int> faceIndex = GeneratedColumn<int>(
    'face_index',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _typeLineMeta = const VerificationMeta(
    'typeLine',
  );
  late final GeneratedColumn<String> typeLine = GeneratedColumn<String>(
    'type_line',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _text$Meta = const VerificationMeta('text\$');
  late final GeneratedColumn<String> text$ = GeneratedColumn<String>(
    'text',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  @override
  List<GeneratedColumn> get $columns => [
    oracleId,
    lang,
    faceIndex,
    name,
    typeLine,
    text$,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'card_face_translations';
  @override
  VerificationContext validateIntegrity(
    Insertable<CardFaceTranslation> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('oracle_id')) {
      context.handle(
        _oracleIdMeta,
        oracleId.isAcceptableOrUnknown(data['oracle_id']!, _oracleIdMeta),
      );
    } else if (isInserting) {
      context.missing(_oracleIdMeta);
    }
    if (data.containsKey('lang')) {
      context.handle(
        _langMeta,
        lang.isAcceptableOrUnknown(data['lang']!, _langMeta),
      );
    } else if (isInserting) {
      context.missing(_langMeta);
    }
    if (data.containsKey('face_index')) {
      context.handle(
        _faceIndexMeta,
        faceIndex.isAcceptableOrUnknown(data['face_index']!, _faceIndexMeta),
      );
    } else if (isInserting) {
      context.missing(_faceIndexMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('type_line')) {
      context.handle(
        _typeLineMeta,
        typeLine.isAcceptableOrUnknown(data['type_line']!, _typeLineMeta),
      );
    }
    if (data.containsKey('text')) {
      context.handle(
        _text$Meta,
        text$.isAcceptableOrUnknown(data['text']!, _text$Meta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {oracleId, lang, faceIndex};
  @override
  CardFaceTranslation map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CardFaceTranslation(
      oracleId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}oracle_id'],
      )!,
      lang: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}lang'],
      )!,
      faceIndex: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}face_index'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      typeLine: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}type_line'],
      ),
      text$: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}text'],
      ),
    );
  }

  @override
  CardFaceTranslations createAlias(String alias) {
    return CardFaceTranslations(attachedDatabase, alias);
  }

  @override
  bool get withoutRowId => true;
  @override
  List<String> get customConstraints => const [
    'PRIMARY KEY(oracle_id, lang, face_index)',
  ];
  @override
  bool get dontWriteConstraints => true;
}

class CardFaceTranslation extends DataClass
    implements Insertable<CardFaceTranslation> {
  final int oracleId;
  final String lang;
  final int faceIndex;
  final String name;
  final String? typeLine;
  final String? text$;
  const CardFaceTranslation({
    required this.oracleId,
    required this.lang,
    required this.faceIndex,
    required this.name,
    this.typeLine,
    this.text$,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['oracle_id'] = Variable<int>(oracleId);
    map['lang'] = Variable<String>(lang);
    map['face_index'] = Variable<int>(faceIndex);
    map['name'] = Variable<String>(name);
    if (!nullToAbsent || typeLine != null) {
      map['type_line'] = Variable<String>(typeLine);
    }
    if (!nullToAbsent || text$ != null) {
      map['text'] = Variable<String>(text$);
    }
    return map;
  }

  CardFaceTranslationsCompanion toCompanion(bool nullToAbsent) {
    return CardFaceTranslationsCompanion(
      oracleId: Value(oracleId),
      lang: Value(lang),
      faceIndex: Value(faceIndex),
      name: Value(name),
      typeLine: typeLine == null && nullToAbsent
          ? const Value.absent()
          : Value(typeLine),
      text$: text$ == null && nullToAbsent
          ? const Value.absent()
          : Value(text$),
    );
  }

  factory CardFaceTranslation.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CardFaceTranslation(
      oracleId: serializer.fromJson<int>(json['oracle_id']),
      lang: serializer.fromJson<String>(json['lang']),
      faceIndex: serializer.fromJson<int>(json['face_index']),
      name: serializer.fromJson<String>(json['name']),
      typeLine: serializer.fromJson<String?>(json['type_line']),
      text$: serializer.fromJson<String?>(json['text']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'oracle_id': serializer.toJson<int>(oracleId),
      'lang': serializer.toJson<String>(lang),
      'face_index': serializer.toJson<int>(faceIndex),
      'name': serializer.toJson<String>(name),
      'type_line': serializer.toJson<String?>(typeLine),
      'text': serializer.toJson<String?>(text$),
    };
  }

  CardFaceTranslation copyWith({
    int? oracleId,
    String? lang,
    int? faceIndex,
    String? name,
    Value<String?> typeLine = const Value.absent(),
    Value<String?> text$ = const Value.absent(),
  }) => CardFaceTranslation(
    oracleId: oracleId ?? this.oracleId,
    lang: lang ?? this.lang,
    faceIndex: faceIndex ?? this.faceIndex,
    name: name ?? this.name,
    typeLine: typeLine.present ? typeLine.value : this.typeLine,
    text$: text$.present ? text$.value : this.text$,
  );
  CardFaceTranslation copyWithCompanion(CardFaceTranslationsCompanion data) {
    return CardFaceTranslation(
      oracleId: data.oracleId.present ? data.oracleId.value : this.oracleId,
      lang: data.lang.present ? data.lang.value : this.lang,
      faceIndex: data.faceIndex.present ? data.faceIndex.value : this.faceIndex,
      name: data.name.present ? data.name.value : this.name,
      typeLine: data.typeLine.present ? data.typeLine.value : this.typeLine,
      text$: data.text$.present ? data.text$.value : this.text$,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CardFaceTranslation(')
          ..write('oracleId: $oracleId, ')
          ..write('lang: $lang, ')
          ..write('faceIndex: $faceIndex, ')
          ..write('name: $name, ')
          ..write('typeLine: $typeLine, ')
          ..write('text\$: ${text$}')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(oracleId, lang, faceIndex, name, typeLine, text$);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CardFaceTranslation &&
          other.oracleId == this.oracleId &&
          other.lang == this.lang &&
          other.faceIndex == this.faceIndex &&
          other.name == this.name &&
          other.typeLine == this.typeLine &&
          other.text$ == this.text$);
}

class CardFaceTranslationsCompanion
    extends UpdateCompanion<CardFaceTranslation> {
  final Value<int> oracleId;
  final Value<String> lang;
  final Value<int> faceIndex;
  final Value<String> name;
  final Value<String?> typeLine;
  final Value<String?> text$;
  const CardFaceTranslationsCompanion({
    this.oracleId = const Value.absent(),
    this.lang = const Value.absent(),
    this.faceIndex = const Value.absent(),
    this.name = const Value.absent(),
    this.typeLine = const Value.absent(),
    this.text$ = const Value.absent(),
  });
  CardFaceTranslationsCompanion.insert({
    required int oracleId,
    required String lang,
    required int faceIndex,
    required String name,
    this.typeLine = const Value.absent(),
    this.text$ = const Value.absent(),
  }) : oracleId = Value(oracleId),
       lang = Value(lang),
       faceIndex = Value(faceIndex),
       name = Value(name);
  static Insertable<CardFaceTranslation> custom({
    Expression<int>? oracleId,
    Expression<String>? lang,
    Expression<int>? faceIndex,
    Expression<String>? name,
    Expression<String>? typeLine,
    Expression<String>? text$,
  }) {
    return RawValuesInsertable({
      if (oracleId != null) 'oracle_id': oracleId,
      if (lang != null) 'lang': lang,
      if (faceIndex != null) 'face_index': faceIndex,
      if (name != null) 'name': name,
      if (typeLine != null) 'type_line': typeLine,
      if (text$ != null) 'text': text$,
    });
  }

  CardFaceTranslationsCompanion copyWith({
    Value<int>? oracleId,
    Value<String>? lang,
    Value<int>? faceIndex,
    Value<String>? name,
    Value<String?>? typeLine,
    Value<String?>? text$,
  }) {
    return CardFaceTranslationsCompanion(
      oracleId: oracleId ?? this.oracleId,
      lang: lang ?? this.lang,
      faceIndex: faceIndex ?? this.faceIndex,
      name: name ?? this.name,
      typeLine: typeLine ?? this.typeLine,
      text$: text$ ?? this.text$,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (oracleId.present) {
      map['oracle_id'] = Variable<int>(oracleId.value);
    }
    if (lang.present) {
      map['lang'] = Variable<String>(lang.value);
    }
    if (faceIndex.present) {
      map['face_index'] = Variable<int>(faceIndex.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (typeLine.present) {
      map['type_line'] = Variable<String>(typeLine.value);
    }
    if (text$.present) {
      map['text'] = Variable<String>(text$.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CardFaceTranslationsCompanion(')
          ..write('oracleId: $oracleId, ')
          ..write('lang: $lang, ')
          ..write('faceIndex: $faceIndex, ')
          ..write('name: $name, ')
          ..write('typeLine: $typeLine, ')
          ..write('text\$: ${text$}')
          ..write(')'))
        .toString();
  }
}

class PriceTrends extends Table with TableInfo<PriceTrends, PriceTrend> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  PriceTrends(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _printingIdMeta = const VerificationMeta(
    'printingId',
  );
  late final GeneratedColumn<int> printingId = GeneratedColumn<int>(
    'printing_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: 'PRIMARY KEY REFERENCES printings(id)',
  );
  static const VerificationMeta _price1dCentsMeta = const VerificationMeta(
    'price1dCents',
  );
  late final GeneratedColumn<int> price1dCents = GeneratedColumn<int>(
    'price_1d_cents',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _price7dCentsMeta = const VerificationMeta(
    'price7dCents',
  );
  late final GeneratedColumn<int> price7dCents = GeneratedColumn<int>(
    'price_7d_cents',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _price30dCentsMeta = const VerificationMeta(
    'price30dCents',
  );
  late final GeneratedColumn<int> price30dCents = GeneratedColumn<int>(
    'price_30d_cents',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  @override
  List<GeneratedColumn> get $columns => [
    printingId,
    price1dCents,
    price7dCents,
    price30dCents,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'price_trends';
  @override
  VerificationContext validateIntegrity(
    Insertable<PriceTrend> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('printing_id')) {
      context.handle(
        _printingIdMeta,
        printingId.isAcceptableOrUnknown(data['printing_id']!, _printingIdMeta),
      );
    }
    if (data.containsKey('price_1d_cents')) {
      context.handle(
        _price1dCentsMeta,
        price1dCents.isAcceptableOrUnknown(
          data['price_1d_cents']!,
          _price1dCentsMeta,
        ),
      );
    }
    if (data.containsKey('price_7d_cents')) {
      context.handle(
        _price7dCentsMeta,
        price7dCents.isAcceptableOrUnknown(
          data['price_7d_cents']!,
          _price7dCentsMeta,
        ),
      );
    }
    if (data.containsKey('price_30d_cents')) {
      context.handle(
        _price30dCentsMeta,
        price30dCents.isAcceptableOrUnknown(
          data['price_30d_cents']!,
          _price30dCentsMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {printingId};
  @override
  PriceTrend map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PriceTrend(
      printingId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}printing_id'],
      )!,
      price1dCents: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}price_1d_cents'],
      ),
      price7dCents: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}price_7d_cents'],
      ),
      price30dCents: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}price_30d_cents'],
      ),
    );
  }

  @override
  PriceTrends createAlias(String alias) {
    return PriceTrends(attachedDatabase, alias);
  }

  @override
  bool get dontWriteConstraints => true;
}

class PriceTrend extends DataClass implements Insertable<PriceTrend> {
  final int printingId;
  final int? price1dCents;
  final int? price7dCents;
  final int? price30dCents;
  const PriceTrend({
    required this.printingId,
    this.price1dCents,
    this.price7dCents,
    this.price30dCents,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['printing_id'] = Variable<int>(printingId);
    if (!nullToAbsent || price1dCents != null) {
      map['price_1d_cents'] = Variable<int>(price1dCents);
    }
    if (!nullToAbsent || price7dCents != null) {
      map['price_7d_cents'] = Variable<int>(price7dCents);
    }
    if (!nullToAbsent || price30dCents != null) {
      map['price_30d_cents'] = Variable<int>(price30dCents);
    }
    return map;
  }

  PriceTrendsCompanion toCompanion(bool nullToAbsent) {
    return PriceTrendsCompanion(
      printingId: Value(printingId),
      price1dCents: price1dCents == null && nullToAbsent
          ? const Value.absent()
          : Value(price1dCents),
      price7dCents: price7dCents == null && nullToAbsent
          ? const Value.absent()
          : Value(price7dCents),
      price30dCents: price30dCents == null && nullToAbsent
          ? const Value.absent()
          : Value(price30dCents),
    );
  }

  factory PriceTrend.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PriceTrend(
      printingId: serializer.fromJson<int>(json['printing_id']),
      price1dCents: serializer.fromJson<int?>(json['price_1d_cents']),
      price7dCents: serializer.fromJson<int?>(json['price_7d_cents']),
      price30dCents: serializer.fromJson<int?>(json['price_30d_cents']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'printing_id': serializer.toJson<int>(printingId),
      'price_1d_cents': serializer.toJson<int?>(price1dCents),
      'price_7d_cents': serializer.toJson<int?>(price7dCents),
      'price_30d_cents': serializer.toJson<int?>(price30dCents),
    };
  }

  PriceTrend copyWith({
    int? printingId,
    Value<int?> price1dCents = const Value.absent(),
    Value<int?> price7dCents = const Value.absent(),
    Value<int?> price30dCents = const Value.absent(),
  }) => PriceTrend(
    printingId: printingId ?? this.printingId,
    price1dCents: price1dCents.present ? price1dCents.value : this.price1dCents,
    price7dCents: price7dCents.present ? price7dCents.value : this.price7dCents,
    price30dCents: price30dCents.present
        ? price30dCents.value
        : this.price30dCents,
  );
  PriceTrend copyWithCompanion(PriceTrendsCompanion data) {
    return PriceTrend(
      printingId: data.printingId.present
          ? data.printingId.value
          : this.printingId,
      price1dCents: data.price1dCents.present
          ? data.price1dCents.value
          : this.price1dCents,
      price7dCents: data.price7dCents.present
          ? data.price7dCents.value
          : this.price7dCents,
      price30dCents: data.price30dCents.present
          ? data.price30dCents.value
          : this.price30dCents,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PriceTrend(')
          ..write('printingId: $printingId, ')
          ..write('price1dCents: $price1dCents, ')
          ..write('price7dCents: $price7dCents, ')
          ..write('price30dCents: $price30dCents')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(printingId, price1dCents, price7dCents, price30dCents);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PriceTrend &&
          other.printingId == this.printingId &&
          other.price1dCents == this.price1dCents &&
          other.price7dCents == this.price7dCents &&
          other.price30dCents == this.price30dCents);
}

class PriceTrendsCompanion extends UpdateCompanion<PriceTrend> {
  final Value<int> printingId;
  final Value<int?> price1dCents;
  final Value<int?> price7dCents;
  final Value<int?> price30dCents;
  const PriceTrendsCompanion({
    this.printingId = const Value.absent(),
    this.price1dCents = const Value.absent(),
    this.price7dCents = const Value.absent(),
    this.price30dCents = const Value.absent(),
  });
  PriceTrendsCompanion.insert({
    this.printingId = const Value.absent(),
    this.price1dCents = const Value.absent(),
    this.price7dCents = const Value.absent(),
    this.price30dCents = const Value.absent(),
  });
  static Insertable<PriceTrend> custom({
    Expression<int>? printingId,
    Expression<int>? price1dCents,
    Expression<int>? price7dCents,
    Expression<int>? price30dCents,
  }) {
    return RawValuesInsertable({
      if (printingId != null) 'printing_id': printingId,
      if (price1dCents != null) 'price_1d_cents': price1dCents,
      if (price7dCents != null) 'price_7d_cents': price7dCents,
      if (price30dCents != null) 'price_30d_cents': price30dCents,
    });
  }

  PriceTrendsCompanion copyWith({
    Value<int>? printingId,
    Value<int?>? price1dCents,
    Value<int?>? price7dCents,
    Value<int?>? price30dCents,
  }) {
    return PriceTrendsCompanion(
      printingId: printingId ?? this.printingId,
      price1dCents: price1dCents ?? this.price1dCents,
      price7dCents: price7dCents ?? this.price7dCents,
      price30dCents: price30dCents ?? this.price30dCents,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (printingId.present) {
      map['printing_id'] = Variable<int>(printingId.value);
    }
    if (price1dCents.present) {
      map['price_1d_cents'] = Variable<int>(price1dCents.value);
    }
    if (price7dCents.present) {
      map['price_7d_cents'] = Variable<int>(price7dCents.value);
    }
    if (price30dCents.present) {
      map['price_30d_cents'] = Variable<int>(price30dCents.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PriceTrendsCompanion(')
          ..write('printingId: $printingId, ')
          ..write('price1dCents: $price1dCents, ')
          ..write('price7dCents: $price7dCents, ')
          ..write('price30dCents: $price30dCents')
          ..write(')'))
        .toString();
  }
}

class NamesFts extends Table
    with TableInfo<NamesFts, NamesFt>, VirtualTableInfo<NamesFts, NamesFt> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  NamesFts(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: '',
  );
  static const VerificationMeta _nameItMeta = const VerificationMeta('nameIt');
  late final GeneratedColumn<String> nameIt = GeneratedColumn<String>(
    'name_it',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: '',
  );
  @override
  List<GeneratedColumn> get $columns => [name, nameIt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'names_fts';
  @override
  VerificationContext validateIntegrity(
    Insertable<NamesFt> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('name_it')) {
      context.handle(
        _nameItMeta,
        nameIt.isAcceptableOrUnknown(data['name_it']!, _nameItMeta),
      );
    } else if (isInserting) {
      context.missing(_nameItMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => const {};
  @override
  NamesFt map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return NamesFt(
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      nameIt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name_it'],
      )!,
    );
  }

  @override
  NamesFts createAlias(String alias) {
    return NamesFts(attachedDatabase, alias);
  }

  @override
  bool get dontWriteConstraints => true;
  @override
  String get moduleAndArgs =>
      'fts5(name, name_it, content = \'\', tokenize = \'trigram remove_diacritics 1\')';
}

class NamesFt extends DataClass implements Insertable<NamesFt> {
  final String name;
  final String nameIt;
  const NamesFt({required this.name, required this.nameIt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['name'] = Variable<String>(name);
    map['name_it'] = Variable<String>(nameIt);
    return map;
  }

  NamesFtsCompanion toCompanion(bool nullToAbsent) {
    return NamesFtsCompanion(name: Value(name), nameIt: Value(nameIt));
  }

  factory NamesFt.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return NamesFt(
      name: serializer.fromJson<String>(json['name']),
      nameIt: serializer.fromJson<String>(json['name_it']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'name': serializer.toJson<String>(name),
      'name_it': serializer.toJson<String>(nameIt),
    };
  }

  NamesFt copyWith({String? name, String? nameIt}) =>
      NamesFt(name: name ?? this.name, nameIt: nameIt ?? this.nameIt);
  NamesFt copyWithCompanion(NamesFtsCompanion data) {
    return NamesFt(
      name: data.name.present ? data.name.value : this.name,
      nameIt: data.nameIt.present ? data.nameIt.value : this.nameIt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('NamesFt(')
          ..write('name: $name, ')
          ..write('nameIt: $nameIt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(name, nameIt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is NamesFt &&
          other.name == this.name &&
          other.nameIt == this.nameIt);
}

class NamesFtsCompanion extends UpdateCompanion<NamesFt> {
  final Value<String> name;
  final Value<String> nameIt;
  final Value<int> rowid;
  const NamesFtsCompanion({
    this.name = const Value.absent(),
    this.nameIt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  NamesFtsCompanion.insert({
    required String name,
    required String nameIt,
    this.rowid = const Value.absent(),
  }) : name = Value(name),
       nameIt = Value(nameIt);
  static Insertable<NamesFt> custom({
    Expression<String>? name,
    Expression<String>? nameIt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (name != null) 'name': name,
      if (nameIt != null) 'name_it': nameIt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  NamesFtsCompanion copyWith({
    Value<String>? name,
    Value<String>? nameIt,
    Value<int>? rowid,
  }) {
    return NamesFtsCompanion(
      name: name ?? this.name,
      nameIt: nameIt ?? this.nameIt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (nameIt.present) {
      map['name_it'] = Variable<String>(nameIt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('NamesFtsCompanion(')
          ..write('name: $name, ')
          ..write('nameIt: $nameIt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class TextFts extends Table
    with TableInfo<TextFts, TextFt>, VirtualTableInfo<TextFts, TextFt> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  TextFts(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _typeLineMeta = const VerificationMeta(
    'typeLine',
  );
  late final GeneratedColumn<String> typeLine = GeneratedColumn<String>(
    'type_line',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: '',
  );
  static const VerificationMeta _oracleTextMeta = const VerificationMeta(
    'oracleText',
  );
  late final GeneratedColumn<String> oracleText = GeneratedColumn<String>(
    'oracle_text',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: '',
  );
  static const VerificationMeta _typeLineItMeta = const VerificationMeta(
    'typeLineIt',
  );
  late final GeneratedColumn<String> typeLineIt = GeneratedColumn<String>(
    'type_line_it',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: '',
  );
  static const VerificationMeta _textItMeta = const VerificationMeta('textIt');
  late final GeneratedColumn<String> textIt = GeneratedColumn<String>(
    'text_it',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: '',
  );
  @override
  List<GeneratedColumn> get $columns => [
    typeLine,
    oracleText,
    typeLineIt,
    textIt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'text_fts';
  @override
  VerificationContext validateIntegrity(
    Insertable<TextFt> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('type_line')) {
      context.handle(
        _typeLineMeta,
        typeLine.isAcceptableOrUnknown(data['type_line']!, _typeLineMeta),
      );
    } else if (isInserting) {
      context.missing(_typeLineMeta);
    }
    if (data.containsKey('oracle_text')) {
      context.handle(
        _oracleTextMeta,
        oracleText.isAcceptableOrUnknown(data['oracle_text']!, _oracleTextMeta),
      );
    } else if (isInserting) {
      context.missing(_oracleTextMeta);
    }
    if (data.containsKey('type_line_it')) {
      context.handle(
        _typeLineItMeta,
        typeLineIt.isAcceptableOrUnknown(
          data['type_line_it']!,
          _typeLineItMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_typeLineItMeta);
    }
    if (data.containsKey('text_it')) {
      context.handle(
        _textItMeta,
        textIt.isAcceptableOrUnknown(data['text_it']!, _textItMeta),
      );
    } else if (isInserting) {
      context.missing(_textItMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => const {};
  @override
  TextFt map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return TextFt(
      typeLine: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}type_line'],
      )!,
      oracleText: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}oracle_text'],
      )!,
      typeLineIt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}type_line_it'],
      )!,
      textIt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}text_it'],
      )!,
    );
  }

  @override
  TextFts createAlias(String alias) {
    return TextFts(attachedDatabase, alias);
  }

  @override
  bool get dontWriteConstraints => true;
  @override
  String get moduleAndArgs =>
      'fts5(type_line, oracle_text, type_line_it, text_it, content = \'\', tokenize = \'unicode61 remove_diacritics 2\')';
}

class TextFt extends DataClass implements Insertable<TextFt> {
  final String typeLine;
  final String oracleText;
  final String typeLineIt;
  final String textIt;
  const TextFt({
    required this.typeLine,
    required this.oracleText,
    required this.typeLineIt,
    required this.textIt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['type_line'] = Variable<String>(typeLine);
    map['oracle_text'] = Variable<String>(oracleText);
    map['type_line_it'] = Variable<String>(typeLineIt);
    map['text_it'] = Variable<String>(textIt);
    return map;
  }

  TextFtsCompanion toCompanion(bool nullToAbsent) {
    return TextFtsCompanion(
      typeLine: Value(typeLine),
      oracleText: Value(oracleText),
      typeLineIt: Value(typeLineIt),
      textIt: Value(textIt),
    );
  }

  factory TextFt.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return TextFt(
      typeLine: serializer.fromJson<String>(json['type_line']),
      oracleText: serializer.fromJson<String>(json['oracle_text']),
      typeLineIt: serializer.fromJson<String>(json['type_line_it']),
      textIt: serializer.fromJson<String>(json['text_it']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'type_line': serializer.toJson<String>(typeLine),
      'oracle_text': serializer.toJson<String>(oracleText),
      'type_line_it': serializer.toJson<String>(typeLineIt),
      'text_it': serializer.toJson<String>(textIt),
    };
  }

  TextFt copyWith({
    String? typeLine,
    String? oracleText,
    String? typeLineIt,
    String? textIt,
  }) => TextFt(
    typeLine: typeLine ?? this.typeLine,
    oracleText: oracleText ?? this.oracleText,
    typeLineIt: typeLineIt ?? this.typeLineIt,
    textIt: textIt ?? this.textIt,
  );
  TextFt copyWithCompanion(TextFtsCompanion data) {
    return TextFt(
      typeLine: data.typeLine.present ? data.typeLine.value : this.typeLine,
      oracleText: data.oracleText.present
          ? data.oracleText.value
          : this.oracleText,
      typeLineIt: data.typeLineIt.present
          ? data.typeLineIt.value
          : this.typeLineIt,
      textIt: data.textIt.present ? data.textIt.value : this.textIt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('TextFt(')
          ..write('typeLine: $typeLine, ')
          ..write('oracleText: $oracleText, ')
          ..write('typeLineIt: $typeLineIt, ')
          ..write('textIt: $textIt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(typeLine, oracleText, typeLineIt, textIt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is TextFt &&
          other.typeLine == this.typeLine &&
          other.oracleText == this.oracleText &&
          other.typeLineIt == this.typeLineIt &&
          other.textIt == this.textIt);
}

class TextFtsCompanion extends UpdateCompanion<TextFt> {
  final Value<String> typeLine;
  final Value<String> oracleText;
  final Value<String> typeLineIt;
  final Value<String> textIt;
  final Value<int> rowid;
  const TextFtsCompanion({
    this.typeLine = const Value.absent(),
    this.oracleText = const Value.absent(),
    this.typeLineIt = const Value.absent(),
    this.textIt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  TextFtsCompanion.insert({
    required String typeLine,
    required String oracleText,
    required String typeLineIt,
    required String textIt,
    this.rowid = const Value.absent(),
  }) : typeLine = Value(typeLine),
       oracleText = Value(oracleText),
       typeLineIt = Value(typeLineIt),
       textIt = Value(textIt);
  static Insertable<TextFt> custom({
    Expression<String>? typeLine,
    Expression<String>? oracleText,
    Expression<String>? typeLineIt,
    Expression<String>? textIt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (typeLine != null) 'type_line': typeLine,
      if (oracleText != null) 'oracle_text': oracleText,
      if (typeLineIt != null) 'type_line_it': typeLineIt,
      if (textIt != null) 'text_it': textIt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  TextFtsCompanion copyWith({
    Value<String>? typeLine,
    Value<String>? oracleText,
    Value<String>? typeLineIt,
    Value<String>? textIt,
    Value<int>? rowid,
  }) {
    return TextFtsCompanion(
      typeLine: typeLine ?? this.typeLine,
      oracleText: oracleText ?? this.oracleText,
      typeLineIt: typeLineIt ?? this.typeLineIt,
      textIt: textIt ?? this.textIt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (typeLine.present) {
      map['type_line'] = Variable<String>(typeLine.value);
    }
    if (oracleText.present) {
      map['oracle_text'] = Variable<String>(oracleText.value);
    }
    if (typeLineIt.present) {
      map['type_line_it'] = Variable<String>(typeLineIt.value);
    }
    if (textIt.present) {
      map['text_it'] = Variable<String>(textIt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TextFtsCompanion(')
          ..write('typeLine: $typeLine, ')
          ..write('oracleText: $oracleText, ')
          ..write('typeLineIt: $typeLineIt, ')
          ..write('textIt: $textIt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$CatalogDatabase extends GeneratedDatabase {
  _$CatalogDatabase(QueryExecutor e) : super(e);
  $CatalogDatabaseManager get managers => $CatalogDatabaseManager(this);
  late final Meta meta = Meta(this);
  late final Sets sets = Sets(this);
  late final OracleCards oracleCards = OracleCards(this);
  late final Index idxOracleName = Index(
    'idx_oracle_name',
    'CREATE INDEX idx_oracle_name ON oracle_cards (name)',
  );
  late final Index idxOracleCmc = Index(
    'idx_oracle_cmc',
    'CREATE INDEX idx_oracle_cmc ON oracle_cards (cmc)',
  );
  late final Index idxOracleColors = Index(
    'idx_oracle_colors',
    'CREATE INDEX idx_oracle_colors ON oracle_cards (colors)',
  );
  late final Index idxOracleColorIdentity = Index(
    'idx_oracle_color_identity',
    'CREATE INDEX idx_oracle_color_identity ON oracle_cards (color_identity)',
  );
  late final Index idxOracleMinPrice = Index(
    'idx_oracle_min_price',
    'CREATE INDEX idx_oracle_min_price ON oracle_cards (min_price_eur_cents)',
  );
  late final CardFaces cardFaces = CardFaces(this);
  late final Printings printings = Printings(this);
  late final Index idxPrintingsOracle = Index(
    'idx_printings_oracle',
    'CREATE INDEX idx_printings_oracle ON printings (oracle_id)',
  );
  late final Index idxPrintingsSetCn = Index(
    'idx_printings_set_cn',
    'CREATE INDEX idx_printings_set_cn ON printings (set_code, collector_number)',
  );
  late final Index idxPrintingsPrice = Index(
    'idx_printings_price',
    'CREATE INDEX idx_printings_price ON printings (price_eur_cents)',
  );
  late final CardTranslations cardTranslations = CardTranslations(this);
  late final CardFaceTranslations cardFaceTranslations = CardFaceTranslations(
    this,
  );
  late final PriceTrends priceTrends = PriceTrends(this);
  late final NamesFts namesFts = NamesFts(this);
  late final TextFts textFts = TextFts(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    meta,
    sets,
    oracleCards,
    idxOracleName,
    idxOracleCmc,
    idxOracleColors,
    idxOracleColorIdentity,
    idxOracleMinPrice,
    cardFaces,
    printings,
    idxPrintingsOracle,
    idxPrintingsSetCn,
    idxPrintingsPrice,
    cardTranslations,
    cardFaceTranslations,
    priceTrends,
    namesFts,
    textFts,
  ];
  @override
  DriftDatabaseOptions get options =>
      const DriftDatabaseOptions(storeDateTimeAsText: true);
}

typedef $MetaCreateCompanionBuilder = MetaCompanion Function({
  Value<String?> key,
  required String value,
});
typedef $MetaUpdateCompanionBuilder = MetaCompanion Function({
  Value<String?> key,
  Value<String> value,
});

class $MetaFilterComposer extends Composer<_$CatalogDatabase, Meta> {
  $MetaFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get key => $composableBuilder(
    column: $table.key,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnFilters(column),
  );
}

class $MetaOrderingComposer extends Composer<_$CatalogDatabase, Meta> {
  $MetaOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get key => $composableBuilder(
    column: $table.key,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnOrderings(column),
  );
}

class $MetaAnnotationComposer extends Composer<_$CatalogDatabase, Meta> {
  $MetaAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get key =>
      $composableBuilder(column: $table.key, builder: (column) => column);

  GeneratedColumn<String> get value =>
      $composableBuilder(column: $table.value, builder: (column) => column);
}

class $MetaTableManager
    extends
        RootTableManager<
          _$CatalogDatabase,
          Meta,
          CatalogMetaEntry,
          $MetaFilterComposer,
          $MetaOrderingComposer,
          $MetaAnnotationComposer,
          $MetaCreateCompanionBuilder,
          $MetaUpdateCompanionBuilder,
          (
            CatalogMetaEntry,
            BaseReferences<_$CatalogDatabase, Meta, CatalogMetaEntry>,
          ),
          CatalogMetaEntry,
          PrefetchHooks Function()
        > {
  $MetaTableManager(_$CatalogDatabase db, Meta table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $MetaFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $MetaOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $MetaAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String?> key = const Value.absent(),
            Value<String> value = const Value.absent(),
          }) => MetaCompanion(key: key, value: value),
          createCompanionCallback: ({
            Value<String?> key = const Value.absent(),
            required String value,
          }) => MetaCompanion.insert(key: key, value: value),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<Meta, CatalogMetaEntry>(table),
                  BaseReferences<_$CatalogDatabase, Meta, CatalogMetaEntry>(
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

typedef $MetaProcessedTableManager =
    ProcessedTableManager<
      _$CatalogDatabase,
      Meta,
      CatalogMetaEntry,
      $MetaFilterComposer,
      $MetaOrderingComposer,
      $MetaAnnotationComposer,
      $MetaCreateCompanionBuilder,
      $MetaUpdateCompanionBuilder,
      (
        CatalogMetaEntry,
        BaseReferences<_$CatalogDatabase, Meta, CatalogMetaEntry>,
      ),
      CatalogMetaEntry,
      PrefetchHooks Function()
    >;
typedef $SetsCreateCompanionBuilder = SetsCompanion Function({
  Value<String?> code,
  required String name,
  Value<String?> setType,
  Value<String?> releasedAt,
  Value<int?> cardCount,
  Value<String?> iconSvgUri,
});
typedef $SetsUpdateCompanionBuilder = SetsCompanion Function({
  Value<String?> code,
  Value<String> name,
  Value<String?> setType,
  Value<String?> releasedAt,
  Value<int?> cardCount,
  Value<String?> iconSvgUri,
});

class $SetsFilterComposer extends Composer<_$CatalogDatabase, Sets> {
  $SetsFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get code => $composableBuilder(
    column: $table.code,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get setType => $composableBuilder(
    column: $table.setType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get releasedAt => $composableBuilder(
    column: $table.releasedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get cardCount => $composableBuilder(
    column: $table.cardCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get iconSvgUri => $composableBuilder(
    column: $table.iconSvgUri,
    builder: (column) => ColumnFilters(column),
  );
}

class $SetsOrderingComposer extends Composer<_$CatalogDatabase, Sets> {
  $SetsOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get code => $composableBuilder(
    column: $table.code,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get setType => $composableBuilder(
    column: $table.setType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get releasedAt => $composableBuilder(
    column: $table.releasedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get cardCount => $composableBuilder(
    column: $table.cardCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get iconSvgUri => $composableBuilder(
    column: $table.iconSvgUri,
    builder: (column) => ColumnOrderings(column),
  );
}

class $SetsAnnotationComposer extends Composer<_$CatalogDatabase, Sets> {
  $SetsAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get code =>
      $composableBuilder(column: $table.code, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get setType =>
      $composableBuilder(column: $table.setType, builder: (column) => column);

  GeneratedColumn<String> get releasedAt => $composableBuilder(
    column: $table.releasedAt,
    builder: (column) => column,
  );

  GeneratedColumn<int> get cardCount =>
      $composableBuilder(column: $table.cardCount, builder: (column) => column);

  GeneratedColumn<String> get iconSvgUri => $composableBuilder(
    column: $table.iconSvgUri,
    builder: (column) => column,
  );
}

class $SetsTableManager
    extends
        RootTableManager<
          _$CatalogDatabase,
          Sets,
          CardSet,
          $SetsFilterComposer,
          $SetsOrderingComposer,
          $SetsAnnotationComposer,
          $SetsCreateCompanionBuilder,
          $SetsUpdateCompanionBuilder,
          (CardSet, BaseReferences<_$CatalogDatabase, Sets, CardSet>),
          CardSet,
          PrefetchHooks Function()
        > {
  $SetsTableManager(_$CatalogDatabase db, Sets table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $SetsFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $SetsOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $SetsAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String?> code = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String?> setType = const Value.absent(),
                Value<String?> releasedAt = const Value.absent(),
                Value<int?> cardCount = const Value.absent(),
                Value<String?> iconSvgUri = const Value.absent(),
              }) => SetsCompanion(
                code: code,
                name: name,
                setType: setType,
                releasedAt: releasedAt,
                cardCount: cardCount,
                iconSvgUri: iconSvgUri,
              ),
          createCompanionCallback:
              ({
                Value<String?> code = const Value.absent(),
                required String name,
                Value<String?> setType = const Value.absent(),
                Value<String?> releasedAt = const Value.absent(),
                Value<int?> cardCount = const Value.absent(),
                Value<String?> iconSvgUri = const Value.absent(),
              }) => SetsCompanion.insert(
                code: code,
                name: name,
                setType: setType,
                releasedAt: releasedAt,
                cardCount: cardCount,
                iconSvgUri: iconSvgUri,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<Sets, CardSet>(table),
                  BaseReferences<_$CatalogDatabase, Sets, CardSet>(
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

typedef $SetsProcessedTableManager =
    ProcessedTableManager<
      _$CatalogDatabase,
      Sets,
      CardSet,
      $SetsFilterComposer,
      $SetsOrderingComposer,
      $SetsAnnotationComposer,
      $SetsCreateCompanionBuilder,
      $SetsUpdateCompanionBuilder,
      (CardSet, BaseReferences<_$CatalogDatabase, Sets, CardSet>),
      CardSet,
      PrefetchHooks Function()
    >;
typedef $OracleCardsCreateCompanionBuilder = OracleCardsCompanion Function({
  Value<int> id,
  required String oracleUuid,
  required String name,
  required String layout,
  Value<String?> manaCost,
  Value<double> cmc,
  Value<String> typeLine,
  Value<String?> oracleText,
  Value<String?> power,
  Value<String?> toughness,
  Value<String?> loyalty,
  Value<String?> defense,
  Value<int> colors,
  Value<int> colorIdentity,
  Value<String?> keywords,
  Value<int> legalMask,
  Value<int> restrictedMask,
  Value<int?> edhrecRank,
  Value<int> isReserved,
  Value<int> isGameChanger,
  Value<int?> defaultPrintingId,
  Value<int?> minPriceEurCents,
});
typedef $OracleCardsUpdateCompanionBuilder = OracleCardsCompanion Function({
  Value<int> id,
  Value<String> oracleUuid,
  Value<String> name,
  Value<String> layout,
  Value<String?> manaCost,
  Value<double> cmc,
  Value<String> typeLine,
  Value<String?> oracleText,
  Value<String?> power,
  Value<String?> toughness,
  Value<String?> loyalty,
  Value<String?> defense,
  Value<int> colors,
  Value<int> colorIdentity,
  Value<String?> keywords,
  Value<int> legalMask,
  Value<int> restrictedMask,
  Value<int?> edhrecRank,
  Value<int> isReserved,
  Value<int> isGameChanger,
  Value<int?> defaultPrintingId,
  Value<int?> minPriceEurCents,
});

final class $OracleCardsReferences
    extends BaseReferences<_$CatalogDatabase, OracleCards, OracleCard> {
  $OracleCardsReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<CardFaces, List<CardFace>> _cardFacesRefsTable(
    _$CatalogDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.cardFaces,
    aliasName: 'oracle_cards__id__card_faces__oracle_id',
  );

  $CardFacesProcessedTableManager get cardFacesRefs {
    final manager = $CardFacesTableManager(
      $_db,
      $_db.cardFaces,
    ).filter((f) => f.oracleId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_cardFacesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<Printings, List<Printing>> _printingsRefsTable(
    _$CatalogDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.printings,
    aliasName: 'oracle_cards__id__printings__oracle_id',
  );

  $PrintingsProcessedTableManager get printingsRefs {
    final manager = $PrintingsTableManager(
      $_db,
      $_db.printings,
    ).filter((f) => f.oracleId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_printingsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<CardTranslations, List<CardTranslation>>
  _cardTranslationsRefsTable(_$CatalogDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.cardTranslations,
        aliasName: 'oracle_cards__id__card_translations__oracle_id',
      );

  $CardTranslationsProcessedTableManager get cardTranslationsRefs {
    final manager = $CardTranslationsTableManager(
      $_db,
      $_db.cardTranslations,
    ).filter((f) => f.oracleId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _cardTranslationsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<CardFaceTranslations, List<CardFaceTranslation>>
  _cardFaceTranslationsRefsTable(_$CatalogDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.cardFaceTranslations,
        aliasName: 'oracle_cards__id__card_face_translations__oracle_id',
      );

  $CardFaceTranslationsProcessedTableManager get cardFaceTranslationsRefs {
    final manager = $CardFaceTranslationsTableManager(
      $_db,
      $_db.cardFaceTranslations,
    ).filter((f) => f.oracleId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _cardFaceTranslationsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $OracleCardsFilterComposer
    extends Composer<_$CatalogDatabase, OracleCards> {
  $OracleCardsFilterComposer({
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

  ColumnFilters<String> get oracleUuid => $composableBuilder(
    column: $table.oracleUuid,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get layout => $composableBuilder(
    column: $table.layout,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get manaCost => $composableBuilder(
    column: $table.manaCost,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get cmc => $composableBuilder(
    column: $table.cmc,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get typeLine => $composableBuilder(
    column: $table.typeLine,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get oracleText => $composableBuilder(
    column: $table.oracleText,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get power => $composableBuilder(
    column: $table.power,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get toughness => $composableBuilder(
    column: $table.toughness,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get loyalty => $composableBuilder(
    column: $table.loyalty,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get defense => $composableBuilder(
    column: $table.defense,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get colors => $composableBuilder(
    column: $table.colors,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get colorIdentity => $composableBuilder(
    column: $table.colorIdentity,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get keywords => $composableBuilder(
    column: $table.keywords,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get legalMask => $composableBuilder(
    column: $table.legalMask,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get restrictedMask => $composableBuilder(
    column: $table.restrictedMask,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get edhrecRank => $composableBuilder(
    column: $table.edhrecRank,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get isReserved => $composableBuilder(
    column: $table.isReserved,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get isGameChanger => $composableBuilder(
    column: $table.isGameChanger,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get defaultPrintingId => $composableBuilder(
    column: $table.defaultPrintingId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get minPriceEurCents => $composableBuilder(
    column: $table.minPriceEurCents,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> cardFacesRefs(
    Expression<bool> Function($CardFacesFilterComposer f) f,
  ) {
    final $CardFacesFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.cardFaces,
      getReferencedColumn: (t) => t.oracleId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $CardFacesFilterComposer(
            $db: $db,
            $table: $db.cardFaces,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> printingsRefs(
    Expression<bool> Function($PrintingsFilterComposer f) f,
  ) {
    final $PrintingsFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.printings,
      getReferencedColumn: (t) => t.oracleId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $PrintingsFilterComposer(
            $db: $db,
            $table: $db.printings,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> cardTranslationsRefs(
    Expression<bool> Function($CardTranslationsFilterComposer f) f,
  ) {
    final $CardTranslationsFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.cardTranslations,
      getReferencedColumn: (t) => t.oracleId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $CardTranslationsFilterComposer(
            $db: $db,
            $table: $db.cardTranslations,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> cardFaceTranslationsRefs(
    Expression<bool> Function($CardFaceTranslationsFilterComposer f) f,
  ) {
    final $CardFaceTranslationsFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.cardFaceTranslations,
      getReferencedColumn: (t) => t.oracleId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $CardFaceTranslationsFilterComposer(
            $db: $db,
            $table: $db.cardFaceTranslations,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $OracleCardsOrderingComposer
    extends Composer<_$CatalogDatabase, OracleCards> {
  $OracleCardsOrderingComposer({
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

  ColumnOrderings<String> get oracleUuid => $composableBuilder(
    column: $table.oracleUuid,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get layout => $composableBuilder(
    column: $table.layout,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get manaCost => $composableBuilder(
    column: $table.manaCost,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get cmc => $composableBuilder(
    column: $table.cmc,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get typeLine => $composableBuilder(
    column: $table.typeLine,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get oracleText => $composableBuilder(
    column: $table.oracleText,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get power => $composableBuilder(
    column: $table.power,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get toughness => $composableBuilder(
    column: $table.toughness,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get loyalty => $composableBuilder(
    column: $table.loyalty,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get defense => $composableBuilder(
    column: $table.defense,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get colors => $composableBuilder(
    column: $table.colors,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get colorIdentity => $composableBuilder(
    column: $table.colorIdentity,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get keywords => $composableBuilder(
    column: $table.keywords,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get legalMask => $composableBuilder(
    column: $table.legalMask,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get restrictedMask => $composableBuilder(
    column: $table.restrictedMask,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get edhrecRank => $composableBuilder(
    column: $table.edhrecRank,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get isReserved => $composableBuilder(
    column: $table.isReserved,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get isGameChanger => $composableBuilder(
    column: $table.isGameChanger,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get defaultPrintingId => $composableBuilder(
    column: $table.defaultPrintingId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get minPriceEurCents => $composableBuilder(
    column: $table.minPriceEurCents,
    builder: (column) => ColumnOrderings(column),
  );
}

class $OracleCardsAnnotationComposer
    extends Composer<_$CatalogDatabase, OracleCards> {
  $OracleCardsAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get oracleUuid => $composableBuilder(
    column: $table.oracleUuid,
    builder: (column) => column,
  );

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get layout =>
      $composableBuilder(column: $table.layout, builder: (column) => column);

  GeneratedColumn<String> get manaCost =>
      $composableBuilder(column: $table.manaCost, builder: (column) => column);

  GeneratedColumn<double> get cmc =>
      $composableBuilder(column: $table.cmc, builder: (column) => column);

  GeneratedColumn<String> get typeLine =>
      $composableBuilder(column: $table.typeLine, builder: (column) => column);

  GeneratedColumn<String> get oracleText => $composableBuilder(
    column: $table.oracleText,
    builder: (column) => column,
  );

  GeneratedColumn<String> get power =>
      $composableBuilder(column: $table.power, builder: (column) => column);

  GeneratedColumn<String> get toughness =>
      $composableBuilder(column: $table.toughness, builder: (column) => column);

  GeneratedColumn<String> get loyalty =>
      $composableBuilder(column: $table.loyalty, builder: (column) => column);

  GeneratedColumn<String> get defense =>
      $composableBuilder(column: $table.defense, builder: (column) => column);

  GeneratedColumn<int> get colors =>
      $composableBuilder(column: $table.colors, builder: (column) => column);

  GeneratedColumn<int> get colorIdentity => $composableBuilder(
    column: $table.colorIdentity,
    builder: (column) => column,
  );

  GeneratedColumn<String> get keywords =>
      $composableBuilder(column: $table.keywords, builder: (column) => column);

  GeneratedColumn<int> get legalMask =>
      $composableBuilder(column: $table.legalMask, builder: (column) => column);

  GeneratedColumn<int> get restrictedMask => $composableBuilder(
    column: $table.restrictedMask,
    builder: (column) => column,
  );

  GeneratedColumn<int> get edhrecRank => $composableBuilder(
    column: $table.edhrecRank,
    builder: (column) => column,
  );

  GeneratedColumn<int> get isReserved => $composableBuilder(
    column: $table.isReserved,
    builder: (column) => column,
  );

  GeneratedColumn<int> get isGameChanger => $composableBuilder(
    column: $table.isGameChanger,
    builder: (column) => column,
  );

  GeneratedColumn<int> get defaultPrintingId => $composableBuilder(
    column: $table.defaultPrintingId,
    builder: (column) => column,
  );

  GeneratedColumn<int> get minPriceEurCents => $composableBuilder(
    column: $table.minPriceEurCents,
    builder: (column) => column,
  );

  Expression<T> cardFacesRefs<T extends Object>(
    Expression<T> Function($CardFacesAnnotationComposer a) f,
  ) {
    final $CardFacesAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.cardFaces,
      getReferencedColumn: (t) => t.oracleId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $CardFacesAnnotationComposer(
            $db: $db,
            $table: $db.cardFaces,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> printingsRefs<T extends Object>(
    Expression<T> Function($PrintingsAnnotationComposer a) f,
  ) {
    final $PrintingsAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.printings,
      getReferencedColumn: (t) => t.oracleId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $PrintingsAnnotationComposer(
            $db: $db,
            $table: $db.printings,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> cardTranslationsRefs<T extends Object>(
    Expression<T> Function($CardTranslationsAnnotationComposer a) f,
  ) {
    final $CardTranslationsAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.cardTranslations,
      getReferencedColumn: (t) => t.oracleId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $CardTranslationsAnnotationComposer(
            $db: $db,
            $table: $db.cardTranslations,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> cardFaceTranslationsRefs<T extends Object>(
    Expression<T> Function($CardFaceTranslationsAnnotationComposer a) f,
  ) {
    final $CardFaceTranslationsAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.cardFaceTranslations,
      getReferencedColumn: (t) => t.oracleId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $CardFaceTranslationsAnnotationComposer(
            $db: $db,
            $table: $db.cardFaceTranslations,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $OracleCardsTableManager
    extends
        RootTableManager<
          _$CatalogDatabase,
          OracleCards,
          OracleCard,
          $OracleCardsFilterComposer,
          $OracleCardsOrderingComposer,
          $OracleCardsAnnotationComposer,
          $OracleCardsCreateCompanionBuilder,
          $OracleCardsUpdateCompanionBuilder,
          (OracleCard, $OracleCardsReferences),
          OracleCard,
          PrefetchHooks Function({
            bool cardFacesRefs,
            bool printingsRefs,
            bool cardTranslationsRefs,
            bool cardFaceTranslationsRefs,
          })
        > {
  $OracleCardsTableManager(_$CatalogDatabase db, OracleCards table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $OracleCardsFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $OracleCardsOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $OracleCardsAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> oracleUuid = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> layout = const Value.absent(),
                Value<String?> manaCost = const Value.absent(),
                Value<double> cmc = const Value.absent(),
                Value<String> typeLine = const Value.absent(),
                Value<String?> oracleText = const Value.absent(),
                Value<String?> power = const Value.absent(),
                Value<String?> toughness = const Value.absent(),
                Value<String?> loyalty = const Value.absent(),
                Value<String?> defense = const Value.absent(),
                Value<int> colors = const Value.absent(),
                Value<int> colorIdentity = const Value.absent(),
                Value<String?> keywords = const Value.absent(),
                Value<int> legalMask = const Value.absent(),
                Value<int> restrictedMask = const Value.absent(),
                Value<int?> edhrecRank = const Value.absent(),
                Value<int> isReserved = const Value.absent(),
                Value<int> isGameChanger = const Value.absent(),
                Value<int?> defaultPrintingId = const Value.absent(),
                Value<int?> minPriceEurCents = const Value.absent(),
              }) => OracleCardsCompanion(
                id: id,
                oracleUuid: oracleUuid,
                name: name,
                layout: layout,
                manaCost: manaCost,
                cmc: cmc,
                typeLine: typeLine,
                oracleText: oracleText,
                power: power,
                toughness: toughness,
                loyalty: loyalty,
                defense: defense,
                colors: colors,
                colorIdentity: colorIdentity,
                keywords: keywords,
                legalMask: legalMask,
                restrictedMask: restrictedMask,
                edhrecRank: edhrecRank,
                isReserved: isReserved,
                isGameChanger: isGameChanger,
                defaultPrintingId: defaultPrintingId,
                minPriceEurCents: minPriceEurCents,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String oracleUuid,
                required String name,
                required String layout,
                Value<String?> manaCost = const Value.absent(),
                Value<double> cmc = const Value.absent(),
                Value<String> typeLine = const Value.absent(),
                Value<String?> oracleText = const Value.absent(),
                Value<String?> power = const Value.absent(),
                Value<String?> toughness = const Value.absent(),
                Value<String?> loyalty = const Value.absent(),
                Value<String?> defense = const Value.absent(),
                Value<int> colors = const Value.absent(),
                Value<int> colorIdentity = const Value.absent(),
                Value<String?> keywords = const Value.absent(),
                Value<int> legalMask = const Value.absent(),
                Value<int> restrictedMask = const Value.absent(),
                Value<int?> edhrecRank = const Value.absent(),
                Value<int> isReserved = const Value.absent(),
                Value<int> isGameChanger = const Value.absent(),
                Value<int?> defaultPrintingId = const Value.absent(),
                Value<int?> minPriceEurCents = const Value.absent(),
              }) => OracleCardsCompanion.insert(
                id: id,
                oracleUuid: oracleUuid,
                name: name,
                layout: layout,
                manaCost: manaCost,
                cmc: cmc,
                typeLine: typeLine,
                oracleText: oracleText,
                power: power,
                toughness: toughness,
                loyalty: loyalty,
                defense: defense,
                colors: colors,
                colorIdentity: colorIdentity,
                keywords: keywords,
                legalMask: legalMask,
                restrictedMask: restrictedMask,
                edhrecRank: edhrecRank,
                isReserved: isReserved,
                isGameChanger: isGameChanger,
                defaultPrintingId: defaultPrintingId,
                minPriceEurCents: minPriceEurCents,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<OracleCards, OracleCard>(table),
                  $OracleCardsReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                cardFacesRefs = false,
                printingsRefs = false,
                cardTranslationsRefs = false,
                cardFaceTranslationsRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (cardFacesRefs) db.cardFaces,
                    if (printingsRefs) db.printings,
                    if (cardTranslationsRefs) db.cardTranslations,
                    if (cardFaceTranslationsRefs) db.cardFaceTranslations,
                  ],
                  addJoins: null,
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (cardFacesRefs)
                        await $_getPrefetchedDataByColumns<
                          OracleCard,
                          OracleCards,
                          CardFace,
                          CardFaces
                        >(
                          currentTable: table,
                          referencedTable: $OracleCardsReferences
                              ._cardFacesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $OracleCardsReferences(
                                db,
                                table,
                                p0,
                              ).cardFacesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'oracle_id',
                          typedResults: items,
                        ),
                      if (printingsRefs)
                        await $_getPrefetchedDataByColumns<
                          OracleCard,
                          OracleCards,
                          Printing,
                          Printings
                        >(
                          currentTable: table,
                          referencedTable: $OracleCardsReferences
                              ._printingsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $OracleCardsReferences(
                                db,
                                table,
                                p0,
                              ).printingsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'oracle_id',
                          typedResults: items,
                        ),
                      if (cardTranslationsRefs)
                        await $_getPrefetchedDataByColumns<
                          OracleCard,
                          OracleCards,
                          CardTranslation,
                          CardTranslations
                        >(
                          currentTable: table,
                          referencedTable: $OracleCardsReferences
                              ._cardTranslationsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $OracleCardsReferences(
                                db,
                                table,
                                p0,
                              ).cardTranslationsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'oracle_id',
                          typedResults: items,
                        ),
                      if (cardFaceTranslationsRefs)
                        await $_getPrefetchedDataByColumns<
                          OracleCard,
                          OracleCards,
                          CardFaceTranslation,
                          CardFaceTranslations
                        >(
                          currentTable: table,
                          referencedTable: $OracleCardsReferences
                              ._cardFaceTranslationsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $OracleCardsReferences(
                                db,
                                table,
                                p0,
                              ).cardFaceTranslationsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'oracle_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $OracleCardsProcessedTableManager =
    ProcessedTableManager<
      _$CatalogDatabase,
      OracleCards,
      OracleCard,
      $OracleCardsFilterComposer,
      $OracleCardsOrderingComposer,
      $OracleCardsAnnotationComposer,
      $OracleCardsCreateCompanionBuilder,
      $OracleCardsUpdateCompanionBuilder,
      (OracleCard, $OracleCardsReferences),
      OracleCard,
      PrefetchHooks Function({
        bool cardFacesRefs,
        bool printingsRefs,
        bool cardTranslationsRefs,
        bool cardFaceTranslationsRefs,
      })
    >;
typedef $CardFacesCreateCompanionBuilder = CardFacesCompanion Function({
  required int oracleId,
  required int faceIndex,
  required String name,
  Value<String?> manaCost,
  Value<String?> typeLine,
  Value<String?> oracleText,
  Value<String?> power,
  Value<String?> toughness,
  Value<String?> loyalty,
  Value<String?> defense,
  Value<int> colors,
});
typedef $CardFacesUpdateCompanionBuilder = CardFacesCompanion Function({
  Value<int> oracleId,
  Value<int> faceIndex,
  Value<String> name,
  Value<String?> manaCost,
  Value<String?> typeLine,
  Value<String?> oracleText,
  Value<String?> power,
  Value<String?> toughness,
  Value<String?> loyalty,
  Value<String?> defense,
  Value<int> colors,
});

final class $CardFacesReferences
    extends BaseReferences<_$CatalogDatabase, CardFaces, CardFace> {
  $CardFacesReferences(super.$_db, super.$_table, super.$_typedResult);

  static OracleCards _oracleIdTable(_$CatalogDatabase db) =>
      db.oracleCards.createAlias('card_faces__oracle_id__oracle_cards__id');

  $OracleCardsProcessedTableManager get oracleId {
    final $_column = $_itemColumn<int>('oracle_id')!;

    final manager = $OracleCardsTableManager(
      $_db,
      $_db.oracleCards,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_oracleIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $CardFacesFilterComposer extends Composer<_$CatalogDatabase, CardFaces> {
  $CardFacesFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get faceIndex => $composableBuilder(
    column: $table.faceIndex,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get manaCost => $composableBuilder(
    column: $table.manaCost,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get typeLine => $composableBuilder(
    column: $table.typeLine,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get oracleText => $composableBuilder(
    column: $table.oracleText,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get power => $composableBuilder(
    column: $table.power,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get toughness => $composableBuilder(
    column: $table.toughness,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get loyalty => $composableBuilder(
    column: $table.loyalty,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get defense => $composableBuilder(
    column: $table.defense,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get colors => $composableBuilder(
    column: $table.colors,
    builder: (column) => ColumnFilters(column),
  );

  $OracleCardsFilterComposer get oracleId {
    final $OracleCardsFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.oracleId,
      referencedTable: $db.oracleCards,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $OracleCardsFilterComposer(
            $db: $db,
            $table: $db.oracleCards,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $CardFacesOrderingComposer
    extends Composer<_$CatalogDatabase, CardFaces> {
  $CardFacesOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get faceIndex => $composableBuilder(
    column: $table.faceIndex,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get manaCost => $composableBuilder(
    column: $table.manaCost,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get typeLine => $composableBuilder(
    column: $table.typeLine,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get oracleText => $composableBuilder(
    column: $table.oracleText,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get power => $composableBuilder(
    column: $table.power,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get toughness => $composableBuilder(
    column: $table.toughness,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get loyalty => $composableBuilder(
    column: $table.loyalty,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get defense => $composableBuilder(
    column: $table.defense,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get colors => $composableBuilder(
    column: $table.colors,
    builder: (column) => ColumnOrderings(column),
  );

  $OracleCardsOrderingComposer get oracleId {
    final $OracleCardsOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.oracleId,
      referencedTable: $db.oracleCards,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $OracleCardsOrderingComposer(
            $db: $db,
            $table: $db.oracleCards,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $CardFacesAnnotationComposer
    extends Composer<_$CatalogDatabase, CardFaces> {
  $CardFacesAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get faceIndex =>
      $composableBuilder(column: $table.faceIndex, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get manaCost =>
      $composableBuilder(column: $table.manaCost, builder: (column) => column);

  GeneratedColumn<String> get typeLine =>
      $composableBuilder(column: $table.typeLine, builder: (column) => column);

  GeneratedColumn<String> get oracleText => $composableBuilder(
    column: $table.oracleText,
    builder: (column) => column,
  );

  GeneratedColumn<String> get power =>
      $composableBuilder(column: $table.power, builder: (column) => column);

  GeneratedColumn<String> get toughness =>
      $composableBuilder(column: $table.toughness, builder: (column) => column);

  GeneratedColumn<String> get loyalty =>
      $composableBuilder(column: $table.loyalty, builder: (column) => column);

  GeneratedColumn<String> get defense =>
      $composableBuilder(column: $table.defense, builder: (column) => column);

  GeneratedColumn<int> get colors =>
      $composableBuilder(column: $table.colors, builder: (column) => column);

  $OracleCardsAnnotationComposer get oracleId {
    final $OracleCardsAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.oracleId,
      referencedTable: $db.oracleCards,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $OracleCardsAnnotationComposer(
            $db: $db,
            $table: $db.oracleCards,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $CardFacesTableManager
    extends
        RootTableManager<
          _$CatalogDatabase,
          CardFaces,
          CardFace,
          $CardFacesFilterComposer,
          $CardFacesOrderingComposer,
          $CardFacesAnnotationComposer,
          $CardFacesCreateCompanionBuilder,
          $CardFacesUpdateCompanionBuilder,
          (CardFace, $CardFacesReferences),
          CardFace,
          PrefetchHooks Function({bool oracleId})
        > {
  $CardFacesTableManager(_$CatalogDatabase db, CardFaces table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $CardFacesFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $CardFacesOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $CardFacesAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> oracleId = const Value.absent(),
                Value<int> faceIndex = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String?> manaCost = const Value.absent(),
                Value<String?> typeLine = const Value.absent(),
                Value<String?> oracleText = const Value.absent(),
                Value<String?> power = const Value.absent(),
                Value<String?> toughness = const Value.absent(),
                Value<String?> loyalty = const Value.absent(),
                Value<String?> defense = const Value.absent(),
                Value<int> colors = const Value.absent(),
              }) => CardFacesCompanion(
                oracleId: oracleId,
                faceIndex: faceIndex,
                name: name,
                manaCost: manaCost,
                typeLine: typeLine,
                oracleText: oracleText,
                power: power,
                toughness: toughness,
                loyalty: loyalty,
                defense: defense,
                colors: colors,
              ),
          createCompanionCallback:
              ({
                required int oracleId,
                required int faceIndex,
                required String name,
                Value<String?> manaCost = const Value.absent(),
                Value<String?> typeLine = const Value.absent(),
                Value<String?> oracleText = const Value.absent(),
                Value<String?> power = const Value.absent(),
                Value<String?> toughness = const Value.absent(),
                Value<String?> loyalty = const Value.absent(),
                Value<String?> defense = const Value.absent(),
                Value<int> colors = const Value.absent(),
              }) => CardFacesCompanion.insert(
                oracleId: oracleId,
                faceIndex: faceIndex,
                name: name,
                manaCost: manaCost,
                typeLine: typeLine,
                oracleText: oracleText,
                power: power,
                toughness: toughness,
                loyalty: loyalty,
                defense: defense,
                colors: colors,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<CardFaces, CardFace>(table),
                  $CardFacesReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({oracleId = false}) {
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
                    if (oracleId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.oracleId,
                        referencedTable: $CardFacesReferences._oracleIdTable(
                          db,
                        ),
                        referencedColumn: $CardFacesReferences
                            ._oracleIdTable(db)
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

typedef $CardFacesProcessedTableManager =
    ProcessedTableManager<
      _$CatalogDatabase,
      CardFaces,
      CardFace,
      $CardFacesFilterComposer,
      $CardFacesOrderingComposer,
      $CardFacesAnnotationComposer,
      $CardFacesCreateCompanionBuilder,
      $CardFacesUpdateCompanionBuilder,
      (CardFace, $CardFacesReferences),
      CardFace,
      PrefetchHooks Function({bool oracleId})
    >;
typedef $PrintingsCreateCompanionBuilder = PrintingsCompanion Function({
  Value<int> id,
  required String scryfallUuid,
  required int oracleId,
  required String setCode,
  required String collectorNumber,
  required String lang,
  Value<String?> rarity,
  Value<String?> releasedAt,
  Value<String?> artist,
  Value<int> finishes,
  Value<int> hasImage,
  Value<int> hasBackImage,
  Value<int> isPromo,
  Value<int> isFullArt,
  Value<int> isTextless,
  Value<int?> priceEurCents,
  Value<int?> priceEurFoilCents,
  Value<int?> priceCardtraderCents,
  Value<int?> cardmarketId,
});
typedef $PrintingsUpdateCompanionBuilder = PrintingsCompanion Function({
  Value<int> id,
  Value<String> scryfallUuid,
  Value<int> oracleId,
  Value<String> setCode,
  Value<String> collectorNumber,
  Value<String> lang,
  Value<String?> rarity,
  Value<String?> releasedAt,
  Value<String?> artist,
  Value<int> finishes,
  Value<int> hasImage,
  Value<int> hasBackImage,
  Value<int> isPromo,
  Value<int> isFullArt,
  Value<int> isTextless,
  Value<int?> priceEurCents,
  Value<int?> priceEurFoilCents,
  Value<int?> priceCardtraderCents,
  Value<int?> cardmarketId,
});

final class $PrintingsReferences
    extends BaseReferences<_$CatalogDatabase, Printings, Printing> {
  $PrintingsReferences(super.$_db, super.$_table, super.$_typedResult);

  static OracleCards _oracleIdTable(_$CatalogDatabase db) =>
      db.oracleCards.createAlias('printings__oracle_id__oracle_cards__id');

  $OracleCardsProcessedTableManager get oracleId {
    final $_column = $_itemColumn<int>('oracle_id')!;

    final manager = $OracleCardsTableManager(
      $_db,
      $_db.oracleCards,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_oracleIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<PriceTrends, List<PriceTrend>>
  _priceTrendsRefsTable(_$CatalogDatabase db) => MultiTypedResultKey.fromTable(
    db.priceTrends,
    aliasName: 'printings__id__price_trends__printing_id',
  );

  $PriceTrendsProcessedTableManager get priceTrendsRefs {
    final manager = $PriceTrendsTableManager(
      $_db,
      $_db.priceTrends,
    ).filter((f) => f.printingId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_priceTrendsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $PrintingsFilterComposer extends Composer<_$CatalogDatabase, Printings> {
  $PrintingsFilterComposer({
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

  ColumnFilters<String> get scryfallUuid => $composableBuilder(
    column: $table.scryfallUuid,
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

  ColumnFilters<String> get lang => $composableBuilder(
    column: $table.lang,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get rarity => $composableBuilder(
    column: $table.rarity,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get releasedAt => $composableBuilder(
    column: $table.releasedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get artist => $composableBuilder(
    column: $table.artist,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get finishes => $composableBuilder(
    column: $table.finishes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get hasImage => $composableBuilder(
    column: $table.hasImage,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get hasBackImage => $composableBuilder(
    column: $table.hasBackImage,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get isPromo => $composableBuilder(
    column: $table.isPromo,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get isFullArt => $composableBuilder(
    column: $table.isFullArt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get isTextless => $composableBuilder(
    column: $table.isTextless,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get priceEurCents => $composableBuilder(
    column: $table.priceEurCents,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get priceEurFoilCents => $composableBuilder(
    column: $table.priceEurFoilCents,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get priceCardtraderCents => $composableBuilder(
    column: $table.priceCardtraderCents,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get cardmarketId => $composableBuilder(
    column: $table.cardmarketId,
    builder: (column) => ColumnFilters(column),
  );

  $OracleCardsFilterComposer get oracleId {
    final $OracleCardsFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.oracleId,
      referencedTable: $db.oracleCards,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $OracleCardsFilterComposer(
            $db: $db,
            $table: $db.oracleCards,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> priceTrendsRefs(
    Expression<bool> Function($PriceTrendsFilterComposer f) f,
  ) {
    final $PriceTrendsFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.priceTrends,
      getReferencedColumn: (t) => t.printingId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $PriceTrendsFilterComposer(
            $db: $db,
            $table: $db.priceTrends,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $PrintingsOrderingComposer
    extends Composer<_$CatalogDatabase, Printings> {
  $PrintingsOrderingComposer({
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

  ColumnOrderings<String> get scryfallUuid => $composableBuilder(
    column: $table.scryfallUuid,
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

  ColumnOrderings<String> get lang => $composableBuilder(
    column: $table.lang,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get rarity => $composableBuilder(
    column: $table.rarity,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get releasedAt => $composableBuilder(
    column: $table.releasedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get artist => $composableBuilder(
    column: $table.artist,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get finishes => $composableBuilder(
    column: $table.finishes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get hasImage => $composableBuilder(
    column: $table.hasImage,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get hasBackImage => $composableBuilder(
    column: $table.hasBackImage,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get isPromo => $composableBuilder(
    column: $table.isPromo,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get isFullArt => $composableBuilder(
    column: $table.isFullArt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get isTextless => $composableBuilder(
    column: $table.isTextless,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get priceEurCents => $composableBuilder(
    column: $table.priceEurCents,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get priceEurFoilCents => $composableBuilder(
    column: $table.priceEurFoilCents,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get priceCardtraderCents => $composableBuilder(
    column: $table.priceCardtraderCents,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get cardmarketId => $composableBuilder(
    column: $table.cardmarketId,
    builder: (column) => ColumnOrderings(column),
  );

  $OracleCardsOrderingComposer get oracleId {
    final $OracleCardsOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.oracleId,
      referencedTable: $db.oracleCards,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $OracleCardsOrderingComposer(
            $db: $db,
            $table: $db.oracleCards,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $PrintingsAnnotationComposer
    extends Composer<_$CatalogDatabase, Printings> {
  $PrintingsAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get scryfallUuid => $composableBuilder(
    column: $table.scryfallUuid,
    builder: (column) => column,
  );

  GeneratedColumn<String> get setCode =>
      $composableBuilder(column: $table.setCode, builder: (column) => column);

  GeneratedColumn<String> get collectorNumber => $composableBuilder(
    column: $table.collectorNumber,
    builder: (column) => column,
  );

  GeneratedColumn<String> get lang =>
      $composableBuilder(column: $table.lang, builder: (column) => column);

  GeneratedColumn<String> get rarity =>
      $composableBuilder(column: $table.rarity, builder: (column) => column);

  GeneratedColumn<String> get releasedAt => $composableBuilder(
    column: $table.releasedAt,
    builder: (column) => column,
  );

  GeneratedColumn<String> get artist =>
      $composableBuilder(column: $table.artist, builder: (column) => column);

  GeneratedColumn<int> get finishes =>
      $composableBuilder(column: $table.finishes, builder: (column) => column);

  GeneratedColumn<int> get hasImage =>
      $composableBuilder(column: $table.hasImage, builder: (column) => column);

  GeneratedColumn<int> get hasBackImage => $composableBuilder(
    column: $table.hasBackImage,
    builder: (column) => column,
  );

  GeneratedColumn<int> get isPromo =>
      $composableBuilder(column: $table.isPromo, builder: (column) => column);

  GeneratedColumn<int> get isFullArt =>
      $composableBuilder(column: $table.isFullArt, builder: (column) => column);

  GeneratedColumn<int> get isTextless => $composableBuilder(
    column: $table.isTextless,
    builder: (column) => column,
  );

  GeneratedColumn<int> get priceEurCents => $composableBuilder(
    column: $table.priceEurCents,
    builder: (column) => column,
  );

  GeneratedColumn<int> get priceEurFoilCents => $composableBuilder(
    column: $table.priceEurFoilCents,
    builder: (column) => column,
  );

  GeneratedColumn<int> get priceCardtraderCents => $composableBuilder(
    column: $table.priceCardtraderCents,
    builder: (column) => column,
  );

  GeneratedColumn<int> get cardmarketId => $composableBuilder(
    column: $table.cardmarketId,
    builder: (column) => column,
  );

  $OracleCardsAnnotationComposer get oracleId {
    final $OracleCardsAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.oracleId,
      referencedTable: $db.oracleCards,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $OracleCardsAnnotationComposer(
            $db: $db,
            $table: $db.oracleCards,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> priceTrendsRefs<T extends Object>(
    Expression<T> Function($PriceTrendsAnnotationComposer a) f,
  ) {
    final $PriceTrendsAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.priceTrends,
      getReferencedColumn: (t) => t.printingId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $PriceTrendsAnnotationComposer(
            $db: $db,
            $table: $db.priceTrends,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $PrintingsTableManager
    extends
        RootTableManager<
          _$CatalogDatabase,
          Printings,
          Printing,
          $PrintingsFilterComposer,
          $PrintingsOrderingComposer,
          $PrintingsAnnotationComposer,
          $PrintingsCreateCompanionBuilder,
          $PrintingsUpdateCompanionBuilder,
          (Printing, $PrintingsReferences),
          Printing,
          PrefetchHooks Function({bool oracleId, bool priceTrendsRefs})
        > {
  $PrintingsTableManager(_$CatalogDatabase db, Printings table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $PrintingsFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $PrintingsOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $PrintingsAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> scryfallUuid = const Value.absent(),
                Value<int> oracleId = const Value.absent(),
                Value<String> setCode = const Value.absent(),
                Value<String> collectorNumber = const Value.absent(),
                Value<String> lang = const Value.absent(),
                Value<String?> rarity = const Value.absent(),
                Value<String?> releasedAt = const Value.absent(),
                Value<String?> artist = const Value.absent(),
                Value<int> finishes = const Value.absent(),
                Value<int> hasImage = const Value.absent(),
                Value<int> hasBackImage = const Value.absent(),
                Value<int> isPromo = const Value.absent(),
                Value<int> isFullArt = const Value.absent(),
                Value<int> isTextless = const Value.absent(),
                Value<int?> priceEurCents = const Value.absent(),
                Value<int?> priceEurFoilCents = const Value.absent(),
                Value<int?> priceCardtraderCents = const Value.absent(),
                Value<int?> cardmarketId = const Value.absent(),
              }) => PrintingsCompanion(
                id: id,
                scryfallUuid: scryfallUuid,
                oracleId: oracleId,
                setCode: setCode,
                collectorNumber: collectorNumber,
                lang: lang,
                rarity: rarity,
                releasedAt: releasedAt,
                artist: artist,
                finishes: finishes,
                hasImage: hasImage,
                hasBackImage: hasBackImage,
                isPromo: isPromo,
                isFullArt: isFullArt,
                isTextless: isTextless,
                priceEurCents: priceEurCents,
                priceEurFoilCents: priceEurFoilCents,
                priceCardtraderCents: priceCardtraderCents,
                cardmarketId: cardmarketId,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String scryfallUuid,
                required int oracleId,
                required String setCode,
                required String collectorNumber,
                required String lang,
                Value<String?> rarity = const Value.absent(),
                Value<String?> releasedAt = const Value.absent(),
                Value<String?> artist = const Value.absent(),
                Value<int> finishes = const Value.absent(),
                Value<int> hasImage = const Value.absent(),
                Value<int> hasBackImage = const Value.absent(),
                Value<int> isPromo = const Value.absent(),
                Value<int> isFullArt = const Value.absent(),
                Value<int> isTextless = const Value.absent(),
                Value<int?> priceEurCents = const Value.absent(),
                Value<int?> priceEurFoilCents = const Value.absent(),
                Value<int?> priceCardtraderCents = const Value.absent(),
                Value<int?> cardmarketId = const Value.absent(),
              }) => PrintingsCompanion.insert(
                id: id,
                scryfallUuid: scryfallUuid,
                oracleId: oracleId,
                setCode: setCode,
                collectorNumber: collectorNumber,
                lang: lang,
                rarity: rarity,
                releasedAt: releasedAt,
                artist: artist,
                finishes: finishes,
                hasImage: hasImage,
                hasBackImage: hasBackImage,
                isPromo: isPromo,
                isFullArt: isFullArt,
                isTextless: isTextless,
                priceEurCents: priceEurCents,
                priceEurFoilCents: priceEurFoilCents,
                priceCardtraderCents: priceCardtraderCents,
                cardmarketId: cardmarketId,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<Printings, Printing>(table),
                  $PrintingsReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({oracleId = false, priceTrendsRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [if (priceTrendsRefs) db.priceTrends],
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
                    if (oracleId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.oracleId,
                        referencedTable: $PrintingsReferences._oracleIdTable(
                          db,
                        ),
                        referencedColumn: $PrintingsReferences
                            ._oracleIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [
                  if (priceTrendsRefs)
                    await $_getPrefetchedDataByColumns<
                      Printing,
                      Printings,
                      PriceTrend,
                      PriceTrends
                    >(
                      currentTable: table,
                      referencedTable: $PrintingsReferences
                          ._priceTrendsRefsTable(db),
                      managerFromTypedResult: (p0) =>
                          $PrintingsReferences(db, table, p0).priceTrendsRefs,
                      currentColumn: 'id',
                      referencedColumn: 'printing_id',
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $PrintingsProcessedTableManager =
    ProcessedTableManager<
      _$CatalogDatabase,
      Printings,
      Printing,
      $PrintingsFilterComposer,
      $PrintingsOrderingComposer,
      $PrintingsAnnotationComposer,
      $PrintingsCreateCompanionBuilder,
      $PrintingsUpdateCompanionBuilder,
      (Printing, $PrintingsReferences),
      Printing,
      PrefetchHooks Function({bool oracleId, bool priceTrendsRefs})
    >;
typedef $CardTranslationsCreateCompanionBuilder =
    CardTranslationsCompanion Function({
      required int oracleId,
      required String lang,
      required String name,
      Value<String?> typeLine,
      Value<String?> text$,
    });
typedef $CardTranslationsUpdateCompanionBuilder =
    CardTranslationsCompanion Function({
      Value<int> oracleId,
      Value<String> lang,
      Value<String> name,
      Value<String?> typeLine,
      Value<String?> text$,
    });

final class $CardTranslationsReferences
    extends
        BaseReferences<_$CatalogDatabase, CardTranslations, CardTranslation> {
  $CardTranslationsReferences(super.$_db, super.$_table, super.$_typedResult);

  static OracleCards _oracleIdTable(_$CatalogDatabase db) => db.oracleCards
      .createAlias('card_translations__oracle_id__oracle_cards__id');

  $OracleCardsProcessedTableManager get oracleId {
    final $_column = $_itemColumn<int>('oracle_id')!;

    final manager = $OracleCardsTableManager(
      $_db,
      $_db.oracleCards,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_oracleIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $CardTranslationsFilterComposer
    extends Composer<_$CatalogDatabase, CardTranslations> {
  $CardTranslationsFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get lang => $composableBuilder(
    column: $table.lang,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get typeLine => $composableBuilder(
    column: $table.typeLine,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get text$ => $composableBuilder(
    column: $table.text$,
    builder: (column) => ColumnFilters(column),
  );

  $OracleCardsFilterComposer get oracleId {
    final $OracleCardsFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.oracleId,
      referencedTable: $db.oracleCards,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $OracleCardsFilterComposer(
            $db: $db,
            $table: $db.oracleCards,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $CardTranslationsOrderingComposer
    extends Composer<_$CatalogDatabase, CardTranslations> {
  $CardTranslationsOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get lang => $composableBuilder(
    column: $table.lang,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get typeLine => $composableBuilder(
    column: $table.typeLine,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get text$ => $composableBuilder(
    column: $table.text$,
    builder: (column) => ColumnOrderings(column),
  );

  $OracleCardsOrderingComposer get oracleId {
    final $OracleCardsOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.oracleId,
      referencedTable: $db.oracleCards,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $OracleCardsOrderingComposer(
            $db: $db,
            $table: $db.oracleCards,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $CardTranslationsAnnotationComposer
    extends Composer<_$CatalogDatabase, CardTranslations> {
  $CardTranslationsAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get lang =>
      $composableBuilder(column: $table.lang, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get typeLine =>
      $composableBuilder(column: $table.typeLine, builder: (column) => column);

  GeneratedColumn<String> get text$ =>
      $composableBuilder(column: $table.text$, builder: (column) => column);

  $OracleCardsAnnotationComposer get oracleId {
    final $OracleCardsAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.oracleId,
      referencedTable: $db.oracleCards,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $OracleCardsAnnotationComposer(
            $db: $db,
            $table: $db.oracleCards,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $CardTranslationsTableManager
    extends
        RootTableManager<
          _$CatalogDatabase,
          CardTranslations,
          CardTranslation,
          $CardTranslationsFilterComposer,
          $CardTranslationsOrderingComposer,
          $CardTranslationsAnnotationComposer,
          $CardTranslationsCreateCompanionBuilder,
          $CardTranslationsUpdateCompanionBuilder,
          (CardTranslation, $CardTranslationsReferences),
          CardTranslation,
          PrefetchHooks Function({bool oracleId})
        > {
  $CardTranslationsTableManager(_$CatalogDatabase db, CardTranslations table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $CardTranslationsFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $CardTranslationsOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $CardTranslationsAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> oracleId = const Value.absent(),
                Value<String> lang = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String?> typeLine = const Value.absent(),
                Value<String?> text$ = const Value.absent(),
              }) => CardTranslationsCompanion(
                oracleId: oracleId,
                lang: lang,
                name: name,
                typeLine: typeLine,
                text$: text$,
              ),
          createCompanionCallback:
              ({
                required int oracleId,
                required String lang,
                required String name,
                Value<String?> typeLine = const Value.absent(),
                Value<String?> text$ = const Value.absent(),
              }) => CardTranslationsCompanion.insert(
                oracleId: oracleId,
                lang: lang,
                name: name,
                typeLine: typeLine,
                text$: text$,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<CardTranslations, CardTranslation>(table),
                  $CardTranslationsReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({oracleId = false}) {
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
                    if (oracleId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.oracleId,
                        referencedTable: $CardTranslationsReferences
                            ._oracleIdTable(db),
                        referencedColumn: $CardTranslationsReferences
                            ._oracleIdTable(db)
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

typedef $CardTranslationsProcessedTableManager =
    ProcessedTableManager<
      _$CatalogDatabase,
      CardTranslations,
      CardTranslation,
      $CardTranslationsFilterComposer,
      $CardTranslationsOrderingComposer,
      $CardTranslationsAnnotationComposer,
      $CardTranslationsCreateCompanionBuilder,
      $CardTranslationsUpdateCompanionBuilder,
      (CardTranslation, $CardTranslationsReferences),
      CardTranslation,
      PrefetchHooks Function({bool oracleId})
    >;
typedef $CardFaceTranslationsCreateCompanionBuilder =
    CardFaceTranslationsCompanion Function({
      required int oracleId,
      required String lang,
      required int faceIndex,
      required String name,
      Value<String?> typeLine,
      Value<String?> text$,
    });
typedef $CardFaceTranslationsUpdateCompanionBuilder =
    CardFaceTranslationsCompanion Function({
      Value<int> oracleId,
      Value<String> lang,
      Value<int> faceIndex,
      Value<String> name,
      Value<String?> typeLine,
      Value<String?> text$,
    });

final class $CardFaceTranslationsReferences
    extends
        BaseReferences<
          _$CatalogDatabase,
          CardFaceTranslations,
          CardFaceTranslation
        > {
  $CardFaceTranslationsReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static OracleCards _oracleIdTable(_$CatalogDatabase db) => db.oracleCards
      .createAlias('card_face_translations__oracle_id__oracle_cards__id');

  $OracleCardsProcessedTableManager get oracleId {
    final $_column = $_itemColumn<int>('oracle_id')!;

    final manager = $OracleCardsTableManager(
      $_db,
      $_db.oracleCards,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_oracleIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $CardFaceTranslationsFilterComposer
    extends Composer<_$CatalogDatabase, CardFaceTranslations> {
  $CardFaceTranslationsFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get lang => $composableBuilder(
    column: $table.lang,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get faceIndex => $composableBuilder(
    column: $table.faceIndex,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get typeLine => $composableBuilder(
    column: $table.typeLine,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get text$ => $composableBuilder(
    column: $table.text$,
    builder: (column) => ColumnFilters(column),
  );

  $OracleCardsFilterComposer get oracleId {
    final $OracleCardsFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.oracleId,
      referencedTable: $db.oracleCards,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $OracleCardsFilterComposer(
            $db: $db,
            $table: $db.oracleCards,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $CardFaceTranslationsOrderingComposer
    extends Composer<_$CatalogDatabase, CardFaceTranslations> {
  $CardFaceTranslationsOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get lang => $composableBuilder(
    column: $table.lang,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get faceIndex => $composableBuilder(
    column: $table.faceIndex,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get typeLine => $composableBuilder(
    column: $table.typeLine,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get text$ => $composableBuilder(
    column: $table.text$,
    builder: (column) => ColumnOrderings(column),
  );

  $OracleCardsOrderingComposer get oracleId {
    final $OracleCardsOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.oracleId,
      referencedTable: $db.oracleCards,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $OracleCardsOrderingComposer(
            $db: $db,
            $table: $db.oracleCards,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $CardFaceTranslationsAnnotationComposer
    extends Composer<_$CatalogDatabase, CardFaceTranslations> {
  $CardFaceTranslationsAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get lang =>
      $composableBuilder(column: $table.lang, builder: (column) => column);

  GeneratedColumn<int> get faceIndex =>
      $composableBuilder(column: $table.faceIndex, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get typeLine =>
      $composableBuilder(column: $table.typeLine, builder: (column) => column);

  GeneratedColumn<String> get text$ =>
      $composableBuilder(column: $table.text$, builder: (column) => column);

  $OracleCardsAnnotationComposer get oracleId {
    final $OracleCardsAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.oracleId,
      referencedTable: $db.oracleCards,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $OracleCardsAnnotationComposer(
            $db: $db,
            $table: $db.oracleCards,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $CardFaceTranslationsTableManager
    extends
        RootTableManager<
          _$CatalogDatabase,
          CardFaceTranslations,
          CardFaceTranslation,
          $CardFaceTranslationsFilterComposer,
          $CardFaceTranslationsOrderingComposer,
          $CardFaceTranslationsAnnotationComposer,
          $CardFaceTranslationsCreateCompanionBuilder,
          $CardFaceTranslationsUpdateCompanionBuilder,
          (CardFaceTranslation, $CardFaceTranslationsReferences),
          CardFaceTranslation,
          PrefetchHooks Function({bool oracleId})
        > {
  $CardFaceTranslationsTableManager(
    _$CatalogDatabase db,
    CardFaceTranslations table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $CardFaceTranslationsFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $CardFaceTranslationsOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $CardFaceTranslationsAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> oracleId = const Value.absent(),
                Value<String> lang = const Value.absent(),
                Value<int> faceIndex = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String?> typeLine = const Value.absent(),
                Value<String?> text$ = const Value.absent(),
              }) => CardFaceTranslationsCompanion(
                oracleId: oracleId,
                lang: lang,
                faceIndex: faceIndex,
                name: name,
                typeLine: typeLine,
                text$: text$,
              ),
          createCompanionCallback:
              ({
                required int oracleId,
                required String lang,
                required int faceIndex,
                required String name,
                Value<String?> typeLine = const Value.absent(),
                Value<String?> text$ = const Value.absent(),
              }) => CardFaceTranslationsCompanion.insert(
                oracleId: oracleId,
                lang: lang,
                faceIndex: faceIndex,
                name: name,
                typeLine: typeLine,
                text$: text$,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<CardFaceTranslations, CardFaceTranslation>(table),
                  $CardFaceTranslationsReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({oracleId = false}) {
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
                    if (oracleId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.oracleId,
                        referencedTable: $CardFaceTranslationsReferences
                            ._oracleIdTable(db),
                        referencedColumn: $CardFaceTranslationsReferences
                            ._oracleIdTable(db)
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

typedef $CardFaceTranslationsProcessedTableManager =
    ProcessedTableManager<
      _$CatalogDatabase,
      CardFaceTranslations,
      CardFaceTranslation,
      $CardFaceTranslationsFilterComposer,
      $CardFaceTranslationsOrderingComposer,
      $CardFaceTranslationsAnnotationComposer,
      $CardFaceTranslationsCreateCompanionBuilder,
      $CardFaceTranslationsUpdateCompanionBuilder,
      (CardFaceTranslation, $CardFaceTranslationsReferences),
      CardFaceTranslation,
      PrefetchHooks Function({bool oracleId})
    >;
typedef $PriceTrendsCreateCompanionBuilder = PriceTrendsCompanion Function({
  Value<int> printingId,
  Value<int?> price1dCents,
  Value<int?> price7dCents,
  Value<int?> price30dCents,
});
typedef $PriceTrendsUpdateCompanionBuilder = PriceTrendsCompanion Function({
  Value<int> printingId,
  Value<int?> price1dCents,
  Value<int?> price7dCents,
  Value<int?> price30dCents,
});

final class $PriceTrendsReferences
    extends BaseReferences<_$CatalogDatabase, PriceTrends, PriceTrend> {
  $PriceTrendsReferences(super.$_db, super.$_table, super.$_typedResult);

  static Printings _printingIdTable(_$CatalogDatabase db) =>
      db.printings.createAlias('price_trends__printing_id__printings__id');

  $PrintingsProcessedTableManager get printingId {
    final $_column = $_itemColumn<int>('printing_id')!;

    final manager = $PrintingsTableManager(
      $_db,
      $_db.printings,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_printingIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $PriceTrendsFilterComposer
    extends Composer<_$CatalogDatabase, PriceTrends> {
  $PriceTrendsFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get price1dCents => $composableBuilder(
    column: $table.price1dCents,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get price7dCents => $composableBuilder(
    column: $table.price7dCents,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get price30dCents => $composableBuilder(
    column: $table.price30dCents,
    builder: (column) => ColumnFilters(column),
  );

  $PrintingsFilterComposer get printingId {
    final $PrintingsFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.printingId,
      referencedTable: $db.printings,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $PrintingsFilterComposer(
            $db: $db,
            $table: $db.printings,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $PriceTrendsOrderingComposer
    extends Composer<_$CatalogDatabase, PriceTrends> {
  $PriceTrendsOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get price1dCents => $composableBuilder(
    column: $table.price1dCents,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get price7dCents => $composableBuilder(
    column: $table.price7dCents,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get price30dCents => $composableBuilder(
    column: $table.price30dCents,
    builder: (column) => ColumnOrderings(column),
  );

  $PrintingsOrderingComposer get printingId {
    final $PrintingsOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.printingId,
      referencedTable: $db.printings,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $PrintingsOrderingComposer(
            $db: $db,
            $table: $db.printings,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $PriceTrendsAnnotationComposer
    extends Composer<_$CatalogDatabase, PriceTrends> {
  $PriceTrendsAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get price1dCents => $composableBuilder(
    column: $table.price1dCents,
    builder: (column) => column,
  );

  GeneratedColumn<int> get price7dCents => $composableBuilder(
    column: $table.price7dCents,
    builder: (column) => column,
  );

  GeneratedColumn<int> get price30dCents => $composableBuilder(
    column: $table.price30dCents,
    builder: (column) => column,
  );

  $PrintingsAnnotationComposer get printingId {
    final $PrintingsAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.printingId,
      referencedTable: $db.printings,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $PrintingsAnnotationComposer(
            $db: $db,
            $table: $db.printings,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $PriceTrendsTableManager
    extends
        RootTableManager<
          _$CatalogDatabase,
          PriceTrends,
          PriceTrend,
          $PriceTrendsFilterComposer,
          $PriceTrendsOrderingComposer,
          $PriceTrendsAnnotationComposer,
          $PriceTrendsCreateCompanionBuilder,
          $PriceTrendsUpdateCompanionBuilder,
          (PriceTrend, $PriceTrendsReferences),
          PriceTrend,
          PrefetchHooks Function({bool printingId})
        > {
  $PriceTrendsTableManager(_$CatalogDatabase db, PriceTrends table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $PriceTrendsFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $PriceTrendsOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $PriceTrendsAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> printingId = const Value.absent(),
                Value<int?> price1dCents = const Value.absent(),
                Value<int?> price7dCents = const Value.absent(),
                Value<int?> price30dCents = const Value.absent(),
              }) => PriceTrendsCompanion(
                printingId: printingId,
                price1dCents: price1dCents,
                price7dCents: price7dCents,
                price30dCents: price30dCents,
              ),
          createCompanionCallback:
              ({
                Value<int> printingId = const Value.absent(),
                Value<int?> price1dCents = const Value.absent(),
                Value<int?> price7dCents = const Value.absent(),
                Value<int?> price30dCents = const Value.absent(),
              }) => PriceTrendsCompanion.insert(
                printingId: printingId,
                price1dCents: price1dCents,
                price7dCents: price7dCents,
                price30dCents: price30dCents,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<PriceTrends, PriceTrend>(table),
                  $PriceTrendsReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({printingId = false}) {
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
                    if (printingId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.printingId,
                        referencedTable: $PriceTrendsReferences
                            ._printingIdTable(db),
                        referencedColumn: $PriceTrendsReferences
                            ._printingIdTable(db)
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

typedef $PriceTrendsProcessedTableManager =
    ProcessedTableManager<
      _$CatalogDatabase,
      PriceTrends,
      PriceTrend,
      $PriceTrendsFilterComposer,
      $PriceTrendsOrderingComposer,
      $PriceTrendsAnnotationComposer,
      $PriceTrendsCreateCompanionBuilder,
      $PriceTrendsUpdateCompanionBuilder,
      (PriceTrend, $PriceTrendsReferences),
      PriceTrend,
      PrefetchHooks Function({bool printingId})
    >;
typedef $NamesFtsCreateCompanionBuilder = NamesFtsCompanion Function({
  required String name,
  required String nameIt,
  Value<int> rowid,
});
typedef $NamesFtsUpdateCompanionBuilder = NamesFtsCompanion Function({
  Value<String> name,
  Value<String> nameIt,
  Value<int> rowid,
});

class $NamesFtsFilterComposer extends Composer<_$CatalogDatabase, NamesFts> {
  $NamesFtsFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get nameIt => $composableBuilder(
    column: $table.nameIt,
    builder: (column) => ColumnFilters(column),
  );
}

class $NamesFtsOrderingComposer extends Composer<_$CatalogDatabase, NamesFts> {
  $NamesFtsOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nameIt => $composableBuilder(
    column: $table.nameIt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $NamesFtsAnnotationComposer
    extends Composer<_$CatalogDatabase, NamesFts> {
  $NamesFtsAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get nameIt =>
      $composableBuilder(column: $table.nameIt, builder: (column) => column);
}

class $NamesFtsTableManager
    extends
        RootTableManager<
          _$CatalogDatabase,
          NamesFts,
          NamesFt,
          $NamesFtsFilterComposer,
          $NamesFtsOrderingComposer,
          $NamesFtsAnnotationComposer,
          $NamesFtsCreateCompanionBuilder,
          $NamesFtsUpdateCompanionBuilder,
          (NamesFt, BaseReferences<_$CatalogDatabase, NamesFts, NamesFt>),
          NamesFt,
          PrefetchHooks Function()
        > {
  $NamesFtsTableManager(_$CatalogDatabase db, NamesFts table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $NamesFtsFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $NamesFtsOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $NamesFtsAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> name = const Value.absent(),
            Value<String> nameIt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) => NamesFtsCompanion(name: name, nameIt: nameIt, rowid: rowid),
          createCompanionCallback:
              ({
                required String name,
                required String nameIt,
                Value<int> rowid = const Value.absent(),
              }) => NamesFtsCompanion.insert(
                name: name,
                nameIt: nameIt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<NamesFts, NamesFt>(table),
                  BaseReferences<_$CatalogDatabase, NamesFts, NamesFt>(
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

typedef $NamesFtsProcessedTableManager =
    ProcessedTableManager<
      _$CatalogDatabase,
      NamesFts,
      NamesFt,
      $NamesFtsFilterComposer,
      $NamesFtsOrderingComposer,
      $NamesFtsAnnotationComposer,
      $NamesFtsCreateCompanionBuilder,
      $NamesFtsUpdateCompanionBuilder,
      (NamesFt, BaseReferences<_$CatalogDatabase, NamesFts, NamesFt>),
      NamesFt,
      PrefetchHooks Function()
    >;
typedef $TextFtsCreateCompanionBuilder = TextFtsCompanion Function({
  required String typeLine,
  required String oracleText,
  required String typeLineIt,
  required String textIt,
  Value<int> rowid,
});
typedef $TextFtsUpdateCompanionBuilder = TextFtsCompanion Function({
  Value<String> typeLine,
  Value<String> oracleText,
  Value<String> typeLineIt,
  Value<String> textIt,
  Value<int> rowid,
});

class $TextFtsFilterComposer extends Composer<_$CatalogDatabase, TextFts> {
  $TextFtsFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get typeLine => $composableBuilder(
    column: $table.typeLine,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get oracleText => $composableBuilder(
    column: $table.oracleText,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get typeLineIt => $composableBuilder(
    column: $table.typeLineIt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get textIt => $composableBuilder(
    column: $table.textIt,
    builder: (column) => ColumnFilters(column),
  );
}

class $TextFtsOrderingComposer extends Composer<_$CatalogDatabase, TextFts> {
  $TextFtsOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get typeLine => $composableBuilder(
    column: $table.typeLine,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get oracleText => $composableBuilder(
    column: $table.oracleText,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get typeLineIt => $composableBuilder(
    column: $table.typeLineIt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get textIt => $composableBuilder(
    column: $table.textIt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $TextFtsAnnotationComposer extends Composer<_$CatalogDatabase, TextFts> {
  $TextFtsAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get typeLine =>
      $composableBuilder(column: $table.typeLine, builder: (column) => column);

  GeneratedColumn<String> get oracleText => $composableBuilder(
    column: $table.oracleText,
    builder: (column) => column,
  );

  GeneratedColumn<String> get typeLineIt => $composableBuilder(
    column: $table.typeLineIt,
    builder: (column) => column,
  );

  GeneratedColumn<String> get textIt =>
      $composableBuilder(column: $table.textIt, builder: (column) => column);
}

class $TextFtsTableManager
    extends
        RootTableManager<
          _$CatalogDatabase,
          TextFts,
          TextFt,
          $TextFtsFilterComposer,
          $TextFtsOrderingComposer,
          $TextFtsAnnotationComposer,
          $TextFtsCreateCompanionBuilder,
          $TextFtsUpdateCompanionBuilder,
          (TextFt, BaseReferences<_$CatalogDatabase, TextFts, TextFt>),
          TextFt,
          PrefetchHooks Function()
        > {
  $TextFtsTableManager(_$CatalogDatabase db, TextFts table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $TextFtsFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $TextFtsOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $TextFtsAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> typeLine = const Value.absent(),
                Value<String> oracleText = const Value.absent(),
                Value<String> typeLineIt = const Value.absent(),
                Value<String> textIt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => TextFtsCompanion(
                typeLine: typeLine,
                oracleText: oracleText,
                typeLineIt: typeLineIt,
                textIt: textIt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String typeLine,
                required String oracleText,
                required String typeLineIt,
                required String textIt,
                Value<int> rowid = const Value.absent(),
              }) => TextFtsCompanion.insert(
                typeLine: typeLine,
                oracleText: oracleText,
                typeLineIt: typeLineIt,
                textIt: textIt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<TextFts, TextFt>(table),
                  BaseReferences<_$CatalogDatabase, TextFts, TextFt>(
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

typedef $TextFtsProcessedTableManager =
    ProcessedTableManager<
      _$CatalogDatabase,
      TextFts,
      TextFt,
      $TextFtsFilterComposer,
      $TextFtsOrderingComposer,
      $TextFtsAnnotationComposer,
      $TextFtsCreateCompanionBuilder,
      $TextFtsUpdateCompanionBuilder,
      (TextFt, BaseReferences<_$CatalogDatabase, TextFts, TextFt>),
      TextFt,
      PrefetchHooks Function()
    >;

class $CatalogDatabaseManager {
  final _$CatalogDatabase _db;
  $CatalogDatabaseManager(this._db);
  $MetaTableManager get meta => $MetaTableManager(_db, _db.meta);
  $SetsTableManager get sets => $SetsTableManager(_db, _db.sets);
  $OracleCardsTableManager get oracleCards =>
      $OracleCardsTableManager(_db, _db.oracleCards);
  $CardFacesTableManager get cardFaces =>
      $CardFacesTableManager(_db, _db.cardFaces);
  $PrintingsTableManager get printings =>
      $PrintingsTableManager(_db, _db.printings);
  $CardTranslationsTableManager get cardTranslations =>
      $CardTranslationsTableManager(_db, _db.cardTranslations);
  $CardFaceTranslationsTableManager get cardFaceTranslations =>
      $CardFaceTranslationsTableManager(_db, _db.cardFaceTranslations);
  $PriceTrendsTableManager get priceTrends =>
      $PriceTrendsTableManager(_db, _db.priceTrends);
  $NamesFtsTableManager get namesFts =>
      $NamesFtsTableManager(_db, _db.namesFts);
  $TextFtsTableManager get textFts => $TextFtsTableManager(_db, _db.textFts);
}
