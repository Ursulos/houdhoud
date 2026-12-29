// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'database.dart';

// ignore_for_file: type=lint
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
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nomMeta = const VerificationMeta('nom');
  @override
  late final GeneratedColumn<String> nom = GeneratedColumn<String>(
    'nom',
    aliasedName,
    false,
    type: DriftSqlType.string,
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
  static const VerificationMeta _prixVenteMeta = const VerificationMeta(
    'prixVente',
  );
  @override
  late final GeneratedColumn<int> prixVente = GeneratedColumn<int>(
    'prix_vente',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _seuilMeta = const VerificationMeta('seuil');
  @override
  late final GeneratedColumn<int> seuil = GeneratedColumn<int>(
    'seuil',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(5),
  );
  static const VerificationMeta _codeBarresMeta = const VerificationMeta(
    'codeBarres',
  );
  @override
  late final GeneratedColumn<String> codeBarres = GeneratedColumn<String>(
    'code_barres',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _uniteMeta = const VerificationMeta('unite');
  @override
  late final GeneratedColumn<String> unite = GeneratedColumn<String>(
    'unite',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('pièce'),
  );
  static const VerificationMeta _paquetMeta = const VerificationMeta('paquet');
  @override
  late final GeneratedColumn<String> paquet = GeneratedColumn<String>(
    'paquet',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _contenanceMeta = const VerificationMeta(
    'contenance',
  );
  @override
  late final GeneratedColumn<int> contenance = GeneratedColumn<int>(
    'contenance',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  static const VerificationMeta _prixGrosMeta = const VerificationMeta(
    'prixGros',
  );
  @override
  late final GeneratedColumn<int> prixGros = GeneratedColumn<int>(
    'prix_gros',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _majMeta = const VerificationMeta('maj');
  @override
  late final GeneratedColumn<int> maj = GeneratedColumn<int>(
    'maj',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    nom,
    prixAchat,
    prixVente,
    seuil,
    codeBarres,
    unite,
    paquet,
    contenance,
    prixGros,
    maj,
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
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('nom')) {
      context.handle(
        _nomMeta,
        nom.isAcceptableOrUnknown(data['nom']!, _nomMeta),
      );
    } else if (isInserting) {
      context.missing(_nomMeta);
    }
    if (data.containsKey('prix_achat')) {
      context.handle(
        _prixAchatMeta,
        prixAchat.isAcceptableOrUnknown(data['prix_achat']!, _prixAchatMeta),
      );
    } else if (isInserting) {
      context.missing(_prixAchatMeta);
    }
    if (data.containsKey('prix_vente')) {
      context.handle(
        _prixVenteMeta,
        prixVente.isAcceptableOrUnknown(data['prix_vente']!, _prixVenteMeta),
      );
    } else if (isInserting) {
      context.missing(_prixVenteMeta);
    }
    if (data.containsKey('seuil')) {
      context.handle(
        _seuilMeta,
        seuil.isAcceptableOrUnknown(data['seuil']!, _seuilMeta),
      );
    }
    if (data.containsKey('code_barres')) {
      context.handle(
        _codeBarresMeta,
        codeBarres.isAcceptableOrUnknown(data['code_barres']!, _codeBarresMeta),
      );
    }
    if (data.containsKey('unite')) {
      context.handle(
        _uniteMeta,
        unite.isAcceptableOrUnknown(data['unite']!, _uniteMeta),
      );
    }
    if (data.containsKey('paquet')) {
      context.handle(
        _paquetMeta,
        paquet.isAcceptableOrUnknown(data['paquet']!, _paquetMeta),
      );
    }
    if (data.containsKey('contenance')) {
      context.handle(
        _contenanceMeta,
        contenance.isAcceptableOrUnknown(data['contenance']!, _contenanceMeta),
      );
    }
    if (data.containsKey('prix_gros')) {
      context.handle(
        _prixGrosMeta,
        prixGros.isAcceptableOrUnknown(data['prix_gros']!, _prixGrosMeta),
      );
    }
    if (data.containsKey('maj')) {
      context.handle(
        _majMeta,
        maj.isAcceptableOrUnknown(data['maj']!, _majMeta),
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
      nom: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}nom'],
      )!,
      prixAchat: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}prix_achat'],
      )!,
      prixVente: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}prix_vente'],
      )!,
      seuil: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}seuil'],
      )!,
      codeBarres: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}code_barres'],
      )!,
      unite: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}unite'],
      )!,
      paquet: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}paquet'],
      )!,
      contenance: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}contenance'],
      )!,
      prixGros: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}prix_gros'],
      )!,
      maj: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}maj'],
      )!,
    );
  }

  @override
  $ProduitsTable createAlias(String alias) {
    return $ProduitsTable(attachedDatabase, alias);
  }
}

