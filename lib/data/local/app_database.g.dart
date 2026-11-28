// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $ProfileRowsTable extends ProfileRows
    with TableInfo<$ProfileRowsTable, ProfileRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ProfileRowsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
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
  static const VerificationMeta _ageMeta = const VerificationMeta('age');
  @override
  late final GeneratedColumn<int> age = GeneratedColumn<int>(
    'age',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _genderMeta = const VerificationMeta('gender');
  @override
  late final GeneratedColumn<String> gender = GeneratedColumn<String>(
    'gender',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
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
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, name, age, gender, createdAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'profile_rows';
  @override
  VerificationContext validateIntegrity(
    Insertable<ProfileRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('age')) {
      context.handle(
        _ageMeta,
        age.isAcceptableOrUnknown(data['age']!, _ageMeta),
      );
    } else if (isInserting) {
      context.missing(_ageMeta);
    }
    if (data.containsKey('gender')) {
      context.handle(
        _genderMeta,
        gender.isAcceptableOrUnknown(data['gender']!, _genderMeta),
      );
    } else if (isInserting) {
      context.missing(_genderMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ProfileRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ProfileRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      age: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}age'],
      )!,
      gender: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}gender'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $ProfileRowsTable createAlias(String alias) {
    return $ProfileRowsTable(attachedDatabase, alias);
  }
}

