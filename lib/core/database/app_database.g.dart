// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $CategoriesTable extends Categories
    with TableInfo<$CategoriesTable, Categorie> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CategoriesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    clientDefault: nouvelId,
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
    clientDefault: DateTime.now,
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
    clientDefault: DateTime.now,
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
  static const VerificationMeta _syncedMeta = const VerificationMeta('synced');
  @override
  late final GeneratedColumn<bool> synced = GeneratedColumn<bool>(
    'synced',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("synced" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _nomMeta = const VerificationMeta('nom');
  @override
  late final GeneratedColumn<String> nom = GeneratedColumn<String>(
    'nom',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 100,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    createdAt,
    updatedAt,
    deleted,
    synced,
    nom,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'categories';
  @override
  VerificationContext validateIntegrity(
    Insertable<Categorie> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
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
    if (data.containsKey('deleted')) {
      context.handle(
        _deletedMeta,
        deleted.isAcceptableOrUnknown(data['deleted']!, _deletedMeta),
      );
    }
    if (data.containsKey('synced')) {
      context.handle(
        _syncedMeta,
        synced.isAcceptableOrUnknown(data['synced']!, _syncedMeta),
      );
    }
    if (data.containsKey('nom')) {
      context.handle(
        _nomMeta,
        nom.isAcceptableOrUnknown(data['nom']!, _nomMeta),
      );
    } else if (isInserting) {
      context.missing(_nomMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Categorie map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Categorie(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      deleted: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}deleted'],
      )!,
      synced: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}synced'],
      )!,
      nom: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}nom'],
      )!,
    );
  }

  @override
  $CategoriesTable createAlias(String alias) {
    return $CategoriesTable(attachedDatabase, alias);
  }
}

class Categorie extends DataClass implements Insertable<Categorie> {
  final String id;
  final DateTime createdAt;
  final DateTime updatedAt;
  final bool deleted;
  final bool synced;
  final String nom;
  const Categorie({
    required this.id,
    required this.createdAt,
    required this.updatedAt,
    required this.deleted,
    required this.synced,
    required this.nom,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    map['deleted'] = Variable<bool>(deleted);
    map['synced'] = Variable<bool>(synced);
    map['nom'] = Variable<String>(nom);
    return map;
  }

  CategoriesCompanion toCompanion(bool nullToAbsent) {
    return CategoriesCompanion(
      id: Value(id),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      deleted: Value(deleted),
      synced: Value(synced),
      nom: Value(nom),
    );
  }

  factory Categorie.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Categorie(
      id: serializer.fromJson<String>(json['id']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      deleted: serializer.fromJson<bool>(json['deleted']),
      synced: serializer.fromJson<bool>(json['synced']),
      nom: serializer.fromJson<String>(json['nom']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'deleted': serializer.toJson<bool>(deleted),
      'synced': serializer.toJson<bool>(synced),
      'nom': serializer.toJson<String>(nom),
    };
  }

  Categorie copyWith({
    String? id,
    DateTime? createdAt,
    DateTime? updatedAt,
    bool? deleted,
    bool? synced,
    String? nom,
  }) => Categorie(
    id: id ?? this.id,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    deleted: deleted ?? this.deleted,
    synced: synced ?? this.synced,
    nom: nom ?? this.nom,
  );
  Categorie copyWithCompanion(CategoriesCompanion data) {
    return Categorie(
      id: data.id.present ? data.id.value : this.id,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deleted: data.deleted.present ? data.deleted.value : this.deleted,
      synced: data.synced.present ? data.synced.value : this.synced,
      nom: data.nom.present ? data.nom.value : this.nom,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Categorie(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deleted: $deleted, ')
          ..write('synced: $synced, ')
          ..write('nom: $nom')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, createdAt, updatedAt, deleted, synced, nom);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Categorie &&
          other.id == this.id &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.deleted == this.deleted &&
          other.synced == this.synced &&
          other.nom == this.nom);
}

class CategoriesCompanion extends UpdateCompanion<Categorie> {
  final Value<String> id;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<bool> deleted;
  final Value<bool> synced;
  final Value<String> nom;
  final Value<int> rowid;
  const CategoriesCompanion({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deleted = const Value.absent(),
    this.synced = const Value.absent(),
    this.nom = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CategoriesCompanion.insert({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deleted = const Value.absent(),
    this.synced = const Value.absent(),
    required String nom,
    this.rowid = const Value.absent(),
  }) : nom = Value(nom);
  static Insertable<Categorie> custom({
    Expression<String>? id,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<bool>? deleted,
    Expression<bool>? synced,
    Expression<String>? nom,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deleted != null) 'deleted': deleted,
      if (synced != null) 'synced': synced,
      if (nom != null) 'nom': nom,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CategoriesCompanion copyWith({
    Value<String>? id,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<bool>? deleted,
    Value<bool>? synced,
    Value<String>? nom,
    Value<int>? rowid,
  }) {
    return CategoriesCompanion(
      id: id ?? this.id,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deleted: deleted ?? this.deleted,
      synced: synced ?? this.synced,
      nom: nom ?? this.nom,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (deleted.present) {
      map['deleted'] = Variable<bool>(deleted.value);
    }
    if (synced.present) {
      map['synced'] = Variable<bool>(synced.value);
    }
    if (nom.present) {
      map['nom'] = Variable<String>(nom.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CategoriesCompanion(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deleted: $deleted, ')
          ..write('synced: $synced, ')
          ..write('nom: $nom, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ProduitsTable extends Produits with TableInfo<$ProduitsTable, Produit> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ProduitsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    clientDefault: nouvelId,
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
    clientDefault: DateTime.now,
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
    clientDefault: DateTime.now,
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
  static const VerificationMeta _syncedMeta = const VerificationMeta('synced');
  @override
  late final GeneratedColumn<bool> synced = GeneratedColumn<bool>(
    'synced',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("synced" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _designationMeta = const VerificationMeta(
    'designation',
  );
  @override
  late final GeneratedColumn<String> designation = GeneratedColumn<String>(
    'designation',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 200,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _designationNormaliseeMeta =
      const VerificationMeta('designationNormalisee');
  @override
  late final GeneratedColumn<String> designationNormalisee =
      GeneratedColumn<String>(
        'designation_normalisee',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: const Constant(''),
      );
  static const VerificationMeta _categorieIdMeta = const VerificationMeta(
    'categorieId',
  );
  @override
  late final GeneratedColumn<String> categorieId = GeneratedColumn<String>(
    'categorie_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES categories (id)',
    ),
  );
  static const VerificationMeta _referenceMeta = const VerificationMeta(
    'reference',
  );
  @override
  late final GeneratedColumn<String> reference = GeneratedColumn<String>(
    'reference',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _codeBarreMeta = const VerificationMeta(
    'codeBarre',
  );
  @override
  late final GeneratedColumn<String> codeBarre = GeneratedColumn<String>(
    'code_barre',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _formeMeta = const VerificationMeta('forme');
  @override
  late final GeneratedColumn<String> forme = GeneratedColumn<String>(
    'forme',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _dosageMeta = const VerificationMeta('dosage');
  @override
  late final GeneratedColumn<String> dosage = GeneratedColumn<String>(
    'dosage',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _surOrdonnanceMeta = const VerificationMeta(
    'surOrdonnance',
  );
  @override
  late final GeneratedColumn<bool> surOrdonnance = GeneratedColumn<bool>(
    'sur_ordonnance',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("sur_ordonnance" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  late final GeneratedColumnWithTypeConverter<UniteVente, String> uniteVente =
      GeneratedColumn<String>(
        'unite_vente',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: const Constant('boite'),
      ).withConverter<UniteVente>($ProduitsTable.$converteruniteVente);
  static const VerificationMeta _nomUniteMeta = const VerificationMeta(
    'nomUnite',
  );
  @override
  late final GeneratedColumn<String> nomUnite = GeneratedColumn<String>(
    'nom_unite',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('unité'),
  );
  static const VerificationMeta _unitesParBoiteMeta = const VerificationMeta(
    'unitesParBoite',
  );
  @override
  late final GeneratedColumn<int> unitesParBoite = GeneratedColumn<int>(
    'unites_par_boite',
    aliasedName,
    false,
    check: () => ComparableExpr(unitesParBoite).isBiggerOrEqualValue(1),
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  static const VerificationMeta _unitesParPlaquetteMeta =
      const VerificationMeta('unitesParPlaquette');
  @override
  late final GeneratedColumn<int> unitesParPlaquette = GeneratedColumn<int>(
    'unites_par_plaquette',
    aliasedName,
    true,
    check: () => ComparableExpr(unitesParPlaquette).isBiggerOrEqualValue(1),
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _prixVenteBoiteMeta = const VerificationMeta(
    'prixVenteBoite',
  );
  @override
  late final GeneratedColumn<int> prixVenteBoite = GeneratedColumn<int>(
    'prix_vente_boite',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _prixVentePlaquetteMeta =
      const VerificationMeta('prixVentePlaquette');
  @override
  late final GeneratedColumn<int> prixVentePlaquette = GeneratedColumn<int>(
    'prix_vente_plaquette',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _prixVenteUniteMeta = const VerificationMeta(
    'prixVenteUnite',
  );
  @override
  late final GeneratedColumn<int> prixVenteUnite = GeneratedColumn<int>(
    'prix_vente_unite',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<Devise, String> devise =
      GeneratedColumn<String>(
        'devise',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: const Constant('USD'),
      ).withConverter<Devise>($ProduitsTable.$converterdevise);
  static const VerificationMeta _seuilAlerteStockMeta = const VerificationMeta(
    'seuilAlerteStock',
  );
  @override
  late final GeneratedColumn<int> seuilAlerteStock = GeneratedColumn<int>(
    'seuil_alerte_stock',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(3),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    createdAt,
    updatedAt,
    deleted,
    synced,
    designation,
    designationNormalisee,
    categorieId,
    reference,
    codeBarre,
    forme,
    dosage,
    surOrdonnance,
    uniteVente,
    nomUnite,
    unitesParBoite,
    unitesParPlaquette,
    prixVenteBoite,
    prixVentePlaquette,
    prixVenteUnite,
    devise,
    seuilAlerteStock,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'produits';
  @override
  VerificationContext validateIntegrity(
    Insertable<Produit> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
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
    if (data.containsKey('deleted')) {
      context.handle(
        _deletedMeta,
        deleted.isAcceptableOrUnknown(data['deleted']!, _deletedMeta),
      );
    }
    if (data.containsKey('synced')) {
      context.handle(
        _syncedMeta,
        synced.isAcceptableOrUnknown(data['synced']!, _syncedMeta),
      );
    }
    if (data.containsKey('designation')) {
      context.handle(
        _designationMeta,
        designation.isAcceptableOrUnknown(
          data['designation']!,
          _designationMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_designationMeta);
    }
    if (data.containsKey('designation_normalisee')) {
      context.handle(
        _designationNormaliseeMeta,
        designationNormalisee.isAcceptableOrUnknown(
          data['designation_normalisee']!,
          _designationNormaliseeMeta,
        ),
      );
    }
    if (data.containsKey('categorie_id')) {
      context.handle(
        _categorieIdMeta,
        categorieId.isAcceptableOrUnknown(
          data['categorie_id']!,
          _categorieIdMeta,
        ),
      );
    }
    if (data.containsKey('reference')) {
      context.handle(
        _referenceMeta,
        reference.isAcceptableOrUnknown(data['reference']!, _referenceMeta),
      );
    }
    if (data.containsKey('code_barre')) {
      context.handle(
        _codeBarreMeta,
        codeBarre.isAcceptableOrUnknown(data['code_barre']!, _codeBarreMeta),
      );
    }
    if (data.containsKey('forme')) {
      context.handle(
        _formeMeta,
        forme.isAcceptableOrUnknown(data['forme']!, _formeMeta),
      );
    }
    if (data.containsKey('dosage')) {
      context.handle(
        _dosageMeta,
        dosage.isAcceptableOrUnknown(data['dosage']!, _dosageMeta),
      );
    }
    if (data.containsKey('sur_ordonnance')) {
      context.handle(
        _surOrdonnanceMeta,
        surOrdonnance.isAcceptableOrUnknown(
          data['sur_ordonnance']!,
          _surOrdonnanceMeta,
        ),
      );
    }
    if (data.containsKey('nom_unite')) {
      context.handle(
        _nomUniteMeta,
        nomUnite.isAcceptableOrUnknown(data['nom_unite']!, _nomUniteMeta),
      );
    }
    if (data.containsKey('unites_par_boite')) {
      context.handle(
        _unitesParBoiteMeta,
        unitesParBoite.isAcceptableOrUnknown(
          data['unites_par_boite']!,
          _unitesParBoiteMeta,
        ),
      );
    }
    if (data.containsKey('unites_par_plaquette')) {
      context.handle(
        _unitesParPlaquetteMeta,
        unitesParPlaquette.isAcceptableOrUnknown(
          data['unites_par_plaquette']!,
          _unitesParPlaquetteMeta,
        ),
      );
    }
    if (data.containsKey('prix_vente_boite')) {
      context.handle(
        _prixVenteBoiteMeta,
        prixVenteBoite.isAcceptableOrUnknown(
          data['prix_vente_boite']!,
          _prixVenteBoiteMeta,
        ),
      );
    }
    if (data.containsKey('prix_vente_plaquette')) {
      context.handle(
        _prixVentePlaquetteMeta,
        prixVentePlaquette.isAcceptableOrUnknown(
          data['prix_vente_plaquette']!,
          _prixVentePlaquetteMeta,
        ),
      );
    }
    if (data.containsKey('prix_vente_unite')) {
      context.handle(
        _prixVenteUniteMeta,
        prixVenteUnite.isAcceptableOrUnknown(
          data['prix_vente_unite']!,
          _prixVenteUniteMeta,
        ),
      );
    }
    if (data.containsKey('seuil_alerte_stock')) {
      context.handle(
        _seuilAlerteStockMeta,
        seuilAlerteStock.isAcceptableOrUnknown(
          data['seuil_alerte_stock']!,
          _seuilAlerteStockMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Produit map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Produit(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      deleted: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}deleted'],
      )!,
      synced: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}synced'],
      )!,
      designation: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}designation'],
      )!,
      designationNormalisee: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}designation_normalisee'],
      )!,
      categorieId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}categorie_id'],
      ),
      reference: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}reference'],
      ),
      codeBarre: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}code_barre'],
      ),
      forme: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}forme'],
      ),
      dosage: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}dosage'],
      ),
      surOrdonnance: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}sur_ordonnance'],
      )!,
      uniteVente: $ProduitsTable.$converteruniteVente.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}unite_vente'],
        )!,
      ),
      nomUnite: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}nom_unite'],
      )!,
      unitesParBoite: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}unites_par_boite'],
      )!,
      unitesParPlaquette: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}unites_par_plaquette'],
      ),
      prixVenteBoite: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}prix_vente_boite'],
      )!,
      prixVentePlaquette: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}prix_vente_plaquette'],
      ),
      prixVenteUnite: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}prix_vente_unite'],
      ),
      devise: $ProduitsTable.$converterdevise.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}devise'],
        )!,
      ),
      seuilAlerteStock: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}seuil_alerte_stock'],
      )!,
    );
  }

  @override
  $ProduitsTable createAlias(String alias) {
    return $ProduitsTable(attachedDatabase, alias);
  }

  static TypeConverter<UniteVente, String> $converteruniteVente =
      const CodeEnumConverter(UniteVente.values);
  static TypeConverter<Devise, String> $converterdevise =
      const CodeEnumConverter(Devise.values);
}

class Produit extends DataClass implements Insertable<Produit> {
  final String id;
  final DateTime createdAt;
  final DateTime updatedAt;
  final bool deleted;
  final bool synced;
  final String designation;

  /// Désignation en minuscules sans accents, pour la recherche rapide
  /// (« paracetamol » trouve « Paracétamol »). Remplie par ProduitsDao.
  /// (v2)
  final String designationNormalisee;
  final String? categorieId;
  final String? reference;
  final String? codeBarre;
  final String? forme;
  final String? dosage;
  final bool surOrdonnance;

  /// Unité de vente habituelle du produit.
  final UniteVente uniteVente;

  /// Nom de la plus petite unité : comprimé, gélule, flacon, ampoule… (v2)
  final String nomUnite;

  /// Nombre total d'unités de base dans une boîte
  /// (ex. 10 comprimés × 3 plaquettes = 30).
  final int unitesParBoite;

  /// Unités de base par plaquette (ex. 10), null si le produit n'a pas de
  /// plaquettes. `unites_par_boite` en est alors un multiple. (v2)
  final int? unitesParPlaquette;

  /// Prix de vente d'une boîte, en centimes de [devise] (0 = non renseigné).
  final int prixVenteBoite;

  /// Prix de vente d'une plaquette, en centimes de [devise]
  /// (null si le produit ne se vend pas à la plaquette). (v2)
  final int? prixVentePlaquette;

  /// Prix de vente d'une unité au détail, en centimes de [devise]
  /// (null si le produit ne se vend pas au détail).
  final int? prixVenteUnite;

  /// Devise des prix de vente (ajout : nécessaire pour interpréter les prix).
  final Devise devise;

  /// Seuil d'alerte exprimé dans l'unité de vente du produit
  /// (boîtes, plaquettes ou unités selon [uniteVente]).
  final int seuilAlerteStock;
  const Produit({
    required this.id,
    required this.createdAt,
    required this.updatedAt,
    required this.deleted,
    required this.synced,
    required this.designation,
    required this.designationNormalisee,
    this.categorieId,
    this.reference,
    this.codeBarre,
    this.forme,
    this.dosage,
    required this.surOrdonnance,
    required this.uniteVente,
    required this.nomUnite,
    required this.unitesParBoite,
    this.unitesParPlaquette,
    required this.prixVenteBoite,
    this.prixVentePlaquette,
    this.prixVenteUnite,
    required this.devise,
    required this.seuilAlerteStock,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    map['deleted'] = Variable<bool>(deleted);
    map['synced'] = Variable<bool>(synced);
    map['designation'] = Variable<String>(designation);
    map['designation_normalisee'] = Variable<String>(designationNormalisee);
    if (!nullToAbsent || categorieId != null) {
      map['categorie_id'] = Variable<String>(categorieId);
    }
    if (!nullToAbsent || reference != null) {
      map['reference'] = Variable<String>(reference);
    }
    if (!nullToAbsent || codeBarre != null) {
      map['code_barre'] = Variable<String>(codeBarre);
    }
    if (!nullToAbsent || forme != null) {
      map['forme'] = Variable<String>(forme);
    }
    if (!nullToAbsent || dosage != null) {
      map['dosage'] = Variable<String>(dosage);
    }
    map['sur_ordonnance'] = Variable<bool>(surOrdonnance);
    {
      map['unite_vente'] = Variable<String>(
        $ProduitsTable.$converteruniteVente.toSql(uniteVente),
      );
    }
    map['nom_unite'] = Variable<String>(nomUnite);
    map['unites_par_boite'] = Variable<int>(unitesParBoite);
    if (!nullToAbsent || unitesParPlaquette != null) {
      map['unites_par_plaquette'] = Variable<int>(unitesParPlaquette);
    }
    map['prix_vente_boite'] = Variable<int>(prixVenteBoite);
    if (!nullToAbsent || prixVentePlaquette != null) {
      map['prix_vente_plaquette'] = Variable<int>(prixVentePlaquette);
    }
    if (!nullToAbsent || prixVenteUnite != null) {
      map['prix_vente_unite'] = Variable<int>(prixVenteUnite);
    }
    {
      map['devise'] = Variable<String>(
        $ProduitsTable.$converterdevise.toSql(devise),
      );
    }
    map['seuil_alerte_stock'] = Variable<int>(seuilAlerteStock);
    return map;
  }

  ProduitsCompanion toCompanion(bool nullToAbsent) {
    return ProduitsCompanion(
      id: Value(id),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      deleted: Value(deleted),
      synced: Value(synced),
      designation: Value(designation),
      designationNormalisee: Value(designationNormalisee),
      categorieId: categorieId == null && nullToAbsent
          ? const Value.absent()
          : Value(categorieId),
      reference: reference == null && nullToAbsent
          ? const Value.absent()
          : Value(reference),
      codeBarre: codeBarre == null && nullToAbsent
          ? const Value.absent()
          : Value(codeBarre),
      forme: forme == null && nullToAbsent
          ? const Value.absent()
          : Value(forme),
      dosage: dosage == null && nullToAbsent
          ? const Value.absent()
          : Value(dosage),
      surOrdonnance: Value(surOrdonnance),
      uniteVente: Value(uniteVente),
      nomUnite: Value(nomUnite),
      unitesParBoite: Value(unitesParBoite),
      unitesParPlaquette: unitesParPlaquette == null && nullToAbsent
          ? const Value.absent()
          : Value(unitesParPlaquette),
      prixVenteBoite: Value(prixVenteBoite),
      prixVentePlaquette: prixVentePlaquette == null && nullToAbsent
          ? const Value.absent()
          : Value(prixVentePlaquette),
      prixVenteUnite: prixVenteUnite == null && nullToAbsent
          ? const Value.absent()
          : Value(prixVenteUnite),
      devise: Value(devise),
      seuilAlerteStock: Value(seuilAlerteStock),
    );
  }

  factory Produit.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Produit(
      id: serializer.fromJson<String>(json['id']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      deleted: serializer.fromJson<bool>(json['deleted']),
      synced: serializer.fromJson<bool>(json['synced']),
      designation: serializer.fromJson<String>(json['designation']),
      designationNormalisee: serializer.fromJson<String>(
        json['designationNormalisee'],
      ),
      categorieId: serializer.fromJson<String?>(json['categorieId']),
      reference: serializer.fromJson<String?>(json['reference']),
      codeBarre: serializer.fromJson<String?>(json['codeBarre']),
      forme: serializer.fromJson<String?>(json['forme']),
      dosage: serializer.fromJson<String?>(json['dosage']),
      surOrdonnance: serializer.fromJson<bool>(json['surOrdonnance']),
      uniteVente: serializer.fromJson<UniteVente>(json['uniteVente']),
      nomUnite: serializer.fromJson<String>(json['nomUnite']),
      unitesParBoite: serializer.fromJson<int>(json['unitesParBoite']),
      unitesParPlaquette: serializer.fromJson<int?>(json['unitesParPlaquette']),
      prixVenteBoite: serializer.fromJson<int>(json['prixVenteBoite']),
      prixVentePlaquette: serializer.fromJson<int?>(json['prixVentePlaquette']),
      prixVenteUnite: serializer.fromJson<int?>(json['prixVenteUnite']),
      devise: serializer.fromJson<Devise>(json['devise']),
      seuilAlerteStock: serializer.fromJson<int>(json['seuilAlerteStock']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'deleted': serializer.toJson<bool>(deleted),
      'synced': serializer.toJson<bool>(synced),
      'designation': serializer.toJson<String>(designation),
      'designationNormalisee': serializer.toJson<String>(designationNormalisee),
      'categorieId': serializer.toJson<String?>(categorieId),
      'reference': serializer.toJson<String?>(reference),
      'codeBarre': serializer.toJson<String?>(codeBarre),
      'forme': serializer.toJson<String?>(forme),
      'dosage': serializer.toJson<String?>(dosage),
      'surOrdonnance': serializer.toJson<bool>(surOrdonnance),
      'uniteVente': serializer.toJson<UniteVente>(uniteVente),
      'nomUnite': serializer.toJson<String>(nomUnite),
      'unitesParBoite': serializer.toJson<int>(unitesParBoite),
      'unitesParPlaquette': serializer.toJson<int?>(unitesParPlaquette),
      'prixVenteBoite': serializer.toJson<int>(prixVenteBoite),
      'prixVentePlaquette': serializer.toJson<int?>(prixVentePlaquette),
      'prixVenteUnite': serializer.toJson<int?>(prixVenteUnite),
      'devise': serializer.toJson<Devise>(devise),
      'seuilAlerteStock': serializer.toJson<int>(seuilAlerteStock),
    };
  }

  Produit copyWith({
    String? id,
    DateTime? createdAt,
    DateTime? updatedAt,
    bool? deleted,
    bool? synced,
    String? designation,
    String? designationNormalisee,
    Value<String?> categorieId = const Value.absent(),
    Value<String?> reference = const Value.absent(),
    Value<String?> codeBarre = const Value.absent(),
    Value<String?> forme = const Value.absent(),
    Value<String?> dosage = const Value.absent(),
    bool? surOrdonnance,
    UniteVente? uniteVente,
    String? nomUnite,
    int? unitesParBoite,
    Value<int?> unitesParPlaquette = const Value.absent(),
    int? prixVenteBoite,
    Value<int?> prixVentePlaquette = const Value.absent(),
    Value<int?> prixVenteUnite = const Value.absent(),
    Devise? devise,
    int? seuilAlerteStock,
  }) => Produit(
    id: id ?? this.id,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    deleted: deleted ?? this.deleted,
    synced: synced ?? this.synced,
    designation: designation ?? this.designation,
    designationNormalisee: designationNormalisee ?? this.designationNormalisee,
    categorieId: categorieId.present ? categorieId.value : this.categorieId,
    reference: reference.present ? reference.value : this.reference,
    codeBarre: codeBarre.present ? codeBarre.value : this.codeBarre,
    forme: forme.present ? forme.value : this.forme,
    dosage: dosage.present ? dosage.value : this.dosage,
    surOrdonnance: surOrdonnance ?? this.surOrdonnance,
    uniteVente: uniteVente ?? this.uniteVente,
    nomUnite: nomUnite ?? this.nomUnite,
    unitesParBoite: unitesParBoite ?? this.unitesParBoite,
    unitesParPlaquette: unitesParPlaquette.present
        ? unitesParPlaquette.value
        : this.unitesParPlaquette,
    prixVenteBoite: prixVenteBoite ?? this.prixVenteBoite,
    prixVentePlaquette: prixVentePlaquette.present
        ? prixVentePlaquette.value
        : this.prixVentePlaquette,
    prixVenteUnite: prixVenteUnite.present
        ? prixVenteUnite.value
        : this.prixVenteUnite,
    devise: devise ?? this.devise,
    seuilAlerteStock: seuilAlerteStock ?? this.seuilAlerteStock,
  );
  Produit copyWithCompanion(ProduitsCompanion data) {
    return Produit(
      id: data.id.present ? data.id.value : this.id,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deleted: data.deleted.present ? data.deleted.value : this.deleted,
      synced: data.synced.present ? data.synced.value : this.synced,
      designation: data.designation.present
          ? data.designation.value
          : this.designation,
      designationNormalisee: data.designationNormalisee.present
          ? data.designationNormalisee.value
          : this.designationNormalisee,
      categorieId: data.categorieId.present
          ? data.categorieId.value
          : this.categorieId,
      reference: data.reference.present ? data.reference.value : this.reference,
      codeBarre: data.codeBarre.present ? data.codeBarre.value : this.codeBarre,
      forme: data.forme.present ? data.forme.value : this.forme,
      dosage: data.dosage.present ? data.dosage.value : this.dosage,
      surOrdonnance: data.surOrdonnance.present
          ? data.surOrdonnance.value
          : this.surOrdonnance,
      uniteVente: data.uniteVente.present
          ? data.uniteVente.value
          : this.uniteVente,
      nomUnite: data.nomUnite.present ? data.nomUnite.value : this.nomUnite,
      unitesParBoite: data.unitesParBoite.present
          ? data.unitesParBoite.value
          : this.unitesParBoite,
      unitesParPlaquette: data.unitesParPlaquette.present
          ? data.unitesParPlaquette.value
          : this.unitesParPlaquette,
      prixVenteBoite: data.prixVenteBoite.present
          ? data.prixVenteBoite.value
          : this.prixVenteBoite,
      prixVentePlaquette: data.prixVentePlaquette.present
          ? data.prixVentePlaquette.value
          : this.prixVentePlaquette,
      prixVenteUnite: data.prixVenteUnite.present
          ? data.prixVenteUnite.value
          : this.prixVenteUnite,
      devise: data.devise.present ? data.devise.value : this.devise,
      seuilAlerteStock: data.seuilAlerteStock.present
          ? data.seuilAlerteStock.value
          : this.seuilAlerteStock,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Produit(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deleted: $deleted, ')
          ..write('synced: $synced, ')
          ..write('designation: $designation, ')
          ..write('designationNormalisee: $designationNormalisee, ')
          ..write('categorieId: $categorieId, ')
          ..write('reference: $reference, ')
          ..write('codeBarre: $codeBarre, ')
          ..write('forme: $forme, ')
          ..write('dosage: $dosage, ')
          ..write('surOrdonnance: $surOrdonnance, ')
          ..write('uniteVente: $uniteVente, ')
          ..write('nomUnite: $nomUnite, ')
          ..write('unitesParBoite: $unitesParBoite, ')
          ..write('unitesParPlaquette: $unitesParPlaquette, ')
          ..write('prixVenteBoite: $prixVenteBoite, ')
          ..write('prixVentePlaquette: $prixVentePlaquette, ')
          ..write('prixVenteUnite: $prixVenteUnite, ')
          ..write('devise: $devise, ')
          ..write('seuilAlerteStock: $seuilAlerteStock')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hashAll([
    id,
    createdAt,
    updatedAt,
    deleted,
    synced,
    designation,
    designationNormalisee,
    categorieId,
    reference,
    codeBarre,
    forme,
    dosage,
    surOrdonnance,
    uniteVente,
    nomUnite,
    unitesParBoite,
    unitesParPlaquette,
    prixVenteBoite,
    prixVentePlaquette,
    prixVenteUnite,
    devise,
    seuilAlerteStock,
  ]);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Produit &&
          other.id == this.id &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.deleted == this.deleted &&
          other.synced == this.synced &&
          other.designation == this.designation &&
          other.designationNormalisee == this.designationNormalisee &&
          other.categorieId == this.categorieId &&
          other.reference == this.reference &&
          other.codeBarre == this.codeBarre &&
          other.forme == this.forme &&
          other.dosage == this.dosage &&
          other.surOrdonnance == this.surOrdonnance &&
          other.uniteVente == this.uniteVente &&
          other.nomUnite == this.nomUnite &&
          other.unitesParBoite == this.unitesParBoite &&
          other.unitesParPlaquette == this.unitesParPlaquette &&
          other.prixVenteBoite == this.prixVenteBoite &&
          other.prixVentePlaquette == this.prixVentePlaquette &&
          other.prixVenteUnite == this.prixVenteUnite &&
          other.devise == this.devise &&
          other.seuilAlerteStock == this.seuilAlerteStock);
}

class ProduitsCompanion extends UpdateCompanion<Produit> {
  final Value<String> id;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<bool> deleted;
  final Value<bool> synced;
  final Value<String> designation;
  final Value<String> designationNormalisee;
  final Value<String?> categorieId;
  final Value<String?> reference;
  final Value<String?> codeBarre;
  final Value<String?> forme;
  final Value<String?> dosage;
  final Value<bool> surOrdonnance;
  final Value<UniteVente> uniteVente;
  final Value<String> nomUnite;
  final Value<int> unitesParBoite;
  final Value<int?> unitesParPlaquette;
  final Value<int> prixVenteBoite;
  final Value<int?> prixVentePlaquette;
  final Value<int?> prixVenteUnite;
  final Value<Devise> devise;
  final Value<int> seuilAlerteStock;
  final Value<int> rowid;
  const ProduitsCompanion({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deleted = const Value.absent(),
    this.synced = const Value.absent(),
    this.designation = const Value.absent(),
    this.designationNormalisee = const Value.absent(),
    this.categorieId = const Value.absent(),
    this.reference = const Value.absent(),
    this.codeBarre = const Value.absent(),
    this.forme = const Value.absent(),
    this.dosage = const Value.absent(),
    this.surOrdonnance = const Value.absent(),
    this.uniteVente = const Value.absent(),
    this.nomUnite = const Value.absent(),
    this.unitesParBoite = const Value.absent(),
    this.unitesParPlaquette = const Value.absent(),
    this.prixVenteBoite = const Value.absent(),
    this.prixVentePlaquette = const Value.absent(),
    this.prixVenteUnite = const Value.absent(),
    this.devise = const Value.absent(),
    this.seuilAlerteStock = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ProduitsCompanion.insert({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deleted = const Value.absent(),
    this.synced = const Value.absent(),
    required String designation,
    this.designationNormalisee = const Value.absent(),
    this.categorieId = const Value.absent(),
    this.reference = const Value.absent(),
    this.codeBarre = const Value.absent(),
    this.forme = const Value.absent(),
    this.dosage = const Value.absent(),
    this.surOrdonnance = const Value.absent(),
    this.uniteVente = const Value.absent(),
    this.nomUnite = const Value.absent(),
    this.unitesParBoite = const Value.absent(),
    this.unitesParPlaquette = const Value.absent(),
    this.prixVenteBoite = const Value.absent(),
    this.prixVentePlaquette = const Value.absent(),
    this.prixVenteUnite = const Value.absent(),
    this.devise = const Value.absent(),
    this.seuilAlerteStock = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : designation = Value(designation);
  static Insertable<Produit> custom({
    Expression<String>? id,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<bool>? deleted,
    Expression<bool>? synced,
    Expression<String>? designation,
    Expression<String>? designationNormalisee,
    Expression<String>? categorieId,
    Expression<String>? reference,
    Expression<String>? codeBarre,
    Expression<String>? forme,
    Expression<String>? dosage,
    Expression<bool>? surOrdonnance,
    Expression<String>? uniteVente,
    Expression<String>? nomUnite,
    Expression<int>? unitesParBoite,
    Expression<int>? unitesParPlaquette,
    Expression<int>? prixVenteBoite,
    Expression<int>? prixVentePlaquette,
    Expression<int>? prixVenteUnite,
    Expression<String>? devise,
    Expression<int>? seuilAlerteStock,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deleted != null) 'deleted': deleted,
      if (synced != null) 'synced': synced,
      if (designation != null) 'designation': designation,
      if (designationNormalisee != null)
        'designation_normalisee': designationNormalisee,
      if (categorieId != null) 'categorie_id': categorieId,
      if (reference != null) 'reference': reference,
      if (codeBarre != null) 'code_barre': codeBarre,
      if (forme != null) 'forme': forme,
      if (dosage != null) 'dosage': dosage,
      if (surOrdonnance != null) 'sur_ordonnance': surOrdonnance,
      if (uniteVente != null) 'unite_vente': uniteVente,
      if (nomUnite != null) 'nom_unite': nomUnite,
      if (unitesParBoite != null) 'unites_par_boite': unitesParBoite,
      if (unitesParPlaquette != null)
        'unites_par_plaquette': unitesParPlaquette,
      if (prixVenteBoite != null) 'prix_vente_boite': prixVenteBoite,
      if (prixVentePlaquette != null)
        'prix_vente_plaquette': prixVentePlaquette,
      if (prixVenteUnite != null) 'prix_vente_unite': prixVenteUnite,
      if (devise != null) 'devise': devise,
      if (seuilAlerteStock != null) 'seuil_alerte_stock': seuilAlerteStock,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ProduitsCompanion copyWith({
    Value<String>? id,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<bool>? deleted,
    Value<bool>? synced,
    Value<String>? designation,
    Value<String>? designationNormalisee,
    Value<String?>? categorieId,
    Value<String?>? reference,
    Value<String?>? codeBarre,
    Value<String?>? forme,
    Value<String?>? dosage,
    Value<bool>? surOrdonnance,
    Value<UniteVente>? uniteVente,
    Value<String>? nomUnite,
    Value<int>? unitesParBoite,
    Value<int?>? unitesParPlaquette,
    Value<int>? prixVenteBoite,
    Value<int?>? prixVentePlaquette,
    Value<int?>? prixVenteUnite,
    Value<Devise>? devise,
    Value<int>? seuilAlerteStock,
    Value<int>? rowid,
  }) {
    return ProduitsCompanion(
      id: id ?? this.id,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deleted: deleted ?? this.deleted,
      synced: synced ?? this.synced,
      designation: designation ?? this.designation,
      designationNormalisee:
          designationNormalisee ?? this.designationNormalisee,
      categorieId: categorieId ?? this.categorieId,
      reference: reference ?? this.reference,
      codeBarre: codeBarre ?? this.codeBarre,
      forme: forme ?? this.forme,
      dosage: dosage ?? this.dosage,
      surOrdonnance: surOrdonnance ?? this.surOrdonnance,
      uniteVente: uniteVente ?? this.uniteVente,
      nomUnite: nomUnite ?? this.nomUnite,
      unitesParBoite: unitesParBoite ?? this.unitesParBoite,
      unitesParPlaquette: unitesParPlaquette ?? this.unitesParPlaquette,
      prixVenteBoite: prixVenteBoite ?? this.prixVenteBoite,
      prixVentePlaquette: prixVentePlaquette ?? this.prixVentePlaquette,
      prixVenteUnite: prixVenteUnite ?? this.prixVenteUnite,
      devise: devise ?? this.devise,
      seuilAlerteStock: seuilAlerteStock ?? this.seuilAlerteStock,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (deleted.present) {
      map['deleted'] = Variable<bool>(deleted.value);
    }
    if (synced.present) {
      map['synced'] = Variable<bool>(synced.value);
    }
    if (designation.present) {
      map['designation'] = Variable<String>(designation.value);
    }
    if (designationNormalisee.present) {
      map['designation_normalisee'] = Variable<String>(
        designationNormalisee.value,
      );
    }
    if (categorieId.present) {
      map['categorie_id'] = Variable<String>(categorieId.value);
    }
    if (reference.present) {
      map['reference'] = Variable<String>(reference.value);
    }
    if (codeBarre.present) {
      map['code_barre'] = Variable<String>(codeBarre.value);
    }
    if (forme.present) {
      map['forme'] = Variable<String>(forme.value);
    }
    if (dosage.present) {
      map['dosage'] = Variable<String>(dosage.value);
    }
    if (surOrdonnance.present) {
      map['sur_ordonnance'] = Variable<bool>(surOrdonnance.value);
    }
    if (uniteVente.present) {
      map['unite_vente'] = Variable<String>(
        $ProduitsTable.$converteruniteVente.toSql(uniteVente.value),
      );
    }
    if (nomUnite.present) {
      map['nom_unite'] = Variable<String>(nomUnite.value);
    }
    if (unitesParBoite.present) {
      map['unites_par_boite'] = Variable<int>(unitesParBoite.value);
    }
    if (unitesParPlaquette.present) {
      map['unites_par_plaquette'] = Variable<int>(unitesParPlaquette.value);
    }
    if (prixVenteBoite.present) {
      map['prix_vente_boite'] = Variable<int>(prixVenteBoite.value);
    }
    if (prixVentePlaquette.present) {
      map['prix_vente_plaquette'] = Variable<int>(prixVentePlaquette.value);
    }
    if (prixVenteUnite.present) {
      map['prix_vente_unite'] = Variable<int>(prixVenteUnite.value);
    }
    if (devise.present) {
      map['devise'] = Variable<String>(
        $ProduitsTable.$converterdevise.toSql(devise.value),
      );
    }
    if (seuilAlerteStock.present) {
      map['seuil_alerte_stock'] = Variable<int>(seuilAlerteStock.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ProduitsCompanion(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deleted: $deleted, ')
          ..write('synced: $synced, ')
          ..write('designation: $designation, ')
          ..write('designationNormalisee: $designationNormalisee, ')
          ..write('categorieId: $categorieId, ')
          ..write('reference: $reference, ')
          ..write('codeBarre: $codeBarre, ')
          ..write('forme: $forme, ')
          ..write('dosage: $dosage, ')
          ..write('surOrdonnance: $surOrdonnance, ')
          ..write('uniteVente: $uniteVente, ')
          ..write('nomUnite: $nomUnite, ')
          ..write('unitesParBoite: $unitesParBoite, ')
          ..write('unitesParPlaquette: $unitesParPlaquette, ')
          ..write('prixVenteBoite: $prixVenteBoite, ')
          ..write('prixVentePlaquette: $prixVentePlaquette, ')
          ..write('prixVenteUnite: $prixVenteUnite, ')
          ..write('devise: $devise, ')
          ..write('seuilAlerteStock: $seuilAlerteStock, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $FournisseursTable extends Fournisseurs
    with TableInfo<$FournisseursTable, Fournisseur> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $FournisseursTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    clientDefault: nouvelId,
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
    clientDefault: DateTime.now,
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
    clientDefault: DateTime.now,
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
  static const VerificationMeta _syncedMeta = const VerificationMeta('synced');
  @override
  late final GeneratedColumn<bool> synced = GeneratedColumn<bool>(
    'synced',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("synced" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _nomMeta = const VerificationMeta('nom');
  @override
  late final GeneratedColumn<String> nom = GeneratedColumn<String>(
    'nom',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 150,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _telephoneMeta = const VerificationMeta(
    'telephone',
  );
  @override
  late final GeneratedColumn<String> telephone = GeneratedColumn<String>(
    'telephone',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _adresseMeta = const VerificationMeta(
    'adresse',
  );
  @override
  late final GeneratedColumn<String> adresse = GeneratedColumn<String>(
    'adresse',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    createdAt,
    updatedAt,
    deleted,
    synced,
    nom,
    telephone,
    adresse,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'fournisseurs';
  @override
  VerificationContext validateIntegrity(
    Insertable<Fournisseur> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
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
    if (data.containsKey('deleted')) {
      context.handle(
        _deletedMeta,
        deleted.isAcceptableOrUnknown(data['deleted']!, _deletedMeta),
      );
    }
    if (data.containsKey('synced')) {
      context.handle(
        _syncedMeta,
        synced.isAcceptableOrUnknown(data['synced']!, _syncedMeta),
      );
    }
    if (data.containsKey('nom')) {
      context.handle(
        _nomMeta,
        nom.isAcceptableOrUnknown(data['nom']!, _nomMeta),
      );
    } else if (isInserting) {
      context.missing(_nomMeta);
    }
    if (data.containsKey('telephone')) {
      context.handle(
        _telephoneMeta,
        telephone.isAcceptableOrUnknown(data['telephone']!, _telephoneMeta),
      );
    }
    if (data.containsKey('adresse')) {
      context.handle(
        _adresseMeta,
        adresse.isAcceptableOrUnknown(data['adresse']!, _adresseMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Fournisseur map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Fournisseur(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      deleted: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}deleted'],
      )!,
      synced: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}synced'],
      )!,
      nom: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}nom'],
      )!,
      telephone: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}telephone'],
      ),
      adresse: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}adresse'],
      ),
    );
  }

  @override
  $FournisseursTable createAlias(String alias) {
    return $FournisseursTable(attachedDatabase, alias);
  }
}

class Fournisseur extends DataClass implements Insertable<Fournisseur> {
  final String id;
  final DateTime createdAt;
  final DateTime updatedAt;
  final bool deleted;
  final bool synced;
  final String nom;
  final String? telephone;
  final String? adresse;
  const Fournisseur({
    required this.id,
    required this.createdAt,
    required this.updatedAt,
    required this.deleted,
    required this.synced,
    required this.nom,
    this.telephone,
    this.adresse,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    map['deleted'] = Variable<bool>(deleted);
    map['synced'] = Variable<bool>(synced);
    map['nom'] = Variable<String>(nom);
    if (!nullToAbsent || telephone != null) {
      map['telephone'] = Variable<String>(telephone);
    }
    if (!nullToAbsent || adresse != null) {
      map['adresse'] = Variable<String>(adresse);
    }
    return map;
  }

  FournisseursCompanion toCompanion(bool nullToAbsent) {
    return FournisseursCompanion(
      id: Value(id),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      deleted: Value(deleted),
      synced: Value(synced),
      nom: Value(nom),
      telephone: telephone == null && nullToAbsent
          ? const Value.absent()
          : Value(telephone),
      adresse: adresse == null && nullToAbsent
          ? const Value.absent()
          : Value(adresse),
    );
  }

  factory Fournisseur.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Fournisseur(
      id: serializer.fromJson<String>(json['id']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      deleted: serializer.fromJson<bool>(json['deleted']),
      synced: serializer.fromJson<bool>(json['synced']),
      nom: serializer.fromJson<String>(json['nom']),
      telephone: serializer.fromJson<String?>(json['telephone']),
      adresse: serializer.fromJson<String?>(json['adresse']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'deleted': serializer.toJson<bool>(deleted),
      'synced': serializer.toJson<bool>(synced),
      'nom': serializer.toJson<String>(nom),
      'telephone': serializer.toJson<String?>(telephone),
      'adresse': serializer.toJson<String?>(adresse),
    };
  }

  Fournisseur copyWith({
    String? id,
    DateTime? createdAt,
    DateTime? updatedAt,
    bool? deleted,
    bool? synced,
    String? nom,
    Value<String?> telephone = const Value.absent(),
    Value<String?> adresse = const Value.absent(),
  }) => Fournisseur(
    id: id ?? this.id,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    deleted: deleted ?? this.deleted,
    synced: synced ?? this.synced,
    nom: nom ?? this.nom,
    telephone: telephone.present ? telephone.value : this.telephone,
    adresse: adresse.present ? adresse.value : this.adresse,
  );
  Fournisseur copyWithCompanion(FournisseursCompanion data) {
    return Fournisseur(
      id: data.id.present ? data.id.value : this.id,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deleted: data.deleted.present ? data.deleted.value : this.deleted,
      synced: data.synced.present ? data.synced.value : this.synced,
      nom: data.nom.present ? data.nom.value : this.nom,
      telephone: data.telephone.present ? data.telephone.value : this.telephone,
      adresse: data.adresse.present ? data.adresse.value : this.adresse,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Fournisseur(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deleted: $deleted, ')
          ..write('synced: $synced, ')
          ..write('nom: $nom, ')
          ..write('telephone: $telephone, ')
          ..write('adresse: $adresse')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    createdAt,
    updatedAt,
    deleted,
    synced,
    nom,
    telephone,
    adresse,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Fournisseur &&
          other.id == this.id &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.deleted == this.deleted &&
          other.synced == this.synced &&
          other.nom == this.nom &&
          other.telephone == this.telephone &&
          other.adresse == this.adresse);
}

class FournisseursCompanion extends UpdateCompanion<Fournisseur> {
  final Value<String> id;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<bool> deleted;
  final Value<bool> synced;
  final Value<String> nom;
  final Value<String?> telephone;
  final Value<String?> adresse;
  final Value<int> rowid;
  const FournisseursCompanion({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deleted = const Value.absent(),
    this.synced = const Value.absent(),
    this.nom = const Value.absent(),
    this.telephone = const Value.absent(),
    this.adresse = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  FournisseursCompanion.insert({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deleted = const Value.absent(),
    this.synced = const Value.absent(),
    required String nom,
    this.telephone = const Value.absent(),
    this.adresse = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : nom = Value(nom);
  static Insertable<Fournisseur> custom({
    Expression<String>? id,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<bool>? deleted,
    Expression<bool>? synced,
    Expression<String>? nom,
    Expression<String>? telephone,
    Expression<String>? adresse,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deleted != null) 'deleted': deleted,
      if (synced != null) 'synced': synced,
      if (nom != null) 'nom': nom,
      if (telephone != null) 'telephone': telephone,
      if (adresse != null) 'adresse': adresse,
      if (rowid != null) 'rowid': rowid,
    });
  }

  FournisseursCompanion copyWith({
    Value<String>? id,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<bool>? deleted,
    Value<bool>? synced,
    Value<String>? nom,
    Value<String?>? telephone,
    Value<String?>? adresse,
    Value<int>? rowid,
  }) {
    return FournisseursCompanion(
      id: id ?? this.id,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deleted: deleted ?? this.deleted,
      synced: synced ?? this.synced,
      nom: nom ?? this.nom,
      telephone: telephone ?? this.telephone,
      adresse: adresse ?? this.adresse,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (deleted.present) {
      map['deleted'] = Variable<bool>(deleted.value);
    }
    if (synced.present) {
      map['synced'] = Variable<bool>(synced.value);
    }
    if (nom.present) {
      map['nom'] = Variable<String>(nom.value);
    }
    if (telephone.present) {
      map['telephone'] = Variable<String>(telephone.value);
    }
    if (adresse.present) {
      map['adresse'] = Variable<String>(adresse.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('FournisseursCompanion(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deleted: $deleted, ')
          ..write('synced: $synced, ')
          ..write('nom: $nom, ')
          ..write('telephone: $telephone, ')
          ..write('adresse: $adresse, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ClientsTable extends Clients with TableInfo<$ClientsTable, Client> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ClientsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    clientDefault: nouvelId,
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
    clientDefault: DateTime.now,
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
    clientDefault: DateTime.now,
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
  static const VerificationMeta _syncedMeta = const VerificationMeta('synced');
  @override
  late final GeneratedColumn<bool> synced = GeneratedColumn<bool>(
    'synced',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("synced" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _nomMeta = const VerificationMeta('nom');
  @override
  late final GeneratedColumn<String> nom = GeneratedColumn<String>(
    'nom',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 150,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _telephoneMeta = const VerificationMeta(
    'telephone',
  );
  @override
  late final GeneratedColumn<String> telephone = GeneratedColumn<String>(
    'telephone',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<TypeClient, String> type =
      GeneratedColumn<String>(
        'type',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: const Constant('particulier'),
      ).withConverter<TypeClient>($ClientsTable.$convertertype);
  @override
  List<GeneratedColumn> get $columns => [
    id,
    createdAt,
    updatedAt,
    deleted,
    synced,
    nom,
    telephone,
    type,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'clients';
  @override
  VerificationContext validateIntegrity(
    Insertable<Client> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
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
    if (data.containsKey('deleted')) {
      context.handle(
        _deletedMeta,
        deleted.isAcceptableOrUnknown(data['deleted']!, _deletedMeta),
      );
    }
    if (data.containsKey('synced')) {
      context.handle(
        _syncedMeta,
        synced.isAcceptableOrUnknown(data['synced']!, _syncedMeta),
      );
    }
    if (data.containsKey('nom')) {
      context.handle(
        _nomMeta,
        nom.isAcceptableOrUnknown(data['nom']!, _nomMeta),
      );
    } else if (isInserting) {
      context.missing(_nomMeta);
    }
    if (data.containsKey('telephone')) {
      context.handle(
        _telephoneMeta,
        telephone.isAcceptableOrUnknown(data['telephone']!, _telephoneMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Client map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Client(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      deleted: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}deleted'],
      )!,
      synced: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}synced'],
      )!,
      nom: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}nom'],
      )!,
      telephone: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}telephone'],
      ),
      type: $ClientsTable.$convertertype.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}type'],
        )!,
      ),
    );
  }

  @override
  $ClientsTable createAlias(String alias) {
    return $ClientsTable(attachedDatabase, alias);
  }

  static TypeConverter<TypeClient, String> $convertertype =
      const CodeEnumConverter(TypeClient.values);
}

class Client extends DataClass implements Insertable<Client> {
  final String id;
  final DateTime createdAt;
  final DateTime updatedAt;
  final bool deleted;
  final bool synced;
  final String nom;
  final String? telephone;
  final TypeClient type;
  const Client({
    required this.id,
    required this.createdAt,
    required this.updatedAt,
    required this.deleted,
    required this.synced,
    required this.nom,
    this.telephone,
    required this.type,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    map['deleted'] = Variable<bool>(deleted);
    map['synced'] = Variable<bool>(synced);
    map['nom'] = Variable<String>(nom);
    if (!nullToAbsent || telephone != null) {
      map['telephone'] = Variable<String>(telephone);
    }
    {
      map['type'] = Variable<String>($ClientsTable.$convertertype.toSql(type));
    }
    return map;
  }

  ClientsCompanion toCompanion(bool nullToAbsent) {
    return ClientsCompanion(
      id: Value(id),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      deleted: Value(deleted),
      synced: Value(synced),
      nom: Value(nom),
      telephone: telephone == null && nullToAbsent
          ? const Value.absent()
          : Value(telephone),
      type: Value(type),
    );
  }

  factory Client.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Client(
      id: serializer.fromJson<String>(json['id']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      deleted: serializer.fromJson<bool>(json['deleted']),
      synced: serializer.fromJson<bool>(json['synced']),
      nom: serializer.fromJson<String>(json['nom']),
      telephone: serializer.fromJson<String?>(json['telephone']),
      type: serializer.fromJson<TypeClient>(json['type']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'deleted': serializer.toJson<bool>(deleted),
      'synced': serializer.toJson<bool>(synced),
      'nom': serializer.toJson<String>(nom),
      'telephone': serializer.toJson<String?>(telephone),
      'type': serializer.toJson<TypeClient>(type),
    };
  }

  Client copyWith({
    String? id,
    DateTime? createdAt,
    DateTime? updatedAt,
    bool? deleted,
    bool? synced,
    String? nom,
    Value<String?> telephone = const Value.absent(),
    TypeClient? type,
  }) => Client(
    id: id ?? this.id,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    deleted: deleted ?? this.deleted,
    synced: synced ?? this.synced,
    nom: nom ?? this.nom,
    telephone: telephone.present ? telephone.value : this.telephone,
    type: type ?? this.type,
  );
  Client copyWithCompanion(ClientsCompanion data) {
    return Client(
      id: data.id.present ? data.id.value : this.id,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deleted: data.deleted.present ? data.deleted.value : this.deleted,
      synced: data.synced.present ? data.synced.value : this.synced,
      nom: data.nom.present ? data.nom.value : this.nom,
      telephone: data.telephone.present ? data.telephone.value : this.telephone,
      type: data.type.present ? data.type.value : this.type,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Client(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deleted: $deleted, ')
          ..write('synced: $synced, ')
          ..write('nom: $nom, ')
          ..write('telephone: $telephone, ')
          ..write('type: $type')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    createdAt,
    updatedAt,
    deleted,
    synced,
    nom,
    telephone,
    type,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Client &&
          other.id == this.id &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.deleted == this.deleted &&
          other.synced == this.synced &&
          other.nom == this.nom &&
          other.telephone == this.telephone &&
          other.type == this.type);
}

class ClientsCompanion extends UpdateCompanion<Client> {
  final Value<String> id;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<bool> deleted;
  final Value<bool> synced;
  final Value<String> nom;
  final Value<String?> telephone;
  final Value<TypeClient> type;
  final Value<int> rowid;
  const ClientsCompanion({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deleted = const Value.absent(),
    this.synced = const Value.absent(),
    this.nom = const Value.absent(),
    this.telephone = const Value.absent(),
    this.type = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ClientsCompanion.insert({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deleted = const Value.absent(),
    this.synced = const Value.absent(),
    required String nom,
    this.telephone = const Value.absent(),
    this.type = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : nom = Value(nom);
  static Insertable<Client> custom({
    Expression<String>? id,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<bool>? deleted,
    Expression<bool>? synced,
    Expression<String>? nom,
    Expression<String>? telephone,
    Expression<String>? type,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deleted != null) 'deleted': deleted,
      if (synced != null) 'synced': synced,
      if (nom != null) 'nom': nom,
      if (telephone != null) 'telephone': telephone,
      if (type != null) 'type': type,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ClientsCompanion copyWith({
    Value<String>? id,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<bool>? deleted,
    Value<bool>? synced,
    Value<String>? nom,
    Value<String?>? telephone,
    Value<TypeClient>? type,
    Value<int>? rowid,
  }) {
    return ClientsCompanion(
      id: id ?? this.id,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deleted: deleted ?? this.deleted,
      synced: synced ?? this.synced,
      nom: nom ?? this.nom,
      telephone: telephone ?? this.telephone,
      type: type ?? this.type,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (deleted.present) {
      map['deleted'] = Variable<bool>(deleted.value);
    }
    if (synced.present) {
      map['synced'] = Variable<bool>(synced.value);
    }
    if (nom.present) {
      map['nom'] = Variable<String>(nom.value);
    }
    if (telephone.present) {
      map['telephone'] = Variable<String>(telephone.value);
    }
    if (type.present) {
      map['type'] = Variable<String>(
        $ClientsTable.$convertertype.toSql(type.value),
      );
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ClientsCompanion(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deleted: $deleted, ')
          ..write('synced: $synced, ')
          ..write('nom: $nom, ')
          ..write('telephone: $telephone, ')
          ..write('type: $type, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $LotsTable extends Lots with TableInfo<$LotsTable, Lot> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LotsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    clientDefault: nouvelId,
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
    clientDefault: DateTime.now,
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
    clientDefault: DateTime.now,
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
  static const VerificationMeta _syncedMeta = const VerificationMeta('synced');
  @override
  late final GeneratedColumn<bool> synced = GeneratedColumn<bool>(
    'synced',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("synced" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _produitIdMeta = const VerificationMeta(
    'produitId',
  );
  @override
  late final GeneratedColumn<String> produitId = GeneratedColumn<String>(
    'produit_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES produits (id)',
    ),
  );
  static const VerificationMeta _numeroLotMeta = const VerificationMeta(
    'numeroLot',
  );
  @override
  late final GeneratedColumn<String> numeroLot = GeneratedColumn<String>(
    'numero_lot',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _dateExpirationMeta = const VerificationMeta(
    'dateExpiration',
  );
  @override
  late final GeneratedColumn<DateTime> dateExpiration =
      GeneratedColumn<DateTime>(
        'date_expiration',
        aliasedName,
        false,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _quantiteInitialeUnitesMeta =
      const VerificationMeta('quantiteInitialeUnites');
  @override
  late final GeneratedColumn<int> quantiteInitialeUnites = GeneratedColumn<int>(
    'quantite_initiale_unites',
    aliasedName,
    false,
    check: () => ComparableExpr(quantiteInitialeUnites).isBiggerOrEqualValue(0),
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _quantiteRestanteUnitesMeta =
      const VerificationMeta('quantiteRestanteUnites');
  @override
  late final GeneratedColumn<int> quantiteRestanteUnites = GeneratedColumn<int>(
    'quantite_restante_unites',
    aliasedName,
    false,
    check: () => ComparableExpr(quantiteRestanteUnites).isBiggerOrEqualValue(0),
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _prixAchatUnitaireMeta = const VerificationMeta(
    'prixAchatUnitaire',
  );
  @override
  late final GeneratedColumn<int> prixAchatUnitaire = GeneratedColumn<int>(
    'prix_achat_unitaire',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  @override
  late final GeneratedColumnWithTypeConverter<Devise, String> devise =
      GeneratedColumn<String>(
        'devise',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<Devise>($LotsTable.$converterdevise);
  static const VerificationMeta _motifRetraitMeta = const VerificationMeta(
    'motifRetrait',
  );
  @override
  late final GeneratedColumn<String> motifRetrait = GeneratedColumn<String>(
    'motif_retrait',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _retireLeMeta = const VerificationMeta(
    'retireLe',
  );
  @override
  late final GeneratedColumn<DateTime> retireLe = GeneratedColumn<DateTime>(
    'retire_le',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    createdAt,
    updatedAt,
    deleted,
    synced,
    produitId,
    numeroLot,
    dateExpiration,
    quantiteInitialeUnites,
    quantiteRestanteUnites,
    prixAchatUnitaire,
    devise,
    motifRetrait,
    retireLe,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'lots';
  @override
  VerificationContext validateIntegrity(
    Insertable<Lot> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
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
    if (data.containsKey('deleted')) {
      context.handle(
        _deletedMeta,
        deleted.isAcceptableOrUnknown(data['deleted']!, _deletedMeta),
      );
    }
    if (data.containsKey('synced')) {
      context.handle(
        _syncedMeta,
        synced.isAcceptableOrUnknown(data['synced']!, _syncedMeta),
      );
    }
    if (data.containsKey('produit_id')) {
      context.handle(
        _produitIdMeta,
        produitId.isAcceptableOrUnknown(data['produit_id']!, _produitIdMeta),
      );
    } else if (isInserting) {
      context.missing(_produitIdMeta);
    }
    if (data.containsKey('numero_lot')) {
      context.handle(
        _numeroLotMeta,
        numeroLot.isAcceptableOrUnknown(data['numero_lot']!, _numeroLotMeta),
      );
    }
    if (data.containsKey('date_expiration')) {
      context.handle(
        _dateExpirationMeta,
        dateExpiration.isAcceptableOrUnknown(
          data['date_expiration']!,
          _dateExpirationMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_dateExpirationMeta);
    }
    if (data.containsKey('quantite_initiale_unites')) {
      context.handle(
        _quantiteInitialeUnitesMeta,
        quantiteInitialeUnites.isAcceptableOrUnknown(
          data['quantite_initiale_unites']!,
          _quantiteInitialeUnitesMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_quantiteInitialeUnitesMeta);
    }
    if (data.containsKey('quantite_restante_unites')) {
      context.handle(
        _quantiteRestanteUnitesMeta,
        quantiteRestanteUnites.isAcceptableOrUnknown(
          data['quantite_restante_unites']!,
          _quantiteRestanteUnitesMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_quantiteRestanteUnitesMeta);
    }
    if (data.containsKey('prix_achat_unitaire')) {
      context.handle(
        _prixAchatUnitaireMeta,
        prixAchatUnitaire.isAcceptableOrUnknown(
          data['prix_achat_unitaire']!,
          _prixAchatUnitaireMeta,
        ),
      );
    }
    if (data.containsKey('motif_retrait')) {
      context.handle(
        _motifRetraitMeta,
        motifRetrait.isAcceptableOrUnknown(
          data['motif_retrait']!,
          _motifRetraitMeta,
        ),
      );
    }
    if (data.containsKey('retire_le')) {
      context.handle(
        _retireLeMeta,
        retireLe.isAcceptableOrUnknown(data['retire_le']!, _retireLeMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Lot map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Lot(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      deleted: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}deleted'],
      )!,
      synced: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}synced'],
      )!,
      produitId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}produit_id'],
      )!,
      numeroLot: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}numero_lot'],
      ),
      dateExpiration: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}date_expiration'],
      )!,
      quantiteInitialeUnites: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}quantite_initiale_unites'],
      )!,
      quantiteRestanteUnites: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}quantite_restante_unites'],
      )!,
      prixAchatUnitaire: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}prix_achat_unitaire'],
      )!,
      devise: $LotsTable.$converterdevise.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}devise'],
        )!,
      ),
      motifRetrait: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}motif_retrait'],
      ),
      retireLe: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}retire_le'],
      ),
    );
  }

  @override
  $LotsTable createAlias(String alias) {
    return $LotsTable(attachedDatabase, alias);
  }

  static TypeConverter<Devise, String> $converterdevise =
      const CodeEnumConverter(Devise.values);
}

class Lot extends DataClass implements Insertable<Lot> {
  final String id;
  final DateTime createdAt;
  final DateTime updatedAt;
  final bool deleted;
  final bool synced;
  final String produitId;
  final String? numeroLot;
  final DateTime dateExpiration;
  final int quantiteInitialeUnites;
  final int quantiteRestanteUnites;

  /// Prix d'achat d'une unité de base, en centimes de [devise].
  final int prixAchatUnitaire;
  final Devise devise;

  /// Lot retiré de la vente (rappel, contrefaçon…) : motif obligatoire,
  /// quantité restante mise à 0. Null = lot normal. (v3)
  final String? motifRetrait;
  final DateTime? retireLe;
  const Lot({
    required this.id,
    required this.createdAt,
    required this.updatedAt,
    required this.deleted,
    required this.synced,
    required this.produitId,
    this.numeroLot,
    required this.dateExpiration,
    required this.quantiteInitialeUnites,
    required this.quantiteRestanteUnites,
    required this.prixAchatUnitaire,
    required this.devise,
    this.motifRetrait,
    this.retireLe,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    map['deleted'] = Variable<bool>(deleted);
    map['synced'] = Variable<bool>(synced);
    map['produit_id'] = Variable<String>(produitId);
    if (!nullToAbsent || numeroLot != null) {
      map['numero_lot'] = Variable<String>(numeroLot);
    }
    map['date_expiration'] = Variable<DateTime>(dateExpiration);
    map['quantite_initiale_unites'] = Variable<int>(quantiteInitialeUnites);
    map['quantite_restante_unites'] = Variable<int>(quantiteRestanteUnites);
    map['prix_achat_unitaire'] = Variable<int>(prixAchatUnitaire);
    {
      map['devise'] = Variable<String>(
        $LotsTable.$converterdevise.toSql(devise),
      );
    }
    if (!nullToAbsent || motifRetrait != null) {
      map['motif_retrait'] = Variable<String>(motifRetrait);
    }
    if (!nullToAbsent || retireLe != null) {
      map['retire_le'] = Variable<DateTime>(retireLe);
    }
    return map;
  }

  LotsCompanion toCompanion(bool nullToAbsent) {
    return LotsCompanion(
      id: Value(id),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      deleted: Value(deleted),
      synced: Value(synced),
      produitId: Value(produitId),
      numeroLot: numeroLot == null && nullToAbsent
          ? const Value.absent()
          : Value(numeroLot),
      dateExpiration: Value(dateExpiration),
      quantiteInitialeUnites: Value(quantiteInitialeUnites),
      quantiteRestanteUnites: Value(quantiteRestanteUnites),
      prixAchatUnitaire: Value(prixAchatUnitaire),
      devise: Value(devise),
      motifRetrait: motifRetrait == null && nullToAbsent
          ? const Value.absent()
          : Value(motifRetrait),
      retireLe: retireLe == null && nullToAbsent
          ? const Value.absent()
          : Value(retireLe),
    );
  }

  factory Lot.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Lot(
      id: serializer.fromJson<String>(json['id']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      deleted: serializer.fromJson<bool>(json['deleted']),
      synced: serializer.fromJson<bool>(json['synced']),
      produitId: serializer.fromJson<String>(json['produitId']),
      numeroLot: serializer.fromJson<String?>(json['numeroLot']),
      dateExpiration: serializer.fromJson<DateTime>(json['dateExpiration']),
      quantiteInitialeUnites: serializer.fromJson<int>(
        json['quantiteInitialeUnites'],
      ),
      quantiteRestanteUnites: serializer.fromJson<int>(
        json['quantiteRestanteUnites'],
      ),
      prixAchatUnitaire: serializer.fromJson<int>(json['prixAchatUnitaire']),
      devise: serializer.fromJson<Devise>(json['devise']),
      motifRetrait: serializer.fromJson<String?>(json['motifRetrait']),
      retireLe: serializer.fromJson<DateTime?>(json['retireLe']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'deleted': serializer.toJson<bool>(deleted),
      'synced': serializer.toJson<bool>(synced),
      'produitId': serializer.toJson<String>(produitId),
      'numeroLot': serializer.toJson<String?>(numeroLot),
      'dateExpiration': serializer.toJson<DateTime>(dateExpiration),
      'quantiteInitialeUnites': serializer.toJson<int>(quantiteInitialeUnites),
      'quantiteRestanteUnites': serializer.toJson<int>(quantiteRestanteUnites),
      'prixAchatUnitaire': serializer.toJson<int>(prixAchatUnitaire),
      'devise': serializer.toJson<Devise>(devise),
      'motifRetrait': serializer.toJson<String?>(motifRetrait),
      'retireLe': serializer.toJson<DateTime?>(retireLe),
    };
  }

  Lot copyWith({
    String? id,
    DateTime? createdAt,
    DateTime? updatedAt,
    bool? deleted,
    bool? synced,
    String? produitId,
    Value<String?> numeroLot = const Value.absent(),
    DateTime? dateExpiration,
    int? quantiteInitialeUnites,
    int? quantiteRestanteUnites,
    int? prixAchatUnitaire,
    Devise? devise,
    Value<String?> motifRetrait = const Value.absent(),
    Value<DateTime?> retireLe = const Value.absent(),
  }) => Lot(
    id: id ?? this.id,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    deleted: deleted ?? this.deleted,
    synced: synced ?? this.synced,
    produitId: produitId ?? this.produitId,
    numeroLot: numeroLot.present ? numeroLot.value : this.numeroLot,
    dateExpiration: dateExpiration ?? this.dateExpiration,
    quantiteInitialeUnites:
        quantiteInitialeUnites ?? this.quantiteInitialeUnites,
    quantiteRestanteUnites:
        quantiteRestanteUnites ?? this.quantiteRestanteUnites,
    prixAchatUnitaire: prixAchatUnitaire ?? this.prixAchatUnitaire,
    devise: devise ?? this.devise,
    motifRetrait: motifRetrait.present ? motifRetrait.value : this.motifRetrait,
    retireLe: retireLe.present ? retireLe.value : this.retireLe,
  );
  Lot copyWithCompanion(LotsCompanion data) {
    return Lot(
      id: data.id.present ? data.id.value : this.id,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deleted: data.deleted.present ? data.deleted.value : this.deleted,
      synced: data.synced.present ? data.synced.value : this.synced,
      produitId: data.produitId.present ? data.produitId.value : this.produitId,
      numeroLot: data.numeroLot.present ? data.numeroLot.value : this.numeroLot,
      dateExpiration: data.dateExpiration.present
          ? data.dateExpiration.value
          : this.dateExpiration,
      quantiteInitialeUnites: data.quantiteInitialeUnites.present
          ? data.quantiteInitialeUnites.value
          : this.quantiteInitialeUnites,
      quantiteRestanteUnites: data.quantiteRestanteUnites.present
          ? data.quantiteRestanteUnites.value
          : this.quantiteRestanteUnites,
      prixAchatUnitaire: data.prixAchatUnitaire.present
          ? data.prixAchatUnitaire.value
          : this.prixAchatUnitaire,
      devise: data.devise.present ? data.devise.value : this.devise,
      motifRetrait: data.motifRetrait.present
          ? data.motifRetrait.value
          : this.motifRetrait,
      retireLe: data.retireLe.present ? data.retireLe.value : this.retireLe,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Lot(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deleted: $deleted, ')
          ..write('synced: $synced, ')
          ..write('produitId: $produitId, ')
          ..write('numeroLot: $numeroLot, ')
          ..write('dateExpiration: $dateExpiration, ')
          ..write('quantiteInitialeUnites: $quantiteInitialeUnites, ')
          ..write('quantiteRestanteUnites: $quantiteRestanteUnites, ')
          ..write('prixAchatUnitaire: $prixAchatUnitaire, ')
          ..write('devise: $devise, ')
          ..write('motifRetrait: $motifRetrait, ')
          ..write('retireLe: $retireLe')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    createdAt,
    updatedAt,
    deleted,
    synced,
    produitId,
    numeroLot,
    dateExpiration,
    quantiteInitialeUnites,
    quantiteRestanteUnites,
    prixAchatUnitaire,
    devise,
    motifRetrait,
    retireLe,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Lot &&
          other.id == this.id &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.deleted == this.deleted &&
          other.synced == this.synced &&
          other.produitId == this.produitId &&
          other.numeroLot == this.numeroLot &&
          other.dateExpiration == this.dateExpiration &&
          other.quantiteInitialeUnites == this.quantiteInitialeUnites &&
          other.quantiteRestanteUnites == this.quantiteRestanteUnites &&
          other.prixAchatUnitaire == this.prixAchatUnitaire &&
          other.devise == this.devise &&
          other.motifRetrait == this.motifRetrait &&
          other.retireLe == this.retireLe);
}

class LotsCompanion extends UpdateCompanion<Lot> {
  final Value<String> id;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<bool> deleted;
  final Value<bool> synced;
  final Value<String> produitId;
  final Value<String?> numeroLot;
  final Value<DateTime> dateExpiration;
  final Value<int> quantiteInitialeUnites;
  final Value<int> quantiteRestanteUnites;
  final Value<int> prixAchatUnitaire;
  final Value<Devise> devise;
  final Value<String?> motifRetrait;
  final Value<DateTime?> retireLe;
  final Value<int> rowid;
  const LotsCompanion({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deleted = const Value.absent(),
    this.synced = const Value.absent(),
    this.produitId = const Value.absent(),
    this.numeroLot = const Value.absent(),
    this.dateExpiration = const Value.absent(),
    this.quantiteInitialeUnites = const Value.absent(),
    this.quantiteRestanteUnites = const Value.absent(),
    this.prixAchatUnitaire = const Value.absent(),
    this.devise = const Value.absent(),
    this.motifRetrait = const Value.absent(),
    this.retireLe = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  LotsCompanion.insert({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deleted = const Value.absent(),
    this.synced = const Value.absent(),
    required String produitId,
    this.numeroLot = const Value.absent(),
    required DateTime dateExpiration,
    required int quantiteInitialeUnites,
    required int quantiteRestanteUnites,
    this.prixAchatUnitaire = const Value.absent(),
    required Devise devise,
    this.motifRetrait = const Value.absent(),
    this.retireLe = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : produitId = Value(produitId),
       dateExpiration = Value(dateExpiration),
       quantiteInitialeUnites = Value(quantiteInitialeUnites),
       quantiteRestanteUnites = Value(quantiteRestanteUnites),
       devise = Value(devise);
  static Insertable<Lot> custom({
    Expression<String>? id,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<bool>? deleted,
    Expression<bool>? synced,
    Expression<String>? produitId,
    Expression<String>? numeroLot,
    Expression<DateTime>? dateExpiration,
    Expression<int>? quantiteInitialeUnites,
    Expression<int>? quantiteRestanteUnites,
    Expression<int>? prixAchatUnitaire,
    Expression<String>? devise,
    Expression<String>? motifRetrait,
    Expression<DateTime>? retireLe,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deleted != null) 'deleted': deleted,
      if (synced != null) 'synced': synced,
      if (produitId != null) 'produit_id': produitId,
      if (numeroLot != null) 'numero_lot': numeroLot,
      if (dateExpiration != null) 'date_expiration': dateExpiration,
      if (quantiteInitialeUnites != null)
        'quantite_initiale_unites': quantiteInitialeUnites,
      if (quantiteRestanteUnites != null)
        'quantite_restante_unites': quantiteRestanteUnites,
      if (prixAchatUnitaire != null) 'prix_achat_unitaire': prixAchatUnitaire,
      if (devise != null) 'devise': devise,
      if (motifRetrait != null) 'motif_retrait': motifRetrait,
      if (retireLe != null) 'retire_le': retireLe,
      if (rowid != null) 'rowid': rowid,
    });
  }

  LotsCompanion copyWith({
    Value<String>? id,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<bool>? deleted,
    Value<bool>? synced,
    Value<String>? produitId,
    Value<String?>? numeroLot,
    Value<DateTime>? dateExpiration,
    Value<int>? quantiteInitialeUnites,
    Value<int>? quantiteRestanteUnites,
    Value<int>? prixAchatUnitaire,
    Value<Devise>? devise,
    Value<String?>? motifRetrait,
    Value<DateTime?>? retireLe,
    Value<int>? rowid,
  }) {
    return LotsCompanion(
      id: id ?? this.id,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deleted: deleted ?? this.deleted,
      synced: synced ?? this.synced,
      produitId: produitId ?? this.produitId,
      numeroLot: numeroLot ?? this.numeroLot,
      dateExpiration: dateExpiration ?? this.dateExpiration,
      quantiteInitialeUnites:
          quantiteInitialeUnites ?? this.quantiteInitialeUnites,
      quantiteRestanteUnites:
          quantiteRestanteUnites ?? this.quantiteRestanteUnites,
      prixAchatUnitaire: prixAchatUnitaire ?? this.prixAchatUnitaire,
      devise: devise ?? this.devise,
      motifRetrait: motifRetrait ?? this.motifRetrait,
      retireLe: retireLe ?? this.retireLe,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (deleted.present) {
      map['deleted'] = Variable<bool>(deleted.value);
    }
    if (synced.present) {
      map['synced'] = Variable<bool>(synced.value);
    }
    if (produitId.present) {
      map['produit_id'] = Variable<String>(produitId.value);
    }
    if (numeroLot.present) {
      map['numero_lot'] = Variable<String>(numeroLot.value);
    }
    if (dateExpiration.present) {
      map['date_expiration'] = Variable<DateTime>(dateExpiration.value);
    }
    if (quantiteInitialeUnites.present) {
      map['quantite_initiale_unites'] = Variable<int>(
        quantiteInitialeUnites.value,
      );
    }
    if (quantiteRestanteUnites.present) {
      map['quantite_restante_unites'] = Variable<int>(
        quantiteRestanteUnites.value,
      );
    }
    if (prixAchatUnitaire.present) {
      map['prix_achat_unitaire'] = Variable<int>(prixAchatUnitaire.value);
    }
    if (devise.present) {
      map['devise'] = Variable<String>(
        $LotsTable.$converterdevise.toSql(devise.value),
      );
    }
    if (motifRetrait.present) {
      map['motif_retrait'] = Variable<String>(motifRetrait.value);
    }
    if (retireLe.present) {
      map['retire_le'] = Variable<DateTime>(retireLe.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LotsCompanion(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deleted: $deleted, ')
          ..write('synced: $synced, ')
          ..write('produitId: $produitId, ')
          ..write('numeroLot: $numeroLot, ')
          ..write('dateExpiration: $dateExpiration, ')
          ..write('quantiteInitialeUnites: $quantiteInitialeUnites, ')
          ..write('quantiteRestanteUnites: $quantiteRestanteUnites, ')
          ..write('prixAchatUnitaire: $prixAchatUnitaire, ')
          ..write('devise: $devise, ')
          ..write('motifRetrait: $motifRetrait, ')
          ..write('retireLe: $retireLe, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $MouvementsLotsTable extends MouvementsLots
    with TableInfo<$MouvementsLotsTable, MouvementLot> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $MouvementsLotsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    clientDefault: nouvelId,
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
    clientDefault: DateTime.now,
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
    clientDefault: DateTime.now,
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
  static const VerificationMeta _syncedMeta = const VerificationMeta('synced');
  @override
  late final GeneratedColumn<bool> synced = GeneratedColumn<bool>(
    'synced',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("synced" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _lotIdMeta = const VerificationMeta('lotId');
  @override
  late final GeneratedColumn<String> lotId = GeneratedColumn<String>(
    'lot_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES lots (id)',
    ),
  );
  static const VerificationMeta _deltaMeta = const VerificationMeta('delta');
  @override
  late final GeneratedColumn<int> delta = GeneratedColumn<int>(
    'delta',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _dateMeta = const VerificationMeta('date');
  @override
  late final GeneratedColumn<DateTime> date = GeneratedColumn<DateTime>(
    'date',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    clientDefault: DateTime.now,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    createdAt,
    updatedAt,
    deleted,
    synced,
    lotId,
    delta,
    date,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'mouvements_lots';
  @override
  VerificationContext validateIntegrity(
    Insertable<MouvementLot> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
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
    if (data.containsKey('deleted')) {
      context.handle(
        _deletedMeta,
        deleted.isAcceptableOrUnknown(data['deleted']!, _deletedMeta),
      );
    }
    if (data.containsKey('synced')) {
      context.handle(
        _syncedMeta,
        synced.isAcceptableOrUnknown(data['synced']!, _syncedMeta),
      );
    }
    if (data.containsKey('lot_id')) {
      context.handle(
        _lotIdMeta,
        lotId.isAcceptableOrUnknown(data['lot_id']!, _lotIdMeta),
      );
    } else if (isInserting) {
      context.missing(_lotIdMeta);
    }
    if (data.containsKey('delta')) {
      context.handle(
        _deltaMeta,
        delta.isAcceptableOrUnknown(data['delta']!, _deltaMeta),
      );
    } else if (isInserting) {
      context.missing(_deltaMeta);
    }
    if (data.containsKey('date')) {
      context.handle(
        _dateMeta,
        date.isAcceptableOrUnknown(data['date']!, _dateMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  MouvementLot map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return MouvementLot(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      deleted: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}deleted'],
      )!,
      synced: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}synced'],
      )!,
      lotId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}lot_id'],
      )!,
      delta: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}delta'],
      )!,
      date: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}date'],
      )!,
    );
  }

  @override
  $MouvementsLotsTable createAlias(String alias) {
    return $MouvementsLotsTable(attachedDatabase, alias);
  }
}

class MouvementLot extends DataClass implements Insertable<MouvementLot> {
  final String id;
  final DateTime createdAt;
  final DateTime updatedAt;
  final bool deleted;
  final bool synced;
  final String lotId;
  final int delta;
  final DateTime date;
  const MouvementLot({
    required this.id,
    required this.createdAt,
    required this.updatedAt,
    required this.deleted,
    required this.synced,
    required this.lotId,
    required this.delta,
    required this.date,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    map['deleted'] = Variable<bool>(deleted);
    map['synced'] = Variable<bool>(synced);
    map['lot_id'] = Variable<String>(lotId);
    map['delta'] = Variable<int>(delta);
    map['date'] = Variable<DateTime>(date);
    return map;
  }

  MouvementsLotsCompanion toCompanion(bool nullToAbsent) {
    return MouvementsLotsCompanion(
      id: Value(id),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      deleted: Value(deleted),
      synced: Value(synced),
      lotId: Value(lotId),
      delta: Value(delta),
      date: Value(date),
    );
  }

  factory MouvementLot.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return MouvementLot(
      id: serializer.fromJson<String>(json['id']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      deleted: serializer.fromJson<bool>(json['deleted']),
      synced: serializer.fromJson<bool>(json['synced']),
      lotId: serializer.fromJson<String>(json['lotId']),
      delta: serializer.fromJson<int>(json['delta']),
      date: serializer.fromJson<DateTime>(json['date']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'deleted': serializer.toJson<bool>(deleted),
      'synced': serializer.toJson<bool>(synced),
      'lotId': serializer.toJson<String>(lotId),
      'delta': serializer.toJson<int>(delta),
      'date': serializer.toJson<DateTime>(date),
    };
  }

  MouvementLot copyWith({
    String? id,
    DateTime? createdAt,
    DateTime? updatedAt,
    bool? deleted,
    bool? synced,
    String? lotId,
    int? delta,
    DateTime? date,
  }) => MouvementLot(
    id: id ?? this.id,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    deleted: deleted ?? this.deleted,
    synced: synced ?? this.synced,
    lotId: lotId ?? this.lotId,
    delta: delta ?? this.delta,
    date: date ?? this.date,
  );
  MouvementLot copyWithCompanion(MouvementsLotsCompanion data) {
    return MouvementLot(
      id: data.id.present ? data.id.value : this.id,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deleted: data.deleted.present ? data.deleted.value : this.deleted,
      synced: data.synced.present ? data.synced.value : this.synced,
      lotId: data.lotId.present ? data.lotId.value : this.lotId,
      delta: data.delta.present ? data.delta.value : this.delta,
      date: data.date.present ? data.date.value : this.date,
    );
  }

  @override
  String toString() {
    return (StringBuffer('MouvementLot(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deleted: $deleted, ')
          ..write('synced: $synced, ')
          ..write('lotId: $lotId, ')
          ..write('delta: $delta, ')
          ..write('date: $date')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    createdAt,
    updatedAt,
    deleted,
    synced,
    lotId,
    delta,
    date,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is MouvementLot &&
          other.id == this.id &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.deleted == this.deleted &&
          other.synced == this.synced &&
          other.lotId == this.lotId &&
          other.delta == this.delta &&
          other.date == this.date);
}

class MouvementsLotsCompanion extends UpdateCompanion<MouvementLot> {
  final Value<String> id;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<bool> deleted;
  final Value<bool> synced;
  final Value<String> lotId;
  final Value<int> delta;
  final Value<DateTime> date;
  final Value<int> rowid;
  const MouvementsLotsCompanion({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deleted = const Value.absent(),
    this.synced = const Value.absent(),
    this.lotId = const Value.absent(),
    this.delta = const Value.absent(),
    this.date = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  MouvementsLotsCompanion.insert({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deleted = const Value.absent(),
    this.synced = const Value.absent(),
    required String lotId,
    required int delta,
    this.date = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : lotId = Value(lotId),
       delta = Value(delta);
  static Insertable<MouvementLot> custom({
    Expression<String>? id,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<bool>? deleted,
    Expression<bool>? synced,
    Expression<String>? lotId,
    Expression<int>? delta,
    Expression<DateTime>? date,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deleted != null) 'deleted': deleted,
      if (synced != null) 'synced': synced,
      if (lotId != null) 'lot_id': lotId,
      if (delta != null) 'delta': delta,
      if (date != null) 'date': date,
      if (rowid != null) 'rowid': rowid,
    });
  }

  MouvementsLotsCompanion copyWith({
    Value<String>? id,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<bool>? deleted,
    Value<bool>? synced,
    Value<String>? lotId,
    Value<int>? delta,
    Value<DateTime>? date,
    Value<int>? rowid,
  }) {
    return MouvementsLotsCompanion(
      id: id ?? this.id,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deleted: deleted ?? this.deleted,
      synced: synced ?? this.synced,
      lotId: lotId ?? this.lotId,
      delta: delta ?? this.delta,
      date: date ?? this.date,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (deleted.present) {
      map['deleted'] = Variable<bool>(deleted.value);
    }
    if (synced.present) {
      map['synced'] = Variable<bool>(synced.value);
    }
    if (lotId.present) {
      map['lot_id'] = Variable<String>(lotId.value);
    }
    if (delta.present) {
      map['delta'] = Variable<int>(delta.value);
    }
    if (date.present) {
      map['date'] = Variable<DateTime>(date.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MouvementsLotsCompanion(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deleted: $deleted, ')
          ..write('synced: $synced, ')
          ..write('lotId: $lotId, ')
          ..write('delta: $delta, ')
          ..write('date: $date, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $UtilisateursTable extends Utilisateurs
    with TableInfo<$UtilisateursTable, Utilisateur> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $UtilisateursTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    clientDefault: nouvelId,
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
    clientDefault: DateTime.now,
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
    clientDefault: DateTime.now,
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
  static const VerificationMeta _syncedMeta = const VerificationMeta('synced');
  @override
  late final GeneratedColumn<bool> synced = GeneratedColumn<bool>(
    'synced',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("synced" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _nomMeta = const VerificationMeta('nom');
  @override
  late final GeneratedColumn<String> nom = GeneratedColumn<String>(
    'nom',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 100,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _codePinHacheMeta = const VerificationMeta(
    'codePinHache',
  );
  @override
  late final GeneratedColumn<String> codePinHache = GeneratedColumn<String>(
    'code_pin_hache',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<RoleUtilisateur, String> role =
      GeneratedColumn<String>(
        'role',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<RoleUtilisateur>($UtilisateursTable.$converterrole);
  static const VerificationMeta _actifMeta = const VerificationMeta('actif');
  @override
  late final GeneratedColumn<bool> actif = GeneratedColumn<bool>(
    'actif',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("actif" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    createdAt,
    updatedAt,
    deleted,
    synced,
    nom,
    codePinHache,
    role,
    actif,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'utilisateurs';
  @override
  VerificationContext validateIntegrity(
    Insertable<Utilisateur> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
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
    if (data.containsKey('deleted')) {
      context.handle(
        _deletedMeta,
        deleted.isAcceptableOrUnknown(data['deleted']!, _deletedMeta),
      );
    }
    if (data.containsKey('synced')) {
      context.handle(
        _syncedMeta,
        synced.isAcceptableOrUnknown(data['synced']!, _syncedMeta),
      );
    }
    if (data.containsKey('nom')) {
      context.handle(
        _nomMeta,
        nom.isAcceptableOrUnknown(data['nom']!, _nomMeta),
      );
    } else if (isInserting) {
      context.missing(_nomMeta);
    }
    if (data.containsKey('code_pin_hache')) {
      context.handle(
        _codePinHacheMeta,
        codePinHache.isAcceptableOrUnknown(
          data['code_pin_hache']!,
          _codePinHacheMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_codePinHacheMeta);
    }
    if (data.containsKey('actif')) {
      context.handle(
        _actifMeta,
        actif.isAcceptableOrUnknown(data['actif']!, _actifMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Utilisateur map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Utilisateur(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      deleted: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}deleted'],
      )!,
      synced: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}synced'],
      )!,
      nom: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}nom'],
      )!,
      codePinHache: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}code_pin_hache'],
      )!,
      role: $UtilisateursTable.$converterrole.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}role'],
        )!,
      ),
      actif: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}actif'],
      )!,
    );
  }

  @override
  $UtilisateursTable createAlias(String alias) {
    return $UtilisateursTable(attachedDatabase, alias);
  }

  static TypeConverter<RoleUtilisateur, String> $converterrole =
      const CodeEnumConverter(RoleUtilisateur.values);
}

class Utilisateur extends DataClass implements Insertable<Utilisateur> {
  final String id;
  final DateTime createdAt;
  final DateTime updatedAt;
  final bool deleted;
  final bool synced;
  final String nom;

  /// Format : pbkdf2_sha256$itérations$sel$hash (voir PinHasher).
  final String codePinHache;
  final RoleUtilisateur role;
  final bool actif;
  const Utilisateur({
    required this.id,
    required this.createdAt,
    required this.updatedAt,
    required this.deleted,
    required this.synced,
    required this.nom,
    required this.codePinHache,
    required this.role,
    required this.actif,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    map['deleted'] = Variable<bool>(deleted);
    map['synced'] = Variable<bool>(synced);
    map['nom'] = Variable<String>(nom);
    map['code_pin_hache'] = Variable<String>(codePinHache);
    {
      map['role'] = Variable<String>(
        $UtilisateursTable.$converterrole.toSql(role),
      );
    }
    map['actif'] = Variable<bool>(actif);
    return map;
  }

  UtilisateursCompanion toCompanion(bool nullToAbsent) {
    return UtilisateursCompanion(
      id: Value(id),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      deleted: Value(deleted),
      synced: Value(synced),
      nom: Value(nom),
      codePinHache: Value(codePinHache),
      role: Value(role),
      actif: Value(actif),
    );
  }

  factory Utilisateur.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Utilisateur(
      id: serializer.fromJson<String>(json['id']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      deleted: serializer.fromJson<bool>(json['deleted']),
      synced: serializer.fromJson<bool>(json['synced']),
      nom: serializer.fromJson<String>(json['nom']),
      codePinHache: serializer.fromJson<String>(json['codePinHache']),
      role: serializer.fromJson<RoleUtilisateur>(json['role']),
      actif: serializer.fromJson<bool>(json['actif']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'deleted': serializer.toJson<bool>(deleted),
      'synced': serializer.toJson<bool>(synced),
      'nom': serializer.toJson<String>(nom),
      'codePinHache': serializer.toJson<String>(codePinHache),
      'role': serializer.toJson<RoleUtilisateur>(role),
      'actif': serializer.toJson<bool>(actif),
    };
  }

  Utilisateur copyWith({
    String? id,
    DateTime? createdAt,
    DateTime? updatedAt,
    bool? deleted,
    bool? synced,
    String? nom,
    String? codePinHache,
    RoleUtilisateur? role,
    bool? actif,
  }) => Utilisateur(
    id: id ?? this.id,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    deleted: deleted ?? this.deleted,
    synced: synced ?? this.synced,
    nom: nom ?? this.nom,
    codePinHache: codePinHache ?? this.codePinHache,
    role: role ?? this.role,
    actif: actif ?? this.actif,
  );
  Utilisateur copyWithCompanion(UtilisateursCompanion data) {
    return Utilisateur(
      id: data.id.present ? data.id.value : this.id,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deleted: data.deleted.present ? data.deleted.value : this.deleted,
      synced: data.synced.present ? data.synced.value : this.synced,
      nom: data.nom.present ? data.nom.value : this.nom,
      codePinHache: data.codePinHache.present
          ? data.codePinHache.value
          : this.codePinHache,
      role: data.role.present ? data.role.value : this.role,
      actif: data.actif.present ? data.actif.value : this.actif,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Utilisateur(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deleted: $deleted, ')
          ..write('synced: $synced, ')
          ..write('nom: $nom, ')
          ..write('codePinHache: $codePinHache, ')
          ..write('role: $role, ')
          ..write('actif: $actif')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    createdAt,
    updatedAt,
    deleted,
    synced,
    nom,
    codePinHache,
    role,
    actif,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Utilisateur &&
          other.id == this.id &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.deleted == this.deleted &&
          other.synced == this.synced &&
          other.nom == this.nom &&
          other.codePinHache == this.codePinHache &&
          other.role == this.role &&
          other.actif == this.actif);
}

class UtilisateursCompanion extends UpdateCompanion<Utilisateur> {
  final Value<String> id;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<bool> deleted;
  final Value<bool> synced;
  final Value<String> nom;
  final Value<String> codePinHache;
  final Value<RoleUtilisateur> role;
  final Value<bool> actif;
  final Value<int> rowid;
  const UtilisateursCompanion({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deleted = const Value.absent(),
    this.synced = const Value.absent(),
    this.nom = const Value.absent(),
    this.codePinHache = const Value.absent(),
    this.role = const Value.absent(),
    this.actif = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  UtilisateursCompanion.insert({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deleted = const Value.absent(),
    this.synced = const Value.absent(),
    required String nom,
    required String codePinHache,
    required RoleUtilisateur role,
    this.actif = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : nom = Value(nom),
       codePinHache = Value(codePinHache),
       role = Value(role);
  static Insertable<Utilisateur> custom({
    Expression<String>? id,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<bool>? deleted,
    Expression<bool>? synced,
    Expression<String>? nom,
    Expression<String>? codePinHache,
    Expression<String>? role,
    Expression<bool>? actif,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deleted != null) 'deleted': deleted,
      if (synced != null) 'synced': synced,
      if (nom != null) 'nom': nom,
      if (codePinHache != null) 'code_pin_hache': codePinHache,
      if (role != null) 'role': role,
      if (actif != null) 'actif': actif,
      if (rowid != null) 'rowid': rowid,
    });
  }

  UtilisateursCompanion copyWith({
    Value<String>? id,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<bool>? deleted,
    Value<bool>? synced,
    Value<String>? nom,
    Value<String>? codePinHache,
    Value<RoleUtilisateur>? role,
    Value<bool>? actif,
    Value<int>? rowid,
  }) {
    return UtilisateursCompanion(
      id: id ?? this.id,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deleted: deleted ?? this.deleted,
      synced: synced ?? this.synced,
      nom: nom ?? this.nom,
      codePinHache: codePinHache ?? this.codePinHache,
      role: role ?? this.role,
      actif: actif ?? this.actif,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (deleted.present) {
      map['deleted'] = Variable<bool>(deleted.value);
    }
    if (synced.present) {
      map['synced'] = Variable<bool>(synced.value);
    }
    if (nom.present) {
      map['nom'] = Variable<String>(nom.value);
    }
    if (codePinHache.present) {
      map['code_pin_hache'] = Variable<String>(codePinHache.value);
    }
    if (role.present) {
      map['role'] = Variable<String>(
        $UtilisateursTable.$converterrole.toSql(role.value),
      );
    }
    if (actif.present) {
      map['actif'] = Variable<bool>(actif.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('UtilisateursCompanion(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deleted: $deleted, ')
          ..write('synced: $synced, ')
          ..write('nom: $nom, ')
          ..write('codePinHache: $codePinHache, ')
          ..write('role: $role, ')
          ..write('actif: $actif, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $AchatsTable extends Achats with TableInfo<$AchatsTable, Achat> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AchatsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    clientDefault: nouvelId,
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
    clientDefault: DateTime.now,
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
    clientDefault: DateTime.now,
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
  static const VerificationMeta _syncedMeta = const VerificationMeta('synced');
  @override
  late final GeneratedColumn<bool> synced = GeneratedColumn<bool>(
    'synced',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("synced" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _fournisseurIdMeta = const VerificationMeta(
    'fournisseurId',
  );
  @override
  late final GeneratedColumn<String> fournisseurId = GeneratedColumn<String>(
    'fournisseur_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES fournisseurs (id)',
    ),
  );
  static const VerificationMeta _dateMeta = const VerificationMeta('date');
  @override
  late final GeneratedColumn<DateTime> date = GeneratedColumn<DateTime>(
    'date',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    clientDefault: DateTime.now,
  );
  static const VerificationMeta _utilisateurIdMeta = const VerificationMeta(
    'utilisateurId',
  );
  @override
  late final GeneratedColumn<String> utilisateurId = GeneratedColumn<String>(
    'utilisateur_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES utilisateurs (id)',
    ),
  );
  static const VerificationMeta _commentaireMeta = const VerificationMeta(
    'commentaire',
  );
  @override
  late final GeneratedColumn<String> commentaire = GeneratedColumn<String>(
    'commentaire',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _totalUsdMeta = const VerificationMeta(
    'totalUsd',
  );
  @override
  late final GeneratedColumn<int> totalUsd = GeneratedColumn<int>(
    'total_usd',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _totalCdfMeta = const VerificationMeta(
    'totalCdf',
  );
  @override
  late final GeneratedColumn<int> totalCdf = GeneratedColumn<int>(
    'total_cdf',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    createdAt,
    updatedAt,
    deleted,
    synced,
    fournisseurId,
    date,
    utilisateurId,
    commentaire,
    totalUsd,
    totalCdf,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'achats';
  @override
  VerificationContext validateIntegrity(
    Insertable<Achat> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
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
    if (data.containsKey('deleted')) {
      context.handle(
        _deletedMeta,
        deleted.isAcceptableOrUnknown(data['deleted']!, _deletedMeta),
      );
    }
    if (data.containsKey('synced')) {
      context.handle(
        _syncedMeta,
        synced.isAcceptableOrUnknown(data['synced']!, _syncedMeta),
      );
    }
    if (data.containsKey('fournisseur_id')) {
      context.handle(
        _fournisseurIdMeta,
        fournisseurId.isAcceptableOrUnknown(
          data['fournisseur_id']!,
          _fournisseurIdMeta,
        ),
      );
    }
    if (data.containsKey('date')) {
      context.handle(
        _dateMeta,
        date.isAcceptableOrUnknown(data['date']!, _dateMeta),
      );
    }
    if (data.containsKey('utilisateur_id')) {
      context.handle(
        _utilisateurIdMeta,
        utilisateurId.isAcceptableOrUnknown(
          data['utilisateur_id']!,
          _utilisateurIdMeta,
        ),
      );
    }
    if (data.containsKey('commentaire')) {
      context.handle(
        _commentaireMeta,
        commentaire.isAcceptableOrUnknown(
          data['commentaire']!,
          _commentaireMeta,
        ),
      );
    }
    if (data.containsKey('total_usd')) {
      context.handle(
        _totalUsdMeta,
        totalUsd.isAcceptableOrUnknown(data['total_usd']!, _totalUsdMeta),
      );
    }
    if (data.containsKey('total_cdf')) {
      context.handle(
        _totalCdfMeta,
        totalCdf.isAcceptableOrUnknown(data['total_cdf']!, _totalCdfMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Achat map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Achat(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      deleted: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}deleted'],
      )!,
      synced: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}synced'],
      )!,
      fournisseurId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}fournisseur_id'],
      ),
      date: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}date'],
      )!,
      utilisateurId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}utilisateur_id'],
      ),
      commentaire: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}commentaire'],
      ),
      totalUsd: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}total_usd'],
      )!,
      totalCdf: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}total_cdf'],
      )!,
    );
  }

  @override
  $AchatsTable createAlias(String alias) {
    return $AchatsTable(attachedDatabase, alias);
  }
}

class Achat extends DataClass implements Insertable<Achat> {
  final String id;
  final DateTime createdAt;
  final DateTime updatedAt;
  final bool deleted;
  final bool synced;
  final String? fournisseurId;
  final DateTime date;
  final String? utilisateurId;
  final String? commentaire;

  /// Totaux par devise, en centimes : une facture peut mélanger USD et CDF
  /// (v3 : remplacent `total` + `devise`).
  final int totalUsd;
  final int totalCdf;
  const Achat({
    required this.id,
    required this.createdAt,
    required this.updatedAt,
    required this.deleted,
    required this.synced,
    this.fournisseurId,
    required this.date,
    this.utilisateurId,
    this.commentaire,
    required this.totalUsd,
    required this.totalCdf,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    map['deleted'] = Variable<bool>(deleted);
    map['synced'] = Variable<bool>(synced);
    if (!nullToAbsent || fournisseurId != null) {
      map['fournisseur_id'] = Variable<String>(fournisseurId);
    }
    map['date'] = Variable<DateTime>(date);
    if (!nullToAbsent || utilisateurId != null) {
      map['utilisateur_id'] = Variable<String>(utilisateurId);
    }
    if (!nullToAbsent || commentaire != null) {
      map['commentaire'] = Variable<String>(commentaire);
    }
    map['total_usd'] = Variable<int>(totalUsd);
    map['total_cdf'] = Variable<int>(totalCdf);
    return map;
  }

  AchatsCompanion toCompanion(bool nullToAbsent) {
    return AchatsCompanion(
      id: Value(id),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      deleted: Value(deleted),
      synced: Value(synced),
      fournisseurId: fournisseurId == null && nullToAbsent
          ? const Value.absent()
          : Value(fournisseurId),
      date: Value(date),
      utilisateurId: utilisateurId == null && nullToAbsent
          ? const Value.absent()
          : Value(utilisateurId),
      commentaire: commentaire == null && nullToAbsent
          ? const Value.absent()
          : Value(commentaire),
      totalUsd: Value(totalUsd),
      totalCdf: Value(totalCdf),
    );
  }

  factory Achat.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Achat(
      id: serializer.fromJson<String>(json['id']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      deleted: serializer.fromJson<bool>(json['deleted']),
      synced: serializer.fromJson<bool>(json['synced']),
      fournisseurId: serializer.fromJson<String?>(json['fournisseurId']),
      date: serializer.fromJson<DateTime>(json['date']),
      utilisateurId: serializer.fromJson<String?>(json['utilisateurId']),
      commentaire: serializer.fromJson<String?>(json['commentaire']),
      totalUsd: serializer.fromJson<int>(json['totalUsd']),
      totalCdf: serializer.fromJson<int>(json['totalCdf']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'deleted': serializer.toJson<bool>(deleted),
      'synced': serializer.toJson<bool>(synced),
      'fournisseurId': serializer.toJson<String?>(fournisseurId),
      'date': serializer.toJson<DateTime>(date),
      'utilisateurId': serializer.toJson<String?>(utilisateurId),
      'commentaire': serializer.toJson<String?>(commentaire),
      'totalUsd': serializer.toJson<int>(totalUsd),
      'totalCdf': serializer.toJson<int>(totalCdf),
    };
  }

  Achat copyWith({
    String? id,
    DateTime? createdAt,
    DateTime? updatedAt,
    bool? deleted,
    bool? synced,
    Value<String?> fournisseurId = const Value.absent(),
    DateTime? date,
    Value<String?> utilisateurId = const Value.absent(),
    Value<String?> commentaire = const Value.absent(),
    int? totalUsd,
    int? totalCdf,
  }) => Achat(
    id: id ?? this.id,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    deleted: deleted ?? this.deleted,
    synced: synced ?? this.synced,
    fournisseurId: fournisseurId.present
        ? fournisseurId.value
        : this.fournisseurId,
    date: date ?? this.date,
    utilisateurId: utilisateurId.present
        ? utilisateurId.value
        : this.utilisateurId,
    commentaire: commentaire.present ? commentaire.value : this.commentaire,
    totalUsd: totalUsd ?? this.totalUsd,
    totalCdf: totalCdf ?? this.totalCdf,
  );
  Achat copyWithCompanion(AchatsCompanion data) {
    return Achat(
      id: data.id.present ? data.id.value : this.id,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deleted: data.deleted.present ? data.deleted.value : this.deleted,
      synced: data.synced.present ? data.synced.value : this.synced,
      fournisseurId: data.fournisseurId.present
          ? data.fournisseurId.value
          : this.fournisseurId,
      date: data.date.present ? data.date.value : this.date,
      utilisateurId: data.utilisateurId.present
          ? data.utilisateurId.value
          : this.utilisateurId,
      commentaire: data.commentaire.present
          ? data.commentaire.value
          : this.commentaire,
      totalUsd: data.totalUsd.present ? data.totalUsd.value : this.totalUsd,
      totalCdf: data.totalCdf.present ? data.totalCdf.value : this.totalCdf,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Achat(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deleted: $deleted, ')
          ..write('synced: $synced, ')
          ..write('fournisseurId: $fournisseurId, ')
          ..write('date: $date, ')
          ..write('utilisateurId: $utilisateurId, ')
          ..write('commentaire: $commentaire, ')
          ..write('totalUsd: $totalUsd, ')
          ..write('totalCdf: $totalCdf')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    createdAt,
    updatedAt,
    deleted,
    synced,
    fournisseurId,
    date,
    utilisateurId,
    commentaire,
    totalUsd,
    totalCdf,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Achat &&
          other.id == this.id &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.deleted == this.deleted &&
          other.synced == this.synced &&
          other.fournisseurId == this.fournisseurId &&
          other.date == this.date &&
          other.utilisateurId == this.utilisateurId &&
          other.commentaire == this.commentaire &&
          other.totalUsd == this.totalUsd &&
          other.totalCdf == this.totalCdf);
}

class AchatsCompanion extends UpdateCompanion<Achat> {
  final Value<String> id;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<bool> deleted;
  final Value<bool> synced;
  final Value<String?> fournisseurId;
  final Value<DateTime> date;
  final Value<String?> utilisateurId;
  final Value<String?> commentaire;
  final Value<int> totalUsd;
  final Value<int> totalCdf;
  final Value<int> rowid;
  const AchatsCompanion({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deleted = const Value.absent(),
    this.synced = const Value.absent(),
    this.fournisseurId = const Value.absent(),
    this.date = const Value.absent(),
    this.utilisateurId = const Value.absent(),
    this.commentaire = const Value.absent(),
    this.totalUsd = const Value.absent(),
    this.totalCdf = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AchatsCompanion.insert({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deleted = const Value.absent(),
    this.synced = const Value.absent(),
    this.fournisseurId = const Value.absent(),
    this.date = const Value.absent(),
    this.utilisateurId = const Value.absent(),
    this.commentaire = const Value.absent(),
    this.totalUsd = const Value.absent(),
    this.totalCdf = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  static Insertable<Achat> custom({
    Expression<String>? id,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<bool>? deleted,
    Expression<bool>? synced,
    Expression<String>? fournisseurId,
    Expression<DateTime>? date,
    Expression<String>? utilisateurId,
    Expression<String>? commentaire,
    Expression<int>? totalUsd,
    Expression<int>? totalCdf,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deleted != null) 'deleted': deleted,
      if (synced != null) 'synced': synced,
      if (fournisseurId != null) 'fournisseur_id': fournisseurId,
      if (date != null) 'date': date,
      if (utilisateurId != null) 'utilisateur_id': utilisateurId,
      if (commentaire != null) 'commentaire': commentaire,
      if (totalUsd != null) 'total_usd': totalUsd,
      if (totalCdf != null) 'total_cdf': totalCdf,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AchatsCompanion copyWith({
    Value<String>? id,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<bool>? deleted,
    Value<bool>? synced,
    Value<String?>? fournisseurId,
    Value<DateTime>? date,
    Value<String?>? utilisateurId,
    Value<String?>? commentaire,
    Value<int>? totalUsd,
    Value<int>? totalCdf,
    Value<int>? rowid,
  }) {
    return AchatsCompanion(
      id: id ?? this.id,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deleted: deleted ?? this.deleted,
      synced: synced ?? this.synced,
      fournisseurId: fournisseurId ?? this.fournisseurId,
      date: date ?? this.date,
      utilisateurId: utilisateurId ?? this.utilisateurId,
      commentaire: commentaire ?? this.commentaire,
      totalUsd: totalUsd ?? this.totalUsd,
      totalCdf: totalCdf ?? this.totalCdf,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (deleted.present) {
      map['deleted'] = Variable<bool>(deleted.value);
    }
    if (synced.present) {
      map['synced'] = Variable<bool>(synced.value);
    }
    if (fournisseurId.present) {
      map['fournisseur_id'] = Variable<String>(fournisseurId.value);
    }
    if (date.present) {
      map['date'] = Variable<DateTime>(date.value);
    }
    if (utilisateurId.present) {
      map['utilisateur_id'] = Variable<String>(utilisateurId.value);
    }
    if (commentaire.present) {
      map['commentaire'] = Variable<String>(commentaire.value);
    }
    if (totalUsd.present) {
      map['total_usd'] = Variable<int>(totalUsd.value);
    }
    if (totalCdf.present) {
      map['total_cdf'] = Variable<int>(totalCdf.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AchatsCompanion(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deleted: $deleted, ')
          ..write('synced: $synced, ')
          ..write('fournisseurId: $fournisseurId, ')
          ..write('date: $date, ')
          ..write('utilisateurId: $utilisateurId, ')
          ..write('commentaire: $commentaire, ')
          ..write('totalUsd: $totalUsd, ')
          ..write('totalCdf: $totalCdf, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $LignesAchatTable extends LignesAchat
    with TableInfo<$LignesAchatTable, LigneAchat> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LignesAchatTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    clientDefault: nouvelId,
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
    clientDefault: DateTime.now,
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
    clientDefault: DateTime.now,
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
  static const VerificationMeta _syncedMeta = const VerificationMeta('synced');
  @override
  late final GeneratedColumn<bool> synced = GeneratedColumn<bool>(
    'synced',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("synced" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _achatIdMeta = const VerificationMeta(
    'achatId',
  );
  @override
  late final GeneratedColumn<String> achatId = GeneratedColumn<String>(
    'achat_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES achats (id)',
    ),
  );
  static const VerificationMeta _produitIdMeta = const VerificationMeta(
    'produitId',
  );
  @override
  late final GeneratedColumn<String> produitId = GeneratedColumn<String>(
    'produit_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES produits (id)',
    ),
  );
  static const VerificationMeta _lotIdMeta = const VerificationMeta('lotId');
  @override
  late final GeneratedColumn<String> lotId = GeneratedColumn<String>(
    'lot_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES lots (id)',
    ),
  );
  static const VerificationMeta _quantiteMeta = const VerificationMeta(
    'quantite',
  );
  @override
  late final GeneratedColumn<int> quantite = GeneratedColumn<int>(
    'quantite',
    aliasedName,
    false,
    check: () => ComparableExpr(quantite).isBiggerThanValue(0),
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _prixAchatMeta = const VerificationMeta(
    'prixAchat',
  );
  @override
  late final GeneratedColumn<int> prixAchat = GeneratedColumn<int>(
    'prix_achat',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _totalLigneMeta = const VerificationMeta(
    'totalLigne',
  );
  @override
  late final GeneratedColumn<int> totalLigne = GeneratedColumn<int>(
    'total_ligne',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  @override
  late final GeneratedColumnWithTypeConverter<Devise, String> devise =
      GeneratedColumn<String>(
        'devise',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: const Constant('USD'),
      ).withConverter<Devise>($LignesAchatTable.$converterdevise);
  @override
  List<GeneratedColumn> get $columns => [
    id,
    createdAt,
    updatedAt,
    deleted,
    synced,
    achatId,
    produitId,
    lotId,
    quantite,
    prixAchat,
    totalLigne,
    devise,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'lignes_achat';
  @override
  VerificationContext validateIntegrity(
    Insertable<LigneAchat> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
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
    if (data.containsKey('deleted')) {
      context.handle(
        _deletedMeta,
        deleted.isAcceptableOrUnknown(data['deleted']!, _deletedMeta),
      );
    }
    if (data.containsKey('synced')) {
      context.handle(
        _syncedMeta,
        synced.isAcceptableOrUnknown(data['synced']!, _syncedMeta),
      );
    }
    if (data.containsKey('achat_id')) {
      context.handle(
        _achatIdMeta,
        achatId.isAcceptableOrUnknown(data['achat_id']!, _achatIdMeta),
      );
    } else if (isInserting) {
      context.missing(_achatIdMeta);
    }
    if (data.containsKey('produit_id')) {
      context.handle(
        _produitIdMeta,
        produitId.isAcceptableOrUnknown(data['produit_id']!, _produitIdMeta),
      );
    } else if (isInserting) {
      context.missing(_produitIdMeta);
    }
    if (data.containsKey('lot_id')) {
      context.handle(
        _lotIdMeta,
        lotId.isAcceptableOrUnknown(data['lot_id']!, _lotIdMeta),
      );
    } else if (isInserting) {
      context.missing(_lotIdMeta);
    }
    if (data.containsKey('quantite')) {
      context.handle(
        _quantiteMeta,
        quantite.isAcceptableOrUnknown(data['quantite']!, _quantiteMeta),
      );
    } else if (isInserting) {
      context.missing(_quantiteMeta);
    }
    if (data.containsKey('prix_achat')) {
      context.handle(
        _prixAchatMeta,
        prixAchat.isAcceptableOrUnknown(data['prix_achat']!, _prixAchatMeta),
      );
    } else if (isInserting) {
      context.missing(_prixAchatMeta);
    }
    if (data.containsKey('total_ligne')) {
      context.handle(
        _totalLigneMeta,
        totalLigne.isAcceptableOrUnknown(data['total_ligne']!, _totalLigneMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  LigneAchat map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LigneAchat(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      deleted: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}deleted'],
      )!,
      synced: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}synced'],
      )!,
      achatId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}achat_id'],
      )!,
      produitId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}produit_id'],
      )!,
      lotId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}lot_id'],
      )!,
      quantite: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}quantite'],
      )!,
      prixAchat: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}prix_achat'],
      )!,
      totalLigne: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}total_ligne'],
      )!,
      devise: $LignesAchatTable.$converterdevise.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}devise'],
        )!,
      ),
    );
  }

  @override
  $LignesAchatTable createAlias(String alias) {
    return $LignesAchatTable(attachedDatabase, alias);
  }

  static TypeConverter<Devise, String> $converterdevise =
      const CodeEnumConverter(Devise.values);
}

class LigneAchat extends DataClass implements Insertable<LigneAchat> {
  final String id;
  final DateTime createdAt;
  final DateTime updatedAt;
  final bool deleted;
  final bool synced;
  final String achatId;
  final String produitId;
  final String lotId;

  /// Quantité achetée, en unités de base.
  final int quantite;

  /// Prix d'achat d'une unité de base, en centimes (arrondi : sert au calcul
  /// du bénéfice).
  final int prixAchat;

  /// Montant exact de la ligne, en centimes de [devise] (v3).
  final int totalLigne;
  final Devise devise;
  const LigneAchat({
    required this.id,
    required this.createdAt,
    required this.updatedAt,
    required this.deleted,
    required this.synced,
    required this.achatId,
    required this.produitId,
    required this.lotId,
    required this.quantite,
    required this.prixAchat,
    required this.totalLigne,
    required this.devise,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    map['deleted'] = Variable<bool>(deleted);
    map['synced'] = Variable<bool>(synced);
    map['achat_id'] = Variable<String>(achatId);
    map['produit_id'] = Variable<String>(produitId);
    map['lot_id'] = Variable<String>(lotId);
    map['quantite'] = Variable<int>(quantite);
    map['prix_achat'] = Variable<int>(prixAchat);
    map['total_ligne'] = Variable<int>(totalLigne);
    {
      map['devise'] = Variable<String>(
        $LignesAchatTable.$converterdevise.toSql(devise),
      );
    }
    return map;
  }

  LignesAchatCompanion toCompanion(bool nullToAbsent) {
    return LignesAchatCompanion(
      id: Value(id),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      deleted: Value(deleted),
      synced: Value(synced),
      achatId: Value(achatId),
      produitId: Value(produitId),
      lotId: Value(lotId),
      quantite: Value(quantite),
      prixAchat: Value(prixAchat),
      totalLigne: Value(totalLigne),
      devise: Value(devise),
    );
  }

  factory LigneAchat.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LigneAchat(
      id: serializer.fromJson<String>(json['id']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      deleted: serializer.fromJson<bool>(json['deleted']),
      synced: serializer.fromJson<bool>(json['synced']),
      achatId: serializer.fromJson<String>(json['achatId']),
      produitId: serializer.fromJson<String>(json['produitId']),
      lotId: serializer.fromJson<String>(json['lotId']),
      quantite: serializer.fromJson<int>(json['quantite']),
      prixAchat: serializer.fromJson<int>(json['prixAchat']),
      totalLigne: serializer.fromJson<int>(json['totalLigne']),
      devise: serializer.fromJson<Devise>(json['devise']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'deleted': serializer.toJson<bool>(deleted),
      'synced': serializer.toJson<bool>(synced),
      'achatId': serializer.toJson<String>(achatId),
      'produitId': serializer.toJson<String>(produitId),
      'lotId': serializer.toJson<String>(lotId),
      'quantite': serializer.toJson<int>(quantite),
      'prixAchat': serializer.toJson<int>(prixAchat),
      'totalLigne': serializer.toJson<int>(totalLigne),
      'devise': serializer.toJson<Devise>(devise),
    };
  }

  LigneAchat copyWith({
    String? id,
    DateTime? createdAt,
    DateTime? updatedAt,
    bool? deleted,
    bool? synced,
    String? achatId,
    String? produitId,
    String? lotId,
    int? quantite,
    int? prixAchat,
    int? totalLigne,
    Devise? devise,
  }) => LigneAchat(
    id: id ?? this.id,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    deleted: deleted ?? this.deleted,
    synced: synced ?? this.synced,
    achatId: achatId ?? this.achatId,
    produitId: produitId ?? this.produitId,
    lotId: lotId ?? this.lotId,
    quantite: quantite ?? this.quantite,
    prixAchat: prixAchat ?? this.prixAchat,
    totalLigne: totalLigne ?? this.totalLigne,
    devise: devise ?? this.devise,
  );
  LigneAchat copyWithCompanion(LignesAchatCompanion data) {
    return LigneAchat(
      id: data.id.present ? data.id.value : this.id,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deleted: data.deleted.present ? data.deleted.value : this.deleted,
      synced: data.synced.present ? data.synced.value : this.synced,
      achatId: data.achatId.present ? data.achatId.value : this.achatId,
      produitId: data.produitId.present ? data.produitId.value : this.produitId,
      lotId: data.lotId.present ? data.lotId.value : this.lotId,
      quantite: data.quantite.present ? data.quantite.value : this.quantite,
      prixAchat: data.prixAchat.present ? data.prixAchat.value : this.prixAchat,
      totalLigne: data.totalLigne.present
          ? data.totalLigne.value
          : this.totalLigne,
      devise: data.devise.present ? data.devise.value : this.devise,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LigneAchat(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deleted: $deleted, ')
          ..write('synced: $synced, ')
          ..write('achatId: $achatId, ')
          ..write('produitId: $produitId, ')
          ..write('lotId: $lotId, ')
          ..write('quantite: $quantite, ')
          ..write('prixAchat: $prixAchat, ')
          ..write('totalLigne: $totalLigne, ')
          ..write('devise: $devise')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    createdAt,
    updatedAt,
    deleted,
    synced,
    achatId,
    produitId,
    lotId,
    quantite,
    prixAchat,
    totalLigne,
    devise,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LigneAchat &&
          other.id == this.id &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.deleted == this.deleted &&
          other.synced == this.synced &&
          other.achatId == this.achatId &&
          other.produitId == this.produitId &&
          other.lotId == this.lotId &&
          other.quantite == this.quantite &&
          other.prixAchat == this.prixAchat &&
          other.totalLigne == this.totalLigne &&
          other.devise == this.devise);
}

class LignesAchatCompanion extends UpdateCompanion<LigneAchat> {
  final Value<String> id;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<bool> deleted;
  final Value<bool> synced;
  final Value<String> achatId;
  final Value<String> produitId;
  final Value<String> lotId;
  final Value<int> quantite;
  final Value<int> prixAchat;
  final Value<int> totalLigne;
  final Value<Devise> devise;
  final Value<int> rowid;
  const LignesAchatCompanion({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deleted = const Value.absent(),
    this.synced = const Value.absent(),
    this.achatId = const Value.absent(),
    this.produitId = const Value.absent(),
    this.lotId = const Value.absent(),
    this.quantite = const Value.absent(),
    this.prixAchat = const Value.absent(),
    this.totalLigne = const Value.absent(),
    this.devise = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  LignesAchatCompanion.insert({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deleted = const Value.absent(),
    this.synced = const Value.absent(),
    required String achatId,
    required String produitId,
    required String lotId,
    required int quantite,
    required int prixAchat,
    this.totalLigne = const Value.absent(),
    this.devise = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : achatId = Value(achatId),
       produitId = Value(produitId),
       lotId = Value(lotId),
       quantite = Value(quantite),
       prixAchat = Value(prixAchat);
  static Insertable<LigneAchat> custom({
    Expression<String>? id,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<bool>? deleted,
    Expression<bool>? synced,
    Expression<String>? achatId,
    Expression<String>? produitId,
    Expression<String>? lotId,
    Expression<int>? quantite,
    Expression<int>? prixAchat,
    Expression<int>? totalLigne,
    Expression<String>? devise,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deleted != null) 'deleted': deleted,
      if (synced != null) 'synced': synced,
      if (achatId != null) 'achat_id': achatId,
      if (produitId != null) 'produit_id': produitId,
      if (lotId != null) 'lot_id': lotId,
      if (quantite != null) 'quantite': quantite,
      if (prixAchat != null) 'prix_achat': prixAchat,
      if (totalLigne != null) 'total_ligne': totalLigne,
      if (devise != null) 'devise': devise,
      if (rowid != null) 'rowid': rowid,
    });
  }

  LignesAchatCompanion copyWith({
    Value<String>? id,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<bool>? deleted,
    Value<bool>? synced,
    Value<String>? achatId,
    Value<String>? produitId,
    Value<String>? lotId,
    Value<int>? quantite,
    Value<int>? prixAchat,
    Value<int>? totalLigne,
    Value<Devise>? devise,
    Value<int>? rowid,
  }) {
    return LignesAchatCompanion(
      id: id ?? this.id,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deleted: deleted ?? this.deleted,
      synced: synced ?? this.synced,
      achatId: achatId ?? this.achatId,
      produitId: produitId ?? this.produitId,
      lotId: lotId ?? this.lotId,
      quantite: quantite ?? this.quantite,
      prixAchat: prixAchat ?? this.prixAchat,
      totalLigne: totalLigne ?? this.totalLigne,
      devise: devise ?? this.devise,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (deleted.present) {
      map['deleted'] = Variable<bool>(deleted.value);
    }
    if (synced.present) {
      map['synced'] = Variable<bool>(synced.value);
    }
    if (achatId.present) {
      map['achat_id'] = Variable<String>(achatId.value);
    }
    if (produitId.present) {
      map['produit_id'] = Variable<String>(produitId.value);
    }
    if (lotId.present) {
      map['lot_id'] = Variable<String>(lotId.value);
    }
    if (quantite.present) {
      map['quantite'] = Variable<int>(quantite.value);
    }
    if (prixAchat.present) {
      map['prix_achat'] = Variable<int>(prixAchat.value);
    }
    if (totalLigne.present) {
      map['total_ligne'] = Variable<int>(totalLigne.value);
    }
    if (devise.present) {
      map['devise'] = Variable<String>(
        $LignesAchatTable.$converterdevise.toSql(devise.value),
      );
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LignesAchatCompanion(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deleted: $deleted, ')
          ..write('synced: $synced, ')
          ..write('achatId: $achatId, ')
          ..write('produitId: $produitId, ')
          ..write('lotId: $lotId, ')
          ..write('quantite: $quantite, ')
          ..write('prixAchat: $prixAchat, ')
          ..write('totalLigne: $totalLigne, ')
          ..write('devise: $devise, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $VentesTable extends Ventes with TableInfo<$VentesTable, Vente> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $VentesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    clientDefault: nouvelId,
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
    clientDefault: DateTime.now,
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
    clientDefault: DateTime.now,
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
  static const VerificationMeta _syncedMeta = const VerificationMeta('synced');
  @override
  late final GeneratedColumn<bool> synced = GeneratedColumn<bool>(
    'synced',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("synced" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _numeroMeta = const VerificationMeta('numero');
  @override
  late final GeneratedColumn<String> numero = GeneratedColumn<String>(
    'numero',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _dateMeta = const VerificationMeta('date');
  @override
  late final GeneratedColumn<DateTime> date = GeneratedColumn<DateTime>(
    'date',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    clientDefault: DateTime.now,
  );
  static const VerificationMeta _utilisateurIdMeta = const VerificationMeta(
    'utilisateurId',
  );
  @override
  late final GeneratedColumn<String> utilisateurId = GeneratedColumn<String>(
    'utilisateur_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES utilisateurs (id)',
    ),
  );
  static const VerificationMeta _clientIdMeta = const VerificationMeta(
    'clientId',
  );
  @override
  late final GeneratedColumn<String> clientId = GeneratedColumn<String>(
    'client_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES clients (id)',
    ),
  );
  static const VerificationMeta _totalMeta = const VerificationMeta('total');
  @override
  late final GeneratedColumn<int> total = GeneratedColumn<int>(
    'total',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<Devise, String> devise =
      GeneratedColumn<String>(
        'devise',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<Devise>($VentesTable.$converterdevise);
  static const VerificationMeta _tauxDuJourMeta = const VerificationMeta(
    'tauxDuJour',
  );
  @override
  late final GeneratedColumn<double> tauxDuJour = GeneratedColumn<double>(
    'taux_du_jour',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<ModePaiement, String>
  modePaiement = GeneratedColumn<String>(
    'mode_paiement',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  ).withConverter<ModePaiement>($VentesTable.$convertermodePaiement);
  static const VerificationMeta _referencePaiementMeta = const VerificationMeta(
    'referencePaiement',
  );
  @override
  late final GeneratedColumn<String> referencePaiement =
      GeneratedColumn<String>(
        'reference_paiement',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  @override
  late final GeneratedColumnWithTypeConverter<StatutVente, String> statut =
      GeneratedColumn<String>(
        'statut',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: const Constant('validee'),
      ).withConverter<StatutVente>($VentesTable.$converterstatut);
  static const VerificationMeta _nomPatientMeta = const VerificationMeta(
    'nomPatient',
  );
  @override
  late final GeneratedColumn<String> nomPatient = GeneratedColumn<String>(
    'nom_patient',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _nomPrescripteurMeta = const VerificationMeta(
    'nomPrescripteur',
  );
  @override
  late final GeneratedColumn<String> nomPrescripteur = GeneratedColumn<String>(
    'nom_prescripteur',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _motifAnnulationMeta = const VerificationMeta(
    'motifAnnulation',
  );
  @override
  late final GeneratedColumn<String> motifAnnulation = GeneratedColumn<String>(
    'motif_annulation',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    createdAt,
    updatedAt,
    deleted,
    synced,
    numero,
    date,
    utilisateurId,
    clientId,
    total,
    devise,
    tauxDuJour,
    modePaiement,
    referencePaiement,
    statut,
    nomPatient,
    nomPrescripteur,
    motifAnnulation,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'ventes';
  @override
  VerificationContext validateIntegrity(
    Insertable<Vente> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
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
    if (data.containsKey('deleted')) {
      context.handle(
        _deletedMeta,
        deleted.isAcceptableOrUnknown(data['deleted']!, _deletedMeta),
      );
    }
    if (data.containsKey('synced')) {
      context.handle(
        _syncedMeta,
        synced.isAcceptableOrUnknown(data['synced']!, _syncedMeta),
      );
    }
    if (data.containsKey('numero')) {
      context.handle(
        _numeroMeta,
        numero.isAcceptableOrUnknown(data['numero']!, _numeroMeta),
      );
    } else if (isInserting) {
      context.missing(_numeroMeta);
    }
    if (data.containsKey('date')) {
      context.handle(
        _dateMeta,
        date.isAcceptableOrUnknown(data['date']!, _dateMeta),
      );
    }
    if (data.containsKey('utilisateur_id')) {
      context.handle(
        _utilisateurIdMeta,
        utilisateurId.isAcceptableOrUnknown(
          data['utilisateur_id']!,
          _utilisateurIdMeta,
        ),
      );
    }
    if (data.containsKey('client_id')) {
      context.handle(
        _clientIdMeta,
        clientId.isAcceptableOrUnknown(data['client_id']!, _clientIdMeta),
      );
    }
    if (data.containsKey('total')) {
      context.handle(
        _totalMeta,
        total.isAcceptableOrUnknown(data['total']!, _totalMeta),
      );
    } else if (isInserting) {
      context.missing(_totalMeta);
    }
    if (data.containsKey('taux_du_jour')) {
      context.handle(
        _tauxDuJourMeta,
        tauxDuJour.isAcceptableOrUnknown(
          data['taux_du_jour']!,
          _tauxDuJourMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_tauxDuJourMeta);
    }
    if (data.containsKey('reference_paiement')) {
      context.handle(
        _referencePaiementMeta,
        referencePaiement.isAcceptableOrUnknown(
          data['reference_paiement']!,
          _referencePaiementMeta,
        ),
      );
    }
    if (data.containsKey('nom_patient')) {
      context.handle(
        _nomPatientMeta,
        nomPatient.isAcceptableOrUnknown(data['nom_patient']!, _nomPatientMeta),
      );
    }
    if (data.containsKey('nom_prescripteur')) {
      context.handle(
        _nomPrescripteurMeta,
        nomPrescripteur.isAcceptableOrUnknown(
          data['nom_prescripteur']!,
          _nomPrescripteurMeta,
        ),
      );
    }
    if (data.containsKey('motif_annulation')) {
      context.handle(
        _motifAnnulationMeta,
        motifAnnulation.isAcceptableOrUnknown(
          data['motif_annulation']!,
          _motifAnnulationMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Vente map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Vente(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      deleted: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}deleted'],
      )!,
      synced: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}synced'],
      )!,
      numero: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}numero'],
      )!,
      date: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}date'],
      )!,
      utilisateurId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}utilisateur_id'],
      ),
      clientId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}client_id'],
      ),
      total: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}total'],
      )!,
      devise: $VentesTable.$converterdevise.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}devise'],
        )!,
      ),
      tauxDuJour: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}taux_du_jour'],
      )!,
      modePaiement: $VentesTable.$convertermodePaiement.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}mode_paiement'],
        )!,
      ),
      referencePaiement: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}reference_paiement'],
      ),
      statut: $VentesTable.$converterstatut.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}statut'],
        )!,
      ),
      nomPatient: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}nom_patient'],
      ),
      nomPrescripteur: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}nom_prescripteur'],
      ),
      motifAnnulation: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}motif_annulation'],
      ),
    );
  }

  @override
  $VentesTable createAlias(String alias) {
    return $VentesTable(attachedDatabase, alias);
  }

  static TypeConverter<Devise, String> $converterdevise =
      const CodeEnumConverter(Devise.values);
  static TypeConverter<ModePaiement, String> $convertermodePaiement =
      const CodeEnumConverter(ModePaiement.values);
  static TypeConverter<StatutVente, String> $converterstatut =
      const CodeEnumConverter(StatutVente.values);
}

class Vente extends DataClass implements Insertable<Vente> {
  final String id;
  final DateTime createdAt;
  final DateTime updatedAt;
  final bool deleted;
  final bool synced;
  final String numero;
  final DateTime date;
  final String? utilisateurId;
  final String? clientId;
  final int total;
  final Devise devise;

  /// Taux USD → CDF appliqué à cette vente (figé au moment de la vente).
  final double tauxDuJour;
  final ModePaiement modePaiement;
  final String? referencePaiement;
  final StatutVente statut;

  /// Vente de produits sur ordonnance : noms saisis à la caisse
  /// (facultatifs mais tracés). (v4)
  final String? nomPatient;
  final String? nomPrescripteur;

  /// Motif obligatoire d'une annulation. (v4)
  final String? motifAnnulation;
  const Vente({
    required this.id,
    required this.createdAt,
    required this.updatedAt,
    required this.deleted,
    required this.synced,
    required this.numero,
    required this.date,
    this.utilisateurId,
    this.clientId,
    required this.total,
    required this.devise,
    required this.tauxDuJour,
    required this.modePaiement,
    this.referencePaiement,
    required this.statut,
    this.nomPatient,
    this.nomPrescripteur,
    this.motifAnnulation,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    map['deleted'] = Variable<bool>(deleted);
    map['synced'] = Variable<bool>(synced);
    map['numero'] = Variable<String>(numero);
    map['date'] = Variable<DateTime>(date);
    if (!nullToAbsent || utilisateurId != null) {
      map['utilisateur_id'] = Variable<String>(utilisateurId);
    }
    if (!nullToAbsent || clientId != null) {
      map['client_id'] = Variable<String>(clientId);
    }
    map['total'] = Variable<int>(total);
    {
      map['devise'] = Variable<String>(
        $VentesTable.$converterdevise.toSql(devise),
      );
    }
    map['taux_du_jour'] = Variable<double>(tauxDuJour);
    {
      map['mode_paiement'] = Variable<String>(
        $VentesTable.$convertermodePaiement.toSql(modePaiement),
      );
    }
    if (!nullToAbsent || referencePaiement != null) {
      map['reference_paiement'] = Variable<String>(referencePaiement);
    }
    {
      map['statut'] = Variable<String>(
        $VentesTable.$converterstatut.toSql(statut),
      );
    }
    if (!nullToAbsent || nomPatient != null) {
      map['nom_patient'] = Variable<String>(nomPatient);
    }
    if (!nullToAbsent || nomPrescripteur != null) {
      map['nom_prescripteur'] = Variable<String>(nomPrescripteur);
    }
    if (!nullToAbsent || motifAnnulation != null) {
      map['motif_annulation'] = Variable<String>(motifAnnulation);
    }
    return map;
  }

  VentesCompanion toCompanion(bool nullToAbsent) {
    return VentesCompanion(
      id: Value(id),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      deleted: Value(deleted),
      synced: Value(synced),
      numero: Value(numero),
      date: Value(date),
      utilisateurId: utilisateurId == null && nullToAbsent
          ? const Value.absent()
          : Value(utilisateurId),
      clientId: clientId == null && nullToAbsent
          ? const Value.absent()
          : Value(clientId),
      total: Value(total),
      devise: Value(devise),
      tauxDuJour: Value(tauxDuJour),
      modePaiement: Value(modePaiement),
      referencePaiement: referencePaiement == null && nullToAbsent
          ? const Value.absent()
          : Value(referencePaiement),
      statut: Value(statut),
      nomPatient: nomPatient == null && nullToAbsent
          ? const Value.absent()
          : Value(nomPatient),
      nomPrescripteur: nomPrescripteur == null && nullToAbsent
          ? const Value.absent()
          : Value(nomPrescripteur),
      motifAnnulation: motifAnnulation == null && nullToAbsent
          ? const Value.absent()
          : Value(motifAnnulation),
    );
  }

  factory Vente.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Vente(
      id: serializer.fromJson<String>(json['id']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      deleted: serializer.fromJson<bool>(json['deleted']),
      synced: serializer.fromJson<bool>(json['synced']),
      numero: serializer.fromJson<String>(json['numero']),
      date: serializer.fromJson<DateTime>(json['date']),
      utilisateurId: serializer.fromJson<String?>(json['utilisateurId']),
      clientId: serializer.fromJson<String?>(json['clientId']),
      total: serializer.fromJson<int>(json['total']),
      devise: serializer.fromJson<Devise>(json['devise']),
      tauxDuJour: serializer.fromJson<double>(json['tauxDuJour']),
      modePaiement: serializer.fromJson<ModePaiement>(json['modePaiement']),
      referencePaiement: serializer.fromJson<String?>(
        json['referencePaiement'],
      ),
      statut: serializer.fromJson<StatutVente>(json['statut']),
      nomPatient: serializer.fromJson<String?>(json['nomPatient']),
      nomPrescripteur: serializer.fromJson<String?>(json['nomPrescripteur']),
      motifAnnulation: serializer.fromJson<String?>(json['motifAnnulation']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'deleted': serializer.toJson<bool>(deleted),
      'synced': serializer.toJson<bool>(synced),
      'numero': serializer.toJson<String>(numero),
      'date': serializer.toJson<DateTime>(date),
      'utilisateurId': serializer.toJson<String?>(utilisateurId),
      'clientId': serializer.toJson<String?>(clientId),
      'total': serializer.toJson<int>(total),
      'devise': serializer.toJson<Devise>(devise),
      'tauxDuJour': serializer.toJson<double>(tauxDuJour),
      'modePaiement': serializer.toJson<ModePaiement>(modePaiement),
      'referencePaiement': serializer.toJson<String?>(referencePaiement),
      'statut': serializer.toJson<StatutVente>(statut),
      'nomPatient': serializer.toJson<String?>(nomPatient),
      'nomPrescripteur': serializer.toJson<String?>(nomPrescripteur),
      'motifAnnulation': serializer.toJson<String?>(motifAnnulation),
    };
  }

  Vente copyWith({
    String? id,
    DateTime? createdAt,
    DateTime? updatedAt,
    bool? deleted,
    bool? synced,
    String? numero,
    DateTime? date,
    Value<String?> utilisateurId = const Value.absent(),
    Value<String?> clientId = const Value.absent(),
    int? total,
    Devise? devise,
    double? tauxDuJour,
    ModePaiement? modePaiement,
    Value<String?> referencePaiement = const Value.absent(),
    StatutVente? statut,
    Value<String?> nomPatient = const Value.absent(),
    Value<String?> nomPrescripteur = const Value.absent(),
    Value<String?> motifAnnulation = const Value.absent(),
  }) => Vente(
    id: id ?? this.id,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    deleted: deleted ?? this.deleted,
    synced: synced ?? this.synced,
    numero: numero ?? this.numero,
    date: date ?? this.date,
    utilisateurId: utilisateurId.present
        ? utilisateurId.value
        : this.utilisateurId,
    clientId: clientId.present ? clientId.value : this.clientId,
    total: total ?? this.total,
    devise: devise ?? this.devise,
    tauxDuJour: tauxDuJour ?? this.tauxDuJour,
    modePaiement: modePaiement ?? this.modePaiement,
    referencePaiement: referencePaiement.present
        ? referencePaiement.value
        : this.referencePaiement,
    statut: statut ?? this.statut,
    nomPatient: nomPatient.present ? nomPatient.value : this.nomPatient,
    nomPrescripteur: nomPrescripteur.present
        ? nomPrescripteur.value
        : this.nomPrescripteur,
    motifAnnulation: motifAnnulation.present
        ? motifAnnulation.value
        : this.motifAnnulation,
  );
  Vente copyWithCompanion(VentesCompanion data) {
    return Vente(
      id: data.id.present ? data.id.value : this.id,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deleted: data.deleted.present ? data.deleted.value : this.deleted,
      synced: data.synced.present ? data.synced.value : this.synced,
      numero: data.numero.present ? data.numero.value : this.numero,
      date: data.date.present ? data.date.value : this.date,
      utilisateurId: data.utilisateurId.present
          ? data.utilisateurId.value
          : this.utilisateurId,
      clientId: data.clientId.present ? data.clientId.value : this.clientId,
      total: data.total.present ? data.total.value : this.total,
      devise: data.devise.present ? data.devise.value : this.devise,
      tauxDuJour: data.tauxDuJour.present
          ? data.tauxDuJour.value
          : this.tauxDuJour,
      modePaiement: data.modePaiement.present
          ? data.modePaiement.value
          : this.modePaiement,
      referencePaiement: data.referencePaiement.present
          ? data.referencePaiement.value
          : this.referencePaiement,
      statut: data.statut.present ? data.statut.value : this.statut,
      nomPatient: data.nomPatient.present
          ? data.nomPatient.value
          : this.nomPatient,
      nomPrescripteur: data.nomPrescripteur.present
          ? data.nomPrescripteur.value
          : this.nomPrescripteur,
      motifAnnulation: data.motifAnnulation.present
          ? data.motifAnnulation.value
          : this.motifAnnulation,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Vente(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deleted: $deleted, ')
          ..write('synced: $synced, ')
          ..write('numero: $numero, ')
          ..write('date: $date, ')
          ..write('utilisateurId: $utilisateurId, ')
          ..write('clientId: $clientId, ')
          ..write('total: $total, ')
          ..write('devise: $devise, ')
          ..write('tauxDuJour: $tauxDuJour, ')
          ..write('modePaiement: $modePaiement, ')
          ..write('referencePaiement: $referencePaiement, ')
          ..write('statut: $statut, ')
          ..write('nomPatient: $nomPatient, ')
          ..write('nomPrescripteur: $nomPrescripteur, ')
          ..write('motifAnnulation: $motifAnnulation')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    createdAt,
    updatedAt,
    deleted,
    synced,
    numero,
    date,
    utilisateurId,
    clientId,
    total,
    devise,
    tauxDuJour,
    modePaiement,
    referencePaiement,
    statut,
    nomPatient,
    nomPrescripteur,
    motifAnnulation,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Vente &&
          other.id == this.id &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.deleted == this.deleted &&
          other.synced == this.synced &&
          other.numero == this.numero &&
          other.date == this.date &&
          other.utilisateurId == this.utilisateurId &&
          other.clientId == this.clientId &&
          other.total == this.total &&
          other.devise == this.devise &&
          other.tauxDuJour == this.tauxDuJour &&
          other.modePaiement == this.modePaiement &&
          other.referencePaiement == this.referencePaiement &&
          other.statut == this.statut &&
          other.nomPatient == this.nomPatient &&
          other.nomPrescripteur == this.nomPrescripteur &&
          other.motifAnnulation == this.motifAnnulation);
}

class VentesCompanion extends UpdateCompanion<Vente> {
  final Value<String> id;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<bool> deleted;
  final Value<bool> synced;
  final Value<String> numero;
  final Value<DateTime> date;
  final Value<String?> utilisateurId;
  final Value<String?> clientId;
  final Value<int> total;
  final Value<Devise> devise;
  final Value<double> tauxDuJour;
  final Value<ModePaiement> modePaiement;
  final Value<String?> referencePaiement;
  final Value<StatutVente> statut;
  final Value<String?> nomPatient;
  final Value<String?> nomPrescripteur;
  final Value<String?> motifAnnulation;
  final Value<int> rowid;
  const VentesCompanion({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deleted = const Value.absent(),
    this.synced = const Value.absent(),
    this.numero = const Value.absent(),
    this.date = const Value.absent(),
    this.utilisateurId = const Value.absent(),
    this.clientId = const Value.absent(),
    this.total = const Value.absent(),
    this.devise = const Value.absent(),
    this.tauxDuJour = const Value.absent(),
    this.modePaiement = const Value.absent(),
    this.referencePaiement = const Value.absent(),
    this.statut = const Value.absent(),
    this.nomPatient = const Value.absent(),
    this.nomPrescripteur = const Value.absent(),
    this.motifAnnulation = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  VentesCompanion.insert({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deleted = const Value.absent(),
    this.synced = const Value.absent(),
    required String numero,
    this.date = const Value.absent(),
    this.utilisateurId = const Value.absent(),
    this.clientId = const Value.absent(),
    required int total,
    required Devise devise,
    required double tauxDuJour,
    required ModePaiement modePaiement,
    this.referencePaiement = const Value.absent(),
    this.statut = const Value.absent(),
    this.nomPatient = const Value.absent(),
    this.nomPrescripteur = const Value.absent(),
    this.motifAnnulation = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : numero = Value(numero),
       total = Value(total),
       devise = Value(devise),
       tauxDuJour = Value(tauxDuJour),
       modePaiement = Value(modePaiement);
  static Insertable<Vente> custom({
    Expression<String>? id,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<bool>? deleted,
    Expression<bool>? synced,
    Expression<String>? numero,
    Expression<DateTime>? date,
    Expression<String>? utilisateurId,
    Expression<String>? clientId,
    Expression<int>? total,
    Expression<String>? devise,
    Expression<double>? tauxDuJour,
    Expression<String>? modePaiement,
    Expression<String>? referencePaiement,
    Expression<String>? statut,
    Expression<String>? nomPatient,
    Expression<String>? nomPrescripteur,
    Expression<String>? motifAnnulation,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deleted != null) 'deleted': deleted,
      if (synced != null) 'synced': synced,
      if (numero != null) 'numero': numero,
      if (date != null) 'date': date,
      if (utilisateurId != null) 'utilisateur_id': utilisateurId,
      if (clientId != null) 'client_id': clientId,
      if (total != null) 'total': total,
      if (devise != null) 'devise': devise,
      if (tauxDuJour != null) 'taux_du_jour': tauxDuJour,
      if (modePaiement != null) 'mode_paiement': modePaiement,
      if (referencePaiement != null) 'reference_paiement': referencePaiement,
      if (statut != null) 'statut': statut,
      if (nomPatient != null) 'nom_patient': nomPatient,
      if (nomPrescripteur != null) 'nom_prescripteur': nomPrescripteur,
      if (motifAnnulation != null) 'motif_annulation': motifAnnulation,
      if (rowid != null) 'rowid': rowid,
    });
  }

  VentesCompanion copyWith({
    Value<String>? id,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<bool>? deleted,
    Value<bool>? synced,
    Value<String>? numero,
    Value<DateTime>? date,
    Value<String?>? utilisateurId,
    Value<String?>? clientId,
    Value<int>? total,
    Value<Devise>? devise,
    Value<double>? tauxDuJour,
    Value<ModePaiement>? modePaiement,
    Value<String?>? referencePaiement,
    Value<StatutVente>? statut,
    Value<String?>? nomPatient,
    Value<String?>? nomPrescripteur,
    Value<String?>? motifAnnulation,
    Value<int>? rowid,
  }) {
    return VentesCompanion(
      id: id ?? this.id,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deleted: deleted ?? this.deleted,
      synced: synced ?? this.synced,
      numero: numero ?? this.numero,
      date: date ?? this.date,
      utilisateurId: utilisateurId ?? this.utilisateurId,
      clientId: clientId ?? this.clientId,
      total: total ?? this.total,
      devise: devise ?? this.devise,
      tauxDuJour: tauxDuJour ?? this.tauxDuJour,
      modePaiement: modePaiement ?? this.modePaiement,
      referencePaiement: referencePaiement ?? this.referencePaiement,
      statut: statut ?? this.statut,
      nomPatient: nomPatient ?? this.nomPatient,
      nomPrescripteur: nomPrescripteur ?? this.nomPrescripteur,
      motifAnnulation: motifAnnulation ?? this.motifAnnulation,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (deleted.present) {
      map['deleted'] = Variable<bool>(deleted.value);
    }
    if (synced.present) {
      map['synced'] = Variable<bool>(synced.value);
    }
    if (numero.present) {
      map['numero'] = Variable<String>(numero.value);
    }
    if (date.present) {
      map['date'] = Variable<DateTime>(date.value);
    }
    if (utilisateurId.present) {
      map['utilisateur_id'] = Variable<String>(utilisateurId.value);
    }
    if (clientId.present) {
      map['client_id'] = Variable<String>(clientId.value);
    }
    if (total.present) {
      map['total'] = Variable<int>(total.value);
    }
    if (devise.present) {
      map['devise'] = Variable<String>(
        $VentesTable.$converterdevise.toSql(devise.value),
      );
    }
    if (tauxDuJour.present) {
      map['taux_du_jour'] = Variable<double>(tauxDuJour.value);
    }
    if (modePaiement.present) {
      map['mode_paiement'] = Variable<String>(
        $VentesTable.$convertermodePaiement.toSql(modePaiement.value),
      );
    }
    if (referencePaiement.present) {
      map['reference_paiement'] = Variable<String>(referencePaiement.value);
    }
    if (statut.present) {
      map['statut'] = Variable<String>(
        $VentesTable.$converterstatut.toSql(statut.value),
      );
    }
    if (nomPatient.present) {
      map['nom_patient'] = Variable<String>(nomPatient.value);
    }
    if (nomPrescripteur.present) {
      map['nom_prescripteur'] = Variable<String>(nomPrescripteur.value);
    }
    if (motifAnnulation.present) {
      map['motif_annulation'] = Variable<String>(motifAnnulation.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('VentesCompanion(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deleted: $deleted, ')
          ..write('synced: $synced, ')
          ..write('numero: $numero, ')
          ..write('date: $date, ')
          ..write('utilisateurId: $utilisateurId, ')
          ..write('clientId: $clientId, ')
          ..write('total: $total, ')
          ..write('devise: $devise, ')
          ..write('tauxDuJour: $tauxDuJour, ')
          ..write('modePaiement: $modePaiement, ')
          ..write('referencePaiement: $referencePaiement, ')
          ..write('statut: $statut, ')
          ..write('nomPatient: $nomPatient, ')
          ..write('nomPrescripteur: $nomPrescripteur, ')
          ..write('motifAnnulation: $motifAnnulation, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $LignesVenteTable extends LignesVente
    with TableInfo<$LignesVenteTable, LigneVente> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LignesVenteTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    clientDefault: nouvelId,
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
    clientDefault: DateTime.now,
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
    clientDefault: DateTime.now,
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
  static const VerificationMeta _syncedMeta = const VerificationMeta('synced');
  @override
  late final GeneratedColumn<bool> synced = GeneratedColumn<bool>(
    'synced',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("synced" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _venteIdMeta = const VerificationMeta(
    'venteId',
  );
  @override
  late final GeneratedColumn<String> venteId = GeneratedColumn<String>(
    'vente_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES ventes (id)',
    ),
  );
  static const VerificationMeta _produitIdMeta = const VerificationMeta(
    'produitId',
  );
  @override
  late final GeneratedColumn<String> produitId = GeneratedColumn<String>(
    'produit_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES produits (id)',
    ),
  );
  static const VerificationMeta _lotIdMeta = const VerificationMeta('lotId');
  @override
  late final GeneratedColumn<String> lotId = GeneratedColumn<String>(
    'lot_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES lots (id)',
    ),
  );
  static const VerificationMeta _quantiteUnitesMeta = const VerificationMeta(
    'quantiteUnites',
  );
  @override
  late final GeneratedColumn<int> quantiteUnites = GeneratedColumn<int>(
    'quantite_unites',
    aliasedName,
    false,
    check: () => ComparableExpr(quantiteUnites).isBiggerThanValue(0),
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<UniteVente, String> mode =
      GeneratedColumn<String>(
        'mode',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<UniteVente>($LignesVenteTable.$convertermode);
  static const VerificationMeta _prixUnitaireMeta = const VerificationMeta(
    'prixUnitaire',
  );
  @override
  late final GeneratedColumn<int> prixUnitaire = GeneratedColumn<int>(
    'prix_unitaire',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _totalLigneMeta = const VerificationMeta(
    'totalLigne',
  );
  @override
  late final GeneratedColumn<int> totalLigne = GeneratedColumn<int>(
    'total_ligne',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _prixAchatUnitaireMeta = const VerificationMeta(
    'prixAchatUnitaire',
  );
  @override
  late final GeneratedColumn<int> prixAchatUnitaire = GeneratedColumn<int>(
    'prix_achat_unitaire',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    createdAt,
    updatedAt,
    deleted,
    synced,
    venteId,
    produitId,
    lotId,
    quantiteUnites,
    mode,
    prixUnitaire,
    totalLigne,
    prixAchatUnitaire,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'lignes_vente';
  @override
  VerificationContext validateIntegrity(
    Insertable<LigneVente> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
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
    if (data.containsKey('deleted')) {
      context.handle(
        _deletedMeta,
        deleted.isAcceptableOrUnknown(data['deleted']!, _deletedMeta),
      );
    }
    if (data.containsKey('synced')) {
      context.handle(
        _syncedMeta,
        synced.isAcceptableOrUnknown(data['synced']!, _syncedMeta),
      );
    }
    if (data.containsKey('vente_id')) {
      context.handle(
        _venteIdMeta,
        venteId.isAcceptableOrUnknown(data['vente_id']!, _venteIdMeta),
      );
    } else if (isInserting) {
      context.missing(_venteIdMeta);
    }
    if (data.containsKey('produit_id')) {
      context.handle(
        _produitIdMeta,
        produitId.isAcceptableOrUnknown(data['produit_id']!, _produitIdMeta),
      );
    } else if (isInserting) {
      context.missing(_produitIdMeta);
    }
    if (data.containsKey('lot_id')) {
      context.handle(
        _lotIdMeta,
        lotId.isAcceptableOrUnknown(data['lot_id']!, _lotIdMeta),
      );
    } else if (isInserting) {
      context.missing(_lotIdMeta);
    }
    if (data.containsKey('quantite_unites')) {
      context.handle(
        _quantiteUnitesMeta,
        quantiteUnites.isAcceptableOrUnknown(
          data['quantite_unites']!,
          _quantiteUnitesMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_quantiteUnitesMeta);
    }
    if (data.containsKey('prix_unitaire')) {
      context.handle(
        _prixUnitaireMeta,
        prixUnitaire.isAcceptableOrUnknown(
          data['prix_unitaire']!,
          _prixUnitaireMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_prixUnitaireMeta);
    }
    if (data.containsKey('total_ligne')) {
      context.handle(
        _totalLigneMeta,
        totalLigne.isAcceptableOrUnknown(data['total_ligne']!, _totalLigneMeta),
      );
    } else if (isInserting) {
      context.missing(_totalLigneMeta);
    }
    if (data.containsKey('prix_achat_unitaire')) {
      context.handle(
        _prixAchatUnitaireMeta,
        prixAchatUnitaire.isAcceptableOrUnknown(
          data['prix_achat_unitaire']!,
          _prixAchatUnitaireMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_prixAchatUnitaireMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  LigneVente map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LigneVente(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      deleted: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}deleted'],
      )!,
      synced: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}synced'],
      )!,
      venteId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}vente_id'],
      )!,
      produitId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}produit_id'],
      )!,
      lotId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}lot_id'],
      )!,
      quantiteUnites: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}quantite_unites'],
      )!,
      mode: $LignesVenteTable.$convertermode.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}mode'],
        )!,
      ),
      prixUnitaire: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}prix_unitaire'],
      )!,
      totalLigne: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}total_ligne'],
      )!,
      prixAchatUnitaire: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}prix_achat_unitaire'],
      )!,
    );
  }

  @override
  $LignesVenteTable createAlias(String alias) {
    return $LignesVenteTable(attachedDatabase, alias);
  }

  static TypeConverter<UniteVente, String> $convertermode =
      const CodeEnumConverter(UniteVente.values);
}

class LigneVente extends DataClass implements Insertable<LigneVente> {
  final String id;
  final DateTime createdAt;
  final DateTime updatedAt;
  final bool deleted;
  final bool synced;
  final String venteId;
  final String produitId;
  final String lotId;

  /// Quantité sortie du lot, en unités de base.
  final int quantiteUnites;
  final UniteVente mode;

  /// Prix d'une boîte (mode boîte) ou d'une unité (mode détail),
  /// en centimes de la devise de la vente.
  final int prixUnitaire;

  /// Montant de la ligne en centimes (ajout : évite les arrondis quand une
  /// boîte est répartie sur plusieurs lots).
  final int totalLigne;

  /// Prix d'achat d'une unité de base, copié du lot (calcul du bénéfice).
  final int prixAchatUnitaire;
  const LigneVente({
    required this.id,
    required this.createdAt,
    required this.updatedAt,
    required this.deleted,
    required this.synced,
    required this.venteId,
    required this.produitId,
    required this.lotId,
    required this.quantiteUnites,
    required this.mode,
    required this.prixUnitaire,
    required this.totalLigne,
    required this.prixAchatUnitaire,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    map['deleted'] = Variable<bool>(deleted);
    map['synced'] = Variable<bool>(synced);
    map['vente_id'] = Variable<String>(venteId);
    map['produit_id'] = Variable<String>(produitId);
    map['lot_id'] = Variable<String>(lotId);
    map['quantite_unites'] = Variable<int>(quantiteUnites);
    {
      map['mode'] = Variable<String>(
        $LignesVenteTable.$convertermode.toSql(mode),
      );
    }
    map['prix_unitaire'] = Variable<int>(prixUnitaire);
    map['total_ligne'] = Variable<int>(totalLigne);
    map['prix_achat_unitaire'] = Variable<int>(prixAchatUnitaire);
    return map;
  }

  LignesVenteCompanion toCompanion(bool nullToAbsent) {
    return LignesVenteCompanion(
      id: Value(id),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      deleted: Value(deleted),
      synced: Value(synced),
      venteId: Value(venteId),
      produitId: Value(produitId),
      lotId: Value(lotId),
      quantiteUnites: Value(quantiteUnites),
      mode: Value(mode),
      prixUnitaire: Value(prixUnitaire),
      totalLigne: Value(totalLigne),
      prixAchatUnitaire: Value(prixAchatUnitaire),
    );
  }

  factory LigneVente.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LigneVente(
      id: serializer.fromJson<String>(json['id']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      deleted: serializer.fromJson<bool>(json['deleted']),
      synced: serializer.fromJson<bool>(json['synced']),
      venteId: serializer.fromJson<String>(json['venteId']),
      produitId: serializer.fromJson<String>(json['produitId']),
      lotId: serializer.fromJson<String>(json['lotId']),
      quantiteUnites: serializer.fromJson<int>(json['quantiteUnites']),
      mode: serializer.fromJson<UniteVente>(json['mode']),
      prixUnitaire: serializer.fromJson<int>(json['prixUnitaire']),
      totalLigne: serializer.fromJson<int>(json['totalLigne']),
      prixAchatUnitaire: serializer.fromJson<int>(json['prixAchatUnitaire']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'deleted': serializer.toJson<bool>(deleted),
      'synced': serializer.toJson<bool>(synced),
      'venteId': serializer.toJson<String>(venteId),
      'produitId': serializer.toJson<String>(produitId),
      'lotId': serializer.toJson<String>(lotId),
      'quantiteUnites': serializer.toJson<int>(quantiteUnites),
      'mode': serializer.toJson<UniteVente>(mode),
      'prixUnitaire': serializer.toJson<int>(prixUnitaire),
      'totalLigne': serializer.toJson<int>(totalLigne),
      'prixAchatUnitaire': serializer.toJson<int>(prixAchatUnitaire),
    };
  }

  LigneVente copyWith({
    String? id,
    DateTime? createdAt,
    DateTime? updatedAt,
    bool? deleted,
    bool? synced,
    String? venteId,
    String? produitId,
    String? lotId,
    int? quantiteUnites,
    UniteVente? mode,
    int? prixUnitaire,
    int? totalLigne,
    int? prixAchatUnitaire,
  }) => LigneVente(
    id: id ?? this.id,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    deleted: deleted ?? this.deleted,
    synced: synced ?? this.synced,
    venteId: venteId ?? this.venteId,
    produitId: produitId ?? this.produitId,
    lotId: lotId ?? this.lotId,
    quantiteUnites: quantiteUnites ?? this.quantiteUnites,
    mode: mode ?? this.mode,
    prixUnitaire: prixUnitaire ?? this.prixUnitaire,
    totalLigne: totalLigne ?? this.totalLigne,
    prixAchatUnitaire: prixAchatUnitaire ?? this.prixAchatUnitaire,
  );
  LigneVente copyWithCompanion(LignesVenteCompanion data) {
    return LigneVente(
      id: data.id.present ? data.id.value : this.id,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deleted: data.deleted.present ? data.deleted.value : this.deleted,
      synced: data.synced.present ? data.synced.value : this.synced,
      venteId: data.venteId.present ? data.venteId.value : this.venteId,
      produitId: data.produitId.present ? data.produitId.value : this.produitId,
      lotId: data.lotId.present ? data.lotId.value : this.lotId,
      quantiteUnites: data.quantiteUnites.present
          ? data.quantiteUnites.value
          : this.quantiteUnites,
      mode: data.mode.present ? data.mode.value : this.mode,
      prixUnitaire: data.prixUnitaire.present
          ? data.prixUnitaire.value
          : this.prixUnitaire,
      totalLigne: data.totalLigne.present
          ? data.totalLigne.value
          : this.totalLigne,
      prixAchatUnitaire: data.prixAchatUnitaire.present
          ? data.prixAchatUnitaire.value
          : this.prixAchatUnitaire,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LigneVente(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deleted: $deleted, ')
          ..write('synced: $synced, ')
          ..write('venteId: $venteId, ')
          ..write('produitId: $produitId, ')
          ..write('lotId: $lotId, ')
          ..write('quantiteUnites: $quantiteUnites, ')
          ..write('mode: $mode, ')
          ..write('prixUnitaire: $prixUnitaire, ')
          ..write('totalLigne: $totalLigne, ')
          ..write('prixAchatUnitaire: $prixAchatUnitaire')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    createdAt,
    updatedAt,
    deleted,
    synced,
    venteId,
    produitId,
    lotId,
    quantiteUnites,
    mode,
    prixUnitaire,
    totalLigne,
    prixAchatUnitaire,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LigneVente &&
          other.id == this.id &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.deleted == this.deleted &&
          other.synced == this.synced &&
          other.venteId == this.venteId &&
          other.produitId == this.produitId &&
          other.lotId == this.lotId &&
          other.quantiteUnites == this.quantiteUnites &&
          other.mode == this.mode &&
          other.prixUnitaire == this.prixUnitaire &&
          other.totalLigne == this.totalLigne &&
          other.prixAchatUnitaire == this.prixAchatUnitaire);
}

class LignesVenteCompanion extends UpdateCompanion<LigneVente> {
  final Value<String> id;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<bool> deleted;
  final Value<bool> synced;
  final Value<String> venteId;
  final Value<String> produitId;
  final Value<String> lotId;
  final Value<int> quantiteUnites;
  final Value<UniteVente> mode;
  final Value<int> prixUnitaire;
  final Value<int> totalLigne;
  final Value<int> prixAchatUnitaire;
  final Value<int> rowid;
  const LignesVenteCompanion({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deleted = const Value.absent(),
    this.synced = const Value.absent(),
    this.venteId = const Value.absent(),
    this.produitId = const Value.absent(),
    this.lotId = const Value.absent(),
    this.quantiteUnites = const Value.absent(),
    this.mode = const Value.absent(),
    this.prixUnitaire = const Value.absent(),
    this.totalLigne = const Value.absent(),
    this.prixAchatUnitaire = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  LignesVenteCompanion.insert({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deleted = const Value.absent(),
    this.synced = const Value.absent(),
    required String venteId,
    required String produitId,
    required String lotId,
    required int quantiteUnites,
    required UniteVente mode,
    required int prixUnitaire,
    required int totalLigne,
    required int prixAchatUnitaire,
    this.rowid = const Value.absent(),
  }) : venteId = Value(venteId),
       produitId = Value(produitId),
       lotId = Value(lotId),
       quantiteUnites = Value(quantiteUnites),
       mode = Value(mode),
       prixUnitaire = Value(prixUnitaire),
       totalLigne = Value(totalLigne),
       prixAchatUnitaire = Value(prixAchatUnitaire);
  static Insertable<LigneVente> custom({
    Expression<String>? id,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<bool>? deleted,
    Expression<bool>? synced,
    Expression<String>? venteId,
    Expression<String>? produitId,
    Expression<String>? lotId,
    Expression<int>? quantiteUnites,
    Expression<String>? mode,
    Expression<int>? prixUnitaire,
    Expression<int>? totalLigne,
    Expression<int>? prixAchatUnitaire,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deleted != null) 'deleted': deleted,
      if (synced != null) 'synced': synced,
      if (venteId != null) 'vente_id': venteId,
      if (produitId != null) 'produit_id': produitId,
      if (lotId != null) 'lot_id': lotId,
      if (quantiteUnites != null) 'quantite_unites': quantiteUnites,
      if (mode != null) 'mode': mode,
      if (prixUnitaire != null) 'prix_unitaire': prixUnitaire,
      if (totalLigne != null) 'total_ligne': totalLigne,
      if (prixAchatUnitaire != null) 'prix_achat_unitaire': prixAchatUnitaire,
      if (rowid != null) 'rowid': rowid,
    });
  }

  LignesVenteCompanion copyWith({
    Value<String>? id,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<bool>? deleted,
    Value<bool>? synced,
    Value<String>? venteId,
    Value<String>? produitId,
    Value<String>? lotId,
    Value<int>? quantiteUnites,
    Value<UniteVente>? mode,
    Value<int>? prixUnitaire,
    Value<int>? totalLigne,
    Value<int>? prixAchatUnitaire,
    Value<int>? rowid,
  }) {
    return LignesVenteCompanion(
      id: id ?? this.id,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deleted: deleted ?? this.deleted,
      synced: synced ?? this.synced,
      venteId: venteId ?? this.venteId,
      produitId: produitId ?? this.produitId,
      lotId: lotId ?? this.lotId,
      quantiteUnites: quantiteUnites ?? this.quantiteUnites,
      mode: mode ?? this.mode,
      prixUnitaire: prixUnitaire ?? this.prixUnitaire,
      totalLigne: totalLigne ?? this.totalLigne,
      prixAchatUnitaire: prixAchatUnitaire ?? this.prixAchatUnitaire,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (deleted.present) {
      map['deleted'] = Variable<bool>(deleted.value);
    }
    if (synced.present) {
      map['synced'] = Variable<bool>(synced.value);
    }
    if (venteId.present) {
      map['vente_id'] = Variable<String>(venteId.value);
    }
    if (produitId.present) {
      map['produit_id'] = Variable<String>(produitId.value);
    }
    if (lotId.present) {
      map['lot_id'] = Variable<String>(lotId.value);
    }
    if (quantiteUnites.present) {
      map['quantite_unites'] = Variable<int>(quantiteUnites.value);
    }
    if (mode.present) {
      map['mode'] = Variable<String>(
        $LignesVenteTable.$convertermode.toSql(mode.value),
      );
    }
    if (prixUnitaire.present) {
      map['prix_unitaire'] = Variable<int>(prixUnitaire.value);
    }
    if (totalLigne.present) {
      map['total_ligne'] = Variable<int>(totalLigne.value);
    }
    if (prixAchatUnitaire.present) {
      map['prix_achat_unitaire'] = Variable<int>(prixAchatUnitaire.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LignesVenteCompanion(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deleted: $deleted, ')
          ..write('synced: $synced, ')
          ..write('venteId: $venteId, ')
          ..write('produitId: $produitId, ')
          ..write('lotId: $lotId, ')
          ..write('quantiteUnites: $quantiteUnites, ')
          ..write('mode: $mode, ')
          ..write('prixUnitaire: $prixUnitaire, ')
          ..write('totalLigne: $totalLigne, ')
          ..write('prixAchatUnitaire: $prixAchatUnitaire, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $DettesTable extends Dettes with TableInfo<$DettesTable, Dette> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DettesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    clientDefault: nouvelId,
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
    clientDefault: DateTime.now,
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
    clientDefault: DateTime.now,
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
  static const VerificationMeta _syncedMeta = const VerificationMeta('synced');
  @override
  late final GeneratedColumn<bool> synced = GeneratedColumn<bool>(
    'synced',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("synced" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _clientIdMeta = const VerificationMeta(
    'clientId',
  );
  @override
  late final GeneratedColumn<String> clientId = GeneratedColumn<String>(
    'client_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES clients (id)',
    ),
  );
  static const VerificationMeta _venteIdMeta = const VerificationMeta(
    'venteId',
  );
  @override
  late final GeneratedColumn<String> venteId = GeneratedColumn<String>(
    'vente_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES ventes (id)',
    ),
  );
  static const VerificationMeta _montantMeta = const VerificationMeta(
    'montant',
  );
  @override
  late final GeneratedColumn<int> montant = GeneratedColumn<int>(
    'montant',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _montantPayeMeta = const VerificationMeta(
    'montantPaye',
  );
  @override
  late final GeneratedColumn<int> montantPaye = GeneratedColumn<int>(
    'montant_paye',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  @override
  late final GeneratedColumnWithTypeConverter<Devise, String> devise =
      GeneratedColumn<String>(
        'devise',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<Devise>($DettesTable.$converterdevise);
  @override
  late final GeneratedColumnWithTypeConverter<StatutDette, String> statut =
      GeneratedColumn<String>(
        'statut',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: const Constant('en_cours'),
      ).withConverter<StatutDette>($DettesTable.$converterstatut);
  @override
  List<GeneratedColumn> get $columns => [
    id,
    createdAt,
    updatedAt,
    deleted,
    synced,
    clientId,
    venteId,
    montant,
    montantPaye,
    devise,
    statut,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'dettes';
  @override
  VerificationContext validateIntegrity(
    Insertable<Dette> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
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
    if (data.containsKey('deleted')) {
      context.handle(
        _deletedMeta,
        deleted.isAcceptableOrUnknown(data['deleted']!, _deletedMeta),
      );
    }
    if (data.containsKey('synced')) {
      context.handle(
        _syncedMeta,
        synced.isAcceptableOrUnknown(data['synced']!, _syncedMeta),
      );
    }
    if (data.containsKey('client_id')) {
      context.handle(
        _clientIdMeta,
        clientId.isAcceptableOrUnknown(data['client_id']!, _clientIdMeta),
      );
    } else if (isInserting) {
      context.missing(_clientIdMeta);
    }
    if (data.containsKey('vente_id')) {
      context.handle(
        _venteIdMeta,
        venteId.isAcceptableOrUnknown(data['vente_id']!, _venteIdMeta),
      );
    }
    if (data.containsKey('montant')) {
      context.handle(
        _montantMeta,
        montant.isAcceptableOrUnknown(data['montant']!, _montantMeta),
      );
    } else if (isInserting) {
      context.missing(_montantMeta);
    }
    if (data.containsKey('montant_paye')) {
      context.handle(
        _montantPayeMeta,
        montantPaye.isAcceptableOrUnknown(
          data['montant_paye']!,
          _montantPayeMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Dette map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Dette(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      deleted: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}deleted'],
      )!,
      synced: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}synced'],
      )!,
      clientId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}client_id'],
      )!,
      venteId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}vente_id'],
      ),
      montant: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}montant'],
      )!,
      montantPaye: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}montant_paye'],
      )!,
      devise: $DettesTable.$converterdevise.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}devise'],
        )!,
      ),
      statut: $DettesTable.$converterstatut.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}statut'],
        )!,
      ),
    );
  }

  @override
  $DettesTable createAlias(String alias) {
    return $DettesTable(attachedDatabase, alias);
  }

  static TypeConverter<Devise, String> $converterdevise =
      const CodeEnumConverter(Devise.values);
  static TypeConverter<StatutDette, String> $converterstatut =
      const CodeEnumConverter(StatutDette.values);
}

class Dette extends DataClass implements Insertable<Dette> {
  final String id;
  final DateTime createdAt;
  final DateTime updatedAt;
  final bool deleted;
  final bool synced;
  final String clientId;
  final String? venteId;
  final int montant;
  final int montantPaye;
  final Devise devise;
  final StatutDette statut;
  const Dette({
    required this.id,
    required this.createdAt,
    required this.updatedAt,
    required this.deleted,
    required this.synced,
    required this.clientId,
    this.venteId,
    required this.montant,
    required this.montantPaye,
    required this.devise,
    required this.statut,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    map['deleted'] = Variable<bool>(deleted);
    map['synced'] = Variable<bool>(synced);
    map['client_id'] = Variable<String>(clientId);
    if (!nullToAbsent || venteId != null) {
      map['vente_id'] = Variable<String>(venteId);
    }
    map['montant'] = Variable<int>(montant);
    map['montant_paye'] = Variable<int>(montantPaye);
    {
      map['devise'] = Variable<String>(
        $DettesTable.$converterdevise.toSql(devise),
      );
    }
    {
      map['statut'] = Variable<String>(
        $DettesTable.$converterstatut.toSql(statut),
      );
    }
    return map;
  }

  DettesCompanion toCompanion(bool nullToAbsent) {
    return DettesCompanion(
      id: Value(id),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      deleted: Value(deleted),
      synced: Value(synced),
      clientId: Value(clientId),
      venteId: venteId == null && nullToAbsent
          ? const Value.absent()
          : Value(venteId),
      montant: Value(montant),
      montantPaye: Value(montantPaye),
      devise: Value(devise),
      statut: Value(statut),
    );
  }

  factory Dette.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Dette(
      id: serializer.fromJson<String>(json['id']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      deleted: serializer.fromJson<bool>(json['deleted']),
      synced: serializer.fromJson<bool>(json['synced']),
      clientId: serializer.fromJson<String>(json['clientId']),
      venteId: serializer.fromJson<String?>(json['venteId']),
      montant: serializer.fromJson<int>(json['montant']),
      montantPaye: serializer.fromJson<int>(json['montantPaye']),
      devise: serializer.fromJson<Devise>(json['devise']),
      statut: serializer.fromJson<StatutDette>(json['statut']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'deleted': serializer.toJson<bool>(deleted),
      'synced': serializer.toJson<bool>(synced),
      'clientId': serializer.toJson<String>(clientId),
      'venteId': serializer.toJson<String?>(venteId),
      'montant': serializer.toJson<int>(montant),
      'montantPaye': serializer.toJson<int>(montantPaye),
      'devise': serializer.toJson<Devise>(devise),
      'statut': serializer.toJson<StatutDette>(statut),
    };
  }

  Dette copyWith({
    String? id,
    DateTime? createdAt,
    DateTime? updatedAt,
    bool? deleted,
    bool? synced,
    String? clientId,
    Value<String?> venteId = const Value.absent(),
    int? montant,
    int? montantPaye,
    Devise? devise,
    StatutDette? statut,
  }) => Dette(
    id: id ?? this.id,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    deleted: deleted ?? this.deleted,
    synced: synced ?? this.synced,
    clientId: clientId ?? this.clientId,
    venteId: venteId.present ? venteId.value : this.venteId,
    montant: montant ?? this.montant,
    montantPaye: montantPaye ?? this.montantPaye,
    devise: devise ?? this.devise,
    statut: statut ?? this.statut,
  );
  Dette copyWithCompanion(DettesCompanion data) {
    return Dette(
      id: data.id.present ? data.id.value : this.id,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deleted: data.deleted.present ? data.deleted.value : this.deleted,
      synced: data.synced.present ? data.synced.value : this.synced,
      clientId: data.clientId.present ? data.clientId.value : this.clientId,
      venteId: data.venteId.present ? data.venteId.value : this.venteId,
      montant: data.montant.present ? data.montant.value : this.montant,
      montantPaye: data.montantPaye.present
          ? data.montantPaye.value
          : this.montantPaye,
      devise: data.devise.present ? data.devise.value : this.devise,
      statut: data.statut.present ? data.statut.value : this.statut,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Dette(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deleted: $deleted, ')
          ..write('synced: $synced, ')
          ..write('clientId: $clientId, ')
          ..write('venteId: $venteId, ')
          ..write('montant: $montant, ')
          ..write('montantPaye: $montantPaye, ')
          ..write('devise: $devise, ')
          ..write('statut: $statut')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    createdAt,
    updatedAt,
    deleted,
    synced,
    clientId,
    venteId,
    montant,
    montantPaye,
    devise,
    statut,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Dette &&
          other.id == this.id &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.deleted == this.deleted &&
          other.synced == this.synced &&
          other.clientId == this.clientId &&
          other.venteId == this.venteId &&
          other.montant == this.montant &&
          other.montantPaye == this.montantPaye &&
          other.devise == this.devise &&
          other.statut == this.statut);
}

class DettesCompanion extends UpdateCompanion<Dette> {
  final Value<String> id;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<bool> deleted;
  final Value<bool> synced;
  final Value<String> clientId;
  final Value<String?> venteId;
  final Value<int> montant;
  final Value<int> montantPaye;
  final Value<Devise> devise;
  final Value<StatutDette> statut;
  final Value<int> rowid;
  const DettesCompanion({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deleted = const Value.absent(),
    this.synced = const Value.absent(),
    this.clientId = const Value.absent(),
    this.venteId = const Value.absent(),
    this.montant = const Value.absent(),
    this.montantPaye = const Value.absent(),
    this.devise = const Value.absent(),
    this.statut = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  DettesCompanion.insert({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deleted = const Value.absent(),
    this.synced = const Value.absent(),
    required String clientId,
    this.venteId = const Value.absent(),
    required int montant,
    this.montantPaye = const Value.absent(),
    required Devise devise,
    this.statut = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : clientId = Value(clientId),
       montant = Value(montant),
       devise = Value(devise);
  static Insertable<Dette> custom({
    Expression<String>? id,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<bool>? deleted,
    Expression<bool>? synced,
    Expression<String>? clientId,
    Expression<String>? venteId,
    Expression<int>? montant,
    Expression<int>? montantPaye,
    Expression<String>? devise,
    Expression<String>? statut,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deleted != null) 'deleted': deleted,
      if (synced != null) 'synced': synced,
      if (clientId != null) 'client_id': clientId,
      if (venteId != null) 'vente_id': venteId,
      if (montant != null) 'montant': montant,
      if (montantPaye != null) 'montant_paye': montantPaye,
      if (devise != null) 'devise': devise,
      if (statut != null) 'statut': statut,
      if (rowid != null) 'rowid': rowid,
    });
  }

  DettesCompanion copyWith({
    Value<String>? id,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<bool>? deleted,
    Value<bool>? synced,
    Value<String>? clientId,
    Value<String?>? venteId,
    Value<int>? montant,
    Value<int>? montantPaye,
    Value<Devise>? devise,
    Value<StatutDette>? statut,
    Value<int>? rowid,
  }) {
    return DettesCompanion(
      id: id ?? this.id,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deleted: deleted ?? this.deleted,
      synced: synced ?? this.synced,
      clientId: clientId ?? this.clientId,
      venteId: venteId ?? this.venteId,
      montant: montant ?? this.montant,
      montantPaye: montantPaye ?? this.montantPaye,
      devise: devise ?? this.devise,
      statut: statut ?? this.statut,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (deleted.present) {
      map['deleted'] = Variable<bool>(deleted.value);
    }
    if (synced.present) {
      map['synced'] = Variable<bool>(synced.value);
    }
    if (clientId.present) {
      map['client_id'] = Variable<String>(clientId.value);
    }
    if (venteId.present) {
      map['vente_id'] = Variable<String>(venteId.value);
    }
    if (montant.present) {
      map['montant'] = Variable<int>(montant.value);
    }
    if (montantPaye.present) {
      map['montant_paye'] = Variable<int>(montantPaye.value);
    }
    if (devise.present) {
      map['devise'] = Variable<String>(
        $DettesTable.$converterdevise.toSql(devise.value),
      );
    }
    if (statut.present) {
      map['statut'] = Variable<String>(
        $DettesTable.$converterstatut.toSql(statut.value),
      );
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DettesCompanion(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deleted: $deleted, ')
          ..write('synced: $synced, ')
          ..write('clientId: $clientId, ')
          ..write('venteId: $venteId, ')
          ..write('montant: $montant, ')
          ..write('montantPaye: $montantPaye, ')
          ..write('devise: $devise, ')
          ..write('statut: $statut, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $PaiementsDetteTable extends PaiementsDette
    with TableInfo<$PaiementsDetteTable, PaiementDette> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PaiementsDetteTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    clientDefault: nouvelId,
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
    clientDefault: DateTime.now,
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
    clientDefault: DateTime.now,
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
  static const VerificationMeta _syncedMeta = const VerificationMeta('synced');
  @override
  late final GeneratedColumn<bool> synced = GeneratedColumn<bool>(
    'synced',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("synced" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _detteIdMeta = const VerificationMeta(
    'detteId',
  );
  @override
  late final GeneratedColumn<String> detteId = GeneratedColumn<String>(
    'dette_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES dettes (id)',
    ),
  );
  static const VerificationMeta _montantMeta = const VerificationMeta(
    'montant',
  );
  @override
  late final GeneratedColumn<int> montant = GeneratedColumn<int>(
    'montant',
    aliasedName,
    false,
    check: () => ComparableExpr(montant).isBiggerThanValue(0),
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _dateMeta = const VerificationMeta('date');
  @override
  late final GeneratedColumn<DateTime> date = GeneratedColumn<DateTime>(
    'date',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    clientDefault: DateTime.now,
  );
  @override
  late final GeneratedColumnWithTypeConverter<ModePaiement, String>
  modePaiement = GeneratedColumn<String>(
    'mode_paiement',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('especes'),
  ).withConverter<ModePaiement>($PaiementsDetteTable.$convertermodePaiement);
  static const VerificationMeta _referencePaiementMeta = const VerificationMeta(
    'referencePaiement',
  );
  @override
  late final GeneratedColumn<String> referencePaiement =
      GeneratedColumn<String>(
        'reference_paiement',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _utilisateurIdMeta = const VerificationMeta(
    'utilisateurId',
  );
  @override
  late final GeneratedColumn<String> utilisateurId = GeneratedColumn<String>(
    'utilisateur_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES utilisateurs (id)',
    ),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    createdAt,
    updatedAt,
    deleted,
    synced,
    detteId,
    montant,
    date,
    modePaiement,
    referencePaiement,
    utilisateurId,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'paiements_dette';
  @override
  VerificationContext validateIntegrity(
    Insertable<PaiementDette> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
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
    if (data.containsKey('deleted')) {
      context.handle(
        _deletedMeta,
        deleted.isAcceptableOrUnknown(data['deleted']!, _deletedMeta),
      );
    }
    if (data.containsKey('synced')) {
      context.handle(
        _syncedMeta,
        synced.isAcceptableOrUnknown(data['synced']!, _syncedMeta),
      );
    }
    if (data.containsKey('dette_id')) {
      context.handle(
        _detteIdMeta,
        detteId.isAcceptableOrUnknown(data['dette_id']!, _detteIdMeta),
      );
    } else if (isInserting) {
      context.missing(_detteIdMeta);
    }
    if (data.containsKey('montant')) {
      context.handle(
        _montantMeta,
        montant.isAcceptableOrUnknown(data['montant']!, _montantMeta),
      );
    } else if (isInserting) {
      context.missing(_montantMeta);
    }
    if (data.containsKey('date')) {
      context.handle(
        _dateMeta,
        date.isAcceptableOrUnknown(data['date']!, _dateMeta),
      );
    }
    if (data.containsKey('reference_paiement')) {
      context.handle(
        _referencePaiementMeta,
        referencePaiement.isAcceptableOrUnknown(
          data['reference_paiement']!,
          _referencePaiementMeta,
        ),
      );
    }
    if (data.containsKey('utilisateur_id')) {
      context.handle(
        _utilisateurIdMeta,
        utilisateurId.isAcceptableOrUnknown(
          data['utilisateur_id']!,
          _utilisateurIdMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  PaiementDette map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PaiementDette(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      deleted: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}deleted'],
      )!,
      synced: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}synced'],
      )!,
      detteId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}dette_id'],
      )!,
      montant: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}montant'],
      )!,
      date: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}date'],
      )!,
      modePaiement: $PaiementsDetteTable.$convertermodePaiement.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}mode_paiement'],
        )!,
      ),
      referencePaiement: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}reference_paiement'],
      ),
      utilisateurId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}utilisateur_id'],
      ),
    );
  }

  @override
  $PaiementsDetteTable createAlias(String alias) {
    return $PaiementsDetteTable(attachedDatabase, alias);
  }

  static TypeConverter<ModePaiement, String> $convertermodePaiement =
      const CodeEnumConverter(ModePaiement.values);
}

class PaiementDette extends DataClass implements Insertable<PaiementDette> {
  final String id;
  final DateTime createdAt;
  final DateTime updatedAt;
  final bool deleted;
  final bool synced;
  final String detteId;
  final int montant;
  final DateTime date;
  final ModePaiement modePaiement;
  final String? referencePaiement;
  final String? utilisateurId;
  const PaiementDette({
    required this.id,
    required this.createdAt,
    required this.updatedAt,
    required this.deleted,
    required this.synced,
    required this.detteId,
    required this.montant,
    required this.date,
    required this.modePaiement,
    this.referencePaiement,
    this.utilisateurId,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    map['deleted'] = Variable<bool>(deleted);
    map['synced'] = Variable<bool>(synced);
    map['dette_id'] = Variable<String>(detteId);
    map['montant'] = Variable<int>(montant);
    map['date'] = Variable<DateTime>(date);
    {
      map['mode_paiement'] = Variable<String>(
        $PaiementsDetteTable.$convertermodePaiement.toSql(modePaiement),
      );
    }
    if (!nullToAbsent || referencePaiement != null) {
      map['reference_paiement'] = Variable<String>(referencePaiement);
    }
    if (!nullToAbsent || utilisateurId != null) {
      map['utilisateur_id'] = Variable<String>(utilisateurId);
    }
    return map;
  }

  PaiementsDetteCompanion toCompanion(bool nullToAbsent) {
    return PaiementsDetteCompanion(
      id: Value(id),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      deleted: Value(deleted),
      synced: Value(synced),
      detteId: Value(detteId),
      montant: Value(montant),
      date: Value(date),
      modePaiement: Value(modePaiement),
      referencePaiement: referencePaiement == null && nullToAbsent
          ? const Value.absent()
          : Value(referencePaiement),
      utilisateurId: utilisateurId == null && nullToAbsent
          ? const Value.absent()
          : Value(utilisateurId),
    );
  }

  factory PaiementDette.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PaiementDette(
      id: serializer.fromJson<String>(json['id']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      deleted: serializer.fromJson<bool>(json['deleted']),
      synced: serializer.fromJson<bool>(json['synced']),
      detteId: serializer.fromJson<String>(json['detteId']),
      montant: serializer.fromJson<int>(json['montant']),
      date: serializer.fromJson<DateTime>(json['date']),
      modePaiement: serializer.fromJson<ModePaiement>(json['modePaiement']),
      referencePaiement: serializer.fromJson<String?>(
        json['referencePaiement'],
      ),
      utilisateurId: serializer.fromJson<String?>(json['utilisateurId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'deleted': serializer.toJson<bool>(deleted),
      'synced': serializer.toJson<bool>(synced),
      'detteId': serializer.toJson<String>(detteId),
      'montant': serializer.toJson<int>(montant),
      'date': serializer.toJson<DateTime>(date),
      'modePaiement': serializer.toJson<ModePaiement>(modePaiement),
      'referencePaiement': serializer.toJson<String?>(referencePaiement),
      'utilisateurId': serializer.toJson<String?>(utilisateurId),
    };
  }

  PaiementDette copyWith({
    String? id,
    DateTime? createdAt,
    DateTime? updatedAt,
    bool? deleted,
    bool? synced,
    String? detteId,
    int? montant,
    DateTime? date,
    ModePaiement? modePaiement,
    Value<String?> referencePaiement = const Value.absent(),
    Value<String?> utilisateurId = const Value.absent(),
  }) => PaiementDette(
    id: id ?? this.id,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    deleted: deleted ?? this.deleted,
    synced: synced ?? this.synced,
    detteId: detteId ?? this.detteId,
    montant: montant ?? this.montant,
    date: date ?? this.date,
    modePaiement: modePaiement ?? this.modePaiement,
    referencePaiement: referencePaiement.present
        ? referencePaiement.value
        : this.referencePaiement,
    utilisateurId: utilisateurId.present
        ? utilisateurId.value
        : this.utilisateurId,
  );
  PaiementDette copyWithCompanion(PaiementsDetteCompanion data) {
    return PaiementDette(
      id: data.id.present ? data.id.value : this.id,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deleted: data.deleted.present ? data.deleted.value : this.deleted,
      synced: data.synced.present ? data.synced.value : this.synced,
      detteId: data.detteId.present ? data.detteId.value : this.detteId,
      montant: data.montant.present ? data.montant.value : this.montant,
      date: data.date.present ? data.date.value : this.date,
      modePaiement: data.modePaiement.present
          ? data.modePaiement.value
          : this.modePaiement,
      referencePaiement: data.referencePaiement.present
          ? data.referencePaiement.value
          : this.referencePaiement,
      utilisateurId: data.utilisateurId.present
          ? data.utilisateurId.value
          : this.utilisateurId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PaiementDette(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deleted: $deleted, ')
          ..write('synced: $synced, ')
          ..write('detteId: $detteId, ')
          ..write('montant: $montant, ')
          ..write('date: $date, ')
          ..write('modePaiement: $modePaiement, ')
          ..write('referencePaiement: $referencePaiement, ')
          ..write('utilisateurId: $utilisateurId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    createdAt,
    updatedAt,
    deleted,
    synced,
    detteId,
    montant,
    date,
    modePaiement,
    referencePaiement,
    utilisateurId,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PaiementDette &&
          other.id == this.id &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.deleted == this.deleted &&
          other.synced == this.synced &&
          other.detteId == this.detteId &&
          other.montant == this.montant &&
          other.date == this.date &&
          other.modePaiement == this.modePaiement &&
          other.referencePaiement == this.referencePaiement &&
          other.utilisateurId == this.utilisateurId);
}

class PaiementsDetteCompanion extends UpdateCompanion<PaiementDette> {
  final Value<String> id;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<bool> deleted;
  final Value<bool> synced;
  final Value<String> detteId;
  final Value<int> montant;
  final Value<DateTime> date;
  final Value<ModePaiement> modePaiement;
  final Value<String?> referencePaiement;
  final Value<String?> utilisateurId;
  final Value<int> rowid;
  const PaiementsDetteCompanion({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deleted = const Value.absent(),
    this.synced = const Value.absent(),
    this.detteId = const Value.absent(),
    this.montant = const Value.absent(),
    this.date = const Value.absent(),
    this.modePaiement = const Value.absent(),
    this.referencePaiement = const Value.absent(),
    this.utilisateurId = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PaiementsDetteCompanion.insert({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deleted = const Value.absent(),
    this.synced = const Value.absent(),
    required String detteId,
    required int montant,
    this.date = const Value.absent(),
    this.modePaiement = const Value.absent(),
    this.referencePaiement = const Value.absent(),
    this.utilisateurId = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : detteId = Value(detteId),
       montant = Value(montant);
  static Insertable<PaiementDette> custom({
    Expression<String>? id,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<bool>? deleted,
    Expression<bool>? synced,
    Expression<String>? detteId,
    Expression<int>? montant,
    Expression<DateTime>? date,
    Expression<String>? modePaiement,
    Expression<String>? referencePaiement,
    Expression<String>? utilisateurId,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deleted != null) 'deleted': deleted,
      if (synced != null) 'synced': synced,
      if (detteId != null) 'dette_id': detteId,
      if (montant != null) 'montant': montant,
      if (date != null) 'date': date,
      if (modePaiement != null) 'mode_paiement': modePaiement,
      if (referencePaiement != null) 'reference_paiement': referencePaiement,
      if (utilisateurId != null) 'utilisateur_id': utilisateurId,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PaiementsDetteCompanion copyWith({
    Value<String>? id,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<bool>? deleted,
    Value<bool>? synced,
    Value<String>? detteId,
    Value<int>? montant,
    Value<DateTime>? date,
    Value<ModePaiement>? modePaiement,
    Value<String?>? referencePaiement,
    Value<String?>? utilisateurId,
    Value<int>? rowid,
  }) {
    return PaiementsDetteCompanion(
      id: id ?? this.id,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deleted: deleted ?? this.deleted,
      synced: synced ?? this.synced,
      detteId: detteId ?? this.detteId,
      montant: montant ?? this.montant,
      date: date ?? this.date,
      modePaiement: modePaiement ?? this.modePaiement,
      referencePaiement: referencePaiement ?? this.referencePaiement,
      utilisateurId: utilisateurId ?? this.utilisateurId,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (deleted.present) {
      map['deleted'] = Variable<bool>(deleted.value);
    }
    if (synced.present) {
      map['synced'] = Variable<bool>(synced.value);
    }
    if (detteId.present) {
      map['dette_id'] = Variable<String>(detteId.value);
    }
    if (montant.present) {
      map['montant'] = Variable<int>(montant.value);
    }
    if (date.present) {
      map['date'] = Variable<DateTime>(date.value);
    }
    if (modePaiement.present) {
      map['mode_paiement'] = Variable<String>(
        $PaiementsDetteTable.$convertermodePaiement.toSql(modePaiement.value),
      );
    }
    if (referencePaiement.present) {
      map['reference_paiement'] = Variable<String>(referencePaiement.value);
    }
    if (utilisateurId.present) {
      map['utilisateur_id'] = Variable<String>(utilisateurId.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PaiementsDetteCompanion(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deleted: $deleted, ')
          ..write('synced: $synced, ')
          ..write('detteId: $detteId, ')
          ..write('montant: $montant, ')
          ..write('date: $date, ')
          ..write('modePaiement: $modePaiement, ')
          ..write('referencePaiement: $referencePaiement, ')
          ..write('utilisateurId: $utilisateurId, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ChargesTable extends Charges with TableInfo<$ChargesTable, Charge> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ChargesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    clientDefault: nouvelId,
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
    clientDefault: DateTime.now,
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
    clientDefault: DateTime.now,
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
  static const VerificationMeta _syncedMeta = const VerificationMeta('synced');
  @override
  late final GeneratedColumn<bool> synced = GeneratedColumn<bool>(
    'synced',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("synced" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  late final GeneratedColumnWithTypeConverter<TypeCharge, String> type =
      GeneratedColumn<String>(
        'type',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<TypeCharge>($ChargesTable.$convertertype);
  static const VerificationMeta _montantMeta = const VerificationMeta(
    'montant',
  );
  @override
  late final GeneratedColumn<int> montant = GeneratedColumn<int>(
    'montant',
    aliasedName,
    false,
    check: () => ComparableExpr(montant).isBiggerThanValue(0),
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<Devise, String> devise =
      GeneratedColumn<String>(
        'devise',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<Devise>($ChargesTable.$converterdevise);
  static const VerificationMeta _dateMeta = const VerificationMeta('date');
  @override
  late final GeneratedColumn<DateTime> date = GeneratedColumn<DateTime>(
    'date',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    clientDefault: DateTime.now,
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
  @override
  List<GeneratedColumn> get $columns => [
    id,
    createdAt,
    updatedAt,
    deleted,
    synced,
    type,
    montant,
    devise,
    date,
    description,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'charges';
  @override
  VerificationContext validateIntegrity(
    Insertable<Charge> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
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
    if (data.containsKey('deleted')) {
      context.handle(
        _deletedMeta,
        deleted.isAcceptableOrUnknown(data['deleted']!, _deletedMeta),
      );
    }
    if (data.containsKey('synced')) {
      context.handle(
        _syncedMeta,
        synced.isAcceptableOrUnknown(data['synced']!, _syncedMeta),
      );
    }
    if (data.containsKey('montant')) {
      context.handle(
        _montantMeta,
        montant.isAcceptableOrUnknown(data['montant']!, _montantMeta),
      );
    } else if (isInserting) {
      context.missing(_montantMeta);
    }
    if (data.containsKey('date')) {
      context.handle(
        _dateMeta,
        date.isAcceptableOrUnknown(data['date']!, _dateMeta),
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
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Charge map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Charge(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      deleted: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}deleted'],
      )!,
      synced: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}synced'],
      )!,
      type: $ChargesTable.$convertertype.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}type'],
        )!,
      ),
      montant: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}montant'],
      )!,
      devise: $ChargesTable.$converterdevise.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}devise'],
        )!,
      ),
      date: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}date'],
      )!,
      description: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}description'],
      ),
    );
  }

  @override
  $ChargesTable createAlias(String alias) {
    return $ChargesTable(attachedDatabase, alias);
  }

  static TypeConverter<TypeCharge, String> $convertertype =
      const CodeEnumConverter(TypeCharge.values);
  static TypeConverter<Devise, String> $converterdevise =
      const CodeEnumConverter(Devise.values);
}

class Charge extends DataClass implements Insertable<Charge> {
  final String id;
  final DateTime createdAt;
  final DateTime updatedAt;
  final bool deleted;
  final bool synced;
  final TypeCharge type;
  final int montant;
  final Devise devise;
  final DateTime date;
  final String? description;
  const Charge({
    required this.id,
    required this.createdAt,
    required this.updatedAt,
    required this.deleted,
    required this.synced,
    required this.type,
    required this.montant,
    required this.devise,
    required this.date,
    this.description,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    map['deleted'] = Variable<bool>(deleted);
    map['synced'] = Variable<bool>(synced);
    {
      map['type'] = Variable<String>($ChargesTable.$convertertype.toSql(type));
    }
    map['montant'] = Variable<int>(montant);
    {
      map['devise'] = Variable<String>(
        $ChargesTable.$converterdevise.toSql(devise),
      );
    }
    map['date'] = Variable<DateTime>(date);
    if (!nullToAbsent || description != null) {
      map['description'] = Variable<String>(description);
    }
    return map;
  }

  ChargesCompanion toCompanion(bool nullToAbsent) {
    return ChargesCompanion(
      id: Value(id),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      deleted: Value(deleted),
      synced: Value(synced),
      type: Value(type),
      montant: Value(montant),
      devise: Value(devise),
      date: Value(date),
      description: description == null && nullToAbsent
          ? const Value.absent()
          : Value(description),
    );
  }

  factory Charge.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Charge(
      id: serializer.fromJson<String>(json['id']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      deleted: serializer.fromJson<bool>(json['deleted']),
      synced: serializer.fromJson<bool>(json['synced']),
      type: serializer.fromJson<TypeCharge>(json['type']),
      montant: serializer.fromJson<int>(json['montant']),
      devise: serializer.fromJson<Devise>(json['devise']),
      date: serializer.fromJson<DateTime>(json['date']),
      description: serializer.fromJson<String?>(json['description']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'deleted': serializer.toJson<bool>(deleted),
      'synced': serializer.toJson<bool>(synced),
      'type': serializer.toJson<TypeCharge>(type),
      'montant': serializer.toJson<int>(montant),
      'devise': serializer.toJson<Devise>(devise),
      'date': serializer.toJson<DateTime>(date),
      'description': serializer.toJson<String?>(description),
    };
  }

  Charge copyWith({
    String? id,
    DateTime? createdAt,
    DateTime? updatedAt,
    bool? deleted,
    bool? synced,
    TypeCharge? type,
    int? montant,
    Devise? devise,
    DateTime? date,
    Value<String?> description = const Value.absent(),
  }) => Charge(
    id: id ?? this.id,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    deleted: deleted ?? this.deleted,
    synced: synced ?? this.synced,
    type: type ?? this.type,
    montant: montant ?? this.montant,
    devise: devise ?? this.devise,
    date: date ?? this.date,
    description: description.present ? description.value : this.description,
  );
  Charge copyWithCompanion(ChargesCompanion data) {
    return Charge(
      id: data.id.present ? data.id.value : this.id,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deleted: data.deleted.present ? data.deleted.value : this.deleted,
      synced: data.synced.present ? data.synced.value : this.synced,
      type: data.type.present ? data.type.value : this.type,
      montant: data.montant.present ? data.montant.value : this.montant,
      devise: data.devise.present ? data.devise.value : this.devise,
      date: data.date.present ? data.date.value : this.date,
      description: data.description.present
          ? data.description.value
          : this.description,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Charge(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deleted: $deleted, ')
          ..write('synced: $synced, ')
          ..write('type: $type, ')
          ..write('montant: $montant, ')
          ..write('devise: $devise, ')
          ..write('date: $date, ')
          ..write('description: $description')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    createdAt,
    updatedAt,
    deleted,
    synced,
    type,
    montant,
    devise,
    date,
    description,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Charge &&
          other.id == this.id &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.deleted == this.deleted &&
          other.synced == this.synced &&
          other.type == this.type &&
          other.montant == this.montant &&
          other.devise == this.devise &&
          other.date == this.date &&
          other.description == this.description);
}

class ChargesCompanion extends UpdateCompanion<Charge> {
  final Value<String> id;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<bool> deleted;
  final Value<bool> synced;
  final Value<TypeCharge> type;
  final Value<int> montant;
  final Value<Devise> devise;
  final Value<DateTime> date;
  final Value<String?> description;
  final Value<int> rowid;
  const ChargesCompanion({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deleted = const Value.absent(),
    this.synced = const Value.absent(),
    this.type = const Value.absent(),
    this.montant = const Value.absent(),
    this.devise = const Value.absent(),
    this.date = const Value.absent(),
    this.description = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ChargesCompanion.insert({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deleted = const Value.absent(),
    this.synced = const Value.absent(),
    required TypeCharge type,
    required int montant,
    required Devise devise,
    this.date = const Value.absent(),
    this.description = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : type = Value(type),
       montant = Value(montant),
       devise = Value(devise);
  static Insertable<Charge> custom({
    Expression<String>? id,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<bool>? deleted,
    Expression<bool>? synced,
    Expression<String>? type,
    Expression<int>? montant,
    Expression<String>? devise,
    Expression<DateTime>? date,
    Expression<String>? description,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deleted != null) 'deleted': deleted,
      if (synced != null) 'synced': synced,
      if (type != null) 'type': type,
      if (montant != null) 'montant': montant,
      if (devise != null) 'devise': devise,
      if (date != null) 'date': date,
      if (description != null) 'description': description,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ChargesCompanion copyWith({
    Value<String>? id,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<bool>? deleted,
    Value<bool>? synced,
    Value<TypeCharge>? type,
    Value<int>? montant,
    Value<Devise>? devise,
    Value<DateTime>? date,
    Value<String?>? description,
    Value<int>? rowid,
  }) {
    return ChargesCompanion(
      id: id ?? this.id,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deleted: deleted ?? this.deleted,
      synced: synced ?? this.synced,
      type: type ?? this.type,
      montant: montant ?? this.montant,
      devise: devise ?? this.devise,
      date: date ?? this.date,
      description: description ?? this.description,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (deleted.present) {
      map['deleted'] = Variable<bool>(deleted.value);
    }
    if (synced.present) {
      map['synced'] = Variable<bool>(synced.value);
    }
    if (type.present) {
      map['type'] = Variable<String>(
        $ChargesTable.$convertertype.toSql(type.value),
      );
    }
    if (montant.present) {
      map['montant'] = Variable<int>(montant.value);
    }
    if (devise.present) {
      map['devise'] = Variable<String>(
        $ChargesTable.$converterdevise.toSql(devise.value),
      );
    }
    if (date.present) {
      map['date'] = Variable<DateTime>(date.value);
    }
    if (description.present) {
      map['description'] = Variable<String>(description.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ChargesCompanion(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deleted: $deleted, ')
          ..write('synced: $synced, ')
          ..write('type: $type, ')
          ..write('montant: $montant, ')
          ..write('devise: $devise, ')
          ..write('date: $date, ')
          ..write('description: $description, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $TauxChangeTable extends TauxChange
    with TableInfo<$TauxChangeTable, TauxDeChange> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TauxChangeTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    clientDefault: nouvelId,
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
    clientDefault: DateTime.now,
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
    clientDefault: DateTime.now,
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
  static const VerificationMeta _syncedMeta = const VerificationMeta('synced');
  @override
  late final GeneratedColumn<bool> synced = GeneratedColumn<bool>(
    'synced',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("synced" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _dateMeta = const VerificationMeta('date');
  @override
  late final GeneratedColumn<DateTime> date = GeneratedColumn<DateTime>(
    'date',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _usdVersCdfMeta = const VerificationMeta(
    'usdVersCdf',
  );
  @override
  late final GeneratedColumn<double> usdVersCdf = GeneratedColumn<double>(
    'usd_vers_cdf',
    aliasedName,
    false,
    check: () => ComparableExpr(usdVersCdf).isBiggerThanValue(0),
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    createdAt,
    updatedAt,
    deleted,
    synced,
    date,
    usdVersCdf,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'taux_change';
  @override
  VerificationContext validateIntegrity(
    Insertable<TauxDeChange> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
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
    if (data.containsKey('deleted')) {
      context.handle(
        _deletedMeta,
        deleted.isAcceptableOrUnknown(data['deleted']!, _deletedMeta),
      );
    }
    if (data.containsKey('synced')) {
      context.handle(
        _syncedMeta,
        synced.isAcceptableOrUnknown(data['synced']!, _syncedMeta),
      );
    }
    if (data.containsKey('date')) {
      context.handle(
        _dateMeta,
        date.isAcceptableOrUnknown(data['date']!, _dateMeta),
      );
    } else if (isInserting) {
      context.missing(_dateMeta);
    }
    if (data.containsKey('usd_vers_cdf')) {
      context.handle(
        _usdVersCdfMeta,
        usdVersCdf.isAcceptableOrUnknown(
          data['usd_vers_cdf']!,
          _usdVersCdfMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_usdVersCdfMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  TauxDeChange map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return TauxDeChange(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      deleted: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}deleted'],
      )!,
      synced: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}synced'],
      )!,
      date: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}date'],
      )!,
      usdVersCdf: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}usd_vers_cdf'],
      )!,
    );
  }

  @override
  $TauxChangeTable createAlias(String alias) {
    return $TauxChangeTable(attachedDatabase, alias);
  }
}

class TauxDeChange extends DataClass implements Insertable<TauxDeChange> {
  final String id;
  final DateTime createdAt;
  final DateTime updatedAt;
  final bool deleted;
  final bool synced;
  final DateTime date;

  /// Combien de CDF pour 1 USD.
  final double usdVersCdf;
  const TauxDeChange({
    required this.id,
    required this.createdAt,
    required this.updatedAt,
    required this.deleted,
    required this.synced,
    required this.date,
    required this.usdVersCdf,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    map['deleted'] = Variable<bool>(deleted);
    map['synced'] = Variable<bool>(synced);
    map['date'] = Variable<DateTime>(date);
    map['usd_vers_cdf'] = Variable<double>(usdVersCdf);
    return map;
  }

  TauxChangeCompanion toCompanion(bool nullToAbsent) {
    return TauxChangeCompanion(
      id: Value(id),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      deleted: Value(deleted),
      synced: Value(synced),
      date: Value(date),
      usdVersCdf: Value(usdVersCdf),
    );
  }

  factory TauxDeChange.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return TauxDeChange(
      id: serializer.fromJson<String>(json['id']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      deleted: serializer.fromJson<bool>(json['deleted']),
      synced: serializer.fromJson<bool>(json['synced']),
      date: serializer.fromJson<DateTime>(json['date']),
      usdVersCdf: serializer.fromJson<double>(json['usdVersCdf']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'deleted': serializer.toJson<bool>(deleted),
      'synced': serializer.toJson<bool>(synced),
      'date': serializer.toJson<DateTime>(date),
      'usdVersCdf': serializer.toJson<double>(usdVersCdf),
    };
  }

  TauxDeChange copyWith({
    String? id,
    DateTime? createdAt,
    DateTime? updatedAt,
    bool? deleted,
    bool? synced,
    DateTime? date,
    double? usdVersCdf,
  }) => TauxDeChange(
    id: id ?? this.id,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    deleted: deleted ?? this.deleted,
    synced: synced ?? this.synced,
    date: date ?? this.date,
    usdVersCdf: usdVersCdf ?? this.usdVersCdf,
  );
  TauxDeChange copyWithCompanion(TauxChangeCompanion data) {
    return TauxDeChange(
      id: data.id.present ? data.id.value : this.id,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deleted: data.deleted.present ? data.deleted.value : this.deleted,
      synced: data.synced.present ? data.synced.value : this.synced,
      date: data.date.present ? data.date.value : this.date,
      usdVersCdf: data.usdVersCdf.present
          ? data.usdVersCdf.value
          : this.usdVersCdf,
    );
  }

  @override
  String toString() {
    return (StringBuffer('TauxDeChange(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deleted: $deleted, ')
          ..write('synced: $synced, ')
          ..write('date: $date, ')
          ..write('usdVersCdf: $usdVersCdf')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, createdAt, updatedAt, deleted, synced, date, usdVersCdf);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is TauxDeChange &&
          other.id == this.id &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.deleted == this.deleted &&
          other.synced == this.synced &&
          other.date == this.date &&
          other.usdVersCdf == this.usdVersCdf);
}

class TauxChangeCompanion extends UpdateCompanion<TauxDeChange> {
  final Value<String> id;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<bool> deleted;
  final Value<bool> synced;
  final Value<DateTime> date;
  final Value<double> usdVersCdf;
  final Value<int> rowid;
  const TauxChangeCompanion({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deleted = const Value.absent(),
    this.synced = const Value.absent(),
    this.date = const Value.absent(),
    this.usdVersCdf = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  TauxChangeCompanion.insert({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deleted = const Value.absent(),
    this.synced = const Value.absent(),
    required DateTime date,
    required double usdVersCdf,
    this.rowid = const Value.absent(),
  }) : date = Value(date),
       usdVersCdf = Value(usdVersCdf);
  static Insertable<TauxDeChange> custom({
    Expression<String>? id,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<bool>? deleted,
    Expression<bool>? synced,
    Expression<DateTime>? date,
    Expression<double>? usdVersCdf,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deleted != null) 'deleted': deleted,
      if (synced != null) 'synced': synced,
      if (date != null) 'date': date,
      if (usdVersCdf != null) 'usd_vers_cdf': usdVersCdf,
      if (rowid != null) 'rowid': rowid,
    });
  }

  TauxChangeCompanion copyWith({
    Value<String>? id,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<bool>? deleted,
    Value<bool>? synced,
    Value<DateTime>? date,
    Value<double>? usdVersCdf,
    Value<int>? rowid,
  }) {
    return TauxChangeCompanion(
      id: id ?? this.id,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deleted: deleted ?? this.deleted,
      synced: synced ?? this.synced,
      date: date ?? this.date,
      usdVersCdf: usdVersCdf ?? this.usdVersCdf,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (deleted.present) {
      map['deleted'] = Variable<bool>(deleted.value);
    }
    if (synced.present) {
      map['synced'] = Variable<bool>(synced.value);
    }
    if (date.present) {
      map['date'] = Variable<DateTime>(date.value);
    }
    if (usdVersCdf.present) {
      map['usd_vers_cdf'] = Variable<double>(usdVersCdf.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TauxChangeCompanion(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deleted: $deleted, ')
          ..write('synced: $synced, ')
          ..write('date: $date, ')
          ..write('usdVersCdf: $usdVersCdf, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CloturesCaisseTable extends CloturesCaisse
    with TableInfo<$CloturesCaisseTable, ClotureCaisse> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CloturesCaisseTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    clientDefault: nouvelId,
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
    clientDefault: DateTime.now,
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
    clientDefault: DateTime.now,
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
  static const VerificationMeta _syncedMeta = const VerificationMeta('synced');
  @override
  late final GeneratedColumn<bool> synced = GeneratedColumn<bool>(
    'synced',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("synced" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _dateMeta = const VerificationMeta('date');
  @override
  late final GeneratedColumn<DateTime> date = GeneratedColumn<DateTime>(
    'date',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    clientDefault: DateTime.now,
  );
  static const VerificationMeta _utilisateurIdMeta = const VerificationMeta(
    'utilisateurId',
  );
  @override
  late final GeneratedColumn<String> utilisateurId = GeneratedColumn<String>(
    'utilisateur_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES utilisateurs (id)',
    ),
  );
  static const VerificationMeta _attenduUsdMeta = const VerificationMeta(
    'attenduUsd',
  );
  @override
  late final GeneratedColumn<int> attenduUsd = GeneratedColumn<int>(
    'attendu_usd',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _attenduCdfMeta = const VerificationMeta(
    'attenduCdf',
  );
  @override
  late final GeneratedColumn<int> attenduCdf = GeneratedColumn<int>(
    'attendu_cdf',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _compteUsdMeta = const VerificationMeta(
    'compteUsd',
  );
  @override
  late final GeneratedColumn<int> compteUsd = GeneratedColumn<int>(
    'compte_usd',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _compteCdfMeta = const VerificationMeta(
    'compteCdf',
  );
  @override
  late final GeneratedColumn<int> compteCdf = GeneratedColumn<int>(
    'compte_cdf',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _ecartUsdMeta = const VerificationMeta(
    'ecartUsd',
  );
  @override
  late final GeneratedColumn<int> ecartUsd = GeneratedColumn<int>(
    'ecart_usd',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _ecartCdfMeta = const VerificationMeta(
    'ecartCdf',
  );
  @override
  late final GeneratedColumn<int> ecartCdf = GeneratedColumn<int>(
    'ecart_cdf',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _commentaireMeta = const VerificationMeta(
    'commentaire',
  );
  @override
  late final GeneratedColumn<String> commentaire = GeneratedColumn<String>(
    'commentaire',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _debutMeta = const VerificationMeta('debut');
  @override
  late final GeneratedColumn<DateTime> debut = GeneratedColumn<DateTime>(
    'debut',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _detailsMeta = const VerificationMeta(
    'details',
  );
  @override
  late final GeneratedColumn<String> details = GeneratedColumn<String>(
    'details',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    createdAt,
    updatedAt,
    deleted,
    synced,
    date,
    utilisateurId,
    attenduUsd,
    attenduCdf,
    compteUsd,
    compteCdf,
    ecartUsd,
    ecartCdf,
    commentaire,
    debut,
    details,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'clotures_caisse';
  @override
  VerificationContext validateIntegrity(
    Insertable<ClotureCaisse> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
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
    if (data.containsKey('deleted')) {
      context.handle(
        _deletedMeta,
        deleted.isAcceptableOrUnknown(data['deleted']!, _deletedMeta),
      );
    }
    if (data.containsKey('synced')) {
      context.handle(
        _syncedMeta,
        synced.isAcceptableOrUnknown(data['synced']!, _syncedMeta),
      );
    }
    if (data.containsKey('date')) {
      context.handle(
        _dateMeta,
        date.isAcceptableOrUnknown(data['date']!, _dateMeta),
      );
    }
    if (data.containsKey('utilisateur_id')) {
      context.handle(
        _utilisateurIdMeta,
        utilisateurId.isAcceptableOrUnknown(
          data['utilisateur_id']!,
          _utilisateurIdMeta,
        ),
      );
    }
    if (data.containsKey('attendu_usd')) {
      context.handle(
        _attenduUsdMeta,
        attenduUsd.isAcceptableOrUnknown(data['attendu_usd']!, _attenduUsdMeta),
      );
    } else if (isInserting) {
      context.missing(_attenduUsdMeta);
    }
    if (data.containsKey('attendu_cdf')) {
      context.handle(
        _attenduCdfMeta,
        attenduCdf.isAcceptableOrUnknown(data['attendu_cdf']!, _attenduCdfMeta),
      );
    } else if (isInserting) {
      context.missing(_attenduCdfMeta);
    }
    if (data.containsKey('compte_usd')) {
      context.handle(
        _compteUsdMeta,
        compteUsd.isAcceptableOrUnknown(data['compte_usd']!, _compteUsdMeta),
      );
    } else if (isInserting) {
      context.missing(_compteUsdMeta);
    }
    if (data.containsKey('compte_cdf')) {
      context.handle(
        _compteCdfMeta,
        compteCdf.isAcceptableOrUnknown(data['compte_cdf']!, _compteCdfMeta),
      );
    } else if (isInserting) {
      context.missing(_compteCdfMeta);
    }
    if (data.containsKey('ecart_usd')) {
      context.handle(
        _ecartUsdMeta,
        ecartUsd.isAcceptableOrUnknown(data['ecart_usd']!, _ecartUsdMeta),
      );
    } else if (isInserting) {
      context.missing(_ecartUsdMeta);
    }
    if (data.containsKey('ecart_cdf')) {
      context.handle(
        _ecartCdfMeta,
        ecartCdf.isAcceptableOrUnknown(data['ecart_cdf']!, _ecartCdfMeta),
      );
    } else if (isInserting) {
      context.missing(_ecartCdfMeta);
    }
    if (data.containsKey('commentaire')) {
      context.handle(
        _commentaireMeta,
        commentaire.isAcceptableOrUnknown(
          data['commentaire']!,
          _commentaireMeta,
        ),
      );
    }
    if (data.containsKey('debut')) {
      context.handle(
        _debutMeta,
        debut.isAcceptableOrUnknown(data['debut']!, _debutMeta),
      );
    }
    if (data.containsKey('details')) {
      context.handle(
        _detailsMeta,
        details.isAcceptableOrUnknown(data['details']!, _detailsMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ClotureCaisse map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ClotureCaisse(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      deleted: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}deleted'],
      )!,
      synced: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}synced'],
      )!,
      date: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}date'],
      )!,
      utilisateurId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}utilisateur_id'],
      ),
      attenduUsd: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}attendu_usd'],
      )!,
      attenduCdf: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}attendu_cdf'],
      )!,
      compteUsd: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}compte_usd'],
      )!,
      compteCdf: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}compte_cdf'],
      )!,
      ecartUsd: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}ecart_usd'],
      )!,
      ecartCdf: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}ecart_cdf'],
      )!,
      commentaire: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}commentaire'],
      ),
      debut: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}debut'],
      ),
      details: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}details'],
      ),
    );
  }

  @override
  $CloturesCaisseTable createAlias(String alias) {
    return $CloturesCaisseTable(attachedDatabase, alias);
  }
}

class ClotureCaisse extends DataClass implements Insertable<ClotureCaisse> {
  final String id;
  final DateTime createdAt;
  final DateTime updatedAt;
  final bool deleted;
  final bool synced;
  final DateTime date;
  final String? utilisateurId;
  final int attenduUsd;
  final int attenduCdf;
  final int compteUsd;
  final int compteCdf;

  /// Écarts (compté − attendu) par devise : les billets USD et CDF sont
  /// comptés séparément, un écart unique les mélangerait.
  final int ecartUsd;
  final int ecartCdf;
  final String? commentaire;

  /// Début de la période couverte (fin de la clôture précédente). (v5)
  final DateTime? debut;

  /// Détail figé au moment de la clôture (JSON : ventes espèces,
  /// remboursements, Mobile Money, crédit…) pour réimprimer le ticket à
  /// l'identique. (v5)
  final String? details;
  const ClotureCaisse({
    required this.id,
    required this.createdAt,
    required this.updatedAt,
    required this.deleted,
    required this.synced,
    required this.date,
    this.utilisateurId,
    required this.attenduUsd,
    required this.attenduCdf,
    required this.compteUsd,
    required this.compteCdf,
    required this.ecartUsd,
    required this.ecartCdf,
    this.commentaire,
    this.debut,
    this.details,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    map['deleted'] = Variable<bool>(deleted);
    map['synced'] = Variable<bool>(synced);
    map['date'] = Variable<DateTime>(date);
    if (!nullToAbsent || utilisateurId != null) {
      map['utilisateur_id'] = Variable<String>(utilisateurId);
    }
    map['attendu_usd'] = Variable<int>(attenduUsd);
    map['attendu_cdf'] = Variable<int>(attenduCdf);
    map['compte_usd'] = Variable<int>(compteUsd);
    map['compte_cdf'] = Variable<int>(compteCdf);
    map['ecart_usd'] = Variable<int>(ecartUsd);
    map['ecart_cdf'] = Variable<int>(ecartCdf);
    if (!nullToAbsent || commentaire != null) {
      map['commentaire'] = Variable<String>(commentaire);
    }
    if (!nullToAbsent || debut != null) {
      map['debut'] = Variable<DateTime>(debut);
    }
    if (!nullToAbsent || details != null) {
      map['details'] = Variable<String>(details);
    }
    return map;
  }

  CloturesCaisseCompanion toCompanion(bool nullToAbsent) {
    return CloturesCaisseCompanion(
      id: Value(id),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      deleted: Value(deleted),
      synced: Value(synced),
      date: Value(date),
      utilisateurId: utilisateurId == null && nullToAbsent
          ? const Value.absent()
          : Value(utilisateurId),
      attenduUsd: Value(attenduUsd),
      attenduCdf: Value(attenduCdf),
      compteUsd: Value(compteUsd),
      compteCdf: Value(compteCdf),
      ecartUsd: Value(ecartUsd),
      ecartCdf: Value(ecartCdf),
      commentaire: commentaire == null && nullToAbsent
          ? const Value.absent()
          : Value(commentaire),
      debut: debut == null && nullToAbsent
          ? const Value.absent()
          : Value(debut),
      details: details == null && nullToAbsent
          ? const Value.absent()
          : Value(details),
    );
  }

  factory ClotureCaisse.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ClotureCaisse(
      id: serializer.fromJson<String>(json['id']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      deleted: serializer.fromJson<bool>(json['deleted']),
      synced: serializer.fromJson<bool>(json['synced']),
      date: serializer.fromJson<DateTime>(json['date']),
      utilisateurId: serializer.fromJson<String?>(json['utilisateurId']),
      attenduUsd: serializer.fromJson<int>(json['attenduUsd']),
      attenduCdf: serializer.fromJson<int>(json['attenduCdf']),
      compteUsd: serializer.fromJson<int>(json['compteUsd']),
      compteCdf: serializer.fromJson<int>(json['compteCdf']),
      ecartUsd: serializer.fromJson<int>(json['ecartUsd']),
      ecartCdf: serializer.fromJson<int>(json['ecartCdf']),
      commentaire: serializer.fromJson<String?>(json['commentaire']),
      debut: serializer.fromJson<DateTime?>(json['debut']),
      details: serializer.fromJson<String?>(json['details']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'deleted': serializer.toJson<bool>(deleted),
      'synced': serializer.toJson<bool>(synced),
      'date': serializer.toJson<DateTime>(date),
      'utilisateurId': serializer.toJson<String?>(utilisateurId),
      'attenduUsd': serializer.toJson<int>(attenduUsd),
      'attenduCdf': serializer.toJson<int>(attenduCdf),
      'compteUsd': serializer.toJson<int>(compteUsd),
      'compteCdf': serializer.toJson<int>(compteCdf),
      'ecartUsd': serializer.toJson<int>(ecartUsd),
      'ecartCdf': serializer.toJson<int>(ecartCdf),
      'commentaire': serializer.toJson<String?>(commentaire),
      'debut': serializer.toJson<DateTime?>(debut),
      'details': serializer.toJson<String?>(details),
    };
  }

  ClotureCaisse copyWith({
    String? id,
    DateTime? createdAt,
    DateTime? updatedAt,
    bool? deleted,
    bool? synced,
    DateTime? date,
    Value<String?> utilisateurId = const Value.absent(),
    int? attenduUsd,
    int? attenduCdf,
    int? compteUsd,
    int? compteCdf,
    int? ecartUsd,
    int? ecartCdf,
    Value<String?> commentaire = const Value.absent(),
    Value<DateTime?> debut = const Value.absent(),
    Value<String?> details = const Value.absent(),
  }) => ClotureCaisse(
    id: id ?? this.id,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    deleted: deleted ?? this.deleted,
    synced: synced ?? this.synced,
    date: date ?? this.date,
    utilisateurId: utilisateurId.present
        ? utilisateurId.value
        : this.utilisateurId,
    attenduUsd: attenduUsd ?? this.attenduUsd,
    attenduCdf: attenduCdf ?? this.attenduCdf,
    compteUsd: compteUsd ?? this.compteUsd,
    compteCdf: compteCdf ?? this.compteCdf,
    ecartUsd: ecartUsd ?? this.ecartUsd,
    ecartCdf: ecartCdf ?? this.ecartCdf,
    commentaire: commentaire.present ? commentaire.value : this.commentaire,
    debut: debut.present ? debut.value : this.debut,
    details: details.present ? details.value : this.details,
  );
  ClotureCaisse copyWithCompanion(CloturesCaisseCompanion data) {
    return ClotureCaisse(
      id: data.id.present ? data.id.value : this.id,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deleted: data.deleted.present ? data.deleted.value : this.deleted,
      synced: data.synced.present ? data.synced.value : this.synced,
      date: data.date.present ? data.date.value : this.date,
      utilisateurId: data.utilisateurId.present
          ? data.utilisateurId.value
          : this.utilisateurId,
      attenduUsd: data.attenduUsd.present
          ? data.attenduUsd.value
          : this.attenduUsd,
      attenduCdf: data.attenduCdf.present
          ? data.attenduCdf.value
          : this.attenduCdf,
      compteUsd: data.compteUsd.present ? data.compteUsd.value : this.compteUsd,
      compteCdf: data.compteCdf.present ? data.compteCdf.value : this.compteCdf,
      ecartUsd: data.ecartUsd.present ? data.ecartUsd.value : this.ecartUsd,
      ecartCdf: data.ecartCdf.present ? data.ecartCdf.value : this.ecartCdf,
      commentaire: data.commentaire.present
          ? data.commentaire.value
          : this.commentaire,
      debut: data.debut.present ? data.debut.value : this.debut,
      details: data.details.present ? data.details.value : this.details,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ClotureCaisse(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deleted: $deleted, ')
          ..write('synced: $synced, ')
          ..write('date: $date, ')
          ..write('utilisateurId: $utilisateurId, ')
          ..write('attenduUsd: $attenduUsd, ')
          ..write('attenduCdf: $attenduCdf, ')
          ..write('compteUsd: $compteUsd, ')
          ..write('compteCdf: $compteCdf, ')
          ..write('ecartUsd: $ecartUsd, ')
          ..write('ecartCdf: $ecartCdf, ')
          ..write('commentaire: $commentaire, ')
          ..write('debut: $debut, ')
          ..write('details: $details')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    createdAt,
    updatedAt,
    deleted,
    synced,
    date,
    utilisateurId,
    attenduUsd,
    attenduCdf,
    compteUsd,
    compteCdf,
    ecartUsd,
    ecartCdf,
    commentaire,
    debut,
    details,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ClotureCaisse &&
          other.id == this.id &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.deleted == this.deleted &&
          other.synced == this.synced &&
          other.date == this.date &&
          other.utilisateurId == this.utilisateurId &&
          other.attenduUsd == this.attenduUsd &&
          other.attenduCdf == this.attenduCdf &&
          other.compteUsd == this.compteUsd &&
          other.compteCdf == this.compteCdf &&
          other.ecartUsd == this.ecartUsd &&
          other.ecartCdf == this.ecartCdf &&
          other.commentaire == this.commentaire &&
          other.debut == this.debut &&
          other.details == this.details);
}

class CloturesCaisseCompanion extends UpdateCompanion<ClotureCaisse> {
  final Value<String> id;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<bool> deleted;
  final Value<bool> synced;
  final Value<DateTime> date;
  final Value<String?> utilisateurId;
  final Value<int> attenduUsd;
  final Value<int> attenduCdf;
  final Value<int> compteUsd;
  final Value<int> compteCdf;
  final Value<int> ecartUsd;
  final Value<int> ecartCdf;
  final Value<String?> commentaire;
  final Value<DateTime?> debut;
  final Value<String?> details;
  final Value<int> rowid;
  const CloturesCaisseCompanion({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deleted = const Value.absent(),
    this.synced = const Value.absent(),
    this.date = const Value.absent(),
    this.utilisateurId = const Value.absent(),
    this.attenduUsd = const Value.absent(),
    this.attenduCdf = const Value.absent(),
    this.compteUsd = const Value.absent(),
    this.compteCdf = const Value.absent(),
    this.ecartUsd = const Value.absent(),
    this.ecartCdf = const Value.absent(),
    this.commentaire = const Value.absent(),
    this.debut = const Value.absent(),
    this.details = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CloturesCaisseCompanion.insert({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deleted = const Value.absent(),
    this.synced = const Value.absent(),
    this.date = const Value.absent(),
    this.utilisateurId = const Value.absent(),
    required int attenduUsd,
    required int attenduCdf,
    required int compteUsd,
    required int compteCdf,
    required int ecartUsd,
    required int ecartCdf,
    this.commentaire = const Value.absent(),
    this.debut = const Value.absent(),
    this.details = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : attenduUsd = Value(attenduUsd),
       attenduCdf = Value(attenduCdf),
       compteUsd = Value(compteUsd),
       compteCdf = Value(compteCdf),
       ecartUsd = Value(ecartUsd),
       ecartCdf = Value(ecartCdf);
  static Insertable<ClotureCaisse> custom({
    Expression<String>? id,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<bool>? deleted,
    Expression<bool>? synced,
    Expression<DateTime>? date,
    Expression<String>? utilisateurId,
    Expression<int>? attenduUsd,
    Expression<int>? attenduCdf,
    Expression<int>? compteUsd,
    Expression<int>? compteCdf,
    Expression<int>? ecartUsd,
    Expression<int>? ecartCdf,
    Expression<String>? commentaire,
    Expression<DateTime>? debut,
    Expression<String>? details,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deleted != null) 'deleted': deleted,
      if (synced != null) 'synced': synced,
      if (date != null) 'date': date,
      if (utilisateurId != null) 'utilisateur_id': utilisateurId,
      if (attenduUsd != null) 'attendu_usd': attenduUsd,
      if (attenduCdf != null) 'attendu_cdf': attenduCdf,
      if (compteUsd != null) 'compte_usd': compteUsd,
      if (compteCdf != null) 'compte_cdf': compteCdf,
      if (ecartUsd != null) 'ecart_usd': ecartUsd,
      if (ecartCdf != null) 'ecart_cdf': ecartCdf,
      if (commentaire != null) 'commentaire': commentaire,
      if (debut != null) 'debut': debut,
      if (details != null) 'details': details,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CloturesCaisseCompanion copyWith({
    Value<String>? id,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<bool>? deleted,
    Value<bool>? synced,
    Value<DateTime>? date,
    Value<String?>? utilisateurId,
    Value<int>? attenduUsd,
    Value<int>? attenduCdf,
    Value<int>? compteUsd,
    Value<int>? compteCdf,
    Value<int>? ecartUsd,
    Value<int>? ecartCdf,
    Value<String?>? commentaire,
    Value<DateTime?>? debut,
    Value<String?>? details,
    Value<int>? rowid,
  }) {
    return CloturesCaisseCompanion(
      id: id ?? this.id,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deleted: deleted ?? this.deleted,
      synced: synced ?? this.synced,
      date: date ?? this.date,
      utilisateurId: utilisateurId ?? this.utilisateurId,
      attenduUsd: attenduUsd ?? this.attenduUsd,
      attenduCdf: attenduCdf ?? this.attenduCdf,
      compteUsd: compteUsd ?? this.compteUsd,
      compteCdf: compteCdf ?? this.compteCdf,
      ecartUsd: ecartUsd ?? this.ecartUsd,
      ecartCdf: ecartCdf ?? this.ecartCdf,
      commentaire: commentaire ?? this.commentaire,
      debut: debut ?? this.debut,
      details: details ?? this.details,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (deleted.present) {
      map['deleted'] = Variable<bool>(deleted.value);
    }
    if (synced.present) {
      map['synced'] = Variable<bool>(synced.value);
    }
    if (date.present) {
      map['date'] = Variable<DateTime>(date.value);
    }
    if (utilisateurId.present) {
      map['utilisateur_id'] = Variable<String>(utilisateurId.value);
    }
    if (attenduUsd.present) {
      map['attendu_usd'] = Variable<int>(attenduUsd.value);
    }
    if (attenduCdf.present) {
      map['attendu_cdf'] = Variable<int>(attenduCdf.value);
    }
    if (compteUsd.present) {
      map['compte_usd'] = Variable<int>(compteUsd.value);
    }
    if (compteCdf.present) {
      map['compte_cdf'] = Variable<int>(compteCdf.value);
    }
    if (ecartUsd.present) {
      map['ecart_usd'] = Variable<int>(ecartUsd.value);
    }
    if (ecartCdf.present) {
      map['ecart_cdf'] = Variable<int>(ecartCdf.value);
    }
    if (commentaire.present) {
      map['commentaire'] = Variable<String>(commentaire.value);
    }
    if (debut.present) {
      map['debut'] = Variable<DateTime>(debut.value);
    }
    if (details.present) {
      map['details'] = Variable<String>(details.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CloturesCaisseCompanion(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deleted: $deleted, ')
          ..write('synced: $synced, ')
          ..write('date: $date, ')
          ..write('utilisateurId: $utilisateurId, ')
          ..write('attenduUsd: $attenduUsd, ')
          ..write('attenduCdf: $attenduCdf, ')
          ..write('compteUsd: $compteUsd, ')
          ..write('compteCdf: $compteCdf, ')
          ..write('ecartUsd: $ecartUsd, ')
          ..write('ecartCdf: $ecartCdf, ')
          ..write('commentaire: $commentaire, ')
          ..write('debut: $debut, ')
          ..write('details: $details, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $JournalAuditTable extends JournalAudit
    with TableInfo<$JournalAuditTable, EntreeAudit> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $JournalAuditTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    clientDefault: nouvelId,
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
    clientDefault: DateTime.now,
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
    clientDefault: DateTime.now,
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
  static const VerificationMeta _syncedMeta = const VerificationMeta('synced');
  @override
  late final GeneratedColumn<bool> synced = GeneratedColumn<bool>(
    'synced',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("synced" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _utilisateurIdMeta = const VerificationMeta(
    'utilisateurId',
  );
  @override
  late final GeneratedColumn<String> utilisateurId = GeneratedColumn<String>(
    'utilisateur_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES utilisateurs (id)',
    ),
  );
  static const VerificationMeta _actionMeta = const VerificationMeta('action');
  @override
  late final GeneratedColumn<String> action = GeneratedColumn<String>(
    'action',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nomTableMeta = const VerificationMeta(
    'nomTable',
  );
  @override
  late final GeneratedColumn<String> nomTable = GeneratedColumn<String>(
    'nom_table',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _enregistrementIdMeta = const VerificationMeta(
    'enregistrementId',
  );
  @override
  late final GeneratedColumn<String> enregistrementId = GeneratedColumn<String>(
    'enregistrement_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _ancienneValeurMeta = const VerificationMeta(
    'ancienneValeur',
  );
  @override
  late final GeneratedColumn<String> ancienneValeur = GeneratedColumn<String>(
    'ancienne_valeur',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _nouvelleValeurMeta = const VerificationMeta(
    'nouvelleValeur',
  );
  @override
  late final GeneratedColumn<String> nouvelleValeur = GeneratedColumn<String>(
    'nouvelle_valeur',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _dateMeta = const VerificationMeta('date');
  @override
  late final GeneratedColumn<DateTime> date = GeneratedColumn<DateTime>(
    'date',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    clientDefault: DateTime.now,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    createdAt,
    updatedAt,
    deleted,
    synced,
    utilisateurId,
    action,
    nomTable,
    enregistrementId,
    ancienneValeur,
    nouvelleValeur,
    date,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'journal_audit';
  @override
  VerificationContext validateIntegrity(
    Insertable<EntreeAudit> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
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
    if (data.containsKey('deleted')) {
      context.handle(
        _deletedMeta,
        deleted.isAcceptableOrUnknown(data['deleted']!, _deletedMeta),
      );
    }
    if (data.containsKey('synced')) {
      context.handle(
        _syncedMeta,
        synced.isAcceptableOrUnknown(data['synced']!, _syncedMeta),
      );
    }
    if (data.containsKey('utilisateur_id')) {
      context.handle(
        _utilisateurIdMeta,
        utilisateurId.isAcceptableOrUnknown(
          data['utilisateur_id']!,
          _utilisateurIdMeta,
        ),
      );
    }
    if (data.containsKey('action')) {
      context.handle(
        _actionMeta,
        action.isAcceptableOrUnknown(data['action']!, _actionMeta),
      );
    } else if (isInserting) {
      context.missing(_actionMeta);
    }
    if (data.containsKey('nom_table')) {
      context.handle(
        _nomTableMeta,
        nomTable.isAcceptableOrUnknown(data['nom_table']!, _nomTableMeta),
      );
    } else if (isInserting) {
      context.missing(_nomTableMeta);
    }
    if (data.containsKey('enregistrement_id')) {
      context.handle(
        _enregistrementIdMeta,
        enregistrementId.isAcceptableOrUnknown(
          data['enregistrement_id']!,
          _enregistrementIdMeta,
        ),
      );
    }
    if (data.containsKey('ancienne_valeur')) {
      context.handle(
        _ancienneValeurMeta,
        ancienneValeur.isAcceptableOrUnknown(
          data['ancienne_valeur']!,
          _ancienneValeurMeta,
        ),
      );
    }
    if (data.containsKey('nouvelle_valeur')) {
      context.handle(
        _nouvelleValeurMeta,
        nouvelleValeur.isAcceptableOrUnknown(
          data['nouvelle_valeur']!,
          _nouvelleValeurMeta,
        ),
      );
    }
    if (data.containsKey('date')) {
      context.handle(
        _dateMeta,
        date.isAcceptableOrUnknown(data['date']!, _dateMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  EntreeAudit map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return EntreeAudit(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      deleted: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}deleted'],
      )!,
      synced: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}synced'],
      )!,
      utilisateurId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}utilisateur_id'],
      ),
      action: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}action'],
      )!,
      nomTable: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}nom_table'],
      )!,
      enregistrementId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}enregistrement_id'],
      ),
      ancienneValeur: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}ancienne_valeur'],
      ),
      nouvelleValeur: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}nouvelle_valeur'],
      ),
      date: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}date'],
      )!,
    );
  }

  @override
  $JournalAuditTable createAlias(String alias) {
    return $JournalAuditTable(attachedDatabase, alias);
  }
}

class EntreeAudit extends DataClass implements Insertable<EntreeAudit> {
  final String id;
  final DateTime createdAt;
  final DateTime updatedAt;
  final bool deleted;
  final bool synced;
  final String? utilisateurId;
  final String action;

  /// Table concernée (« table » est un mot réservé SQL → nom_table).
  final String nomTable;
  final String? enregistrementId;

  /// Valeurs au format JSON.
  final String? ancienneValeur;
  final String? nouvelleValeur;
  final DateTime date;
  const EntreeAudit({
    required this.id,
    required this.createdAt,
    required this.updatedAt,
    required this.deleted,
    required this.synced,
    this.utilisateurId,
    required this.action,
    required this.nomTable,
    this.enregistrementId,
    this.ancienneValeur,
    this.nouvelleValeur,
    required this.date,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    map['deleted'] = Variable<bool>(deleted);
    map['synced'] = Variable<bool>(synced);
    if (!nullToAbsent || utilisateurId != null) {
      map['utilisateur_id'] = Variable<String>(utilisateurId);
    }
    map['action'] = Variable<String>(action);
    map['nom_table'] = Variable<String>(nomTable);
    if (!nullToAbsent || enregistrementId != null) {
      map['enregistrement_id'] = Variable<String>(enregistrementId);
    }
    if (!nullToAbsent || ancienneValeur != null) {
      map['ancienne_valeur'] = Variable<String>(ancienneValeur);
    }
    if (!nullToAbsent || nouvelleValeur != null) {
      map['nouvelle_valeur'] = Variable<String>(nouvelleValeur);
    }
    map['date'] = Variable<DateTime>(date);
    return map;
  }

  JournalAuditCompanion toCompanion(bool nullToAbsent) {
    return JournalAuditCompanion(
      id: Value(id),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      deleted: Value(deleted),
      synced: Value(synced),
      utilisateurId: utilisateurId == null && nullToAbsent
          ? const Value.absent()
          : Value(utilisateurId),
      action: Value(action),
      nomTable: Value(nomTable),
      enregistrementId: enregistrementId == null && nullToAbsent
          ? const Value.absent()
          : Value(enregistrementId),
      ancienneValeur: ancienneValeur == null && nullToAbsent
          ? const Value.absent()
          : Value(ancienneValeur),
      nouvelleValeur: nouvelleValeur == null && nullToAbsent
          ? const Value.absent()
          : Value(nouvelleValeur),
      date: Value(date),
    );
  }

  factory EntreeAudit.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return EntreeAudit(
      id: serializer.fromJson<String>(json['id']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      deleted: serializer.fromJson<bool>(json['deleted']),
      synced: serializer.fromJson<bool>(json['synced']),
      utilisateurId: serializer.fromJson<String?>(json['utilisateurId']),
      action: serializer.fromJson<String>(json['action']),
      nomTable: serializer.fromJson<String>(json['nomTable']),
      enregistrementId: serializer.fromJson<String?>(json['enregistrementId']),
      ancienneValeur: serializer.fromJson<String?>(json['ancienneValeur']),
      nouvelleValeur: serializer.fromJson<String?>(json['nouvelleValeur']),
      date: serializer.fromJson<DateTime>(json['date']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'deleted': serializer.toJson<bool>(deleted),
      'synced': serializer.toJson<bool>(synced),
      'utilisateurId': serializer.toJson<String?>(utilisateurId),
      'action': serializer.toJson<String>(action),
      'nomTable': serializer.toJson<String>(nomTable),
      'enregistrementId': serializer.toJson<String?>(enregistrementId),
      'ancienneValeur': serializer.toJson<String?>(ancienneValeur),
      'nouvelleValeur': serializer.toJson<String?>(nouvelleValeur),
      'date': serializer.toJson<DateTime>(date),
    };
  }

  EntreeAudit copyWith({
    String? id,
    DateTime? createdAt,
    DateTime? updatedAt,
    bool? deleted,
    bool? synced,
    Value<String?> utilisateurId = const Value.absent(),
    String? action,
    String? nomTable,
    Value<String?> enregistrementId = const Value.absent(),
    Value<String?> ancienneValeur = const Value.absent(),
    Value<String?> nouvelleValeur = const Value.absent(),
    DateTime? date,
  }) => EntreeAudit(
    id: id ?? this.id,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    deleted: deleted ?? this.deleted,
    synced: synced ?? this.synced,
    utilisateurId: utilisateurId.present
        ? utilisateurId.value
        : this.utilisateurId,
    action: action ?? this.action,
    nomTable: nomTable ?? this.nomTable,
    enregistrementId: enregistrementId.present
        ? enregistrementId.value
        : this.enregistrementId,
    ancienneValeur: ancienneValeur.present
        ? ancienneValeur.value
        : this.ancienneValeur,
    nouvelleValeur: nouvelleValeur.present
        ? nouvelleValeur.value
        : this.nouvelleValeur,
    date: date ?? this.date,
  );
  EntreeAudit copyWithCompanion(JournalAuditCompanion data) {
    return EntreeAudit(
      id: data.id.present ? data.id.value : this.id,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deleted: data.deleted.present ? data.deleted.value : this.deleted,
      synced: data.synced.present ? data.synced.value : this.synced,
      utilisateurId: data.utilisateurId.present
          ? data.utilisateurId.value
          : this.utilisateurId,
      action: data.action.present ? data.action.value : this.action,
      nomTable: data.nomTable.present ? data.nomTable.value : this.nomTable,
      enregistrementId: data.enregistrementId.present
          ? data.enregistrementId.value
          : this.enregistrementId,
      ancienneValeur: data.ancienneValeur.present
          ? data.ancienneValeur.value
          : this.ancienneValeur,
      nouvelleValeur: data.nouvelleValeur.present
          ? data.nouvelleValeur.value
          : this.nouvelleValeur,
      date: data.date.present ? data.date.value : this.date,
    );
  }

  @override
  String toString() {
    return (StringBuffer('EntreeAudit(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deleted: $deleted, ')
          ..write('synced: $synced, ')
          ..write('utilisateurId: $utilisateurId, ')
          ..write('action: $action, ')
          ..write('nomTable: $nomTable, ')
          ..write('enregistrementId: $enregistrementId, ')
          ..write('ancienneValeur: $ancienneValeur, ')
          ..write('nouvelleValeur: $nouvelleValeur, ')
          ..write('date: $date')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    createdAt,
    updatedAt,
    deleted,
    synced,
    utilisateurId,
    action,
    nomTable,
    enregistrementId,
    ancienneValeur,
    nouvelleValeur,
    date,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is EntreeAudit &&
          other.id == this.id &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.deleted == this.deleted &&
          other.synced == this.synced &&
          other.utilisateurId == this.utilisateurId &&
          other.action == this.action &&
          other.nomTable == this.nomTable &&
          other.enregistrementId == this.enregistrementId &&
          other.ancienneValeur == this.ancienneValeur &&
          other.nouvelleValeur == this.nouvelleValeur &&
          other.date == this.date);
}

class JournalAuditCompanion extends UpdateCompanion<EntreeAudit> {
  final Value<String> id;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<bool> deleted;
  final Value<bool> synced;
  final Value<String?> utilisateurId;
  final Value<String> action;
  final Value<String> nomTable;
  final Value<String?> enregistrementId;
  final Value<String?> ancienneValeur;
  final Value<String?> nouvelleValeur;
  final Value<DateTime> date;
  final Value<int> rowid;
  const JournalAuditCompanion({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deleted = const Value.absent(),
    this.synced = const Value.absent(),
    this.utilisateurId = const Value.absent(),
    this.action = const Value.absent(),
    this.nomTable = const Value.absent(),
    this.enregistrementId = const Value.absent(),
    this.ancienneValeur = const Value.absent(),
    this.nouvelleValeur = const Value.absent(),
    this.date = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  JournalAuditCompanion.insert({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deleted = const Value.absent(),
    this.synced = const Value.absent(),
    this.utilisateurId = const Value.absent(),
    required String action,
    required String nomTable,
    this.enregistrementId = const Value.absent(),
    this.ancienneValeur = const Value.absent(),
    this.nouvelleValeur = const Value.absent(),
    this.date = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : action = Value(action),
       nomTable = Value(nomTable);
  static Insertable<EntreeAudit> custom({
    Expression<String>? id,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<bool>? deleted,
    Expression<bool>? synced,
    Expression<String>? utilisateurId,
    Expression<String>? action,
    Expression<String>? nomTable,
    Expression<String>? enregistrementId,
    Expression<String>? ancienneValeur,
    Expression<String>? nouvelleValeur,
    Expression<DateTime>? date,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deleted != null) 'deleted': deleted,
      if (synced != null) 'synced': synced,
      if (utilisateurId != null) 'utilisateur_id': utilisateurId,
      if (action != null) 'action': action,
      if (nomTable != null) 'nom_table': nomTable,
      if (enregistrementId != null) 'enregistrement_id': enregistrementId,
      if (ancienneValeur != null) 'ancienne_valeur': ancienneValeur,
      if (nouvelleValeur != null) 'nouvelle_valeur': nouvelleValeur,
      if (date != null) 'date': date,
      if (rowid != null) 'rowid': rowid,
    });
  }

  JournalAuditCompanion copyWith({
    Value<String>? id,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<bool>? deleted,
    Value<bool>? synced,
    Value<String?>? utilisateurId,
    Value<String>? action,
    Value<String>? nomTable,
    Value<String?>? enregistrementId,
    Value<String?>? ancienneValeur,
    Value<String?>? nouvelleValeur,
    Value<DateTime>? date,
    Value<int>? rowid,
  }) {
    return JournalAuditCompanion(
      id: id ?? this.id,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deleted: deleted ?? this.deleted,
      synced: synced ?? this.synced,
      utilisateurId: utilisateurId ?? this.utilisateurId,
      action: action ?? this.action,
      nomTable: nomTable ?? this.nomTable,
      enregistrementId: enregistrementId ?? this.enregistrementId,
      ancienneValeur: ancienneValeur ?? this.ancienneValeur,
      nouvelleValeur: nouvelleValeur ?? this.nouvelleValeur,
      date: date ?? this.date,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (deleted.present) {
      map['deleted'] = Variable<bool>(deleted.value);
    }
    if (synced.present) {
      map['synced'] = Variable<bool>(synced.value);
    }
    if (utilisateurId.present) {
      map['utilisateur_id'] = Variable<String>(utilisateurId.value);
    }
    if (action.present) {
      map['action'] = Variable<String>(action.value);
    }
    if (nomTable.present) {
      map['nom_table'] = Variable<String>(nomTable.value);
    }
    if (enregistrementId.present) {
      map['enregistrement_id'] = Variable<String>(enregistrementId.value);
    }
    if (ancienneValeur.present) {
      map['ancienne_valeur'] = Variable<String>(ancienneValeur.value);
    }
    if (nouvelleValeur.present) {
      map['nouvelle_valeur'] = Variable<String>(nouvelleValeur.value);
    }
    if (date.present) {
      map['date'] = Variable<DateTime>(date.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('JournalAuditCompanion(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deleted: $deleted, ')
          ..write('synced: $synced, ')
          ..write('utilisateurId: $utilisateurId, ')
          ..write('action: $action, ')
          ..write('nomTable: $nomTable, ')
          ..write('enregistrementId: $enregistrementId, ')
          ..write('ancienneValeur: $ancienneValeur, ')
          ..write('nouvelleValeur: $nouvelleValeur, ')
          ..write('date: $date, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ParametresTable extends Parametres
    with TableInfo<$ParametresTable, ParametresPharmacie> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ParametresTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    clientDefault: nouvelId,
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
    clientDefault: DateTime.now,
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
    clientDefault: DateTime.now,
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
  static const VerificationMeta _syncedMeta = const VerificationMeta('synced');
  @override
  late final GeneratedColumn<bool> synced = GeneratedColumn<bool>(
    'synced',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("synced" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _nomPharmacieMeta = const VerificationMeta(
    'nomPharmacie',
  );
  @override
  late final GeneratedColumn<String> nomPharmacie = GeneratedColumn<String>(
    'nom_pharmacie',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _adresseMeta = const VerificationMeta(
    'adresse',
  );
  @override
  late final GeneratedColumn<String> adresse = GeneratedColumn<String>(
    'adresse',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _telephoneMeta = const VerificationMeta(
    'telephone',
  );
  @override
  late final GeneratedColumn<String> telephone = GeneratedColumn<String>(
    'telephone',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _licenceCleMeta = const VerificationMeta(
    'licenceCle',
  );
  @override
  late final GeneratedColumn<String> licenceCle = GeneratedColumn<String>(
    'licence_cle',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _licenceActiveMeta = const VerificationMeta(
    'licenceActive',
  );
  @override
  late final GeneratedColumn<bool> licenceActive = GeneratedColumn<bool>(
    'licence_active',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("licence_active" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _moisAlertePeremptionMeta =
      const VerificationMeta('moisAlertePeremption');
  @override
  late final GeneratedColumn<int> moisAlertePeremption = GeneratedColumn<int>(
    'mois_alerte_peremption',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(3),
  );
  static const VerificationMeta _seuilStockDefautMeta = const VerificationMeta(
    'seuilStockDefaut',
  );
  @override
  late final GeneratedColumn<int> seuilStockDefaut = GeneratedColumn<int>(
    'seuil_stock_defaut',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(3),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    createdAt,
    updatedAt,
    deleted,
    synced,
    nomPharmacie,
    adresse,
    telephone,
    licenceCle,
    licenceActive,
    moisAlertePeremption,
    seuilStockDefaut,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'parametres';
  @override
  VerificationContext validateIntegrity(
    Insertable<ParametresPharmacie> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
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
    if (data.containsKey('deleted')) {
      context.handle(
        _deletedMeta,
        deleted.isAcceptableOrUnknown(data['deleted']!, _deletedMeta),
      );
    }
    if (data.containsKey('synced')) {
      context.handle(
        _syncedMeta,
        synced.isAcceptableOrUnknown(data['synced']!, _syncedMeta),
      );
    }
    if (data.containsKey('nom_pharmacie')) {
      context.handle(
        _nomPharmacieMeta,
        nomPharmacie.isAcceptableOrUnknown(
          data['nom_pharmacie']!,
          _nomPharmacieMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_nomPharmacieMeta);
    }
    if (data.containsKey('adresse')) {
      context.handle(
        _adresseMeta,
        adresse.isAcceptableOrUnknown(data['adresse']!, _adresseMeta),
      );
    }
    if (data.containsKey('telephone')) {
      context.handle(
        _telephoneMeta,
        telephone.isAcceptableOrUnknown(data['telephone']!, _telephoneMeta),
      );
    }
    if (data.containsKey('licence_cle')) {
      context.handle(
        _licenceCleMeta,
        licenceCle.isAcceptableOrUnknown(data['licence_cle']!, _licenceCleMeta),
      );
    }
    if (data.containsKey('licence_active')) {
      context.handle(
        _licenceActiveMeta,
        licenceActive.isAcceptableOrUnknown(
          data['licence_active']!,
          _licenceActiveMeta,
        ),
      );
    }
    if (data.containsKey('mois_alerte_peremption')) {
      context.handle(
        _moisAlertePeremptionMeta,
        moisAlertePeremption.isAcceptableOrUnknown(
          data['mois_alerte_peremption']!,
          _moisAlertePeremptionMeta,
        ),
      );
    }
    if (data.containsKey('seuil_stock_defaut')) {
      context.handle(
        _seuilStockDefautMeta,
        seuilStockDefaut.isAcceptableOrUnknown(
          data['seuil_stock_defaut']!,
          _seuilStockDefautMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ParametresPharmacie map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ParametresPharmacie(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      deleted: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}deleted'],
      )!,
      synced: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}synced'],
      )!,
      nomPharmacie: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}nom_pharmacie'],
      )!,
      adresse: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}adresse'],
      ),
      telephone: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}telephone'],
      ),
      licenceCle: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}licence_cle'],
      ),
      licenceActive: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}licence_active'],
      )!,
      moisAlertePeremption: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}mois_alerte_peremption'],
      )!,
      seuilStockDefaut: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}seuil_stock_defaut'],
      )!,
    );
  }

  @override
  $ParametresTable createAlias(String alias) {
    return $ParametresTable(attachedDatabase, alias);
  }
}

class ParametresPharmacie extends DataClass
    implements Insertable<ParametresPharmacie> {
  final String id;
  final DateTime createdAt;
  final DateTime updatedAt;
  final bool deleted;
  final bool synced;
  final String nomPharmacie;
  final String? adresse;
  final String? telephone;

  /// Jeton de licence SIGNÉ par le serveur (pas seulement la clé saisie) :
  /// vérifié hors ligne par `VerificateurLicence`.
  final String? licenceCle;
  final bool licenceActive;

  /// Seuils d'alerte de la pharmacie (Paramètres) : un lot est signalé
  /// s'il expire dans ce nombre de mois ou moins…
  final int moisAlertePeremption;

  /// … et seuil de stock proposé pour un nouveau produit (unité de vente).
  final int seuilStockDefaut;
  const ParametresPharmacie({
    required this.id,
    required this.createdAt,
    required this.updatedAt,
    required this.deleted,
    required this.synced,
    required this.nomPharmacie,
    this.adresse,
    this.telephone,
    this.licenceCle,
    required this.licenceActive,
    required this.moisAlertePeremption,
    required this.seuilStockDefaut,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    map['deleted'] = Variable<bool>(deleted);
    map['synced'] = Variable<bool>(synced);
    map['nom_pharmacie'] = Variable<String>(nomPharmacie);
    if (!nullToAbsent || adresse != null) {
      map['adresse'] = Variable<String>(adresse);
    }
    if (!nullToAbsent || telephone != null) {
      map['telephone'] = Variable<String>(telephone);
    }
    if (!nullToAbsent || licenceCle != null) {
      map['licence_cle'] = Variable<String>(licenceCle);
    }
    map['licence_active'] = Variable<bool>(licenceActive);
    map['mois_alerte_peremption'] = Variable<int>(moisAlertePeremption);
    map['seuil_stock_defaut'] = Variable<int>(seuilStockDefaut);
    return map;
  }

  ParametresCompanion toCompanion(bool nullToAbsent) {
    return ParametresCompanion(
      id: Value(id),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      deleted: Value(deleted),
      synced: Value(synced),
      nomPharmacie: Value(nomPharmacie),
      adresse: adresse == null && nullToAbsent
          ? const Value.absent()
          : Value(adresse),
      telephone: telephone == null && nullToAbsent
          ? const Value.absent()
          : Value(telephone),
      licenceCle: licenceCle == null && nullToAbsent
          ? const Value.absent()
          : Value(licenceCle),
      licenceActive: Value(licenceActive),
      moisAlertePeremption: Value(moisAlertePeremption),
      seuilStockDefaut: Value(seuilStockDefaut),
    );
  }

  factory ParametresPharmacie.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ParametresPharmacie(
      id: serializer.fromJson<String>(json['id']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      deleted: serializer.fromJson<bool>(json['deleted']),
      synced: serializer.fromJson<bool>(json['synced']),
      nomPharmacie: serializer.fromJson<String>(json['nomPharmacie']),
      adresse: serializer.fromJson<String?>(json['adresse']),
      telephone: serializer.fromJson<String?>(json['telephone']),
      licenceCle: serializer.fromJson<String?>(json['licenceCle']),
      licenceActive: serializer.fromJson<bool>(json['licenceActive']),
      moisAlertePeremption: serializer.fromJson<int>(
        json['moisAlertePeremption'],
      ),
      seuilStockDefaut: serializer.fromJson<int>(json['seuilStockDefaut']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'deleted': serializer.toJson<bool>(deleted),
      'synced': serializer.toJson<bool>(synced),
      'nomPharmacie': serializer.toJson<String>(nomPharmacie),
      'adresse': serializer.toJson<String?>(adresse),
      'telephone': serializer.toJson<String?>(telephone),
      'licenceCle': serializer.toJson<String?>(licenceCle),
      'licenceActive': serializer.toJson<bool>(licenceActive),
      'moisAlertePeremption': serializer.toJson<int>(moisAlertePeremption),
      'seuilStockDefaut': serializer.toJson<int>(seuilStockDefaut),
    };
  }

  ParametresPharmacie copyWith({
    String? id,
    DateTime? createdAt,
    DateTime? updatedAt,
    bool? deleted,
    bool? synced,
    String? nomPharmacie,
    Value<String?> adresse = const Value.absent(),
    Value<String?> telephone = const Value.absent(),
    Value<String?> licenceCle = const Value.absent(),
    bool? licenceActive,
    int? moisAlertePeremption,
    int? seuilStockDefaut,
  }) => ParametresPharmacie(
    id: id ?? this.id,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    deleted: deleted ?? this.deleted,
    synced: synced ?? this.synced,
    nomPharmacie: nomPharmacie ?? this.nomPharmacie,
    adresse: adresse.present ? adresse.value : this.adresse,
    telephone: telephone.present ? telephone.value : this.telephone,
    licenceCle: licenceCle.present ? licenceCle.value : this.licenceCle,
    licenceActive: licenceActive ?? this.licenceActive,
    moisAlertePeremption: moisAlertePeremption ?? this.moisAlertePeremption,
    seuilStockDefaut: seuilStockDefaut ?? this.seuilStockDefaut,
  );
  ParametresPharmacie copyWithCompanion(ParametresCompanion data) {
    return ParametresPharmacie(
      id: data.id.present ? data.id.value : this.id,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deleted: data.deleted.present ? data.deleted.value : this.deleted,
      synced: data.synced.present ? data.synced.value : this.synced,
      nomPharmacie: data.nomPharmacie.present
          ? data.nomPharmacie.value
          : this.nomPharmacie,
      adresse: data.adresse.present ? data.adresse.value : this.adresse,
      telephone: data.telephone.present ? data.telephone.value : this.telephone,
      licenceCle: data.licenceCle.present
          ? data.licenceCle.value
          : this.licenceCle,
      licenceActive: data.licenceActive.present
          ? data.licenceActive.value
          : this.licenceActive,
      moisAlertePeremption: data.moisAlertePeremption.present
          ? data.moisAlertePeremption.value
          : this.moisAlertePeremption,
      seuilStockDefaut: data.seuilStockDefaut.present
          ? data.seuilStockDefaut.value
          : this.seuilStockDefaut,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ParametresPharmacie(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deleted: $deleted, ')
          ..write('synced: $synced, ')
          ..write('nomPharmacie: $nomPharmacie, ')
          ..write('adresse: $adresse, ')
          ..write('telephone: $telephone, ')
          ..write('licenceCle: $licenceCle, ')
          ..write('licenceActive: $licenceActive, ')
          ..write('moisAlertePeremption: $moisAlertePeremption, ')
          ..write('seuilStockDefaut: $seuilStockDefaut')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    createdAt,
    updatedAt,
    deleted,
    synced,
    nomPharmacie,
    adresse,
    telephone,
    licenceCle,
    licenceActive,
    moisAlertePeremption,
    seuilStockDefaut,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ParametresPharmacie &&
          other.id == this.id &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.deleted == this.deleted &&
          other.synced == this.synced &&
          other.nomPharmacie == this.nomPharmacie &&
          other.adresse == this.adresse &&
          other.telephone == this.telephone &&
          other.licenceCle == this.licenceCle &&
          other.licenceActive == this.licenceActive &&
          other.moisAlertePeremption == this.moisAlertePeremption &&
          other.seuilStockDefaut == this.seuilStockDefaut);
}

class ParametresCompanion extends UpdateCompanion<ParametresPharmacie> {
  final Value<String> id;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<bool> deleted;
  final Value<bool> synced;
  final Value<String> nomPharmacie;
  final Value<String?> adresse;
  final Value<String?> telephone;
  final Value<String?> licenceCle;
  final Value<bool> licenceActive;
  final Value<int> moisAlertePeremption;
  final Value<int> seuilStockDefaut;
  final Value<int> rowid;
  const ParametresCompanion({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deleted = const Value.absent(),
    this.synced = const Value.absent(),
    this.nomPharmacie = const Value.absent(),
    this.adresse = const Value.absent(),
    this.telephone = const Value.absent(),
    this.licenceCle = const Value.absent(),
    this.licenceActive = const Value.absent(),
    this.moisAlertePeremption = const Value.absent(),
    this.seuilStockDefaut = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ParametresCompanion.insert({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deleted = const Value.absent(),
    this.synced = const Value.absent(),
    required String nomPharmacie,
    this.adresse = const Value.absent(),
    this.telephone = const Value.absent(),
    this.licenceCle = const Value.absent(),
    this.licenceActive = const Value.absent(),
    this.moisAlertePeremption = const Value.absent(),
    this.seuilStockDefaut = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : nomPharmacie = Value(nomPharmacie);
  static Insertable<ParametresPharmacie> custom({
    Expression<String>? id,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<bool>? deleted,
    Expression<bool>? synced,
    Expression<String>? nomPharmacie,
    Expression<String>? adresse,
    Expression<String>? telephone,
    Expression<String>? licenceCle,
    Expression<bool>? licenceActive,
    Expression<int>? moisAlertePeremption,
    Expression<int>? seuilStockDefaut,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deleted != null) 'deleted': deleted,
      if (synced != null) 'synced': synced,
      if (nomPharmacie != null) 'nom_pharmacie': nomPharmacie,
      if (adresse != null) 'adresse': adresse,
      if (telephone != null) 'telephone': telephone,
      if (licenceCle != null) 'licence_cle': licenceCle,
      if (licenceActive != null) 'licence_active': licenceActive,
      if (moisAlertePeremption != null)
        'mois_alerte_peremption': moisAlertePeremption,
      if (seuilStockDefaut != null) 'seuil_stock_defaut': seuilStockDefaut,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ParametresCompanion copyWith({
    Value<String>? id,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<bool>? deleted,
    Value<bool>? synced,
    Value<String>? nomPharmacie,
    Value<String?>? adresse,
    Value<String?>? telephone,
    Value<String?>? licenceCle,
    Value<bool>? licenceActive,
    Value<int>? moisAlertePeremption,
    Value<int>? seuilStockDefaut,
    Value<int>? rowid,
  }) {
    return ParametresCompanion(
      id: id ?? this.id,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deleted: deleted ?? this.deleted,
      synced: synced ?? this.synced,
      nomPharmacie: nomPharmacie ?? this.nomPharmacie,
      adresse: adresse ?? this.adresse,
      telephone: telephone ?? this.telephone,
      licenceCle: licenceCle ?? this.licenceCle,
      licenceActive: licenceActive ?? this.licenceActive,
      moisAlertePeremption: moisAlertePeremption ?? this.moisAlertePeremption,
      seuilStockDefaut: seuilStockDefaut ?? this.seuilStockDefaut,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (deleted.present) {
      map['deleted'] = Variable<bool>(deleted.value);
    }
    if (synced.present) {
      map['synced'] = Variable<bool>(synced.value);
    }
    if (nomPharmacie.present) {
      map['nom_pharmacie'] = Variable<String>(nomPharmacie.value);
    }
    if (adresse.present) {
      map['adresse'] = Variable<String>(adresse.value);
    }
    if (telephone.present) {
      map['telephone'] = Variable<String>(telephone.value);
    }
    if (licenceCle.present) {
      map['licence_cle'] = Variable<String>(licenceCle.value);
    }
    if (licenceActive.present) {
      map['licence_active'] = Variable<bool>(licenceActive.value);
    }
    if (moisAlertePeremption.present) {
      map['mois_alerte_peremption'] = Variable<int>(moisAlertePeremption.value);
    }
    if (seuilStockDefaut.present) {
      map['seuil_stock_defaut'] = Variable<int>(seuilStockDefaut.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ParametresCompanion(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deleted: $deleted, ')
          ..write('synced: $synced, ')
          ..write('nomPharmacie: $nomPharmacie, ')
          ..write('adresse: $adresse, ')
          ..write('telephone: $telephone, ')
          ..write('licenceCle: $licenceCle, ')
          ..write('licenceActive: $licenceActive, ')
          ..write('moisAlertePeremption: $moisAlertePeremption, ')
          ..write('seuilStockDefaut: $seuilStockDefaut, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ReglagesAppareilTable extends ReglagesAppareil
    with TableInfo<$ReglagesAppareilTable, ReglageAppareil> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ReglagesAppareilTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _cleMeta = const VerificationMeta('cle');
  @override
  late final GeneratedColumn<String> cle = GeneratedColumn<String>(
    'cle',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _valeurMeta = const VerificationMeta('valeur');
  @override
  late final GeneratedColumn<String> valeur = GeneratedColumn<String>(
    'valeur',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [cle, valeur];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'reglages_appareil';
  @override
  VerificationContext validateIntegrity(
    Insertable<ReglageAppareil> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('cle')) {
      context.handle(
        _cleMeta,
        cle.isAcceptableOrUnknown(data['cle']!, _cleMeta),
      );
    } else if (isInserting) {
      context.missing(_cleMeta);
    }
    if (data.containsKey('valeur')) {
      context.handle(
        _valeurMeta,
        valeur.isAcceptableOrUnknown(data['valeur']!, _valeurMeta),
      );
    } else if (isInserting) {
      context.missing(_valeurMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {cle};
  @override
  ReglageAppareil map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ReglageAppareil(
      cle: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}cle'],
      )!,
      valeur: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}valeur'],
      )!,
    );
  }

  @override
  $ReglagesAppareilTable createAlias(String alias) {
    return $ReglagesAppareilTable(attachedDatabase, alias);
  }
}

class ReglageAppareil extends DataClass implements Insertable<ReglageAppareil> {
  final String cle;
  final String valeur;
  const ReglageAppareil({required this.cle, required this.valeur});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['cle'] = Variable<String>(cle);
    map['valeur'] = Variable<String>(valeur);
    return map;
  }

  ReglagesAppareilCompanion toCompanion(bool nullToAbsent) {
    return ReglagesAppareilCompanion(cle: Value(cle), valeur: Value(valeur));
  }

  factory ReglageAppareil.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ReglageAppareil(
      cle: serializer.fromJson<String>(json['cle']),
      valeur: serializer.fromJson<String>(json['valeur']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'cle': serializer.toJson<String>(cle),
      'valeur': serializer.toJson<String>(valeur),
    };
  }

  ReglageAppareil copyWith({String? cle, String? valeur}) =>
      ReglageAppareil(cle: cle ?? this.cle, valeur: valeur ?? this.valeur);
  ReglageAppareil copyWithCompanion(ReglagesAppareilCompanion data) {
    return ReglageAppareil(
      cle: data.cle.present ? data.cle.value : this.cle,
      valeur: data.valeur.present ? data.valeur.value : this.valeur,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ReglageAppareil(')
          ..write('cle: $cle, ')
          ..write('valeur: $valeur')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(cle, valeur);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ReglageAppareil &&
          other.cle == this.cle &&
          other.valeur == this.valeur);
}

class ReglagesAppareilCompanion extends UpdateCompanion<ReglageAppareil> {
  final Value<String> cle;
  final Value<String> valeur;
  final Value<int> rowid;
  const ReglagesAppareilCompanion({
    this.cle = const Value.absent(),
    this.valeur = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ReglagesAppareilCompanion.insert({
    required String cle,
    required String valeur,
    this.rowid = const Value.absent(),
  }) : cle = Value(cle),
       valeur = Value(valeur);
  static Insertable<ReglageAppareil> custom({
    Expression<String>? cle,
    Expression<String>? valeur,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (cle != null) 'cle': cle,
      if (valeur != null) 'valeur': valeur,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ReglagesAppareilCompanion copyWith({
    Value<String>? cle,
    Value<String>? valeur,
    Value<int>? rowid,
  }) {
    return ReglagesAppareilCompanion(
      cle: cle ?? this.cle,
      valeur: valeur ?? this.valeur,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (cle.present) {
      map['cle'] = Variable<String>(cle.value);
    }
    if (valeur.present) {
      map['valeur'] = Variable<String>(valeur.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ReglagesAppareilCompanion(')
          ..write('cle: $cle, ')
          ..write('valeur: $valeur, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $CategoriesTable categories = $CategoriesTable(this);
  late final $ProduitsTable produits = $ProduitsTable(this);
  late final $FournisseursTable fournisseurs = $FournisseursTable(this);
  late final $ClientsTable clients = $ClientsTable(this);
  late final $LotsTable lots = $LotsTable(this);
  late final $MouvementsLotsTable mouvementsLots = $MouvementsLotsTable(this);
  late final $UtilisateursTable utilisateurs = $UtilisateursTable(this);
  late final $AchatsTable achats = $AchatsTable(this);
  late final $LignesAchatTable lignesAchat = $LignesAchatTable(this);
  late final $VentesTable ventes = $VentesTable(this);
  late final $LignesVenteTable lignesVente = $LignesVenteTable(this);
  late final $DettesTable dettes = $DettesTable(this);
  late final $PaiementsDetteTable paiementsDette = $PaiementsDetteTable(this);
  late final $ChargesTable charges = $ChargesTable(this);
  late final $TauxChangeTable tauxChange = $TauxChangeTable(this);
  late final $CloturesCaisseTable cloturesCaisse = $CloturesCaisseTable(this);
  late final $JournalAuditTable journalAudit = $JournalAuditTable(this);
  late final $ParametresTable parametres = $ParametresTable(this);
  late final $ReglagesAppareilTable reglagesAppareil = $ReglagesAppareilTable(
    this,
  );
  late final Index idxProduitsDesignation = Index(
    'idx_produits_designation',
    'CREATE INDEX idx_produits_designation ON produits (designation)',
  );
  late final Index idxProduitsCodeBarre = Index(
    'idx_produits_code_barre',
    'CREATE INDEX idx_produits_code_barre ON produits (code_barre)',
  );
  late final Index idxProduitsDesignationNormalisee = Index(
    'idx_produits_designation_normalisee',
    'CREATE INDEX idx_produits_designation_normalisee ON produits (designation_normalisee)',
  );
  late final Index idxLotsProduit = Index(
    'idx_lots_produit',
    'CREATE INDEX idx_lots_produit ON lots (produit_id, date_expiration)',
  );
  late final Index idxMouvementsLotsLot = Index(
    'idx_mouvements_lots_lot',
    'CREATE INDEX idx_mouvements_lots_lot ON mouvements_lots (lot_id)',
  );
  late final Index idxLignesAchatAchat = Index(
    'idx_lignes_achat_achat',
    'CREATE INDEX idx_lignes_achat_achat ON lignes_achat (achat_id)',
  );
  late final Index idxVentesDate = Index(
    'idx_ventes_date',
    'CREATE INDEX idx_ventes_date ON ventes (date)',
  );
  late final Index idxLignesVenteVente = Index(
    'idx_lignes_vente_vente',
    'CREATE INDEX idx_lignes_vente_vente ON lignes_vente (vente_id)',
  );
  late final Index idxTauxChangeDate = Index(
    'idx_taux_change_date',
    'CREATE INDEX idx_taux_change_date ON taux_change (date)',
  );
  late final Index idxJournalAuditDate = Index(
    'idx_journal_audit_date',
    'CREATE INDEX idx_journal_audit_date ON journal_audit (date)',
  );
  late final CategoriesDao categoriesDao = CategoriesDao(this as AppDatabase);
  late final ProduitsDao produitsDao = ProduitsDao(this as AppDatabase);
  late final FournisseursDao fournisseursDao = FournisseursDao(
    this as AppDatabase,
  );
  late final ClientsDao clientsDao = ClientsDao(this as AppDatabase);
  late final LotsDao lotsDao = LotsDao(this as AppDatabase);
  late final StockDao stockDao = StockDao(this as AppDatabase);
  late final AchatsDao achatsDao = AchatsDao(this as AppDatabase);
  late final VentesDao ventesDao = VentesDao(this as AppDatabase);
  late final DettesDao dettesDao = DettesDao(this as AppDatabase);
  late final ChargesDao chargesDao = ChargesDao(this as AppDatabase);
  late final TauxChangeDao tauxChangeDao = TauxChangeDao(this as AppDatabase);
  late final CloturesCaisseDao cloturesCaisseDao = CloturesCaisseDao(
    this as AppDatabase,
  );
  late final UtilisateursDao utilisateursDao = UtilisateursDao(
    this as AppDatabase,
  );
  late final JournalAuditDao journalAuditDao = JournalAuditDao(
    this as AppDatabase,
  );
  late final ParametresDao parametresDao = ParametresDao(this as AppDatabase);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    categories,
    produits,
    fournisseurs,
    clients,
    lots,
    mouvementsLots,
    utilisateurs,
    achats,
    lignesAchat,
    ventes,
    lignesVente,
    dettes,
    paiementsDette,
    charges,
    tauxChange,
    cloturesCaisse,
    journalAudit,
    parametres,
    reglagesAppareil,
    idxProduitsDesignation,
    idxProduitsCodeBarre,
    idxProduitsDesignationNormalisee,
    idxLotsProduit,
    idxMouvementsLotsLot,
    idxLignesAchatAchat,
    idxVentesDate,
    idxLignesVenteVente,
    idxTauxChangeDate,
    idxJournalAuditDate,
  ];
}

typedef $$CategoriesTableCreateCompanionBuilder = CategoriesCompanion Function({
  Value<String> id,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
  Value<bool> deleted,
  Value<bool> synced,
  required String nom,
  Value<int> rowid,
});
typedef $$CategoriesTableUpdateCompanionBuilder = CategoriesCompanion Function({
  Value<String> id,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
  Value<bool> deleted,
  Value<bool> synced,
  Value<String> nom,
  Value<int> rowid,
});

final class $$CategoriesTableReferences
    extends BaseReferences<_$AppDatabase, $CategoriesTable, Categorie> {
  $$CategoriesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$ProduitsTable, List<Produit>> _produitsRefsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.produits,
    aliasName: 'categories__id__produits__categorie_id',
  );

  $$ProduitsTableProcessedTableManager get produitsRefs {
    final manager = $$ProduitsTableTableManager(
      $_db,
      $_db.produits,
    ).filter((f) => f.categorieId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_produitsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$CategoriesTableFilterComposer
    extends Composer<_$AppDatabase, $CategoriesTable> {
  $$CategoriesTableFilterComposer({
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

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get deleted => $composableBuilder(
    column: $table.deleted,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get synced => $composableBuilder(
    column: $table.synced,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get nom => $composableBuilder(
    column: $table.nom,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> produitsRefs(
    Expression<bool> Function($$ProduitsTableFilterComposer f) f,
  ) {
    final $$ProduitsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.produits,
      getReferencedColumn: (t) => t.categorieId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProduitsTableFilterComposer(
            $db: $db,
            $table: $db.produits,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$CategoriesTableOrderingComposer
    extends Composer<_$AppDatabase, $CategoriesTable> {
  $$CategoriesTableOrderingComposer({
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

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get deleted => $composableBuilder(
    column: $table.deleted,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get synced => $composableBuilder(
    column: $table.synced,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nom => $composableBuilder(
    column: $table.nom,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CategoriesTableAnnotationComposer
    extends Composer<_$AppDatabase, $CategoriesTable> {
  $$CategoriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<bool> get deleted =>
      $composableBuilder(column: $table.deleted, builder: (column) => column);

  GeneratedColumn<bool> get synced =>
      $composableBuilder(column: $table.synced, builder: (column) => column);

  GeneratedColumn<String> get nom =>
      $composableBuilder(column: $table.nom, builder: (column) => column);

  Expression<T> produitsRefs<T extends Object>(
    Expression<T> Function($$ProduitsTableAnnotationComposer a) f,
  ) {
    final $$ProduitsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.produits,
      getReferencedColumn: (t) => t.categorieId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProduitsTableAnnotationComposer(
            $db: $db,
            $table: $db.produits,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$CategoriesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CategoriesTable,
          Categorie,
          $$CategoriesTableFilterComposer,
          $$CategoriesTableOrderingComposer,
          $$CategoriesTableAnnotationComposer,
          $$CategoriesTableCreateCompanionBuilder,
          $$CategoriesTableUpdateCompanionBuilder,
          (Categorie, $$CategoriesTableReferences),
          Categorie,
          PrefetchHooks Function({bool produitsRefs})
        > {
  $$CategoriesTableTableManager(_$AppDatabase db, $CategoriesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CategoriesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CategoriesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CategoriesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<bool> deleted = const Value.absent(),
                Value<bool> synced = const Value.absent(),
                Value<String> nom = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CategoriesCompanion(
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deleted: deleted,
                synced: synced,
                nom: nom,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<bool> deleted = const Value.absent(),
                Value<bool> synced = const Value.absent(),
                required String nom,
                Value<int> rowid = const Value.absent(),
              }) => CategoriesCompanion.insert(
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deleted: deleted,
                synced: synced,
                nom: nom,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$CategoriesTable, Categorie>(table),
                  $$CategoriesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({produitsRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [if (produitsRefs) db.produits],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (produitsRefs)
                    await $_getPrefetchedDataByColumns<
                      Categorie,
                      $CategoriesTable,
                      Produit,
                      $ProduitsTable
                    >(
                      currentTable: table,
                      referencedTable: $$CategoriesTableReferences
                          ._produitsRefsTable(db),
                      managerFromTypedResult: (p0) =>
                          $$CategoriesTableReferences(
                            db,
                            table,
                            p0,
                          ).produitsRefs,
                      currentColumn: 'id',
                      referencedColumn: 'categorie_id',
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$CategoriesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CategoriesTable,
      Categorie,
      $$CategoriesTableFilterComposer,
      $$CategoriesTableOrderingComposer,
      $$CategoriesTableAnnotationComposer,
      $$CategoriesTableCreateCompanionBuilder,
      $$CategoriesTableUpdateCompanionBuilder,
      (Categorie, $$CategoriesTableReferences),
      Categorie,
      PrefetchHooks Function({bool produitsRefs})
    >;
typedef $$ProduitsTableCreateCompanionBuilder = ProduitsCompanion Function({
  Value<String> id,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
  Value<bool> deleted,
  Value<bool> synced,
  required String designation,
  Value<String> designationNormalisee,
  Value<String?> categorieId,
  Value<String?> reference,
  Value<String?> codeBarre,
  Value<String?> forme,
  Value<String?> dosage,
  Value<bool> surOrdonnance,
  Value<UniteVente> uniteVente,
  Value<String> nomUnite,
  Value<int> unitesParBoite,
  Value<int?> unitesParPlaquette,
  Value<int> prixVenteBoite,
  Value<int?> prixVentePlaquette,
  Value<int?> prixVenteUnite,
  Value<Devise> devise,
  Value<int> seuilAlerteStock,
  Value<int> rowid,
});
typedef $$ProduitsTableUpdateCompanionBuilder = ProduitsCompanion Function({
  Value<String> id,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
  Value<bool> deleted,
  Value<bool> synced,
  Value<String> designation,
  Value<String> designationNormalisee,
  Value<String?> categorieId,
  Value<String?> reference,
  Value<String?> codeBarre,
  Value<String?> forme,
  Value<String?> dosage,
  Value<bool> surOrdonnance,
  Value<UniteVente> uniteVente,
  Value<String> nomUnite,
  Value<int> unitesParBoite,
  Value<int?> unitesParPlaquette,
  Value<int> prixVenteBoite,
  Value<int?> prixVentePlaquette,
  Value<int?> prixVenteUnite,
  Value<Devise> devise,
  Value<int> seuilAlerteStock,
  Value<int> rowid,
});

final class $$ProduitsTableReferences
    extends BaseReferences<_$AppDatabase, $ProduitsTable, Produit> {
  $$ProduitsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $CategoriesTable _categorieIdTable(_$AppDatabase db) =>
      db.categories.createAlias('produits__categorie_id__categories__id');

  $$CategoriesTableProcessedTableManager? get categorieId {
    final $_column = $_itemColumn<String>('categorie_id');
    if ($_column == null) return null;
    final manager = $$CategoriesTableTableManager(
      $_db,
      $_db.categories,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_categorieIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$LotsTable, List<Lot>> _lotsRefsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.lots,
    aliasName: 'produits__id__lots__produit_id',
  );

  $$LotsTableProcessedTableManager get lotsRefs {
    final manager = $$LotsTableTableManager(
      $_db,
      $_db.lots,
    ).filter((f) => f.produitId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_lotsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$LignesAchatTable, List<LigneAchat>>
  _lignesAchatRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.lignesAchat,
    aliasName: 'produits__id__lignes_achat__produit_id',
  );

  $$LignesAchatTableProcessedTableManager get lignesAchatRefs {
    final manager = $$LignesAchatTableTableManager(
      $_db,
      $_db.lignesAchat,
    ).filter((f) => f.produitId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_lignesAchatRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$LignesVenteTable, List<LigneVente>>
  _lignesVenteRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.lignesVente,
    aliasName: 'produits__id__lignes_vente__produit_id',
  );

  $$LignesVenteTableProcessedTableManager get lignesVenteRefs {
    final manager = $$LignesVenteTableTableManager(
      $_db,
      $_db.lignesVente,
    ).filter((f) => f.produitId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_lignesVenteRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$ProduitsTableFilterComposer
    extends Composer<_$AppDatabase, $ProduitsTable> {
  $$ProduitsTableFilterComposer({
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

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get deleted => $composableBuilder(
    column: $table.deleted,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get synced => $composableBuilder(
    column: $table.synced,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get designation => $composableBuilder(
    column: $table.designation,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get designationNormalisee => $composableBuilder(
    column: $table.designationNormalisee,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get reference => $composableBuilder(
    column: $table.reference,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get codeBarre => $composableBuilder(
    column: $table.codeBarre,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get forme => $composableBuilder(
    column: $table.forme,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get dosage => $composableBuilder(
    column: $table.dosage,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get surOrdonnance => $composableBuilder(
    column: $table.surOrdonnance,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<UniteVente, UniteVente, String>
  get uniteVente => $composableBuilder(
    column: $table.uniteVente,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<String> get nomUnite => $composableBuilder(
    column: $table.nomUnite,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get unitesParBoite => $composableBuilder(
    column: $table.unitesParBoite,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get unitesParPlaquette => $composableBuilder(
    column: $table.unitesParPlaquette,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get prixVenteBoite => $composableBuilder(
    column: $table.prixVenteBoite,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get prixVentePlaquette => $composableBuilder(
    column: $table.prixVentePlaquette,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get prixVenteUnite => $composableBuilder(
    column: $table.prixVenteUnite,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<Devise, Devise, String> get devise =>
      $composableBuilder(
        column: $table.devise,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<int> get seuilAlerteStock => $composableBuilder(
    column: $table.seuilAlerteStock,
    builder: (column) => ColumnFilters(column),
  );

  $$CategoriesTableFilterComposer get categorieId {
    final $$CategoriesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.categorieId,
      referencedTable: $db.categories,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CategoriesTableFilterComposer(
            $db: $db,
            $table: $db.categories,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> lotsRefs(
    Expression<bool> Function($$LotsTableFilterComposer f) f,
  ) {
    final $$LotsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.lots,
      getReferencedColumn: (t) => t.produitId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LotsTableFilterComposer(
            $db: $db,
            $table: $db.lots,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> lignesAchatRefs(
    Expression<bool> Function($$LignesAchatTableFilterComposer f) f,
  ) {
    final $$LignesAchatTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.lignesAchat,
      getReferencedColumn: (t) => t.produitId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LignesAchatTableFilterComposer(
            $db: $db,
            $table: $db.lignesAchat,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> lignesVenteRefs(
    Expression<bool> Function($$LignesVenteTableFilterComposer f) f,
  ) {
    final $$LignesVenteTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.lignesVente,
      getReferencedColumn: (t) => t.produitId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LignesVenteTableFilterComposer(
            $db: $db,
            $table: $db.lignesVente,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$ProduitsTableOrderingComposer
    extends Composer<_$AppDatabase, $ProduitsTable> {
  $$ProduitsTableOrderingComposer({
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

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get deleted => $composableBuilder(
    column: $table.deleted,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get synced => $composableBuilder(
    column: $table.synced,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get designation => $composableBuilder(
    column: $table.designation,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get designationNormalisee => $composableBuilder(
    column: $table.designationNormalisee,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get reference => $composableBuilder(
    column: $table.reference,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get codeBarre => $composableBuilder(
    column: $table.codeBarre,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get forme => $composableBuilder(
    column: $table.forme,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get dosage => $composableBuilder(
    column: $table.dosage,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get surOrdonnance => $composableBuilder(
    column: $table.surOrdonnance,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get uniteVente => $composableBuilder(
    column: $table.uniteVente,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nomUnite => $composableBuilder(
    column: $table.nomUnite,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get unitesParBoite => $composableBuilder(
    column: $table.unitesParBoite,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get unitesParPlaquette => $composableBuilder(
    column: $table.unitesParPlaquette,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get prixVenteBoite => $composableBuilder(
    column: $table.prixVenteBoite,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get prixVentePlaquette => $composableBuilder(
    column: $table.prixVentePlaquette,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get prixVenteUnite => $composableBuilder(
    column: $table.prixVenteUnite,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get devise => $composableBuilder(
    column: $table.devise,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get seuilAlerteStock => $composableBuilder(
    column: $table.seuilAlerteStock,
    builder: (column) => ColumnOrderings(column),
  );

  $$CategoriesTableOrderingComposer get categorieId {
    final $$CategoriesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.categorieId,
      referencedTable: $db.categories,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CategoriesTableOrderingComposer(
            $db: $db,
            $table: $db.categories,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ProduitsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ProduitsTable> {
  $$ProduitsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<bool> get deleted =>
      $composableBuilder(column: $table.deleted, builder: (column) => column);

  GeneratedColumn<bool> get synced =>
      $composableBuilder(column: $table.synced, builder: (column) => column);

  GeneratedColumn<String> get designation => $composableBuilder(
    column: $table.designation,
    builder: (column) => column,
  );

  GeneratedColumn<String> get designationNormalisee => $composableBuilder(
    column: $table.designationNormalisee,
    builder: (column) => column,
  );

  GeneratedColumn<String> get reference =>
      $composableBuilder(column: $table.reference, builder: (column) => column);

  GeneratedColumn<String> get codeBarre =>
      $composableBuilder(column: $table.codeBarre, builder: (column) => column);

  GeneratedColumn<String> get forme =>
      $composableBuilder(column: $table.forme, builder: (column) => column);

  GeneratedColumn<String> get dosage =>
      $composableBuilder(column: $table.dosage, builder: (column) => column);

  GeneratedColumn<bool> get surOrdonnance => $composableBuilder(
    column: $table.surOrdonnance,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<UniteVente, String> get uniteVente =>
      $composableBuilder(
        column: $table.uniteVente,
        builder: (column) => column,
      );

  GeneratedColumn<String> get nomUnite =>
      $composableBuilder(column: $table.nomUnite, builder: (column) => column);

  GeneratedColumn<int> get unitesParBoite => $composableBuilder(
    column: $table.unitesParBoite,
    builder: (column) => column,
  );

  GeneratedColumn<int> get unitesParPlaquette => $composableBuilder(
    column: $table.unitesParPlaquette,
    builder: (column) => column,
  );

  GeneratedColumn<int> get prixVenteBoite => $composableBuilder(
    column: $table.prixVenteBoite,
    builder: (column) => column,
  );

  GeneratedColumn<int> get prixVentePlaquette => $composableBuilder(
    column: $table.prixVentePlaquette,
    builder: (column) => column,
  );

  GeneratedColumn<int> get prixVenteUnite => $composableBuilder(
    column: $table.prixVenteUnite,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<Devise, String> get devise =>
      $composableBuilder(column: $table.devise, builder: (column) => column);

  GeneratedColumn<int> get seuilAlerteStock => $composableBuilder(
    column: $table.seuilAlerteStock,
    builder: (column) => column,
  );

  $$CategoriesTableAnnotationComposer get categorieId {
    final $$CategoriesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.categorieId,
      referencedTable: $db.categories,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CategoriesTableAnnotationComposer(
            $db: $db,
            $table: $db.categories,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> lotsRefs<T extends Object>(
    Expression<T> Function($$LotsTableAnnotationComposer a) f,
  ) {
    final $$LotsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.lots,
      getReferencedColumn: (t) => t.produitId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LotsTableAnnotationComposer(
            $db: $db,
            $table: $db.lots,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> lignesAchatRefs<T extends Object>(
    Expression<T> Function($$LignesAchatTableAnnotationComposer a) f,
  ) {
    final $$LignesAchatTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.lignesAchat,
      getReferencedColumn: (t) => t.produitId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LignesAchatTableAnnotationComposer(
            $db: $db,
            $table: $db.lignesAchat,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> lignesVenteRefs<T extends Object>(
    Expression<T> Function($$LignesVenteTableAnnotationComposer a) f,
  ) {
    final $$LignesVenteTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.lignesVente,
      getReferencedColumn: (t) => t.produitId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LignesVenteTableAnnotationComposer(
            $db: $db,
            $table: $db.lignesVente,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$ProduitsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ProduitsTable,
          Produit,
          $$ProduitsTableFilterComposer,
          $$ProduitsTableOrderingComposer,
          $$ProduitsTableAnnotationComposer,
          $$ProduitsTableCreateCompanionBuilder,
          $$ProduitsTableUpdateCompanionBuilder,
          (Produit, $$ProduitsTableReferences),
          Produit,
          PrefetchHooks Function({
            bool categorieId,
            bool lotsRefs,
            bool lignesAchatRefs,
            bool lignesVenteRefs,
          })
        > {
  $$ProduitsTableTableManager(_$AppDatabase db, $ProduitsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ProduitsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ProduitsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ProduitsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<bool> deleted = const Value.absent(),
                Value<bool> synced = const Value.absent(),
                Value<String> designation = const Value.absent(),
                Value<String> designationNormalisee = const Value.absent(),
                Value<String?> categorieId = const Value.absent(),
                Value<String?> reference = const Value.absent(),
                Value<String?> codeBarre = const Value.absent(),
                Value<String?> forme = const Value.absent(),
                Value<String?> dosage = const Value.absent(),
                Value<bool> surOrdonnance = const Value.absent(),
                Value<UniteVente> uniteVente = const Value.absent(),
                Value<String> nomUnite = const Value.absent(),
                Value<int> unitesParBoite = const Value.absent(),
                Value<int?> unitesParPlaquette = const Value.absent(),
                Value<int> prixVenteBoite = const Value.absent(),
                Value<int?> prixVentePlaquette = const Value.absent(),
                Value<int?> prixVenteUnite = const Value.absent(),
                Value<Devise> devise = const Value.absent(),
                Value<int> seuilAlerteStock = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ProduitsCompanion(
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deleted: deleted,
                synced: synced,
                designation: designation,
                designationNormalisee: designationNormalisee,
                categorieId: categorieId,
                reference: reference,
                codeBarre: codeBarre,
                forme: forme,
                dosage: dosage,
                surOrdonnance: surOrdonnance,
                uniteVente: uniteVente,
                nomUnite: nomUnite,
                unitesParBoite: unitesParBoite,
                unitesParPlaquette: unitesParPlaquette,
                prixVenteBoite: prixVenteBoite,
                prixVentePlaquette: prixVentePlaquette,
                prixVenteUnite: prixVenteUnite,
                devise: devise,
                seuilAlerteStock: seuilAlerteStock,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<bool> deleted = const Value.absent(),
                Value<bool> synced = const Value.absent(),
                required String designation,
                Value<String> designationNormalisee = const Value.absent(),
                Value<String?> categorieId = const Value.absent(),
                Value<String?> reference = const Value.absent(),
                Value<String?> codeBarre = const Value.absent(),
                Value<String?> forme = const Value.absent(),
                Value<String?> dosage = const Value.absent(),
                Value<bool> surOrdonnance = const Value.absent(),
                Value<UniteVente> uniteVente = const Value.absent(),
                Value<String> nomUnite = const Value.absent(),
                Value<int> unitesParBoite = const Value.absent(),
                Value<int?> unitesParPlaquette = const Value.absent(),
                Value<int> prixVenteBoite = const Value.absent(),
                Value<int?> prixVentePlaquette = const Value.absent(),
                Value<int?> prixVenteUnite = const Value.absent(),
                Value<Devise> devise = const Value.absent(),
                Value<int> seuilAlerteStock = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ProduitsCompanion.insert(
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deleted: deleted,
                synced: synced,
                designation: designation,
                designationNormalisee: designationNormalisee,
                categorieId: categorieId,
                reference: reference,
                codeBarre: codeBarre,
                forme: forme,
                dosage: dosage,
                surOrdonnance: surOrdonnance,
                uniteVente: uniteVente,
                nomUnite: nomUnite,
                unitesParBoite: unitesParBoite,
                unitesParPlaquette: unitesParPlaquette,
                prixVenteBoite: prixVenteBoite,
                prixVentePlaquette: prixVentePlaquette,
                prixVenteUnite: prixVenteUnite,
                devise: devise,
                seuilAlerteStock: seuilAlerteStock,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ProduitsTable, Produit>(table),
                  $$ProduitsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                categorieId = false,
                lotsRefs = false,
                lignesAchatRefs = false,
                lignesVenteRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (lotsRefs) db.lots,
                    if (lignesAchatRefs) db.lignesAchat,
                    if (lignesVenteRefs) db.lignesVente,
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
                        if (categorieId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.categorieId,
                            referencedTable: $$ProduitsTableReferences
                                ._categorieIdTable(db),
                            referencedColumn: $$ProduitsTableReferences
                                ._categorieIdTable(db)
                                .id,
                          ) as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (lotsRefs)
                        await $_getPrefetchedDataByColumns<
                          Produit,
                          $ProduitsTable,
                          Lot,
                          $LotsTable
                        >(
                          currentTable: table,
                          referencedTable: $$ProduitsTableReferences
                              ._lotsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ProduitsTableReferences(db, table, p0).lotsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'produit_id',
                          typedResults: items,
                        ),
                      if (lignesAchatRefs)
                        await $_getPrefetchedDataByColumns<
                          Produit,
                          $ProduitsTable,
                          LigneAchat,
                          $LignesAchatTable
                        >(
                          currentTable: table,
                          referencedTable: $$ProduitsTableReferences
                              ._lignesAchatRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ProduitsTableReferences(
                                db,
                                table,
                                p0,
                              ).lignesAchatRefs,
                          currentColumn: 'id',
                          referencedColumn: 'produit_id',
                          typedResults: items,
                        ),
                      if (lignesVenteRefs)
                        await $_getPrefetchedDataByColumns<
                          Produit,
                          $ProduitsTable,
                          LigneVente,
                          $LignesVenteTable
                        >(
                          currentTable: table,
                          referencedTable: $$ProduitsTableReferences
                              ._lignesVenteRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ProduitsTableReferences(
                                db,
                                table,
                                p0,
                              ).lignesVenteRefs,
                          currentColumn: 'id',
                          referencedColumn: 'produit_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$ProduitsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ProduitsTable,
      Produit,
      $$ProduitsTableFilterComposer,
      $$ProduitsTableOrderingComposer,
      $$ProduitsTableAnnotationComposer,
      $$ProduitsTableCreateCompanionBuilder,
      $$ProduitsTableUpdateCompanionBuilder,
      (Produit, $$ProduitsTableReferences),
      Produit,
      PrefetchHooks Function({
        bool categorieId,
        bool lotsRefs,
        bool lignesAchatRefs,
        bool lignesVenteRefs,
      })
    >;
typedef $$FournisseursTableCreateCompanionBuilder =
    FournisseursCompanion Function({
      Value<String> id,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
      Value<bool> deleted,
      Value<bool> synced,
      required String nom,
      Value<String?> telephone,
      Value<String?> adresse,
      Value<int> rowid,
    });
typedef $$FournisseursTableUpdateCompanionBuilder =
    FournisseursCompanion Function({
      Value<String> id,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
      Value<bool> deleted,
      Value<bool> synced,
      Value<String> nom,
      Value<String?> telephone,
      Value<String?> adresse,
      Value<int> rowid,
    });

final class $$FournisseursTableReferences
    extends BaseReferences<_$AppDatabase, $FournisseursTable, Fournisseur> {
  $$FournisseursTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$AchatsTable, List<Achat>> _achatsRefsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.achats,
    aliasName: 'fournisseurs__id__achats__fournisseur_id',
  );

  $$AchatsTableProcessedTableManager get achatsRefs {
    final manager = $$AchatsTableTableManager(
      $_db,
      $_db.achats,
    ).filter((f) => f.fournisseurId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_achatsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$FournisseursTableFilterComposer
    extends Composer<_$AppDatabase, $FournisseursTable> {
  $$FournisseursTableFilterComposer({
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

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get deleted => $composableBuilder(
    column: $table.deleted,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get synced => $composableBuilder(
    column: $table.synced,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get nom => $composableBuilder(
    column: $table.nom,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get telephone => $composableBuilder(
    column: $table.telephone,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get adresse => $composableBuilder(
    column: $table.adresse,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> achatsRefs(
    Expression<bool> Function($$AchatsTableFilterComposer f) f,
  ) {
    final $$AchatsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.achats,
      getReferencedColumn: (t) => t.fournisseurId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AchatsTableFilterComposer(
            $db: $db,
            $table: $db.achats,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$FournisseursTableOrderingComposer
    extends Composer<_$AppDatabase, $FournisseursTable> {
  $$FournisseursTableOrderingComposer({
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

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get deleted => $composableBuilder(
    column: $table.deleted,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get synced => $composableBuilder(
    column: $table.synced,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nom => $composableBuilder(
    column: $table.nom,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get telephone => $composableBuilder(
    column: $table.telephone,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get adresse => $composableBuilder(
    column: $table.adresse,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$FournisseursTableAnnotationComposer
    extends Composer<_$AppDatabase, $FournisseursTable> {
  $$FournisseursTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<bool> get deleted =>
      $composableBuilder(column: $table.deleted, builder: (column) => column);

  GeneratedColumn<bool> get synced =>
      $composableBuilder(column: $table.synced, builder: (column) => column);

  GeneratedColumn<String> get nom =>
      $composableBuilder(column: $table.nom, builder: (column) => column);

  GeneratedColumn<String> get telephone =>
      $composableBuilder(column: $table.telephone, builder: (column) => column);

  GeneratedColumn<String> get adresse =>
      $composableBuilder(column: $table.adresse, builder: (column) => column);

  Expression<T> achatsRefs<T extends Object>(
    Expression<T> Function($$AchatsTableAnnotationComposer a) f,
  ) {
    final $$AchatsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.achats,
      getReferencedColumn: (t) => t.fournisseurId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AchatsTableAnnotationComposer(
            $db: $db,
            $table: $db.achats,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$FournisseursTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $FournisseursTable,
          Fournisseur,
          $$FournisseursTableFilterComposer,
          $$FournisseursTableOrderingComposer,
          $$FournisseursTableAnnotationComposer,
          $$FournisseursTableCreateCompanionBuilder,
          $$FournisseursTableUpdateCompanionBuilder,
          (Fournisseur, $$FournisseursTableReferences),
          Fournisseur,
          PrefetchHooks Function({bool achatsRefs})
        > {
  $$FournisseursTableTableManager(_$AppDatabase db, $FournisseursTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$FournisseursTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$FournisseursTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$FournisseursTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<bool> deleted = const Value.absent(),
                Value<bool> synced = const Value.absent(),
                Value<String> nom = const Value.absent(),
                Value<String?> telephone = const Value.absent(),
                Value<String?> adresse = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => FournisseursCompanion(
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deleted: deleted,
                synced: synced,
                nom: nom,
                telephone: telephone,
                adresse: adresse,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<bool> deleted = const Value.absent(),
                Value<bool> synced = const Value.absent(),
                required String nom,
                Value<String?> telephone = const Value.absent(),
                Value<String?> adresse = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => FournisseursCompanion.insert(
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deleted: deleted,
                synced: synced,
                nom: nom,
                telephone: telephone,
                adresse: adresse,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$FournisseursTable, Fournisseur>(table),
                  $$FournisseursTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({achatsRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [if (achatsRefs) db.achats],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (achatsRefs)
                    await $_getPrefetchedDataByColumns<
                      Fournisseur,
                      $FournisseursTable,
                      Achat,
                      $AchatsTable
                    >(
                      currentTable: table,
                      referencedTable: $$FournisseursTableReferences
                          ._achatsRefsTable(db),
                      managerFromTypedResult: (p0) =>
                          $$FournisseursTableReferences(
                            db,
                            table,
                            p0,
                          ).achatsRefs,
                      currentColumn: 'id',
                      referencedColumn: 'fournisseur_id',
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$FournisseursTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $FournisseursTable,
      Fournisseur,
      $$FournisseursTableFilterComposer,
      $$FournisseursTableOrderingComposer,
      $$FournisseursTableAnnotationComposer,
      $$FournisseursTableCreateCompanionBuilder,
      $$FournisseursTableUpdateCompanionBuilder,
      (Fournisseur, $$FournisseursTableReferences),
      Fournisseur,
      PrefetchHooks Function({bool achatsRefs})
    >;
typedef $$ClientsTableCreateCompanionBuilder = ClientsCompanion Function({
  Value<String> id,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
  Value<bool> deleted,
  Value<bool> synced,
  required String nom,
  Value<String?> telephone,
  Value<TypeClient> type,
  Value<int> rowid,
});
typedef $$ClientsTableUpdateCompanionBuilder = ClientsCompanion Function({
  Value<String> id,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
  Value<bool> deleted,
  Value<bool> synced,
  Value<String> nom,
  Value<String?> telephone,
  Value<TypeClient> type,
  Value<int> rowid,
});

final class $$ClientsTableReferences
    extends BaseReferences<_$AppDatabase, $ClientsTable, Client> {
  $$ClientsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$VentesTable, List<Vente>> _ventesRefsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.ventes,
    aliasName: 'clients__id__ventes__client_id',
  );

  $$VentesTableProcessedTableManager get ventesRefs {
    final manager = $$VentesTableTableManager(
      $_db,
      $_db.ventes,
    ).filter((f) => f.clientId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_ventesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$DettesTable, List<Dette>> _dettesRefsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.dettes,
    aliasName: 'clients__id__dettes__client_id',
  );

  $$DettesTableProcessedTableManager get dettesRefs {
    final manager = $$DettesTableTableManager(
      $_db,
      $_db.dettes,
    ).filter((f) => f.clientId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_dettesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$ClientsTableFilterComposer
    extends Composer<_$AppDatabase, $ClientsTable> {
  $$ClientsTableFilterComposer({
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

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get deleted => $composableBuilder(
    column: $table.deleted,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get synced => $composableBuilder(
    column: $table.synced,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get nom => $composableBuilder(
    column: $table.nom,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get telephone => $composableBuilder(
    column: $table.telephone,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<TypeClient, TypeClient, String> get type =>
      $composableBuilder(
        column: $table.type,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  Expression<bool> ventesRefs(
    Expression<bool> Function($$VentesTableFilterComposer f) f,
  ) {
    final $$VentesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.ventes,
      getReferencedColumn: (t) => t.clientId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$VentesTableFilterComposer(
            $db: $db,
            $table: $db.ventes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> dettesRefs(
    Expression<bool> Function($$DettesTableFilterComposer f) f,
  ) {
    final $$DettesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.dettes,
      getReferencedColumn: (t) => t.clientId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DettesTableFilterComposer(
            $db: $db,
            $table: $db.dettes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$ClientsTableOrderingComposer
    extends Composer<_$AppDatabase, $ClientsTable> {
  $$ClientsTableOrderingComposer({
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

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get deleted => $composableBuilder(
    column: $table.deleted,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get synced => $composableBuilder(
    column: $table.synced,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nom => $composableBuilder(
    column: $table.nom,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get telephone => $composableBuilder(
    column: $table.telephone,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ClientsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ClientsTable> {
  $$ClientsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<bool> get deleted =>
      $composableBuilder(column: $table.deleted, builder: (column) => column);

  GeneratedColumn<bool> get synced =>
      $composableBuilder(column: $table.synced, builder: (column) => column);

  GeneratedColumn<String> get nom =>
      $composableBuilder(column: $table.nom, builder: (column) => column);

  GeneratedColumn<String> get telephone =>
      $composableBuilder(column: $table.telephone, builder: (column) => column);

  GeneratedColumnWithTypeConverter<TypeClient, String> get type =>
      $composableBuilder(column: $table.type, builder: (column) => column);

  Expression<T> ventesRefs<T extends Object>(
    Expression<T> Function($$VentesTableAnnotationComposer a) f,
  ) {
    final $$VentesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.ventes,
      getReferencedColumn: (t) => t.clientId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$VentesTableAnnotationComposer(
            $db: $db,
            $table: $db.ventes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> dettesRefs<T extends Object>(
    Expression<T> Function($$DettesTableAnnotationComposer a) f,
  ) {
    final $$DettesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.dettes,
      getReferencedColumn: (t) => t.clientId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DettesTableAnnotationComposer(
            $db: $db,
            $table: $db.dettes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$ClientsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ClientsTable,
          Client,
          $$ClientsTableFilterComposer,
          $$ClientsTableOrderingComposer,
          $$ClientsTableAnnotationComposer,
          $$ClientsTableCreateCompanionBuilder,
          $$ClientsTableUpdateCompanionBuilder,
          (Client, $$ClientsTableReferences),
          Client,
          PrefetchHooks Function({bool ventesRefs, bool dettesRefs})
        > {
  $$ClientsTableTableManager(_$AppDatabase db, $ClientsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ClientsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ClientsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ClientsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<bool> deleted = const Value.absent(),
                Value<bool> synced = const Value.absent(),
                Value<String> nom = const Value.absent(),
                Value<String?> telephone = const Value.absent(),
                Value<TypeClient> type = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ClientsCompanion(
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deleted: deleted,
                synced: synced,
                nom: nom,
                telephone: telephone,
                type: type,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<bool> deleted = const Value.absent(),
                Value<bool> synced = const Value.absent(),
                required String nom,
                Value<String?> telephone = const Value.absent(),
                Value<TypeClient> type = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ClientsCompanion.insert(
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deleted: deleted,
                synced: synced,
                nom: nom,
                telephone: telephone,
                type: type,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ClientsTable, Client>(table),
                  $$ClientsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({ventesRefs = false, dettesRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [
                if (ventesRefs) db.ventes,
                if (dettesRefs) db.dettes,
              ],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (ventesRefs)
                    await $_getPrefetchedDataByColumns<
                      Client,
                      $ClientsTable,
                      Vente,
                      $VentesTable
                    >(
                      currentTable: table,
                      referencedTable: $$ClientsTableReferences
                          ._ventesRefsTable(db),
                      managerFromTypedResult: (p0) =>
                          $$ClientsTableReferences(db, table, p0).ventesRefs,
                      currentColumn: 'id',
                      referencedColumn: 'client_id',
                      typedResults: items,
                    ),
                  if (dettesRefs)
                    await $_getPrefetchedDataByColumns<
                      Client,
                      $ClientsTable,
                      Dette,
                      $DettesTable
                    >(
                      currentTable: table,
                      referencedTable: $$ClientsTableReferences
                          ._dettesRefsTable(db),
                      managerFromTypedResult: (p0) =>
                          $$ClientsTableReferences(db, table, p0).dettesRefs,
                      currentColumn: 'id',
                      referencedColumn: 'client_id',
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$ClientsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ClientsTable,
      Client,
      $$ClientsTableFilterComposer,
      $$ClientsTableOrderingComposer,
      $$ClientsTableAnnotationComposer,
      $$ClientsTableCreateCompanionBuilder,
      $$ClientsTableUpdateCompanionBuilder,
      (Client, $$ClientsTableReferences),
      Client,
      PrefetchHooks Function({bool ventesRefs, bool dettesRefs})
    >;
typedef $$LotsTableCreateCompanionBuilder = LotsCompanion Function({
  Value<String> id,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
  Value<bool> deleted,
  Value<bool> synced,
  required String produitId,
  Value<String?> numeroLot,
  required DateTime dateExpiration,
  required int quantiteInitialeUnites,
  required int quantiteRestanteUnites,
  Value<int> prixAchatUnitaire,
  required Devise devise,
  Value<String?> motifRetrait,
  Value<DateTime?> retireLe,
  Value<int> rowid,
});
typedef $$LotsTableUpdateCompanionBuilder = LotsCompanion Function({
  Value<String> id,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
  Value<bool> deleted,
  Value<bool> synced,
  Value<String> produitId,
  Value<String?> numeroLot,
  Value<DateTime> dateExpiration,
  Value<int> quantiteInitialeUnites,
  Value<int> quantiteRestanteUnites,
  Value<int> prixAchatUnitaire,
  Value<Devise> devise,
  Value<String?> motifRetrait,
  Value<DateTime?> retireLe,
  Value<int> rowid,
});

final class $$LotsTableReferences
    extends BaseReferences<_$AppDatabase, $LotsTable, Lot> {
  $$LotsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $ProduitsTable _produitIdTable(_$AppDatabase db) =>
      db.produits.createAlias('lots__produit_id__produits__id');

  $$ProduitsTableProcessedTableManager get produitId {
    final $_column = $_itemColumn<String>('produit_id')!;

    final manager = $$ProduitsTableTableManager(
      $_db,
      $_db.produits,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_produitIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$MouvementsLotsTable, List<MouvementLot>>
  _mouvementsLotsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.mouvementsLots,
    aliasName: 'lots__id__mouvements_lots__lot_id',
  );

  $$MouvementsLotsTableProcessedTableManager get mouvementsLotsRefs {
    final manager = $$MouvementsLotsTableTableManager(
      $_db,
      $_db.mouvementsLots,
    ).filter((f) => f.lotId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_mouvementsLotsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$LignesAchatTable, List<LigneAchat>>
  _lignesAchatRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.lignesAchat,
    aliasName: 'lots__id__lignes_achat__lot_id',
  );

  $$LignesAchatTableProcessedTableManager get lignesAchatRefs {
    final manager = $$LignesAchatTableTableManager(
      $_db,
      $_db.lignesAchat,
    ).filter((f) => f.lotId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_lignesAchatRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$LignesVenteTable, List<LigneVente>>
  _lignesVenteRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.lignesVente,
    aliasName: 'lots__id__lignes_vente__lot_id',
  );

  $$LignesVenteTableProcessedTableManager get lignesVenteRefs {
    final manager = $$LignesVenteTableTableManager(
      $_db,
      $_db.lignesVente,
    ).filter((f) => f.lotId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_lignesVenteRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$LotsTableFilterComposer extends Composer<_$AppDatabase, $LotsTable> {
  $$LotsTableFilterComposer({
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

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get deleted => $composableBuilder(
    column: $table.deleted,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get synced => $composableBuilder(
    column: $table.synced,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get numeroLot => $composableBuilder(
    column: $table.numeroLot,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get dateExpiration => $composableBuilder(
    column: $table.dateExpiration,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get quantiteInitialeUnites => $composableBuilder(
    column: $table.quantiteInitialeUnites,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get quantiteRestanteUnites => $composableBuilder(
    column: $table.quantiteRestanteUnites,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get prixAchatUnitaire => $composableBuilder(
    column: $table.prixAchatUnitaire,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<Devise, Devise, String> get devise =>
      $composableBuilder(
        column: $table.devise,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<String> get motifRetrait => $composableBuilder(
    column: $table.motifRetrait,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get retireLe => $composableBuilder(
    column: $table.retireLe,
    builder: (column) => ColumnFilters(column),
  );

  $$ProduitsTableFilterComposer get produitId {
    final $$ProduitsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.produitId,
      referencedTable: $db.produits,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProduitsTableFilterComposer(
            $db: $db,
            $table: $db.produits,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> mouvementsLotsRefs(
    Expression<bool> Function($$MouvementsLotsTableFilterComposer f) f,
  ) {
    final $$MouvementsLotsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.mouvementsLots,
      getReferencedColumn: (t) => t.lotId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MouvementsLotsTableFilterComposer(
            $db: $db,
            $table: $db.mouvementsLots,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> lignesAchatRefs(
    Expression<bool> Function($$LignesAchatTableFilterComposer f) f,
  ) {
    final $$LignesAchatTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.lignesAchat,
      getReferencedColumn: (t) => t.lotId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LignesAchatTableFilterComposer(
            $db: $db,
            $table: $db.lignesAchat,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> lignesVenteRefs(
    Expression<bool> Function($$LignesVenteTableFilterComposer f) f,
  ) {
    final $$LignesVenteTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.lignesVente,
      getReferencedColumn: (t) => t.lotId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LignesVenteTableFilterComposer(
            $db: $db,
            $table: $db.lignesVente,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$LotsTableOrderingComposer extends Composer<_$AppDatabase, $LotsTable> {
  $$LotsTableOrderingComposer({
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

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get deleted => $composableBuilder(
    column: $table.deleted,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get synced => $composableBuilder(
    column: $table.synced,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get numeroLot => $composableBuilder(
    column: $table.numeroLot,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get dateExpiration => $composableBuilder(
    column: $table.dateExpiration,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get quantiteInitialeUnites => $composableBuilder(
    column: $table.quantiteInitialeUnites,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get quantiteRestanteUnites => $composableBuilder(
    column: $table.quantiteRestanteUnites,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get prixAchatUnitaire => $composableBuilder(
    column: $table.prixAchatUnitaire,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get devise => $composableBuilder(
    column: $table.devise,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get motifRetrait => $composableBuilder(
    column: $table.motifRetrait,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get retireLe => $composableBuilder(
    column: $table.retireLe,
    builder: (column) => ColumnOrderings(column),
  );

  $$ProduitsTableOrderingComposer get produitId {
    final $$ProduitsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.produitId,
      referencedTable: $db.produits,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProduitsTableOrderingComposer(
            $db: $db,
            $table: $db.produits,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$LotsTableAnnotationComposer
    extends Composer<_$AppDatabase, $LotsTable> {
  $$LotsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<bool> get deleted =>
      $composableBuilder(column: $table.deleted, builder: (column) => column);

  GeneratedColumn<bool> get synced =>
      $composableBuilder(column: $table.synced, builder: (column) => column);

  GeneratedColumn<String> get numeroLot =>
      $composableBuilder(column: $table.numeroLot, builder: (column) => column);

  GeneratedColumn<DateTime> get dateExpiration => $composableBuilder(
    column: $table.dateExpiration,
    builder: (column) => column,
  );

  GeneratedColumn<int> get quantiteInitialeUnites => $composableBuilder(
    column: $table.quantiteInitialeUnites,
    builder: (column) => column,
  );

  GeneratedColumn<int> get quantiteRestanteUnites => $composableBuilder(
    column: $table.quantiteRestanteUnites,
    builder: (column) => column,
  );

  GeneratedColumn<int> get prixAchatUnitaire => $composableBuilder(
    column: $table.prixAchatUnitaire,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<Devise, String> get devise =>
      $composableBuilder(column: $table.devise, builder: (column) => column);

  GeneratedColumn<String> get motifRetrait => $composableBuilder(
    column: $table.motifRetrait,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get retireLe =>
      $composableBuilder(column: $table.retireLe, builder: (column) => column);

  $$ProduitsTableAnnotationComposer get produitId {
    final $$ProduitsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.produitId,
      referencedTable: $db.produits,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProduitsTableAnnotationComposer(
            $db: $db,
            $table: $db.produits,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> mouvementsLotsRefs<T extends Object>(
    Expression<T> Function($$MouvementsLotsTableAnnotationComposer a) f,
  ) {
    final $$MouvementsLotsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.mouvementsLots,
      getReferencedColumn: (t) => t.lotId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MouvementsLotsTableAnnotationComposer(
            $db: $db,
            $table: $db.mouvementsLots,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> lignesAchatRefs<T extends Object>(
    Expression<T> Function($$LignesAchatTableAnnotationComposer a) f,
  ) {
    final $$LignesAchatTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.lignesAchat,
      getReferencedColumn: (t) => t.lotId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LignesAchatTableAnnotationComposer(
            $db: $db,
            $table: $db.lignesAchat,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> lignesVenteRefs<T extends Object>(
    Expression<T> Function($$LignesVenteTableAnnotationComposer a) f,
  ) {
    final $$LignesVenteTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.lignesVente,
      getReferencedColumn: (t) => t.lotId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LignesVenteTableAnnotationComposer(
            $db: $db,
            $table: $db.lignesVente,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$LotsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $LotsTable,
          Lot,
          $$LotsTableFilterComposer,
          $$LotsTableOrderingComposer,
          $$LotsTableAnnotationComposer,
          $$LotsTableCreateCompanionBuilder,
          $$LotsTableUpdateCompanionBuilder,
          (Lot, $$LotsTableReferences),
          Lot,
          PrefetchHooks Function({
            bool produitId,
            bool mouvementsLotsRefs,
            bool lignesAchatRefs,
            bool lignesVenteRefs,
          })
        > {
  $$LotsTableTableManager(_$AppDatabase db, $LotsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LotsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$LotsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$LotsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<bool> deleted = const Value.absent(),
                Value<bool> synced = const Value.absent(),
                Value<String> produitId = const Value.absent(),
                Value<String?> numeroLot = const Value.absent(),
                Value<DateTime> dateExpiration = const Value.absent(),
                Value<int> quantiteInitialeUnites = const Value.absent(),
                Value<int> quantiteRestanteUnites = const Value.absent(),
                Value<int> prixAchatUnitaire = const Value.absent(),
                Value<Devise> devise = const Value.absent(),
                Value<String?> motifRetrait = const Value.absent(),
                Value<DateTime?> retireLe = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LotsCompanion(
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deleted: deleted,
                synced: synced,
                produitId: produitId,
                numeroLot: numeroLot,
                dateExpiration: dateExpiration,
                quantiteInitialeUnites: quantiteInitialeUnites,
                quantiteRestanteUnites: quantiteRestanteUnites,
                prixAchatUnitaire: prixAchatUnitaire,
                devise: devise,
                motifRetrait: motifRetrait,
                retireLe: retireLe,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<bool> deleted = const Value.absent(),
                Value<bool> synced = const Value.absent(),
                required String produitId,
                Value<String?> numeroLot = const Value.absent(),
                required DateTime dateExpiration,
                required int quantiteInitialeUnites,
                required int quantiteRestanteUnites,
                Value<int> prixAchatUnitaire = const Value.absent(),
                required Devise devise,
                Value<String?> motifRetrait = const Value.absent(),
                Value<DateTime?> retireLe = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LotsCompanion.insert(
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deleted: deleted,
                synced: synced,
                produitId: produitId,
                numeroLot: numeroLot,
                dateExpiration: dateExpiration,
                quantiteInitialeUnites: quantiteInitialeUnites,
                quantiteRestanteUnites: quantiteRestanteUnites,
                prixAchatUnitaire: prixAchatUnitaire,
                devise: devise,
                motifRetrait: motifRetrait,
                retireLe: retireLe,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$LotsTable, Lot>(table),
                  $$LotsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                produitId = false,
                mouvementsLotsRefs = false,
                lignesAchatRefs = false,
                lignesVenteRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (mouvementsLotsRefs) db.mouvementsLots,
                    if (lignesAchatRefs) db.lignesAchat,
                    if (lignesVenteRefs) db.lignesVente,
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
                        if (produitId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.produitId,
                            referencedTable: $$LotsTableReferences
                                ._produitIdTable(db),
                            referencedColumn: $$LotsTableReferences
                                ._produitIdTable(db)
                                .id,
                          ) as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (mouvementsLotsRefs)
                        await $_getPrefetchedDataByColumns<
                          Lot,
                          $LotsTable,
                          MouvementLot,
                          $MouvementsLotsTable
                        >(
                          currentTable: table,
                          referencedTable: $$LotsTableReferences
                              ._mouvementsLotsRefsTable(db),
                          managerFromTypedResult: (p0) => $$LotsTableReferences(
                            db,
                            table,
                            p0,
                          ).mouvementsLotsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'lot_id',
                          typedResults: items,
                        ),
                      if (lignesAchatRefs)
                        await $_getPrefetchedDataByColumns<
                          Lot,
                          $LotsTable,
                          LigneAchat,
                          $LignesAchatTable
                        >(
                          currentTable: table,
                          referencedTable: $$LotsTableReferences
                              ._lignesAchatRefsTable(db),
                          managerFromTypedResult: (p0) => $$LotsTableReferences(
                            db,
                            table,
                            p0,
                          ).lignesAchatRefs,
                          currentColumn: 'id',
                          referencedColumn: 'lot_id',
                          typedResults: items,
                        ),
                      if (lignesVenteRefs)
                        await $_getPrefetchedDataByColumns<
                          Lot,
                          $LotsTable,
                          LigneVente,
                          $LignesVenteTable
                        >(
                          currentTable: table,
                          referencedTable: $$LotsTableReferences
                              ._lignesVenteRefsTable(db),
                          managerFromTypedResult: (p0) => $$LotsTableReferences(
                            db,
                            table,
                            p0,
                          ).lignesVenteRefs,
                          currentColumn: 'id',
                          referencedColumn: 'lot_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$LotsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $LotsTable,
      Lot,
      $$LotsTableFilterComposer,
      $$LotsTableOrderingComposer,
      $$LotsTableAnnotationComposer,
      $$LotsTableCreateCompanionBuilder,
      $$LotsTableUpdateCompanionBuilder,
      (Lot, $$LotsTableReferences),
      Lot,
      PrefetchHooks Function({
        bool produitId,
        bool mouvementsLotsRefs,
        bool lignesAchatRefs,
        bool lignesVenteRefs,
      })
    >;
typedef $$MouvementsLotsTableCreateCompanionBuilder =
    MouvementsLotsCompanion Function({
      Value<String> id,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
      Value<bool> deleted,
      Value<bool> synced,
      required String lotId,
      required int delta,
      Value<DateTime> date,
      Value<int> rowid,
    });
typedef $$MouvementsLotsTableUpdateCompanionBuilder =
    MouvementsLotsCompanion Function({
      Value<String> id,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
      Value<bool> deleted,
      Value<bool> synced,
      Value<String> lotId,
      Value<int> delta,
      Value<DateTime> date,
      Value<int> rowid,
    });

final class $$MouvementsLotsTableReferences
    extends BaseReferences<_$AppDatabase, $MouvementsLotsTable, MouvementLot> {
  $$MouvementsLotsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $LotsTable _lotIdTable(_$AppDatabase db) =>
      db.lots.createAlias('mouvements_lots__lot_id__lots__id');

  $$LotsTableProcessedTableManager get lotId {
    final $_column = $_itemColumn<String>('lot_id')!;

    final manager = $$LotsTableTableManager(
      $_db,
      $_db.lots,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_lotIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$MouvementsLotsTableFilterComposer
    extends Composer<_$AppDatabase, $MouvementsLotsTable> {
  $$MouvementsLotsTableFilterComposer({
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

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get deleted => $composableBuilder(
    column: $table.deleted,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get synced => $composableBuilder(
    column: $table.synced,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get delta => $composableBuilder(
    column: $table.delta,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnFilters(column),
  );

  $$LotsTableFilterComposer get lotId {
    final $$LotsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.lotId,
      referencedTable: $db.lots,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LotsTableFilterComposer(
            $db: $db,
            $table: $db.lots,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$MouvementsLotsTableOrderingComposer
    extends Composer<_$AppDatabase, $MouvementsLotsTable> {
  $$MouvementsLotsTableOrderingComposer({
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

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get deleted => $composableBuilder(
    column: $table.deleted,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get synced => $composableBuilder(
    column: $table.synced,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get delta => $composableBuilder(
    column: $table.delta,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnOrderings(column),
  );

  $$LotsTableOrderingComposer get lotId {
    final $$LotsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.lotId,
      referencedTable: $db.lots,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LotsTableOrderingComposer(
            $db: $db,
            $table: $db.lots,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$MouvementsLotsTableAnnotationComposer
    extends Composer<_$AppDatabase, $MouvementsLotsTable> {
  $$MouvementsLotsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<bool> get deleted =>
      $composableBuilder(column: $table.deleted, builder: (column) => column);

  GeneratedColumn<bool> get synced =>
      $composableBuilder(column: $table.synced, builder: (column) => column);

  GeneratedColumn<int> get delta =>
      $composableBuilder(column: $table.delta, builder: (column) => column);

  GeneratedColumn<DateTime> get date =>
      $composableBuilder(column: $table.date, builder: (column) => column);

  $$LotsTableAnnotationComposer get lotId {
    final $$LotsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.lotId,
      referencedTable: $db.lots,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LotsTableAnnotationComposer(
            $db: $db,
            $table: $db.lots,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$MouvementsLotsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $MouvementsLotsTable,
          MouvementLot,
          $$MouvementsLotsTableFilterComposer,
          $$MouvementsLotsTableOrderingComposer,
          $$MouvementsLotsTableAnnotationComposer,
          $$MouvementsLotsTableCreateCompanionBuilder,
          $$MouvementsLotsTableUpdateCompanionBuilder,
          (MouvementLot, $$MouvementsLotsTableReferences),
          MouvementLot,
          PrefetchHooks Function({bool lotId})
        > {
  $$MouvementsLotsTableTableManager(
    _$AppDatabase db,
    $MouvementsLotsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$MouvementsLotsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$MouvementsLotsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$MouvementsLotsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<bool> deleted = const Value.absent(),
                Value<bool> synced = const Value.absent(),
                Value<String> lotId = const Value.absent(),
                Value<int> delta = const Value.absent(),
                Value<DateTime> date = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => MouvementsLotsCompanion(
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deleted: deleted,
                synced: synced,
                lotId: lotId,
                delta: delta,
                date: date,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<bool> deleted = const Value.absent(),
                Value<bool> synced = const Value.absent(),
                required String lotId,
                required int delta,
                Value<DateTime> date = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => MouvementsLotsCompanion.insert(
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deleted: deleted,
                synced: synced,
                lotId: lotId,
                delta: delta,
                date: date,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$MouvementsLotsTable, MouvementLot>(table),
                  $$MouvementsLotsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({lotId = false}) {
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
                    if (lotId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.lotId,
                        referencedTable: $$MouvementsLotsTableReferences
                            ._lotIdTable(db),
                        referencedColumn: $$MouvementsLotsTableReferences
                            ._lotIdTable(db)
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

typedef $$MouvementsLotsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $MouvementsLotsTable,
      MouvementLot,
      $$MouvementsLotsTableFilterComposer,
      $$MouvementsLotsTableOrderingComposer,
      $$MouvementsLotsTableAnnotationComposer,
      $$MouvementsLotsTableCreateCompanionBuilder,
      $$MouvementsLotsTableUpdateCompanionBuilder,
      (MouvementLot, $$MouvementsLotsTableReferences),
      MouvementLot,
      PrefetchHooks Function({bool lotId})
    >;
typedef $$UtilisateursTableCreateCompanionBuilder =
    UtilisateursCompanion Function({
      Value<String> id,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
      Value<bool> deleted,
      Value<bool> synced,
      required String nom,
      required String codePinHache,
      required RoleUtilisateur role,
      Value<bool> actif,
      Value<int> rowid,
    });
typedef $$UtilisateursTableUpdateCompanionBuilder =
    UtilisateursCompanion Function({
      Value<String> id,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
      Value<bool> deleted,
      Value<bool> synced,
      Value<String> nom,
      Value<String> codePinHache,
      Value<RoleUtilisateur> role,
      Value<bool> actif,
      Value<int> rowid,
    });

final class $$UtilisateursTableReferences
    extends BaseReferences<_$AppDatabase, $UtilisateursTable, Utilisateur> {
  $$UtilisateursTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$AchatsTable, List<Achat>> _achatsRefsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.achats,
    aliasName: 'utilisateurs__id__achats__utilisateur_id',
  );

  $$AchatsTableProcessedTableManager get achatsRefs {
    final manager = $$AchatsTableTableManager(
      $_db,
      $_db.achats,
    ).filter((f) => f.utilisateurId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_achatsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$VentesTable, List<Vente>> _ventesRefsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.ventes,
    aliasName: 'utilisateurs__id__ventes__utilisateur_id',
  );

  $$VentesTableProcessedTableManager get ventesRefs {
    final manager = $$VentesTableTableManager(
      $_db,
      $_db.ventes,
    ).filter((f) => f.utilisateurId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_ventesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$PaiementsDetteTable, List<PaiementDette>>
  _paiementsDetteRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.paiementsDette,
    aliasName: 'utilisateurs__id__paiements_dette__utilisateur_id',
  );

  $$PaiementsDetteTableProcessedTableManager get paiementsDetteRefs {
    final manager = $$PaiementsDetteTableTableManager(
      $_db,
      $_db.paiementsDette,
    ).filter((f) => f.utilisateurId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_paiementsDetteRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$CloturesCaisseTable, List<ClotureCaisse>>
  _cloturesCaisseRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.cloturesCaisse,
    aliasName: 'utilisateurs__id__clotures_caisse__utilisateur_id',
  );

  $$CloturesCaisseTableProcessedTableManager get cloturesCaisseRefs {
    final manager = $$CloturesCaisseTableTableManager(
      $_db,
      $_db.cloturesCaisse,
    ).filter((f) => f.utilisateurId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_cloturesCaisseRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$JournalAuditTable, List<EntreeAudit>>
  _journalAuditRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.journalAudit,
    aliasName: 'utilisateurs__id__journal_audit__utilisateur_id',
  );

  $$JournalAuditTableProcessedTableManager get journalAuditRefs {
    final manager = $$JournalAuditTableTableManager(
      $_db,
      $_db.journalAudit,
    ).filter((f) => f.utilisateurId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_journalAuditRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$UtilisateursTableFilterComposer
    extends Composer<_$AppDatabase, $UtilisateursTable> {
  $$UtilisateursTableFilterComposer({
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

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get deleted => $composableBuilder(
    column: $table.deleted,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get synced => $composableBuilder(
    column: $table.synced,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get nom => $composableBuilder(
    column: $table.nom,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get codePinHache => $composableBuilder(
    column: $table.codePinHache,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<RoleUtilisateur, RoleUtilisateur, String>
  get role => $composableBuilder(
    column: $table.role,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<bool> get actif => $composableBuilder(
    column: $table.actif,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> achatsRefs(
    Expression<bool> Function($$AchatsTableFilterComposer f) f,
  ) {
    final $$AchatsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.achats,
      getReferencedColumn: (t) => t.utilisateurId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AchatsTableFilterComposer(
            $db: $db,
            $table: $db.achats,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> ventesRefs(
    Expression<bool> Function($$VentesTableFilterComposer f) f,
  ) {
    final $$VentesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.ventes,
      getReferencedColumn: (t) => t.utilisateurId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$VentesTableFilterComposer(
            $db: $db,
            $table: $db.ventes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> paiementsDetteRefs(
    Expression<bool> Function($$PaiementsDetteTableFilterComposer f) f,
  ) {
    final $$PaiementsDetteTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.paiementsDette,
      getReferencedColumn: (t) => t.utilisateurId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PaiementsDetteTableFilterComposer(
            $db: $db,
            $table: $db.paiementsDette,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> cloturesCaisseRefs(
    Expression<bool> Function($$CloturesCaisseTableFilterComposer f) f,
  ) {
    final $$CloturesCaisseTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.cloturesCaisse,
      getReferencedColumn: (t) => t.utilisateurId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CloturesCaisseTableFilterComposer(
            $db: $db,
            $table: $db.cloturesCaisse,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> journalAuditRefs(
    Expression<bool> Function($$JournalAuditTableFilterComposer f) f,
  ) {
    final $$JournalAuditTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.journalAudit,
      getReferencedColumn: (t) => t.utilisateurId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$JournalAuditTableFilterComposer(
            $db: $db,
            $table: $db.journalAudit,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$UtilisateursTableOrderingComposer
    extends Composer<_$AppDatabase, $UtilisateursTable> {
  $$UtilisateursTableOrderingComposer({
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

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get deleted => $composableBuilder(
    column: $table.deleted,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get synced => $composableBuilder(
    column: $table.synced,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nom => $composableBuilder(
    column: $table.nom,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get codePinHache => $composableBuilder(
    column: $table.codePinHache,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get role => $composableBuilder(
    column: $table.role,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get actif => $composableBuilder(
    column: $table.actif,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$UtilisateursTableAnnotationComposer
    extends Composer<_$AppDatabase, $UtilisateursTable> {
  $$UtilisateursTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<bool> get deleted =>
      $composableBuilder(column: $table.deleted, builder: (column) => column);

  GeneratedColumn<bool> get synced =>
      $composableBuilder(column: $table.synced, builder: (column) => column);

  GeneratedColumn<String> get nom =>
      $composableBuilder(column: $table.nom, builder: (column) => column);

  GeneratedColumn<String> get codePinHache => $composableBuilder(
    column: $table.codePinHache,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<RoleUtilisateur, String> get role =>
      $composableBuilder(column: $table.role, builder: (column) => column);

  GeneratedColumn<bool> get actif =>
      $composableBuilder(column: $table.actif, builder: (column) => column);

  Expression<T> achatsRefs<T extends Object>(
    Expression<T> Function($$AchatsTableAnnotationComposer a) f,
  ) {
    final $$AchatsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.achats,
      getReferencedColumn: (t) => t.utilisateurId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AchatsTableAnnotationComposer(
            $db: $db,
            $table: $db.achats,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> ventesRefs<T extends Object>(
    Expression<T> Function($$VentesTableAnnotationComposer a) f,
  ) {
    final $$VentesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.ventes,
      getReferencedColumn: (t) => t.utilisateurId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$VentesTableAnnotationComposer(
            $db: $db,
            $table: $db.ventes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> paiementsDetteRefs<T extends Object>(
    Expression<T> Function($$PaiementsDetteTableAnnotationComposer a) f,
  ) {
    final $$PaiementsDetteTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.paiementsDette,
      getReferencedColumn: (t) => t.utilisateurId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PaiementsDetteTableAnnotationComposer(
            $db: $db,
            $table: $db.paiementsDette,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> cloturesCaisseRefs<T extends Object>(
    Expression<T> Function($$CloturesCaisseTableAnnotationComposer a) f,
  ) {
    final $$CloturesCaisseTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.cloturesCaisse,
      getReferencedColumn: (t) => t.utilisateurId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CloturesCaisseTableAnnotationComposer(
            $db: $db,
            $table: $db.cloturesCaisse,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> journalAuditRefs<T extends Object>(
    Expression<T> Function($$JournalAuditTableAnnotationComposer a) f,
  ) {
    final $$JournalAuditTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.journalAudit,
      getReferencedColumn: (t) => t.utilisateurId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$JournalAuditTableAnnotationComposer(
            $db: $db,
            $table: $db.journalAudit,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$UtilisateursTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $UtilisateursTable,
          Utilisateur,
          $$UtilisateursTableFilterComposer,
          $$UtilisateursTableOrderingComposer,
          $$UtilisateursTableAnnotationComposer,
          $$UtilisateursTableCreateCompanionBuilder,
          $$UtilisateursTableUpdateCompanionBuilder,
          (Utilisateur, $$UtilisateursTableReferences),
          Utilisateur,
          PrefetchHooks Function({
            bool achatsRefs,
            bool ventesRefs,
            bool paiementsDetteRefs,
            bool cloturesCaisseRefs,
            bool journalAuditRefs,
          })
        > {
  $$UtilisateursTableTableManager(_$AppDatabase db, $UtilisateursTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$UtilisateursTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$UtilisateursTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$UtilisateursTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<bool> deleted = const Value.absent(),
                Value<bool> synced = const Value.absent(),
                Value<String> nom = const Value.absent(),
                Value<String> codePinHache = const Value.absent(),
                Value<RoleUtilisateur> role = const Value.absent(),
                Value<bool> actif = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => UtilisateursCompanion(
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deleted: deleted,
                synced: synced,
                nom: nom,
                codePinHache: codePinHache,
                role: role,
                actif: actif,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<bool> deleted = const Value.absent(),
                Value<bool> synced = const Value.absent(),
                required String nom,
                required String codePinHache,
                required RoleUtilisateur role,
                Value<bool> actif = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => UtilisateursCompanion.insert(
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deleted: deleted,
                synced: synced,
                nom: nom,
                codePinHache: codePinHache,
                role: role,
                actif: actif,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$UtilisateursTable, Utilisateur>(table),
                  $$UtilisateursTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                achatsRefs = false,
                ventesRefs = false,
                paiementsDetteRefs = false,
                cloturesCaisseRefs = false,
                journalAuditRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (achatsRefs) db.achats,
                    if (ventesRefs) db.ventes,
                    if (paiementsDetteRefs) db.paiementsDette,
                    if (cloturesCaisseRefs) db.cloturesCaisse,
                    if (journalAuditRefs) db.journalAudit,
                  ],
                  addJoins: null,
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (achatsRefs)
                        await $_getPrefetchedDataByColumns<
                          Utilisateur,
                          $UtilisateursTable,
                          Achat,
                          $AchatsTable
                        >(
                          currentTable: table,
                          referencedTable: $$UtilisateursTableReferences
                              ._achatsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$UtilisateursTableReferences(
                                db,
                                table,
                                p0,
                              ).achatsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'utilisateur_id',
                          typedResults: items,
                        ),
                      if (ventesRefs)
                        await $_getPrefetchedDataByColumns<
                          Utilisateur,
                          $UtilisateursTable,
                          Vente,
                          $VentesTable
                        >(
                          currentTable: table,
                          referencedTable: $$UtilisateursTableReferences
                              ._ventesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$UtilisateursTableReferences(
                                db,
                                table,
                                p0,
                              ).ventesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'utilisateur_id',
                          typedResults: items,
                        ),
                      if (paiementsDetteRefs)
                        await $_getPrefetchedDataByColumns<
                          Utilisateur,
                          $UtilisateursTable,
                          PaiementDette,
                          $PaiementsDetteTable
                        >(
                          currentTable: table,
                          referencedTable: $$UtilisateursTableReferences
                              ._paiementsDetteRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$UtilisateursTableReferences(
                                db,
                                table,
                                p0,
                              ).paiementsDetteRefs,
                          currentColumn: 'id',
                          referencedColumn: 'utilisateur_id',
                          typedResults: items,
                        ),
                      if (cloturesCaisseRefs)
                        await $_getPrefetchedDataByColumns<
                          Utilisateur,
                          $UtilisateursTable,
                          ClotureCaisse,
                          $CloturesCaisseTable
                        >(
                          currentTable: table,
                          referencedTable: $$UtilisateursTableReferences
                              ._cloturesCaisseRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$UtilisateursTableReferences(
                                db,
                                table,
                                p0,
                              ).cloturesCaisseRefs,
                          currentColumn: 'id',
                          referencedColumn: 'utilisateur_id',
                          typedResults: items,
                        ),
                      if (journalAuditRefs)
                        await $_getPrefetchedDataByColumns<
                          Utilisateur,
                          $UtilisateursTable,
                          EntreeAudit,
                          $JournalAuditTable
                        >(
                          currentTable: table,
                          referencedTable: $$UtilisateursTableReferences
                              ._journalAuditRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$UtilisateursTableReferences(
                                db,
                                table,
                                p0,
                              ).journalAuditRefs,
                          currentColumn: 'id',
                          referencedColumn: 'utilisateur_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$UtilisateursTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $UtilisateursTable,
      Utilisateur,
      $$UtilisateursTableFilterComposer,
      $$UtilisateursTableOrderingComposer,
      $$UtilisateursTableAnnotationComposer,
      $$UtilisateursTableCreateCompanionBuilder,
      $$UtilisateursTableUpdateCompanionBuilder,
      (Utilisateur, $$UtilisateursTableReferences),
      Utilisateur,
      PrefetchHooks Function({
        bool achatsRefs,
        bool ventesRefs,
        bool paiementsDetteRefs,
        bool cloturesCaisseRefs,
        bool journalAuditRefs,
      })
    >;
typedef $$AchatsTableCreateCompanionBuilder = AchatsCompanion Function({
  Value<String> id,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
  Value<bool> deleted,
  Value<bool> synced,
  Value<String?> fournisseurId,
  Value<DateTime> date,
  Value<String?> utilisateurId,
  Value<String?> commentaire,
  Value<int> totalUsd,
  Value<int> totalCdf,
  Value<int> rowid,
});
typedef $$AchatsTableUpdateCompanionBuilder = AchatsCompanion Function({
  Value<String> id,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
  Value<bool> deleted,
  Value<bool> synced,
  Value<String?> fournisseurId,
  Value<DateTime> date,
  Value<String?> utilisateurId,
  Value<String?> commentaire,
  Value<int> totalUsd,
  Value<int> totalCdf,
  Value<int> rowid,
});

final class $$AchatsTableReferences
    extends BaseReferences<_$AppDatabase, $AchatsTable, Achat> {
  $$AchatsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $FournisseursTable _fournisseurIdTable(_$AppDatabase db) =>
      db.fournisseurs.createAlias('achats__fournisseur_id__fournisseurs__id');

  $$FournisseursTableProcessedTableManager? get fournisseurId {
    final $_column = $_itemColumn<String>('fournisseur_id');
    if ($_column == null) return null;
    final manager = $$FournisseursTableTableManager(
      $_db,
      $_db.fournisseurs,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_fournisseurIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $UtilisateursTable _utilisateurIdTable(_$AppDatabase db) =>
      db.utilisateurs.createAlias('achats__utilisateur_id__utilisateurs__id');

  $$UtilisateursTableProcessedTableManager? get utilisateurId {
    final $_column = $_itemColumn<String>('utilisateur_id');
    if ($_column == null) return null;
    final manager = $$UtilisateursTableTableManager(
      $_db,
      $_db.utilisateurs,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_utilisateurIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$LignesAchatTable, List<LigneAchat>>
  _lignesAchatRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.lignesAchat,
    aliasName: 'achats__id__lignes_achat__achat_id',
  );

  $$LignesAchatTableProcessedTableManager get lignesAchatRefs {
    final manager = $$LignesAchatTableTableManager(
      $_db,
      $_db.lignesAchat,
    ).filter((f) => f.achatId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_lignesAchatRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$AchatsTableFilterComposer
    extends Composer<_$AppDatabase, $AchatsTable> {
  $$AchatsTableFilterComposer({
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

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get deleted => $composableBuilder(
    column: $table.deleted,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get synced => $composableBuilder(
    column: $table.synced,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get commentaire => $composableBuilder(
    column: $table.commentaire,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get totalUsd => $composableBuilder(
    column: $table.totalUsd,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get totalCdf => $composableBuilder(
    column: $table.totalCdf,
    builder: (column) => ColumnFilters(column),
  );

  $$FournisseursTableFilterComposer get fournisseurId {
    final $$FournisseursTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.fournisseurId,
      referencedTable: $db.fournisseurs,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FournisseursTableFilterComposer(
            $db: $db,
            $table: $db.fournisseurs,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$UtilisateursTableFilterComposer get utilisateurId {
    final $$UtilisateursTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.utilisateurId,
      referencedTable: $db.utilisateurs,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$UtilisateursTableFilterComposer(
            $db: $db,
            $table: $db.utilisateurs,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> lignesAchatRefs(
    Expression<bool> Function($$LignesAchatTableFilterComposer f) f,
  ) {
    final $$LignesAchatTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.lignesAchat,
      getReferencedColumn: (t) => t.achatId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LignesAchatTableFilterComposer(
            $db: $db,
            $table: $db.lignesAchat,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$AchatsTableOrderingComposer
    extends Composer<_$AppDatabase, $AchatsTable> {
  $$AchatsTableOrderingComposer({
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

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get deleted => $composableBuilder(
    column: $table.deleted,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get synced => $composableBuilder(
    column: $table.synced,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get commentaire => $composableBuilder(
    column: $table.commentaire,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get totalUsd => $composableBuilder(
    column: $table.totalUsd,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get totalCdf => $composableBuilder(
    column: $table.totalCdf,
    builder: (column) => ColumnOrderings(column),
  );

  $$FournisseursTableOrderingComposer get fournisseurId {
    final $$FournisseursTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.fournisseurId,
      referencedTable: $db.fournisseurs,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FournisseursTableOrderingComposer(
            $db: $db,
            $table: $db.fournisseurs,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$UtilisateursTableOrderingComposer get utilisateurId {
    final $$UtilisateursTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.utilisateurId,
      referencedTable: $db.utilisateurs,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$UtilisateursTableOrderingComposer(
            $db: $db,
            $table: $db.utilisateurs,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$AchatsTableAnnotationComposer
    extends Composer<_$AppDatabase, $AchatsTable> {
  $$AchatsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<bool> get deleted =>
      $composableBuilder(column: $table.deleted, builder: (column) => column);

  GeneratedColumn<bool> get synced =>
      $composableBuilder(column: $table.synced, builder: (column) => column);

  GeneratedColumn<DateTime> get date =>
      $composableBuilder(column: $table.date, builder: (column) => column);

  GeneratedColumn<String> get commentaire => $composableBuilder(
    column: $table.commentaire,
    builder: (column) => column,
  );

  GeneratedColumn<int> get totalUsd =>
      $composableBuilder(column: $table.totalUsd, builder: (column) => column);

  GeneratedColumn<int> get totalCdf =>
      $composableBuilder(column: $table.totalCdf, builder: (column) => column);

  $$FournisseursTableAnnotationComposer get fournisseurId {
    final $$FournisseursTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.fournisseurId,
      referencedTable: $db.fournisseurs,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FournisseursTableAnnotationComposer(
            $db: $db,
            $table: $db.fournisseurs,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$UtilisateursTableAnnotationComposer get utilisateurId {
    final $$UtilisateursTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.utilisateurId,
      referencedTable: $db.utilisateurs,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$UtilisateursTableAnnotationComposer(
            $db: $db,
            $table: $db.utilisateurs,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> lignesAchatRefs<T extends Object>(
    Expression<T> Function($$LignesAchatTableAnnotationComposer a) f,
  ) {
    final $$LignesAchatTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.lignesAchat,
      getReferencedColumn: (t) => t.achatId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LignesAchatTableAnnotationComposer(
            $db: $db,
            $table: $db.lignesAchat,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$AchatsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $AchatsTable,
          Achat,
          $$AchatsTableFilterComposer,
          $$AchatsTableOrderingComposer,
          $$AchatsTableAnnotationComposer,
          $$AchatsTableCreateCompanionBuilder,
          $$AchatsTableUpdateCompanionBuilder,
          (Achat, $$AchatsTableReferences),
          Achat,
          PrefetchHooks Function({
            bool fournisseurId,
            bool utilisateurId,
            bool lignesAchatRefs,
          })
        > {
  $$AchatsTableTableManager(_$AppDatabase db, $AchatsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AchatsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AchatsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AchatsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<bool> deleted = const Value.absent(),
                Value<bool> synced = const Value.absent(),
                Value<String?> fournisseurId = const Value.absent(),
                Value<DateTime> date = const Value.absent(),
                Value<String?> utilisateurId = const Value.absent(),
                Value<String?> commentaire = const Value.absent(),
                Value<int> totalUsd = const Value.absent(),
                Value<int> totalCdf = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AchatsCompanion(
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deleted: deleted,
                synced: synced,
                fournisseurId: fournisseurId,
                date: date,
                utilisateurId: utilisateurId,
                commentaire: commentaire,
                totalUsd: totalUsd,
                totalCdf: totalCdf,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<bool> deleted = const Value.absent(),
                Value<bool> synced = const Value.absent(),
                Value<String?> fournisseurId = const Value.absent(),
                Value<DateTime> date = const Value.absent(),
                Value<String?> utilisateurId = const Value.absent(),
                Value<String?> commentaire = const Value.absent(),
                Value<int> totalUsd = const Value.absent(),
                Value<int> totalCdf = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AchatsCompanion.insert(
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deleted: deleted,
                synced: synced,
                fournisseurId: fournisseurId,
                date: date,
                utilisateurId: utilisateurId,
                commentaire: commentaire,
                totalUsd: totalUsd,
                totalCdf: totalCdf,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$AchatsTable, Achat>(table),
                  $$AchatsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                fournisseurId = false,
                utilisateurId = false,
                lignesAchatRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (lignesAchatRefs) db.lignesAchat,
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
                        if (fournisseurId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.fournisseurId,
                            referencedTable: $$AchatsTableReferences
                                ._fournisseurIdTable(db),
                            referencedColumn: $$AchatsTableReferences
                                ._fournisseurIdTable(db)
                                .id,
                          ) as T;
                        }
                        if (utilisateurId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.utilisateurId,
                            referencedTable: $$AchatsTableReferences
                                ._utilisateurIdTable(db),
                            referencedColumn: $$AchatsTableReferences
                                ._utilisateurIdTable(db)
                                .id,
                          ) as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (lignesAchatRefs)
                        await $_getPrefetchedDataByColumns<
                          Achat,
                          $AchatsTable,
                          LigneAchat,
                          $LignesAchatTable
                        >(
                          currentTable: table,
                          referencedTable: $$AchatsTableReferences
                              ._lignesAchatRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$AchatsTableReferences(
                                db,
                                table,
                                p0,
                              ).lignesAchatRefs,
                          currentColumn: 'id',
                          referencedColumn: 'achat_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$AchatsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $AchatsTable,
      Achat,
      $$AchatsTableFilterComposer,
      $$AchatsTableOrderingComposer,
      $$AchatsTableAnnotationComposer,
      $$AchatsTableCreateCompanionBuilder,
      $$AchatsTableUpdateCompanionBuilder,
      (Achat, $$AchatsTableReferences),
      Achat,
      PrefetchHooks Function({
        bool fournisseurId,
        bool utilisateurId,
        bool lignesAchatRefs,
      })
    >;
typedef $$LignesAchatTableCreateCompanionBuilder =
    LignesAchatCompanion Function({
      Value<String> id,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
      Value<bool> deleted,
      Value<bool> synced,
      required String achatId,
      required String produitId,
      required String lotId,
      required int quantite,
      required int prixAchat,
      Value<int> totalLigne,
      Value<Devise> devise,
      Value<int> rowid,
    });
typedef $$LignesAchatTableUpdateCompanionBuilder =
    LignesAchatCompanion Function({
      Value<String> id,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
      Value<bool> deleted,
      Value<bool> synced,
      Value<String> achatId,
      Value<String> produitId,
      Value<String> lotId,
      Value<int> quantite,
      Value<int> prixAchat,
      Value<int> totalLigne,
      Value<Devise> devise,
      Value<int> rowid,
    });

final class $$LignesAchatTableReferences
    extends BaseReferences<_$AppDatabase, $LignesAchatTable, LigneAchat> {
  $$LignesAchatTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $AchatsTable _achatIdTable(_$AppDatabase db) =>
      db.achats.createAlias('lignes_achat__achat_id__achats__id');

  $$AchatsTableProcessedTableManager get achatId {
    final $_column = $_itemColumn<String>('achat_id')!;

    final manager = $$AchatsTableTableManager(
      $_db,
      $_db.achats,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_achatIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $ProduitsTable _produitIdTable(_$AppDatabase db) =>
      db.produits.createAlias('lignes_achat__produit_id__produits__id');

  $$ProduitsTableProcessedTableManager get produitId {
    final $_column = $_itemColumn<String>('produit_id')!;

    final manager = $$ProduitsTableTableManager(
      $_db,
      $_db.produits,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_produitIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $LotsTable _lotIdTable(_$AppDatabase db) =>
      db.lots.createAlias('lignes_achat__lot_id__lots__id');

  $$LotsTableProcessedTableManager get lotId {
    final $_column = $_itemColumn<String>('lot_id')!;

    final manager = $$LotsTableTableManager(
      $_db,
      $_db.lots,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_lotIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$LignesAchatTableFilterComposer
    extends Composer<_$AppDatabase, $LignesAchatTable> {
  $$LignesAchatTableFilterComposer({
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

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get deleted => $composableBuilder(
    column: $table.deleted,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get synced => $composableBuilder(
    column: $table.synced,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get quantite => $composableBuilder(
    column: $table.quantite,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get prixAchat => $composableBuilder(
    column: $table.prixAchat,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get totalLigne => $composableBuilder(
    column: $table.totalLigne,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<Devise, Devise, String> get devise =>
      $composableBuilder(
        column: $table.devise,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  $$AchatsTableFilterComposer get achatId {
    final $$AchatsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.achatId,
      referencedTable: $db.achats,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AchatsTableFilterComposer(
            $db: $db,
            $table: $db.achats,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ProduitsTableFilterComposer get produitId {
    final $$ProduitsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.produitId,
      referencedTable: $db.produits,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProduitsTableFilterComposer(
            $db: $db,
            $table: $db.produits,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$LotsTableFilterComposer get lotId {
    final $$LotsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.lotId,
      referencedTable: $db.lots,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LotsTableFilterComposer(
            $db: $db,
            $table: $db.lots,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$LignesAchatTableOrderingComposer
    extends Composer<_$AppDatabase, $LignesAchatTable> {
  $$LignesAchatTableOrderingComposer({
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

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get deleted => $composableBuilder(
    column: $table.deleted,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get synced => $composableBuilder(
    column: $table.synced,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get quantite => $composableBuilder(
    column: $table.quantite,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get prixAchat => $composableBuilder(
    column: $table.prixAchat,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get totalLigne => $composableBuilder(
    column: $table.totalLigne,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get devise => $composableBuilder(
    column: $table.devise,
    builder: (column) => ColumnOrderings(column),
  );

  $$AchatsTableOrderingComposer get achatId {
    final $$AchatsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.achatId,
      referencedTable: $db.achats,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AchatsTableOrderingComposer(
            $db: $db,
            $table: $db.achats,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ProduitsTableOrderingComposer get produitId {
    final $$ProduitsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.produitId,
      referencedTable: $db.produits,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProduitsTableOrderingComposer(
            $db: $db,
            $table: $db.produits,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$LotsTableOrderingComposer get lotId {
    final $$LotsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.lotId,
      referencedTable: $db.lots,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LotsTableOrderingComposer(
            $db: $db,
            $table: $db.lots,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$LignesAchatTableAnnotationComposer
    extends Composer<_$AppDatabase, $LignesAchatTable> {
  $$LignesAchatTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<bool> get deleted =>
      $composableBuilder(column: $table.deleted, builder: (column) => column);

  GeneratedColumn<bool> get synced =>
      $composableBuilder(column: $table.synced, builder: (column) => column);

  GeneratedColumn<int> get quantite =>
      $composableBuilder(column: $table.quantite, builder: (column) => column);

  GeneratedColumn<int> get prixAchat =>
      $composableBuilder(column: $table.prixAchat, builder: (column) => column);

  GeneratedColumn<int> get totalLigne => $composableBuilder(
    column: $table.totalLigne,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<Devise, String> get devise =>
      $composableBuilder(column: $table.devise, builder: (column) => column);

  $$AchatsTableAnnotationComposer get achatId {
    final $$AchatsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.achatId,
      referencedTable: $db.achats,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AchatsTableAnnotationComposer(
            $db: $db,
            $table: $db.achats,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ProduitsTableAnnotationComposer get produitId {
    final $$ProduitsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.produitId,
      referencedTable: $db.produits,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProduitsTableAnnotationComposer(
            $db: $db,
            $table: $db.produits,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$LotsTableAnnotationComposer get lotId {
    final $$LotsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.lotId,
      referencedTable: $db.lots,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LotsTableAnnotationComposer(
            $db: $db,
            $table: $db.lots,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$LignesAchatTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $LignesAchatTable,
          LigneAchat,
          $$LignesAchatTableFilterComposer,
          $$LignesAchatTableOrderingComposer,
          $$LignesAchatTableAnnotationComposer,
          $$LignesAchatTableCreateCompanionBuilder,
          $$LignesAchatTableUpdateCompanionBuilder,
          (LigneAchat, $$LignesAchatTableReferences),
          LigneAchat,
          PrefetchHooks Function({bool achatId, bool produitId, bool lotId})
        > {
  $$LignesAchatTableTableManager(_$AppDatabase db, $LignesAchatTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LignesAchatTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$LignesAchatTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$LignesAchatTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<bool> deleted = const Value.absent(),
                Value<bool> synced = const Value.absent(),
                Value<String> achatId = const Value.absent(),
                Value<String> produitId = const Value.absent(),
                Value<String> lotId = const Value.absent(),
                Value<int> quantite = const Value.absent(),
                Value<int> prixAchat = const Value.absent(),
                Value<int> totalLigne = const Value.absent(),
                Value<Devise> devise = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LignesAchatCompanion(
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deleted: deleted,
                synced: synced,
                achatId: achatId,
                produitId: produitId,
                lotId: lotId,
                quantite: quantite,
                prixAchat: prixAchat,
                totalLigne: totalLigne,
                devise: devise,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<bool> deleted = const Value.absent(),
                Value<bool> synced = const Value.absent(),
                required String achatId,
                required String produitId,
                required String lotId,
                required int quantite,
                required int prixAchat,
                Value<int> totalLigne = const Value.absent(),
                Value<Devise> devise = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LignesAchatCompanion.insert(
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deleted: deleted,
                synced: synced,
                achatId: achatId,
                produitId: produitId,
                lotId: lotId,
                quantite: quantite,
                prixAchat: prixAchat,
                totalLigne: totalLigne,
                devise: devise,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$LignesAchatTable, LigneAchat>(table),
                  $$LignesAchatTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({achatId = false, produitId = false, lotId = false}) {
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
                        if (achatId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.achatId,
                            referencedTable: $$LignesAchatTableReferences
                                ._achatIdTable(db),
                            referencedColumn: $$LignesAchatTableReferences
                                ._achatIdTable(db)
                                .id,
                          ) as T;
                        }
                        if (produitId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.produitId,
                            referencedTable: $$LignesAchatTableReferences
                                ._produitIdTable(db),
                            referencedColumn: $$LignesAchatTableReferences
                                ._produitIdTable(db)
                                .id,
                          ) as T;
                        }
                        if (lotId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.lotId,
                            referencedTable: $$LignesAchatTableReferences
                                ._lotIdTable(db),
                            referencedColumn: $$LignesAchatTableReferences
                                ._lotIdTable(db)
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

typedef $$LignesAchatTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $LignesAchatTable,
      LigneAchat,
      $$LignesAchatTableFilterComposer,
      $$LignesAchatTableOrderingComposer,
      $$LignesAchatTableAnnotationComposer,
      $$LignesAchatTableCreateCompanionBuilder,
      $$LignesAchatTableUpdateCompanionBuilder,
      (LigneAchat, $$LignesAchatTableReferences),
      LigneAchat,
      PrefetchHooks Function({bool achatId, bool produitId, bool lotId})
    >;
typedef $$VentesTableCreateCompanionBuilder = VentesCompanion Function({
  Value<String> id,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
  Value<bool> deleted,
  Value<bool> synced,
  required String numero,
  Value<DateTime> date,
  Value<String?> utilisateurId,
  Value<String?> clientId,
  required int total,
  required Devise devise,
  required double tauxDuJour,
  required ModePaiement modePaiement,
  Value<String?> referencePaiement,
  Value<StatutVente> statut,
  Value<String?> nomPatient,
  Value<String?> nomPrescripteur,
  Value<String?> motifAnnulation,
  Value<int> rowid,
});
typedef $$VentesTableUpdateCompanionBuilder = VentesCompanion Function({
  Value<String> id,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
  Value<bool> deleted,
  Value<bool> synced,
  Value<String> numero,
  Value<DateTime> date,
  Value<String?> utilisateurId,
  Value<String?> clientId,
  Value<int> total,
  Value<Devise> devise,
  Value<double> tauxDuJour,
  Value<ModePaiement> modePaiement,
  Value<String?> referencePaiement,
  Value<StatutVente> statut,
  Value<String?> nomPatient,
  Value<String?> nomPrescripteur,
  Value<String?> motifAnnulation,
  Value<int> rowid,
});

final class $$VentesTableReferences
    extends BaseReferences<_$AppDatabase, $VentesTable, Vente> {
  $$VentesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $UtilisateursTable _utilisateurIdTable(_$AppDatabase db) =>
      db.utilisateurs.createAlias('ventes__utilisateur_id__utilisateurs__id');

  $$UtilisateursTableProcessedTableManager? get utilisateurId {
    final $_column = $_itemColumn<String>('utilisateur_id');
    if ($_column == null) return null;
    final manager = $$UtilisateursTableTableManager(
      $_db,
      $_db.utilisateurs,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_utilisateurIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $ClientsTable _clientIdTable(_$AppDatabase db) =>
      db.clients.createAlias('ventes__client_id__clients__id');

  $$ClientsTableProcessedTableManager? get clientId {
    final $_column = $_itemColumn<String>('client_id');
    if ($_column == null) return null;
    final manager = $$ClientsTableTableManager(
      $_db,
      $_db.clients,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_clientIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$LignesVenteTable, List<LigneVente>>
  _lignesVenteRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.lignesVente,
    aliasName: 'ventes__id__lignes_vente__vente_id',
  );

  $$LignesVenteTableProcessedTableManager get lignesVenteRefs {
    final manager = $$LignesVenteTableTableManager(
      $_db,
      $_db.lignesVente,
    ).filter((f) => f.venteId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_lignesVenteRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$DettesTable, List<Dette>> _dettesRefsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.dettes,
    aliasName: 'ventes__id__dettes__vente_id',
  );

  $$DettesTableProcessedTableManager get dettesRefs {
    final manager = $$DettesTableTableManager(
      $_db,
      $_db.dettes,
    ).filter((f) => f.venteId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_dettesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$VentesTableFilterComposer
    extends Composer<_$AppDatabase, $VentesTable> {
  $$VentesTableFilterComposer({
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

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get deleted => $composableBuilder(
    column: $table.deleted,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get synced => $composableBuilder(
    column: $table.synced,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get numero => $composableBuilder(
    column: $table.numero,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get total => $composableBuilder(
    column: $table.total,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<Devise, Devise, String> get devise =>
      $composableBuilder(
        column: $table.devise,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<double> get tauxDuJour => $composableBuilder(
    column: $table.tauxDuJour,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<ModePaiement, ModePaiement, String>
  get modePaiement => $composableBuilder(
    column: $table.modePaiement,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<String> get referencePaiement => $composableBuilder(
    column: $table.referencePaiement,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<StatutVente, StatutVente, String> get statut =>
      $composableBuilder(
        column: $table.statut,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<String> get nomPatient => $composableBuilder(
    column: $table.nomPatient,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get nomPrescripteur => $composableBuilder(
    column: $table.nomPrescripteur,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get motifAnnulation => $composableBuilder(
    column: $table.motifAnnulation,
    builder: (column) => ColumnFilters(column),
  );

  $$UtilisateursTableFilterComposer get utilisateurId {
    final $$UtilisateursTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.utilisateurId,
      referencedTable: $db.utilisateurs,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$UtilisateursTableFilterComposer(
            $db: $db,
            $table: $db.utilisateurs,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ClientsTableFilterComposer get clientId {
    final $$ClientsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.clientId,
      referencedTable: $db.clients,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ClientsTableFilterComposer(
            $db: $db,
            $table: $db.clients,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> lignesVenteRefs(
    Expression<bool> Function($$LignesVenteTableFilterComposer f) f,
  ) {
    final $$LignesVenteTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.lignesVente,
      getReferencedColumn: (t) => t.venteId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LignesVenteTableFilterComposer(
            $db: $db,
            $table: $db.lignesVente,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> dettesRefs(
    Expression<bool> Function($$DettesTableFilterComposer f) f,
  ) {
    final $$DettesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.dettes,
      getReferencedColumn: (t) => t.venteId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DettesTableFilterComposer(
            $db: $db,
            $table: $db.dettes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$VentesTableOrderingComposer
    extends Composer<_$AppDatabase, $VentesTable> {
  $$VentesTableOrderingComposer({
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

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get deleted => $composableBuilder(
    column: $table.deleted,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get synced => $composableBuilder(
    column: $table.synced,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get numero => $composableBuilder(
    column: $table.numero,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get total => $composableBuilder(
    column: $table.total,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get devise => $composableBuilder(
    column: $table.devise,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get tauxDuJour => $composableBuilder(
    column: $table.tauxDuJour,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get modePaiement => $composableBuilder(
    column: $table.modePaiement,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get referencePaiement => $composableBuilder(
    column: $table.referencePaiement,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get statut => $composableBuilder(
    column: $table.statut,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nomPatient => $composableBuilder(
    column: $table.nomPatient,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nomPrescripteur => $composableBuilder(
    column: $table.nomPrescripteur,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get motifAnnulation => $composableBuilder(
    column: $table.motifAnnulation,
    builder: (column) => ColumnOrderings(column),
  );

  $$UtilisateursTableOrderingComposer get utilisateurId {
    final $$UtilisateursTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.utilisateurId,
      referencedTable: $db.utilisateurs,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$UtilisateursTableOrderingComposer(
            $db: $db,
            $table: $db.utilisateurs,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ClientsTableOrderingComposer get clientId {
    final $$ClientsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.clientId,
      referencedTable: $db.clients,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ClientsTableOrderingComposer(
            $db: $db,
            $table: $db.clients,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$VentesTableAnnotationComposer
    extends Composer<_$AppDatabase, $VentesTable> {
  $$VentesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<bool> get deleted =>
      $composableBuilder(column: $table.deleted, builder: (column) => column);

  GeneratedColumn<bool> get synced =>
      $composableBuilder(column: $table.synced, builder: (column) => column);

  GeneratedColumn<String> get numero =>
      $composableBuilder(column: $table.numero, builder: (column) => column);

  GeneratedColumn<DateTime> get date =>
      $composableBuilder(column: $table.date, builder: (column) => column);

  GeneratedColumn<int> get total =>
      $composableBuilder(column: $table.total, builder: (column) => column);

  GeneratedColumnWithTypeConverter<Devise, String> get devise =>
      $composableBuilder(column: $table.devise, builder: (column) => column);

  GeneratedColumn<double> get tauxDuJour => $composableBuilder(
    column: $table.tauxDuJour,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<ModePaiement, String> get modePaiement =>
      $composableBuilder(
        column: $table.modePaiement,
        builder: (column) => column,
      );

  GeneratedColumn<String> get referencePaiement => $composableBuilder(
    column: $table.referencePaiement,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<StatutVente, String> get statut =>
      $composableBuilder(column: $table.statut, builder: (column) => column);

  GeneratedColumn<String> get nomPatient => $composableBuilder(
    column: $table.nomPatient,
    builder: (column) => column,
  );

  GeneratedColumn<String> get nomPrescripteur => $composableBuilder(
    column: $table.nomPrescripteur,
    builder: (column) => column,
  );

  GeneratedColumn<String> get motifAnnulation => $composableBuilder(
    column: $table.motifAnnulation,
    builder: (column) => column,
  );

  $$UtilisateursTableAnnotationComposer get utilisateurId {
    final $$UtilisateursTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.utilisateurId,
      referencedTable: $db.utilisateurs,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$UtilisateursTableAnnotationComposer(
            $db: $db,
            $table: $db.utilisateurs,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ClientsTableAnnotationComposer get clientId {
    final $$ClientsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.clientId,
      referencedTable: $db.clients,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ClientsTableAnnotationComposer(
            $db: $db,
            $table: $db.clients,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> lignesVenteRefs<T extends Object>(
    Expression<T> Function($$LignesVenteTableAnnotationComposer a) f,
  ) {
    final $$LignesVenteTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.lignesVente,
      getReferencedColumn: (t) => t.venteId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LignesVenteTableAnnotationComposer(
            $db: $db,
            $table: $db.lignesVente,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> dettesRefs<T extends Object>(
    Expression<T> Function($$DettesTableAnnotationComposer a) f,
  ) {
    final $$DettesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.dettes,
      getReferencedColumn: (t) => t.venteId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DettesTableAnnotationComposer(
            $db: $db,
            $table: $db.dettes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$VentesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $VentesTable,
          Vente,
          $$VentesTableFilterComposer,
          $$VentesTableOrderingComposer,
          $$VentesTableAnnotationComposer,
          $$VentesTableCreateCompanionBuilder,
          $$VentesTableUpdateCompanionBuilder,
          (Vente, $$VentesTableReferences),
          Vente,
          PrefetchHooks Function({
            bool utilisateurId,
            bool clientId,
            bool lignesVenteRefs,
            bool dettesRefs,
          })
        > {
  $$VentesTableTableManager(_$AppDatabase db, $VentesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$VentesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$VentesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$VentesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<bool> deleted = const Value.absent(),
                Value<bool> synced = const Value.absent(),
                Value<String> numero = const Value.absent(),
                Value<DateTime> date = const Value.absent(),
                Value<String?> utilisateurId = const Value.absent(),
                Value<String?> clientId = const Value.absent(),
                Value<int> total = const Value.absent(),
                Value<Devise> devise = const Value.absent(),
                Value<double> tauxDuJour = const Value.absent(),
                Value<ModePaiement> modePaiement = const Value.absent(),
                Value<String?> referencePaiement = const Value.absent(),
                Value<StatutVente> statut = const Value.absent(),
                Value<String?> nomPatient = const Value.absent(),
                Value<String?> nomPrescripteur = const Value.absent(),
                Value<String?> motifAnnulation = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => VentesCompanion(
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deleted: deleted,
                synced: synced,
                numero: numero,
                date: date,
                utilisateurId: utilisateurId,
                clientId: clientId,
                total: total,
                devise: devise,
                tauxDuJour: tauxDuJour,
                modePaiement: modePaiement,
                referencePaiement: referencePaiement,
                statut: statut,
                nomPatient: nomPatient,
                nomPrescripteur: nomPrescripteur,
                motifAnnulation: motifAnnulation,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<bool> deleted = const Value.absent(),
                Value<bool> synced = const Value.absent(),
                required String numero,
                Value<DateTime> date = const Value.absent(),
                Value<String?> utilisateurId = const Value.absent(),
                Value<String?> clientId = const Value.absent(),
                required int total,
                required Devise devise,
                required double tauxDuJour,
                required ModePaiement modePaiement,
                Value<String?> referencePaiement = const Value.absent(),
                Value<StatutVente> statut = const Value.absent(),
                Value<String?> nomPatient = const Value.absent(),
                Value<String?> nomPrescripteur = const Value.absent(),
                Value<String?> motifAnnulation = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => VentesCompanion.insert(
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deleted: deleted,
                synced: synced,
                numero: numero,
                date: date,
                utilisateurId: utilisateurId,
                clientId: clientId,
                total: total,
                devise: devise,
                tauxDuJour: tauxDuJour,
                modePaiement: modePaiement,
                referencePaiement: referencePaiement,
                statut: statut,
                nomPatient: nomPatient,
                nomPrescripteur: nomPrescripteur,
                motifAnnulation: motifAnnulation,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$VentesTable, Vente>(table),
                  $$VentesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                utilisateurId = false,
                clientId = false,
                lignesVenteRefs = false,
                dettesRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (lignesVenteRefs) db.lignesVente,
                    if (dettesRefs) db.dettes,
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
                        if (utilisateurId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.utilisateurId,
                            referencedTable: $$VentesTableReferences
                                ._utilisateurIdTable(db),
                            referencedColumn: $$VentesTableReferences
                                ._utilisateurIdTable(db)
                                .id,
                          ) as T;
                        }
                        if (clientId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.clientId,
                            referencedTable: $$VentesTableReferences
                                ._clientIdTable(db),
                            referencedColumn: $$VentesTableReferences
                                ._clientIdTable(db)
                                .id,
                          ) as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (lignesVenteRefs)
                        await $_getPrefetchedDataByColumns<
                          Vente,
                          $VentesTable,
                          LigneVente,
                          $LignesVenteTable
                        >(
                          currentTable: table,
                          referencedTable: $$VentesTableReferences
                              ._lignesVenteRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$VentesTableReferences(
                                db,
                                table,
                                p0,
                              ).lignesVenteRefs,
                          currentColumn: 'id',
                          referencedColumn: 'vente_id',
                          typedResults: items,
                        ),
                      if (dettesRefs)
                        await $_getPrefetchedDataByColumns<
                          Vente,
                          $VentesTable,
                          Dette,
                          $DettesTable
                        >(
                          currentTable: table,
                          referencedTable: $$VentesTableReferences
                              ._dettesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$VentesTableReferences(db, table, p0).dettesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'vente_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$VentesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $VentesTable,
      Vente,
      $$VentesTableFilterComposer,
      $$VentesTableOrderingComposer,
      $$VentesTableAnnotationComposer,
      $$VentesTableCreateCompanionBuilder,
      $$VentesTableUpdateCompanionBuilder,
      (Vente, $$VentesTableReferences),
      Vente,
      PrefetchHooks Function({
        bool utilisateurId,
        bool clientId,
        bool lignesVenteRefs,
        bool dettesRefs,
      })
    >;
typedef $$LignesVenteTableCreateCompanionBuilder =
    LignesVenteCompanion Function({
      Value<String> id,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
      Value<bool> deleted,
      Value<bool> synced,
      required String venteId,
      required String produitId,
      required String lotId,
      required int quantiteUnites,
      required UniteVente mode,
      required int prixUnitaire,
      required int totalLigne,
      required int prixAchatUnitaire,
      Value<int> rowid,
    });
typedef $$LignesVenteTableUpdateCompanionBuilder =
    LignesVenteCompanion Function({
      Value<String> id,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
      Value<bool> deleted,
      Value<bool> synced,
      Value<String> venteId,
      Value<String> produitId,
      Value<String> lotId,
      Value<int> quantiteUnites,
      Value<UniteVente> mode,
      Value<int> prixUnitaire,
      Value<int> totalLigne,
      Value<int> prixAchatUnitaire,
      Value<int> rowid,
    });

final class $$LignesVenteTableReferences
    extends BaseReferences<_$AppDatabase, $LignesVenteTable, LigneVente> {
  $$LignesVenteTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $VentesTable _venteIdTable(_$AppDatabase db) =>
      db.ventes.createAlias('lignes_vente__vente_id__ventes__id');

  $$VentesTableProcessedTableManager get venteId {
    final $_column = $_itemColumn<String>('vente_id')!;

    final manager = $$VentesTableTableManager(
      $_db,
      $_db.ventes,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_venteIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $ProduitsTable _produitIdTable(_$AppDatabase db) =>
      db.produits.createAlias('lignes_vente__produit_id__produits__id');

  $$ProduitsTableProcessedTableManager get produitId {
    final $_column = $_itemColumn<String>('produit_id')!;

    final manager = $$ProduitsTableTableManager(
      $_db,
      $_db.produits,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_produitIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $LotsTable _lotIdTable(_$AppDatabase db) =>
      db.lots.createAlias('lignes_vente__lot_id__lots__id');

  $$LotsTableProcessedTableManager get lotId {
    final $_column = $_itemColumn<String>('lot_id')!;

    final manager = $$LotsTableTableManager(
      $_db,
      $_db.lots,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_lotIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$LignesVenteTableFilterComposer
    extends Composer<_$AppDatabase, $LignesVenteTable> {
  $$LignesVenteTableFilterComposer({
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

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get deleted => $composableBuilder(
    column: $table.deleted,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get synced => $composableBuilder(
    column: $table.synced,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get quantiteUnites => $composableBuilder(
    column: $table.quantiteUnites,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<UniteVente, UniteVente, String> get mode =>
      $composableBuilder(
        column: $table.mode,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<int> get prixUnitaire => $composableBuilder(
    column: $table.prixUnitaire,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get totalLigne => $composableBuilder(
    column: $table.totalLigne,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get prixAchatUnitaire => $composableBuilder(
    column: $table.prixAchatUnitaire,
    builder: (column) => ColumnFilters(column),
  );

  $$VentesTableFilterComposer get venteId {
    final $$VentesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.venteId,
      referencedTable: $db.ventes,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$VentesTableFilterComposer(
            $db: $db,
            $table: $db.ventes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ProduitsTableFilterComposer get produitId {
    final $$ProduitsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.produitId,
      referencedTable: $db.produits,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProduitsTableFilterComposer(
            $db: $db,
            $table: $db.produits,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$LotsTableFilterComposer get lotId {
    final $$LotsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.lotId,
      referencedTable: $db.lots,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LotsTableFilterComposer(
            $db: $db,
            $table: $db.lots,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$LignesVenteTableOrderingComposer
    extends Composer<_$AppDatabase, $LignesVenteTable> {
  $$LignesVenteTableOrderingComposer({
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

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get deleted => $composableBuilder(
    column: $table.deleted,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get synced => $composableBuilder(
    column: $table.synced,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get quantiteUnites => $composableBuilder(
    column: $table.quantiteUnites,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get mode => $composableBuilder(
    column: $table.mode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get prixUnitaire => $composableBuilder(
    column: $table.prixUnitaire,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get totalLigne => $composableBuilder(
    column: $table.totalLigne,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get prixAchatUnitaire => $composableBuilder(
    column: $table.prixAchatUnitaire,
    builder: (column) => ColumnOrderings(column),
  );

  $$VentesTableOrderingComposer get venteId {
    final $$VentesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.venteId,
      referencedTable: $db.ventes,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$VentesTableOrderingComposer(
            $db: $db,
            $table: $db.ventes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ProduitsTableOrderingComposer get produitId {
    final $$ProduitsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.produitId,
      referencedTable: $db.produits,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProduitsTableOrderingComposer(
            $db: $db,
            $table: $db.produits,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$LotsTableOrderingComposer get lotId {
    final $$LotsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.lotId,
      referencedTable: $db.lots,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LotsTableOrderingComposer(
            $db: $db,
            $table: $db.lots,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$LignesVenteTableAnnotationComposer
    extends Composer<_$AppDatabase, $LignesVenteTable> {
  $$LignesVenteTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<bool> get deleted =>
      $composableBuilder(column: $table.deleted, builder: (column) => column);

  GeneratedColumn<bool> get synced =>
      $composableBuilder(column: $table.synced, builder: (column) => column);

  GeneratedColumn<int> get quantiteUnites => $composableBuilder(
    column: $table.quantiteUnites,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<UniteVente, String> get mode =>
      $composableBuilder(column: $table.mode, builder: (column) => column);

  GeneratedColumn<int> get prixUnitaire => $composableBuilder(
    column: $table.prixUnitaire,
    builder: (column) => column,
  );

  GeneratedColumn<int> get totalLigne => $composableBuilder(
    column: $table.totalLigne,
    builder: (column) => column,
  );

  GeneratedColumn<int> get prixAchatUnitaire => $composableBuilder(
    column: $table.prixAchatUnitaire,
    builder: (column) => column,
  );

  $$VentesTableAnnotationComposer get venteId {
    final $$VentesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.venteId,
      referencedTable: $db.ventes,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$VentesTableAnnotationComposer(
            $db: $db,
            $table: $db.ventes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ProduitsTableAnnotationComposer get produitId {
    final $$ProduitsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.produitId,
      referencedTable: $db.produits,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProduitsTableAnnotationComposer(
            $db: $db,
            $table: $db.produits,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$LotsTableAnnotationComposer get lotId {
    final $$LotsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.lotId,
      referencedTable: $db.lots,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LotsTableAnnotationComposer(
            $db: $db,
            $table: $db.lots,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$LignesVenteTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $LignesVenteTable,
          LigneVente,
          $$LignesVenteTableFilterComposer,
          $$LignesVenteTableOrderingComposer,
          $$LignesVenteTableAnnotationComposer,
          $$LignesVenteTableCreateCompanionBuilder,
          $$LignesVenteTableUpdateCompanionBuilder,
          (LigneVente, $$LignesVenteTableReferences),
          LigneVente,
          PrefetchHooks Function({bool venteId, bool produitId, bool lotId})
        > {
  $$LignesVenteTableTableManager(_$AppDatabase db, $LignesVenteTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LignesVenteTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$LignesVenteTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$LignesVenteTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<bool> deleted = const Value.absent(),
                Value<bool> synced = const Value.absent(),
                Value<String> venteId = const Value.absent(),
                Value<String> produitId = const Value.absent(),
                Value<String> lotId = const Value.absent(),
                Value<int> quantiteUnites = const Value.absent(),
                Value<UniteVente> mode = const Value.absent(),
                Value<int> prixUnitaire = const Value.absent(),
                Value<int> totalLigne = const Value.absent(),
                Value<int> prixAchatUnitaire = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LignesVenteCompanion(
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deleted: deleted,
                synced: synced,
                venteId: venteId,
                produitId: produitId,
                lotId: lotId,
                quantiteUnites: quantiteUnites,
                mode: mode,
                prixUnitaire: prixUnitaire,
                totalLigne: totalLigne,
                prixAchatUnitaire: prixAchatUnitaire,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<bool> deleted = const Value.absent(),
                Value<bool> synced = const Value.absent(),
                required String venteId,
                required String produitId,
                required String lotId,
                required int quantiteUnites,
                required UniteVente mode,
                required int prixUnitaire,
                required int totalLigne,
                required int prixAchatUnitaire,
                Value<int> rowid = const Value.absent(),
              }) => LignesVenteCompanion.insert(
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deleted: deleted,
                synced: synced,
                venteId: venteId,
                produitId: produitId,
                lotId: lotId,
                quantiteUnites: quantiteUnites,
                mode: mode,
                prixUnitaire: prixUnitaire,
                totalLigne: totalLigne,
                prixAchatUnitaire: prixAchatUnitaire,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$LignesVenteTable, LigneVente>(table),
                  $$LignesVenteTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({venteId = false, produitId = false, lotId = false}) {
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
                        if (venteId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.venteId,
                            referencedTable: $$LignesVenteTableReferences
                                ._venteIdTable(db),
                            referencedColumn: $$LignesVenteTableReferences
                                ._venteIdTable(db)
                                .id,
                          ) as T;
                        }
                        if (produitId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.produitId,
                            referencedTable: $$LignesVenteTableReferences
                                ._produitIdTable(db),
                            referencedColumn: $$LignesVenteTableReferences
                                ._produitIdTable(db)
                                .id,
                          ) as T;
                        }
                        if (lotId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.lotId,
                            referencedTable: $$LignesVenteTableReferences
                                ._lotIdTable(db),
                            referencedColumn: $$LignesVenteTableReferences
                                ._lotIdTable(db)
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

typedef $$LignesVenteTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $LignesVenteTable,
      LigneVente,
      $$LignesVenteTableFilterComposer,
      $$LignesVenteTableOrderingComposer,
      $$LignesVenteTableAnnotationComposer,
      $$LignesVenteTableCreateCompanionBuilder,
      $$LignesVenteTableUpdateCompanionBuilder,
      (LigneVente, $$LignesVenteTableReferences),
      LigneVente,
      PrefetchHooks Function({bool venteId, bool produitId, bool lotId})
    >;
typedef $$DettesTableCreateCompanionBuilder = DettesCompanion Function({
  Value<String> id,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
  Value<bool> deleted,
  Value<bool> synced,
  required String clientId,
  Value<String?> venteId,
  required int montant,
  Value<int> montantPaye,
  required Devise devise,
  Value<StatutDette> statut,
  Value<int> rowid,
});
typedef $$DettesTableUpdateCompanionBuilder = DettesCompanion Function({
  Value<String> id,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
  Value<bool> deleted,
  Value<bool> synced,
  Value<String> clientId,
  Value<String?> venteId,
  Value<int> montant,
  Value<int> montantPaye,
  Value<Devise> devise,
  Value<StatutDette> statut,
  Value<int> rowid,
});

final class $$DettesTableReferences
    extends BaseReferences<_$AppDatabase, $DettesTable, Dette> {
  $$DettesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $ClientsTable _clientIdTable(_$AppDatabase db) =>
      db.clients.createAlias('dettes__client_id__clients__id');

  $$ClientsTableProcessedTableManager get clientId {
    final $_column = $_itemColumn<String>('client_id')!;

    final manager = $$ClientsTableTableManager(
      $_db,
      $_db.clients,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_clientIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $VentesTable _venteIdTable(_$AppDatabase db) =>
      db.ventes.createAlias('dettes__vente_id__ventes__id');

  $$VentesTableProcessedTableManager? get venteId {
    final $_column = $_itemColumn<String>('vente_id');
    if ($_column == null) return null;
    final manager = $$VentesTableTableManager(
      $_db,
      $_db.ventes,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_venteIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$PaiementsDetteTable, List<PaiementDette>>
  _paiementsDetteRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.paiementsDette,
    aliasName: 'dettes__id__paiements_dette__dette_id',
  );

  $$PaiementsDetteTableProcessedTableManager get paiementsDetteRefs {
    final manager = $$PaiementsDetteTableTableManager(
      $_db,
      $_db.paiementsDette,
    ).filter((f) => f.detteId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_paiementsDetteRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$DettesTableFilterComposer
    extends Composer<_$AppDatabase, $DettesTable> {
  $$DettesTableFilterComposer({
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

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get deleted => $composableBuilder(
    column: $table.deleted,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get synced => $composableBuilder(
    column: $table.synced,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get montant => $composableBuilder(
    column: $table.montant,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get montantPaye => $composableBuilder(
    column: $table.montantPaye,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<Devise, Devise, String> get devise =>
      $composableBuilder(
        column: $table.devise,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnWithTypeConverterFilters<StatutDette, StatutDette, String> get statut =>
      $composableBuilder(
        column: $table.statut,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  $$ClientsTableFilterComposer get clientId {
    final $$ClientsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.clientId,
      referencedTable: $db.clients,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ClientsTableFilterComposer(
            $db: $db,
            $table: $db.clients,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$VentesTableFilterComposer get venteId {
    final $$VentesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.venteId,
      referencedTable: $db.ventes,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$VentesTableFilterComposer(
            $db: $db,
            $table: $db.ventes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> paiementsDetteRefs(
    Expression<bool> Function($$PaiementsDetteTableFilterComposer f) f,
  ) {
    final $$PaiementsDetteTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.paiementsDette,
      getReferencedColumn: (t) => t.detteId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PaiementsDetteTableFilterComposer(
            $db: $db,
            $table: $db.paiementsDette,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$DettesTableOrderingComposer
    extends Composer<_$AppDatabase, $DettesTable> {
  $$DettesTableOrderingComposer({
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

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get deleted => $composableBuilder(
    column: $table.deleted,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get synced => $composableBuilder(
    column: $table.synced,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get montant => $composableBuilder(
    column: $table.montant,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get montantPaye => $composableBuilder(
    column: $table.montantPaye,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get devise => $composableBuilder(
    column: $table.devise,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get statut => $composableBuilder(
    column: $table.statut,
    builder: (column) => ColumnOrderings(column),
  );

  $$ClientsTableOrderingComposer get clientId {
    final $$ClientsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.clientId,
      referencedTable: $db.clients,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ClientsTableOrderingComposer(
            $db: $db,
            $table: $db.clients,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$VentesTableOrderingComposer get venteId {
    final $$VentesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.venteId,
      referencedTable: $db.ventes,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$VentesTableOrderingComposer(
            $db: $db,
            $table: $db.ventes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$DettesTableAnnotationComposer
    extends Composer<_$AppDatabase, $DettesTable> {
  $$DettesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<bool> get deleted =>
      $composableBuilder(column: $table.deleted, builder: (column) => column);

  GeneratedColumn<bool> get synced =>
      $composableBuilder(column: $table.synced, builder: (column) => column);

  GeneratedColumn<int> get montant =>
      $composableBuilder(column: $table.montant, builder: (column) => column);

  GeneratedColumn<int> get montantPaye => $composableBuilder(
    column: $table.montantPaye,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<Devise, String> get devise =>
      $composableBuilder(column: $table.devise, builder: (column) => column);

  GeneratedColumnWithTypeConverter<StatutDette, String> get statut =>
      $composableBuilder(column: $table.statut, builder: (column) => column);

  $$ClientsTableAnnotationComposer get clientId {
    final $$ClientsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.clientId,
      referencedTable: $db.clients,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ClientsTableAnnotationComposer(
            $db: $db,
            $table: $db.clients,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$VentesTableAnnotationComposer get venteId {
    final $$VentesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.venteId,
      referencedTable: $db.ventes,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$VentesTableAnnotationComposer(
            $db: $db,
            $table: $db.ventes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> paiementsDetteRefs<T extends Object>(
    Expression<T> Function($$PaiementsDetteTableAnnotationComposer a) f,
  ) {
    final $$PaiementsDetteTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.paiementsDette,
      getReferencedColumn: (t) => t.detteId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PaiementsDetteTableAnnotationComposer(
            $db: $db,
            $table: $db.paiementsDette,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$DettesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $DettesTable,
          Dette,
          $$DettesTableFilterComposer,
          $$DettesTableOrderingComposer,
          $$DettesTableAnnotationComposer,
          $$DettesTableCreateCompanionBuilder,
          $$DettesTableUpdateCompanionBuilder,
          (Dette, $$DettesTableReferences),
          Dette,
          PrefetchHooks Function({
            bool clientId,
            bool venteId,
            bool paiementsDetteRefs,
          })
        > {
  $$DettesTableTableManager(_$AppDatabase db, $DettesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$DettesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$DettesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$DettesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<bool> deleted = const Value.absent(),
                Value<bool> synced = const Value.absent(),
                Value<String> clientId = const Value.absent(),
                Value<String?> venteId = const Value.absent(),
                Value<int> montant = const Value.absent(),
                Value<int> montantPaye = const Value.absent(),
                Value<Devise> devise = const Value.absent(),
                Value<StatutDette> statut = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => DettesCompanion(
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deleted: deleted,
                synced: synced,
                clientId: clientId,
                venteId: venteId,
                montant: montant,
                montantPaye: montantPaye,
                devise: devise,
                statut: statut,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<bool> deleted = const Value.absent(),
                Value<bool> synced = const Value.absent(),
                required String clientId,
                Value<String?> venteId = const Value.absent(),
                required int montant,
                Value<int> montantPaye = const Value.absent(),
                required Devise devise,
                Value<StatutDette> statut = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => DettesCompanion.insert(
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deleted: deleted,
                synced: synced,
                clientId: clientId,
                venteId: venteId,
                montant: montant,
                montantPaye: montantPaye,
                devise: devise,
                statut: statut,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$DettesTable, Dette>(table),
                  $$DettesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                clientId = false,
                venteId = false,
                paiementsDetteRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (paiementsDetteRefs) db.paiementsDette,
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
                        if (clientId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.clientId,
                            referencedTable: $$DettesTableReferences
                                ._clientIdTable(db),
                            referencedColumn: $$DettesTableReferences
                                ._clientIdTable(db)
                                .id,
                          ) as T;
                        }
                        if (venteId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.venteId,
                            referencedTable: $$DettesTableReferences
                                ._venteIdTable(db),
                            referencedColumn: $$DettesTableReferences
                                ._venteIdTable(db)
                                .id,
                          ) as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (paiementsDetteRefs)
                        await $_getPrefetchedDataByColumns<
                          Dette,
                          $DettesTable,
                          PaiementDette,
                          $PaiementsDetteTable
                        >(
                          currentTable: table,
                          referencedTable: $$DettesTableReferences
                              ._paiementsDetteRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$DettesTableReferences(
                                db,
                                table,
                                p0,
                              ).paiementsDetteRefs,
                          currentColumn: 'id',
                          referencedColumn: 'dette_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$DettesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $DettesTable,
      Dette,
      $$DettesTableFilterComposer,
      $$DettesTableOrderingComposer,
      $$DettesTableAnnotationComposer,
      $$DettesTableCreateCompanionBuilder,
      $$DettesTableUpdateCompanionBuilder,
      (Dette, $$DettesTableReferences),
      Dette,
      PrefetchHooks Function({
        bool clientId,
        bool venteId,
        bool paiementsDetteRefs,
      })
    >;
typedef $$PaiementsDetteTableCreateCompanionBuilder =
    PaiementsDetteCompanion Function({
      Value<String> id,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
      Value<bool> deleted,
      Value<bool> synced,
      required String detteId,
      required int montant,
      Value<DateTime> date,
      Value<ModePaiement> modePaiement,
      Value<String?> referencePaiement,
      Value<String?> utilisateurId,
      Value<int> rowid,
    });
typedef $$PaiementsDetteTableUpdateCompanionBuilder =
    PaiementsDetteCompanion Function({
      Value<String> id,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
      Value<bool> deleted,
      Value<bool> synced,
      Value<String> detteId,
      Value<int> montant,
      Value<DateTime> date,
      Value<ModePaiement> modePaiement,
      Value<String?> referencePaiement,
      Value<String?> utilisateurId,
      Value<int> rowid,
    });

final class $$PaiementsDetteTableReferences
    extends BaseReferences<_$AppDatabase, $PaiementsDetteTable, PaiementDette> {
  $$PaiementsDetteTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $DettesTable _detteIdTable(_$AppDatabase db) =>
      db.dettes.createAlias('paiements_dette__dette_id__dettes__id');

  $$DettesTableProcessedTableManager get detteId {
    final $_column = $_itemColumn<String>('dette_id')!;

    final manager = $$DettesTableTableManager(
      $_db,
      $_db.dettes,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_detteIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $UtilisateursTable _utilisateurIdTable(_$AppDatabase db) => db
      .utilisateurs
      .createAlias('paiements_dette__utilisateur_id__utilisateurs__id');

  $$UtilisateursTableProcessedTableManager? get utilisateurId {
    final $_column = $_itemColumn<String>('utilisateur_id');
    if ($_column == null) return null;
    final manager = $$UtilisateursTableTableManager(
      $_db,
      $_db.utilisateurs,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_utilisateurIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$PaiementsDetteTableFilterComposer
    extends Composer<_$AppDatabase, $PaiementsDetteTable> {
  $$PaiementsDetteTableFilterComposer({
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

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get deleted => $composableBuilder(
    column: $table.deleted,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get synced => $composableBuilder(
    column: $table.synced,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get montant => $composableBuilder(
    column: $table.montant,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<ModePaiement, ModePaiement, String>
  get modePaiement => $composableBuilder(
    column: $table.modePaiement,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<String> get referencePaiement => $composableBuilder(
    column: $table.referencePaiement,
    builder: (column) => ColumnFilters(column),
  );

  $$DettesTableFilterComposer get detteId {
    final $$DettesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.detteId,
      referencedTable: $db.dettes,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DettesTableFilterComposer(
            $db: $db,
            $table: $db.dettes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$UtilisateursTableFilterComposer get utilisateurId {
    final $$UtilisateursTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.utilisateurId,
      referencedTable: $db.utilisateurs,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$UtilisateursTableFilterComposer(
            $db: $db,
            $table: $db.utilisateurs,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PaiementsDetteTableOrderingComposer
    extends Composer<_$AppDatabase, $PaiementsDetteTable> {
  $$PaiementsDetteTableOrderingComposer({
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

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get deleted => $composableBuilder(
    column: $table.deleted,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get synced => $composableBuilder(
    column: $table.synced,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get montant => $composableBuilder(
    column: $table.montant,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get modePaiement => $composableBuilder(
    column: $table.modePaiement,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get referencePaiement => $composableBuilder(
    column: $table.referencePaiement,
    builder: (column) => ColumnOrderings(column),
  );

  $$DettesTableOrderingComposer get detteId {
    final $$DettesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.detteId,
      referencedTable: $db.dettes,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DettesTableOrderingComposer(
            $db: $db,
            $table: $db.dettes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$UtilisateursTableOrderingComposer get utilisateurId {
    final $$UtilisateursTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.utilisateurId,
      referencedTable: $db.utilisateurs,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$UtilisateursTableOrderingComposer(
            $db: $db,
            $table: $db.utilisateurs,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PaiementsDetteTableAnnotationComposer
    extends Composer<_$AppDatabase, $PaiementsDetteTable> {
  $$PaiementsDetteTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<bool> get deleted =>
      $composableBuilder(column: $table.deleted, builder: (column) => column);

  GeneratedColumn<bool> get synced =>
      $composableBuilder(column: $table.synced, builder: (column) => column);

  GeneratedColumn<int> get montant =>
      $composableBuilder(column: $table.montant, builder: (column) => column);

  GeneratedColumn<DateTime> get date =>
      $composableBuilder(column: $table.date, builder: (column) => column);

  GeneratedColumnWithTypeConverter<ModePaiement, String> get modePaiement =>
      $composableBuilder(
        column: $table.modePaiement,
        builder: (column) => column,
      );

  GeneratedColumn<String> get referencePaiement => $composableBuilder(
    column: $table.referencePaiement,
    builder: (column) => column,
  );

  $$DettesTableAnnotationComposer get detteId {
    final $$DettesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.detteId,
      referencedTable: $db.dettes,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DettesTableAnnotationComposer(
            $db: $db,
            $table: $db.dettes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$UtilisateursTableAnnotationComposer get utilisateurId {
    final $$UtilisateursTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.utilisateurId,
      referencedTable: $db.utilisateurs,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$UtilisateursTableAnnotationComposer(
            $db: $db,
            $table: $db.utilisateurs,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PaiementsDetteTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $PaiementsDetteTable,
          PaiementDette,
          $$PaiementsDetteTableFilterComposer,
          $$PaiementsDetteTableOrderingComposer,
          $$PaiementsDetteTableAnnotationComposer,
          $$PaiementsDetteTableCreateCompanionBuilder,
          $$PaiementsDetteTableUpdateCompanionBuilder,
          (PaiementDette, $$PaiementsDetteTableReferences),
          PaiementDette,
          PrefetchHooks Function({bool detteId, bool utilisateurId})
        > {
  $$PaiementsDetteTableTableManager(
    _$AppDatabase db,
    $PaiementsDetteTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PaiementsDetteTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PaiementsDetteTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PaiementsDetteTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<bool> deleted = const Value.absent(),
                Value<bool> synced = const Value.absent(),
                Value<String> detteId = const Value.absent(),
                Value<int> montant = const Value.absent(),
                Value<DateTime> date = const Value.absent(),
                Value<ModePaiement> modePaiement = const Value.absent(),
                Value<String?> referencePaiement = const Value.absent(),
                Value<String?> utilisateurId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PaiementsDetteCompanion(
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deleted: deleted,
                synced: synced,
                detteId: detteId,
                montant: montant,
                date: date,
                modePaiement: modePaiement,
                referencePaiement: referencePaiement,
                utilisateurId: utilisateurId,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<bool> deleted = const Value.absent(),
                Value<bool> synced = const Value.absent(),
                required String detteId,
                required int montant,
                Value<DateTime> date = const Value.absent(),
                Value<ModePaiement> modePaiement = const Value.absent(),
                Value<String?> referencePaiement = const Value.absent(),
                Value<String?> utilisateurId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PaiementsDetteCompanion.insert(
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deleted: deleted,
                synced: synced,
                detteId: detteId,
                montant: montant,
                date: date,
                modePaiement: modePaiement,
                referencePaiement: referencePaiement,
                utilisateurId: utilisateurId,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$PaiementsDetteTable, PaiementDette>(table),
                  $$PaiementsDetteTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({detteId = false, utilisateurId = false}) {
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
                    if (detteId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.detteId,
                        referencedTable: $$PaiementsDetteTableReferences
                            ._detteIdTable(db),
                        referencedColumn: $$PaiementsDetteTableReferences
                            ._detteIdTable(db)
                            .id,
                      ) as T;
                    }
                    if (utilisateurId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.utilisateurId,
                        referencedTable: $$PaiementsDetteTableReferences
                            ._utilisateurIdTable(db),
                        referencedColumn: $$PaiementsDetteTableReferences
                            ._utilisateurIdTable(db)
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

typedef $$PaiementsDetteTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $PaiementsDetteTable,
      PaiementDette,
      $$PaiementsDetteTableFilterComposer,
      $$PaiementsDetteTableOrderingComposer,
      $$PaiementsDetteTableAnnotationComposer,
      $$PaiementsDetteTableCreateCompanionBuilder,
      $$PaiementsDetteTableUpdateCompanionBuilder,
      (PaiementDette, $$PaiementsDetteTableReferences),
      PaiementDette,
      PrefetchHooks Function({bool detteId, bool utilisateurId})
    >;
typedef $$ChargesTableCreateCompanionBuilder = ChargesCompanion Function({
  Value<String> id,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
  Value<bool> deleted,
  Value<bool> synced,
  required TypeCharge type,
  required int montant,
  required Devise devise,
  Value<DateTime> date,
  Value<String?> description,
  Value<int> rowid,
});
typedef $$ChargesTableUpdateCompanionBuilder = ChargesCompanion Function({
  Value<String> id,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
  Value<bool> deleted,
  Value<bool> synced,
  Value<TypeCharge> type,
  Value<int> montant,
  Value<Devise> devise,
  Value<DateTime> date,
  Value<String?> description,
  Value<int> rowid,
});

class $$ChargesTableFilterComposer
    extends Composer<_$AppDatabase, $ChargesTable> {
  $$ChargesTableFilterComposer({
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

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get deleted => $composableBuilder(
    column: $table.deleted,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get synced => $composableBuilder(
    column: $table.synced,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<TypeCharge, TypeCharge, String> get type =>
      $composableBuilder(
        column: $table.type,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<int> get montant => $composableBuilder(
    column: $table.montant,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<Devise, Devise, String> get devise =>
      $composableBuilder(
        column: $table.devise,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<DateTime> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ChargesTableOrderingComposer
    extends Composer<_$AppDatabase, $ChargesTable> {
  $$ChargesTableOrderingComposer({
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

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get deleted => $composableBuilder(
    column: $table.deleted,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get synced => $composableBuilder(
    column: $table.synced,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get montant => $composableBuilder(
    column: $table.montant,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get devise => $composableBuilder(
    column: $table.devise,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ChargesTableAnnotationComposer
    extends Composer<_$AppDatabase, $ChargesTable> {
  $$ChargesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<bool> get deleted =>
      $composableBuilder(column: $table.deleted, builder: (column) => column);

  GeneratedColumn<bool> get synced =>
      $composableBuilder(column: $table.synced, builder: (column) => column);

  GeneratedColumnWithTypeConverter<TypeCharge, String> get type =>
      $composableBuilder(column: $table.type, builder: (column) => column);

  GeneratedColumn<int> get montant =>
      $composableBuilder(column: $table.montant, builder: (column) => column);

  GeneratedColumnWithTypeConverter<Devise, String> get devise =>
      $composableBuilder(column: $table.devise, builder: (column) => column);

  GeneratedColumn<DateTime> get date =>
      $composableBuilder(column: $table.date, builder: (column) => column);

  GeneratedColumn<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => column,
  );
}

class $$ChargesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ChargesTable,
          Charge,
          $$ChargesTableFilterComposer,
          $$ChargesTableOrderingComposer,
          $$ChargesTableAnnotationComposer,
          $$ChargesTableCreateCompanionBuilder,
          $$ChargesTableUpdateCompanionBuilder,
          (Charge, BaseReferences<_$AppDatabase, $ChargesTable, Charge>),
          Charge,
          PrefetchHooks Function()
        > {
  $$ChargesTableTableManager(_$AppDatabase db, $ChargesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ChargesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ChargesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ChargesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<bool> deleted = const Value.absent(),
                Value<bool> synced = const Value.absent(),
                Value<TypeCharge> type = const Value.absent(),
                Value<int> montant = const Value.absent(),
                Value<Devise> devise = const Value.absent(),
                Value<DateTime> date = const Value.absent(),
                Value<String?> description = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ChargesCompanion(
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deleted: deleted,
                synced: synced,
                type: type,
                montant: montant,
                devise: devise,
                date: date,
                description: description,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<bool> deleted = const Value.absent(),
                Value<bool> synced = const Value.absent(),
                required TypeCharge type,
                required int montant,
                required Devise devise,
                Value<DateTime> date = const Value.absent(),
                Value<String?> description = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ChargesCompanion.insert(
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deleted: deleted,
                synced: synced,
                type: type,
                montant: montant,
                devise: devise,
                date: date,
                description: description,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ChargesTable, Charge>(table),
                  BaseReferences<_$AppDatabase, $ChargesTable, Charge>(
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

typedef $$ChargesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ChargesTable,
      Charge,
      $$ChargesTableFilterComposer,
      $$ChargesTableOrderingComposer,
      $$ChargesTableAnnotationComposer,
      $$ChargesTableCreateCompanionBuilder,
      $$ChargesTableUpdateCompanionBuilder,
      (Charge, BaseReferences<_$AppDatabase, $ChargesTable, Charge>),
      Charge,
      PrefetchHooks Function()
    >;
typedef $$TauxChangeTableCreateCompanionBuilder = TauxChangeCompanion Function({
  Value<String> id,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
  Value<bool> deleted,
  Value<bool> synced,
  required DateTime date,
  required double usdVersCdf,
  Value<int> rowid,
});
typedef $$TauxChangeTableUpdateCompanionBuilder = TauxChangeCompanion Function({
  Value<String> id,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
  Value<bool> deleted,
  Value<bool> synced,
  Value<DateTime> date,
  Value<double> usdVersCdf,
  Value<int> rowid,
});

class $$TauxChangeTableFilterComposer
    extends Composer<_$AppDatabase, $TauxChangeTable> {
  $$TauxChangeTableFilterComposer({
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

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get deleted => $composableBuilder(
    column: $table.deleted,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get synced => $composableBuilder(
    column: $table.synced,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get usdVersCdf => $composableBuilder(
    column: $table.usdVersCdf,
    builder: (column) => ColumnFilters(column),
  );
}

class $$TauxChangeTableOrderingComposer
    extends Composer<_$AppDatabase, $TauxChangeTable> {
  $$TauxChangeTableOrderingComposer({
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

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get deleted => $composableBuilder(
    column: $table.deleted,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get synced => $composableBuilder(
    column: $table.synced,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get usdVersCdf => $composableBuilder(
    column: $table.usdVersCdf,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$TauxChangeTableAnnotationComposer
    extends Composer<_$AppDatabase, $TauxChangeTable> {
  $$TauxChangeTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<bool> get deleted =>
      $composableBuilder(column: $table.deleted, builder: (column) => column);

  GeneratedColumn<bool> get synced =>
      $composableBuilder(column: $table.synced, builder: (column) => column);

  GeneratedColumn<DateTime> get date =>
      $composableBuilder(column: $table.date, builder: (column) => column);

  GeneratedColumn<double> get usdVersCdf => $composableBuilder(
    column: $table.usdVersCdf,
    builder: (column) => column,
  );
}

class $$TauxChangeTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $TauxChangeTable,
          TauxDeChange,
          $$TauxChangeTableFilterComposer,
          $$TauxChangeTableOrderingComposer,
          $$TauxChangeTableAnnotationComposer,
          $$TauxChangeTableCreateCompanionBuilder,
          $$TauxChangeTableUpdateCompanionBuilder,
          (
            TauxDeChange,
            BaseReferences<_$AppDatabase, $TauxChangeTable, TauxDeChange>,
          ),
          TauxDeChange,
          PrefetchHooks Function()
        > {
  $$TauxChangeTableTableManager(_$AppDatabase db, $TauxChangeTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$TauxChangeTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$TauxChangeTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$TauxChangeTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<bool> deleted = const Value.absent(),
                Value<bool> synced = const Value.absent(),
                Value<DateTime> date = const Value.absent(),
                Value<double> usdVersCdf = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => TauxChangeCompanion(
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deleted: deleted,
                synced: synced,
                date: date,
                usdVersCdf: usdVersCdf,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<bool> deleted = const Value.absent(),
                Value<bool> synced = const Value.absent(),
                required DateTime date,
                required double usdVersCdf,
                Value<int> rowid = const Value.absent(),
              }) => TauxChangeCompanion.insert(
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deleted: deleted,
                synced: synced,
                date: date,
                usdVersCdf: usdVersCdf,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$TauxChangeTable, TauxDeChange>(table),
                  BaseReferences<_$AppDatabase, $TauxChangeTable, TauxDeChange>(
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

typedef $$TauxChangeTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $TauxChangeTable,
      TauxDeChange,
      $$TauxChangeTableFilterComposer,
      $$TauxChangeTableOrderingComposer,
      $$TauxChangeTableAnnotationComposer,
      $$TauxChangeTableCreateCompanionBuilder,
      $$TauxChangeTableUpdateCompanionBuilder,
      (
        TauxDeChange,
        BaseReferences<_$AppDatabase, $TauxChangeTable, TauxDeChange>,
      ),
      TauxDeChange,
      PrefetchHooks Function()
    >;
typedef $$CloturesCaisseTableCreateCompanionBuilder =
    CloturesCaisseCompanion Function({
      Value<String> id,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
      Value<bool> deleted,
      Value<bool> synced,
      Value<DateTime> date,
      Value<String?> utilisateurId,
      required int attenduUsd,
      required int attenduCdf,
      required int compteUsd,
      required int compteCdf,
      required int ecartUsd,
      required int ecartCdf,
      Value<String?> commentaire,
      Value<DateTime?> debut,
      Value<String?> details,
      Value<int> rowid,
    });
typedef $$CloturesCaisseTableUpdateCompanionBuilder =
    CloturesCaisseCompanion Function({
      Value<String> id,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
      Value<bool> deleted,
      Value<bool> synced,
      Value<DateTime> date,
      Value<String?> utilisateurId,
      Value<int> attenduUsd,
      Value<int> attenduCdf,
      Value<int> compteUsd,
      Value<int> compteCdf,
      Value<int> ecartUsd,
      Value<int> ecartCdf,
      Value<String?> commentaire,
      Value<DateTime?> debut,
      Value<String?> details,
      Value<int> rowid,
    });

final class $$CloturesCaisseTableReferences
    extends BaseReferences<_$AppDatabase, $CloturesCaisseTable, ClotureCaisse> {
  $$CloturesCaisseTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $UtilisateursTable _utilisateurIdTable(_$AppDatabase db) => db
      .utilisateurs
      .createAlias('clotures_caisse__utilisateur_id__utilisateurs__id');

  $$UtilisateursTableProcessedTableManager? get utilisateurId {
    final $_column = $_itemColumn<String>('utilisateur_id');
    if ($_column == null) return null;
    final manager = $$UtilisateursTableTableManager(
      $_db,
      $_db.utilisateurs,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_utilisateurIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$CloturesCaisseTableFilterComposer
    extends Composer<_$AppDatabase, $CloturesCaisseTable> {
  $$CloturesCaisseTableFilterComposer({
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

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get deleted => $composableBuilder(
    column: $table.deleted,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get synced => $composableBuilder(
    column: $table.synced,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get attenduUsd => $composableBuilder(
    column: $table.attenduUsd,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get attenduCdf => $composableBuilder(
    column: $table.attenduCdf,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get compteUsd => $composableBuilder(
    column: $table.compteUsd,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get compteCdf => $composableBuilder(
    column: $table.compteCdf,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get ecartUsd => $composableBuilder(
    column: $table.ecartUsd,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get ecartCdf => $composableBuilder(
    column: $table.ecartCdf,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get commentaire => $composableBuilder(
    column: $table.commentaire,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get debut => $composableBuilder(
    column: $table.debut,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get details => $composableBuilder(
    column: $table.details,
    builder: (column) => ColumnFilters(column),
  );

  $$UtilisateursTableFilterComposer get utilisateurId {
    final $$UtilisateursTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.utilisateurId,
      referencedTable: $db.utilisateurs,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$UtilisateursTableFilterComposer(
            $db: $db,
            $table: $db.utilisateurs,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$CloturesCaisseTableOrderingComposer
    extends Composer<_$AppDatabase, $CloturesCaisseTable> {
  $$CloturesCaisseTableOrderingComposer({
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

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get deleted => $composableBuilder(
    column: $table.deleted,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get synced => $composableBuilder(
    column: $table.synced,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get attenduUsd => $composableBuilder(
    column: $table.attenduUsd,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get attenduCdf => $composableBuilder(
    column: $table.attenduCdf,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get compteUsd => $composableBuilder(
    column: $table.compteUsd,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get compteCdf => $composableBuilder(
    column: $table.compteCdf,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get ecartUsd => $composableBuilder(
    column: $table.ecartUsd,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get ecartCdf => $composableBuilder(
    column: $table.ecartCdf,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get commentaire => $composableBuilder(
    column: $table.commentaire,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get debut => $composableBuilder(
    column: $table.debut,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get details => $composableBuilder(
    column: $table.details,
    builder: (column) => ColumnOrderings(column),
  );

  $$UtilisateursTableOrderingComposer get utilisateurId {
    final $$UtilisateursTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.utilisateurId,
      referencedTable: $db.utilisateurs,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$UtilisateursTableOrderingComposer(
            $db: $db,
            $table: $db.utilisateurs,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$CloturesCaisseTableAnnotationComposer
    extends Composer<_$AppDatabase, $CloturesCaisseTable> {
  $$CloturesCaisseTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<bool> get deleted =>
      $composableBuilder(column: $table.deleted, builder: (column) => column);

  GeneratedColumn<bool> get synced =>
      $composableBuilder(column: $table.synced, builder: (column) => column);

  GeneratedColumn<DateTime> get date =>
      $composableBuilder(column: $table.date, builder: (column) => column);

  GeneratedColumn<int> get attenduUsd => $composableBuilder(
    column: $table.attenduUsd,
    builder: (column) => column,
  );

  GeneratedColumn<int> get attenduCdf => $composableBuilder(
    column: $table.attenduCdf,
    builder: (column) => column,
  );

  GeneratedColumn<int> get compteUsd =>
      $composableBuilder(column: $table.compteUsd, builder: (column) => column);

  GeneratedColumn<int> get compteCdf =>
      $composableBuilder(column: $table.compteCdf, builder: (column) => column);

  GeneratedColumn<int> get ecartUsd =>
      $composableBuilder(column: $table.ecartUsd, builder: (column) => column);

  GeneratedColumn<int> get ecartCdf =>
      $composableBuilder(column: $table.ecartCdf, builder: (column) => column);

  GeneratedColumn<String> get commentaire => $composableBuilder(
    column: $table.commentaire,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get debut =>
      $composableBuilder(column: $table.debut, builder: (column) => column);

  GeneratedColumn<String> get details =>
      $composableBuilder(column: $table.details, builder: (column) => column);

  $$UtilisateursTableAnnotationComposer get utilisateurId {
    final $$UtilisateursTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.utilisateurId,
      referencedTable: $db.utilisateurs,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$UtilisateursTableAnnotationComposer(
            $db: $db,
            $table: $db.utilisateurs,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$CloturesCaisseTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CloturesCaisseTable,
          ClotureCaisse,
          $$CloturesCaisseTableFilterComposer,
          $$CloturesCaisseTableOrderingComposer,
          $$CloturesCaisseTableAnnotationComposer,
          $$CloturesCaisseTableCreateCompanionBuilder,
          $$CloturesCaisseTableUpdateCompanionBuilder,
          (ClotureCaisse, $$CloturesCaisseTableReferences),
          ClotureCaisse,
          PrefetchHooks Function({bool utilisateurId})
        > {
  $$CloturesCaisseTableTableManager(
    _$AppDatabase db,
    $CloturesCaisseTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CloturesCaisseTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CloturesCaisseTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CloturesCaisseTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<bool> deleted = const Value.absent(),
                Value<bool> synced = const Value.absent(),
                Value<DateTime> date = const Value.absent(),
                Value<String?> utilisateurId = const Value.absent(),
                Value<int> attenduUsd = const Value.absent(),
                Value<int> attenduCdf = const Value.absent(),
                Value<int> compteUsd = const Value.absent(),
                Value<int> compteCdf = const Value.absent(),
                Value<int> ecartUsd = const Value.absent(),
                Value<int> ecartCdf = const Value.absent(),
                Value<String?> commentaire = const Value.absent(),
                Value<DateTime?> debut = const Value.absent(),
                Value<String?> details = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CloturesCaisseCompanion(
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deleted: deleted,
                synced: synced,
                date: date,
                utilisateurId: utilisateurId,
                attenduUsd: attenduUsd,
                attenduCdf: attenduCdf,
                compteUsd: compteUsd,
                compteCdf: compteCdf,
                ecartUsd: ecartUsd,
                ecartCdf: ecartCdf,
                commentaire: commentaire,
                debut: debut,
                details: details,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<bool> deleted = const Value.absent(),
                Value<bool> synced = const Value.absent(),
                Value<DateTime> date = const Value.absent(),
                Value<String?> utilisateurId = const Value.absent(),
                required int attenduUsd,
                required int attenduCdf,
                required int compteUsd,
                required int compteCdf,
                required int ecartUsd,
                required int ecartCdf,
                Value<String?> commentaire = const Value.absent(),
                Value<DateTime?> debut = const Value.absent(),
                Value<String?> details = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CloturesCaisseCompanion.insert(
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deleted: deleted,
                synced: synced,
                date: date,
                utilisateurId: utilisateurId,
                attenduUsd: attenduUsd,
                attenduCdf: attenduCdf,
                compteUsd: compteUsd,
                compteCdf: compteCdf,
                ecartUsd: ecartUsd,
                ecartCdf: ecartCdf,
                commentaire: commentaire,
                debut: debut,
                details: details,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$CloturesCaisseTable, ClotureCaisse>(table),
                  $$CloturesCaisseTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({utilisateurId = false}) {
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
                    if (utilisateurId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.utilisateurId,
                        referencedTable: $$CloturesCaisseTableReferences
                            ._utilisateurIdTable(db),
                        referencedColumn: $$CloturesCaisseTableReferences
                            ._utilisateurIdTable(db)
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

typedef $$CloturesCaisseTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CloturesCaisseTable,
      ClotureCaisse,
      $$CloturesCaisseTableFilterComposer,
      $$CloturesCaisseTableOrderingComposer,
      $$CloturesCaisseTableAnnotationComposer,
      $$CloturesCaisseTableCreateCompanionBuilder,
      $$CloturesCaisseTableUpdateCompanionBuilder,
      (ClotureCaisse, $$CloturesCaisseTableReferences),
      ClotureCaisse,
      PrefetchHooks Function({bool utilisateurId})
    >;
typedef $$JournalAuditTableCreateCompanionBuilder =
    JournalAuditCompanion Function({
      Value<String> id,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
      Value<bool> deleted,
      Value<bool> synced,
      Value<String?> utilisateurId,
      required String action,
      required String nomTable,
      Value<String?> enregistrementId,
      Value<String?> ancienneValeur,
      Value<String?> nouvelleValeur,
      Value<DateTime> date,
      Value<int> rowid,
    });
typedef $$JournalAuditTableUpdateCompanionBuilder =
    JournalAuditCompanion Function({
      Value<String> id,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
      Value<bool> deleted,
      Value<bool> synced,
      Value<String?> utilisateurId,
      Value<String> action,
      Value<String> nomTable,
      Value<String?> enregistrementId,
      Value<String?> ancienneValeur,
      Value<String?> nouvelleValeur,
      Value<DateTime> date,
      Value<int> rowid,
    });

final class $$JournalAuditTableReferences
    extends BaseReferences<_$AppDatabase, $JournalAuditTable, EntreeAudit> {
  $$JournalAuditTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $UtilisateursTable _utilisateurIdTable(_$AppDatabase db) => db
      .utilisateurs
      .createAlias('journal_audit__utilisateur_id__utilisateurs__id');

  $$UtilisateursTableProcessedTableManager? get utilisateurId {
    final $_column = $_itemColumn<String>('utilisateur_id');
    if ($_column == null) return null;
    final manager = $$UtilisateursTableTableManager(
      $_db,
      $_db.utilisateurs,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_utilisateurIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$JournalAuditTableFilterComposer
    extends Composer<_$AppDatabase, $JournalAuditTable> {
  $$JournalAuditTableFilterComposer({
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

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get deleted => $composableBuilder(
    column: $table.deleted,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get synced => $composableBuilder(
    column: $table.synced,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get action => $composableBuilder(
    column: $table.action,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get nomTable => $composableBuilder(
    column: $table.nomTable,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get enregistrementId => $composableBuilder(
    column: $table.enregistrementId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get ancienneValeur => $composableBuilder(
    column: $table.ancienneValeur,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get nouvelleValeur => $composableBuilder(
    column: $table.nouvelleValeur,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnFilters(column),
  );

  $$UtilisateursTableFilterComposer get utilisateurId {
    final $$UtilisateursTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.utilisateurId,
      referencedTable: $db.utilisateurs,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$UtilisateursTableFilterComposer(
            $db: $db,
            $table: $db.utilisateurs,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$JournalAuditTableOrderingComposer
    extends Composer<_$AppDatabase, $JournalAuditTable> {
  $$JournalAuditTableOrderingComposer({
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

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get deleted => $composableBuilder(
    column: $table.deleted,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get synced => $composableBuilder(
    column: $table.synced,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get action => $composableBuilder(
    column: $table.action,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nomTable => $composableBuilder(
    column: $table.nomTable,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get enregistrementId => $composableBuilder(
    column: $table.enregistrementId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get ancienneValeur => $composableBuilder(
    column: $table.ancienneValeur,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nouvelleValeur => $composableBuilder(
    column: $table.nouvelleValeur,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnOrderings(column),
  );

  $$UtilisateursTableOrderingComposer get utilisateurId {
    final $$UtilisateursTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.utilisateurId,
      referencedTable: $db.utilisateurs,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$UtilisateursTableOrderingComposer(
            $db: $db,
            $table: $db.utilisateurs,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$JournalAuditTableAnnotationComposer
    extends Composer<_$AppDatabase, $JournalAuditTable> {
  $$JournalAuditTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<bool> get deleted =>
      $composableBuilder(column: $table.deleted, builder: (column) => column);

  GeneratedColumn<bool> get synced =>
      $composableBuilder(column: $table.synced, builder: (column) => column);

  GeneratedColumn<String> get action =>
      $composableBuilder(column: $table.action, builder: (column) => column);

  GeneratedColumn<String> get nomTable =>
      $composableBuilder(column: $table.nomTable, builder: (column) => column);

  GeneratedColumn<String> get enregistrementId => $composableBuilder(
    column: $table.enregistrementId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get ancienneValeur => $composableBuilder(
    column: $table.ancienneValeur,
    builder: (column) => column,
  );

  GeneratedColumn<String> get nouvelleValeur => $composableBuilder(
    column: $table.nouvelleValeur,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get date =>
      $composableBuilder(column: $table.date, builder: (column) => column);

  $$UtilisateursTableAnnotationComposer get utilisateurId {
    final $$UtilisateursTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.utilisateurId,
      referencedTable: $db.utilisateurs,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$UtilisateursTableAnnotationComposer(
            $db: $db,
            $table: $db.utilisateurs,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$JournalAuditTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $JournalAuditTable,
          EntreeAudit,
          $$JournalAuditTableFilterComposer,
          $$JournalAuditTableOrderingComposer,
          $$JournalAuditTableAnnotationComposer,
          $$JournalAuditTableCreateCompanionBuilder,
          $$JournalAuditTableUpdateCompanionBuilder,
          (EntreeAudit, $$JournalAuditTableReferences),
          EntreeAudit,
          PrefetchHooks Function({bool utilisateurId})
        > {
  $$JournalAuditTableTableManager(_$AppDatabase db, $JournalAuditTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$JournalAuditTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$JournalAuditTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$JournalAuditTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<bool> deleted = const Value.absent(),
                Value<bool> synced = const Value.absent(),
                Value<String?> utilisateurId = const Value.absent(),
                Value<String> action = const Value.absent(),
                Value<String> nomTable = const Value.absent(),
                Value<String?> enregistrementId = const Value.absent(),
                Value<String?> ancienneValeur = const Value.absent(),
                Value<String?> nouvelleValeur = const Value.absent(),
                Value<DateTime> date = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => JournalAuditCompanion(
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deleted: deleted,
                synced: synced,
                utilisateurId: utilisateurId,
                action: action,
                nomTable: nomTable,
                enregistrementId: enregistrementId,
                ancienneValeur: ancienneValeur,
                nouvelleValeur: nouvelleValeur,
                date: date,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<bool> deleted = const Value.absent(),
                Value<bool> synced = const Value.absent(),
                Value<String?> utilisateurId = const Value.absent(),
                required String action,
                required String nomTable,
                Value<String?> enregistrementId = const Value.absent(),
                Value<String?> ancienneValeur = const Value.absent(),
                Value<String?> nouvelleValeur = const Value.absent(),
                Value<DateTime> date = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => JournalAuditCompanion.insert(
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deleted: deleted,
                synced: synced,
                utilisateurId: utilisateurId,
                action: action,
                nomTable: nomTable,
                enregistrementId: enregistrementId,
                ancienneValeur: ancienneValeur,
                nouvelleValeur: nouvelleValeur,
                date: date,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$JournalAuditTable, EntreeAudit>(table),
                  $$JournalAuditTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({utilisateurId = false}) {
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
                    if (utilisateurId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.utilisateurId,
                        referencedTable: $$JournalAuditTableReferences
                            ._utilisateurIdTable(db),
                        referencedColumn: $$JournalAuditTableReferences
                            ._utilisateurIdTable(db)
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

typedef $$JournalAuditTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $JournalAuditTable,
      EntreeAudit,
      $$JournalAuditTableFilterComposer,
      $$JournalAuditTableOrderingComposer,
      $$JournalAuditTableAnnotationComposer,
      $$JournalAuditTableCreateCompanionBuilder,
      $$JournalAuditTableUpdateCompanionBuilder,
      (EntreeAudit, $$JournalAuditTableReferences),
      EntreeAudit,
      PrefetchHooks Function({bool utilisateurId})
    >;
typedef $$ParametresTableCreateCompanionBuilder = ParametresCompanion Function({
  Value<String> id,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
  Value<bool> deleted,
  Value<bool> synced,
  required String nomPharmacie,
  Value<String?> adresse,
  Value<String?> telephone,
  Value<String?> licenceCle,
  Value<bool> licenceActive,
  Value<int> moisAlertePeremption,
  Value<int> seuilStockDefaut,
  Value<int> rowid,
});
typedef $$ParametresTableUpdateCompanionBuilder = ParametresCompanion Function({
  Value<String> id,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
  Value<bool> deleted,
  Value<bool> synced,
  Value<String> nomPharmacie,
  Value<String?> adresse,
  Value<String?> telephone,
  Value<String?> licenceCle,
  Value<bool> licenceActive,
  Value<int> moisAlertePeremption,
  Value<int> seuilStockDefaut,
  Value<int> rowid,
});

class $$ParametresTableFilterComposer
    extends Composer<_$AppDatabase, $ParametresTable> {
  $$ParametresTableFilterComposer({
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

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get deleted => $composableBuilder(
    column: $table.deleted,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get synced => $composableBuilder(
    column: $table.synced,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get nomPharmacie => $composableBuilder(
    column: $table.nomPharmacie,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get adresse => $composableBuilder(
    column: $table.adresse,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get telephone => $composableBuilder(
    column: $table.telephone,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get licenceCle => $composableBuilder(
    column: $table.licenceCle,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get licenceActive => $composableBuilder(
    column: $table.licenceActive,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get moisAlertePeremption => $composableBuilder(
    column: $table.moisAlertePeremption,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get seuilStockDefaut => $composableBuilder(
    column: $table.seuilStockDefaut,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ParametresTableOrderingComposer
    extends Composer<_$AppDatabase, $ParametresTable> {
  $$ParametresTableOrderingComposer({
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

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get deleted => $composableBuilder(
    column: $table.deleted,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get synced => $composableBuilder(
    column: $table.synced,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nomPharmacie => $composableBuilder(
    column: $table.nomPharmacie,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get adresse => $composableBuilder(
    column: $table.adresse,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get telephone => $composableBuilder(
    column: $table.telephone,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get licenceCle => $composableBuilder(
    column: $table.licenceCle,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get licenceActive => $composableBuilder(
    column: $table.licenceActive,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get moisAlertePeremption => $composableBuilder(
    column: $table.moisAlertePeremption,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get seuilStockDefaut => $composableBuilder(
    column: $table.seuilStockDefaut,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ParametresTableAnnotationComposer
    extends Composer<_$AppDatabase, $ParametresTable> {
  $$ParametresTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<bool> get deleted =>
      $composableBuilder(column: $table.deleted, builder: (column) => column);

  GeneratedColumn<bool> get synced =>
      $composableBuilder(column: $table.synced, builder: (column) => column);

  GeneratedColumn<String> get nomPharmacie => $composableBuilder(
    column: $table.nomPharmacie,
    builder: (column) => column,
  );

  GeneratedColumn<String> get adresse =>
      $composableBuilder(column: $table.adresse, builder: (column) => column);

  GeneratedColumn<String> get telephone =>
      $composableBuilder(column: $table.telephone, builder: (column) => column);

  GeneratedColumn<String> get licenceCle => $composableBuilder(
    column: $table.licenceCle,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get licenceActive => $composableBuilder(
    column: $table.licenceActive,
    builder: (column) => column,
  );

  GeneratedColumn<int> get moisAlertePeremption => $composableBuilder(
    column: $table.moisAlertePeremption,
    builder: (column) => column,
  );

  GeneratedColumn<int> get seuilStockDefaut => $composableBuilder(
    column: $table.seuilStockDefaut,
    builder: (column) => column,
  );
}

class $$ParametresTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ParametresTable,
          ParametresPharmacie,
          $$ParametresTableFilterComposer,
          $$ParametresTableOrderingComposer,
          $$ParametresTableAnnotationComposer,
          $$ParametresTableCreateCompanionBuilder,
          $$ParametresTableUpdateCompanionBuilder,
          (
            ParametresPharmacie,
            BaseReferences<
              _$AppDatabase,
              $ParametresTable,
              ParametresPharmacie
            >,
          ),
          ParametresPharmacie,
          PrefetchHooks Function()
        > {
  $$ParametresTableTableManager(_$AppDatabase db, $ParametresTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ParametresTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ParametresTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ParametresTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<bool> deleted = const Value.absent(),
                Value<bool> synced = const Value.absent(),
                Value<String> nomPharmacie = const Value.absent(),
                Value<String?> adresse = const Value.absent(),
                Value<String?> telephone = const Value.absent(),
                Value<String?> licenceCle = const Value.absent(),
                Value<bool> licenceActive = const Value.absent(),
                Value<int> moisAlertePeremption = const Value.absent(),
                Value<int> seuilStockDefaut = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ParametresCompanion(
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deleted: deleted,
                synced: synced,
                nomPharmacie: nomPharmacie,
                adresse: adresse,
                telephone: telephone,
                licenceCle: licenceCle,
                licenceActive: licenceActive,
                moisAlertePeremption: moisAlertePeremption,
                seuilStockDefaut: seuilStockDefaut,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<bool> deleted = const Value.absent(),
                Value<bool> synced = const Value.absent(),
                required String nomPharmacie,
                Value<String?> adresse = const Value.absent(),
                Value<String?> telephone = const Value.absent(),
                Value<String?> licenceCle = const Value.absent(),
                Value<bool> licenceActive = const Value.absent(),
                Value<int> moisAlertePeremption = const Value.absent(),
                Value<int> seuilStockDefaut = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ParametresCompanion.insert(
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deleted: deleted,
                synced: synced,
                nomPharmacie: nomPharmacie,
                adresse: adresse,
                telephone: telephone,
                licenceCle: licenceCle,
                licenceActive: licenceActive,
                moisAlertePeremption: moisAlertePeremption,
                seuilStockDefaut: seuilStockDefaut,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ParametresTable, ParametresPharmacie>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $ParametresTable,
                    ParametresPharmacie
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ParametresTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ParametresTable,
      ParametresPharmacie,
      $$ParametresTableFilterComposer,
      $$ParametresTableOrderingComposer,
      $$ParametresTableAnnotationComposer,
      $$ParametresTableCreateCompanionBuilder,
      $$ParametresTableUpdateCompanionBuilder,
      (
        ParametresPharmacie,
        BaseReferences<_$AppDatabase, $ParametresTable, ParametresPharmacie>,
      ),
      ParametresPharmacie,
      PrefetchHooks Function()
    >;
typedef $$ReglagesAppareilTableCreateCompanionBuilder =
    ReglagesAppareilCompanion Function({
      required String cle,
      required String valeur,
      Value<int> rowid,
    });
typedef $$ReglagesAppareilTableUpdateCompanionBuilder =
    ReglagesAppareilCompanion Function({
      Value<String> cle,
      Value<String> valeur,
      Value<int> rowid,
    });

class $$ReglagesAppareilTableFilterComposer
    extends Composer<_$AppDatabase, $ReglagesAppareilTable> {
  $$ReglagesAppareilTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get cle => $composableBuilder(
    column: $table.cle,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get valeur => $composableBuilder(
    column: $table.valeur,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ReglagesAppareilTableOrderingComposer
    extends Composer<_$AppDatabase, $ReglagesAppareilTable> {
  $$ReglagesAppareilTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get cle => $composableBuilder(
    column: $table.cle,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get valeur => $composableBuilder(
    column: $table.valeur,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ReglagesAppareilTableAnnotationComposer
    extends Composer<_$AppDatabase, $ReglagesAppareilTable> {
  $$ReglagesAppareilTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get cle =>
      $composableBuilder(column: $table.cle, builder: (column) => column);

  GeneratedColumn<String> get valeur =>
      $composableBuilder(column: $table.valeur, builder: (column) => column);
}

class $$ReglagesAppareilTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ReglagesAppareilTable,
          ReglageAppareil,
          $$ReglagesAppareilTableFilterComposer,
          $$ReglagesAppareilTableOrderingComposer,
          $$ReglagesAppareilTableAnnotationComposer,
          $$ReglagesAppareilTableCreateCompanionBuilder,
          $$ReglagesAppareilTableUpdateCompanionBuilder,
          (
            ReglageAppareil,
            BaseReferences<
              _$AppDatabase,
              $ReglagesAppareilTable,
              ReglageAppareil
            >,
          ),
          ReglageAppareil,
          PrefetchHooks Function()
        > {
  $$ReglagesAppareilTableTableManager(
    _$AppDatabase db,
    $ReglagesAppareilTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ReglagesAppareilTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ReglagesAppareilTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ReglagesAppareilTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> cle = const Value.absent(),
                Value<String> valeur = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ReglagesAppareilCompanion(
                cle: cle,
                valeur: valeur,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String cle,
                required String valeur,
                Value<int> rowid = const Value.absent(),
              }) => ReglagesAppareilCompanion.insert(
                cle: cle,
                valeur: valeur,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ReglagesAppareilTable, ReglageAppareil>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $ReglagesAppareilTable,
                    ReglageAppareil
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ReglagesAppareilTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ReglagesAppareilTable,
      ReglageAppareil,
      $$ReglagesAppareilTableFilterComposer,
      $$ReglagesAppareilTableOrderingComposer,
      $$ReglagesAppareilTableAnnotationComposer,
      $$ReglagesAppareilTableCreateCompanionBuilder,
      $$ReglagesAppareilTableUpdateCompanionBuilder,
      (
        ReglageAppareil,
        BaseReferences<_$AppDatabase, $ReglagesAppareilTable, ReglageAppareil>,
      ),
      ReglageAppareil,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$CategoriesTableTableManager get categories =>
      $$CategoriesTableTableManager(_db, _db.categories);
  $$ProduitsTableTableManager get produits =>
      $$ProduitsTableTableManager(_db, _db.produits);
  $$FournisseursTableTableManager get fournisseurs =>
      $$FournisseursTableTableManager(_db, _db.fournisseurs);
  $$ClientsTableTableManager get clients =>
      $$ClientsTableTableManager(_db, _db.clients);
  $$LotsTableTableManager get lots => $$LotsTableTableManager(_db, _db.lots);
  $$MouvementsLotsTableTableManager get mouvementsLots =>
      $$MouvementsLotsTableTableManager(_db, _db.mouvementsLots);
  $$UtilisateursTableTableManager get utilisateurs =>
      $$UtilisateursTableTableManager(_db, _db.utilisateurs);
  $$AchatsTableTableManager get achats =>
      $$AchatsTableTableManager(_db, _db.achats);
  $$LignesAchatTableTableManager get lignesAchat =>
      $$LignesAchatTableTableManager(_db, _db.lignesAchat);
  $$VentesTableTableManager get ventes =>
      $$VentesTableTableManager(_db, _db.ventes);
  $$LignesVenteTableTableManager get lignesVente =>
      $$LignesVenteTableTableManager(_db, _db.lignesVente);
  $$DettesTableTableManager get dettes =>
      $$DettesTableTableManager(_db, _db.dettes);
  $$PaiementsDetteTableTableManager get paiementsDette =>
      $$PaiementsDetteTableTableManager(_db, _db.paiementsDette);
  $$ChargesTableTableManager get charges =>
      $$ChargesTableTableManager(_db, _db.charges);
  $$TauxChangeTableTableManager get tauxChange =>
      $$TauxChangeTableTableManager(_db, _db.tauxChange);
  $$CloturesCaisseTableTableManager get cloturesCaisse =>
      $$CloturesCaisseTableTableManager(_db, _db.cloturesCaisse);
  $$JournalAuditTableTableManager get journalAudit =>
      $$JournalAuditTableTableManager(_db, _db.journalAudit);
  $$ParametresTableTableManager get parametres =>
      $$ParametresTableTableManager(_db, _db.parametres);
  $$ReglagesAppareilTableTableManager get reglagesAppareil =>
      $$ReglagesAppareilTableTableManager(_db, _db.reglagesAppareil);
}