class Produit extends DataClass implements Insertable<Produit> {
  final String id;
  final String nom;
  final int prixAchat;
  final int prixVente;
  final int seuil;
  final String codeBarres;
  final String unite;
  final String paquet;
  final int contenance;
  final int prixGros;
  final int maj;
  const Produit({
    required this.id,
    required this.nom,
    required this.prixAchat,
    required this.prixVente,
    required this.seuil,
    required this.codeBarres,
    required this.unite,
    required this.paquet,
    required this.contenance,
    required this.prixGros,
    required this.maj,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['nom'] = Variable<String>(nom);
    map['prix_achat'] = Variable<int>(prixAchat);
    map['prix_vente'] = Variable<int>(prixVente);
    map['seuil'] = Variable<int>(seuil);
    map['code_barres'] = Variable<String>(codeBarres);
    map['unite'] = Variable<String>(unite);
    map['paquet'] = Variable<String>(paquet);
    map['contenance'] = Variable<int>(contenance);
    map['prix_gros'] = Variable<int>(prixGros);
    map['maj'] = Variable<int>(maj);
    return map;
  }

  ProduitsCompanion toCompanion(bool nullToAbsent) {
    return ProduitsCompanion(
      id: Value(id),
      nom: Value(nom),
      prixAchat: Value(prixAchat),
      prixVente: Value(prixVente),
      seuil: Value(seuil),
      codeBarres: Value(codeBarres),
      unite: Value(unite),
      paquet: Value(paquet),
      contenance: Value(contenance),
      prixGros: Value(prixGros),
      maj: Value(maj),
    );
  }

  factory Produit.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Produit(
      id: serializer.fromJson<String>(json['id']),
      nom: serializer.fromJson<String>(json['nom']),
      prixAchat: serializer.fromJson<int>(json['prixAchat']),
      prixVente: serializer.fromJson<int>(json['prixVente']),
      seuil: serializer.fromJson<int>(json['seuil']),
      codeBarres: serializer.fromJson<String>(json['codeBarres']),
      unite: serializer.fromJson<String>(json['unite']),
      paquet: serializer.fromJson<String>(json['paquet']),
      contenance: serializer.fromJson<int>(json['contenance']),
      prixGros: serializer.fromJson<int>(json['prixGros']),
      maj: serializer.fromJson<int>(json['maj']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'nom': serializer.toJson<String>(nom),
      'prixAchat': serializer.toJson<int>(prixAchat),
      'prixVente': serializer.toJson<int>(prixVente),
      'seuil': serializer.toJson<int>(seuil),
      'codeBarres': serializer.toJson<String>(codeBarres),
      'unite': serializer.toJson<String>(unite),
      'paquet': serializer.toJson<String>(paquet),
      'contenance': serializer.toJson<int>(contenance),
      'prixGros': serializer.toJson<int>(prixGros),
      'maj': serializer.toJson<int>(maj),
    };
  }

  Produit copyWith({
    String? id,
    String? nom,
    int? prixAchat,
    int? prixVente,
    int? seuil,
    String? codeBarres,
    String? unite,
    String? paquet,
    int? contenance,
    int? prixGros,
    int? maj,
  }) => Produit(
    id: id ?? this.id,
    nom: nom ?? this.nom,
    prixAchat: prixAchat ?? this.prixAchat,
    prixVente: prixVente ?? this.prixVente,
    seuil: seuil ?? this.seuil,
    codeBarres: codeBarres ?? this.codeBarres,
    unite: unite ?? this.unite,
    paquet: paquet ?? this.paquet,
    contenance: contenance ?? this.contenance,
    prixGros: prixGros ?? this.prixGros,
    maj: maj ?? this.maj,
  );
  Produit copyWithCompanion(ProduitsCompanion data) {
    return Produit(
      id: data.id.present ? data.id.value : this.id,
      nom: data.nom.present ? data.nom.value : this.nom,
      prixAchat: data.prixAchat.present ? data.prixAchat.value : this.prixAchat,
      prixVente: data.prixVente.present ? data.prixVente.value : this.prixVente,
      seuil: data.seuil.present ? data.seuil.value : this.seuil,
      codeBarres: data.codeBarres.present
          ? data.codeBarres.value
          : this.codeBarres,
      unite: data.unite.present ? data.unite.value : this.unite,
      paquet: data.paquet.present ? data.paquet.value : this.paquet,
      contenance: data.contenance.present
          ? data.contenance.value
          : this.contenance,
      prixGros: data.prixGros.present ? data.prixGros.value : this.prixGros,
      maj: data.maj.present ? data.maj.value : this.maj,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Produit(')
          ..write('id: $id, ')
          ..write('nom: $nom, ')
          ..write('prixAchat: $prixAchat, ')
          ..write('prixVente: $prixVente, ')
          ..write('seuil: $seuil, ')
          ..write('codeBarres: $codeBarres, ')
          ..write('unite: $unite, ')
          ..write('paquet: $paquet, ')
          ..write('contenance: $contenance, ')
          ..write('prixGros: $prixGros, ')
          ..write('maj: $maj')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    nom,
    prixAchat,
    prixVente,
    seuil,
    codeBarres,
    unite,
    paquet,
    contenance,
    prixGros,
    maj,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Produit &&
          other.id == this.id &&
          other.nom == this.nom &&
          other.prixAchat == this.prixAchat &&
          other.prixVente == this.prixVente &&
          other.seuil == this.seuil &&
          other.codeBarres == this.codeBarres &&
          other.unite == this.unite &&
          other.paquet == this.paquet &&
          other.contenance == this.contenance &&
          other.prixGros == this.prixGros &&
          other.maj == this.maj);
}

class ProduitsCompanion extends UpdateCompanion<Produit> {
  final Value<String> id;
  final Value<String> nom;
  final Value<int> prixAchat;
  final Value<int> prixVente;
  final Value<int> seuil;
  final Value<String> codeBarres;
  final Value<String> unite;
  final Value<String> paquet;
  final Value<int> contenance;
  final Value<int> prixGros;
  final Value<int> maj;
  final Value<int> rowid;
  const ProduitsCompanion({
    this.id = const Value.absent(),
    this.nom = const Value.absent(),
    this.prixAchat = const Value.absent(),
    this.prixVente = const Value.absent(),
    this.seuil = const Value.absent(),
    this.codeBarres = const Value.absent(),
    this.unite = const Value.absent(),
    this.paquet = const Value.absent(),
    this.contenance = const Value.absent(),
    this.prixGros = const Value.absent(),
    this.maj = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ProduitsCompanion.insert({
    required String id,
    required String nom,
    required int prixAchat,
    required int prixVente,
    this.seuil = const Value.absent(),
    this.codeBarres = const Value.absent(),
    this.unite = const Value.absent(),
    this.paquet = const Value.absent(),
    this.contenance = const Value.absent(),
    this.prixGros = const Value.absent(),
    this.maj = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       nom = Value(nom),
       prixAchat = Value(prixAchat),
       prixVente = Value(prixVente);
  static Insertable<Produit> custom({
    Expression<String>? id,
    Expression<String>? nom,
    Expression<int>? prixAchat,
    Expression<int>? prixVente,
    Expression<int>? seuil,
    Expression<String>? codeBarres,
    Expression<String>? unite,
    Expression<String>? paquet,
    Expression<int>? contenance,
    Expression<int>? prixGros,
    Expression<int>? maj,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (nom != null) 'nom': nom,
      if (prixAchat != null) 'prix_achat': prixAchat,
      if (prixVente != null) 'prix_vente': prixVente,
      if (seuil != null) 'seuil': seuil,
      if (codeBarres != null) 'code_barres': codeBarres,
      if (unite != null) 'unite': unite,
      if (paquet != null) 'paquet': paquet,
      if (contenance != null) 'contenance': contenance,
      if (prixGros != null) 'prix_gros': prixGros,
      if (maj != null) 'maj': maj,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ProduitsCompanion copyWith({
    Value<String>? id,
    Value<String>? nom,
    Value<int>? prixAchat,
    Value<int>? prixVente,
    Value<int>? seuil,
    Value<String>? codeBarres,
    Value<String>? unite,
    Value<String>? paquet,
    Value<int>? contenance,
    Value<int>? prixGros,
    Value<int>? maj,
    Value<int>? rowid,
  }) {
    return ProduitsCompanion(
      id: id ?? this.id,
      nom: nom ?? this.nom,
      prixAchat: prixAchat ?? this.prixAchat,
      prixVente: prixVente ?? this.prixVente,
      seuil: seuil ?? this.seuil,
      codeBarres: codeBarres ?? this.codeBarres,
      unite: unite ?? this.unite,
      paquet: paquet ?? this.paquet,
      contenance: contenance ?? this.contenance,
      prixGros: prixGros ?? this.prixGros,
      maj: maj ?? this.maj,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (nom.present) {
      map['nom'] = Variable<String>(nom.value);
    }
    if (prixAchat.present) {
      map['prix_achat'] = Variable<int>(prixAchat.value);
    }
    if (prixVente.present) {
      map['prix_vente'] = Variable<int>(prixVente.value);
    }
    if (seuil.present) {
      map['seuil'] = Variable<int>(seuil.value);
    }
    if (codeBarres.present) {
      map['code_barres'] = Variable<String>(codeBarres.value);
    }
    if (unite.present) {
      map['unite'] = Variable<String>(unite.value);
    }
    if (paquet.present) {
      map['paquet'] = Variable<String>(paquet.value);
    }
    if (contenance.present) {
      map['contenance'] = Variable<int>(contenance.value);
    }
    if (prixGros.present) {
      map['prix_gros'] = Variable<int>(prixGros.value);
    }
    if (maj.present) {
      map['maj'] = Variable<int>(maj.value);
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
          ..write('nom: $nom, ')
          ..write('prixAchat: $prixAchat, ')
          ..write('prixVente: $prixVente, ')
          ..write('seuil: $seuil, ')
          ..write('codeBarres: $codeBarres, ')
          ..write('unite: $unite, ')
          ..write('paquet: $paquet, ')
          ..write('contenance: $contenance, ')
          ..write('prixGros: $prixGros, ')
          ..write('maj: $maj, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $MouvementsTable extends Mouvements
    with TableInfo<$MouvementsTable, Mouvement> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $MouvementsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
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
  static const VerificationMeta _quantiteMeta = const VerificationMeta(
    'quantite',
  );
  @override
  late final GeneratedColumn<int> quantite = GeneratedColumn<int>(
    'quantite',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _motifMeta = const VerificationMeta('motif');
  @override
  late final GeneratedColumn<String> motif = GeneratedColumn<String>(
    'motif',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _dateMeta = const VerificationMeta('date');
  @override
  late final GeneratedColumn<DateTime> date = GeneratedColumn<DateTime>(
    'date',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [id, produitId, quantite, motif, date];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'mouvements';
  @override
  VerificationContext validateIntegrity(
    Insertable<Mouvement> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('produit_id')) {
      context.handle(
        _produitIdMeta,
        produitId.isAcceptableOrUnknown(data['produit_id']!, _produitIdMeta),
      );
    } else if (isInserting) {
      context.missing(_produitIdMeta);
    }
    if (data.containsKey('quantite')) {
      context.handle(
        _quantiteMeta,
        quantite.isAcceptableOrUnknown(data['quantite']!, _quantiteMeta),
      );
    } else if (isInserting) {
      context.missing(_quantiteMeta);
    }
    if (data.containsKey('motif')) {
      context.handle(
        _motifMeta,
        motif.isAcceptableOrUnknown(data['motif']!, _motifMeta),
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
  Mouvement map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Mouvement(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      produitId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}produit_id'],
      )!,
      quantite: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}quantite'],
      )!,
      motif: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}motif'],
      )!,
      date: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}date'],
      )!,
    );
  }

  @override
  $MouvementsTable createAlias(String alias) {
    return $MouvementsTable(attachedDatabase, alias);
  }
}

class Mouvement extends DataClass implements Insertable<Mouvement> {
  final String id;
  final String produitId;
  final int quantite;
  final String motif;
  final DateTime date;
  const Mouvement({
    required this.id,
    required this.produitId,
    required this.quantite,
    required this.motif,
    required this.date,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['produit_id'] = Variable<String>(produitId);
    map['quantite'] = Variable<int>(quantite);
    map['motif'] = Variable<String>(motif);
    map['date'] = Variable<DateTime>(date);
    return map;
  }

  MouvementsCompanion toCompanion(bool nullToAbsent) {
    return MouvementsCompanion(
      id: Value(id),
      produitId: Value(produitId),
      quantite: Value(quantite),
      motif: Value(motif),
      date: Value(date),
    );
  }

  factory Mouvement.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Mouvement(
      id: serializer.fromJson<String>(json['id']),
      produitId: serializer.fromJson<String>(json['produitId']),
      quantite: serializer.fromJson<int>(json['quantite']),
      motif: serializer.fromJson<String>(json['motif']),
      date: serializer.fromJson<DateTime>(json['date']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'produitId': serializer.toJson<String>(produitId),
      'quantite': serializer.toJson<int>(quantite),
      'motif': serializer.toJson<String>(motif),
      'date': serializer.toJson<DateTime>(date),
    };
  }

  Mouvement copyWith({
    String? id,
    String? produitId,
    int? quantite,
    String? motif,
    DateTime? date,
  }) => Mouvement(
    id: id ?? this.id,
    produitId: produitId ?? this.produitId,
    quantite: quantite ?? this.quantite,
    motif: motif ?? this.motif,
    date: date ?? this.date,
  );
  Mouvement copyWithCompanion(MouvementsCompanion data) {
    return Mouvement(
      id: data.id.present ? data.id.value : this.id,
      produitId: data.produitId.present ? data.produitId.value : this.produitId,
      quantite: data.quantite.present ? data.quantite.value : this.quantite,
      motif: data.motif.present ? data.motif.value : this.motif,
      date: data.date.present ? data.date.value : this.date,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Mouvement(')
          ..write('id: $id, ')
          ..write('produitId: $produitId, ')
          ..write('quantite: $quantite, ')
          ..write('motif: $motif, ')
          ..write('date: $date')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, produitId, quantite, motif, date);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Mouvement &&
          other.id == this.id &&
          other.produitId == this.produitId &&
          other.quantite == this.quantite &&
          other.motif == this.motif &&
          other.date == this.date);
}

class MouvementsCompanion extends UpdateCompanion<Mouvement> {
  final Value<String> id;
  final Value<String> produitId;
  final Value<int> quantite;
  final Value<String> motif;
  final Value<DateTime> date;
  final Value<int> rowid;
  const MouvementsCompanion({
    this.id = const Value.absent(),
    this.produitId = const Value.absent(),
    this.quantite = const Value.absent(),
    this.motif = const Value.absent(),
    this.date = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  MouvementsCompanion.insert({
    required String id,
    required String produitId,
    required int quantite,
    this.motif = const Value.absent(),
    this.date = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       produitId = Value(produitId),
       quantite = Value(quantite);
  static Insertable<Mouvement> custom({
    Expression<String>? id,
    Expression<String>? produitId,
    Expression<int>? quantite,
    Expression<String>? motif,
    Expression<DateTime>? date,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (produitId != null) 'produit_id': produitId,
      if (quantite != null) 'quantite': quantite,
      if (motif != null) 'motif': motif,
      if (date != null) 'date': date,
      if (rowid != null) 'rowid': rowid,
    });
  }

  MouvementsCompanion copyWith({
    Value<String>? id,
    Value<String>? produitId,
    Value<int>? quantite,
    Value<String>? motif,
    Value<DateTime>? date,
    Value<int>? rowid,
  }) {
    return MouvementsCompanion(
      id: id ?? this.id,
      produitId: produitId ?? this.produitId,
      quantite: quantite ?? this.quantite,
      motif: motif ?? this.motif,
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
    if (produitId.present) {
      map['produit_id'] = Variable<String>(produitId.value);
    }
    if (quantite.present) {
      map['quantite'] = Variable<int>(quantite.value);
    }
    if (motif.present) {
      map['motif'] = Variable<String>(motif.value);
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
    return (StringBuffer('MouvementsCompanion(')
          ..write('id: $id, ')
          ..write('produitId: $produitId, ')
          ..write('quantite: $quantite, ')
          ..write('motif: $motif, ')
          ..write('date: $date, ')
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
    requiredDuringInsert: true,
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
  static const VerificationMeta _paiementMeta = const VerificationMeta(
    'paiement',
  );
  @override
  late final GeneratedColumn<String> paiement = GeneratedColumn<String>(
    'paiement',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _vendeurMeta = const VerificationMeta(
    'vendeur',
  );
  @override
  late final GeneratedColumn<String> vendeur = GeneratedColumn<String>(
    'vendeur',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _dateMeta = const VerificationMeta('date');
  @override
  late final GeneratedColumn<DateTime> date = GeneratedColumn<DateTime>(
    'date',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [id, total, paiement, vendeur, date];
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
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('total')) {
      context.handle(
        _totalMeta,
        total.isAcceptableOrUnknown(data['total']!, _totalMeta),
      );
    } else if (isInserting) {
      context.missing(_totalMeta);
    }
    if (data.containsKey('paiement')) {
      context.handle(
        _paiementMeta,
        paiement.isAcceptableOrUnknown(data['paiement']!, _paiementMeta),
      );
    } else if (isInserting) {
      context.missing(_paiementMeta);
    }
    if (data.containsKey('vendeur')) {
      context.handle(
        _vendeurMeta,
        vendeur.isAcceptableOrUnknown(data['vendeur']!, _vendeurMeta),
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
  Vente map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Vente(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      total: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}total'],
      )!,
      paiement: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}paiement'],
      )!,
      vendeur: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}vendeur'],
      )!,
      date: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}date'],
      )!,
    );
  }

  @override
  $VentesTable createAlias(String alias) {
    return $VentesTable(attachedDatabase, alias);
  }
}

class Vente extends DataClass implements Insertable<Vente> {
  final String id;
  final int total;
  final String paiement;
  final String vendeur;
  final DateTime date;
  const Vente({
    required this.id,
    required this.total,
    required this.paiement,
    required this.vendeur,
    required this.date,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['total'] = Variable<int>(total);
    map['paiement'] = Variable<String>(paiement);
    map['vendeur'] = Variable<String>(vendeur);
    map['date'] = Variable<DateTime>(date);
    return map;
  }

  VentesCompanion toCompanion(bool nullToAbsent) {
    return VentesCompanion(
      id: Value(id),
      total: Value(total),
      paiement: Value(paiement),
      vendeur: Value(vendeur),
      date: Value(date),
    );
  }

  factory Vente.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Vente(
      id: serializer.fromJson<String>(json['id']),
      total: serializer.fromJson<int>(json['total']),
      paiement: serializer.fromJson<String>(json['paiement']),
      vendeur: serializer.fromJson<String>(json['vendeur']),
      date: serializer.fromJson<DateTime>(json['date']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'total': serializer.toJson<int>(total),
      'paiement': serializer.toJson<String>(paiement),
      'vendeur': serializer.toJson<String>(vendeur),
      'date': serializer.toJson<DateTime>(date),
    };
  }

  Vente copyWith({
    String? id,
    int? total,
    String? paiement,
    String? vendeur,
    DateTime? date,
  }) => Vente(
    id: id ?? this.id,
    total: total ?? this.total,
    paiement: paiement ?? this.paiement,
    vendeur: vendeur ?? this.vendeur,
    date: date ?? this.date,
  );
  Vente copyWithCompanion(VentesCompanion data) {
    return Vente(
      id: data.id.present ? data.id.value : this.id,
      total: data.total.present ? data.total.value : this.total,
      paiement: data.paiement.present ? data.paiement.value : this.paiement,
      vendeur: data.vendeur.present ? data.vendeur.value : this.vendeur,
      date: data.date.present ? data.date.value : this.date,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Vente(')
          ..write('id: $id, ')
          ..write('total: $total, ')
          ..write('paiement: $paiement, ')
          ..write('vendeur: $vendeur, ')
          ..write('date: $date')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, total, paiement, vendeur, date);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Vente &&
          other.id == this.id &&
          other.total == this.total &&
          other.paiement == this.paiement &&
          other.vendeur == this.vendeur &&
          other.date == this.date);
}

class VentesCompanion extends UpdateCompanion<Vente> {
  final Value<String> id;
  final Value<int> total;
  final Value<String> paiement;
  final Value<String> vendeur;
  final Value<DateTime> date;
  final Value<int> rowid;
  const VentesCompanion({
    this.id = const Value.absent(),
    this.total = const Value.absent(),
    this.paiement = const Value.absent(),
    this.vendeur = const Value.absent(),
    this.date = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  VentesCompanion.insert({
    required String id,
    required int total,
    required String paiement,
    this.vendeur = const Value.absent(),
    this.date = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       total = Value(total),
       paiement = Value(paiement);
  static Insertable<Vente> custom({
    Expression<String>? id,
    Expression<int>? total,
    Expression<String>? paiement,
    Expression<String>? vendeur,
    Expression<DateTime>? date,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (total != null) 'total': total,
      if (paiement != null) 'paiement': paiement,
      if (vendeur != null) 'vendeur': vendeur,
      if (date != null) 'date': date,
      if (rowid != null) 'rowid': rowid,
    });
  }

  VentesCompanion copyWith({
    Value<String>? id,
    Value<int>? total,
    Value<String>? paiement,
    Value<String>? vendeur,
    Value<DateTime>? date,
    Value<int>? rowid,
  }) {
    return VentesCompanion(
      id: id ?? this.id,
      total: total ?? this.total,
      paiement: paiement ?? this.paiement,
      vendeur: vendeur ?? this.vendeur,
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
    if (total.present) {
      map['total'] = Variable<int>(total.value);
    }
    if (paiement.present) {
      map['paiement'] = Variable<String>(paiement.value);
    }
    if (vendeur.present) {
      map['vendeur'] = Variable<String>(vendeur.value);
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
    return (StringBuffer('VentesCompanion(')
          ..write('id: $id, ')
          ..write('total: $total, ')
          ..write('paiement: $paiement, ')
          ..write('vendeur: $vendeur, ')
          ..write('date: $date, ')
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
    requiredDuringInsert: true,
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
  static const VerificationMeta _quantiteMeta = const VerificationMeta(
    'quantite',
  );
  @override
  late final GeneratedColumn<int> quantite = GeneratedColumn<int>(
    'quantite',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _prixVenteMeta = const VerificationMeta(
    'prixVente',
  );
  @override
  late final GeneratedColumn<int> prixVente = GeneratedColumn<int>(
    'prix_vente',
    aliasedName,
    false,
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
  static const VerificationMeta _remiseMeta = const VerificationMeta('remise');
  @override
  late final GeneratedColumn<int> remise = GeneratedColumn<int>(
    'remise',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    venteId,
    produitId,
    quantite,
    prixVente,
    prixAchat,
    remise,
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
    } else if (isInserting) {
      context.missing(_idMeta);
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
    if (data.containsKey('quantite')) {
      context.handle(
        _quantiteMeta,
        quantite.isAcceptableOrUnknown(data['quantite']!, _quantiteMeta),
      );
    } else if (isInserting) {
      context.missing(_quantiteMeta);
    }
    if (data.containsKey('prix_vente')) {
      context.handle(
        _prixVenteMeta,
        prixVente.isAcceptableOrUnknown(data['prix_vente']!, _prixVenteMeta),
      );
    } else if (isInserting) {
      context.missing(_prixVenteMeta);
    }
    if (data.containsKey('prix_achat')) {
      context.handle(
        _prixAchatMeta,
        prixAchat.isAcceptableOrUnknown(data['prix_achat']!, _prixAchatMeta),
      );
    } else if (isInserting) {
      context.missing(_prixAchatMeta);
    }
    if (data.containsKey('remise')) {
      context.handle(
        _remiseMeta,
        remise.isAcceptableOrUnknown(data['remise']!, _remiseMeta),
      );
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
      venteId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}vente_id'],
      )!,
      produitId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}produit_id'],
      )!,
      quantite: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}quantite'],
      )!,
      prixVente: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}prix_vente'],
      )!,
      prixAchat: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}prix_achat'],
      )!,
      remise: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}remise'],
      )!,
    );
  }

  @override
  $LignesVenteTable createAlias(String alias) {
    return $LignesVenteTable(attachedDatabase, alias);
  }
}

class LigneVente extends DataClass implements Insertable<LigneVente> {
  final String id;
  final String venteId;
  final String produitId;
  final int quantite;
  final int prixVente;
  final int prixAchat;
  final int remise;
  const LigneVente({
    required this.id,
    required this.venteId,
    required this.produitId,
    required this.quantite,
    required this.prixVente,
    required this.prixAchat,
    required this.remise,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['vente_id'] = Variable<String>(venteId);
    map['produit_id'] = Variable<String>(produitId);
    map['quantite'] = Variable<int>(quantite);
    map['prix_vente'] = Variable<int>(prixVente);
    map['prix_achat'] = Variable<int>(prixAchat);
    map['remise'] = Variable<int>(remise);
    return map;
  }

  LignesVenteCompanion toCompanion(bool nullToAbsent) {
    return LignesVenteCompanion(
      id: Value(id),
      venteId: Value(venteId),
      produitId: Value(produitId),
      quantite: Value(quantite),
      prixVente: Value(prixVente),
      prixAchat: Value(prixAchat),
      remise: Value(remise),
    );
  }

  factory LigneVente.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LigneVente(
      id: serializer.fromJson<String>(json['id']),
      venteId: serializer.fromJson<String>(json['venteId']),
      produitId: serializer.fromJson<String>(json['produitId']),
      quantite: serializer.fromJson<int>(json['quantite']),
      prixVente: serializer.fromJson<int>(json['prixVente']),
      prixAchat: serializer.fromJson<int>(json['prixAchat']),
      remise: serializer.fromJson<int>(json['remise']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'venteId': serializer.toJson<String>(venteId),
      'produitId': serializer.toJson<String>(produitId),
      'quantite': serializer.toJson<int>(quantite),
      'prixVente': serializer.toJson<int>(prixVente),
      'prixAchat': serializer.toJson<int>(prixAchat),
      'remise': serializer.toJson<int>(remise),
    };
  }

  LigneVente copyWith({
    String? id,
    String? venteId,
    String? produitId,
    int? quantite,
    int? prixVente,
    int? prixAchat,
    int? remise,
  }) => LigneVente(
    id: id ?? this.id,
    venteId: venteId ?? this.venteId,
    produitId: produitId ?? this.produitId,
    quantite: quantite ?? this.quantite,
    prixVente: prixVente ?? this.prixVente,
    prixAchat: prixAchat ?? this.prixAchat,
    remise: remise ?? this.remise,
  );
  LigneVente copyWithCompanion(LignesVenteCompanion data) {
    return LigneVente(
      id: data.id.present ? data.id.value : this.id,
      venteId: data.venteId.present ? data.venteId.value : this.venteId,
      produitId: data.produitId.present ? data.produitId.value : this.produitId,
      quantite: data.quantite.present ? data.quantite.value : this.quantite,
      prixVente: data.prixVente.present ? data.prixVente.value : this.prixVente,
      prixAchat: data.prixAchat.present ? data.prixAchat.value : this.prixAchat,
      remise: data.remise.present ? data.remise.value : this.remise,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LigneVente(')
          ..write('id: $id, ')
          ..write('venteId: $venteId, ')
          ..write('produitId: $produitId, ')
          ..write('quantite: $quantite, ')
          ..write('prixVente: $prixVente, ')
          ..write('prixAchat: $prixAchat, ')
          ..write('remise: $remise')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    venteId,
    produitId,
    quantite,
    prixVente,
    prixAchat,
    remise,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LigneVente &&
          other.id == this.id &&
          other.venteId == this.venteId &&
          other.produitId == this.produitId &&
          other.quantite == this.quantite &&
          other.prixVente == this.prixVente &&
          other.prixAchat == this.prixAchat &&
          other.remise == this.remise);
}

class LignesVenteCompanion extends UpdateCompanion<LigneVente> {
  final Value<String> id;
  final Value<String> venteId;
  final Value<String> produitId;
  final Value<int> quantite;
  final Value<int> prixVente;
  final Value<int> prixAchat;
  final Value<int> remise;
  final Value<int> rowid;
  const LignesVenteCompanion({
    this.id = const Value.absent(),
    this.venteId = const Value.absent(),
    this.produitId = const Value.absent(),
    this.quantite = const Value.absent(),
    this.prixVente = const Value.absent(),
    this.prixAchat = const Value.absent(),
    this.remise = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  LignesVenteCompanion.insert({
    required String id,
    required String venteId,
    required String produitId,
    required int quantite,
    required int prixVente,
    required int prixAchat,
    this.remise = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       venteId = Value(venteId),
       produitId = Value(produitId),
       quantite = Value(quantite),
       prixVente = Value(prixVente),
       prixAchat = Value(prixAchat);
  static Insertable<LigneVente> custom({
    Expression<String>? id,
    Expression<String>? venteId,
    Expression<String>? produitId,
    Expression<int>? quantite,
    Expression<int>? prixVente,
    Expression<int>? prixAchat,
    Expression<int>? remise,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (venteId != null) 'vente_id': venteId,
      if (produitId != null) 'produit_id': produitId,
      if (quantite != null) 'quantite': quantite,
      if (prixVente != null) 'prix_vente': prixVente,
      if (prixAchat != null) 'prix_achat': prixAchat,
      if (remise != null) 'remise': remise,
      if (rowid != null) 'rowid': rowid,
    });
  }

  LignesVenteCompanion copyWith({
    Value<String>? id,
    Value<String>? venteId,
    Value<String>? produitId,
    Value<int>? quantite,
    Value<int>? prixVente,
    Value<int>? prixAchat,
    Value<int>? remise,
    Value<int>? rowid,
  }) {
    return LignesVenteCompanion(
      id: id ?? this.id,
      venteId: venteId ?? this.venteId,
      produitId: produitId ?? this.produitId,
      quantite: quantite ?? this.quantite,
      prixVente: prixVente ?? this.prixVente,
      prixAchat: prixAchat ?? this.prixAchat,
      remise: remise ?? this.remise,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (venteId.present) {
      map['vente_id'] = Variable<String>(venteId.value);
    }
    if (produitId.present) {
      map['produit_id'] = Variable<String>(produitId.value);
    }
    if (quantite.present) {
      map['quantite'] = Variable<int>(quantite.value);
    }
    if (prixVente.present) {
      map['prix_vente'] = Variable<int>(prixVente.value);
    }
    if (prixAchat.present) {
      map['prix_achat'] = Variable<int>(prixAchat.value);
    }
    if (remise.present) {
      map['remise'] = Variable<int>(remise.value);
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
          ..write('venteId: $venteId, ')
          ..write('produitId: $produitId, ')
          ..write('quantite: $quantite, ')
          ..write('prixVente: $prixVente, ')
          ..write('prixAchat: $prixAchat, ')
          ..write('remise: $remise, ')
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
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nomMeta = const VerificationMeta('nom');
  @override
  late final GeneratedColumn<String> nom = GeneratedColumn<String>(
    'nom',
    aliasedName,
    false,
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
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, nom, telephone];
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
    } else if (isInserting) {
      context.missing(_idMeta);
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
    } else if (isInserting) {
      context.missing(_telephoneMeta);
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
      nom: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}nom'],
      )!,
      telephone: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}telephone'],
      )!,
    );
  }

  @override
  $ClientsTable createAlias(String alias) {
    return $ClientsTable(attachedDatabase, alias);
  }
}

class Client extends DataClass implements Insertable<Client> {
  final String id;
  final String nom;
  final String telephone;
  const Client({required this.id, required this.nom, required this.telephone});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['nom'] = Variable<String>(nom);
    map['telephone'] = Variable<String>(telephone);
    return map;
  }

  ClientsCompanion toCompanion(bool nullToAbsent) {
    return ClientsCompanion(
      id: Value(id),
      nom: Value(nom),
      telephone: Value(telephone),
    );
  }

  factory Client.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Client(
      id: serializer.fromJson<String>(json['id']),
      nom: serializer.fromJson<String>(json['nom']),
      telephone: serializer.fromJson<String>(json['telephone']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'nom': serializer.toJson<String>(nom),
      'telephone': serializer.toJson<String>(telephone),
    };
  }

  Client copyWith({String? id, String? nom, String? telephone}) => Client(
    id: id ?? this.id,
    nom: nom ?? this.nom,
    telephone: telephone ?? this.telephone,
  );
  Client copyWithCompanion(ClientsCompanion data) {
    return Client(
      id: data.id.present ? data.id.value : this.id,
      nom: data.nom.present ? data.nom.value : this.nom,
      telephone: data.telephone.present ? data.telephone.value : this.telephone,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Client(')
          ..write('id: $id, ')
          ..write('nom: $nom, ')
          ..write('telephone: $telephone')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, nom, telephone);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Client &&
          other.id == this.id &&
          other.nom == this.nom &&
          other.telephone == this.telephone);
}

class ClientsCompanion extends UpdateCompanion<Client> {
  final Value<String> id;
  final Value<String> nom;
  final Value<String> telephone;
  final Value<int> rowid;
  const ClientsCompanion({
    this.id = const Value.absent(),
    this.nom = const Value.absent(),
    this.telephone = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ClientsCompanion.insert({
    required String id,
    required String nom,
    required String telephone,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       nom = Value(nom),
       telephone = Value(telephone);
  static Insertable<Client> custom({
    Expression<String>? id,
    Expression<String>? nom,
    Expression<String>? telephone,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (nom != null) 'nom': nom,
      if (telephone != null) 'telephone': telephone,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ClientsCompanion copyWith({
    Value<String>? id,
    Value<String>? nom,
    Value<String>? telephone,
    Value<int>? rowid,
  }) {
    return ClientsCompanion(
      id: id ?? this.id,
      nom: nom ?? this.nom,
      telephone: telephone ?? this.telephone,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (nom.present) {
      map['nom'] = Variable<String>(nom.value);
    }
    if (telephone.present) {
      map['telephone'] = Variable<String>(telephone.value);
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
          ..write('nom: $nom, ')
          ..write('telephone: $telephone, ')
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
    requiredDuringInsert: true,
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
  static const VerificationMeta _dateMeta = const VerificationMeta('date');
  @override
  late final GeneratedColumn<DateTime> date = GeneratedColumn<DateTime>(
    'date',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [id, clientId, montant, date];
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
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('client_id')) {
      context.handle(
        _clientIdMeta,
        clientId.isAcceptableOrUnknown(data['client_id']!, _clientIdMeta),
      );
    } else if (isInserting) {
      context.missing(_clientIdMeta);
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
      clientId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}client_id'],
      )!,
      montant: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}montant'],
      )!,
      date: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}date'],
      )!,
    );
  }

  @override
  $DettesTable createAlias(String alias) {
    return $DettesTable(attachedDatabase, alias);
  }
}

class Dette extends DataClass implements Insertable<Dette> {
  final String id;
  final String clientId;
  final int montant;
  final DateTime date;
  const Dette({
    required this.id,
    required this.clientId,
    required this.montant,
    required this.date,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['client_id'] = Variable<String>(clientId);
    map['montant'] = Variable<int>(montant);
    map['date'] = Variable<DateTime>(date);
    return map;
  }

  DettesCompanion toCompanion(bool nullToAbsent) {
    return DettesCompanion(
      id: Value(id),
      clientId: Value(clientId),
      montant: Value(montant),
      date: Value(date),
    );
  }

  factory Dette.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Dette(
      id: serializer.fromJson<String>(json['id']),
      clientId: serializer.fromJson<String>(json['clientId']),
      montant: serializer.fromJson<int>(json['montant']),
      date: serializer.fromJson<DateTime>(json['date']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'clientId': serializer.toJson<String>(clientId),
      'montant': serializer.toJson<int>(montant),
      'date': serializer.toJson<DateTime>(date),
    };
  }

  Dette copyWith({
    String? id,
    String? clientId,
    int? montant,
    DateTime? date,
  }) => Dette(
    id: id ?? this.id,
    clientId: clientId ?? this.clientId,
    montant: montant ?? this.montant,
    date: date ?? this.date,
  );
  Dette copyWithCompanion(DettesCompanion data) {
    return Dette(
      id: data.id.present ? data.id.value : this.id,
      clientId: data.clientId.present ? data.clientId.value : this.clientId,
      montant: data.montant.present ? data.montant.value : this.montant,
      date: data.date.present ? data.date.value : this.date,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Dette(')
          ..write('id: $id, ')
          ..write('clientId: $clientId, ')
          ..write('montant: $montant, ')
          ..write('date: $date')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, clientId, montant, date);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Dette &&
          other.id == this.id &&
          other.clientId == this.clientId &&
          other.montant == this.montant &&
          other.date == this.date);
}

class DettesCompanion extends UpdateCompanion<Dette> {
  final Value<String> id;
  final Value<String> clientId;
  final Value<int> montant;
  final Value<DateTime> date;
  final Value<int> rowid;
  const DettesCompanion({
    this.id = const Value.absent(),
    this.clientId = const Value.absent(),
    this.montant = const Value.absent(),
    this.date = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  DettesCompanion.insert({
    required String id,
    required String clientId,
    required int montant,
    this.date = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       clientId = Value(clientId),
       montant = Value(montant);
  static Insertable<Dette> custom({
    Expression<String>? id,
    Expression<String>? clientId,
    Expression<int>? montant,
    Expression<DateTime>? date,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (clientId != null) 'client_id': clientId,
      if (montant != null) 'montant': montant,
      if (date != null) 'date': date,
      if (rowid != null) 'rowid': rowid,
    });
  }

  DettesCompanion copyWith({
    Value<String>? id,
    Value<String>? clientId,
    Value<int>? montant,
    Value<DateTime>? date,
    Value<int>? rowid,
  }) {
    return DettesCompanion(
      id: id ?? this.id,
      clientId: clientId ?? this.clientId,
      montant: montant ?? this.montant,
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
    if (clientId.present) {
      map['client_id'] = Variable<String>(clientId.value);
    }
    if (montant.present) {
      map['montant'] = Variable<int>(montant.value);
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
    return (StringBuffer('DettesCompanion(')
          ..write('id: $id, ')
          ..write('clientId: $clientId, ')
          ..write('montant: $montant, ')
          ..write('date: $date, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $DepensesTable extends Depenses with TableInfo<$DepensesTable, Depense> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DepensesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _motifMeta = const VerificationMeta('motif');
  @override
  late final GeneratedColumn<String> motif = GeneratedColumn<String>(
    'motif',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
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
  static const VerificationMeta _dateMeta = const VerificationMeta('date');
  @override
  late final GeneratedColumn<DateTime> date = GeneratedColumn<DateTime>(
    'date',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [id, motif, montant, date];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'depenses';
  @override
  VerificationContext validateIntegrity(
    Insertable<Depense> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('motif')) {
      context.handle(
        _motifMeta,
        motif.isAcceptableOrUnknown(data['motif']!, _motifMeta),
      );
    } else if (isInserting) {
      context.missing(_motifMeta);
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
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Depense map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Depense(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      motif: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}motif'],
      )!,
      montant: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}montant'],
      )!,
      date: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}date'],
      )!,
    );
  }

  @override
  $DepensesTable createAlias(String alias) {
    return $DepensesTable(attachedDatabase, alias);
  }
}

class Depense extends DataClass implements Insertable<Depense> {
  final String id;
  final String motif;
  final int montant;
  final DateTime date;
  const Depense({
    required this.id,
    required this.motif,
    required this.montant,
    required this.date,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['motif'] = Variable<String>(motif);
    map['montant'] = Variable<int>(montant);
    map['date'] = Variable<DateTime>(date);
    return map;
  }

  DepensesCompanion toCompanion(bool nullToAbsent) {
    return DepensesCompanion(
      id: Value(id),
      motif: Value(motif),
      montant: Value(montant),
      date: Value(date),
    );
  }

  factory Depense.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Depense(
      id: serializer.fromJson<String>(json['id']),
      motif: serializer.fromJson<String>(json['motif']),
      montant: serializer.fromJson<int>(json['montant']),
      date: serializer.fromJson<DateTime>(json['date']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'motif': serializer.toJson<String>(motif),
      'montant': serializer.toJson<int>(montant),
      'date': serializer.toJson<DateTime>(date),
    };
  }

  Depense copyWith({String? id, String? motif, int? montant, DateTime? date}) =>
      Depense(
        id: id ?? this.id,
        motif: motif ?? this.motif,
        montant: montant ?? this.montant,
        date: date ?? this.date,
      );
  Depense copyWithCompanion(DepensesCompanion data) {
    return Depense(
      id: data.id.present ? data.id.value : this.id,
      motif: data.motif.present ? data.motif.value : this.motif,
      montant: data.montant.present ? data.montant.value : this.montant,
      date: data.date.present ? data.date.value : this.date,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Depense(')
          ..write('id: $id, ')
          ..write('motif: $motif, ')
          ..write('montant: $montant, ')
          ..write('date: $date')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, motif, montant, date);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Depense &&
          other.id == this.id &&
          other.motif == this.motif &&
          other.montant == this.montant &&
          other.date == this.date);
}

class DepensesCompanion extends UpdateCompanion<Depense> {
  final Value<String> id;
  final Value<String> motif;
  final Value<int> montant;
  final Value<DateTime> date;
  final Value<int> rowid;
  const DepensesCompanion({
    this.id = const Value.absent(),
    this.motif = const Value.absent(),
    this.montant = const Value.absent(),
    this.date = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  DepensesCompanion.insert({
    required String id,
    required String motif,
    required int montant,
    this.date = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       motif = Value(motif),
       montant = Value(montant);
  static Insertable<Depense> custom({
    Expression<String>? id,
    Expression<String>? motif,
    Expression<int>? montant,
    Expression<DateTime>? date,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (motif != null) 'motif': motif,
      if (montant != null) 'montant': montant,
      if (date != null) 'date': date,
      if (rowid != null) 'rowid': rowid,
    });
  }

  DepensesCompanion copyWith({
    Value<String>? id,
    Value<String>? motif,
    Value<int>? montant,
    Value<DateTime>? date,
    Value<int>? rowid,
  }) {
    return DepensesCompanion(
      id: id ?? this.id,
      motif: motif ?? this.motif,
      montant: montant ?? this.montant,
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
    if (motif.present) {
      map['motif'] = Variable<String>(motif.value);
    }
    if (montant.present) {
      map['montant'] = Variable<int>(montant.value);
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
    return (StringBuffer('DepensesCompanion(')
          ..write('id: $id, ')
          ..write('motif: $motif, ')
          ..write('montant: $montant, ')
          ..write('date: $date, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $ProduitsTable produits = $ProduitsTable(this);
  late final $MouvementsTable mouvements = $MouvementsTable(this);
  late final $VentesTable ventes = $VentesTable(this);
  late final $LignesVenteTable lignesVente = $LignesVenteTable(this);
  late final $ClientsTable clients = $ClientsTable(this);
  late final $DettesTable dettes = $DettesTable(this);
  late final $DepensesTable depenses = $DepensesTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    produits,
    mouvements,
    ventes,
    lignesVente,
    clients,
    dettes,
    depenses,
  ];
}

typedef $$ProduitsTableCreateCompanionBuilder = ProduitsCompanion Function({
  required String id,
  required String nom,
  required int prixAchat,
  required int prixVente,
  Value<int> seuil,
  Value<String> codeBarres,
  Value<String> unite,
  Value<String> paquet,
  Value<int> contenance,
  Value<int> prixGros,
  Value<int> maj,
  Value<int> rowid,
});
typedef $$ProduitsTableUpdateCompanionBuilder = ProduitsCompanion Function({
  Value<String> id,
  Value<String> nom,
  Value<int> prixAchat,
  Value<int> prixVente,
  Value<int> seuil,
  Value<String> codeBarres,
  Value<String> unite,
  Value<String> paquet,
  Value<int> contenance,
  Value<int> prixGros,
  Value<int> maj,
  Value<int> rowid,
});

final class $$ProduitsTableReferences
    extends BaseReferences<_$AppDatabase, $ProduitsTable, Produit> {
  $$ProduitsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$MouvementsTable, List<Mouvement>>
  _mouvementsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.mouvements,
    aliasName: 'produits__id__mouvements__produit_id',
  );

  $$MouvementsTableProcessedTableManager get mouvementsRefs {
    final manager = $$MouvementsTableTableManager(
      $_db,
      $_db.mouvements,
    ).filter((f) => f.produitId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_mouvementsRefsTable($_db));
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

  ColumnFilters<String> get nom => $composableBuilder(
    column: $table.nom,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get prixAchat => $composableBuilder(
    column: $table.prixAchat,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get prixVente => $composableBuilder(
    column: $table.prixVente,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get seuil => $composableBuilder(
    column: $table.seuil,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get codeBarres => $composableBuilder(
    column: $table.codeBarres,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get unite => $composableBuilder(
    column: $table.unite,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get paquet => $composableBuilder(
    column: $table.paquet,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get contenance => $composableBuilder(
    column: $table.contenance,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get prixGros => $composableBuilder(
    column: $table.prixGros,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get maj => $composableBuilder(
    column: $table.maj,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> mouvementsRefs(
    Expression<bool> Function($$MouvementsTableFilterComposer f) f,
  ) {
    final $$MouvementsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.mouvements,
      getReferencedColumn: (t) => t.produitId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MouvementsTableFilterComposer(
            $db: $db,
            $table: $db.mouvements,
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

  ColumnOrderings<String> get nom => $composableBuilder(
    column: $table.nom,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get prixAchat => $composableBuilder(
    column: $table.prixAchat,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get prixVente => $composableBuilder(
    column: $table.prixVente,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get seuil => $composableBuilder(
    column: $table.seuil,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get codeBarres => $composableBuilder(
    column: $table.codeBarres,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get unite => $composableBuilder(
    column: $table.unite,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get paquet => $composableBuilder(
    column: $table.paquet,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get contenance => $composableBuilder(
    column: $table.contenance,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get prixGros => $composableBuilder(
    column: $table.prixGros,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get maj => $composableBuilder(
    column: $table.maj,
    builder: (column) => ColumnOrderings(column),
  );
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

  GeneratedColumn<String> get nom =>
      $composableBuilder(column: $table.nom, builder: (column) => column);

  GeneratedColumn<int> get prixAchat =>
      $composableBuilder(column: $table.prixAchat, builder: (column) => column);

  GeneratedColumn<int> get prixVente =>
      $composableBuilder(column: $table.prixVente, builder: (column) => column);

  GeneratedColumn<int> get seuil =>
      $composableBuilder(column: $table.seuil, builder: (column) => column);

  GeneratedColumn<String> get codeBarres => $composableBuilder(
    column: $table.codeBarres,
    builder: (column) => column,
  );

  GeneratedColumn<String> get unite =>
      $composableBuilder(column: $table.unite, builder: (column) => column);

  GeneratedColumn<String> get paquet =>
      $composableBuilder(column: $table.paquet, builder: (column) => column);

  GeneratedColumn<int> get contenance => $composableBuilder(
    column: $table.contenance,
    builder: (column) => column,
  );

  GeneratedColumn<int> get prixGros =>
      $composableBuilder(column: $table.prixGros, builder: (column) => column);

  GeneratedColumn<int> get maj =>
      $composableBuilder(column: $table.maj, builder: (column) => column);

  Expression<T> mouvementsRefs<T extends Object>(
    Expression<T> Function($$MouvementsTableAnnotationComposer a) f,
  ) {
    final $$MouvementsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.mouvements,
      getReferencedColumn: (t) => t.produitId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MouvementsTableAnnotationComposer(
            $db: $db,
            $table: $db.mouvements,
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
          PrefetchHooks Function({bool mouvementsRefs, bool lignesVenteRefs})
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
                Value<String> nom = const Value.absent(),
                Value<int> prixAchat = const Value.absent(),
                Value<int> prixVente = const Value.absent(),
                Value<int> seuil = const Value.absent(),
                Value<String> codeBarres = const Value.absent(),
                Value<String> unite = const Value.absent(),
                Value<String> paquet = const Value.absent(),
                Value<int> contenance = const Value.absent(),
                Value<int> prixGros = const Value.absent(),
                Value<int> maj = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ProduitsCompanion(
                id: id,
                nom: nom,
                prixAchat: prixAchat,
                prixVente: prixVente,
                seuil: seuil,
                codeBarres: codeBarres,
                unite: unite,
                paquet: paquet,
                contenance: contenance,
                prixGros: prixGros,
                maj: maj,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String nom,
                required int prixAchat,
                required int prixVente,
                Value<int> seuil = const Value.absent(),
                Value<String> codeBarres = const Value.absent(),
                Value<String> unite = const Value.absent(),
                Value<String> paquet = const Value.absent(),
                Value<int> contenance = const Value.absent(),
                Value<int> prixGros = const Value.absent(),
                Value<int> maj = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ProduitsCompanion.insert(
                id: id,
                nom: nom,
                prixAchat: prixAchat,
                prixVente: prixVente,
                seuil: seuil,
                codeBarres: codeBarres,
                unite: unite,
                paquet: paquet,
                contenance: contenance,
                prixGros: prixGros,
                maj: maj,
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
              ({mouvementsRefs = false, lignesVenteRefs = false}) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (mouvementsRefs) db.mouvements,
                    if (lignesVenteRefs) db.lignesVente,
                  ],
                  addJoins: null,
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (mouvementsRefs)
                        await $_getPrefetchedDataByColumns<
                          Produit,
                          $ProduitsTable,
                          Mouvement,
                          $MouvementsTable
                        >(
                          currentTable: table,
                          referencedTable: $$ProduitsTableReferences
                              ._mouvementsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ProduitsTableReferences(
                                db,
                                table,
                                p0,
                              ).mouvementsRefs,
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
      PrefetchHooks Function({bool mouvementsRefs, bool lignesVenteRefs})
    >;
typedef $$MouvementsTableCreateCompanionBuilder = MouvementsCompanion Function({
  required String id,
  required String produitId,
  required int quantite,
  Value<String> motif,
  Value<DateTime> date,
  Value<int> rowid,
});
typedef $$MouvementsTableUpdateCompanionBuilder = MouvementsCompanion Function({
  Value<String> id,
  Value<String> produitId,
  Value<int> quantite,
  Value<String> motif,
  Value<DateTime> date,
  Value<int> rowid,
});

final class $$MouvementsTableReferences
    extends BaseReferences<_$AppDatabase, $MouvementsTable, Mouvement> {
  $$MouvementsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $ProduitsTable _produitIdTable(_$AppDatabase db) =>
      db.produits.createAlias('mouvements__produit_id__produits__id');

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
}

class $$MouvementsTableFilterComposer
    extends Composer<_$AppDatabase, $MouvementsTable> {
  $$MouvementsTableFilterComposer({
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

  ColumnFilters<int> get quantite => $composableBuilder(
    column: $table.quantite,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get motif => $composableBuilder(
    column: $table.motif,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get date => $composableBuilder(
    column: $table.date,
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
}

class $$MouvementsTableOrderingComposer
    extends Composer<_$AppDatabase, $MouvementsTable> {
  $$MouvementsTableOrderingComposer({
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

  ColumnOrderings<int> get quantite => $composableBuilder(
    column: $table.quantite,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get motif => $composableBuilder(
    column: $table.motif,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get date => $composableBuilder(
    column: $table.date,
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

class $$MouvementsTableAnnotationComposer
    extends Composer<_$AppDatabase, $MouvementsTable> {
  $$MouvementsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get quantite =>
      $composableBuilder(column: $table.quantite, builder: (column) => column);

  GeneratedColumn<String> get motif =>
      $composableBuilder(column: $table.motif, builder: (column) => column);

  GeneratedColumn<DateTime> get date =>
      $composableBuilder(column: $table.date, builder: (column) => column);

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
}

class $$MouvementsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $MouvementsTable,
          Mouvement,
          $$MouvementsTableFilterComposer,
          $$MouvementsTableOrderingComposer,
          $$MouvementsTableAnnotationComposer,
          $$MouvementsTableCreateCompanionBuilder,
          $$MouvementsTableUpdateCompanionBuilder,
          (Mouvement, $$MouvementsTableReferences),
          Mouvement,
          PrefetchHooks Function({bool produitId})
        > {
  $$MouvementsTableTableManager(_$AppDatabase db, $MouvementsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$MouvementsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$MouvementsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$MouvementsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> produitId = const Value.absent(),
                Value<int> quantite = const Value.absent(),
                Value<String> motif = const Value.absent(),
                Value<DateTime> date = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => MouvementsCompanion(
                id: id,
                produitId: produitId,
                quantite: quantite,
                motif: motif,
                date: date,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String produitId,
                required int quantite,
                Value<String> motif = const Value.absent(),
                Value<DateTime> date = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => MouvementsCompanion.insert(
                id: id,
                produitId: produitId,
                quantite: quantite,
                motif: motif,
                date: date,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$MouvementsTable, Mouvement>(table),
                  $$MouvementsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({produitId = false}) {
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
                    if (produitId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.produitId,
                        referencedTable: $$MouvementsTableReferences
                            ._produitIdTable(db),
                        referencedColumn: $$MouvementsTableReferences
                            ._produitIdTable(db)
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

typedef $$MouvementsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $MouvementsTable,
      Mouvement,
      $$MouvementsTableFilterComposer,
      $$MouvementsTableOrderingComposer,
      $$MouvementsTableAnnotationComposer,
      $$MouvementsTableCreateCompanionBuilder,
      $$MouvementsTableUpdateCompanionBuilder,
      (Mouvement, $$MouvementsTableReferences),
      Mouvement,
      PrefetchHooks Function({bool produitId})
    >;
typedef $$VentesTableCreateCompanionBuilder = VentesCompanion Function({
  required String id,
  required int total,
  required String paiement,
  Value<String> vendeur,
  Value<DateTime> date,
  Value<int> rowid,
});
typedef $$VentesTableUpdateCompanionBuilder = VentesCompanion Function({
  Value<String> id,
  Value<int> total,
  Value<String> paiement,
  Value<String> vendeur,
  Value<DateTime> date,
  Value<int> rowid,
});

final class $$VentesTableReferences
    extends BaseReferences<_$AppDatabase, $VentesTable, Vente> {
  $$VentesTableReferences(super.$_db, super.$_table, super.$_typedResult);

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

  ColumnFilters<int> get total => $composableBuilder(
    column: $table.total,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get paiement => $composableBuilder(
    column: $table.paiement,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get vendeur => $composableBuilder(
    column: $table.vendeur,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnFilters(column),
  );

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

  ColumnOrderings<int> get total => $composableBuilder(
    column: $table.total,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get paiement => $composableBuilder(
    column: $table.paiement,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get vendeur => $composableBuilder(
    column: $table.vendeur,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnOrderings(column),
  );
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

  GeneratedColumn<int> get total =>
      $composableBuilder(column: $table.total, builder: (column) => column);

  GeneratedColumn<String> get paiement =>
      $composableBuilder(column: $table.paiement, builder: (column) => column);

  GeneratedColumn<String> get vendeur =>
      $composableBuilder(column: $table.vendeur, builder: (column) => column);

  GeneratedColumn<DateTime> get date =>
      $composableBuilder(column: $table.date, builder: (column) => column);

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
          PrefetchHooks Function({bool lignesVenteRefs})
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
                Value<int> total = const Value.absent(),
                Value<String> paiement = const Value.absent(),
                Value<String> vendeur = const Value.absent(),
                Value<DateTime> date = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => VentesCompanion(
                id: id,
                total: total,
                paiement: paiement,
                vendeur: vendeur,
                date: date,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required int total,
                required String paiement,
                Value<String> vendeur = const Value.absent(),
                Value<DateTime> date = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => VentesCompanion.insert(
                id: id,
                total: total,
                paiement: paiement,
                vendeur: vendeur,
                date: date,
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
          prefetchHooksCallback: ({lignesVenteRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [if (lignesVenteRefs) db.lignesVente],
              addJoins: null,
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
                      managerFromTypedResult: (p0) => $$VentesTableReferences(
                        db,
                        table,
                        p0,
                      ).lignesVenteRefs,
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
      PrefetchHooks Function({bool lignesVenteRefs})
    >;
typedef $$LignesVenteTableCreateCompanionBuilder =
    LignesVenteCompanion Function({
      required String id,
      required String venteId,
      required String produitId,
      required int quantite,
      required int prixVente,
      required int prixAchat,
      Value<int> remise,
      Value<int> rowid,
    });
typedef $$LignesVenteTableUpdateCompanionBuilder =
    LignesVenteCompanion Function({
      Value<String> id,
      Value<String> venteId,
      Value<String> produitId,
      Value<int> quantite,
      Value<int> prixVente,
      Value<int> prixAchat,
      Value<int> remise,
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

  ColumnFilters<int> get quantite => $composableBuilder(
    column: $table.quantite,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get prixVente => $composableBuilder(
    column: $table.prixVente,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get prixAchat => $composableBuilder(
    column: $table.prixAchat,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get remise => $composableBuilder(
    column: $table.remise,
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

  ColumnOrderings<int> get quantite => $composableBuilder(
    column: $table.quantite,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get prixVente => $composableBuilder(
    column: $table.prixVente,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get prixAchat => $composableBuilder(
    column: $table.prixAchat,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get remise => $composableBuilder(
    column: $table.remise,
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

  GeneratedColumn<int> get quantite =>
      $composableBuilder(column: $table.quantite, builder: (column) => column);

  GeneratedColumn<int> get prixVente =>
      $composableBuilder(column: $table.prixVente, builder: (column) => column);

  GeneratedColumn<int> get prixAchat =>
      $composableBuilder(column: $table.prixAchat, builder: (column) => column);

  GeneratedColumn<int> get remise =>
      $composableBuilder(column: $table.remise, builder: (column) => column);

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
          PrefetchHooks Function({bool venteId, bool produitId})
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
                Value<String> venteId = const Value.absent(),
                Value<String> produitId = const Value.absent(),
                Value<int> quantite = const Value.absent(),
                Value<int> prixVente = const Value.absent(),
                Value<int> prixAchat = const Value.absent(),
                Value<int> remise = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LignesVenteCompanion(
                id: id,
                venteId: venteId,
                produitId: produitId,
                quantite: quantite,
                prixVente: prixVente,
                prixAchat: prixAchat,
                remise: remise,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String venteId,
                required String produitId,
                required int quantite,
                required int prixVente,
                required int prixAchat,
                Value<int> remise = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LignesVenteCompanion.insert(
                id: id,
                venteId: venteId,
                produitId: produitId,
                quantite: quantite,
                prixVente: prixVente,
                prixAchat: prixAchat,
                remise: remise,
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
          prefetchHooksCallback: ({venteId = false, produitId = false}) {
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
      PrefetchHooks Function({bool venteId, bool produitId})
    >;
typedef $$ClientsTableCreateCompanionBuilder = ClientsCompanion Function({
  required String id,
  required String nom,
  required String telephone,
  Value<int> rowid,
});
typedef $$ClientsTableUpdateCompanionBuilder = ClientsCompanion Function({
  Value<String> id,
  Value<String> nom,
  Value<String> telephone,
  Value<int> rowid,
});

final class $$ClientsTableReferences
    extends BaseReferences<_$AppDatabase, $ClientsTable, Client> {
  $$ClientsTableReferences(super.$_db, super.$_table, super.$_typedResult);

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

  ColumnFilters<String> get nom => $composableBuilder(
    column: $table.nom,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get telephone => $composableBuilder(
    column: $table.telephone,
    builder: (column) => ColumnFilters(column),
  );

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

  ColumnOrderings<String> get nom => $composableBuilder(
    column: $table.nom,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get telephone => $composableBuilder(
    column: $table.telephone,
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

  GeneratedColumn<String> get nom =>
      $composableBuilder(column: $table.nom, builder: (column) => column);

  GeneratedColumn<String> get telephone =>
      $composableBuilder(column: $table.telephone, builder: (column) => column);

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
          PrefetchHooks Function({bool dettesRefs})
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
                Value<String> nom = const Value.absent(),
                Value<String> telephone = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ClientsCompanion(
                id: id,
                nom: nom,
                telephone: telephone,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String nom,
                required String telephone,
                Value<int> rowid = const Value.absent(),
              }) => ClientsCompanion.insert(
                id: id,
                nom: nom,
                telephone: telephone,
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
          prefetchHooksCallback: ({dettesRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [if (dettesRefs) db.dettes],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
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
      PrefetchHooks Function({bool dettesRefs})
    >;
typedef $$DettesTableCreateCompanionBuilder = DettesCompanion Function({
  required String id,
  required String clientId,
  required int montant,
  Value<DateTime> date,
  Value<int> rowid,
});
typedef $$DettesTableUpdateCompanionBuilder = DettesCompanion Function({
  Value<String> id,
  Value<String> clientId,
  Value<int> montant,
  Value<DateTime> date,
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

  ColumnFilters<int> get montant => $composableBuilder(
    column: $table.montant,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnFilters(column),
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

  ColumnOrderings<int> get montant => $composableBuilder(
    column: $table.montant,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get date => $composableBuilder(
    column: $table.date,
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

  GeneratedColumn<int> get montant =>
      $composableBuilder(column: $table.montant, builder: (column) => column);

  GeneratedColumn<DateTime> get date =>
      $composableBuilder(column: $table.date, builder: (column) => column);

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
          PrefetchHooks Function({bool clientId})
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
                Value<String> clientId = const Value.absent(),
                Value<int> montant = const Value.absent(),
                Value<DateTime> date = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => DettesCompanion(
                id: id,
                clientId: clientId,
                montant: montant,
                date: date,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String clientId,
                required int montant,
                Value<DateTime> date = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => DettesCompanion.insert(
                id: id,
                clientId: clientId,
                montant: montant,
                date: date,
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
          prefetchHooksCallback: ({clientId = false}) {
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
                    if (clientId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.clientId,
                        referencedTable: $$DettesTableReferences._clientIdTable(
                          db,
                        ),
                        referencedColumn: $$DettesTableReferences
                            ._clientIdTable(db)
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
      PrefetchHooks Function({bool clientId})
    >;
typedef $$DepensesTableCreateCompanionBuilder = DepensesCompanion Function({
  required String id,
  required String motif,
  required int montant,
  Value<DateTime> date,
  Value<int> rowid,
});
typedef $$DepensesTableUpdateCompanionBuilder = DepensesCompanion Function({
  Value<String> id,
  Value<String> motif,
  Value<int> montant,
  Value<DateTime> date,
  Value<int> rowid,
});

class $$DepensesTableFilterComposer
    extends Composer<_$AppDatabase, $DepensesTable> {
  $$DepensesTableFilterComposer({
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

  ColumnFilters<String> get motif => $composableBuilder(
    column: $table.motif,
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
}

class $$DepensesTableOrderingComposer
    extends Composer<_$AppDatabase, $DepensesTable> {
  $$DepensesTableOrderingComposer({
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

  ColumnOrderings<String> get motif => $composableBuilder(
    column: $table.motif,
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
}

class $$DepensesTableAnnotationComposer
    extends Composer<_$AppDatabase, $DepensesTable> {
  $$DepensesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get motif =>
      $composableBuilder(column: $table.motif, builder: (column) => column);

  GeneratedColumn<int> get montant =>
      $composableBuilder(column: $table.montant, builder: (column) => column);

  GeneratedColumn<DateTime> get date =>
      $composableBuilder(column: $table.date, builder: (column) => column);
}

class $$DepensesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $DepensesTable,
          Depense,
          $$DepensesTableFilterComposer,
          $$DepensesTableOrderingComposer,
          $$DepensesTableAnnotationComposer,
          $$DepensesTableCreateCompanionBuilder,
          $$DepensesTableUpdateCompanionBuilder,
          (Depense, BaseReferences<_$AppDatabase, $DepensesTable, Depense>),
          Depense,
          PrefetchHooks Function()
        > {
  $$DepensesTableTableManager(_$AppDatabase db, $DepensesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$DepensesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$DepensesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$DepensesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> motif = const Value.absent(),
                Value<int> montant = const Value.absent(),
                Value<DateTime> date = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => DepensesCompanion(
                id: id,
                motif: motif,
                montant: montant,
                date: date,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String motif,
                required int montant,
                Value<DateTime> date = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => DepensesCompanion.insert(
                id: id,
                motif: motif,
                montant: montant,
                date: date,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$DepensesTable, Depense>(table),
                  BaseReferences<_$AppDatabase, $DepensesTable, Depense>(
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

typedef $$DepensesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $DepensesTable,
      Depense,
      $$DepensesTableFilterComposer,
      $$DepensesTableOrderingComposer,
      $$DepensesTableAnnotationComposer,
      $$DepensesTableCreateCompanionBuilder,
      $$DepensesTableUpdateCompanionBuilder,
      (Depense, BaseReferences<_$AppDatabase, $DepensesTable, Depense>),
      Depense,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$ProduitsTableTableManager get produits =>
      $$ProduitsTableTableManager(_db, _db.produits);
  $$MouvementsTableTableManager get mouvements =>
      $$MouvementsTableTableManager(_db, _db.mouvements);
  $$VentesTableTableManager get ventes =>
      $$VentesTableTableManager(_db, _db.ventes);
  $$LignesVenteTableTableManager get lignesVente =>
      $$LignesVenteTableTableManager(_db, _db.lignesVente);
  $$ClientsTableTableManager get clients =>
      $$ClientsTableTableManager(_db, _db.clients);
  $$DettesTableTableManager get dettes =>
      $$DettesTableTableManager(_db, _db.dettes);
  $$DepensesTableTableManager get depenses =>
      $$DepensesTableTableManager(_db, _db.depenses);
}