class ProfileRow extends DataClass implements Insertable<ProfileRow> {
  final String id;
  final String name;
  final int age;
  final String gender;
  final DateTime createdAt;
  const ProfileRow({
    required this.id,
    required this.name,
    required this.age,
    required this.gender,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['name'] = Variable<String>(name);
    map['age'] = Variable<int>(age);
    map['gender'] = Variable<String>(gender);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  ProfileRowsCompanion toCompanion(bool nullToAbsent) {
    return ProfileRowsCompanion(
      id: Value(id),
      name: Value(name),
      age: Value(age),
      gender: Value(gender),
      createdAt: Value(createdAt),
    );
  }

  factory ProfileRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ProfileRow(
      id: serializer.fromJson<String>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      age: serializer.fromJson<int>(json['age']),
      gender: serializer.fromJson<String>(json['gender']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String>(name),
      'age': serializer.toJson<int>(age),
      'gender': serializer.toJson<String>(gender),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  ProfileRow copyWith({
    String? id,
    String? name,
    int? age,
    String? gender,
    DateTime? createdAt,
  }) => ProfileRow(
    id: id ?? this.id,
    name: name ?? this.name,
    age: age ?? this.age,
    gender: gender ?? this.gender,
    createdAt: createdAt ?? this.createdAt,
  );
  ProfileRow copyWithCompanion(ProfileRowsCompanion data) {
    return ProfileRow(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      age: data.age.present ? data.age.value : this.age,
      gender: data.gender.present ? data.gender.value : this.gender,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ProfileRow(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('age: $age, ')
          ..write('gender: $gender, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, name, age, gender, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ProfileRow &&
          other.id == this.id &&
          other.name == this.name &&
          other.age == this.age &&
          other.gender == this.gender &&
          other.createdAt == this.createdAt);
}

class ProfileRowsCompanion extends UpdateCompanion<ProfileRow> {
  final Value<String> id;
  final Value<String> name;
  final Value<int> age;
  final Value<String> gender;
  final Value<DateTime> createdAt;
  final Value<int> rowid;
  const ProfileRowsCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.age = const Value.absent(),
    this.gender = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ProfileRowsCompanion.insert({
    required String id,
    required String name,
    required int age,
    required String gender,
    required DateTime createdAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       name = Value(name),
       age = Value(age),
       gender = Value(gender),
       createdAt = Value(createdAt);
  static Insertable<ProfileRow> custom({
    Expression<String>? id,
    Expression<String>? name,
    Expression<int>? age,
    Expression<String>? gender,
    Expression<DateTime>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (age != null) 'age': age,
      if (gender != null) 'gender': gender,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ProfileRowsCompanion copyWith({
    Value<String>? id,
    Value<String>? name,
    Value<int>? age,
    Value<String>? gender,
    Value<DateTime>? createdAt,
    Value<int>? rowid,
  }) {
    return ProfileRowsCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      age: age ?? this.age,
      gender: gender ?? this.gender,
      createdAt: createdAt ?? this.createdAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (age.present) {
      map['age'] = Variable<int>(age.value);
    }
    if (gender.present) {
      map['gender'] = Variable<String>(gender.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ProfileRowsCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('age: $age, ')
          ..write('gender: $gender, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $PatientRowsTable extends PatientRows
    with TableInfo<$PatientRowsTable, PatientRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PatientRowsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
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
  static const VerificationMeta _dateOfBirthMeta = const VerificationMeta(
    'dateOfBirth',
  );
  @override
  late final GeneratedColumn<DateTime> dateOfBirth = GeneratedColumn<DateTime>(
    'date_of_birth',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _avatarAssetPathMeta = const VerificationMeta(
    'avatarAssetPath',
  );
  @override
  late final GeneratedColumn<String> avatarAssetPath = GeneratedColumn<String>(
    'avatar_asset_path',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _primaryCaregiverNameMeta =
      const VerificationMeta('primaryCaregiverName');
  @override
  late final GeneratedColumn<String> primaryCaregiverName =
      GeneratedColumn<String>(
        'primary_caregiver_name',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _primaryDoctorNameMeta = const VerificationMeta(
    'primaryDoctorName',
  );
  @override
  late final GeneratedColumn<String> primaryDoctorName =
      GeneratedColumn<String>(
        'primary_doctor_name',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    dateOfBirth,
    avatarAssetPath,
    primaryCaregiverName,
    primaryDoctorName,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'patient_rows';
  @override
  VerificationContext validateIntegrity(
    Insertable<PatientRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('date_of_birth')) {
      context.handle(
        _dateOfBirthMeta,
        dateOfBirth.isAcceptableOrUnknown(
          data['date_of_birth']!,
          _dateOfBirthMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_dateOfBirthMeta);
    }
    if (data.containsKey('avatar_asset_path')) {
      context.handle(
        _avatarAssetPathMeta,
        avatarAssetPath.isAcceptableOrUnknown(
          data['avatar_asset_path']!,
          _avatarAssetPathMeta,
        ),
      );
    }
    if (data.containsKey('primary_caregiver_name')) {
      context.handle(
        _primaryCaregiverNameMeta,
        primaryCaregiverName.isAcceptableOrUnknown(
          data['primary_caregiver_name']!,
          _primaryCaregiverNameMeta,
        ),
      );
    }
    if (data.containsKey('primary_doctor_name')) {
      context.handle(
        _primaryDoctorNameMeta,
        primaryDoctorName.isAcceptableOrUnknown(
          data['primary_doctor_name']!,
          _primaryDoctorNameMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  PatientRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PatientRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      dateOfBirth: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}date_of_birth'],
      )!,
      avatarAssetPath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}avatar_asset_path'],
      ),
      primaryCaregiverName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}primary_caregiver_name'],
      ),
      primaryDoctorName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}primary_doctor_name'],
      ),
    );
  }

  @override
  $PatientRowsTable createAlias(String alias) {
    return $PatientRowsTable(attachedDatabase, alias);
  }
}

class PatientRow extends DataClass implements Insertable<PatientRow> {
  final String id;
  final String name;
  final DateTime dateOfBirth;
  final String? avatarAssetPath;
  final String? primaryCaregiverName;
  final String? primaryDoctorName;
  const PatientRow({
    required this.id,
    required this.name,
    required this.dateOfBirth,
    this.avatarAssetPath,
    this.primaryCaregiverName,
    this.primaryDoctorName,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['name'] = Variable<String>(name);
    map['date_of_birth'] = Variable<DateTime>(dateOfBirth);
    if (!nullToAbsent || avatarAssetPath != null) {
      map['avatar_asset_path'] = Variable<String>(avatarAssetPath);
    }
    if (!nullToAbsent || primaryCaregiverName != null) {
      map['primary_caregiver_name'] = Variable<String>(primaryCaregiverName);
    }
    if (!nullToAbsent || primaryDoctorName != null) {
      map['primary_doctor_name'] = Variable<String>(primaryDoctorName);
    }
    return map;
  }

  PatientRowsCompanion toCompanion(bool nullToAbsent) {
    return PatientRowsCompanion(
      id: Value(id),
      name: Value(name),
      dateOfBirth: Value(dateOfBirth),
      avatarAssetPath: avatarAssetPath == null && nullToAbsent
          ? const Value.absent()
          : Value(avatarAssetPath),
      primaryCaregiverName: primaryCaregiverName == null && nullToAbsent
          ? const Value.absent()
          : Value(primaryCaregiverName),
      primaryDoctorName: primaryDoctorName == null && nullToAbsent
          ? const Value.absent()
          : Value(primaryDoctorName),
    );
  }

  factory PatientRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PatientRow(
      id: serializer.fromJson<String>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      dateOfBirth: serializer.fromJson<DateTime>(json['dateOfBirth']),
      avatarAssetPath: serializer.fromJson<String?>(json['avatarAssetPath']),
      primaryCaregiverName: serializer.fromJson<String?>(
        json['primaryCaregiverName'],
      ),
      primaryDoctorName: serializer.fromJson<String?>(
        json['primaryDoctorName'],
      ),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String>(name),
      'dateOfBirth': serializer.toJson<DateTime>(dateOfBirth),
      'avatarAssetPath': serializer.toJson<String?>(avatarAssetPath),
      'primaryCaregiverName': serializer.toJson<String?>(primaryCaregiverName),
      'primaryDoctorName': serializer.toJson<String?>(primaryDoctorName),
    };
  }

  PatientRow copyWith({
    String? id,
    String? name,
    DateTime? dateOfBirth,
    Value<String?> avatarAssetPath = const Value.absent(),
    Value<String?> primaryCaregiverName = const Value.absent(),
    Value<String?> primaryDoctorName = const Value.absent(),
  }) => PatientRow(
    id: id ?? this.id,
    name: name ?? this.name,
    dateOfBirth: dateOfBirth ?? this.dateOfBirth,
    avatarAssetPath: avatarAssetPath.present
        ? avatarAssetPath.value
        : this.avatarAssetPath,
    primaryCaregiverName: primaryCaregiverName.present
        ? primaryCaregiverName.value
        : this.primaryCaregiverName,
    primaryDoctorName: primaryDoctorName.present
        ? primaryDoctorName.value
        : this.primaryDoctorName,
  );
  PatientRow copyWithCompanion(PatientRowsCompanion data) {
    return PatientRow(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      dateOfBirth: data.dateOfBirth.present
          ? data.dateOfBirth.value
          : this.dateOfBirth,
      avatarAssetPath: data.avatarAssetPath.present
          ? data.avatarAssetPath.value
          : this.avatarAssetPath,
      primaryCaregiverName: data.primaryCaregiverName.present
          ? data.primaryCaregiverName.value
          : this.primaryCaregiverName,
      primaryDoctorName: data.primaryDoctorName.present
          ? data.primaryDoctorName.value
          : this.primaryDoctorName,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PatientRow(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('dateOfBirth: $dateOfBirth, ')
          ..write('avatarAssetPath: $avatarAssetPath, ')
          ..write('primaryCaregiverName: $primaryCaregiverName, ')
          ..write('primaryDoctorName: $primaryDoctorName')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    name,
    dateOfBirth,
    avatarAssetPath,
    primaryCaregiverName,
    primaryDoctorName,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PatientRow &&
          other.id == this.id &&
          other.name == this.name &&
          other.dateOfBirth == this.dateOfBirth &&
          other.avatarAssetPath == this.avatarAssetPath &&
          other.primaryCaregiverName == this.primaryCaregiverName &&
          other.primaryDoctorName == this.primaryDoctorName);
}

class PatientRowsCompanion extends UpdateCompanion<PatientRow> {
  final Value<String> id;
  final Value<String> name;
  final Value<DateTime> dateOfBirth;
  final Value<String?> avatarAssetPath;
  final Value<String?> primaryCaregiverName;
  final Value<String?> primaryDoctorName;
  final Value<int> rowid;
  const PatientRowsCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.dateOfBirth = const Value.absent(),
    this.avatarAssetPath = const Value.absent(),
    this.primaryCaregiverName = const Value.absent(),
    this.primaryDoctorName = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PatientRowsCompanion.insert({
    required String id,
    required String name,
    required DateTime dateOfBirth,
    this.avatarAssetPath = const Value.absent(),
    this.primaryCaregiverName = const Value.absent(),
    this.primaryDoctorName = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       name = Value(name),
       dateOfBirth = Value(dateOfBirth);
  static Insertable<PatientRow> custom({
    Expression<String>? id,
    Expression<String>? name,
    Expression<DateTime>? dateOfBirth,
    Expression<String>? avatarAssetPath,
    Expression<String>? primaryCaregiverName,
    Expression<String>? primaryDoctorName,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (dateOfBirth != null) 'date_of_birth': dateOfBirth,
      if (avatarAssetPath != null) 'avatar_asset_path': avatarAssetPath,
      if (primaryCaregiverName != null)
        'primary_caregiver_name': primaryCaregiverName,
      if (primaryDoctorName != null) 'primary_doctor_name': primaryDoctorName,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PatientRowsCompanion copyWith({
    Value<String>? id,
    Value<String>? name,
    Value<DateTime>? dateOfBirth,
    Value<String?>? avatarAssetPath,
    Value<String?>? primaryCaregiverName,
    Value<String?>? primaryDoctorName,
    Value<int>? rowid,
  }) {
    return PatientRowsCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      dateOfBirth: dateOfBirth ?? this.dateOfBirth,
      avatarAssetPath: avatarAssetPath ?? this.avatarAssetPath,
      primaryCaregiverName: primaryCaregiverName ?? this.primaryCaregiverName,
      primaryDoctorName: primaryDoctorName ?? this.primaryDoctorName,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (dateOfBirth.present) {
      map['date_of_birth'] = Variable<DateTime>(dateOfBirth.value);
    }
    if (avatarAssetPath.present) {
      map['avatar_asset_path'] = Variable<String>(avatarAssetPath.value);
    }
    if (primaryCaregiverName.present) {
      map['primary_caregiver_name'] = Variable<String>(
        primaryCaregiverName.value,
      );
    }
    if (primaryDoctorName.present) {
      map['primary_doctor_name'] = Variable<String>(primaryDoctorName.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PatientRowsCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('dateOfBirth: $dateOfBirth, ')
          ..write('avatarAssetPath: $avatarAssetPath, ')
          ..write('primaryCaregiverName: $primaryCaregiverName, ')
          ..write('primaryDoctorName: $primaryDoctorName, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $PatientAssignmentsTable extends PatientAssignments
    with TableInfo<$PatientAssignmentsTable, PatientAssignment> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PatientAssignmentsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _patientIdMeta = const VerificationMeta(
    'patientId',
  );
  @override
  late final GeneratedColumn<String> patientId = GeneratedColumn<String>(
    'patient_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _userIdMeta = const VerificationMeta('userId');
  @override
  late final GeneratedColumn<String> userId = GeneratedColumn<String>(
    'user_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _roleMeta = const VerificationMeta('role');
  @override
  late final GeneratedColumn<String> role = GeneratedColumn<String>(
    'role',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [patientId, userId, role];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'patient_assignments';
  @override
  VerificationContext validateIntegrity(
    Insertable<PatientAssignment> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('patient_id')) {
      context.handle(
        _patientIdMeta,
        patientId.isAcceptableOrUnknown(data['patient_id']!, _patientIdMeta),
      );
    } else if (isInserting) {
      context.missing(_patientIdMeta);
    }
    if (data.containsKey('user_id')) {
      context.handle(
        _userIdMeta,
        userId.isAcceptableOrUnknown(data['user_id']!, _userIdMeta),
      );
    } else if (isInserting) {
      context.missing(_userIdMeta);
    }
    if (data.containsKey('role')) {
      context.handle(
        _roleMeta,
        role.isAcceptableOrUnknown(data['role']!, _roleMeta),
      );
    } else if (isInserting) {
      context.missing(_roleMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {patientId, userId};
  @override
  PatientAssignment map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PatientAssignment(
      patientId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}patient_id'],
      )!,
      userId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}user_id'],
      )!,
      role: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}role'],
      )!,
    );
  }

  @override
  $PatientAssignmentsTable createAlias(String alias) {
    return $PatientAssignmentsTable(attachedDatabase, alias);
  }
}

class PatientAssignment extends DataClass
    implements Insertable<PatientAssignment> {
  final String patientId;
  final String userId;
  final String role;
  const PatientAssignment({
    required this.patientId,
    required this.userId,
    required this.role,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['patient_id'] = Variable<String>(patientId);
    map['user_id'] = Variable<String>(userId);
    map['role'] = Variable<String>(role);
    return map;
  }

  PatientAssignmentsCompanion toCompanion(bool nullToAbsent) {
    return PatientAssignmentsCompanion(
      patientId: Value(patientId),
      userId: Value(userId),
      role: Value(role),
    );
  }

  factory PatientAssignment.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PatientAssignment(
      patientId: serializer.fromJson<String>(json['patientId']),
      userId: serializer.fromJson<String>(json['userId']),
      role: serializer.fromJson<String>(json['role']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'patientId': serializer.toJson<String>(patientId),
      'userId': serializer.toJson<String>(userId),
      'role': serializer.toJson<String>(role),
    };
  }

  PatientAssignment copyWith({
    String? patientId,
    String? userId,
    String? role,
  }) => PatientAssignment(
    patientId: patientId ?? this.patientId,
    userId: userId ?? this.userId,
    role: role ?? this.role,
  );
  PatientAssignment copyWithCompanion(PatientAssignmentsCompanion data) {
    return PatientAssignment(
      patientId: data.patientId.present ? data.patientId.value : this.patientId,
      userId: data.userId.present ? data.userId.value : this.userId,
      role: data.role.present ? data.role.value : this.role,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PatientAssignment(')
          ..write('patientId: $patientId, ')
          ..write('userId: $userId, ')
          ..write('role: $role')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(patientId, userId, role);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PatientAssignment &&
          other.patientId == this.patientId &&
          other.userId == this.userId &&
          other.role == this.role);
}

class PatientAssignmentsCompanion extends UpdateCompanion<PatientAssignment> {
  final Value<String> patientId;
  final Value<String> userId;
  final Value<String> role;
  final Value<int> rowid;
  const PatientAssignmentsCompanion({
    this.patientId = const Value.absent(),
    this.userId = const Value.absent(),
    this.role = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PatientAssignmentsCompanion.insert({
    required String patientId,
    required String userId,
    required String role,
    this.rowid = const Value.absent(),
  }) : patientId = Value(patientId),
       userId = Value(userId),
       role = Value(role);
  static Insertable<PatientAssignment> custom({
    Expression<String>? patientId,
    Expression<String>? userId,
    Expression<String>? role,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (patientId != null) 'patient_id': patientId,
      if (userId != null) 'user_id': userId,
      if (role != null) 'role': role,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PatientAssignmentsCompanion copyWith({
    Value<String>? patientId,
    Value<String>? userId,
    Value<String>? role,
    Value<int>? rowid,
  }) {
    return PatientAssignmentsCompanion(
      patientId: patientId ?? this.patientId,
      userId: userId ?? this.userId,
      role: role ?? this.role,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (patientId.present) {
      map['patient_id'] = Variable<String>(patientId.value);
    }
    if (userId.present) {
      map['user_id'] = Variable<String>(userId.value);
    }
    if (role.present) {
      map['role'] = Variable<String>(role.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PatientAssignmentsCompanion(')
          ..write('patientId: $patientId, ')
          ..write('userId: $userId, ')
          ..write('role: $role, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $FamilyMemberRowsTable extends FamilyMemberRows
    with TableInfo<$FamilyMemberRowsTable, FamilyMemberRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $FamilyMemberRowsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _patientIdMeta = const VerificationMeta(
    'patientId',
  );
  @override
  late final GeneratedColumn<String> patientId = GeneratedColumn<String>(
    'patient_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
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
  static const VerificationMeta _relationshipMeta = const VerificationMeta(
    'relationship',
  );
  @override
  late final GeneratedColumn<String> relationship = GeneratedColumn<String>(
    'relationship',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _photoAssetPathMeta = const VerificationMeta(
    'photoAssetPath',
  );
  @override
  late final GeneratedColumn<String> photoAssetPath = GeneratedColumn<String>(
    'photo_asset_path',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _photoStoragePathMeta = const VerificationMeta(
    'photoStoragePath',
  );
  @override
  late final GeneratedColumn<String> photoStoragePath = GeneratedColumn<String>(
    'photo_storage_path',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _isActiveMeta = const VerificationMeta(
    'isActive',
  );
  @override
  late final GeneratedColumn<bool> isActive = GeneratedColumn<bool>(
    'is_active',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_active" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _consentJsonMeta = const VerificationMeta(
    'consentJson',
  );
  @override
  late final GeneratedColumn<String> consentJson = GeneratedColumn<String>(
    'consent_json',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    patientId,
    name,
    relationship,
    photoAssetPath,
    photoStoragePath,
    isActive,
    consentJson,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'family_member_rows';
  @override
  VerificationContext validateIntegrity(
    Insertable<FamilyMemberRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('patient_id')) {
      context.handle(
        _patientIdMeta,
        patientId.isAcceptableOrUnknown(data['patient_id']!, _patientIdMeta),
      );
    } else if (isInserting) {
      context.missing(_patientIdMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('relationship')) {
      context.handle(
        _relationshipMeta,
        relationship.isAcceptableOrUnknown(
          data['relationship']!,
          _relationshipMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_relationshipMeta);
    }
    if (data.containsKey('photo_asset_path')) {
      context.handle(
        _photoAssetPathMeta,
        photoAssetPath.isAcceptableOrUnknown(
          data['photo_asset_path']!,
          _photoAssetPathMeta,
        ),
      );
    }
    if (data.containsKey('photo_storage_path')) {
      context.handle(
        _photoStoragePathMeta,
        photoStoragePath.isAcceptableOrUnknown(
          data['photo_storage_path']!,
          _photoStoragePathMeta,
        ),
      );
    }
    if (data.containsKey('is_active')) {
      context.handle(
        _isActiveMeta,
        isActive.isAcceptableOrUnknown(data['is_active']!, _isActiveMeta),
      );
    }
    if (data.containsKey('consent_json')) {
      context.handle(
        _consentJsonMeta,
        consentJson.isAcceptableOrUnknown(
          data['consent_json']!,
          _consentJsonMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  FamilyMemberRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return FamilyMemberRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      patientId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}patient_id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      relationship: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}relationship'],
      )!,
      photoAssetPath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}photo_asset_path'],
      ),
      photoStoragePath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}photo_storage_path'],
      ),
      isActive: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_active'],
      )!,
      consentJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}consent_json'],
      ),
    );
  }

  @override
  $FamilyMemberRowsTable createAlias(String alias) {
    return $FamilyMemberRowsTable(attachedDatabase, alias);
  }
}

class FamilyMemberRow extends DataClass implements Insertable<FamilyMemberRow> {
  final String id;
  final String patientId;
  final String name;
  final String relationship;
  final String? photoAssetPath;
  final String? photoStoragePath;
  final bool isActive;
  final String? consentJson;
  const FamilyMemberRow({
    required this.id,
    required this.patientId,
    required this.name,
    required this.relationship,
    this.photoAssetPath,
    this.photoStoragePath,
    required this.isActive,
    this.consentJson,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['patient_id'] = Variable<String>(patientId);
    map['name'] = Variable<String>(name);
    map['relationship'] = Variable<String>(relationship);
    if (!nullToAbsent || photoAssetPath != null) {
      map['photo_asset_path'] = Variable<String>(photoAssetPath);
    }
    if (!nullToAbsent || photoStoragePath != null) {
      map['photo_storage_path'] = Variable<String>(photoStoragePath);
    }
    map['is_active'] = Variable<bool>(isActive);
    if (!nullToAbsent || consentJson != null) {
      map['consent_json'] = Variable<String>(consentJson);
    }
    return map;
  }

  FamilyMemberRowsCompanion toCompanion(bool nullToAbsent) {
    return FamilyMemberRowsCompanion(
      id: Value(id),
      patientId: Value(patientId),
      name: Value(name),
      relationship: Value(relationship),
      photoAssetPath: photoAssetPath == null && nullToAbsent
          ? const Value.absent()
          : Value(photoAssetPath),
      photoStoragePath: photoStoragePath == null && nullToAbsent
          ? const Value.absent()
          : Value(photoStoragePath),
      isActive: Value(isActive),
      consentJson: consentJson == null && nullToAbsent
          ? const Value.absent()
          : Value(consentJson),
    );
  }

  factory FamilyMemberRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return FamilyMemberRow(
      id: serializer.fromJson<String>(json['id']),
      patientId: serializer.fromJson<String>(json['patientId']),
      name: serializer.fromJson<String>(json['name']),
      relationship: serializer.fromJson<String>(json['relationship']),
      photoAssetPath: serializer.fromJson<String?>(json['photoAssetPath']),
      photoStoragePath: serializer.fromJson<String?>(json['photoStoragePath']),
      isActive: serializer.fromJson<bool>(json['isActive']),
      consentJson: serializer.fromJson<String?>(json['consentJson']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'patientId': serializer.toJson<String>(patientId),
      'name': serializer.toJson<String>(name),
      'relationship': serializer.toJson<String>(relationship),
      'photoAssetPath': serializer.toJson<String?>(photoAssetPath),
      'photoStoragePath': serializer.toJson<String?>(photoStoragePath),
      'isActive': serializer.toJson<bool>(isActive),
      'consentJson': serializer.toJson<String?>(consentJson),
    };
  }

  FamilyMemberRow copyWith({
    String? id,
    String? patientId,
    String? name,
    String? relationship,
    Value<String?> photoAssetPath = const Value.absent(),
    Value<String?> photoStoragePath = const Value.absent(),
    bool? isActive,
    Value<String?> consentJson = const Value.absent(),
  }) => FamilyMemberRow(
    id: id ?? this.id,
    patientId: patientId ?? this.patientId,
    name: name ?? this.name,
    relationship: relationship ?? this.relationship,
    photoAssetPath: photoAssetPath.present
        ? photoAssetPath.value
        : this.photoAssetPath,
    photoStoragePath: photoStoragePath.present
        ? photoStoragePath.value
        : this.photoStoragePath,
    isActive: isActive ?? this.isActive,
    consentJson: consentJson.present ? consentJson.value : this.consentJson,
  );
  FamilyMemberRow copyWithCompanion(FamilyMemberRowsCompanion data) {
    return FamilyMemberRow(
      id: data.id.present ? data.id.value : this.id,
      patientId: data.patientId.present ? data.patientId.value : this.patientId,
      name: data.name.present ? data.name.value : this.name,
      relationship: data.relationship.present
          ? data.relationship.value
          : this.relationship,
      photoAssetPath: data.photoAssetPath.present
          ? data.photoAssetPath.value
          : this.photoAssetPath,
      photoStoragePath: data.photoStoragePath.present
          ? data.photoStoragePath.value
          : this.photoStoragePath,
      isActive: data.isActive.present ? data.isActive.value : this.isActive,
      consentJson: data.consentJson.present
          ? data.consentJson.value
          : this.consentJson,
    );
  }

  @override
  String toString() {
    return (StringBuffer('FamilyMemberRow(')
          ..write('id: $id, ')
          ..write('patientId: $patientId, ')
          ..write('name: $name, ')
          ..write('relationship: $relationship, ')
          ..write('photoAssetPath: $photoAssetPath, ')
          ..write('photoStoragePath: $photoStoragePath, ')
          ..write('isActive: $isActive, ')
          ..write('consentJson: $consentJson')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    patientId,
    name,
    relationship,
    photoAssetPath,
    photoStoragePath,
    isActive,
    consentJson,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is FamilyMemberRow &&
          other.id == this.id &&
          other.patientId == this.patientId &&
          other.name == this.name &&
          other.relationship == this.relationship &&
          other.photoAssetPath == this.photoAssetPath &&
          other.photoStoragePath == this.photoStoragePath &&
          other.isActive == this.isActive &&
          other.consentJson == this.consentJson);
}

class FamilyMemberRowsCompanion extends UpdateCompanion<FamilyMemberRow> {
  final Value<String> id;
  final Value<String> patientId;
  final Value<String> name;
  final Value<String> relationship;
  final Value<String?> photoAssetPath;
  final Value<String?> photoStoragePath;
  final Value<bool> isActive;
  final Value<String?> consentJson;
  final Value<int> rowid;
  const FamilyMemberRowsCompanion({
    this.id = const Value.absent(),
    this.patientId = const Value.absent(),
    this.name = const Value.absent(),
    this.relationship = const Value.absent(),
    this.photoAssetPath = const Value.absent(),
    this.photoStoragePath = const Value.absent(),
    this.isActive = const Value.absent(),
    this.consentJson = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  FamilyMemberRowsCompanion.insert({
    required String id,
    required String patientId,
    required String name,
    required String relationship,
    this.photoAssetPath = const Value.absent(),
    this.photoStoragePath = const Value.absent(),
    this.isActive = const Value.absent(),
    this.consentJson = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       patientId = Value(patientId),
       name = Value(name),
       relationship = Value(relationship);
  static Insertable<FamilyMemberRow> custom({
    Expression<String>? id,
    Expression<String>? patientId,
    Expression<String>? name,
    Expression<String>? relationship,
    Expression<String>? photoAssetPath,
    Expression<String>? photoStoragePath,
    Expression<bool>? isActive,
    Expression<String>? consentJson,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (patientId != null) 'patient_id': patientId,
      if (name != null) 'name': name,
      if (relationship != null) 'relationship': relationship,
      if (photoAssetPath != null) 'photo_asset_path': photoAssetPath,
      if (photoStoragePath != null) 'photo_storage_path': photoStoragePath,
      if (isActive != null) 'is_active': isActive,
      if (consentJson != null) 'consent_json': consentJson,
      if (rowid != null) 'rowid': rowid,
    });
  }

  FamilyMemberRowsCompanion copyWith({
    Value<String>? id,
    Value<String>? patientId,
    Value<String>? name,
    Value<String>? relationship,
    Value<String?>? photoAssetPath,
    Value<String?>? photoStoragePath,
    Value<bool>? isActive,
    Value<String?>? consentJson,
    Value<int>? rowid,
  }) {
    return FamilyMemberRowsCompanion(
      id: id ?? this.id,
      patientId: patientId ?? this.patientId,
      name: name ?? this.name,
      relationship: relationship ?? this.relationship,
      photoAssetPath: photoAssetPath ?? this.photoAssetPath,
      photoStoragePath: photoStoragePath ?? this.photoStoragePath,
      isActive: isActive ?? this.isActive,
      consentJson: consentJson ?? this.consentJson,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (patientId.present) {
      map['patient_id'] = Variable<String>(patientId.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (relationship.present) {
      map['relationship'] = Variable<String>(relationship.value);
    }
    if (photoAssetPath.present) {
      map['photo_asset_path'] = Variable<String>(photoAssetPath.value);
    }
    if (photoStoragePath.present) {
      map['photo_storage_path'] = Variable<String>(photoStoragePath.value);
    }
    if (isActive.present) {
      map['is_active'] = Variable<bool>(isActive.value);
    }
    if (consentJson.present) {
      map['consent_json'] = Variable<String>(consentJson.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('FamilyMemberRowsCompanion(')
          ..write('id: $id, ')
          ..write('patientId: $patientId, ')
          ..write('name: $name, ')
          ..write('relationship: $relationship, ')
          ..write('photoAssetPath: $photoAssetPath, ')
          ..write('photoStoragePath: $photoStoragePath, ')
          ..write('isActive: $isActive, ')
          ..write('consentJson: $consentJson, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ReminiscenceRowsTable extends ReminiscenceRows
    with TableInfo<$ReminiscenceRowsTable, ReminiscenceRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ReminiscenceRowsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _patientIdMeta = const VerificationMeta(
    'patientId',
  );
  @override
  late final GeneratedColumn<String> patientId = GeneratedColumn<String>(
    'patient_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _imagePathMeta = const VerificationMeta(
    'imagePath',
  );
  @override
  late final GeneratedColumn<String> imagePath = GeneratedColumn<String>(
    'image_path',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _captionMeta = const VerificationMeta(
    'caption',
  );
  @override
  late final GeneratedColumn<String> caption = GeneratedColumn<String>(
    'caption',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, patientId, imagePath, caption];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'reminiscence_rows';
  @override
  VerificationContext validateIntegrity(
    Insertable<ReminiscenceRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('patient_id')) {
      context.handle(
        _patientIdMeta,
        patientId.isAcceptableOrUnknown(data['patient_id']!, _patientIdMeta),
      );
    } else if (isInserting) {
      context.missing(_patientIdMeta);
    }
    if (data.containsKey('image_path')) {
      context.handle(
        _imagePathMeta,
        imagePath.isAcceptableOrUnknown(data['image_path']!, _imagePathMeta),
      );
    } else if (isInserting) {
      context.missing(_imagePathMeta);
    }
    if (data.containsKey('caption')) {
      context.handle(
        _captionMeta,
        caption.isAcceptableOrUnknown(data['caption']!, _captionMeta),
      );
    } else if (isInserting) {
      context.missing(_captionMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ReminiscenceRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ReminiscenceRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      patientId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}patient_id'],
      )!,
      imagePath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}image_path'],
      )!,
      caption: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}caption'],
      )!,
    );
  }

  @override
  $ReminiscenceRowsTable createAlias(String alias) {
    return $ReminiscenceRowsTable(attachedDatabase, alias);
  }
}

class ReminiscenceRow extends DataClass implements Insertable<ReminiscenceRow> {
  final String id;
  final String patientId;
  final String imagePath;
  final String caption;
  const ReminiscenceRow({
    required this.id,
    required this.patientId,
    required this.imagePath,
    required this.caption,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['patient_id'] = Variable<String>(patientId);
    map['image_path'] = Variable<String>(imagePath);
    map['caption'] = Variable<String>(caption);
    return map;
  }

  ReminiscenceRowsCompanion toCompanion(bool nullToAbsent) {
    return ReminiscenceRowsCompanion(
      id: Value(id),
      patientId: Value(patientId),
      imagePath: Value(imagePath),
      caption: Value(caption),
    );
  }

  factory ReminiscenceRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ReminiscenceRow(
      id: serializer.fromJson<String>(json['id']),
      patientId: serializer.fromJson<String>(json['patientId']),
      imagePath: serializer.fromJson<String>(json['imagePath']),
      caption: serializer.fromJson<String>(json['caption']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'patientId': serializer.toJson<String>(patientId),
      'imagePath': serializer.toJson<String>(imagePath),
      'caption': serializer.toJson<String>(caption),
    };
  }

  ReminiscenceRow copyWith({
    String? id,
    String? patientId,
    String? imagePath,
    String? caption,
  }) => ReminiscenceRow(
    id: id ?? this.id,
    patientId: patientId ?? this.patientId,
    imagePath: imagePath ?? this.imagePath,
    caption: caption ?? this.caption,
  );
  ReminiscenceRow copyWithCompanion(ReminiscenceRowsCompanion data) {
    return ReminiscenceRow(
      id: data.id.present ? data.id.value : this.id,
      patientId: data.patientId.present ? data.patientId.value : this.patientId,
      imagePath: data.imagePath.present ? data.imagePath.value : this.imagePath,
      caption: data.caption.present ? data.caption.value : this.caption,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ReminiscenceRow(')
          ..write('id: $id, ')
          ..write('patientId: $patientId, ')
          ..write('imagePath: $imagePath, ')
          ..write('caption: $caption')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, patientId, imagePath, caption);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ReminiscenceRow &&
          other.id == this.id &&
          other.patientId == this.patientId &&
          other.imagePath == this.imagePath &&
          other.caption == this.caption);
}

class ReminiscenceRowsCompanion extends UpdateCompanion<ReminiscenceRow> {
  final Value<String> id;
  final Value<String> patientId;
  final Value<String> imagePath;
  final Value<String> caption;
  final Value<int> rowid;
  const ReminiscenceRowsCompanion({
    this.id = const Value.absent(),
    this.patientId = const Value.absent(),
    this.imagePath = const Value.absent(),
    this.caption = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ReminiscenceRowsCompanion.insert({
    required String id,
    required String patientId,
    required String imagePath,
    required String caption,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       patientId = Value(patientId),
       imagePath = Value(imagePath),
       caption = Value(caption);
  static Insertable<ReminiscenceRow> custom({
    Expression<String>? id,
    Expression<String>? patientId,
    Expression<String>? imagePath,
    Expression<String>? caption,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (patientId != null) 'patient_id': patientId,
      if (imagePath != null) 'image_path': imagePath,
      if (caption != null) 'caption': caption,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ReminiscenceRowsCompanion copyWith({
    Value<String>? id,
    Value<String>? patientId,
    Value<String>? imagePath,
    Value<String>? caption,
    Value<int>? rowid,
  }) {
    return ReminiscenceRowsCompanion(
      id: id ?? this.id,
      patientId: patientId ?? this.patientId,
      imagePath: imagePath ?? this.imagePath,
      caption: caption ?? this.caption,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (patientId.present) {
      map['patient_id'] = Variable<String>(patientId.value);
    }
    if (imagePath.present) {
      map['image_path'] = Variable<String>(imagePath.value);
    }
    if (caption.present) {
      map['caption'] = Variable<String>(caption.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ReminiscenceRowsCompanion(')
          ..write('id: $id, ')
          ..write('patientId: $patientId, ')
          ..write('imagePath: $imagePath, ')
          ..write('caption: $caption, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $GameSessionRowsTable extends GameSessionRows
    with TableInfo<$GameSessionRowsTable, GameSessionRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $GameSessionRowsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _sessionIdMeta = const VerificationMeta(
    'sessionId',
  );
  @override
  late final GeneratedColumn<String> sessionId = GeneratedColumn<String>(
    'session_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _patientIdMeta = const VerificationMeta(
    'patientId',
  );
  @override
  late final GeneratedColumn<String> patientId = GeneratedColumn<String>(
    'patient_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _gameTypeMeta = const VerificationMeta(
    'gameType',
  );
  @override
  late final GeneratedColumn<String> gameType = GeneratedColumn<String>(
    'game_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _startTimeMeta = const VerificationMeta(
    'startTime',
  );
  @override
  late final GeneratedColumn<DateTime> startTime = GeneratedColumn<DateTime>(
    'start_time',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _endTimeMeta = const VerificationMeta(
    'endTime',
  );
  @override
  late final GeneratedColumn<DateTime> endTime = GeneratedColumn<DateTime>(
    'end_time',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _durationSecondsMeta = const VerificationMeta(
    'durationSeconds',
  );
  @override
  late final GeneratedColumn<int> durationSeconds = GeneratedColumn<int>(
    'duration_seconds',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _difficultyMeta = const VerificationMeta(
    'difficulty',
  );
  @override
  late final GeneratedColumn<String> difficulty = GeneratedColumn<String>(
    'difficulty',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _totalQuestionsMeta = const VerificationMeta(
    'totalQuestions',
  );
  @override
  late final GeneratedColumn<int> totalQuestions = GeneratedColumn<int>(
    'total_questions',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _firstAttemptCorrectMeta =
      const VerificationMeta('firstAttemptCorrect');
  @override
  late final GeneratedColumn<int> firstAttemptCorrect = GeneratedColumn<int>(
    'first_attempt_correct',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _incorrectAttemptsMeta = const VerificationMeta(
    'incorrectAttempts',
  );
  @override
  late final GeneratedColumn<int> incorrectAttempts = GeneratedColumn<int>(
    'incorrect_attempts',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _hintsUsedMeta = const VerificationMeta(
    'hintsUsed',
  );
  @override
  late final GeneratedColumn<int> hintsUsed = GeneratedColumn<int>(
    'hints_used',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _completionStatusMeta = const VerificationMeta(
    'completionStatus',
  );
  @override
  late final GeneratedColumn<String> completionStatus = GeneratedColumn<String>(
    'completion_status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _syncStatusMeta = const VerificationMeta(
    'syncStatus',
  );
  @override
  late final GeneratedColumn<String> syncStatus = GeneratedColumn<String>(
    'sync_status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _schemaVersionMeta = const VerificationMeta(
    'schemaVersion',
  );
  @override
  late final GeneratedColumn<int> schemaVersion = GeneratedColumn<int>(
    'schema_version',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  @override
  List<GeneratedColumn> get $columns => [
    sessionId,
    patientId,
    gameType,
    startTime,
    endTime,
    durationSeconds,
    difficulty,
    totalQuestions,
    firstAttemptCorrect,
    incorrectAttempts,
    hintsUsed,
    completionStatus,
    syncStatus,
    schemaVersion,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'game_session_rows';
  @override
  VerificationContext validateIntegrity(
    Insertable<GameSessionRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('session_id')) {
      context.handle(
        _sessionIdMeta,
        sessionId.isAcceptableOrUnknown(data['session_id']!, _sessionIdMeta),
      );
    } else if (isInserting) {
      context.missing(_sessionIdMeta);
    }
    if (data.containsKey('patient_id')) {
      context.handle(
        _patientIdMeta,
        patientId.isAcceptableOrUnknown(data['patient_id']!, _patientIdMeta),
      );
    } else if (isInserting) {
      context.missing(_patientIdMeta);
    }
    if (data.containsKey('game_type')) {
      context.handle(
        _gameTypeMeta,
        gameType.isAcceptableOrUnknown(data['game_type']!, _gameTypeMeta),
      );
    } else if (isInserting) {
      context.missing(_gameTypeMeta);
    }
    if (data.containsKey('start_time')) {
      context.handle(
        _startTimeMeta,
        startTime.isAcceptableOrUnknown(data['start_time']!, _startTimeMeta),
      );
    } else if (isInserting) {
      context.missing(_startTimeMeta);
    }
    if (data.containsKey('end_time')) {
      context.handle(
        _endTimeMeta,
        endTime.isAcceptableOrUnknown(data['end_time']!, _endTimeMeta),
      );
    }
    if (data.containsKey('duration_seconds')) {
      context.handle(
        _durationSecondsMeta,
        durationSeconds.isAcceptableOrUnknown(
          data['duration_seconds']!,
          _durationSecondsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_durationSecondsMeta);
    }
    if (data.containsKey('difficulty')) {
      context.handle(
        _difficultyMeta,
        difficulty.isAcceptableOrUnknown(data['difficulty']!, _difficultyMeta),
      );
    } else if (isInserting) {
      context.missing(_difficultyMeta);
    }
    if (data.containsKey('total_questions')) {
      context.handle(
        _totalQuestionsMeta,
        totalQuestions.isAcceptableOrUnknown(
          data['total_questions']!,
          _totalQuestionsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_totalQuestionsMeta);
    }
    if (data.containsKey('first_attempt_correct')) {
      context.handle(
        _firstAttemptCorrectMeta,
        firstAttemptCorrect.isAcceptableOrUnknown(
          data['first_attempt_correct']!,
          _firstAttemptCorrectMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_firstAttemptCorrectMeta);
    }
    if (data.containsKey('incorrect_attempts')) {
      context.handle(
        _incorrectAttemptsMeta,
        incorrectAttempts.isAcceptableOrUnknown(
          data['incorrect_attempts']!,
          _incorrectAttemptsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_incorrectAttemptsMeta);
    }
    if (data.containsKey('hints_used')) {
      context.handle(
        _hintsUsedMeta,
        hintsUsed.isAcceptableOrUnknown(data['hints_used']!, _hintsUsedMeta),
      );
    } else if (isInserting) {
      context.missing(_hintsUsedMeta);
    }
    if (data.containsKey('completion_status')) {
      context.handle(
        _completionStatusMeta,
        completionStatus.isAcceptableOrUnknown(
          data['completion_status']!,
          _completionStatusMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_completionStatusMeta);
    }
    if (data.containsKey('sync_status')) {
      context.handle(
        _syncStatusMeta,
        syncStatus.isAcceptableOrUnknown(data['sync_status']!, _syncStatusMeta),
      );
    } else if (isInserting) {
      context.missing(_syncStatusMeta);
    }
    if (data.containsKey('schema_version')) {
      context.handle(
        _schemaVersionMeta,
        schemaVersion.isAcceptableOrUnknown(
          data['schema_version']!,
          _schemaVersionMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {sessionId};
  @override
  GameSessionRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return GameSessionRow(
      sessionId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}session_id'],
      )!,
      patientId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}patient_id'],
      )!,
      gameType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}game_type'],
      )!,
      startTime: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}start_time'],
      )!,
      endTime: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}end_time'],
      ),
      durationSeconds: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}duration_seconds'],
      )!,
      difficulty: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}difficulty'],
      )!,
      totalQuestions: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}total_questions'],
      )!,
      firstAttemptCorrect: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}first_attempt_correct'],
      )!,
      incorrectAttempts: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}incorrect_attempts'],
      )!,
      hintsUsed: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}hints_used'],
      )!,
      completionStatus: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}completion_status'],
      )!,
      syncStatus: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sync_status'],
      )!,
      schemaVersion: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}schema_version'],
      )!,
    );
  }

  @override
  $GameSessionRowsTable createAlias(String alias) {
    return $GameSessionRowsTable(attachedDatabase, alias);
  }
}

class GameSessionRow extends DataClass implements Insertable<GameSessionRow> {
  final String sessionId;
  final String patientId;
  final String gameType;
  final DateTime startTime;
  final DateTime? endTime;
  final int durationSeconds;
  final String difficulty;
  final int totalQuestions;
  final int firstAttemptCorrect;
  final int incorrectAttempts;
  final int hintsUsed;
  final String completionStatus;
  final String syncStatus;
  final int schemaVersion;
  const GameSessionRow({
    required this.sessionId,
    required this.patientId,
    required this.gameType,
    required this.startTime,
    this.endTime,
    required this.durationSeconds,
    required this.difficulty,
    required this.totalQuestions,
    required this.firstAttemptCorrect,
    required this.incorrectAttempts,
    required this.hintsUsed,
    required this.completionStatus,
    required this.syncStatus,
    required this.schemaVersion,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['session_id'] = Variable<String>(sessionId);
    map['patient_id'] = Variable<String>(patientId);
    map['game_type'] = Variable<String>(gameType);
    map['start_time'] = Variable<DateTime>(startTime);
    if (!nullToAbsent || endTime != null) {
      map['end_time'] = Variable<DateTime>(endTime);
    }
    map['duration_seconds'] = Variable<int>(durationSeconds);
    map['difficulty'] = Variable<String>(difficulty);
    map['total_questions'] = Variable<int>(totalQuestions);
    map['first_attempt_correct'] = Variable<int>(firstAttemptCorrect);
    map['incorrect_attempts'] = Variable<int>(incorrectAttempts);
    map['hints_used'] = Variable<int>(hintsUsed);
    map['completion_status'] = Variable<String>(completionStatus);
    map['sync_status'] = Variable<String>(syncStatus);
    map['schema_version'] = Variable<int>(schemaVersion);
    return map;
  }

  GameSessionRowsCompanion toCompanion(bool nullToAbsent) {
    return GameSessionRowsCompanion(
      sessionId: Value(sessionId),
      patientId: Value(patientId),
      gameType: Value(gameType),
      startTime: Value(startTime),
      endTime: endTime == null && nullToAbsent
          ? const Value.absent()
          : Value(endTime),
      durationSeconds: Value(durationSeconds),
      difficulty: Value(difficulty),
      totalQuestions: Value(totalQuestions),
      firstAttemptCorrect: Value(firstAttemptCorrect),
      incorrectAttempts: Value(incorrectAttempts),
      hintsUsed: Value(hintsUsed),
      completionStatus: Value(completionStatus),
      syncStatus: Value(syncStatus),
      schemaVersion: Value(schemaVersion),
    );
  }

  factory GameSessionRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return GameSessionRow(
      sessionId: serializer.fromJson<String>(json['sessionId']),
      patientId: serializer.fromJson<String>(json['patientId']),
      gameType: serializer.fromJson<String>(json['gameType']),
      startTime: serializer.fromJson<DateTime>(json['startTime']),
      endTime: serializer.fromJson<DateTime?>(json['endTime']),
      durationSeconds: serializer.fromJson<int>(json['durationSeconds']),
      difficulty: serializer.fromJson<String>(json['difficulty']),
      totalQuestions: serializer.fromJson<int>(json['totalQuestions']),
      firstAttemptCorrect: serializer.fromJson<int>(
        json['firstAttemptCorrect'],
      ),
      incorrectAttempts: serializer.fromJson<int>(json['incorrectAttempts']),
      hintsUsed: serializer.fromJson<int>(json['hintsUsed']),
      completionStatus: serializer.fromJson<String>(json['completionStatus']),
      syncStatus: serializer.fromJson<String>(json['syncStatus']),
      schemaVersion: serializer.fromJson<int>(json['schemaVersion']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'sessionId': serializer.toJson<String>(sessionId),
      'patientId': serializer.toJson<String>(patientId),
      'gameType': serializer.toJson<String>(gameType),
      'startTime': serializer.toJson<DateTime>(startTime),
      'endTime': serializer.toJson<DateTime?>(endTime),
      'durationSeconds': serializer.toJson<int>(durationSeconds),
      'difficulty': serializer.toJson<String>(difficulty),
      'totalQuestions': serializer.toJson<int>(totalQuestions),
      'firstAttemptCorrect': serializer.toJson<int>(firstAttemptCorrect),
      'incorrectAttempts': serializer.toJson<int>(incorrectAttempts),
      'hintsUsed': serializer.toJson<int>(hintsUsed),
      'completionStatus': serializer.toJson<String>(completionStatus),
      'syncStatus': serializer.toJson<String>(syncStatus),
      'schemaVersion': serializer.toJson<int>(schemaVersion),
    };
  }

  GameSessionRow copyWith({
    String? sessionId,
    String? patientId,
    String? gameType,
    DateTime? startTime,
    Value<DateTime?> endTime = const Value.absent(),
    int? durationSeconds,
    String? difficulty,
    int? totalQuestions,
    int? firstAttemptCorrect,
    int? incorrectAttempts,
    int? hintsUsed,
    String? completionStatus,
    String? syncStatus,
    int? schemaVersion,
  }) => GameSessionRow(
    sessionId: sessionId ?? this.sessionId,
    patientId: patientId ?? this.patientId,
    gameType: gameType ?? this.gameType,
    startTime: startTime ?? this.startTime,
    endTime: endTime.present ? endTime.value : this.endTime,
    durationSeconds: durationSeconds ?? this.durationSeconds,
    difficulty: difficulty ?? this.difficulty,
    totalQuestions: totalQuestions ?? this.totalQuestions,
    firstAttemptCorrect: firstAttemptCorrect ?? this.firstAttemptCorrect,
    incorrectAttempts: incorrectAttempts ?? this.incorrectAttempts,
    hintsUsed: hintsUsed ?? this.hintsUsed,
    completionStatus: completionStatus ?? this.completionStatus,
    syncStatus: syncStatus ?? this.syncStatus,
    schemaVersion: schemaVersion ?? this.schemaVersion,
  );
  GameSessionRow copyWithCompanion(GameSessionRowsCompanion data) {
    return GameSessionRow(
      sessionId: data.sessionId.present ? data.sessionId.value : this.sessionId,
      patientId: data.patientId.present ? data.patientId.value : this.patientId,
      gameType: data.gameType.present ? data.gameType.value : this.gameType,
      startTime: data.startTime.present ? data.startTime.value : this.startTime,
      endTime: data.endTime.present ? data.endTime.value : this.endTime,
      durationSeconds: data.durationSeconds.present
          ? data.durationSeconds.value
          : this.durationSeconds,
      difficulty: data.difficulty.present
          ? data.difficulty.value
          : this.difficulty,
      totalQuestions: data.totalQuestions.present
          ? data.totalQuestions.value
          : this.totalQuestions,
      firstAttemptCorrect: data.firstAttemptCorrect.present
          ? data.firstAttemptCorrect.value
          : this.firstAttemptCorrect,
      incorrectAttempts: data.incorrectAttempts.present
          ? data.incorrectAttempts.value
          : this.incorrectAttempts,
      hintsUsed: data.hintsUsed.present ? data.hintsUsed.value : this.hintsUsed,
      completionStatus: data.completionStatus.present
          ? data.completionStatus.value
          : this.completionStatus,
      syncStatus: data.syncStatus.present
          ? data.syncStatus.value
          : this.syncStatus,
      schemaVersion: data.schemaVersion.present
          ? data.schemaVersion.value
          : this.schemaVersion,
    );
  }

  @override
  String toString() {
    return (StringBuffer('GameSessionRow(')
          ..write('sessionId: $sessionId, ')
          ..write('patientId: $patientId, ')
          ..write('gameType: $gameType, ')
          ..write('startTime: $startTime, ')
          ..write('endTime: $endTime, ')
          ..write('durationSeconds: $durationSeconds, ')
          ..write('difficulty: $difficulty, ')
          ..write('totalQuestions: $totalQuestions, ')
          ..write('firstAttemptCorrect: $firstAttemptCorrect, ')
          ..write('incorrectAttempts: $incorrectAttempts, ')
          ..write('hintsUsed: $hintsUsed, ')
          ..write('completionStatus: $completionStatus, ')
          ..write('syncStatus: $syncStatus, ')
          ..write('schemaVersion: $schemaVersion')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    sessionId,
    patientId,
    gameType,
    startTime,
    endTime,
    durationSeconds,
    difficulty,
    totalQuestions,
    firstAttemptCorrect,
    incorrectAttempts,
    hintsUsed,
    completionStatus,
    syncStatus,
    schemaVersion,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is GameSessionRow &&
          other.sessionId == this.sessionId &&
          other.patientId == this.patientId &&
          other.gameType == this.gameType &&
          other.startTime == this.startTime &&
          other.endTime == this.endTime &&
          other.durationSeconds == this.durationSeconds &&
          other.difficulty == this.difficulty &&
          other.totalQuestions == this.totalQuestions &&
          other.firstAttemptCorrect == this.firstAttemptCorrect &&
          other.incorrectAttempts == this.incorrectAttempts &&
          other.hintsUsed == this.hintsUsed &&
          other.completionStatus == this.completionStatus &&
          other.syncStatus == this.syncStatus &&
          other.schemaVersion == this.schemaVersion);
}

class GameSessionRowsCompanion extends UpdateCompanion<GameSessionRow> {
  final Value<String> sessionId;
  final Value<String> patientId;
  final Value<String> gameType;
  final Value<DateTime> startTime;
  final Value<DateTime?> endTime;
  final Value<int> durationSeconds;
  final Value<String> difficulty;
  final Value<int> totalQuestions;
  final Value<int> firstAttemptCorrect;
  final Value<int> incorrectAttempts;
  final Value<int> hintsUsed;
  final Value<String> completionStatus;
  final Value<String> syncStatus;
  final Value<int> schemaVersion;
  final Value<int> rowid;
  const GameSessionRowsCompanion({
    this.sessionId = const Value.absent(),
    this.patientId = const Value.absent(),
    this.gameType = const Value.absent(),
    this.startTime = const Value.absent(),
    this.endTime = const Value.absent(),
    this.durationSeconds = const Value.absent(),
    this.difficulty = const Value.absent(),
    this.totalQuestions = const Value.absent(),
    this.firstAttemptCorrect = const Value.absent(),
    this.incorrectAttempts = const Value.absent(),
    this.hintsUsed = const Value.absent(),
    this.completionStatus = const Value.absent(),
    this.syncStatus = const Value.absent(),
    this.schemaVersion = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  GameSessionRowsCompanion.insert({
    required String sessionId,
    required String patientId,
    required String gameType,
    required DateTime startTime,
    this.endTime = const Value.absent(),
    required int durationSeconds,
    required String difficulty,
    required int totalQuestions,
    required int firstAttemptCorrect,
    required int incorrectAttempts,
    required int hintsUsed,
    required String completionStatus,
    required String syncStatus,
    this.schemaVersion = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : sessionId = Value(sessionId),
       patientId = Value(patientId),
       gameType = Value(gameType),
       startTime = Value(startTime),
       durationSeconds = Value(durationSeconds),
       difficulty = Value(difficulty),
       totalQuestions = Value(totalQuestions),
       firstAttemptCorrect = Value(firstAttemptCorrect),
       incorrectAttempts = Value(incorrectAttempts),
       hintsUsed = Value(hintsUsed),
       completionStatus = Value(completionStatus),
       syncStatus = Value(syncStatus);
  static Insertable<GameSessionRow> custom({
    Expression<String>? sessionId,
    Expression<String>? patientId,
    Expression<String>? gameType,
    Expression<DateTime>? startTime,
    Expression<DateTime>? endTime,
    Expression<int>? durationSeconds,
    Expression<String>? difficulty,
    Expression<int>? totalQuestions,
    Expression<int>? firstAttemptCorrect,
    Expression<int>? incorrectAttempts,
    Expression<int>? hintsUsed,
    Expression<String>? completionStatus,
    Expression<String>? syncStatus,
    Expression<int>? schemaVersion,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (sessionId != null) 'session_id': sessionId,
      if (patientId != null) 'patient_id': patientId,
      if (gameType != null) 'game_type': gameType,
      if (startTime != null) 'start_time': startTime,
      if (endTime != null) 'end_time': endTime,
      if (durationSeconds != null) 'duration_seconds': durationSeconds,
      if (difficulty != null) 'difficulty': difficulty,
      if (totalQuestions != null) 'total_questions': totalQuestions,
      if (firstAttemptCorrect != null)
        'first_attempt_correct': firstAttemptCorrect,
      if (incorrectAttempts != null) 'incorrect_attempts': incorrectAttempts,
      if (hintsUsed != null) 'hints_used': hintsUsed,
      if (completionStatus != null) 'completion_status': completionStatus,
      if (syncStatus != null) 'sync_status': syncStatus,
      if (schemaVersion != null) 'schema_version': schemaVersion,
      if (rowid != null) 'rowid': rowid,
    });
  }

  GameSessionRowsCompanion copyWith({
    Value<String>? sessionId,
    Value<String>? patientId,
    Value<String>? gameType,
    Value<DateTime>? startTime,
    Value<DateTime?>? endTime,
    Value<int>? durationSeconds,
    Value<String>? difficulty,
    Value<int>? totalQuestions,
    Value<int>? firstAttemptCorrect,
    Value<int>? incorrectAttempts,
    Value<int>? hintsUsed,
    Value<String>? completionStatus,
    Value<String>? syncStatus,
    Value<int>? schemaVersion,
    Value<int>? rowid,
  }) {
    return GameSessionRowsCompanion(
      sessionId: sessionId ?? this.sessionId,
      patientId: patientId ?? this.patientId,
      gameType: gameType ?? this.gameType,
      startTime: startTime ?? this.startTime,
      endTime: endTime ?? this.endTime,
      durationSeconds: durationSeconds ?? this.durationSeconds,
      difficulty: difficulty ?? this.difficulty,
      totalQuestions: totalQuestions ?? this.totalQuestions,
      firstAttemptCorrect: firstAttemptCorrect ?? this.firstAttemptCorrect,
      incorrectAttempts: incorrectAttempts ?? this.incorrectAttempts,
      hintsUsed: hintsUsed ?? this.hintsUsed,
      completionStatus: completionStatus ?? this.completionStatus,
      syncStatus: syncStatus ?? this.syncStatus,
      schemaVersion: schemaVersion ?? this.schemaVersion,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (sessionId.present) {
      map['session_id'] = Variable<String>(sessionId.value);
    }
    if (patientId.present) {
      map['patient_id'] = Variable<String>(patientId.value);
    }
    if (gameType.present) {
      map['game_type'] = Variable<String>(gameType.value);
    }
    if (startTime.present) {
      map['start_time'] = Variable<DateTime>(startTime.value);
    }
    if (endTime.present) {
      map['end_time'] = Variable<DateTime>(endTime.value);
    }
    if (durationSeconds.present) {
      map['duration_seconds'] = Variable<int>(durationSeconds.value);
    }
    if (difficulty.present) {
      map['difficulty'] = Variable<String>(difficulty.value);
    }
    if (totalQuestions.present) {
      map['total_questions'] = Variable<int>(totalQuestions.value);
    }
    if (firstAttemptCorrect.present) {
      map['first_attempt_correct'] = Variable<int>(firstAttemptCorrect.value);
    }
    if (incorrectAttempts.present) {
      map['incorrect_attempts'] = Variable<int>(incorrectAttempts.value);
    }
    if (hintsUsed.present) {
      map['hints_used'] = Variable<int>(hintsUsed.value);
    }
    if (completionStatus.present) {
      map['completion_status'] = Variable<String>(completionStatus.value);
    }
    if (syncStatus.present) {
      map['sync_status'] = Variable<String>(syncStatus.value);
    }
    if (schemaVersion.present) {
      map['schema_version'] = Variable<int>(schemaVersion.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('GameSessionRowsCompanion(')
          ..write('sessionId: $sessionId, ')
          ..write('patientId: $patientId, ')
          ..write('gameType: $gameType, ')
          ..write('startTime: $startTime, ')
          ..write('endTime: $endTime, ')
          ..write('durationSeconds: $durationSeconds, ')
          ..write('difficulty: $difficulty, ')
          ..write('totalQuestions: $totalQuestions, ')
          ..write('firstAttemptCorrect: $firstAttemptCorrect, ')
          ..write('incorrectAttempts: $incorrectAttempts, ')
          ..write('hintsUsed: $hintsUsed, ')
          ..write('completionStatus: $completionStatus, ')
          ..write('syncStatus: $syncStatus, ')
          ..write('schemaVersion: $schemaVersion, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CareSettingsRowsTable extends CareSettingsRows
    with TableInfo<$CareSettingsRowsTable, CareSettingsRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CareSettingsRowsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _patientIdMeta = const VerificationMeta(
    'patientId',
  );
  @override
  late final GeneratedColumn<String> patientId = GeneratedColumn<String>(
    'patient_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _settingsJsonMeta = const VerificationMeta(
    'settingsJson',
  );
  @override
  late final GeneratedColumn<String> settingsJson = GeneratedColumn<String>(
    'settings_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [patientId, settingsJson];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'care_settings_rows';
  @override
  VerificationContext validateIntegrity(
    Insertable<CareSettingsRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('patient_id')) {
      context.handle(
        _patientIdMeta,
        patientId.isAcceptableOrUnknown(data['patient_id']!, _patientIdMeta),
      );
    } else if (isInserting) {
      context.missing(_patientIdMeta);
    }
    if (data.containsKey('settings_json')) {
      context.handle(
        _settingsJsonMeta,
        settingsJson.isAcceptableOrUnknown(
          data['settings_json']!,
          _settingsJsonMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_settingsJsonMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {patientId};
  @override
  CareSettingsRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CareSettingsRow(
      patientId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}patient_id'],
      )!,
      settingsJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}settings_json'],
      )!,
    );
  }

  @override
  $CareSettingsRowsTable createAlias(String alias) {
    return $CareSettingsRowsTable(attachedDatabase, alias);
  }
}

class CareSettingsRow extends DataClass implements Insertable<CareSettingsRow> {
  final String patientId;
  final String settingsJson;
  const CareSettingsRow({required this.patientId, required this.settingsJson});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['patient_id'] = Variable<String>(patientId);
    map['settings_json'] = Variable<String>(settingsJson);
    return map;
  }

  CareSettingsRowsCompanion toCompanion(bool nullToAbsent) {
    return CareSettingsRowsCompanion(
      patientId: Value(patientId),
      settingsJson: Value(settingsJson),
    );
  }

  factory CareSettingsRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CareSettingsRow(
      patientId: serializer.fromJson<String>(json['patientId']),
      settingsJson: serializer.fromJson<String>(json['settingsJson']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'patientId': serializer.toJson<String>(patientId),
      'settingsJson': serializer.toJson<String>(settingsJson),
    };
  }

  CareSettingsRow copyWith({String? patientId, String? settingsJson}) =>
      CareSettingsRow(
        patientId: patientId ?? this.patientId,
        settingsJson: settingsJson ?? this.settingsJson,
      );
  CareSettingsRow copyWithCompanion(CareSettingsRowsCompanion data) {
    return CareSettingsRow(
      patientId: data.patientId.present ? data.patientId.value : this.patientId,
      settingsJson: data.settingsJson.present
          ? data.settingsJson.value
          : this.settingsJson,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CareSettingsRow(')
          ..write('patientId: $patientId, ')
          ..write('settingsJson: $settingsJson')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(patientId, settingsJson);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CareSettingsRow &&
          other.patientId == this.patientId &&
          other.settingsJson == this.settingsJson);
}

class CareSettingsRowsCompanion extends UpdateCompanion<CareSettingsRow> {
  final Value<String> patientId;
  final Value<String> settingsJson;
  final Value<int> rowid;
  const CareSettingsRowsCompanion({
    this.patientId = const Value.absent(),
    this.settingsJson = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CareSettingsRowsCompanion.insert({
    required String patientId,
    required String settingsJson,
    this.rowid = const Value.absent(),
  }) : patientId = Value(patientId),
       settingsJson = Value(settingsJson);
  static Insertable<CareSettingsRow> custom({
    Expression<String>? patientId,
    Expression<String>? settingsJson,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (patientId != null) 'patient_id': patientId,
      if (settingsJson != null) 'settings_json': settingsJson,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CareSettingsRowsCompanion copyWith({
    Value<String>? patientId,
    Value<String>? settingsJson,
    Value<int>? rowid,
  }) {
    return CareSettingsRowsCompanion(
      patientId: patientId ?? this.patientId,
      settingsJson: settingsJson ?? this.settingsJson,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (patientId.present) {
      map['patient_id'] = Variable<String>(patientId.value);
    }
    if (settingsJson.present) {
      map['settings_json'] = Variable<String>(settingsJson.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CareSettingsRowsCompanion(')
          ..write('patientId: $patientId, ')
          ..write('settingsJson: $settingsJson, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ObservationRowsTable extends ObservationRows
    with TableInfo<$ObservationRowsTable, ObservationRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ObservationRowsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _patientIdMeta = const VerificationMeta(
    'patientId',
  );
  @override
  late final GeneratedColumn<String> patientId = GeneratedColumn<String>(
    'patient_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _authorUserIdMeta = const VerificationMeta(
    'authorUserId',
  );
  @override
  late final GeneratedColumn<String> authorUserId = GeneratedColumn<String>(
    'author_user_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _authorNameMeta = const VerificationMeta(
    'authorName',
  );
  @override
  late final GeneratedColumn<String> authorName = GeneratedColumn<String>(
    'author_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _authorRoleMeta = const VerificationMeta(
    'authorRole',
  );
  @override
  late final GeneratedColumn<String> authorRole = GeneratedColumn<String>(
    'author_role',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _bodyMeta = const VerificationMeta('body');
  @override
  late final GeneratedColumn<String> body = GeneratedColumn<String>(
    'body',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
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
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    patientId,
    authorUserId,
    authorName,
    authorRole,
    body,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'observation_rows';
  @override
  VerificationContext validateIntegrity(
    Insertable<ObservationRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('patient_id')) {
      context.handle(
        _patientIdMeta,
        patientId.isAcceptableOrUnknown(data['patient_id']!, _patientIdMeta),
      );
    } else if (isInserting) {
      context.missing(_patientIdMeta);
    }
    if (data.containsKey('author_user_id')) {
      context.handle(
        _authorUserIdMeta,
        authorUserId.isAcceptableOrUnknown(
          data['author_user_id']!,
          _authorUserIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_authorUserIdMeta);
    }
    if (data.containsKey('author_name')) {
      context.handle(
        _authorNameMeta,
        authorName.isAcceptableOrUnknown(data['author_name']!, _authorNameMeta),
      );
    } else if (isInserting) {
      context.missing(_authorNameMeta);
    }
    if (data.containsKey('author_role')) {
      context.handle(
        _authorRoleMeta,
        authorRole.isAcceptableOrUnknown(data['author_role']!, _authorRoleMeta),
      );
    } else if (isInserting) {
      context.missing(_authorRoleMeta);
    }
    if (data.containsKey('body')) {
      context.handle(
        _bodyMeta,
        body.isAcceptableOrUnknown(data['body']!, _bodyMeta),
      );
    } else if (isInserting) {
      context.missing(_bodyMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ObservationRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ObservationRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      patientId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}patient_id'],
      )!,
      authorUserId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}author_user_id'],
      )!,
      authorName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}author_name'],
      )!,
      authorRole: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}author_role'],
      )!,
      body: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}body'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $ObservationRowsTable createAlias(String alias) {
    return $ObservationRowsTable(attachedDatabase, alias);
  }
}

class ObservationRow extends DataClass implements Insertable<ObservationRow> {
  final String id;
  final String patientId;
  final String authorUserId;
  final String authorName;
  final String authorRole;
  final String body;
  final DateTime createdAt;
  const ObservationRow({
    required this.id,
    required this.patientId,
    required this.authorUserId,
    required this.authorName,
    required this.authorRole,
    required this.body,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['patient_id'] = Variable<String>(patientId);
    map['author_user_id'] = Variable<String>(authorUserId);
    map['author_name'] = Variable<String>(authorName);
    map['author_role'] = Variable<String>(authorRole);
    map['body'] = Variable<String>(body);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  ObservationRowsCompanion toCompanion(bool nullToAbsent) {
    return ObservationRowsCompanion(
      id: Value(id),
      patientId: Value(patientId),
      authorUserId: Value(authorUserId),
      authorName: Value(authorName),
      authorRole: Value(authorRole),
      body: Value(body),
      createdAt: Value(createdAt),
    );
  }

  factory ObservationRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ObservationRow(
      id: serializer.fromJson<String>(json['id']),
      patientId: serializer.fromJson<String>(json['patientId']),
      authorUserId: serializer.fromJson<String>(json['authorUserId']),
      authorName: serializer.fromJson<String>(json['authorName']),
      authorRole: serializer.fromJson<String>(json['authorRole']),
      body: serializer.fromJson<String>(json['body']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'patientId': serializer.toJson<String>(patientId),
      'authorUserId': serializer.toJson<String>(authorUserId),
      'authorName': serializer.toJson<String>(authorName),
      'authorRole': serializer.toJson<String>(authorRole),
      'body': serializer.toJson<String>(body),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  ObservationRow copyWith({
    String? id,
    String? patientId,
    String? authorUserId,
    String? authorName,
    String? authorRole,
    String? body,
    DateTime? createdAt,
  }) => ObservationRow(
    id: id ?? this.id,
    patientId: patientId ?? this.patientId,
    authorUserId: authorUserId ?? this.authorUserId,
    authorName: authorName ?? this.authorName,
    authorRole: authorRole ?? this.authorRole,
    body: body ?? this.body,
    createdAt: createdAt ?? this.createdAt,
  );
  ObservationRow copyWithCompanion(ObservationRowsCompanion data) {
    return ObservationRow(
      id: data.id.present ? data.id.value : this.id,
      patientId: data.patientId.present ? data.patientId.value : this.patientId,
      authorUserId: data.authorUserId.present
          ? data.authorUserId.value
          : this.authorUserId,
      authorName: data.authorName.present
          ? data.authorName.value
          : this.authorName,
      authorRole: data.authorRole.present
          ? data.authorRole.value
          : this.authorRole,
      body: data.body.present ? data.body.value : this.body,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ObservationRow(')
          ..write('id: $id, ')
          ..write('patientId: $patientId, ')
          ..write('authorUserId: $authorUserId, ')
          ..write('authorName: $authorName, ')
          ..write('authorRole: $authorRole, ')
          ..write('body: $body, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    patientId,
    authorUserId,
    authorName,
    authorRole,
    body,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ObservationRow &&
          other.id == this.id &&
          other.patientId == this.patientId &&
          other.authorUserId == this.authorUserId &&
          other.authorName == this.authorName &&
          other.authorRole == this.authorRole &&
          other.body == this.body &&
          other.createdAt == this.createdAt);
}

class ObservationRowsCompanion extends UpdateCompanion<ObservationRow> {
  final Value<String> id;
  final Value<String> patientId;
  final Value<String> authorUserId;
  final Value<String> authorName;
  final Value<String> authorRole;
  final Value<String> body;
  final Value<DateTime> createdAt;
  final Value<int> rowid;
  const ObservationRowsCompanion({
    this.id = const Value.absent(),
    this.patientId = const Value.absent(),
    this.authorUserId = const Value.absent(),
    this.authorName = const Value.absent(),
    this.authorRole = const Value.absent(),
    this.body = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ObservationRowsCompanion.insert({
    required String id,
    required String patientId,
    required String authorUserId,
    required String authorName,
    required String authorRole,
    required String body,
    required DateTime createdAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       patientId = Value(patientId),
       authorUserId = Value(authorUserId),
       authorName = Value(authorName),
       authorRole = Value(authorRole),
       body = Value(body),
       createdAt = Value(createdAt);
  static Insertable<ObservationRow> custom({
    Expression<String>? id,
    Expression<String>? patientId,
    Expression<String>? authorUserId,
    Expression<String>? authorName,
    Expression<String>? authorRole,
    Expression<String>? body,
    Expression<DateTime>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (patientId != null) 'patient_id': patientId,
      if (authorUserId != null) 'author_user_id': authorUserId,
      if (authorName != null) 'author_name': authorName,
      if (authorRole != null) 'author_role': authorRole,
      if (body != null) 'body': body,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ObservationRowsCompanion copyWith({
    Value<String>? id,
    Value<String>? patientId,
    Value<String>? authorUserId,
    Value<String>? authorName,
    Value<String>? authorRole,
    Value<String>? body,
    Value<DateTime>? createdAt,
    Value<int>? rowid,
  }) {
    return ObservationRowsCompanion(
      id: id ?? this.id,
      patientId: patientId ?? this.patientId,
      authorUserId: authorUserId ?? this.authorUserId,
      authorName: authorName ?? this.authorName,
      authorRole: authorRole ?? this.authorRole,
      body: body ?? this.body,
      createdAt: createdAt ?? this.createdAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (patientId.present) {
      map['patient_id'] = Variable<String>(patientId.value);
    }
    if (authorUserId.present) {
      map['author_user_id'] = Variable<String>(authorUserId.value);
    }
    if (authorName.present) {
      map['author_name'] = Variable<String>(authorName.value);
    }
    if (authorRole.present) {
      map['author_role'] = Variable<String>(authorRole.value);
    }
    if (body.present) {
      map['body'] = Variable<String>(body.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ObservationRowsCompanion(')
          ..write('id: $id, ')
          ..write('patientId: $patientId, ')
          ..write('authorUserId: $authorUserId, ')
          ..write('authorName: $authorName, ')
          ..write('authorRole: $authorRole, ')
          ..write('body: $body, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $AlertRowsTable extends AlertRows
    with TableInfo<$AlertRowsTable, AlertRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AlertRowsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _patientIdMeta = const VerificationMeta(
    'patientId',
  );
  @override
  late final GeneratedColumn<String> patientId = GeneratedColumn<String>(
    'patient_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _typeMeta = const VerificationMeta('type');
  @override
  late final GeneratedColumn<String> type = GeneratedColumn<String>(
    'type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _stateMeta = const VerificationMeta('state');
  @override
  late final GeneratedColumn<String> state = GeneratedColumn<String>(
    'state',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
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
    requiredDuringInsert: true,
  );
  static const VerificationMeta _reviewedAtMeta = const VerificationMeta(
    'reviewedAt',
  );
  @override
  late final GeneratedColumn<DateTime> reviewedAt = GeneratedColumn<DateTime>(
    'reviewed_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _reviewedByMeta = const VerificationMeta(
    'reviewedBy',
  );
  @override
  late final GeneratedColumn<String> reviewedBy = GeneratedColumn<String>(
    'reviewed_by',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _supportingDataJsonMeta =
      const VerificationMeta('supportingDataJson');
  @override
  late final GeneratedColumn<String> supportingDataJson =
      GeneratedColumn<String>(
        'supporting_data_json',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    patientId,
    type,
    state,
    createdAt,
    reviewedAt,
    reviewedBy,
    supportingDataJson,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'alert_rows';
  @override
  VerificationContext validateIntegrity(
    Insertable<AlertRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('patient_id')) {
      context.handle(
        _patientIdMeta,
        patientId.isAcceptableOrUnknown(data['patient_id']!, _patientIdMeta),
      );
    } else if (isInserting) {
      context.missing(_patientIdMeta);
    }
    if (data.containsKey('type')) {
      context.handle(
        _typeMeta,
        type.isAcceptableOrUnknown(data['type']!, _typeMeta),
      );
    } else if (isInserting) {
      context.missing(_typeMeta);
    }
    if (data.containsKey('state')) {
      context.handle(
        _stateMeta,
        state.isAcceptableOrUnknown(data['state']!, _stateMeta),
      );
    } else if (isInserting) {
      context.missing(_stateMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('reviewed_at')) {
      context.handle(
        _reviewedAtMeta,
        reviewedAt.isAcceptableOrUnknown(data['reviewed_at']!, _reviewedAtMeta),
      );
    }
    if (data.containsKey('reviewed_by')) {
      context.handle(
        _reviewedByMeta,
        reviewedBy.isAcceptableOrUnknown(data['reviewed_by']!, _reviewedByMeta),
      );
    }
    if (data.containsKey('supporting_data_json')) {
      context.handle(
        _supportingDataJsonMeta,
        supportingDataJson.isAcceptableOrUnknown(
          data['supporting_data_json']!,
          _supportingDataJsonMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_supportingDataJsonMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  AlertRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AlertRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      patientId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}patient_id'],
      )!,
      type: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}type'],
      )!,
      state: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}state'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      reviewedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}reviewed_at'],
      ),
      reviewedBy: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}reviewed_by'],
      ),
      supportingDataJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}supporting_data_json'],
      )!,
    );
  }

  @override
  $AlertRowsTable createAlias(String alias) {
    return $AlertRowsTable(attachedDatabase, alias);
  }
}

class AlertRow extends DataClass implements Insertable<AlertRow> {
  final String id;
  final String patientId;
  final String type;
  final String state;
  final DateTime createdAt;
  final DateTime? reviewedAt;
  final String? reviewedBy;
  final String supportingDataJson;
  const AlertRow({
    required this.id,
    required this.patientId,
    required this.type,
    required this.state,
    required this.createdAt,
    this.reviewedAt,
    this.reviewedBy,
    required this.supportingDataJson,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['patient_id'] = Variable<String>(patientId);
    map['type'] = Variable<String>(type);
    map['state'] = Variable<String>(state);
    map['created_at'] = Variable<DateTime>(createdAt);
    if (!nullToAbsent || reviewedAt != null) {
      map['reviewed_at'] = Variable<DateTime>(reviewedAt);
    }
    if (!nullToAbsent || reviewedBy != null) {
      map['reviewed_by'] = Variable<String>(reviewedBy);
    }
    map['supporting_data_json'] = Variable<String>(supportingDataJson);
    return map;
  }

  AlertRowsCompanion toCompanion(bool nullToAbsent) {
    return AlertRowsCompanion(
      id: Value(id),
      patientId: Value(patientId),
      type: Value(type),
      state: Value(state),
      createdAt: Value(createdAt),
      reviewedAt: reviewedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(reviewedAt),
      reviewedBy: reviewedBy == null && nullToAbsent
          ? const Value.absent()
          : Value(reviewedBy),
      supportingDataJson: Value(supportingDataJson),
    );
  }

  factory AlertRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AlertRow(
      id: serializer.fromJson<String>(json['id']),
      patientId: serializer.fromJson<String>(json['patientId']),
      type: serializer.fromJson<String>(json['type']),
      state: serializer.fromJson<String>(json['state']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      reviewedAt: serializer.fromJson<DateTime?>(json['reviewedAt']),
      reviewedBy: serializer.fromJson<String?>(json['reviewedBy']),
      supportingDataJson: serializer.fromJson<String>(
        json['supportingDataJson'],
      ),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'patientId': serializer.toJson<String>(patientId),
      'type': serializer.toJson<String>(type),
      'state': serializer.toJson<String>(state),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'reviewedAt': serializer.toJson<DateTime?>(reviewedAt),
      'reviewedBy': serializer.toJson<String?>(reviewedBy),
      'supportingDataJson': serializer.toJson<String>(supportingDataJson),
    };
  }

  AlertRow copyWith({
    String? id,
    String? patientId,
    String? type,
    String? state,
    DateTime? createdAt,
    Value<DateTime?> reviewedAt = const Value.absent(),
    Value<String?> reviewedBy = const Value.absent(),
    String? supportingDataJson,
  }) => AlertRow(
    id: id ?? this.id,
    patientId: patientId ?? this.patientId,
    type: type ?? this.type,
    state: state ?? this.state,
    createdAt: createdAt ?? this.createdAt,
    reviewedAt: reviewedAt.present ? reviewedAt.value : this.reviewedAt,
    reviewedBy: reviewedBy.present ? reviewedBy.value : this.reviewedBy,
    supportingDataJson: supportingDataJson ?? this.supportingDataJson,
  );
  AlertRow copyWithCompanion(AlertRowsCompanion data) {
    return AlertRow(
      id: data.id.present ? data.id.value : this.id,
      patientId: data.patientId.present ? data.patientId.value : this.patientId,
      type: data.type.present ? data.type.value : this.type,
      state: data.state.present ? data.state.value : this.state,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      reviewedAt: data.reviewedAt.present
          ? data.reviewedAt.value
          : this.reviewedAt,
      reviewedBy: data.reviewedBy.present
          ? data.reviewedBy.value
          : this.reviewedBy,
      supportingDataJson: data.supportingDataJson.present
          ? data.supportingDataJson.value
          : this.supportingDataJson,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AlertRow(')
          ..write('id: $id, ')
          ..write('patientId: $patientId, ')
          ..write('type: $type, ')
          ..write('state: $state, ')
          ..write('createdAt: $createdAt, ')
          ..write('reviewedAt: $reviewedAt, ')
          ..write('reviewedBy: $reviewedBy, ')
          ..write('supportingDataJson: $supportingDataJson')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    patientId,
    type,
    state,
    createdAt,
    reviewedAt,
    reviewedBy,
    supportingDataJson,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AlertRow &&
          other.id == this.id &&
          other.patientId == this.patientId &&
          other.type == this.type &&
          other.state == this.state &&
          other.createdAt == this.createdAt &&
          other.reviewedAt == this.reviewedAt &&
          other.reviewedBy == this.reviewedBy &&
          other.supportingDataJson == this.supportingDataJson);
}

class AlertRowsCompanion extends UpdateCompanion<AlertRow> {
  final Value<String> id;
  final Value<String> patientId;
  final Value<String> type;
  final Value<String> state;
  final Value<DateTime> createdAt;
  final Value<DateTime?> reviewedAt;
  final Value<String?> reviewedBy;
  final Value<String> supportingDataJson;
  final Value<int> rowid;
  const AlertRowsCompanion({
    this.id = const Value.absent(),
    this.patientId = const Value.absent(),
    this.type = const Value.absent(),
    this.state = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.reviewedAt = const Value.absent(),
    this.reviewedBy = const Value.absent(),
    this.supportingDataJson = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AlertRowsCompanion.insert({
    required String id,
    required String patientId,
    required String type,
    required String state,
    required DateTime createdAt,
    this.reviewedAt = const Value.absent(),
    this.reviewedBy = const Value.absent(),
    required String supportingDataJson,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       patientId = Value(patientId),
       type = Value(type),
       state = Value(state),
       createdAt = Value(createdAt),
       supportingDataJson = Value(supportingDataJson);
  static Insertable<AlertRow> custom({
    Expression<String>? id,
    Expression<String>? patientId,
    Expression<String>? type,
    Expression<String>? state,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? reviewedAt,
    Expression<String>? reviewedBy,
    Expression<String>? supportingDataJson,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (patientId != null) 'patient_id': patientId,
      if (type != null) 'type': type,
      if (state != null) 'state': state,
      if (createdAt != null) 'created_at': createdAt,
      if (reviewedAt != null) 'reviewed_at': reviewedAt,
      if (reviewedBy != null) 'reviewed_by': reviewedBy,
      if (supportingDataJson != null)
        'supporting_data_json': supportingDataJson,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AlertRowsCompanion copyWith({
    Value<String>? id,
    Value<String>? patientId,
    Value<String>? type,
    Value<String>? state,
    Value<DateTime>? createdAt,
    Value<DateTime?>? reviewedAt,
    Value<String?>? reviewedBy,
    Value<String>? supportingDataJson,
    Value<int>? rowid,
  }) {
    return AlertRowsCompanion(
      id: id ?? this.id,
      patientId: patientId ?? this.patientId,
      type: type ?? this.type,
      state: state ?? this.state,
      createdAt: createdAt ?? this.createdAt,
      reviewedAt: reviewedAt ?? this.reviewedAt,
      reviewedBy: reviewedBy ?? this.reviewedBy,
      supportingDataJson: supportingDataJson ?? this.supportingDataJson,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (patientId.present) {
      map['patient_id'] = Variable<String>(patientId.value);
    }
    if (type.present) {
      map['type'] = Variable<String>(type.value);
    }
    if (state.present) {
      map['state'] = Variable<String>(state.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (reviewedAt.present) {
      map['reviewed_at'] = Variable<DateTime>(reviewedAt.value);
    }
    if (reviewedBy.present) {
      map['reviewed_by'] = Variable<String>(reviewedBy.value);
    }
    if (supportingDataJson.present) {
      map['supporting_data_json'] = Variable<String>(supportingDataJson.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AlertRowsCompanion(')
          ..write('id: $id, ')
          ..write('patientId: $patientId, ')
          ..write('type: $type, ')
          ..write('state: $state, ')
          ..write('createdAt: $createdAt, ')
          ..write('reviewedAt: $reviewedAt, ')
          ..write('reviewedBy: $reviewedBy, ')
          ..write('supportingDataJson: $supportingDataJson, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $ProfileRowsTable profileRows = $ProfileRowsTable(this);
  late final $PatientRowsTable patientRows = $PatientRowsTable(this);
  late final $PatientAssignmentsTable patientAssignments =
      $PatientAssignmentsTable(this);
  late final $FamilyMemberRowsTable familyMemberRows = $FamilyMemberRowsTable(
    this,
  );
  late final $ReminiscenceRowsTable reminiscenceRows = $ReminiscenceRowsTable(
    this,
  );
  late final $GameSessionRowsTable gameSessionRows = $GameSessionRowsTable(
    this,
  );
  late final $CareSettingsRowsTable careSettingsRows = $CareSettingsRowsTable(
    this,
  );
  late final $ObservationRowsTable observationRows = $ObservationRowsTable(
    this,
  );
  late final $AlertRowsTable alertRows = $AlertRowsTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    profileRows,
    patientRows,
    patientAssignments,
    familyMemberRows,
    reminiscenceRows,
    gameSessionRows,
    careSettingsRows,
    observationRows,
    alertRows,
  ];
}

typedef $$ProfileRowsTableCreateCompanionBuilder =
    ProfileRowsCompanion Function({
      required String id,
      required String name,
      required int age,
      required String gender,
      required DateTime createdAt,
      Value<int> rowid,
    });
typedef $$ProfileRowsTableUpdateCompanionBuilder =
    ProfileRowsCompanion Function({
      Value<String> id,
      Value<String> name,
      Value<int> age,
      Value<String> gender,
      Value<DateTime> createdAt,
      Value<int> rowid,
    });

class $$ProfileRowsTableFilterComposer
    extends Composer<_$AppDatabase, $ProfileRowsTable> {
  $$ProfileRowsTableFilterComposer({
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

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get age => $composableBuilder(
    column: $table.age,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get gender => $composableBuilder(
    column: $table.gender,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ProfileRowsTableOrderingComposer
    extends Composer<_$AppDatabase, $ProfileRowsTable> {
  $$ProfileRowsTableOrderingComposer({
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

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get age => $composableBuilder(
    column: $table.age,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get gender => $composableBuilder(
    column: $table.gender,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ProfileRowsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ProfileRowsTable> {
  $$ProfileRowsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<int> get age =>
      $composableBuilder(column: $table.age, builder: (column) => column);

  GeneratedColumn<String> get gender =>
      $composableBuilder(column: $table.gender, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$ProfileRowsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ProfileRowsTable,
          ProfileRow,
          $$ProfileRowsTableFilterComposer,
          $$ProfileRowsTableOrderingComposer,
          $$ProfileRowsTableAnnotationComposer,
          $$ProfileRowsTableCreateCompanionBuilder,
          $$ProfileRowsTableUpdateCompanionBuilder,
          (
            ProfileRow,
            BaseReferences<_$AppDatabase, $ProfileRowsTable, ProfileRow>,
          ),
          ProfileRow,
          PrefetchHooks Function()
        > {
  $$ProfileRowsTableTableManager(_$AppDatabase db, $ProfileRowsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ProfileRowsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ProfileRowsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ProfileRowsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<int> age = const Value.absent(),
                Value<String> gender = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ProfileRowsCompanion(
                id: id,
                name: name,
                age: age,
                gender: gender,
                createdAt: createdAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String name,
                required int age,
                required String gender,
                required DateTime createdAt,
                Value<int> rowid = const Value.absent(),
              }) => ProfileRowsCompanion.insert(
                id: id,
                name: name,
                age: age,
                gender: gender,
                createdAt: createdAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ProfileRowsTable, ProfileRow>(table),
                  BaseReferences<_$AppDatabase, $ProfileRowsTable, ProfileRow>(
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

typedef $$ProfileRowsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ProfileRowsTable,
      ProfileRow,
      $$ProfileRowsTableFilterComposer,
      $$ProfileRowsTableOrderingComposer,
      $$ProfileRowsTableAnnotationComposer,
      $$ProfileRowsTableCreateCompanionBuilder,
      $$ProfileRowsTableUpdateCompanionBuilder,
      (
        ProfileRow,
        BaseReferences<_$AppDatabase, $ProfileRowsTable, ProfileRow>,
      ),
      ProfileRow,
      PrefetchHooks Function()
    >;
typedef $$PatientRowsTableCreateCompanionBuilder =
    PatientRowsCompanion Function({
      required String id,
      required String name,
      required DateTime dateOfBirth,
      Value<String?> avatarAssetPath,
      Value<String?> primaryCaregiverName,
      Value<String?> primaryDoctorName,
      Value<int> rowid,
    });
typedef $$PatientRowsTableUpdateCompanionBuilder =
    PatientRowsCompanion Function({
      Value<String> id,
      Value<String> name,
      Value<DateTime> dateOfBirth,
      Value<String?> avatarAssetPath,
      Value<String?> primaryCaregiverName,
      Value<String?> primaryDoctorName,
      Value<int> rowid,
    });

class $$PatientRowsTableFilterComposer
    extends Composer<_$AppDatabase, $PatientRowsTable> {
  $$PatientRowsTableFilterComposer({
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

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get dateOfBirth => $composableBuilder(
    column: $table.dateOfBirth,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get avatarAssetPath => $composableBuilder(
    column: $table.avatarAssetPath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get primaryCaregiverName => $composableBuilder(
    column: $table.primaryCaregiverName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get primaryDoctorName => $composableBuilder(
    column: $table.primaryDoctorName,
    builder: (column) => ColumnFilters(column),
  );
}

class $$PatientRowsTableOrderingComposer
    extends Composer<_$AppDatabase, $PatientRowsTable> {
  $$PatientRowsTableOrderingComposer({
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

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get dateOfBirth => $composableBuilder(
    column: $table.dateOfBirth,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get avatarAssetPath => $composableBuilder(
    column: $table.avatarAssetPath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get primaryCaregiverName => $composableBuilder(
    column: $table.primaryCaregiverName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get primaryDoctorName => $composableBuilder(
    column: $table.primaryDoctorName,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$PatientRowsTableAnnotationComposer
    extends Composer<_$AppDatabase, $PatientRowsTable> {
  $$PatientRowsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<DateTime> get dateOfBirth => $composableBuilder(
    column: $table.dateOfBirth,
    builder: (column) => column,
  );

  GeneratedColumn<String> get avatarAssetPath => $composableBuilder(
    column: $table.avatarAssetPath,
    builder: (column) => column,
  );

  GeneratedColumn<String> get primaryCaregiverName => $composableBuilder(
    column: $table.primaryCaregiverName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get primaryDoctorName => $composableBuilder(
    column: $table.primaryDoctorName,
    builder: (column) => column,
  );
}

class $$PatientRowsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $PatientRowsTable,
          PatientRow,
          $$PatientRowsTableFilterComposer,
          $$PatientRowsTableOrderingComposer,
          $$PatientRowsTableAnnotationComposer,
          $$PatientRowsTableCreateCompanionBuilder,
          $$PatientRowsTableUpdateCompanionBuilder,
          (
            PatientRow,
            BaseReferences<_$AppDatabase, $PatientRowsTable, PatientRow>,
          ),
          PatientRow,
          PrefetchHooks Function()
        > {
  $$PatientRowsTableTableManager(_$AppDatabase db, $PatientRowsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PatientRowsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PatientRowsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PatientRowsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<DateTime> dateOfBirth = const Value.absent(),
                Value<String?> avatarAssetPath = const Value.absent(),
                Value<String?> primaryCaregiverName = const Value.absent(),
                Value<String?> primaryDoctorName = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PatientRowsCompanion(
                id: id,
                name: name,
                dateOfBirth: dateOfBirth,
                avatarAssetPath: avatarAssetPath,
                primaryCaregiverName: primaryCaregiverName,
                primaryDoctorName: primaryDoctorName,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String name,
                required DateTime dateOfBirth,
                Value<String?> avatarAssetPath = const Value.absent(),
                Value<String?> primaryCaregiverName = const Value.absent(),
                Value<String?> primaryDoctorName = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PatientRowsCompanion.insert(
                id: id,
                name: name,
                dateOfBirth: dateOfBirth,
                avatarAssetPath: avatarAssetPath,
                primaryCaregiverName: primaryCaregiverName,
                primaryDoctorName: primaryDoctorName,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$PatientRowsTable, PatientRow>(table),
                  BaseReferences<_$AppDatabase, $PatientRowsTable, PatientRow>(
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

typedef $$PatientRowsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $PatientRowsTable,
      PatientRow,
      $$PatientRowsTableFilterComposer,
      $$PatientRowsTableOrderingComposer,
      $$PatientRowsTableAnnotationComposer,
      $$PatientRowsTableCreateCompanionBuilder,
      $$PatientRowsTableUpdateCompanionBuilder,
      (
        PatientRow,
        BaseReferences<_$AppDatabase, $PatientRowsTable, PatientRow>,
      ),
      PatientRow,
      PrefetchHooks Function()
    >;
typedef $$PatientAssignmentsTableCreateCompanionBuilder =
    PatientAssignmentsCompanion Function({
      required String patientId,
      required String userId,
      required String role,
      Value<int> rowid,
    });
typedef $$PatientAssignmentsTableUpdateCompanionBuilder =
    PatientAssignmentsCompanion Function({
      Value<String> patientId,
      Value<String> userId,
      Value<String> role,
      Value<int> rowid,
    });

class $$PatientAssignmentsTableFilterComposer
    extends Composer<_$AppDatabase, $PatientAssignmentsTable> {
  $$PatientAssignmentsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get patientId => $composableBuilder(
    column: $table.patientId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get userId => $composableBuilder(
    column: $table.userId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get role => $composableBuilder(
    column: $table.role,
    builder: (column) => ColumnFilters(column),
  );
}

class $$PatientAssignmentsTableOrderingComposer
    extends Composer<_$AppDatabase, $PatientAssignmentsTable> {
  $$PatientAssignmentsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get patientId => $composableBuilder(
    column: $table.patientId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get userId => $composableBuilder(
    column: $table.userId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get role => $composableBuilder(
    column: $table.role,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$PatientAssignmentsTableAnnotationComposer
    extends Composer<_$AppDatabase, $PatientAssignmentsTable> {
  $$PatientAssignmentsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get patientId =>
      $composableBuilder(column: $table.patientId, builder: (column) => column);

  GeneratedColumn<String> get userId =>
      $composableBuilder(column: $table.userId, builder: (column) => column);

  GeneratedColumn<String> get role =>
      $composableBuilder(column: $table.role, builder: (column) => column);
}

class $$PatientAssignmentsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $PatientAssignmentsTable,
          PatientAssignment,
          $$PatientAssignmentsTableFilterComposer,
          $$PatientAssignmentsTableOrderingComposer,
          $$PatientAssignmentsTableAnnotationComposer,
          $$PatientAssignmentsTableCreateCompanionBuilder,
          $$PatientAssignmentsTableUpdateCompanionBuilder,
          (
            PatientAssignment,
            BaseReferences<
              _$AppDatabase,
              $PatientAssignmentsTable,
              PatientAssignment
            >,
          ),
          PatientAssignment,
          PrefetchHooks Function()
        > {
  $$PatientAssignmentsTableTableManager(
    _$AppDatabase db,
    $PatientAssignmentsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PatientAssignmentsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PatientAssignmentsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PatientAssignmentsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> patientId = const Value.absent(),
                Value<String> userId = const Value.absent(),
                Value<String> role = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PatientAssignmentsCompanion(
                patientId: patientId,
                userId: userId,
                role: role,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String patientId,
                required String userId,
                required String role,
                Value<int> rowid = const Value.absent(),
              }) => PatientAssignmentsCompanion.insert(
                patientId: patientId,
                userId: userId,
                role: role,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$PatientAssignmentsTable, PatientAssignment>(
                    table,
                  ),
                  BaseReferences<
                    _$AppDatabase,
                    $PatientAssignmentsTable,
                    PatientAssignment
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$PatientAssignmentsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $PatientAssignmentsTable,
      PatientAssignment,
      $$PatientAssignmentsTableFilterComposer,
      $$PatientAssignmentsTableOrderingComposer,
      $$PatientAssignmentsTableAnnotationComposer,
      $$PatientAssignmentsTableCreateCompanionBuilder,
      $$PatientAssignmentsTableUpdateCompanionBuilder,
      (
        PatientAssignment,
        BaseReferences<
          _$AppDatabase,
          $PatientAssignmentsTable,
          PatientAssignment
        >,
      ),
      PatientAssignment,
      PrefetchHooks Function()
    >;
typedef $$FamilyMemberRowsTableCreateCompanionBuilder =
    FamilyMemberRowsCompanion Function({
      required String id,
      required String patientId,
      required String name,
      required String relationship,
      Value<String?> photoAssetPath,
      Value<String?> photoStoragePath,
      Value<bool> isActive,
      Value<String?> consentJson,
      Value<int> rowid,
    });
typedef $$FamilyMemberRowsTableUpdateCompanionBuilder =
    FamilyMemberRowsCompanion Function({
      Value<String> id,
      Value<String> patientId,
      Value<String> name,
      Value<String> relationship,
      Value<String?> photoAssetPath,
      Value<String?> photoStoragePath,
      Value<bool> isActive,
      Value<String?> consentJson,
      Value<int> rowid,
    });

class $$FamilyMemberRowsTableFilterComposer
    extends Composer<_$AppDatabase, $FamilyMemberRowsTable> {
  $$FamilyMemberRowsTableFilterComposer({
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

  ColumnFilters<String> get patientId => $composableBuilder(
    column: $table.patientId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get relationship => $composableBuilder(
    column: $table.relationship,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get photoAssetPath => $composableBuilder(
    column: $table.photoAssetPath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get photoStoragePath => $composableBuilder(
    column: $table.photoStoragePath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isActive => $composableBuilder(
    column: $table.isActive,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get consentJson => $composableBuilder(
    column: $table.consentJson,
    builder: (column) => ColumnFilters(column),
  );
}

class $$FamilyMemberRowsTableOrderingComposer
    extends Composer<_$AppDatabase, $FamilyMemberRowsTable> {
  $$FamilyMemberRowsTableOrderingComposer({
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

  ColumnOrderings<String> get patientId => $composableBuilder(
    column: $table.patientId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get relationship => $composableBuilder(
    column: $table.relationship,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get photoAssetPath => $composableBuilder(
    column: $table.photoAssetPath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get photoStoragePath => $composableBuilder(
    column: $table.photoStoragePath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isActive => $composableBuilder(
    column: $table.isActive,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get consentJson => $composableBuilder(
    column: $table.consentJson,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$FamilyMemberRowsTableAnnotationComposer
    extends Composer<_$AppDatabase, $FamilyMemberRowsTable> {
  $$FamilyMemberRowsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get patientId =>
      $composableBuilder(column: $table.patientId, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get relationship => $composableBuilder(
    column: $table.relationship,
    builder: (column) => column,
  );

  GeneratedColumn<String> get photoAssetPath => $composableBuilder(
    column: $table.photoAssetPath,
    builder: (column) => column,
  );

  GeneratedColumn<String> get photoStoragePath => $composableBuilder(
    column: $table.photoStoragePath,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isActive =>
      $composableBuilder(column: $table.isActive, builder: (column) => column);

  GeneratedColumn<String> get consentJson => $composableBuilder(
    column: $table.consentJson,
    builder: (column) => column,
  );
}

class $$FamilyMemberRowsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $FamilyMemberRowsTable,
          FamilyMemberRow,
          $$FamilyMemberRowsTableFilterComposer,
          $$FamilyMemberRowsTableOrderingComposer,
          $$FamilyMemberRowsTableAnnotationComposer,
          $$FamilyMemberRowsTableCreateCompanionBuilder,
          $$FamilyMemberRowsTableUpdateCompanionBuilder,
          (
            FamilyMemberRow,
            BaseReferences<
              _$AppDatabase,
              $FamilyMemberRowsTable,
              FamilyMemberRow
            >,
          ),
          FamilyMemberRow,
          PrefetchHooks Function()
        > {
  $$FamilyMemberRowsTableTableManager(
    _$AppDatabase db,
    $FamilyMemberRowsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$FamilyMemberRowsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$FamilyMemberRowsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$FamilyMemberRowsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> patientId = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> relationship = const Value.absent(),
                Value<String?> photoAssetPath = const Value.absent(),
                Value<String?> photoStoragePath = const Value.absent(),
                Value<bool> isActive = const Value.absent(),
                Value<String?> consentJson = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => FamilyMemberRowsCompanion(
                id: id,
                patientId: patientId,
                name: name,
                relationship: relationship,
                photoAssetPath: photoAssetPath,
                photoStoragePath: photoStoragePath,
                isActive: isActive,
                consentJson: consentJson,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String patientId,
                required String name,
                required String relationship,
                Value<String?> photoAssetPath = const Value.absent(),
                Value<String?> photoStoragePath = const Value.absent(),
                Value<bool> isActive = const Value.absent(),
                Value<String?> consentJson = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => FamilyMemberRowsCompanion.insert(
                id: id,
                patientId: patientId,
                name: name,
                relationship: relationship,
                photoAssetPath: photoAssetPath,
                photoStoragePath: photoStoragePath,
                isActive: isActive,
                consentJson: consentJson,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$FamilyMemberRowsTable, FamilyMemberRow>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $FamilyMemberRowsTable,
                    FamilyMemberRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$FamilyMemberRowsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $FamilyMemberRowsTable,
      FamilyMemberRow,
      $$FamilyMemberRowsTableFilterComposer,
      $$FamilyMemberRowsTableOrderingComposer,
      $$FamilyMemberRowsTableAnnotationComposer,
      $$FamilyMemberRowsTableCreateCompanionBuilder,
      $$FamilyMemberRowsTableUpdateCompanionBuilder,
      (
        FamilyMemberRow,
        BaseReferences<_$AppDatabase, $FamilyMemberRowsTable, FamilyMemberRow>,
      ),
      FamilyMemberRow,
      PrefetchHooks Function()
    >;
typedef $$ReminiscenceRowsTableCreateCompanionBuilder =
    ReminiscenceRowsCompanion Function({
      required String id,
      required String patientId,
      required String imagePath,
      required String caption,
      Value<int> rowid,
    });
typedef $$ReminiscenceRowsTableUpdateCompanionBuilder =
    ReminiscenceRowsCompanion Function({
      Value<String> id,
      Value<String> patientId,
      Value<String> imagePath,
      Value<String> caption,
      Value<int> rowid,
    });

class $$ReminiscenceRowsTableFilterComposer
    extends Composer<_$AppDatabase, $ReminiscenceRowsTable> {
  $$ReminiscenceRowsTableFilterComposer({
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

  ColumnFilters<String> get patientId => $composableBuilder(
    column: $table.patientId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get imagePath => $composableBuilder(
    column: $table.imagePath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get caption => $composableBuilder(
    column: $table.caption,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ReminiscenceRowsTableOrderingComposer
    extends Composer<_$AppDatabase, $ReminiscenceRowsTable> {
  $$ReminiscenceRowsTableOrderingComposer({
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

  ColumnOrderings<String> get patientId => $composableBuilder(
    column: $table.patientId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get imagePath => $composableBuilder(
    column: $table.imagePath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get caption => $composableBuilder(
    column: $table.caption,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ReminiscenceRowsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ReminiscenceRowsTable> {
  $$ReminiscenceRowsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get patientId =>
      $composableBuilder(column: $table.patientId, builder: (column) => column);

  GeneratedColumn<String> get imagePath =>
      $composableBuilder(column: $table.imagePath, builder: (column) => column);

  GeneratedColumn<String> get caption =>
      $composableBuilder(column: $table.caption, builder: (column) => column);
}

class $$ReminiscenceRowsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ReminiscenceRowsTable,
          ReminiscenceRow,
          $$ReminiscenceRowsTableFilterComposer,
          $$ReminiscenceRowsTableOrderingComposer,
          $$ReminiscenceRowsTableAnnotationComposer,
          $$ReminiscenceRowsTableCreateCompanionBuilder,
          $$ReminiscenceRowsTableUpdateCompanionBuilder,
          (
            ReminiscenceRow,
            BaseReferences<
              _$AppDatabase,
              $ReminiscenceRowsTable,
              ReminiscenceRow
            >,
          ),
          ReminiscenceRow,
          PrefetchHooks Function()
        > {
  $$ReminiscenceRowsTableTableManager(
    _$AppDatabase db,
    $ReminiscenceRowsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ReminiscenceRowsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ReminiscenceRowsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ReminiscenceRowsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> patientId = const Value.absent(),
                Value<String> imagePath = const Value.absent(),
                Value<String> caption = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ReminiscenceRowsCompanion(
                id: id,
                patientId: patientId,
                imagePath: imagePath,
                caption: caption,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String patientId,
                required String imagePath,
                required String caption,
                Value<int> rowid = const Value.absent(),
              }) => ReminiscenceRowsCompanion.insert(
                id: id,
                patientId: patientId,
                imagePath: imagePath,
                caption: caption,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ReminiscenceRowsTable, ReminiscenceRow>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $ReminiscenceRowsTable,
                    ReminiscenceRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ReminiscenceRowsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ReminiscenceRowsTable,
      ReminiscenceRow,
      $$ReminiscenceRowsTableFilterComposer,
      $$ReminiscenceRowsTableOrderingComposer,
      $$ReminiscenceRowsTableAnnotationComposer,
      $$ReminiscenceRowsTableCreateCompanionBuilder,
      $$ReminiscenceRowsTableUpdateCompanionBuilder,
      (
        ReminiscenceRow,
        BaseReferences<_$AppDatabase, $ReminiscenceRowsTable, ReminiscenceRow>,
      ),
      ReminiscenceRow,
      PrefetchHooks Function()
    >;
typedef $$GameSessionRowsTableCreateCompanionBuilder =
    GameSessionRowsCompanion Function({
      required String sessionId,
      required String patientId,
      required String gameType,
      required DateTime startTime,
      Value<DateTime?> endTime,
      required int durationSeconds,
      required String difficulty,
      required int totalQuestions,
      required int firstAttemptCorrect,
      required int incorrectAttempts,
      required int hintsUsed,
      required String completionStatus,
      required String syncStatus,
      Value<int> schemaVersion,
      Value<int> rowid,
    });
typedef $$GameSessionRowsTableUpdateCompanionBuilder =
    GameSessionRowsCompanion Function({
      Value<String> sessionId,
      Value<String> patientId,
      Value<String> gameType,
      Value<DateTime> startTime,
      Value<DateTime?> endTime,
      Value<int> durationSeconds,
      Value<String> difficulty,
      Value<int> totalQuestions,
      Value<int> firstAttemptCorrect,
      Value<int> incorrectAttempts,
      Value<int> hintsUsed,
      Value<String> completionStatus,
      Value<String> syncStatus,
      Value<int> schemaVersion,
      Value<int> rowid,
    });

class $$GameSessionRowsTableFilterComposer
    extends Composer<_$AppDatabase, $GameSessionRowsTable> {
  $$GameSessionRowsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get sessionId => $composableBuilder(
    column: $table.sessionId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get patientId => $composableBuilder(
    column: $table.patientId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get gameType => $composableBuilder(
    column: $table.gameType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get startTime => $composableBuilder(
    column: $table.startTime,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get endTime => $composableBuilder(
    column: $table.endTime,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get durationSeconds => $composableBuilder(
    column: $table.durationSeconds,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get difficulty => $composableBuilder(
    column: $table.difficulty,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get totalQuestions => $composableBuilder(
    column: $table.totalQuestions,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get firstAttemptCorrect => $composableBuilder(
    column: $table.firstAttemptCorrect,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get incorrectAttempts => $composableBuilder(
    column: $table.incorrectAttempts,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get hintsUsed => $composableBuilder(
    column: $table.hintsUsed,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get completionStatus => $composableBuilder(
    column: $table.completionStatus,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get syncStatus => $composableBuilder(
    column: $table.syncStatus,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get schemaVersion => $composableBuilder(
    column: $table.schemaVersion,
    builder: (column) => ColumnFilters(column),
  );
}

class $$GameSessionRowsTableOrderingComposer
    extends Composer<_$AppDatabase, $GameSessionRowsTable> {
  $$GameSessionRowsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get sessionId => $composableBuilder(
    column: $table.sessionId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get patientId => $composableBuilder(
    column: $table.patientId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get gameType => $composableBuilder(
    column: $table.gameType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get startTime => $composableBuilder(
    column: $table.startTime,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get endTime => $composableBuilder(
    column: $table.endTime,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get durationSeconds => $composableBuilder(
    column: $table.durationSeconds,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get difficulty => $composableBuilder(
    column: $table.difficulty,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get totalQuestions => $composableBuilder(
    column: $table.totalQuestions,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get firstAttemptCorrect => $composableBuilder(
    column: $table.firstAttemptCorrect,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get incorrectAttempts => $composableBuilder(
    column: $table.incorrectAttempts,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get hintsUsed => $composableBuilder(
    column: $table.hintsUsed,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get completionStatus => $composableBuilder(
    column: $table.completionStatus,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get syncStatus => $composableBuilder(
    column: $table.syncStatus,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get schemaVersion => $composableBuilder(
    column: $table.schemaVersion,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$GameSessionRowsTableAnnotationComposer
    extends Composer<_$AppDatabase, $GameSessionRowsTable> {
  $$GameSessionRowsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get sessionId =>
      $composableBuilder(column: $table.sessionId, builder: (column) => column);

  GeneratedColumn<String> get patientId =>
      $composableBuilder(column: $table.patientId, builder: (column) => column);

  GeneratedColumn<String> get gameType =>
      $composableBuilder(column: $table.gameType, builder: (column) => column);

  GeneratedColumn<DateTime> get startTime =>
      $composableBuilder(column: $table.startTime, builder: (column) => column);

  GeneratedColumn<DateTime> get endTime =>
      $composableBuilder(column: $table.endTime, builder: (column) => column);

  GeneratedColumn<int> get durationSeconds => $composableBuilder(
    column: $table.durationSeconds,
    builder: (column) => column,
  );

  GeneratedColumn<String> get difficulty => $composableBuilder(
    column: $table.difficulty,
    builder: (column) => column,
  );

  GeneratedColumn<int> get totalQuestions => $composableBuilder(
    column: $table.totalQuestions,
    builder: (column) => column,
  );

  GeneratedColumn<int> get firstAttemptCorrect => $composableBuilder(
    column: $table.firstAttemptCorrect,
    builder: (column) => column,
  );

  GeneratedColumn<int> get incorrectAttempts => $composableBuilder(
    column: $table.incorrectAttempts,
    builder: (column) => column,
  );

  GeneratedColumn<int> get hintsUsed =>
      $composableBuilder(column: $table.hintsUsed, builder: (column) => column);

  GeneratedColumn<String> get completionStatus => $composableBuilder(
    column: $table.completionStatus,
    builder: (column) => column,
  );

  GeneratedColumn<String> get syncStatus => $composableBuilder(
    column: $table.syncStatus,
    builder: (column) => column,
  );

  GeneratedColumn<int> get schemaVersion => $composableBuilder(
    column: $table.schemaVersion,
    builder: (column) => column,
  );
}

class $$GameSessionRowsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $GameSessionRowsTable,
          GameSessionRow,
          $$GameSessionRowsTableFilterComposer,
          $$GameSessionRowsTableOrderingComposer,
          $$GameSessionRowsTableAnnotationComposer,
          $$GameSessionRowsTableCreateCompanionBuilder,
          $$GameSessionRowsTableUpdateCompanionBuilder,
          (
            GameSessionRow,
            BaseReferences<
              _$AppDatabase,
              $GameSessionRowsTable,
              GameSessionRow
            >,
          ),
          GameSessionRow,
          PrefetchHooks Function()
        > {
  $$GameSessionRowsTableTableManager(
    _$AppDatabase db,
    $GameSessionRowsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$GameSessionRowsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$GameSessionRowsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$GameSessionRowsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> sessionId = const Value.absent(),
                Value<String> patientId = const Value.absent(),
                Value<String> gameType = const Value.absent(),
                Value<DateTime> startTime = const Value.absent(),
                Value<DateTime?> endTime = const Value.absent(),
                Value<int> durationSeconds = const Value.absent(),
                Value<String> difficulty = const Value.absent(),
                Value<int> totalQuestions = const Value.absent(),
                Value<int> firstAttemptCorrect = const Value.absent(),
                Value<int> incorrectAttempts = const Value.absent(),
                Value<int> hintsUsed = const Value.absent(),
                Value<String> completionStatus = const Value.absent(),
                Value<String> syncStatus = const Value.absent(),
                Value<int> schemaVersion = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => GameSessionRowsCompanion(
                sessionId: sessionId,
                patientId: patientId,
                gameType: gameType,
                startTime: startTime,
                endTime: endTime,
                durationSeconds: durationSeconds,
                difficulty: difficulty,
                totalQuestions: totalQuestions,
                firstAttemptCorrect: firstAttemptCorrect,
                incorrectAttempts: incorrectAttempts,
                hintsUsed: hintsUsed,
                completionStatus: completionStatus,
                syncStatus: syncStatus,
                schemaVersion: schemaVersion,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String sessionId,
                required String patientId,
                required String gameType,
                required DateTime startTime,
                Value<DateTime?> endTime = const Value.absent(),
                required int durationSeconds,
                required String difficulty,
                required int totalQuestions,
                required int firstAttemptCorrect,
                required int incorrectAttempts,
                required int hintsUsed,
                required String completionStatus,
                required String syncStatus,
                Value<int> schemaVersion = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => GameSessionRowsCompanion.insert(
                sessionId: sessionId,
                patientId: patientId,
                gameType: gameType,
                startTime: startTime,
                endTime: endTime,
                durationSeconds: durationSeconds,
                difficulty: difficulty,
                totalQuestions: totalQuestions,
                firstAttemptCorrect: firstAttemptCorrect,
                incorrectAttempts: incorrectAttempts,
                hintsUsed: hintsUsed,
                completionStatus: completionStatus,
                syncStatus: syncStatus,
                schemaVersion: schemaVersion,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$GameSessionRowsTable, GameSessionRow>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $GameSessionRowsTable,
                    GameSessionRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$GameSessionRowsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $GameSessionRowsTable,
      GameSessionRow,
      $$GameSessionRowsTableFilterComposer,
      $$GameSessionRowsTableOrderingComposer,
      $$GameSessionRowsTableAnnotationComposer,
      $$GameSessionRowsTableCreateCompanionBuilder,
      $$GameSessionRowsTableUpdateCompanionBuilder,
      (
        GameSessionRow,
        BaseReferences<_$AppDatabase, $GameSessionRowsTable, GameSessionRow>,
      ),
      GameSessionRow,
      PrefetchHooks Function()
    >;
typedef $$CareSettingsRowsTableCreateCompanionBuilder =
    CareSettingsRowsCompanion Function({
      required String patientId,
      required String settingsJson,
      Value<int> rowid,
    });
typedef $$CareSettingsRowsTableUpdateCompanionBuilder =
    CareSettingsRowsCompanion Function({
      Value<String> patientId,
      Value<String> settingsJson,
      Value<int> rowid,
    });

class $$CareSettingsRowsTableFilterComposer
    extends Composer<_$AppDatabase, $CareSettingsRowsTable> {
  $$CareSettingsRowsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get patientId => $composableBuilder(
    column: $table.patientId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get settingsJson => $composableBuilder(
    column: $table.settingsJson,
    builder: (column) => ColumnFilters(column),
  );
}

class $$CareSettingsRowsTableOrderingComposer
    extends Composer<_$AppDatabase, $CareSettingsRowsTable> {
  $$CareSettingsRowsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get patientId => $composableBuilder(
    column: $table.patientId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get settingsJson => $composableBuilder(
    column: $table.settingsJson,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CareSettingsRowsTableAnnotationComposer
    extends Composer<_$AppDatabase, $CareSettingsRowsTable> {
  $$CareSettingsRowsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get patientId =>
      $composableBuilder(column: $table.patientId, builder: (column) => column);

  GeneratedColumn<String> get settingsJson => $composableBuilder(
    column: $table.settingsJson,
    builder: (column) => column,
  );
}

class $$CareSettingsRowsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CareSettingsRowsTable,
          CareSettingsRow,
          $$CareSettingsRowsTableFilterComposer,
          $$CareSettingsRowsTableOrderingComposer,
          $$CareSettingsRowsTableAnnotationComposer,
          $$CareSettingsRowsTableCreateCompanionBuilder,
          $$CareSettingsRowsTableUpdateCompanionBuilder,
          (
            CareSettingsRow,
            BaseReferences<
              _$AppDatabase,
              $CareSettingsRowsTable,
              CareSettingsRow
            >,
          ),
          CareSettingsRow,
          PrefetchHooks Function()
        > {
  $$CareSettingsRowsTableTableManager(
    _$AppDatabase db,
    $CareSettingsRowsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CareSettingsRowsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CareSettingsRowsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CareSettingsRowsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> patientId = const Value.absent(),
                Value<String> settingsJson = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CareSettingsRowsCompanion(
                patientId: patientId,
                settingsJson: settingsJson,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String patientId,
                required String settingsJson,
                Value<int> rowid = const Value.absent(),
              }) => CareSettingsRowsCompanion.insert(
                patientId: patientId,
                settingsJson: settingsJson,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$CareSettingsRowsTable, CareSettingsRow>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $CareSettingsRowsTable,
                    CareSettingsRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$CareSettingsRowsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CareSettingsRowsTable,
      CareSettingsRow,
      $$CareSettingsRowsTableFilterComposer,
      $$CareSettingsRowsTableOrderingComposer,
      $$CareSettingsRowsTableAnnotationComposer,
      $$CareSettingsRowsTableCreateCompanionBuilder,
      $$CareSettingsRowsTableUpdateCompanionBuilder,
      (
        CareSettingsRow,
        BaseReferences<_$AppDatabase, $CareSettingsRowsTable, CareSettingsRow>,
      ),
      CareSettingsRow,
      PrefetchHooks Function()
    >;
typedef $$ObservationRowsTableCreateCompanionBuilder =
    ObservationRowsCompanion Function({
      required String id,
      required String patientId,
      required String authorUserId,
      required String authorName,
      required String authorRole,
      required String body,
      required DateTime createdAt,
      Value<int> rowid,
    });
typedef $$ObservationRowsTableUpdateCompanionBuilder =
    ObservationRowsCompanion Function({
      Value<String> id,
      Value<String> patientId,
      Value<String> authorUserId,
      Value<String> authorName,
      Value<String> authorRole,
      Value<String> body,
      Value<DateTime> createdAt,
      Value<int> rowid,
    });

class $$ObservationRowsTableFilterComposer
    extends Composer<_$AppDatabase, $ObservationRowsTable> {
  $$ObservationRowsTableFilterComposer({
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

  ColumnFilters<String> get patientId => $composableBuilder(
    column: $table.patientId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get authorUserId => $composableBuilder(
    column: $table.authorUserId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get authorName => $composableBuilder(
    column: $table.authorName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get authorRole => $composableBuilder(
    column: $table.authorRole,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get body => $composableBuilder(
    column: $table.body,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ObservationRowsTableOrderingComposer
    extends Composer<_$AppDatabase, $ObservationRowsTable> {
  $$ObservationRowsTableOrderingComposer({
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

  ColumnOrderings<String> get patientId => $composableBuilder(
    column: $table.patientId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get authorUserId => $composableBuilder(
    column: $table.authorUserId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get authorName => $composableBuilder(
    column: $table.authorName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get authorRole => $composableBuilder(
    column: $table.authorRole,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get body => $composableBuilder(
    column: $table.body,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ObservationRowsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ObservationRowsTable> {
  $$ObservationRowsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get patientId =>
      $composableBuilder(column: $table.patientId, builder: (column) => column);

  GeneratedColumn<String> get authorUserId => $composableBuilder(
    column: $table.authorUserId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get authorName => $composableBuilder(
    column: $table.authorName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get authorRole => $composableBuilder(
    column: $table.authorRole,
    builder: (column) => column,
  );

  GeneratedColumn<String> get body =>
      $composableBuilder(column: $table.body, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$ObservationRowsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ObservationRowsTable,
          ObservationRow,
          $$ObservationRowsTableFilterComposer,
          $$ObservationRowsTableOrderingComposer,
          $$ObservationRowsTableAnnotationComposer,
          $$ObservationRowsTableCreateCompanionBuilder,
          $$ObservationRowsTableUpdateCompanionBuilder,
          (
            ObservationRow,
            BaseReferences<
              _$AppDatabase,
              $ObservationRowsTable,
              ObservationRow
            >,
          ),
          ObservationRow,
          PrefetchHooks Function()
        > {
  $$ObservationRowsTableTableManager(
    _$AppDatabase db,
    $ObservationRowsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ObservationRowsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ObservationRowsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ObservationRowsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> patientId = const Value.absent(),
                Value<String> authorUserId = const Value.absent(),
                Value<String> authorName = const Value.absent(),
                Value<String> authorRole = const Value.absent(),
                Value<String> body = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ObservationRowsCompanion(
                id: id,
                patientId: patientId,
                authorUserId: authorUserId,
                authorName: authorName,
                authorRole: authorRole,
                body: body,
                createdAt: createdAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String patientId,
                required String authorUserId,
                required String authorName,
                required String authorRole,
                required String body,
                required DateTime createdAt,
                Value<int> rowid = const Value.absent(),
              }) => ObservationRowsCompanion.insert(
                id: id,
                patientId: patientId,
                authorUserId: authorUserId,
                authorName: authorName,
                authorRole: authorRole,
                body: body,
                createdAt: createdAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ObservationRowsTable, ObservationRow>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $ObservationRowsTable,
                    ObservationRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ObservationRowsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ObservationRowsTable,
      ObservationRow,
      $$ObservationRowsTableFilterComposer,
      $$ObservationRowsTableOrderingComposer,
      $$ObservationRowsTableAnnotationComposer,
      $$ObservationRowsTableCreateCompanionBuilder,
      $$ObservationRowsTableUpdateCompanionBuilder,
      (
        ObservationRow,
        BaseReferences<_$AppDatabase, $ObservationRowsTable, ObservationRow>,
      ),
      ObservationRow,
      PrefetchHooks Function()
    >;
typedef $$AlertRowsTableCreateCompanionBuilder = AlertRowsCompanion Function({
  required String id,
  required String patientId,
  required String type,
  required String state,
  required DateTime createdAt,
  Value<DateTime?> reviewedAt,
  Value<String?> reviewedBy,
  required String supportingDataJson,
  Value<int> rowid,
});
typedef $$AlertRowsTableUpdateCompanionBuilder = AlertRowsCompanion Function({
  Value<String> id,
  Value<String> patientId,
  Value<String> type,
  Value<String> state,
  Value<DateTime> createdAt,
  Value<DateTime?> reviewedAt,
  Value<String?> reviewedBy,
  Value<String> supportingDataJson,
  Value<int> rowid,
});

class $$AlertRowsTableFilterComposer
    extends Composer<_$AppDatabase, $AlertRowsTable> {
  $$AlertRowsTableFilterComposer({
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

  ColumnFilters<String> get patientId => $composableBuilder(
    column: $table.patientId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get state => $composableBuilder(
    column: $table.state,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get reviewedAt => $composableBuilder(
    column: $table.reviewedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get reviewedBy => $composableBuilder(
    column: $table.reviewedBy,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get supportingDataJson => $composableBuilder(
    column: $table.supportingDataJson,
    builder: (column) => ColumnFilters(column),
  );
}

class $$AlertRowsTableOrderingComposer
    extends Composer<_$AppDatabase, $AlertRowsTable> {
  $$AlertRowsTableOrderingComposer({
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

  ColumnOrderings<String> get patientId => $composableBuilder(
    column: $table.patientId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get state => $composableBuilder(
    column: $table.state,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get reviewedAt => $composableBuilder(
    column: $table.reviewedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get reviewedBy => $composableBuilder(
    column: $table.reviewedBy,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get supportingDataJson => $composableBuilder(
    column: $table.supportingDataJson,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$AlertRowsTableAnnotationComposer
    extends Composer<_$AppDatabase, $AlertRowsTable> {
  $$AlertRowsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get patientId =>
      $composableBuilder(column: $table.patientId, builder: (column) => column);

  GeneratedColumn<String> get type =>
      $composableBuilder(column: $table.type, builder: (column) => column);

  GeneratedColumn<String> get state =>
      $composableBuilder(column: $table.state, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get reviewedAt => $composableBuilder(
    column: $table.reviewedAt,
    builder: (column) => column,
  );

  GeneratedColumn<String> get reviewedBy => $composableBuilder(
    column: $table.reviewedBy,
    builder: (column) => column,
  );

  GeneratedColumn<String> get supportingDataJson => $composableBuilder(
    column: $table.supportingDataJson,
    builder: (column) => column,
  );
}

class $$AlertRowsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $AlertRowsTable,
          AlertRow,
          $$AlertRowsTableFilterComposer,
          $$AlertRowsTableOrderingComposer,
          $$AlertRowsTableAnnotationComposer,
          $$AlertRowsTableCreateCompanionBuilder,
          $$AlertRowsTableUpdateCompanionBuilder,
          (AlertRow, BaseReferences<_$AppDatabase, $AlertRowsTable, AlertRow>),
          AlertRow,
          PrefetchHooks Function()
        > {
  $$AlertRowsTableTableManager(_$AppDatabase db, $AlertRowsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AlertRowsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AlertRowsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AlertRowsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> patientId = const Value.absent(),
                Value<String> type = const Value.absent(),
                Value<String> state = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime?> reviewedAt = const Value.absent(),
                Value<String?> reviewedBy = const Value.absent(),
                Value<String> supportingDataJson = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AlertRowsCompanion(
                id: id,
                patientId: patientId,
                type: type,
                state: state,
                createdAt: createdAt,
                reviewedAt: reviewedAt,
                reviewedBy: reviewedBy,
                supportingDataJson: supportingDataJson,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String patientId,
                required String type,
                required String state,
                required DateTime createdAt,
                Value<DateTime?> reviewedAt = const Value.absent(),
                Value<String?> reviewedBy = const Value.absent(),
                required String supportingDataJson,
                Value<int> rowid = const Value.absent(),
              }) => AlertRowsCompanion.insert(
                id: id,
                patientId: patientId,
                type: type,
                state: state,
                createdAt: createdAt,
                reviewedAt: reviewedAt,
                reviewedBy: reviewedBy,
                supportingDataJson: supportingDataJson,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$AlertRowsTable, AlertRow>(table),
                  BaseReferences<_$AppDatabase, $AlertRowsTable, AlertRow>(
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

typedef $$AlertRowsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $AlertRowsTable,
      AlertRow,
      $$AlertRowsTableFilterComposer,
      $$AlertRowsTableOrderingComposer,
      $$AlertRowsTableAnnotationComposer,
      $$AlertRowsTableCreateCompanionBuilder,
      $$AlertRowsTableUpdateCompanionBuilder,
      (AlertRow, BaseReferences<_$AppDatabase, $AlertRowsTable, AlertRow>),
      AlertRow,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$ProfileRowsTableTableManager get profileRows =>
      $$ProfileRowsTableTableManager(_db, _db.profileRows);
  $$PatientRowsTableTableManager get patientRows =>
      $$PatientRowsTableTableManager(_db, _db.patientRows);
  $$PatientAssignmentsTableTableManager get patientAssignments =>
      $$PatientAssignmentsTableTableManager(_db, _db.patientAssignments);
  $$FamilyMemberRowsTableTableManager get familyMemberRows =>
      $$FamilyMemberRowsTableTableManager(_db, _db.familyMemberRows);
  $$ReminiscenceRowsTableTableManager get reminiscenceRows =>
      $$ReminiscenceRowsTableTableManager(_db, _db.reminiscenceRows);
  $$GameSessionRowsTableTableManager get gameSessionRows =>
      $$GameSessionRowsTableTableManager(_db, _db.gameSessionRows);
  $$CareSettingsRowsTableTableManager get careSettingsRows =>
      $$CareSettingsRowsTableTableManager(_db, _db.careSettingsRows);
  $$ObservationRowsTableTableManager get observationRows =>
      $$ObservationRowsTableTableManager(_db, _db.observationRows);
  $$AlertRowsTableTableManager get alertRows =>
      $$AlertRowsTableTableManager(_db, _db.alertRows);
}
