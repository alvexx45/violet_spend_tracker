// dart format width=80
// ignore_for_file: type=lint
part of 'app_database.dart';

class $UsersTable extends Users with TableInfo<$UsersTable, User> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $UsersTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _codeMeta = const VerificationMeta('code');
  @override
  late final GeneratedColumn<int> code = GeneratedColumn<int>(
    'code',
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
  static const VerificationMeta _passwordMeta = const VerificationMeta(
    'password',
  );
  @override
  late final GeneratedColumn<String> password = GeneratedColumn<String>(
    'password',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _onboardingCompletedMeta =
      const VerificationMeta('onboardingCompleted');
  @override
  late final GeneratedColumn<bool> onboardingCompleted = GeneratedColumn<bool>(
    'onboarding_completed',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("onboarding_completed" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [
    code,
    name,
    password,
    onboardingCompleted,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'users';
  @override
  VerificationContext validateIntegrity(
    Insertable<User> instance, {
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
    if (data.containsKey('password')) {
      context.handle(
        _passwordMeta,
        password.isAcceptableOrUnknown(data['password']!, _passwordMeta),
      );
    }
    if (data.containsKey('onboarding_completed')) {
      context.handle(
        _onboardingCompletedMeta,
        onboardingCompleted.isAcceptableOrUnknown(
          data['onboarding_completed']!,
          _onboardingCompletedMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {code};
  @override
  User map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return User(
      code: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}code'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      password: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}password'],
      )!,
      onboardingCompleted: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}onboarding_completed'],
      )!,
    );
  }

  @override
  $UsersTable createAlias(String alias) {
    return $UsersTable(attachedDatabase, alias);
  }
}

class User extends DataClass implements Insertable<User> {
  final int code;
  final String name;

  /// Hash SHA-256 local para bloqueio opcional do aplicativo. String vazia quando desativado.
  final String password;

  /// Indica se o usuário concluiu a configuração inicial (nome e instituições).
  final bool onboardingCompleted;
  const User({
    required this.code,
    required this.name,
    required this.password,
    required this.onboardingCompleted,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['code'] = Variable<int>(code);
    map['name'] = Variable<String>(name);
    map['password'] = Variable<String>(password);
    map['onboarding_completed'] = Variable<bool>(onboardingCompleted);
    return map;
  }

  UsersCompanion toCompanion(bool nullToAbsent) {
    return UsersCompanion(
      code: Value(code),
      name: Value(name),
      password: Value(password),
      onboardingCompleted: Value(onboardingCompleted),
    );
  }

  factory User.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return User(
      code: serializer.fromJson<int>(json['code']),
      name: serializer.fromJson<String>(json['name']),
      password: serializer.fromJson<String>(json['password']),
      onboardingCompleted: serializer.fromJson<bool>(
        json['onboardingCompleted'],
      ),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'code': serializer.toJson<int>(code),
      'name': serializer.toJson<String>(name),
      'password': serializer.toJson<String>(password),
      'onboardingCompleted': serializer.toJson<bool>(onboardingCompleted),
    };
  }

  User copyWith({
    int? code,
    String? name,
    String? password,
    bool? onboardingCompleted,
  }) => User(
    code: code ?? this.code,
    name: name ?? this.name,
    password: password ?? this.password,
    onboardingCompleted: onboardingCompleted ?? this.onboardingCompleted,
  );
  User copyWithCompanion(UsersCompanion data) {
    return User(
      code: data.code.present ? data.code.value : this.code,
      name: data.name.present ? data.name.value : this.name,
      password: data.password.present ? data.password.value : this.password,
      onboardingCompleted: data.onboardingCompleted.present
          ? data.onboardingCompleted.value
          : this.onboardingCompleted,
    );
  }

  @override
  String toString() {
    return (StringBuffer('User(')
          ..write('code: $code, ')
          ..write('name: $name, ')
          ..write('password: $password, ')
          ..write('onboardingCompleted: $onboardingCompleted')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(code, name, password, onboardingCompleted);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is User &&
          other.code == this.code &&
          other.name == this.name &&
          other.password == this.password &&
          other.onboardingCompleted == this.onboardingCompleted);
}

class UsersCompanion extends UpdateCompanion<User> {
  final Value<int> code;
  final Value<String> name;
  final Value<String> password;
  final Value<bool> onboardingCompleted;
  const UsersCompanion({
    this.code = const Value.absent(),
    this.name = const Value.absent(),
    this.password = const Value.absent(),
    this.onboardingCompleted = const Value.absent(),
  });
  UsersCompanion.insert({
    this.code = const Value.absent(),
    required String name,
    this.password = const Value.absent(),
    this.onboardingCompleted = const Value.absent(),
  }) : name = Value(name);
  static Insertable<User> custom({
    Expression<int>? code,
    Expression<String>? name,
    Expression<String>? password,
    Expression<bool>? onboardingCompleted,
  }) {
    return RawValuesInsertable({
      if (code != null) 'code': code,
      if (name != null) 'name': name,
      if (password != null) 'password': password,
      if (onboardingCompleted != null)
        'onboarding_completed': onboardingCompleted,
    });
  }

  UsersCompanion copyWith({
    Value<int>? code,
    Value<String>? name,
    Value<String>? password,
    Value<bool>? onboardingCompleted,
  }) {
    return UsersCompanion(
      code: code ?? this.code,
      name: name ?? this.name,
      password: password ?? this.password,
      onboardingCompleted: onboardingCompleted ?? this.onboardingCompleted,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (code.present) {
      map['code'] = Variable<int>(code.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (password.present) {
      map['password'] = Variable<String>(password.value);
    }
    if (onboardingCompleted.present) {
      map['onboarding_completed'] = Variable<bool>(onboardingCompleted.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('UsersCompanion(')
          ..write('code: $code, ')
          ..write('name: $name, ')
          ..write('password: $password, ')
          ..write('onboardingCompleted: $onboardingCompleted')
          ..write(')'))
        .toString();
  }
}

class $ExpenseCategoriesTable extends ExpenseCategories
    with TableInfo<$ExpenseCategoriesTable, ExpenseCategory> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ExpenseCategoriesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _codeMeta = const VerificationMeta('code');
  @override
  late final GeneratedColumn<int> code = GeneratedColumn<int>(
    'code',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _userCodeMeta = const VerificationMeta(
    'userCode',
  );
  @override
  late final GeneratedColumn<int> userCode = GeneratedColumn<int>(
    'user_code',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES users (code) ON DELETE CASCADE',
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
  static const VerificationMeta _colorHexMeta = const VerificationMeta(
    'colorHex',
  );
  @override
  late final GeneratedColumn<int> colorHex = GeneratedColumn<int>(
    'color_hex',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _isDefaultMeta = const VerificationMeta(
    'isDefault',
  );
  @override
  late final GeneratedColumn<bool> isDefault = GeneratedColumn<bool>(
    'is_default',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_default" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _isCollectionMeta = const VerificationMeta(
    'isCollection',
  );
  @override
  late final GeneratedColumn<bool> isCollection = GeneratedColumn<bool>(
    'is_collection',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_collection" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _isArchivedMeta = const VerificationMeta(
    'isArchived',
  );
  @override
  late final GeneratedColumn<bool> isArchived = GeneratedColumn<bool>(
    'is_archived',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_archived" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _institutionMeta = const VerificationMeta(
    'institution',
  );
  @override
  late final GeneratedColumn<String> institution = GeneratedColumn<String>(
    'institution',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  @override
  List<GeneratedColumn> get $columns => [
    code,
    userCode,
    name,
    colorHex,
    isDefault,
    isCollection,
    isArchived,
    institution,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'expense_categories';
  @override
  VerificationContext validateIntegrity(
    Insertable<ExpenseCategory> instance, {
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
    if (data.containsKey('user_code')) {
      context.handle(
        _userCodeMeta,
        userCode.isAcceptableOrUnknown(data['user_code']!, _userCodeMeta),
      );
    } else if (isInserting) {
      context.missing(_userCodeMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('color_hex')) {
      context.handle(
        _colorHexMeta,
        colorHex.isAcceptableOrUnknown(data['color_hex']!, _colorHexMeta),
      );
    } else if (isInserting) {
      context.missing(_colorHexMeta);
    }
    if (data.containsKey('is_default')) {
      context.handle(
        _isDefaultMeta,
        isDefault.isAcceptableOrUnknown(data['is_default']!, _isDefaultMeta),
      );
    }
    if (data.containsKey('is_collection')) {
      context.handle(
        _isCollectionMeta,
        isCollection.isAcceptableOrUnknown(
          data['is_collection']!,
          _isCollectionMeta,
        ),
      );
    }
    if (data.containsKey('is_archived')) {
      context.handle(
        _isArchivedMeta,
        isArchived.isAcceptableOrUnknown(data['is_archived']!, _isArchivedMeta),
      );
    }
    if (data.containsKey('institution')) {
      context.handle(
        _institutionMeta,
        institution.isAcceptableOrUnknown(
          data['institution']!,
          _institutionMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {code};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {userCode, name},
  ];
  @override
  ExpenseCategory map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ExpenseCategory(
      code: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}code'],
      )!,
      userCode: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}user_code'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      colorHex: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}color_hex'],
      )!,
      isDefault: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_default'],
      )!,
      isCollection: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_collection'],
      )!,
      isArchived: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_archived'],
      )!,
      institution: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}institution'],
      )!,
    );
  }

  @override
  $ExpenseCategoriesTable createAlias(String alias) {
    return $ExpenseCategoriesTable(attachedDatabase, alias);
  }
}

class ExpenseCategory extends DataClass implements Insertable<ExpenseCategory> {
  final int code;
  final int userCode;
  final String name;

  /// Cor ARGB em inteiro (ex.: 0xFFE67E22).
  final int colorHex;
  final bool isDefault;

  /// Quando `true`, esta categoria representa uma Coleção de despesas,
  /// e suas subcategorias representam as categorias exclusivas da coleção.
  final bool isCollection;

  /// Quando `true`, a coleção está arquivada e suas despesas ficam somente leitura.
  final bool isArchived;

  /// Instituição financeira à qual esta coleção está vinculada (vazio para categorias padrão).
  final String institution;
  const ExpenseCategory({
    required this.code,
    required this.userCode,
    required this.name,
    required this.colorHex,
    required this.isDefault,
    required this.isCollection,
    required this.isArchived,
    required this.institution,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['code'] = Variable<int>(code);
    map['user_code'] = Variable<int>(userCode);
    map['name'] = Variable<String>(name);
    map['color_hex'] = Variable<int>(colorHex);
    map['is_default'] = Variable<bool>(isDefault);
    map['is_collection'] = Variable<bool>(isCollection);
    map['is_archived'] = Variable<bool>(isArchived);
    map['institution'] = Variable<String>(institution);
    return map;
  }

  ExpenseCategoriesCompanion toCompanion(bool nullToAbsent) {
    return ExpenseCategoriesCompanion(
      code: Value(code),
      userCode: Value(userCode),
      name: Value(name),
      colorHex: Value(colorHex),
      isDefault: Value(isDefault),
      isCollection: Value(isCollection),
      isArchived: Value(isArchived),
      institution: Value(institution),
    );
  }

  factory ExpenseCategory.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ExpenseCategory(
      code: serializer.fromJson<int>(json['code']),
      userCode: serializer.fromJson<int>(json['userCode']),
      name: serializer.fromJson<String>(json['name']),
      colorHex: serializer.fromJson<int>(json['colorHex']),
      isDefault: serializer.fromJson<bool>(json['isDefault']),
      isCollection: serializer.fromJson<bool>(json['isCollection']),
      isArchived: serializer.fromJson<bool>(json['isArchived']),
      institution: serializer.fromJson<String>(json['institution']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'code': serializer.toJson<int>(code),
      'userCode': serializer.toJson<int>(userCode),
      'name': serializer.toJson<String>(name),
      'colorHex': serializer.toJson<int>(colorHex),
      'isDefault': serializer.toJson<bool>(isDefault),
      'isCollection': serializer.toJson<bool>(isCollection),
      'isArchived': serializer.toJson<bool>(isArchived),
      'institution': serializer.toJson<String>(institution),
    };
  }

  ExpenseCategory copyWith({
    int? code,
    int? userCode,
    String? name,
    int? colorHex,
    bool? isDefault,
    bool? isCollection,
    bool? isArchived,
    String? institution,
  }) => ExpenseCategory(
    code: code ?? this.code,
    userCode: userCode ?? this.userCode,
    name: name ?? this.name,
    colorHex: colorHex ?? this.colorHex,
    isDefault: isDefault ?? this.isDefault,
    isCollection: isCollection ?? this.isCollection,
    isArchived: isArchived ?? this.isArchived,
    institution: institution ?? this.institution,
  );
  ExpenseCategory copyWithCompanion(ExpenseCategoriesCompanion data) {
    return ExpenseCategory(
      code: data.code.present ? data.code.value : this.code,
      userCode: data.userCode.present ? data.userCode.value : this.userCode,
      name: data.name.present ? data.name.value : this.name,
      colorHex: data.colorHex.present ? data.colorHex.value : this.colorHex,
      isDefault: data.isDefault.present ? data.isDefault.value : this.isDefault,
      isCollection: data.isCollection.present
          ? data.isCollection.value
          : this.isCollection,
      isArchived: data.isArchived.present
          ? data.isArchived.value
          : this.isArchived,
      institution: data.institution.present
          ? data.institution.value
          : this.institution,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ExpenseCategory(')
          ..write('code: $code, ')
          ..write('userCode: $userCode, ')
          ..write('name: $name, ')
          ..write('colorHex: $colorHex, ')
          ..write('isDefault: $isDefault, ')
          ..write('isCollection: $isCollection, ')
          ..write('isArchived: $isArchived, ')
          ..write('institution: $institution')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    code,
    userCode,
    name,
    colorHex,
    isDefault,
    isCollection,
    isArchived,
    institution,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ExpenseCategory &&
          other.code == this.code &&
          other.userCode == this.userCode &&
          other.name == this.name &&
          other.colorHex == this.colorHex &&
          other.isDefault == this.isDefault &&
          other.isCollection == this.isCollection &&
          other.isArchived == this.isArchived &&
          other.institution == this.institution);
}

class ExpenseCategoriesCompanion extends UpdateCompanion<ExpenseCategory> {
  final Value<int> code;
  final Value<int> userCode;
  final Value<String> name;
  final Value<int> colorHex;
  final Value<bool> isDefault;
  final Value<bool> isCollection;
  final Value<bool> isArchived;
  final Value<String> institution;
  const ExpenseCategoriesCompanion({
    this.code = const Value.absent(),
    this.userCode = const Value.absent(),
    this.name = const Value.absent(),
    this.colorHex = const Value.absent(),
    this.isDefault = const Value.absent(),
    this.isCollection = const Value.absent(),
    this.isArchived = const Value.absent(),
    this.institution = const Value.absent(),
  });
  ExpenseCategoriesCompanion.insert({
    this.code = const Value.absent(),
    required int userCode,
    required String name,
    required int colorHex,
    this.isDefault = const Value.absent(),
    this.isCollection = const Value.absent(),
    this.isArchived = const Value.absent(),
    this.institution = const Value.absent(),
  }) : userCode = Value(userCode),
       name = Value(name),
       colorHex = Value(colorHex);
  static Insertable<ExpenseCategory> custom({
    Expression<int>? code,
    Expression<int>? userCode,
    Expression<String>? name,
    Expression<int>? colorHex,
    Expression<bool>? isDefault,
    Expression<bool>? isCollection,
    Expression<bool>? isArchived,
    Expression<String>? institution,
  }) {
    return RawValuesInsertable({
      if (code != null) 'code': code,
      if (userCode != null) 'user_code': userCode,
      if (name != null) 'name': name,
      if (colorHex != null) 'color_hex': colorHex,
      if (isDefault != null) 'is_default': isDefault,
      if (isCollection != null) 'is_collection': isCollection,
      if (isArchived != null) 'is_archived': isArchived,
      if (institution != null) 'institution': institution,
    });
  }

  ExpenseCategoriesCompanion copyWith({
    Value<int>? code,
    Value<int>? userCode,
    Value<String>? name,
    Value<int>? colorHex,
    Value<bool>? isDefault,
    Value<bool>? isCollection,
    Value<bool>? isArchived,
    Value<String>? institution,
  }) {
    return ExpenseCategoriesCompanion(
      code: code ?? this.code,
      userCode: userCode ?? this.userCode,
      name: name ?? this.name,
      colorHex: colorHex ?? this.colorHex,
      isDefault: isDefault ?? this.isDefault,
      isCollection: isCollection ?? this.isCollection,
      isArchived: isArchived ?? this.isArchived,
      institution: institution ?? this.institution,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (code.present) {
      map['code'] = Variable<int>(code.value);
    }
    if (userCode.present) {
      map['user_code'] = Variable<int>(userCode.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (colorHex.present) {
      map['color_hex'] = Variable<int>(colorHex.value);
    }
    if (isDefault.present) {
      map['is_default'] = Variable<bool>(isDefault.value);
    }
    if (isCollection.present) {
      map['is_collection'] = Variable<bool>(isCollection.value);
    }
    if (isArchived.present) {
      map['is_archived'] = Variable<bool>(isArchived.value);
    }
    if (institution.present) {
      map['institution'] = Variable<String>(institution.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ExpenseCategoriesCompanion(')
          ..write('code: $code, ')
          ..write('userCode: $userCode, ')
          ..write('name: $name, ')
          ..write('colorHex: $colorHex, ')
          ..write('isDefault: $isDefault, ')
          ..write('isCollection: $isCollection, ')
          ..write('isArchived: $isArchived, ')
          ..write('institution: $institution')
          ..write(')'))
        .toString();
  }
}

class $ExpenseSubcategoriesTable extends ExpenseSubcategories
    with TableInfo<$ExpenseSubcategoriesTable, ExpenseSubcategory> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ExpenseSubcategoriesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _codeMeta = const VerificationMeta('code');
  @override
  late final GeneratedColumn<int> code = GeneratedColumn<int>(
    'code',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _categoryCodeMeta = const VerificationMeta(
    'categoryCode',
  );
  @override
  late final GeneratedColumn<int> categoryCode = GeneratedColumn<int>(
    'category_code',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES expense_categories (code) ON DELETE CASCADE',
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
  List<GeneratedColumn> get $columns => [code, categoryCode, name];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'expense_subcategories';
  @override
  VerificationContext validateIntegrity(
    Insertable<ExpenseSubcategory> instance, {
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
    if (data.containsKey('category_code')) {
      context.handle(
        _categoryCodeMeta,
        categoryCode.isAcceptableOrUnknown(
          data['category_code']!,
          _categoryCodeMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_categoryCodeMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {code};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {categoryCode, name},
  ];
  @override
  ExpenseSubcategory map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ExpenseSubcategory(
      code: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}code'],
      )!,
      categoryCode: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}category_code'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
    );
  }

  @override
  $ExpenseSubcategoriesTable createAlias(String alias) {
    return $ExpenseSubcategoriesTable(attachedDatabase, alias);
  }
}

class ExpenseSubcategory extends DataClass
    implements Insertable<ExpenseSubcategory> {
  final int code;
  final int categoryCode;
  final String name;
  const ExpenseSubcategory({
    required this.code,
    required this.categoryCode,
    required this.name,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['code'] = Variable<int>(code);
    map['category_code'] = Variable<int>(categoryCode);
    map['name'] = Variable<String>(name);
    return map;
  }

  ExpenseSubcategoriesCompanion toCompanion(bool nullToAbsent) {
    return ExpenseSubcategoriesCompanion(
      code: Value(code),
      categoryCode: Value(categoryCode),
      name: Value(name),
    );
  }

  factory ExpenseSubcategory.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ExpenseSubcategory(
      code: serializer.fromJson<int>(json['code']),
      categoryCode: serializer.fromJson<int>(json['categoryCode']),
      name: serializer.fromJson<String>(json['name']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'code': serializer.toJson<int>(code),
      'categoryCode': serializer.toJson<int>(categoryCode),
      'name': serializer.toJson<String>(name),
    };
  }

  ExpenseSubcategory copyWith({int? code, int? categoryCode, String? name}) =>
      ExpenseSubcategory(
        code: code ?? this.code,
        categoryCode: categoryCode ?? this.categoryCode,
        name: name ?? this.name,
      );
  ExpenseSubcategory copyWithCompanion(ExpenseSubcategoriesCompanion data) {
    return ExpenseSubcategory(
      code: data.code.present ? data.code.value : this.code,
      categoryCode: data.categoryCode.present
          ? data.categoryCode.value
          : this.categoryCode,
      name: data.name.present ? data.name.value : this.name,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ExpenseSubcategory(')
          ..write('code: $code, ')
          ..write('categoryCode: $categoryCode, ')
          ..write('name: $name')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(code, categoryCode, name);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ExpenseSubcategory &&
          other.code == this.code &&
          other.categoryCode == this.categoryCode &&
          other.name == this.name);
}

class ExpenseSubcategoriesCompanion
    extends UpdateCompanion<ExpenseSubcategory> {
  final Value<int> code;
  final Value<int> categoryCode;
  final Value<String> name;
  const ExpenseSubcategoriesCompanion({
    this.code = const Value.absent(),
    this.categoryCode = const Value.absent(),
    this.name = const Value.absent(),
  });
  ExpenseSubcategoriesCompanion.insert({
    this.code = const Value.absent(),
    required int categoryCode,
    required String name,
  }) : categoryCode = Value(categoryCode),
       name = Value(name);
  static Insertable<ExpenseSubcategory> custom({
    Expression<int>? code,
    Expression<int>? categoryCode,
    Expression<String>? name,
  }) {
    return RawValuesInsertable({
      if (code != null) 'code': code,
      if (categoryCode != null) 'category_code': categoryCode,
      if (name != null) 'name': name,
    });
  }

  ExpenseSubcategoriesCompanion copyWith({
    Value<int>? code,
    Value<int>? categoryCode,
    Value<String>? name,
  }) {
    return ExpenseSubcategoriesCompanion(
      code: code ?? this.code,
      categoryCode: categoryCode ?? this.categoryCode,
      name: name ?? this.name,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (code.present) {
      map['code'] = Variable<int>(code.value);
    }
    if (categoryCode.present) {
      map['category_code'] = Variable<int>(categoryCode.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ExpenseSubcategoriesCompanion(')
          ..write('code: $code, ')
          ..write('categoryCode: $categoryCode, ')
          ..write('name: $name')
          ..write(')'))
        .toString();
  }
}

class $FinancialInstitutionsTable extends FinancialInstitutions
    with TableInfo<$FinancialInstitutionsTable, FinancialInstitution> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $FinancialInstitutionsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _codeMeta = const VerificationMeta('code');
  @override
  late final GeneratedColumn<int> code = GeneratedColumn<int>(
    'code',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _userCodeMeta = const VerificationMeta(
    'userCode',
  );
  @override
  late final GeneratedColumn<int> userCode = GeneratedColumn<int>(
    'user_code',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES users (code) ON DELETE CASCADE',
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
  static const VerificationMeta _colorHexMeta = const VerificationMeta(
    'colorHex',
  );
  @override
  late final GeneratedColumn<int> colorHex = GeneratedColumn<int>(
    'color_hex',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0xFF546E7A),
  );
  @override
  List<GeneratedColumn> get $columns => [code, userCode, name, colorHex];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'financial_institutions';
  @override
  VerificationContext validateIntegrity(
    Insertable<FinancialInstitution> instance, {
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
    if (data.containsKey('user_code')) {
      context.handle(
        _userCodeMeta,
        userCode.isAcceptableOrUnknown(data['user_code']!, _userCodeMeta),
      );
    } else if (isInserting) {
      context.missing(_userCodeMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('color_hex')) {
      context.handle(
        _colorHexMeta,
        colorHex.isAcceptableOrUnknown(data['color_hex']!, _colorHexMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {code};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {userCode, name},
  ];
  @override
  FinancialInstitution map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return FinancialInstitution(
      code: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}code'],
      )!,
      userCode: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}user_code'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      colorHex: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}color_hex'],
      )!,
    );
  }

  @override
  $FinancialInstitutionsTable createAlias(String alias) {
    return $FinancialInstitutionsTable(attachedDatabase, alias);
  }
}

class FinancialInstitution extends DataClass
    implements Insertable<FinancialInstitution> {
  final int code;
  final int userCode;
  final String name;

  /// Cor única ARGB atribuída à instituição financeira.
  final int colorHex;
  const FinancialInstitution({
    required this.code,
    required this.userCode,
    required this.name,
    required this.colorHex,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['code'] = Variable<int>(code);
    map['user_code'] = Variable<int>(userCode);
    map['name'] = Variable<String>(name);
    map['color_hex'] = Variable<int>(colorHex);
    return map;
  }

  FinancialInstitutionsCompanion toCompanion(bool nullToAbsent) {
    return FinancialInstitutionsCompanion(
      code: Value(code),
      userCode: Value(userCode),
      name: Value(name),
      colorHex: Value(colorHex),
    );
  }

  factory FinancialInstitution.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return FinancialInstitution(
      code: serializer.fromJson<int>(json['code']),
      userCode: serializer.fromJson<int>(json['userCode']),
      name: serializer.fromJson<String>(json['name']),
      colorHex: serializer.fromJson<int>(json['colorHex']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'code': serializer.toJson<int>(code),
      'userCode': serializer.toJson<int>(userCode),
      'name': serializer.toJson<String>(name),
      'colorHex': serializer.toJson<int>(colorHex),
    };
  }

  FinancialInstitution copyWith({
    int? code,
    int? userCode,
    String? name,
    int? colorHex,
  }) => FinancialInstitution(
    code: code ?? this.code,
    userCode: userCode ?? this.userCode,
    name: name ?? this.name,
    colorHex: colorHex ?? this.colorHex,
  );
  FinancialInstitution copyWithCompanion(FinancialInstitutionsCompanion data) {
    return FinancialInstitution(
      code: data.code.present ? data.code.value : this.code,
      userCode: data.userCode.present ? data.userCode.value : this.userCode,
      name: data.name.present ? data.name.value : this.name,
      colorHex: data.colorHex.present ? data.colorHex.value : this.colorHex,
    );
  }

  @override
  String toString() {
    return (StringBuffer('FinancialInstitution(')
          ..write('code: $code, ')
          ..write('userCode: $userCode, ')
          ..write('name: $name, ')
          ..write('colorHex: $colorHex')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(code, userCode, name, colorHex);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is FinancialInstitution &&
          other.code == this.code &&
          other.userCode == this.userCode &&
          other.name == this.name &&
          other.colorHex == this.colorHex);
}

class FinancialInstitutionsCompanion
    extends UpdateCompanion<FinancialInstitution> {
  final Value<int> code;
  final Value<int> userCode;
  final Value<String> name;
  final Value<int> colorHex;
  const FinancialInstitutionsCompanion({
    this.code = const Value.absent(),
    this.userCode = const Value.absent(),
    this.name = const Value.absent(),
    this.colorHex = const Value.absent(),
  });
  FinancialInstitutionsCompanion.insert({
    this.code = const Value.absent(),
    required int userCode,
    required String name,
    this.colorHex = const Value.absent(),
  }) : userCode = Value(userCode),
       name = Value(name);
  static Insertable<FinancialInstitution> custom({
    Expression<int>? code,
    Expression<int>? userCode,
    Expression<String>? name,
    Expression<int>? colorHex,
  }) {
    return RawValuesInsertable({
      if (code != null) 'code': code,
      if (userCode != null) 'user_code': userCode,
      if (name != null) 'name': name,
      if (colorHex != null) 'color_hex': colorHex,
    });
  }

  FinancialInstitutionsCompanion copyWith({
    Value<int>? code,
    Value<int>? userCode,
    Value<String>? name,
    Value<int>? colorHex,
  }) {
    return FinancialInstitutionsCompanion(
      code: code ?? this.code,
      userCode: userCode ?? this.userCode,
      name: name ?? this.name,
      colorHex: colorHex ?? this.colorHex,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (code.present) {
      map['code'] = Variable<int>(code.value);
    }
    if (userCode.present) {
      map['user_code'] = Variable<int>(userCode.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (colorHex.present) {
      map['color_hex'] = Variable<int>(colorHex.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('FinancialInstitutionsCompanion(')
          ..write('code: $code, ')
          ..write('userCode: $userCode, ')
          ..write('name: $name, ')
          ..write('colorHex: $colorHex')
          ..write(')'))
        .toString();
  }
}

class $InvestmentCategoriesTable extends InvestmentCategories
    with TableInfo<$InvestmentCategoriesTable, InvestmentCategory> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $InvestmentCategoriesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _codeMeta = const VerificationMeta('code');
  @override
  late final GeneratedColumn<int> code = GeneratedColumn<int>(
    'code',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _userCodeMeta = const VerificationMeta(
    'userCode',
  );
  @override
  late final GeneratedColumn<int> userCode = GeneratedColumn<int>(
    'user_code',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES users (code) ON DELETE CASCADE',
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
  static const VerificationMeta _colorHexMeta = const VerificationMeta(
    'colorHex',
  );
  @override
  late final GeneratedColumn<int> colorHex = GeneratedColumn<int>(
    'color_hex',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _isDefaultMeta = const VerificationMeta(
    'isDefault',
  );
  @override
  late final GeneratedColumn<bool> isDefault = GeneratedColumn<bool>(
    'is_default',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_default" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [
    code,
    userCode,
    name,
    colorHex,
    isDefault,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'investment_categories';
  @override
  VerificationContext validateIntegrity(
    Insertable<InvestmentCategory> instance, {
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
    if (data.containsKey('user_code')) {
      context.handle(
        _userCodeMeta,
        userCode.isAcceptableOrUnknown(data['user_code']!, _userCodeMeta),
      );
    } else if (isInserting) {
      context.missing(_userCodeMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('color_hex')) {
      context.handle(
        _colorHexMeta,
        colorHex.isAcceptableOrUnknown(data['color_hex']!, _colorHexMeta),
      );
    } else if (isInserting) {
      context.missing(_colorHexMeta);
    }
    if (data.containsKey('is_default')) {
      context.handle(
        _isDefaultMeta,
        isDefault.isAcceptableOrUnknown(data['is_default']!, _isDefaultMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {code};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {userCode, name},
  ];
  @override
  InvestmentCategory map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return InvestmentCategory(
      code: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}code'],
      )!,
      userCode: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}user_code'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      colorHex: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}color_hex'],
      )!,
      isDefault: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_default'],
      )!,
    );
  }

  @override
  $InvestmentCategoriesTable createAlias(String alias) {
    return $InvestmentCategoriesTable(attachedDatabase, alias);
  }
}

class InvestmentCategory extends DataClass
    implements Insertable<InvestmentCategory> {
  final int code;
  final int userCode;
  final String name;

  /// Cor exclusiva ARGB atribuída à categoria de investimento.
  final int colorHex;
  final bool isDefault;
  const InvestmentCategory({
    required this.code,
    required this.userCode,
    required this.name,
    required this.colorHex,
    required this.isDefault,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['code'] = Variable<int>(code);
    map['user_code'] = Variable<int>(userCode);
    map['name'] = Variable<String>(name);
    map['color_hex'] = Variable<int>(colorHex);
    map['is_default'] = Variable<bool>(isDefault);
    return map;
  }

  InvestmentCategoriesCompanion toCompanion(bool nullToAbsent) {
    return InvestmentCategoriesCompanion(
      code: Value(code),
      userCode: Value(userCode),
      name: Value(name),
      colorHex: Value(colorHex),
      isDefault: Value(isDefault),
    );
  }

  factory InvestmentCategory.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return InvestmentCategory(
      code: serializer.fromJson<int>(json['code']),
      userCode: serializer.fromJson<int>(json['userCode']),
      name: serializer.fromJson<String>(json['name']),
      colorHex: serializer.fromJson<int>(json['colorHex']),
      isDefault: serializer.fromJson<bool>(json['isDefault']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'code': serializer.toJson<int>(code),
      'userCode': serializer.toJson<int>(userCode),
      'name': serializer.toJson<String>(name),
      'colorHex': serializer.toJson<int>(colorHex),
      'isDefault': serializer.toJson<bool>(isDefault),
    };
  }

  InvestmentCategory copyWith({
    int? code,
    int? userCode,
    String? name,
    int? colorHex,
    bool? isDefault,
  }) => InvestmentCategory(
    code: code ?? this.code,
    userCode: userCode ?? this.userCode,
    name: name ?? this.name,
    colorHex: colorHex ?? this.colorHex,
    isDefault: isDefault ?? this.isDefault,
  );
  InvestmentCategory copyWithCompanion(InvestmentCategoriesCompanion data) {
    return InvestmentCategory(
      code: data.code.present ? data.code.value : this.code,
      userCode: data.userCode.present ? data.userCode.value : this.userCode,
      name: data.name.present ? data.name.value : this.name,
      colorHex: data.colorHex.present ? data.colorHex.value : this.colorHex,
      isDefault: data.isDefault.present ? data.isDefault.value : this.isDefault,
    );
  }

  @override
  String toString() {
    return (StringBuffer('InvestmentCategory(')
          ..write('code: $code, ')
          ..write('userCode: $userCode, ')
          ..write('name: $name, ')
          ..write('colorHex: $colorHex, ')
          ..write('isDefault: $isDefault')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(code, userCode, name, colorHex, isDefault);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is InvestmentCategory &&
          other.code == this.code &&
          other.userCode == this.userCode &&
          other.name == this.name &&
          other.colorHex == this.colorHex &&
          other.isDefault == this.isDefault);
}

class InvestmentCategoriesCompanion
    extends UpdateCompanion<InvestmentCategory> {
  final Value<int> code;
  final Value<int> userCode;
  final Value<String> name;
  final Value<int> colorHex;
  final Value<bool> isDefault;
  const InvestmentCategoriesCompanion({
    this.code = const Value.absent(),
    this.userCode = const Value.absent(),
    this.name = const Value.absent(),
    this.colorHex = const Value.absent(),
    this.isDefault = const Value.absent(),
  });
  InvestmentCategoriesCompanion.insert({
    this.code = const Value.absent(),
    required int userCode,
    required String name,
    required int colorHex,
    this.isDefault = const Value.absent(),
  }) : userCode = Value(userCode),
       name = Value(name),
       colorHex = Value(colorHex);
  static Insertable<InvestmentCategory> custom({
    Expression<int>? code,
    Expression<int>? userCode,
    Expression<String>? name,
    Expression<int>? colorHex,
    Expression<bool>? isDefault,
  }) {
    return RawValuesInsertable({
      if (code != null) 'code': code,
      if (userCode != null) 'user_code': userCode,
      if (name != null) 'name': name,
      if (colorHex != null) 'color_hex': colorHex,
      if (isDefault != null) 'is_default': isDefault,
    });
  }

  InvestmentCategoriesCompanion copyWith({
    Value<int>? code,
    Value<int>? userCode,
    Value<String>? name,
    Value<int>? colorHex,
    Value<bool>? isDefault,
  }) {
    return InvestmentCategoriesCompanion(
      code: code ?? this.code,
      userCode: userCode ?? this.userCode,
      name: name ?? this.name,
      colorHex: colorHex ?? this.colorHex,
      isDefault: isDefault ?? this.isDefault,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (code.present) {
      map['code'] = Variable<int>(code.value);
    }
    if (userCode.present) {
      map['user_code'] = Variable<int>(userCode.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (colorHex.present) {
      map['color_hex'] = Variable<int>(colorHex.value);
    }
    if (isDefault.present) {
      map['is_default'] = Variable<bool>(isDefault.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('InvestmentCategoriesCompanion(')
          ..write('code: $code, ')
          ..write('userCode: $userCode, ')
          ..write('name: $name, ')
          ..write('colorHex: $colorHex, ')
          ..write('isDefault: $isDefault')
          ..write(')'))
        .toString();
  }
}

class $InvestmentGoalsTable extends InvestmentGoals
    with TableInfo<$InvestmentGoalsTable, InvestmentGoal> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $InvestmentGoalsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _codeMeta = const VerificationMeta('code');
  @override
  late final GeneratedColumn<int> code = GeneratedColumn<int>(
    'code',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _userCodeMeta = const VerificationMeta(
    'userCode',
  );
  @override
  late final GeneratedColumn<int> userCode = GeneratedColumn<int>(
    'user_code',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES users (code) ON DELETE CASCADE',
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
  static const VerificationMeta _targetCentsMeta = const VerificationMeta(
    'targetCents',
  );
  @override
  late final GeneratedColumn<int> targetCents = GeneratedColumn<int>(
    'target_cents',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _iconKeyMeta = const VerificationMeta(
    'iconKey',
  );
  @override
  late final GeneratedColumn<String> iconKey = GeneratedColumn<String>(
    'icon_key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deadlineMeta = const VerificationMeta(
    'deadline',
  );
  @override
  late final GeneratedColumn<DateTime> deadline = GeneratedColumn<DateTime>(
    'deadline',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    code,
    userCode,
    name,
    targetCents,
    iconKey,
    deadline,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'investment_goals';
  @override
  VerificationContext validateIntegrity(
    Insertable<InvestmentGoal> instance, {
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
    if (data.containsKey('user_code')) {
      context.handle(
        _userCodeMeta,
        userCode.isAcceptableOrUnknown(data['user_code']!, _userCodeMeta),
      );
    } else if (isInserting) {
      context.missing(_userCodeMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('target_cents')) {
      context.handle(
        _targetCentsMeta,
        targetCents.isAcceptableOrUnknown(
          data['target_cents']!,
          _targetCentsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_targetCentsMeta);
    }
    if (data.containsKey('icon_key')) {
      context.handle(
        _iconKeyMeta,
        iconKey.isAcceptableOrUnknown(data['icon_key']!, _iconKeyMeta),
      );
    } else if (isInserting) {
      context.missing(_iconKeyMeta);
    }
    if (data.containsKey('deadline')) {
      context.handle(
        _deadlineMeta,
        deadline.isAcceptableOrUnknown(data['deadline']!, _deadlineMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {code};
  @override
  InvestmentGoal map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return InvestmentGoal(
      code: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}code'],
      )!,
      userCode: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}user_code'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      targetCents: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}target_cents'],
      )!,
      iconKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}icon_key'],
      )!,
      deadline: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}deadline'],
      ),
    );
  }

  @override
  $InvestmentGoalsTable createAlias(String alias) {
    return $InvestmentGoalsTable(attachedDatabase, alias);
  }
}

class InvestmentGoal extends DataClass implements Insertable<InvestmentGoal> {
  final int code;
  final int userCode;
  final String name;

  /// Meta monetária armazenada estritamente em centavos.
  final int targetCents;

  /// Chave do ícone personalizado da meta (ex.: house, car, travel, emergency).
  final String iconKey;
  final DateTime? deadline;
  const InvestmentGoal({
    required this.code,
    required this.userCode,
    required this.name,
    required this.targetCents,
    required this.iconKey,
    this.deadline,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['code'] = Variable<int>(code);
    map['user_code'] = Variable<int>(userCode);
    map['name'] = Variable<String>(name);
    map['target_cents'] = Variable<int>(targetCents);
    map['icon_key'] = Variable<String>(iconKey);
    if (!nullToAbsent || deadline != null) {
      map['deadline'] = Variable<DateTime>(deadline);
    }
    return map;
  }

  InvestmentGoalsCompanion toCompanion(bool nullToAbsent) {
    return InvestmentGoalsCompanion(
      code: Value(code),
      userCode: Value(userCode),
      name: Value(name),
      targetCents: Value(targetCents),
      iconKey: Value(iconKey),
      deadline: deadline == null && nullToAbsent
          ? const Value.absent()
          : Value(deadline),
    );
  }

  factory InvestmentGoal.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return InvestmentGoal(
      code: serializer.fromJson<int>(json['code']),
      userCode: serializer.fromJson<int>(json['userCode']),
      name: serializer.fromJson<String>(json['name']),
      targetCents: serializer.fromJson<int>(json['targetCents']),
      iconKey: serializer.fromJson<String>(json['iconKey']),
      deadline: serializer.fromJson<DateTime?>(json['deadline']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'code': serializer.toJson<int>(code),
      'userCode': serializer.toJson<int>(userCode),
      'name': serializer.toJson<String>(name),
      'targetCents': serializer.toJson<int>(targetCents),
      'iconKey': serializer.toJson<String>(iconKey),
      'deadline': serializer.toJson<DateTime?>(deadline),
    };
  }

  InvestmentGoal copyWith({
    int? code,
    int? userCode,
    String? name,
    int? targetCents,
    String? iconKey,
    Value<DateTime?> deadline = const Value.absent(),
  }) => InvestmentGoal(
    code: code ?? this.code,
    userCode: userCode ?? this.userCode,
    name: name ?? this.name,
    targetCents: targetCents ?? this.targetCents,
    iconKey: iconKey ?? this.iconKey,
    deadline: deadline.present ? deadline.value : this.deadline,
  );
  InvestmentGoal copyWithCompanion(InvestmentGoalsCompanion data) {
    return InvestmentGoal(
      code: data.code.present ? data.code.value : this.code,
      userCode: data.userCode.present ? data.userCode.value : this.userCode,
      name: data.name.present ? data.name.value : this.name,
      targetCents: data.targetCents.present
          ? data.targetCents.value
          : this.targetCents,
      iconKey: data.iconKey.present ? data.iconKey.value : this.iconKey,
      deadline: data.deadline.present ? data.deadline.value : this.deadline,
    );
  }

  @override
  String toString() {
    return (StringBuffer('InvestmentGoal(')
          ..write('code: $code, ')
          ..write('userCode: $userCode, ')
          ..write('name: $name, ')
          ..write('targetCents: $targetCents, ')
          ..write('iconKey: $iconKey, ')
          ..write('deadline: $deadline')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(code, userCode, name, targetCents, iconKey, deadline);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is InvestmentGoal &&
          other.code == this.code &&
          other.userCode == this.userCode &&
          other.name == this.name &&
          other.targetCents == this.targetCents &&
          other.iconKey == this.iconKey &&
          other.deadline == this.deadline);
}

class InvestmentGoalsCompanion extends UpdateCompanion<InvestmentGoal> {
  final Value<int> code;
  final Value<int> userCode;
  final Value<String> name;
  final Value<int> targetCents;
  final Value<String> iconKey;
  final Value<DateTime?> deadline;
  const InvestmentGoalsCompanion({
    this.code = const Value.absent(),
    this.userCode = const Value.absent(),
    this.name = const Value.absent(),
    this.targetCents = const Value.absent(),
    this.iconKey = const Value.absent(),
    this.deadline = const Value.absent(),
  });
  InvestmentGoalsCompanion.insert({
    this.code = const Value.absent(),
    required int userCode,
    required String name,
    required int targetCents,
    required String iconKey,
    this.deadline = const Value.absent(),
  }) : userCode = Value(userCode),
       name = Value(name),
       targetCents = Value(targetCents),
       iconKey = Value(iconKey);
  static Insertable<InvestmentGoal> custom({
    Expression<int>? code,
    Expression<int>? userCode,
    Expression<String>? name,
    Expression<int>? targetCents,
    Expression<String>? iconKey,
    Expression<DateTime>? deadline,
  }) {
    return RawValuesInsertable({
      if (code != null) 'code': code,
      if (userCode != null) 'user_code': userCode,
      if (name != null) 'name': name,
      if (targetCents != null) 'target_cents': targetCents,
      if (iconKey != null) 'icon_key': iconKey,
      if (deadline != null) 'deadline': deadline,
    });
  }

  InvestmentGoalsCompanion copyWith({
    Value<int>? code,
    Value<int>? userCode,
    Value<String>? name,
    Value<int>? targetCents,
    Value<String>? iconKey,
    Value<DateTime?>? deadline,
  }) {
    return InvestmentGoalsCompanion(
      code: code ?? this.code,
      userCode: userCode ?? this.userCode,
      name: name ?? this.name,
      targetCents: targetCents ?? this.targetCents,
      iconKey: iconKey ?? this.iconKey,
      deadline: deadline ?? this.deadline,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (code.present) {
      map['code'] = Variable<int>(code.value);
    }
    if (userCode.present) {
      map['user_code'] = Variable<int>(userCode.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (targetCents.present) {
      map['target_cents'] = Variable<int>(targetCents.value);
    }
    if (iconKey.present) {
      map['icon_key'] = Variable<String>(iconKey.value);
    }
    if (deadline.present) {
      map['deadline'] = Variable<DateTime>(deadline.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('InvestmentGoalsCompanion(')
          ..write('code: $code, ')
          ..write('userCode: $userCode, ')
          ..write('name: $name, ')
          ..write('targetCents: $targetCents, ')
          ..write('iconKey: $iconKey, ')
          ..write('deadline: $deadline')
          ..write(')'))
        .toString();
  }
}

class $IncomesTable extends Incomes with TableInfo<$IncomesTable, Income> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $IncomesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _codeMeta = const VerificationMeta('code');
  @override
  late final GeneratedColumn<int> code = GeneratedColumn<int>(
    'code',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _userCodeMeta = const VerificationMeta(
    'userCode',
  );
  @override
  late final GeneratedColumn<int> userCode = GeneratedColumn<int>(
    'user_code',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES users (code) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _valueCentsMeta = const VerificationMeta(
    'valueCents',
  );
  @override
  late final GeneratedColumn<int> valueCents = GeneratedColumn<int>(
    'value_cents',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _institutionMeta = const VerificationMeta(
    'institution',
  );
  @override
  late final GeneratedColumn<String> institution = GeneratedColumn<String>(
    'institution',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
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
  static const VerificationMeta _sourceMeta = const VerificationMeta('source');
  @override
  late final GeneratedColumn<String> source = GeneratedColumn<String>(
    'source',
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
  static const VerificationMeta _colorHexMeta = const VerificationMeta(
    'colorHex',
  );
  @override
  late final GeneratedColumn<int> colorHex = GeneratedColumn<int>(
    'color_hex',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0xFF2E7D32),
  );
  @override
  List<GeneratedColumn> get $columns => [
    code,
    userCode,
    valueCents,
    institution,
    date,
    source,
    type,
    colorHex,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'incomes';
  @override
  VerificationContext validateIntegrity(
    Insertable<Income> instance, {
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
    if (data.containsKey('user_code')) {
      context.handle(
        _userCodeMeta,
        userCode.isAcceptableOrUnknown(data['user_code']!, _userCodeMeta),
      );
    } else if (isInserting) {
      context.missing(_userCodeMeta);
    }
    if (data.containsKey('value_cents')) {
      context.handle(
        _valueCentsMeta,
        valueCents.isAcceptableOrUnknown(data['value_cents']!, _valueCentsMeta),
      );
    } else if (isInserting) {
      context.missing(_valueCentsMeta);
    }
    if (data.containsKey('institution')) {
      context.handle(
        _institutionMeta,
        institution.isAcceptableOrUnknown(
          data['institution']!,
          _institutionMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_institutionMeta);
    }
    if (data.containsKey('date')) {
      context.handle(
        _dateMeta,
        date.isAcceptableOrUnknown(data['date']!, _dateMeta),
      );
    } else if (isInserting) {
      context.missing(_dateMeta);
    }
    if (data.containsKey('source')) {
      context.handle(
        _sourceMeta,
        source.isAcceptableOrUnknown(data['source']!, _sourceMeta),
      );
    } else if (isInserting) {
      context.missing(_sourceMeta);
    }
    if (data.containsKey('type')) {
      context.handle(
        _typeMeta,
        type.isAcceptableOrUnknown(data['type']!, _typeMeta),
      );
    } else if (isInserting) {
      context.missing(_typeMeta);
    }
    if (data.containsKey('color_hex')) {
      context.handle(
        _colorHexMeta,
        colorHex.isAcceptableOrUnknown(data['color_hex']!, _colorHexMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {code};
  @override
  Income map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Income(
      code: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}code'],
      )!,
      userCode: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}user_code'],
      )!,
      valueCents: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}value_cents'],
      )!,
      institution: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}institution'],
      )!,
      date: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}date'],
      )!,
      source: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source'],
      )!,
      type: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}type'],
      )!,
      colorHex: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}color_hex'],
      )!,
    );
  }

  @override
  $IncomesTable createAlias(String alias) {
    return $IncomesTable(attachedDatabase, alias);
  }
}

class Income extends DataClass implements Insertable<Income> {
  final int code;
  final int userCode;

  /// Valor monetário armazenado estritamente em centavos.
  final int valueCents;
  final String institution;
  final DateTime date;
  final String source;
  final String type;

  /// Cor única atribuída à receita/tipo de receita (ARGB).
  final int colorHex;
  const Income({
    required this.code,
    required this.userCode,
    required this.valueCents,
    required this.institution,
    required this.date,
    required this.source,
    required this.type,
    required this.colorHex,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['code'] = Variable<int>(code);
    map['user_code'] = Variable<int>(userCode);
    map['value_cents'] = Variable<int>(valueCents);
    map['institution'] = Variable<String>(institution);
    map['date'] = Variable<DateTime>(date);
    map['source'] = Variable<String>(source);
    map['type'] = Variable<String>(type);
    map['color_hex'] = Variable<int>(colorHex);
    return map;
  }

  IncomesCompanion toCompanion(bool nullToAbsent) {
    return IncomesCompanion(
      code: Value(code),
      userCode: Value(userCode),
      valueCents: Value(valueCents),
      institution: Value(institution),
      date: Value(date),
      source: Value(source),
      type: Value(type),
      colorHex: Value(colorHex),
    );
  }

  factory Income.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Income(
      code: serializer.fromJson<int>(json['code']),
      userCode: serializer.fromJson<int>(json['userCode']),
      valueCents: serializer.fromJson<int>(json['valueCents']),
      institution: serializer.fromJson<String>(json['institution']),
      date: serializer.fromJson<DateTime>(json['date']),
      source: serializer.fromJson<String>(json['source']),
      type: serializer.fromJson<String>(json['type']),
      colorHex: serializer.fromJson<int>(json['colorHex']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'code': serializer.toJson<int>(code),
      'userCode': serializer.toJson<int>(userCode),
      'valueCents': serializer.toJson<int>(valueCents),
      'institution': serializer.toJson<String>(institution),
      'date': serializer.toJson<DateTime>(date),
      'source': serializer.toJson<String>(source),
      'type': serializer.toJson<String>(type),
      'colorHex': serializer.toJson<int>(colorHex),
    };
  }

  Income copyWith({
    int? code,
    int? userCode,
    int? valueCents,
    String? institution,
    DateTime? date,
    String? source,
    String? type,
    int? colorHex,
  }) => Income(
    code: code ?? this.code,
    userCode: userCode ?? this.userCode,
    valueCents: valueCents ?? this.valueCents,
    institution: institution ?? this.institution,
    date: date ?? this.date,
    source: source ?? this.source,
    type: type ?? this.type,
    colorHex: colorHex ?? this.colorHex,
  );
  Income copyWithCompanion(IncomesCompanion data) {
    return Income(
      code: data.code.present ? data.code.value : this.code,
      userCode: data.userCode.present ? data.userCode.value : this.userCode,
      valueCents: data.valueCents.present
          ? data.valueCents.value
          : this.valueCents,
      institution: data.institution.present
          ? data.institution.value
          : this.institution,
      date: data.date.present ? data.date.value : this.date,
      source: data.source.present ? data.source.value : this.source,
      type: data.type.present ? data.type.value : this.type,
      colorHex: data.colorHex.present ? data.colorHex.value : this.colorHex,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Income(')
          ..write('code: $code, ')
          ..write('userCode: $userCode, ')
          ..write('valueCents: $valueCents, ')
          ..write('institution: $institution, ')
          ..write('date: $date, ')
          ..write('source: $source, ')
          ..write('type: $type, ')
          ..write('colorHex: $colorHex')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    code,
    userCode,
    valueCents,
    institution,
    date,
    source,
    type,
    colorHex,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Income &&
          other.code == this.code &&
          other.userCode == this.userCode &&
          other.valueCents == this.valueCents &&
          other.institution == this.institution &&
          other.date == this.date &&
          other.source == this.source &&
          other.type == this.type &&
          other.colorHex == this.colorHex);
}

class IncomesCompanion extends UpdateCompanion<Income> {
  final Value<int> code;
  final Value<int> userCode;
  final Value<int> valueCents;
  final Value<String> institution;
  final Value<DateTime> date;
  final Value<String> source;
  final Value<String> type;
  final Value<int> colorHex;
  const IncomesCompanion({
    this.code = const Value.absent(),
    this.userCode = const Value.absent(),
    this.valueCents = const Value.absent(),
    this.institution = const Value.absent(),
    this.date = const Value.absent(),
    this.source = const Value.absent(),
    this.type = const Value.absent(),
    this.colorHex = const Value.absent(),
  });
  IncomesCompanion.insert({
    this.code = const Value.absent(),
    required int userCode,
    required int valueCents,
    required String institution,
    required DateTime date,
    required String source,
    required String type,
    this.colorHex = const Value.absent(),
  }) : userCode = Value(userCode),
       valueCents = Value(valueCents),
       institution = Value(institution),
       date = Value(date),
       source = Value(source),
       type = Value(type);
  static Insertable<Income> custom({
    Expression<int>? code,
    Expression<int>? userCode,
    Expression<int>? valueCents,
    Expression<String>? institution,
    Expression<DateTime>? date,
    Expression<String>? source,
    Expression<String>? type,
    Expression<int>? colorHex,
  }) {
    return RawValuesInsertable({
      if (code != null) 'code': code,
      if (userCode != null) 'user_code': userCode,
      if (valueCents != null) 'value_cents': valueCents,
      if (institution != null) 'institution': institution,
      if (date != null) 'date': date,
      if (source != null) 'source': source,
      if (type != null) 'type': type,
      if (colorHex != null) 'color_hex': colorHex,
    });
  }

  IncomesCompanion copyWith({
    Value<int>? code,
    Value<int>? userCode,
    Value<int>? valueCents,
    Value<String>? institution,
    Value<DateTime>? date,
    Value<String>? source,
    Value<String>? type,
    Value<int>? colorHex,
  }) {
    return IncomesCompanion(
      code: code ?? this.code,
      userCode: userCode ?? this.userCode,
      valueCents: valueCents ?? this.valueCents,
      institution: institution ?? this.institution,
      date: date ?? this.date,
      source: source ?? this.source,
      type: type ?? this.type,
      colorHex: colorHex ?? this.colorHex,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (code.present) {
      map['code'] = Variable<int>(code.value);
    }
    if (userCode.present) {
      map['user_code'] = Variable<int>(userCode.value);
    }
    if (valueCents.present) {
      map['value_cents'] = Variable<int>(valueCents.value);
    }
    if (institution.present) {
      map['institution'] = Variable<String>(institution.value);
    }
    if (date.present) {
      map['date'] = Variable<DateTime>(date.value);
    }
    if (source.present) {
      map['source'] = Variable<String>(source.value);
    }
    if (type.present) {
      map['type'] = Variable<String>(type.value);
    }
    if (colorHex.present) {
      map['color_hex'] = Variable<int>(colorHex.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('IncomesCompanion(')
          ..write('code: $code, ')
          ..write('userCode: $userCode, ')
          ..write('valueCents: $valueCents, ')
          ..write('institution: $institution, ')
          ..write('date: $date, ')
          ..write('source: $source, ')
          ..write('type: $type, ')
          ..write('colorHex: $colorHex')
          ..write(')'))
        .toString();
  }
}

class $InvestmentsTable extends Investments
    with TableInfo<$InvestmentsTable, Investment> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $InvestmentsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _codeMeta = const VerificationMeta('code');
  @override
  late final GeneratedColumn<int> code = GeneratedColumn<int>(
    'code',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _userCodeMeta = const VerificationMeta(
    'userCode',
  );
  @override
  late final GeneratedColumn<int> userCode = GeneratedColumn<int>(
    'user_code',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES users (code) ON DELETE CASCADE',
    ),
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
  static const VerificationMeta _valueCentsMeta = const VerificationMeta(
    'valueCents',
  );
  @override
  late final GeneratedColumn<int> valueCents = GeneratedColumn<int>(
    'value_cents',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _institutionMeta = const VerificationMeta(
    'institution',
  );
  @override
  late final GeneratedColumn<String> institution = GeneratedColumn<String>(
    'institution',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sourceInstitutionMeta = const VerificationMeta(
    'sourceInstitution',
  );
  @override
  late final GeneratedColumn<String> sourceInstitution =
      GeneratedColumn<String>(
        'source_institution',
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
    requiredDuringInsert: true,
  );
  static const VerificationMeta _colorHexMeta = const VerificationMeta(
    'colorHex',
  );
  @override
  late final GeneratedColumn<int> colorHex = GeneratedColumn<int>(
    'color_hex',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0xFF1565C0),
  );
  @override
  List<GeneratedColumn> get $columns => [
    code,
    userCode,
    type,
    valueCents,
    institution,
    sourceInstitution,
    date,
    colorHex,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'investments';
  @override
  VerificationContext validateIntegrity(
    Insertable<Investment> instance, {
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
    if (data.containsKey('user_code')) {
      context.handle(
        _userCodeMeta,
        userCode.isAcceptableOrUnknown(data['user_code']!, _userCodeMeta),
      );
    } else if (isInserting) {
      context.missing(_userCodeMeta);
    }
    if (data.containsKey('type')) {
      context.handle(
        _typeMeta,
        type.isAcceptableOrUnknown(data['type']!, _typeMeta),
      );
    } else if (isInserting) {
      context.missing(_typeMeta);
    }
    if (data.containsKey('value_cents')) {
      context.handle(
        _valueCentsMeta,
        valueCents.isAcceptableOrUnknown(data['value_cents']!, _valueCentsMeta),
      );
    } else if (isInserting) {
      context.missing(_valueCentsMeta);
    }
    if (data.containsKey('institution')) {
      context.handle(
        _institutionMeta,
        institution.isAcceptableOrUnknown(
          data['institution']!,
          _institutionMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_institutionMeta);
    }
    if (data.containsKey('source_institution')) {
      context.handle(
        _sourceInstitutionMeta,
        sourceInstitution.isAcceptableOrUnknown(
          data['source_institution']!,
          _sourceInstitutionMeta,
        ),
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
    if (data.containsKey('color_hex')) {
      context.handle(
        _colorHexMeta,
        colorHex.isAcceptableOrUnknown(data['color_hex']!, _colorHexMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {code};
  @override
  Investment map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Investment(
      code: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}code'],
      )!,
      userCode: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}user_code'],
      )!,
      type: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}type'],
      )!,
      valueCents: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}value_cents'],
      )!,
      institution: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}institution'],
      )!,
      sourceInstitution: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source_institution'],
      )!,
      date: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}date'],
      )!,
      colorHex: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}color_hex'],
      )!,
    );
  }

  @override
  $InvestmentsTable createAlias(String alias) {
    return $InvestmentsTable(attachedDatabase, alias);
  }
}

class Investment extends DataClass implements Insertable<Investment> {
  final int code;
  final int userCode;
  final String type;

  /// Valor do aporte armazenado estritamente em centavos.
  final int valueCents;
  final String institution;

  /// Instituição de origem de onde saiu o dinheiro para o aporte.
  final String sourceInstitution;
  final DateTime date;

  /// Cor exclusiva atribuída pela categoria de investimento (ARGB).
  final int colorHex;
  const Investment({
    required this.code,
    required this.userCode,
    required this.type,
    required this.valueCents,
    required this.institution,
    required this.sourceInstitution,
    required this.date,
    required this.colorHex,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['code'] = Variable<int>(code);
    map['user_code'] = Variable<int>(userCode);
    map['type'] = Variable<String>(type);
    map['value_cents'] = Variable<int>(valueCents);
    map['institution'] = Variable<String>(institution);
    map['source_institution'] = Variable<String>(sourceInstitution);
    map['date'] = Variable<DateTime>(date);
    map['color_hex'] = Variable<int>(colorHex);
    return map;
  }

  InvestmentsCompanion toCompanion(bool nullToAbsent) {
    return InvestmentsCompanion(
      code: Value(code),
      userCode: Value(userCode),
      type: Value(type),
      valueCents: Value(valueCents),
      institution: Value(institution),
      sourceInstitution: Value(sourceInstitution),
      date: Value(date),
      colorHex: Value(colorHex),
    );
  }

  factory Investment.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Investment(
      code: serializer.fromJson<int>(json['code']),
      userCode: serializer.fromJson<int>(json['userCode']),
      type: serializer.fromJson<String>(json['type']),
      valueCents: serializer.fromJson<int>(json['valueCents']),
      institution: serializer.fromJson<String>(json['institution']),
      sourceInstitution: serializer.fromJson<String>(json['sourceInstitution']),
      date: serializer.fromJson<DateTime>(json['date']),
      colorHex: serializer.fromJson<int>(json['colorHex']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'code': serializer.toJson<int>(code),
      'userCode': serializer.toJson<int>(userCode),
      'type': serializer.toJson<String>(type),
      'valueCents': serializer.toJson<int>(valueCents),
      'institution': serializer.toJson<String>(institution),
      'sourceInstitution': serializer.toJson<String>(sourceInstitution),
      'date': serializer.toJson<DateTime>(date),
      'colorHex': serializer.toJson<int>(colorHex),
    };
  }

  Investment copyWith({
    int? code,
    int? userCode,
    String? type,
    int? valueCents,
    String? institution,
    String? sourceInstitution,
    DateTime? date,
    int? colorHex,
  }) => Investment(
    code: code ?? this.code,
    userCode: userCode ?? this.userCode,
    type: type ?? this.type,
    valueCents: valueCents ?? this.valueCents,
    institution: institution ?? this.institution,
    sourceInstitution: sourceInstitution ?? this.sourceInstitution,
    date: date ?? this.date,
    colorHex: colorHex ?? this.colorHex,
  );
  Investment copyWithCompanion(InvestmentsCompanion data) {
    return Investment(
      code: data.code.present ? data.code.value : this.code,
      userCode: data.userCode.present ? data.userCode.value : this.userCode,
      type: data.type.present ? data.type.value : this.type,
      valueCents: data.valueCents.present
          ? data.valueCents.value
          : this.valueCents,
      institution: data.institution.present
          ? data.institution.value
          : this.institution,
      sourceInstitution: data.sourceInstitution.present
          ? data.sourceInstitution.value
          : this.sourceInstitution,
      date: data.date.present ? data.date.value : this.date,
      colorHex: data.colorHex.present ? data.colorHex.value : this.colorHex,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Investment(')
          ..write('code: $code, ')
          ..write('userCode: $userCode, ')
          ..write('type: $type, ')
          ..write('valueCents: $valueCents, ')
          ..write('institution: $institution, ')
          ..write('sourceInstitution: $sourceInstitution, ')
          ..write('date: $date, ')
          ..write('colorHex: $colorHex')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    code,
    userCode,
    type,
    valueCents,
    institution,
    sourceInstitution,
    date,
    colorHex,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Investment &&
          other.code == this.code &&
          other.userCode == this.userCode &&
          other.type == this.type &&
          other.valueCents == this.valueCents &&
          other.institution == this.institution &&
          other.sourceInstitution == this.sourceInstitution &&
          other.date == this.date &&
          other.colorHex == this.colorHex);
}

class InvestmentsCompanion extends UpdateCompanion<Investment> {
  final Value<int> code;
  final Value<int> userCode;
  final Value<String> type;
  final Value<int> valueCents;
  final Value<String> institution;
  final Value<String> sourceInstitution;
  final Value<DateTime> date;
  final Value<int> colorHex;
  const InvestmentsCompanion({
    this.code = const Value.absent(),
    this.userCode = const Value.absent(),
    this.type = const Value.absent(),
    this.valueCents = const Value.absent(),
    this.institution = const Value.absent(),
    this.sourceInstitution = const Value.absent(),
    this.date = const Value.absent(),
    this.colorHex = const Value.absent(),
  });
  InvestmentsCompanion.insert({
    this.code = const Value.absent(),
    required int userCode,
    required String type,
    required int valueCents,
    required String institution,
    this.sourceInstitution = const Value.absent(),
    required DateTime date,
    this.colorHex = const Value.absent(),
  }) : userCode = Value(userCode),
       type = Value(type),
       valueCents = Value(valueCents),
       institution = Value(institution),
       date = Value(date);
  static Insertable<Investment> custom({
    Expression<int>? code,
    Expression<int>? userCode,
    Expression<String>? type,
    Expression<int>? valueCents,
    Expression<String>? institution,
    Expression<String>? sourceInstitution,
    Expression<DateTime>? date,
    Expression<int>? colorHex,
  }) {
    return RawValuesInsertable({
      if (code != null) 'code': code,
      if (userCode != null) 'user_code': userCode,
      if (type != null) 'type': type,
      if (valueCents != null) 'value_cents': valueCents,
      if (institution != null) 'institution': institution,
      if (sourceInstitution != null) 'source_institution': sourceInstitution,
      if (date != null) 'date': date,
      if (colorHex != null) 'color_hex': colorHex,
    });
  }

  InvestmentsCompanion copyWith({
    Value<int>? code,
    Value<int>? userCode,
    Value<String>? type,
    Value<int>? valueCents,
    Value<String>? institution,
    Value<String>? sourceInstitution,
    Value<DateTime>? date,
    Value<int>? colorHex,
  }) {
    return InvestmentsCompanion(
      code: code ?? this.code,
      userCode: userCode ?? this.userCode,
      type: type ?? this.type,
      valueCents: valueCents ?? this.valueCents,
      institution: institution ?? this.institution,
      sourceInstitution: sourceInstitution ?? this.sourceInstitution,
      date: date ?? this.date,
      colorHex: colorHex ?? this.colorHex,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (code.present) {
      map['code'] = Variable<int>(code.value);
    }
    if (userCode.present) {
      map['user_code'] = Variable<int>(userCode.value);
    }
    if (type.present) {
      map['type'] = Variable<String>(type.value);
    }
    if (valueCents.present) {
      map['value_cents'] = Variable<int>(valueCents.value);
    }
    if (institution.present) {
      map['institution'] = Variable<String>(institution.value);
    }
    if (sourceInstitution.present) {
      map['source_institution'] = Variable<String>(sourceInstitution.value);
    }
    if (date.present) {
      map['date'] = Variable<DateTime>(date.value);
    }
    if (colorHex.present) {
      map['color_hex'] = Variable<int>(colorHex.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('InvestmentsCompanion(')
          ..write('code: $code, ')
          ..write('userCode: $userCode, ')
          ..write('type: $type, ')
          ..write('valueCents: $valueCents, ')
          ..write('institution: $institution, ')
          ..write('sourceInstitution: $sourceInstitution, ')
          ..write('date: $date, ')
          ..write('colorHex: $colorHex')
          ..write(')'))
        .toString();
  }
}

class $CreditCardsTable extends CreditCards
    with TableInfo<$CreditCardsTable, CreditCard> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CreditCardsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _codeMeta = const VerificationMeta('code');
  @override
  late final GeneratedColumn<int> code = GeneratedColumn<int>(
    'code',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _userCodeMeta = const VerificationMeta(
    'userCode',
  );
  @override
  late final GeneratedColumn<int> userCode = GeneratedColumn<int>(
    'user_code',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES users (code) ON DELETE CASCADE',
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
  static const VerificationMeta _institutionMeta = const VerificationMeta(
    'institution',
  );
  @override
  late final GeneratedColumn<String> institution = GeneratedColumn<String>(
    'institution',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _limitCentsMeta = const VerificationMeta(
    'limitCents',
  );
  @override
  late final GeneratedColumn<int> limitCents = GeneratedColumn<int>(
    'limit_cents',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _closingDayMeta = const VerificationMeta(
    'closingDay',
  );
  @override
  late final GeneratedColumn<int> closingDay = GeneratedColumn<int>(
    'closing_day',
    aliasedName,
    false,
    check: () => ComparableExpr(closingDay).isBetweenValues(1, 31),
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _dueDayMeta = const VerificationMeta('dueDay');
  @override
  late final GeneratedColumn<int> dueDay = GeneratedColumn<int>(
    'due_day',
    aliasedName,
    false,
    check: () => ComparableExpr(dueDay).isBetweenValues(1, 31),
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _colorHexMeta = const VerificationMeta(
    'colorHex',
  );
  @override
  late final GeneratedColumn<int> colorHex = GeneratedColumn<int>(
    'color_hex',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0xFFFCECF3),
  );
  @override
  List<GeneratedColumn> get $columns => [
    code,
    userCode,
    name,
    institution,
    limitCents,
    closingDay,
    dueDay,
    colorHex,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'credit_cards';
  @override
  VerificationContext validateIntegrity(
    Insertable<CreditCard> instance, {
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
    if (data.containsKey('user_code')) {
      context.handle(
        _userCodeMeta,
        userCode.isAcceptableOrUnknown(data['user_code']!, _userCodeMeta),
      );
    } else if (isInserting) {
      context.missing(_userCodeMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('institution')) {
      context.handle(
        _institutionMeta,
        institution.isAcceptableOrUnknown(
          data['institution']!,
          _institutionMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_institutionMeta);
    }
    if (data.containsKey('limit_cents')) {
      context.handle(
        _limitCentsMeta,
        limitCents.isAcceptableOrUnknown(data['limit_cents']!, _limitCentsMeta),
      );
    } else if (isInserting) {
      context.missing(_limitCentsMeta);
    }
    if (data.containsKey('closing_day')) {
      context.handle(
        _closingDayMeta,
        closingDay.isAcceptableOrUnknown(data['closing_day']!, _closingDayMeta),
      );
    } else if (isInserting) {
      context.missing(_closingDayMeta);
    }
    if (data.containsKey('due_day')) {
      context.handle(
        _dueDayMeta,
        dueDay.isAcceptableOrUnknown(data['due_day']!, _dueDayMeta),
      );
    } else if (isInserting) {
      context.missing(_dueDayMeta);
    }
    if (data.containsKey('color_hex')) {
      context.handle(
        _colorHexMeta,
        colorHex.isAcceptableOrUnknown(data['color_hex']!, _colorHexMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {code};
  @override
  CreditCard map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CreditCard(
      code: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}code'],
      )!,
      userCode: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}user_code'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      institution: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}institution'],
      )!,
      limitCents: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}limit_cents'],
      )!,
      closingDay: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}closing_day'],
      )!,
      dueDay: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}due_day'],
      )!,
      colorHex: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}color_hex'],
      )!,
    );
  }

  @override
  $CreditCardsTable createAlias(String alias) {
    return $CreditCardsTable(attachedDatabase, alias);
  }
}

class CreditCard extends DataClass implements Insertable<CreditCard> {
  final int code;
  final int userCode;
  final String name;
  final String institution;

  /// Limite total do cartão em centavos.
  final int limitCents;

  /// Dia de fechamento da fatura (1 a 31).
  final int closingDay;

  /// Dia de vencimento da fatura (1 a 31).
  final int dueDay;

  /// Cor exclusiva ARGB atribuída ao cartão de crédito.
  final int colorHex;
  const CreditCard({
    required this.code,
    required this.userCode,
    required this.name,
    required this.institution,
    required this.limitCents,
    required this.closingDay,
    required this.dueDay,
    required this.colorHex,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['code'] = Variable<int>(code);
    map['user_code'] = Variable<int>(userCode);
    map['name'] = Variable<String>(name);
    map['institution'] = Variable<String>(institution);
    map['limit_cents'] = Variable<int>(limitCents);
    map['closing_day'] = Variable<int>(closingDay);
    map['due_day'] = Variable<int>(dueDay);
    map['color_hex'] = Variable<int>(colorHex);
    return map;
  }

  CreditCardsCompanion toCompanion(bool nullToAbsent) {
    return CreditCardsCompanion(
      code: Value(code),
      userCode: Value(userCode),
      name: Value(name),
      institution: Value(institution),
      limitCents: Value(limitCents),
      closingDay: Value(closingDay),
      dueDay: Value(dueDay),
      colorHex: Value(colorHex),
    );
  }

  factory CreditCard.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CreditCard(
      code: serializer.fromJson<int>(json['code']),
      userCode: serializer.fromJson<int>(json['userCode']),
      name: serializer.fromJson<String>(json['name']),
      institution: serializer.fromJson<String>(json['institution']),
      limitCents: serializer.fromJson<int>(json['limitCents']),
      closingDay: serializer.fromJson<int>(json['closingDay']),
      dueDay: serializer.fromJson<int>(json['dueDay']),
      colorHex: serializer.fromJson<int>(json['colorHex']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'code': serializer.toJson<int>(code),
      'userCode': serializer.toJson<int>(userCode),
      'name': serializer.toJson<String>(name),
      'institution': serializer.toJson<String>(institution),
      'limitCents': serializer.toJson<int>(limitCents),
      'closingDay': serializer.toJson<int>(closingDay),
      'dueDay': serializer.toJson<int>(dueDay),
      'colorHex': serializer.toJson<int>(colorHex),
    };
  }

  CreditCard copyWith({
    int? code,
    int? userCode,
    String? name,
    String? institution,
    int? limitCents,
    int? closingDay,
    int? dueDay,
    int? colorHex,
  }) => CreditCard(
    code: code ?? this.code,
    userCode: userCode ?? this.userCode,
    name: name ?? this.name,
    institution: institution ?? this.institution,
    limitCents: limitCents ?? this.limitCents,
    closingDay: closingDay ?? this.closingDay,
    dueDay: dueDay ?? this.dueDay,
    colorHex: colorHex ?? this.colorHex,
  );
  CreditCard copyWithCompanion(CreditCardsCompanion data) {
    return CreditCard(
      code: data.code.present ? data.code.value : this.code,
      userCode: data.userCode.present ? data.userCode.value : this.userCode,
      name: data.name.present ? data.name.value : this.name,
      institution: data.institution.present
          ? data.institution.value
          : this.institution,
      limitCents: data.limitCents.present
          ? data.limitCents.value
          : this.limitCents,
      closingDay: data.closingDay.present
          ? data.closingDay.value
          : this.closingDay,
      dueDay: data.dueDay.present ? data.dueDay.value : this.dueDay,
      colorHex: data.colorHex.present ? data.colorHex.value : this.colorHex,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CreditCard(')
          ..write('code: $code, ')
          ..write('userCode: $userCode, ')
          ..write('name: $name, ')
          ..write('institution: $institution, ')
          ..write('limitCents: $limitCents, ')
          ..write('closingDay: $closingDay, ')
          ..write('dueDay: $dueDay, ')
          ..write('colorHex: $colorHex')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    code,
    userCode,
    name,
    institution,
    limitCents,
    closingDay,
    dueDay,
    colorHex,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CreditCard &&
          other.code == this.code &&
          other.userCode == this.userCode &&
          other.name == this.name &&
          other.institution == this.institution &&
          other.limitCents == this.limitCents &&
          other.closingDay == this.closingDay &&
          other.dueDay == this.dueDay &&
          other.colorHex == this.colorHex);
}

class CreditCardsCompanion extends UpdateCompanion<CreditCard> {
  final Value<int> code;
  final Value<int> userCode;
  final Value<String> name;
  final Value<String> institution;
  final Value<int> limitCents;
  final Value<int> closingDay;
  final Value<int> dueDay;
  final Value<int> colorHex;
  const CreditCardsCompanion({
    this.code = const Value.absent(),
    this.userCode = const Value.absent(),
    this.name = const Value.absent(),
    this.institution = const Value.absent(),
    this.limitCents = const Value.absent(),
    this.closingDay = const Value.absent(),
    this.dueDay = const Value.absent(),
    this.colorHex = const Value.absent(),
  });
  CreditCardsCompanion.insert({
    this.code = const Value.absent(),
    required int userCode,
    required String name,
    required String institution,
    required int limitCents,
    required int closingDay,
    required int dueDay,
    this.colorHex = const Value.absent(),
  }) : userCode = Value(userCode),
       name = Value(name),
       institution = Value(institution),
       limitCents = Value(limitCents),
       closingDay = Value(closingDay),
       dueDay = Value(dueDay);
  static Insertable<CreditCard> custom({
    Expression<int>? code,
    Expression<int>? userCode,
    Expression<String>? name,
    Expression<String>? institution,
    Expression<int>? limitCents,
    Expression<int>? closingDay,
    Expression<int>? dueDay,
    Expression<int>? colorHex,
  }) {
    return RawValuesInsertable({
      if (code != null) 'code': code,
      if (userCode != null) 'user_code': userCode,
      if (name != null) 'name': name,
      if (institution != null) 'institution': institution,
      if (limitCents != null) 'limit_cents': limitCents,
      if (closingDay != null) 'closing_day': closingDay,
      if (dueDay != null) 'due_day': dueDay,
      if (colorHex != null) 'color_hex': colorHex,
    });
  }

  CreditCardsCompanion copyWith({
    Value<int>? code,
    Value<int>? userCode,
    Value<String>? name,
    Value<String>? institution,
    Value<int>? limitCents,
    Value<int>? closingDay,
    Value<int>? dueDay,
    Value<int>? colorHex,
  }) {
    return CreditCardsCompanion(
      code: code ?? this.code,
      userCode: userCode ?? this.userCode,
      name: name ?? this.name,
      institution: institution ?? this.institution,
      limitCents: limitCents ?? this.limitCents,
      closingDay: closingDay ?? this.closingDay,
      dueDay: dueDay ?? this.dueDay,
      colorHex: colorHex ?? this.colorHex,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (code.present) {
      map['code'] = Variable<int>(code.value);
    }
    if (userCode.present) {
      map['user_code'] = Variable<int>(userCode.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (institution.present) {
      map['institution'] = Variable<String>(institution.value);
    }
    if (limitCents.present) {
      map['limit_cents'] = Variable<int>(limitCents.value);
    }
    if (closingDay.present) {
      map['closing_day'] = Variable<int>(closingDay.value);
    }
    if (dueDay.present) {
      map['due_day'] = Variable<int>(dueDay.value);
    }
    if (colorHex.present) {
      map['color_hex'] = Variable<int>(colorHex.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CreditCardsCompanion(')
          ..write('code: $code, ')
          ..write('userCode: $userCode, ')
          ..write('name: $name, ')
          ..write('institution: $institution, ')
          ..write('limitCents: $limitCents, ')
          ..write('closingDay: $closingDay, ')
          ..write('dueDay: $dueDay, ')
          ..write('colorHex: $colorHex')
          ..write(')'))
        .toString();
  }
}

class $InvoicesTable extends Invoices with TableInfo<$InvoicesTable, Invoice> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $InvoicesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _codeMeta = const VerificationMeta('code');
  @override
  late final GeneratedColumn<int> code = GeneratedColumn<int>(
    'code',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _creditCardCodeMeta = const VerificationMeta(
    'creditCardCode',
  );
  @override
  late final GeneratedColumn<int> creditCardCode = GeneratedColumn<int>(
    'credit_card_code',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES credit_cards (code) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _referenceMonthMeta = const VerificationMeta(
    'referenceMonth',
  );
  @override
  late final GeneratedColumn<int> referenceMonth = GeneratedColumn<int>(
    'reference_month',
    aliasedName,
    false,
    check: () => ComparableExpr(referenceMonth).isBetweenValues(1, 12),
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _referenceYearMeta = const VerificationMeta(
    'referenceYear',
  );
  @override
  late final GeneratedColumn<int> referenceYear = GeneratedColumn<int>(
    'reference_year',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<InvoiceStatus, String> status =
      GeneratedColumn<String>(
        'status',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<InvoiceStatus>($InvoicesTable.$converterstatus);
  static const VerificationMeta _paidAtMeta = const VerificationMeta('paidAt');
  @override
  late final GeneratedColumn<DateTime> paidAt = GeneratedColumn<DateTime>(
    'paid_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    code,
    creditCardCode,
    referenceMonth,
    referenceYear,
    status,
    paidAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'invoices';
  @override
  VerificationContext validateIntegrity(
    Insertable<Invoice> instance, {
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
    if (data.containsKey('credit_card_code')) {
      context.handle(
        _creditCardCodeMeta,
        creditCardCode.isAcceptableOrUnknown(
          data['credit_card_code']!,
          _creditCardCodeMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_creditCardCodeMeta);
    }
    if (data.containsKey('reference_month')) {
      context.handle(
        _referenceMonthMeta,
        referenceMonth.isAcceptableOrUnknown(
          data['reference_month']!,
          _referenceMonthMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_referenceMonthMeta);
    }
    if (data.containsKey('reference_year')) {
      context.handle(
        _referenceYearMeta,
        referenceYear.isAcceptableOrUnknown(
          data['reference_year']!,
          _referenceYearMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_referenceYearMeta);
    }
    if (data.containsKey('paid_at')) {
      context.handle(
        _paidAtMeta,
        paidAt.isAcceptableOrUnknown(data['paid_at']!, _paidAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {code};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {creditCardCode, referenceMonth, referenceYear},
  ];
  @override
  Invoice map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Invoice(
      code: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}code'],
      )!,
      creditCardCode: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}credit_card_code'],
      )!,
      referenceMonth: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}reference_month'],
      )!,
      referenceYear: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}reference_year'],
      )!,
      status: $InvoicesTable.$converterstatus.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}status'],
        )!,
      ),
      paidAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}paid_at'],
      ),
    );
  }

  @override
  $InvoicesTable createAlias(String alias) {
    return $InvoicesTable(attachedDatabase, alias);
  }

  static TypeConverter<InvoiceStatus, String> $converterstatus =
      const InvoiceStatusConverter();
}

class Invoice extends DataClass implements Insertable<Invoice> {
  final int code;
  final int creditCardCode;
  final int referenceMonth;
  final int referenceYear;
  final InvoiceStatus status;
  final DateTime? paidAt;
  const Invoice({
    required this.code,
    required this.creditCardCode,
    required this.referenceMonth,
    required this.referenceYear,
    required this.status,
    this.paidAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['code'] = Variable<int>(code);
    map['credit_card_code'] = Variable<int>(creditCardCode);
    map['reference_month'] = Variable<int>(referenceMonth);
    map['reference_year'] = Variable<int>(referenceYear);
    {
      map['status'] = Variable<String>(
        $InvoicesTable.$converterstatus.toSql(status),
      );
    }
    if (!nullToAbsent || paidAt != null) {
      map['paid_at'] = Variable<DateTime>(paidAt);
    }
    return map;
  }

  InvoicesCompanion toCompanion(bool nullToAbsent) {
    return InvoicesCompanion(
      code: Value(code),
      creditCardCode: Value(creditCardCode),
      referenceMonth: Value(referenceMonth),
      referenceYear: Value(referenceYear),
      status: Value(status),
      paidAt: paidAt == null && nullToAbsent
          ? const Value.absent()
          : Value(paidAt),
    );
  }

  factory Invoice.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Invoice(
      code: serializer.fromJson<int>(json['code']),
      creditCardCode: serializer.fromJson<int>(json['creditCardCode']),
      referenceMonth: serializer.fromJson<int>(json['referenceMonth']),
      referenceYear: serializer.fromJson<int>(json['referenceYear']),
      status: serializer.fromJson<InvoiceStatus>(json['status']),
      paidAt: serializer.fromJson<DateTime?>(json['paidAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'code': serializer.toJson<int>(code),
      'creditCardCode': serializer.toJson<int>(creditCardCode),
      'referenceMonth': serializer.toJson<int>(referenceMonth),
      'referenceYear': serializer.toJson<int>(referenceYear),
      'status': serializer.toJson<InvoiceStatus>(status),
      'paidAt': serializer.toJson<DateTime?>(paidAt),
    };
  }

  Invoice copyWith({
    int? code,
    int? creditCardCode,
    int? referenceMonth,
    int? referenceYear,
    InvoiceStatus? status,
    Value<DateTime?> paidAt = const Value.absent(),
  }) => Invoice(
    code: code ?? this.code,
    creditCardCode: creditCardCode ?? this.creditCardCode,
    referenceMonth: referenceMonth ?? this.referenceMonth,
    referenceYear: referenceYear ?? this.referenceYear,
    status: status ?? this.status,
    paidAt: paidAt.present ? paidAt.value : this.paidAt,
  );
  Invoice copyWithCompanion(InvoicesCompanion data) {
    return Invoice(
      code: data.code.present ? data.code.value : this.code,
      creditCardCode: data.creditCardCode.present
          ? data.creditCardCode.value
          : this.creditCardCode,
      referenceMonth: data.referenceMonth.present
          ? data.referenceMonth.value
          : this.referenceMonth,
      referenceYear: data.referenceYear.present
          ? data.referenceYear.value
          : this.referenceYear,
      status: data.status.present ? data.status.value : this.status,
      paidAt: data.paidAt.present ? data.paidAt.value : this.paidAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Invoice(')
          ..write('code: $code, ')
          ..write('creditCardCode: $creditCardCode, ')
          ..write('referenceMonth: $referenceMonth, ')
          ..write('referenceYear: $referenceYear, ')
          ..write('status: $status, ')
          ..write('paidAt: $paidAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    code,
    creditCardCode,
    referenceMonth,
    referenceYear,
    status,
    paidAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Invoice &&
          other.code == this.code &&
          other.creditCardCode == this.creditCardCode &&
          other.referenceMonth == this.referenceMonth &&
          other.referenceYear == this.referenceYear &&
          other.status == this.status &&
          other.paidAt == this.paidAt);
}

class InvoicesCompanion extends UpdateCompanion<Invoice> {
  final Value<int> code;
  final Value<int> creditCardCode;
  final Value<int> referenceMonth;
  final Value<int> referenceYear;
  final Value<InvoiceStatus> status;
  final Value<DateTime?> paidAt;
  const InvoicesCompanion({
    this.code = const Value.absent(),
    this.creditCardCode = const Value.absent(),
    this.referenceMonth = const Value.absent(),
    this.referenceYear = const Value.absent(),
    this.status = const Value.absent(),
    this.paidAt = const Value.absent(),
  });
  InvoicesCompanion.insert({
    this.code = const Value.absent(),
    required int creditCardCode,
    required int referenceMonth,
    required int referenceYear,
    required InvoiceStatus status,
    this.paidAt = const Value.absent(),
  }) : creditCardCode = Value(creditCardCode),
       referenceMonth = Value(referenceMonth),
       referenceYear = Value(referenceYear),
       status = Value(status);
  static Insertable<Invoice> custom({
    Expression<int>? code,
    Expression<int>? creditCardCode,
    Expression<int>? referenceMonth,
    Expression<int>? referenceYear,
    Expression<String>? status,
    Expression<DateTime>? paidAt,
  }) {
    return RawValuesInsertable({
      if (code != null) 'code': code,
      if (creditCardCode != null) 'credit_card_code': creditCardCode,
      if (referenceMonth != null) 'reference_month': referenceMonth,
      if (referenceYear != null) 'reference_year': referenceYear,
      if (status != null) 'status': status,
      if (paidAt != null) 'paid_at': paidAt,
    });
  }

  InvoicesCompanion copyWith({
    Value<int>? code,
    Value<int>? creditCardCode,
    Value<int>? referenceMonth,
    Value<int>? referenceYear,
    Value<InvoiceStatus>? status,
    Value<DateTime?>? paidAt,
  }) {
    return InvoicesCompanion(
      code: code ?? this.code,
      creditCardCode: creditCardCode ?? this.creditCardCode,
      referenceMonth: referenceMonth ?? this.referenceMonth,
      referenceYear: referenceYear ?? this.referenceYear,
      status: status ?? this.status,
      paidAt: paidAt ?? this.paidAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (code.present) {
      map['code'] = Variable<int>(code.value);
    }
    if (creditCardCode.present) {
      map['credit_card_code'] = Variable<int>(creditCardCode.value);
    }
    if (referenceMonth.present) {
      map['reference_month'] = Variable<int>(referenceMonth.value);
    }
    if (referenceYear.present) {
      map['reference_year'] = Variable<int>(referenceYear.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(
        $InvoicesTable.$converterstatus.toSql(status.value),
      );
    }
    if (paidAt.present) {
      map['paid_at'] = Variable<DateTime>(paidAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('InvoicesCompanion(')
          ..write('code: $code, ')
          ..write('creditCardCode: $creditCardCode, ')
          ..write('referenceMonth: $referenceMonth, ')
          ..write('referenceYear: $referenceYear, ')
          ..write('status: $status, ')
          ..write('paidAt: $paidAt')
          ..write(')'))
        .toString();
  }
}

class $ExpensesTable extends Expenses with TableInfo<$ExpensesTable, Expense> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ExpensesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _codeMeta = const VerificationMeta('code');
  @override
  late final GeneratedColumn<int> code = GeneratedColumn<int>(
    'code',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _userCodeMeta = const VerificationMeta(
    'userCode',
  );
  @override
  late final GeneratedColumn<int> userCode = GeneratedColumn<int>(
    'user_code',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES users (code) ON DELETE CASCADE',
    ),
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
  static const VerificationMeta _valueCentsMeta = const VerificationMeta(
    'valueCents',
  );
  @override
  late final GeneratedColumn<int> valueCents = GeneratedColumn<int>(
    'value_cents',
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
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<PaymentMethod, String>
  paymentMethod = GeneratedColumn<String>(
    'payment_method',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  ).withConverter<PaymentMethod>($ExpensesTable.$converterpaymentMethod);
  static const VerificationMeta _invoiceCodeMeta = const VerificationMeta(
    'invoiceCode',
  );
  @override
  late final GeneratedColumn<int> invoiceCode = GeneratedColumn<int>(
    'invoice_code',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES invoices (code) ON DELETE SET NULL',
    ),
  );
  static const VerificationMeta _categoryCodeMeta = const VerificationMeta(
    'categoryCode',
  );
  @override
  late final GeneratedColumn<int> categoryCode = GeneratedColumn<int>(
    'category_code',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES expense_categories (code) ON DELETE SET NULL',
    ),
  );
  static const VerificationMeta _subcategoryCodeMeta = const VerificationMeta(
    'subcategoryCode',
  );
  @override
  late final GeneratedColumn<int> subcategoryCode = GeneratedColumn<int>(
    'subcategory_code',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES expense_subcategories (code) ON DELETE SET NULL',
    ),
  );
  static const VerificationMeta _institutionMeta = const VerificationMeta(
    'institution',
  );
  @override
  late final GeneratedColumn<String> institution = GeneratedColumn<String>(
    'institution',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  @override
  List<GeneratedColumn> get $columns => [
    code,
    userCode,
    type,
    valueCents,
    date,
    paymentMethod,
    invoiceCode,
    categoryCode,
    subcategoryCode,
    institution,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'expenses';
  @override
  VerificationContext validateIntegrity(
    Insertable<Expense> instance, {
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
    if (data.containsKey('user_code')) {
      context.handle(
        _userCodeMeta,
        userCode.isAcceptableOrUnknown(data['user_code']!, _userCodeMeta),
      );
    } else if (isInserting) {
      context.missing(_userCodeMeta);
    }
    if (data.containsKey('type')) {
      context.handle(
        _typeMeta,
        type.isAcceptableOrUnknown(data['type']!, _typeMeta),
      );
    } else if (isInserting) {
      context.missing(_typeMeta);
    }
    if (data.containsKey('value_cents')) {
      context.handle(
        _valueCentsMeta,
        valueCents.isAcceptableOrUnknown(data['value_cents']!, _valueCentsMeta),
      );
    } else if (isInserting) {
      context.missing(_valueCentsMeta);
    }
    if (data.containsKey('date')) {
      context.handle(
        _dateMeta,
        date.isAcceptableOrUnknown(data['date']!, _dateMeta),
      );
    } else if (isInserting) {
      context.missing(_dateMeta);
    }
    if (data.containsKey('invoice_code')) {
      context.handle(
        _invoiceCodeMeta,
        invoiceCode.isAcceptableOrUnknown(
          data['invoice_code']!,
          _invoiceCodeMeta,
        ),
      );
    }
    if (data.containsKey('category_code')) {
      context.handle(
        _categoryCodeMeta,
        categoryCode.isAcceptableOrUnknown(
          data['category_code']!,
          _categoryCodeMeta,
        ),
      );
    }
    if (data.containsKey('subcategory_code')) {
      context.handle(
        _subcategoryCodeMeta,
        subcategoryCode.isAcceptableOrUnknown(
          data['subcategory_code']!,
          _subcategoryCodeMeta,
        ),
      );
    }
    if (data.containsKey('institution')) {
      context.handle(
        _institutionMeta,
        institution.isAcceptableOrUnknown(
          data['institution']!,
          _institutionMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {code};
  @override
  Expense map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Expense(
      code: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}code'],
      )!,
      userCode: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}user_code'],
      )!,
      type: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}type'],
      )!,
      valueCents: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}value_cents'],
      )!,
      date: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}date'],
      )!,
      paymentMethod: $ExpensesTable.$converterpaymentMethod.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}payment_method'],
        )!,
      ),
      invoiceCode: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}invoice_code'],
      ),
      categoryCode: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}category_code'],
      ),
      subcategoryCode: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}subcategory_code'],
      ),
      institution: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}institution'],
      )!,
    );
  }

  @override
  $ExpensesTable createAlias(String alias) {
    return $ExpensesTable(attachedDatabase, alias);
  }

  static TypeConverter<PaymentMethod, String> $converterpaymentMethod =
      const PaymentMethodConverter();
}

class Expense extends DataClass implements Insertable<Expense> {
  final int code;
  final int userCode;

  /// Rótulo textual da despesa (categoria e subcategoria).
  final String type;

  /// Valor da despesa armazenado estritamente em centavos.
  final int valueCents;
  final DateTime date;
  final PaymentMethod paymentMethod;
  final int? invoiceCode;
  final int? categoryCode;
  final int? subcategoryCode;

  /// Instituição financeira de origem da despesa.
  final String institution;
  const Expense({
    required this.code,
    required this.userCode,
    required this.type,
    required this.valueCents,
    required this.date,
    required this.paymentMethod,
    this.invoiceCode,
    this.categoryCode,
    this.subcategoryCode,
    required this.institution,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['code'] = Variable<int>(code);
    map['user_code'] = Variable<int>(userCode);
    map['type'] = Variable<String>(type);
    map['value_cents'] = Variable<int>(valueCents);
    map['date'] = Variable<DateTime>(date);
    {
      map['payment_method'] = Variable<String>(
        $ExpensesTable.$converterpaymentMethod.toSql(paymentMethod),
      );
    }
    if (!nullToAbsent || invoiceCode != null) {
      map['invoice_code'] = Variable<int>(invoiceCode);
    }
    if (!nullToAbsent || categoryCode != null) {
      map['category_code'] = Variable<int>(categoryCode);
    }
    if (!nullToAbsent || subcategoryCode != null) {
      map['subcategory_code'] = Variable<int>(subcategoryCode);
    }
    map['institution'] = Variable<String>(institution);
    return map;
  }

  ExpensesCompanion toCompanion(bool nullToAbsent) {
    return ExpensesCompanion(
      code: Value(code),
      userCode: Value(userCode),
      type: Value(type),
      valueCents: Value(valueCents),
      date: Value(date),
      paymentMethod: Value(paymentMethod),
      invoiceCode: invoiceCode == null && nullToAbsent
          ? const Value.absent()
          : Value(invoiceCode),
      categoryCode: categoryCode == null && nullToAbsent
          ? const Value.absent()
          : Value(categoryCode),
      subcategoryCode: subcategoryCode == null && nullToAbsent
          ? const Value.absent()
          : Value(subcategoryCode),
      institution: Value(institution),
    );
  }

  factory Expense.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Expense(
      code: serializer.fromJson<int>(json['code']),
      userCode: serializer.fromJson<int>(json['userCode']),
      type: serializer.fromJson<String>(json['type']),
      valueCents: serializer.fromJson<int>(json['valueCents']),
      date: serializer.fromJson<DateTime>(json['date']),
      paymentMethod: serializer.fromJson<PaymentMethod>(json['paymentMethod']),
      invoiceCode: serializer.fromJson<int?>(json['invoiceCode']),
      categoryCode: serializer.fromJson<int?>(json['categoryCode']),
      subcategoryCode: serializer.fromJson<int?>(json['subcategoryCode']),
      institution: serializer.fromJson<String>(json['institution']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'code': serializer.toJson<int>(code),
      'userCode': serializer.toJson<int>(userCode),
      'type': serializer.toJson<String>(type),
      'valueCents': serializer.toJson<int>(valueCents),
      'date': serializer.toJson<DateTime>(date),
      'paymentMethod': serializer.toJson<PaymentMethod>(paymentMethod),
      'invoiceCode': serializer.toJson<int?>(invoiceCode),
      'categoryCode': serializer.toJson<int?>(categoryCode),
      'subcategoryCode': serializer.toJson<int?>(subcategoryCode),
      'institution': serializer.toJson<String>(institution),
    };
  }

  Expense copyWith({
    int? code,
    int? userCode,
    String? type,
    int? valueCents,
    DateTime? date,
    PaymentMethod? paymentMethod,
    Value<int?> invoiceCode = const Value.absent(),
    Value<int?> categoryCode = const Value.absent(),
    Value<int?> subcategoryCode = const Value.absent(),
    String? institution,
  }) => Expense(
    code: code ?? this.code,
    userCode: userCode ?? this.userCode,
    type: type ?? this.type,
    valueCents: valueCents ?? this.valueCents,
    date: date ?? this.date,
    paymentMethod: paymentMethod ?? this.paymentMethod,
    invoiceCode: invoiceCode.present ? invoiceCode.value : this.invoiceCode,
    categoryCode: categoryCode.present ? categoryCode.value : this.categoryCode,
    subcategoryCode: subcategoryCode.present
        ? subcategoryCode.value
        : this.subcategoryCode,
    institution: institution ?? this.institution,
  );
  Expense copyWithCompanion(ExpensesCompanion data) {
    return Expense(
      code: data.code.present ? data.code.value : this.code,
      userCode: data.userCode.present ? data.userCode.value : this.userCode,
      type: data.type.present ? data.type.value : this.type,
      valueCents: data.valueCents.present
          ? data.valueCents.value
          : this.valueCents,
      date: data.date.present ? data.date.value : this.date,
      paymentMethod: data.paymentMethod.present
          ? data.paymentMethod.value
          : this.paymentMethod,
      invoiceCode: data.invoiceCode.present
          ? data.invoiceCode.value
          : this.invoiceCode,
      categoryCode: data.categoryCode.present
          ? data.categoryCode.value
          : this.categoryCode,
      subcategoryCode: data.subcategoryCode.present
          ? data.subcategoryCode.value
          : this.subcategoryCode,
      institution: data.institution.present
          ? data.institution.value
          : this.institution,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Expense(')
          ..write('code: $code, ')
          ..write('userCode: $userCode, ')
          ..write('type: $type, ')
          ..write('valueCents: $valueCents, ')
          ..write('date: $date, ')
          ..write('paymentMethod: $paymentMethod, ')
          ..write('invoiceCode: $invoiceCode, ')
          ..write('categoryCode: $categoryCode, ')
          ..write('subcategoryCode: $subcategoryCode, ')
          ..write('institution: $institution')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    code,
    userCode,
    type,
    valueCents,
    date,
    paymentMethod,
    invoiceCode,
    categoryCode,
    subcategoryCode,
    institution,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Expense &&
          other.code == this.code &&
          other.userCode == this.userCode &&
          other.type == this.type &&
          other.valueCents == this.valueCents &&
          other.date == this.date &&
          other.paymentMethod == this.paymentMethod &&
          other.invoiceCode == this.invoiceCode &&
          other.categoryCode == this.categoryCode &&
          other.subcategoryCode == this.subcategoryCode &&
          other.institution == this.institution);
}

class ExpensesCompanion extends UpdateCompanion<Expense> {
  final Value<int> code;
  final Value<int> userCode;
  final Value<String> type;
  final Value<int> valueCents;
  final Value<DateTime> date;
  final Value<PaymentMethod> paymentMethod;
  final Value<int?> invoiceCode;
  final Value<int?> categoryCode;
  final Value<int?> subcategoryCode;
  final Value<String> institution;
  const ExpensesCompanion({
    this.code = const Value.absent(),
    this.userCode = const Value.absent(),
    this.type = const Value.absent(),
    this.valueCents = const Value.absent(),
    this.date = const Value.absent(),
    this.paymentMethod = const Value.absent(),
    this.invoiceCode = const Value.absent(),
    this.categoryCode = const Value.absent(),
    this.subcategoryCode = const Value.absent(),
    this.institution = const Value.absent(),
  });
  ExpensesCompanion.insert({
    this.code = const Value.absent(),
    required int userCode,
    required String type,
    required int valueCents,
    required DateTime date,
    required PaymentMethod paymentMethod,
    this.invoiceCode = const Value.absent(),
    this.categoryCode = const Value.absent(),
    this.subcategoryCode = const Value.absent(),
    this.institution = const Value.absent(),
  }) : userCode = Value(userCode),
       type = Value(type),
       valueCents = Value(valueCents),
       date = Value(date),
       paymentMethod = Value(paymentMethod);
  static Insertable<Expense> custom({
    Expression<int>? code,
    Expression<int>? userCode,
    Expression<String>? type,
    Expression<int>? valueCents,
    Expression<DateTime>? date,
    Expression<String>? paymentMethod,
    Expression<int>? invoiceCode,
    Expression<int>? categoryCode,
    Expression<int>? subcategoryCode,
    Expression<String>? institution,
  }) {
    return RawValuesInsertable({
      if (code != null) 'code': code,
      if (userCode != null) 'user_code': userCode,
      if (type != null) 'type': type,
      if (valueCents != null) 'value_cents': valueCents,
      if (date != null) 'date': date,
      if (paymentMethod != null) 'payment_method': paymentMethod,
      if (invoiceCode != null) 'invoice_code': invoiceCode,
      if (categoryCode != null) 'category_code': categoryCode,
      if (subcategoryCode != null) 'subcategory_code': subcategoryCode,
      if (institution != null) 'institution': institution,
    });
  }

  ExpensesCompanion copyWith({
    Value<int>? code,
    Value<int>? userCode,
    Value<String>? type,
    Value<int>? valueCents,
    Value<DateTime>? date,
    Value<PaymentMethod>? paymentMethod,
    Value<int?>? invoiceCode,
    Value<int?>? categoryCode,
    Value<int?>? subcategoryCode,
    Value<String>? institution,
  }) {
    return ExpensesCompanion(
      code: code ?? this.code,
      userCode: userCode ?? this.userCode,
      type: type ?? this.type,
      valueCents: valueCents ?? this.valueCents,
      date: date ?? this.date,
      paymentMethod: paymentMethod ?? this.paymentMethod,
      invoiceCode: invoiceCode ?? this.invoiceCode,
      categoryCode: categoryCode ?? this.categoryCode,
      subcategoryCode: subcategoryCode ?? this.subcategoryCode,
      institution: institution ?? this.institution,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (code.present) {
      map['code'] = Variable<int>(code.value);
    }
    if (userCode.present) {
      map['user_code'] = Variable<int>(userCode.value);
    }
    if (type.present) {
      map['type'] = Variable<String>(type.value);
    }
    if (valueCents.present) {
      map['value_cents'] = Variable<int>(valueCents.value);
    }
    if (date.present) {
      map['date'] = Variable<DateTime>(date.value);
    }
    if (paymentMethod.present) {
      map['payment_method'] = Variable<String>(
        $ExpensesTable.$converterpaymentMethod.toSql(paymentMethod.value),
      );
    }
    if (invoiceCode.present) {
      map['invoice_code'] = Variable<int>(invoiceCode.value);
    }
    if (categoryCode.present) {
      map['category_code'] = Variable<int>(categoryCode.value);
    }
    if (subcategoryCode.present) {
      map['subcategory_code'] = Variable<int>(subcategoryCode.value);
    }
    if (institution.present) {
      map['institution'] = Variable<String>(institution.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ExpensesCompanion(')
          ..write('code: $code, ')
          ..write('userCode: $userCode, ')
          ..write('type: $type, ')
          ..write('valueCents: $valueCents, ')
          ..write('date: $date, ')
          ..write('paymentMethod: $paymentMethod, ')
          ..write('invoiceCode: $invoiceCode, ')
          ..write('categoryCode: $categoryCode, ')
          ..write('subcategoryCode: $subcategoryCode, ')
          ..write('institution: $institution')
          ..write(')'))
        .toString();
  }
}

class $RecurringTransactionsTable extends RecurringTransactions
    with TableInfo<$RecurringTransactionsTable, RecurringTransaction> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $RecurringTransactionsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _codeMeta = const VerificationMeta('code');
  @override
  late final GeneratedColumn<int> code = GeneratedColumn<int>(
    'code',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _userCodeMeta = const VerificationMeta(
    'userCode',
  );
  @override
  late final GeneratedColumn<int> userCode = GeneratedColumn<int>(
    'user_code',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES users (code) ON DELETE CASCADE',
    ),
  );
  @override
  late final GeneratedColumnWithTypeConverter<RecurringKind, String> kind =
      GeneratedColumn<String>(
        'kind',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<RecurringKind>(
        $RecurringTransactionsTable.$converterkind,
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
  static const VerificationMeta _valueCentsMeta = const VerificationMeta(
    'valueCents',
  );
  @override
  late final GeneratedColumn<int> valueCents = GeneratedColumn<int>(
    'value_cents',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _dayOfMonthMeta = const VerificationMeta(
    'dayOfMonth',
  );
  @override
  late final GeneratedColumn<int> dayOfMonth = GeneratedColumn<int>(
    'day_of_month',
    aliasedName,
    false,
    check: () => ComparableExpr(dayOfMonth).isBetweenValues(1, 31),
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nextDueDateMeta = const VerificationMeta(
    'nextDueDate',
  );
  @override
  late final GeneratedColumn<DateTime> nextDueDate = GeneratedColumn<DateTime>(
    'next_due_date',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _activeMeta = const VerificationMeta('active');
  @override
  late final GeneratedColumn<bool> active = GeneratedColumn<bool>(
    'active',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("active" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _categoryCodeMeta = const VerificationMeta(
    'categoryCode',
  );
  @override
  late final GeneratedColumn<int> categoryCode = GeneratedColumn<int>(
    'category_code',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES expense_categories (code) ON DELETE SET NULL',
    ),
  );
  static const VerificationMeta _subcategoryCodeMeta = const VerificationMeta(
    'subcategoryCode',
  );
  @override
  late final GeneratedColumn<int> subcategoryCode = GeneratedColumn<int>(
    'subcategory_code',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES expense_subcategories (code) ON DELETE SET NULL',
    ),
  );
  @override
  late final GeneratedColumnWithTypeConverter<PaymentMethod?, String>
  paymentMethod =
      GeneratedColumn<String>(
        'payment_method',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      ).withConverter<PaymentMethod?>(
        $RecurringTransactionsTable.$converterpaymentMethodn,
      );
  static const VerificationMeta _creditCardCodeMeta = const VerificationMeta(
    'creditCardCode',
  );
  @override
  late final GeneratedColumn<int> creditCardCode = GeneratedColumn<int>(
    'credit_card_code',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES credit_cards (code) ON DELETE SET NULL',
    ),
  );
  static const VerificationMeta _institutionMeta = const VerificationMeta(
    'institution',
  );
  @override
  late final GeneratedColumn<String> institution = GeneratedColumn<String>(
    'institution',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _sourceMeta = const VerificationMeta('source');
  @override
  late final GeneratedColumn<String> source = GeneratedColumn<String>(
    'source',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _incomeTypeMeta = const VerificationMeta(
    'incomeType',
  );
  @override
  late final GeneratedColumn<String> incomeType = GeneratedColumn<String>(
    'income_type',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    code,
    userCode,
    kind,
    title,
    valueCents,
    dayOfMonth,
    nextDueDate,
    active,
    categoryCode,
    subcategoryCode,
    paymentMethod,
    creditCardCode,
    institution,
    source,
    incomeType,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'recurring_transactions';
  @override
  VerificationContext validateIntegrity(
    Insertable<RecurringTransaction> instance, {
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
    if (data.containsKey('user_code')) {
      context.handle(
        _userCodeMeta,
        userCode.isAcceptableOrUnknown(data['user_code']!, _userCodeMeta),
      );
    } else if (isInserting) {
      context.missing(_userCodeMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('value_cents')) {
      context.handle(
        _valueCentsMeta,
        valueCents.isAcceptableOrUnknown(data['value_cents']!, _valueCentsMeta),
      );
    } else if (isInserting) {
      context.missing(_valueCentsMeta);
    }
    if (data.containsKey('day_of_month')) {
      context.handle(
        _dayOfMonthMeta,
        dayOfMonth.isAcceptableOrUnknown(
          data['day_of_month']!,
          _dayOfMonthMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_dayOfMonthMeta);
    }
    if (data.containsKey('next_due_date')) {
      context.handle(
        _nextDueDateMeta,
        nextDueDate.isAcceptableOrUnknown(
          data['next_due_date']!,
          _nextDueDateMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_nextDueDateMeta);
    }
    if (data.containsKey('active')) {
      context.handle(
        _activeMeta,
        active.isAcceptableOrUnknown(data['active']!, _activeMeta),
      );
    }
    if (data.containsKey('category_code')) {
      context.handle(
        _categoryCodeMeta,
        categoryCode.isAcceptableOrUnknown(
          data['category_code']!,
          _categoryCodeMeta,
        ),
      );
    }
    if (data.containsKey('subcategory_code')) {
      context.handle(
        _subcategoryCodeMeta,
        subcategoryCode.isAcceptableOrUnknown(
          data['subcategory_code']!,
          _subcategoryCodeMeta,
        ),
      );
    }
    if (data.containsKey('credit_card_code')) {
      context.handle(
        _creditCardCodeMeta,
        creditCardCode.isAcceptableOrUnknown(
          data['credit_card_code']!,
          _creditCardCodeMeta,
        ),
      );
    }
    if (data.containsKey('institution')) {
      context.handle(
        _institutionMeta,
        institution.isAcceptableOrUnknown(
          data['institution']!,
          _institutionMeta,
        ),
      );
    }
    if (data.containsKey('source')) {
      context.handle(
        _sourceMeta,
        source.isAcceptableOrUnknown(data['source']!, _sourceMeta),
      );
    }
    if (data.containsKey('income_type')) {
      context.handle(
        _incomeTypeMeta,
        incomeType.isAcceptableOrUnknown(data['income_type']!, _incomeTypeMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {code};
  @override
  RecurringTransaction map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return RecurringTransaction(
      code: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}code'],
      )!,
      userCode: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}user_code'],
      )!,
      kind: $RecurringTransactionsTable.$converterkind.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}kind'],
        )!,
      ),
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      valueCents: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}value_cents'],
      )!,
      dayOfMonth: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}day_of_month'],
      )!,
      nextDueDate: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}next_due_date'],
      )!,
      active: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}active'],
      )!,
      categoryCode: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}category_code'],
      ),
      subcategoryCode: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}subcategory_code'],
      ),
      paymentMethod: $RecurringTransactionsTable.$converterpaymentMethodn
          .fromSql(
            attachedDatabase.typeMapping.read(
              DriftSqlType.string,
              data['${effectivePrefix}payment_method'],
            ),
          ),
      creditCardCode: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}credit_card_code'],
      ),
      institution: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}institution'],
      ),
      source: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source'],
      ),
      incomeType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}income_type'],
      ),
    );
  }

  @override
  $RecurringTransactionsTable createAlias(String alias) {
    return $RecurringTransactionsTable(attachedDatabase, alias);
  }

  static TypeConverter<RecurringKind, String> $converterkind =
      const RecurringKindConverter();
  static TypeConverter<PaymentMethod, String> $converterpaymentMethod =
      const PaymentMethodConverter();
  static TypeConverter<PaymentMethod?, String?> $converterpaymentMethodn =
      NullAwareTypeConverter.wrap($converterpaymentMethod);
}

class RecurringTransaction extends DataClass
    implements Insertable<RecurringTransaction> {
  final int code;
  final int userCode;
  final RecurringKind kind;
  final String title;

  /// Valor previsto em centavos; só altera o saldo após confirmação do usuário.
  final int valueCents;
  final int dayOfMonth;
  final DateTime nextDueDate;
  final bool active;
  final int? categoryCode;
  final int? subcategoryCode;
  final PaymentMethod? paymentMethod;
  final int? creditCardCode;
  final String? institution;
  final String? source;
  final String? incomeType;
  const RecurringTransaction({
    required this.code,
    required this.userCode,
    required this.kind,
    required this.title,
    required this.valueCents,
    required this.dayOfMonth,
    required this.nextDueDate,
    required this.active,
    this.categoryCode,
    this.subcategoryCode,
    this.paymentMethod,
    this.creditCardCode,
    this.institution,
    this.source,
    this.incomeType,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['code'] = Variable<int>(code);
    map['user_code'] = Variable<int>(userCode);
    {
      map['kind'] = Variable<String>(
        $RecurringTransactionsTable.$converterkind.toSql(kind),
      );
    }
    map['title'] = Variable<String>(title);
    map['value_cents'] = Variable<int>(valueCents);
    map['day_of_month'] = Variable<int>(dayOfMonth);
    map['next_due_date'] = Variable<DateTime>(nextDueDate);
    map['active'] = Variable<bool>(active);
    if (!nullToAbsent || categoryCode != null) {
      map['category_code'] = Variable<int>(categoryCode);
    }
    if (!nullToAbsent || subcategoryCode != null) {
      map['subcategory_code'] = Variable<int>(subcategoryCode);
    }
    if (!nullToAbsent || paymentMethod != null) {
      map['payment_method'] = Variable<String>(
        $RecurringTransactionsTable.$converterpaymentMethodn.toSql(
          paymentMethod,
        ),
      );
    }
    if (!nullToAbsent || creditCardCode != null) {
      map['credit_card_code'] = Variable<int>(creditCardCode);
    }
    if (!nullToAbsent || institution != null) {
      map['institution'] = Variable<String>(institution);
    }
    if (!nullToAbsent || source != null) {
      map['source'] = Variable<String>(source);
    }
    if (!nullToAbsent || incomeType != null) {
      map['income_type'] = Variable<String>(incomeType);
    }
    return map;
  }

  RecurringTransactionsCompanion toCompanion(bool nullToAbsent) {
    return RecurringTransactionsCompanion(
      code: Value(code),
      userCode: Value(userCode),
      kind: Value(kind),
      title: Value(title),
      valueCents: Value(valueCents),
      dayOfMonth: Value(dayOfMonth),
      nextDueDate: Value(nextDueDate),
      active: Value(active),
      categoryCode: categoryCode == null && nullToAbsent
          ? const Value.absent()
          : Value(categoryCode),
      subcategoryCode: subcategoryCode == null && nullToAbsent
          ? const Value.absent()
          : Value(subcategoryCode),
      paymentMethod: paymentMethod == null && nullToAbsent
          ? const Value.absent()
          : Value(paymentMethod),
      creditCardCode: creditCardCode == null && nullToAbsent
          ? const Value.absent()
          : Value(creditCardCode),
      institution: institution == null && nullToAbsent
          ? const Value.absent()
          : Value(institution),
      source: source == null && nullToAbsent
          ? const Value.absent()
          : Value(source),
      incomeType: incomeType == null && nullToAbsent
          ? const Value.absent()
          : Value(incomeType),
    );
  }

  factory RecurringTransaction.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return RecurringTransaction(
      code: serializer.fromJson<int>(json['code']),
      userCode: serializer.fromJson<int>(json['userCode']),
      kind: serializer.fromJson<RecurringKind>(json['kind']),
      title: serializer.fromJson<String>(json['title']),
      valueCents: serializer.fromJson<int>(json['valueCents']),
      dayOfMonth: serializer.fromJson<int>(json['dayOfMonth']),
      nextDueDate: serializer.fromJson<DateTime>(json['nextDueDate']),
      active: serializer.fromJson<bool>(json['active']),
      categoryCode: serializer.fromJson<int?>(json['categoryCode']),
      subcategoryCode: serializer.fromJson<int?>(json['subcategoryCode']),
      paymentMethod: serializer.fromJson<PaymentMethod?>(json['paymentMethod']),
      creditCardCode: serializer.fromJson<int?>(json['creditCardCode']),
      institution: serializer.fromJson<String?>(json['institution']),
      source: serializer.fromJson<String?>(json['source']),
      incomeType: serializer.fromJson<String?>(json['incomeType']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'code': serializer.toJson<int>(code),
      'userCode': serializer.toJson<int>(userCode),
      'kind': serializer.toJson<RecurringKind>(kind),
      'title': serializer.toJson<String>(title),
      'valueCents': serializer.toJson<int>(valueCents),
      'dayOfMonth': serializer.toJson<int>(dayOfMonth),
      'nextDueDate': serializer.toJson<DateTime>(nextDueDate),
      'active': serializer.toJson<bool>(active),
      'categoryCode': serializer.toJson<int?>(categoryCode),
      'subcategoryCode': serializer.toJson<int?>(subcategoryCode),
      'paymentMethod': serializer.toJson<PaymentMethod?>(paymentMethod),
      'creditCardCode': serializer.toJson<int?>(creditCardCode),
      'institution': serializer.toJson<String?>(institution),
      'source': serializer.toJson<String?>(source),
      'incomeType': serializer.toJson<String?>(incomeType),
    };
  }

  RecurringTransaction copyWith({
    int? code,
    int? userCode,
    RecurringKind? kind,
    String? title,
    int? valueCents,
    int? dayOfMonth,
    DateTime? nextDueDate,
    bool? active,
    Value<int?> categoryCode = const Value.absent(),
    Value<int?> subcategoryCode = const Value.absent(),
    Value<PaymentMethod?> paymentMethod = const Value.absent(),
    Value<int?> creditCardCode = const Value.absent(),
    Value<String?> institution = const Value.absent(),
    Value<String?> source = const Value.absent(),
    Value<String?> incomeType = const Value.absent(),
  }) => RecurringTransaction(
    code: code ?? this.code,
    userCode: userCode ?? this.userCode,
    kind: kind ?? this.kind,
    title: title ?? this.title,
    valueCents: valueCents ?? this.valueCents,
    dayOfMonth: dayOfMonth ?? this.dayOfMonth,
    nextDueDate: nextDueDate ?? this.nextDueDate,
    active: active ?? this.active,
    categoryCode: categoryCode.present ? categoryCode.value : this.categoryCode,
    subcategoryCode: subcategoryCode.present
        ? subcategoryCode.value
        : this.subcategoryCode,
    paymentMethod: paymentMethod.present
        ? paymentMethod.value
        : this.paymentMethod,
    creditCardCode: creditCardCode.present
        ? creditCardCode.value
        : this.creditCardCode,
    institution: institution.present ? institution.value : this.institution,
    source: source.present ? source.value : this.source,
    incomeType: incomeType.present ? incomeType.value : this.incomeType,
  );
  RecurringTransaction copyWithCompanion(RecurringTransactionsCompanion data) {
    return RecurringTransaction(
      code: data.code.present ? data.code.value : this.code,
      userCode: data.userCode.present ? data.userCode.value : this.userCode,
      kind: data.kind.present ? data.kind.value : this.kind,
      title: data.title.present ? data.title.value : this.title,
      valueCents: data.valueCents.present
          ? data.valueCents.value
          : this.valueCents,
      dayOfMonth: data.dayOfMonth.present
          ? data.dayOfMonth.value
          : this.dayOfMonth,
      nextDueDate: data.nextDueDate.present
          ? data.nextDueDate.value
          : this.nextDueDate,
      active: data.active.present ? data.active.value : this.active,
      categoryCode: data.categoryCode.present
          ? data.categoryCode.value
          : this.categoryCode,
      subcategoryCode: data.subcategoryCode.present
          ? data.subcategoryCode.value
          : this.subcategoryCode,
      paymentMethod: data.paymentMethod.present
          ? data.paymentMethod.value
          : this.paymentMethod,
      creditCardCode: data.creditCardCode.present
          ? data.creditCardCode.value
          : this.creditCardCode,
      institution: data.institution.present
          ? data.institution.value
          : this.institution,
      source: data.source.present ? data.source.value : this.source,
      incomeType: data.incomeType.present
          ? data.incomeType.value
          : this.incomeType,
    );
  }

  @override
  String toString() {
    return (StringBuffer('RecurringTransaction(')
          ..write('code: $code, ')
          ..write('userCode: $userCode, ')
          ..write('kind: $kind, ')
          ..write('title: $title, ')
          ..write('valueCents: $valueCents, ')
          ..write('dayOfMonth: $dayOfMonth, ')
          ..write('nextDueDate: $nextDueDate, ')
          ..write('active: $active, ')
          ..write('categoryCode: $categoryCode, ')
          ..write('subcategoryCode: $subcategoryCode, ')
          ..write('paymentMethod: $paymentMethod, ')
          ..write('creditCardCode: $creditCardCode, ')
          ..write('institution: $institution, ')
          ..write('source: $source, ')
          ..write('incomeType: $incomeType')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    code,
    userCode,
    kind,
    title,
    valueCents,
    dayOfMonth,
    nextDueDate,
    active,
    categoryCode,
    subcategoryCode,
    paymentMethod,
    creditCardCode,
    institution,
    source,
    incomeType,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is RecurringTransaction &&
          other.code == this.code &&
          other.userCode == this.userCode &&
          other.kind == this.kind &&
          other.title == this.title &&
          other.valueCents == this.valueCents &&
          other.dayOfMonth == this.dayOfMonth &&
          other.nextDueDate == this.nextDueDate &&
          other.active == this.active &&
          other.categoryCode == this.categoryCode &&
          other.subcategoryCode == this.subcategoryCode &&
          other.paymentMethod == this.paymentMethod &&
          other.creditCardCode == this.creditCardCode &&
          other.institution == this.institution &&
          other.source == this.source &&
          other.incomeType == this.incomeType);
}

class RecurringTransactionsCompanion
    extends UpdateCompanion<RecurringTransaction> {
  final Value<int> code;
  final Value<int> userCode;
  final Value<RecurringKind> kind;
  final Value<String> title;
  final Value<int> valueCents;
  final Value<int> dayOfMonth;
  final Value<DateTime> nextDueDate;
  final Value<bool> active;
  final Value<int?> categoryCode;
  final Value<int?> subcategoryCode;
  final Value<PaymentMethod?> paymentMethod;
  final Value<int?> creditCardCode;
  final Value<String?> institution;
  final Value<String?> source;
  final Value<String?> incomeType;
  const RecurringTransactionsCompanion({
    this.code = const Value.absent(),
    this.userCode = const Value.absent(),
    this.kind = const Value.absent(),
    this.title = const Value.absent(),
    this.valueCents = const Value.absent(),
    this.dayOfMonth = const Value.absent(),
    this.nextDueDate = const Value.absent(),
    this.active = const Value.absent(),
    this.categoryCode = const Value.absent(),
    this.subcategoryCode = const Value.absent(),
    this.paymentMethod = const Value.absent(),
    this.creditCardCode = const Value.absent(),
    this.institution = const Value.absent(),
    this.source = const Value.absent(),
    this.incomeType = const Value.absent(),
  });
  RecurringTransactionsCompanion.insert({
    this.code = const Value.absent(),
    required int userCode,
    required RecurringKind kind,
    required String title,
    required int valueCents,
    required int dayOfMonth,
    required DateTime nextDueDate,
    this.active = const Value.absent(),
    this.categoryCode = const Value.absent(),
    this.subcategoryCode = const Value.absent(),
    this.paymentMethod = const Value.absent(),
    this.creditCardCode = const Value.absent(),
    this.institution = const Value.absent(),
    this.source = const Value.absent(),
    this.incomeType = const Value.absent(),
  }) : userCode = Value(userCode),
       kind = Value(kind),
       title = Value(title),
       valueCents = Value(valueCents),
       dayOfMonth = Value(dayOfMonth),
       nextDueDate = Value(nextDueDate);
  static Insertable<RecurringTransaction> custom({
    Expression<int>? code,
    Expression<int>? userCode,
    Expression<String>? kind,
    Expression<String>? title,
    Expression<int>? valueCents,
    Expression<int>? dayOfMonth,
    Expression<DateTime>? nextDueDate,
    Expression<bool>? active,
    Expression<int>? categoryCode,
    Expression<int>? subcategoryCode,
    Expression<String>? paymentMethod,
    Expression<int>? creditCardCode,
    Expression<String>? institution,
    Expression<String>? source,
    Expression<String>? incomeType,
  }) {
    return RawValuesInsertable({
      if (code != null) 'code': code,
      if (userCode != null) 'user_code': userCode,
      if (kind != null) 'kind': kind,
      if (title != null) 'title': title,
      if (valueCents != null) 'value_cents': valueCents,
      if (dayOfMonth != null) 'day_of_month': dayOfMonth,
      if (nextDueDate != null) 'next_due_date': nextDueDate,
      if (active != null) 'active': active,
      if (categoryCode != null) 'category_code': categoryCode,
      if (subcategoryCode != null) 'subcategory_code': subcategoryCode,
      if (paymentMethod != null) 'payment_method': paymentMethod,
      if (creditCardCode != null) 'credit_card_code': creditCardCode,
      if (institution != null) 'institution': institution,
      if (source != null) 'source': source,
      if (incomeType != null) 'income_type': incomeType,
    });
  }

  RecurringTransactionsCompanion copyWith({
    Value<int>? code,
    Value<int>? userCode,
    Value<RecurringKind>? kind,
    Value<String>? title,
    Value<int>? valueCents,
    Value<int>? dayOfMonth,
    Value<DateTime>? nextDueDate,
    Value<bool>? active,
    Value<int?>? categoryCode,
    Value<int?>? subcategoryCode,
    Value<PaymentMethod?>? paymentMethod,
    Value<int?>? creditCardCode,
    Value<String?>? institution,
    Value<String?>? source,
    Value<String?>? incomeType,
  }) {
    return RecurringTransactionsCompanion(
      code: code ?? this.code,
      userCode: userCode ?? this.userCode,
      kind: kind ?? this.kind,
      title: title ?? this.title,
      valueCents: valueCents ?? this.valueCents,
      dayOfMonth: dayOfMonth ?? this.dayOfMonth,
      nextDueDate: nextDueDate ?? this.nextDueDate,
      active: active ?? this.active,
      categoryCode: categoryCode ?? this.categoryCode,
      subcategoryCode: subcategoryCode ?? this.subcategoryCode,
      paymentMethod: paymentMethod ?? this.paymentMethod,
      creditCardCode: creditCardCode ?? this.creditCardCode,
      institution: institution ?? this.institution,
      source: source ?? this.source,
      incomeType: incomeType ?? this.incomeType,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (code.present) {
      map['code'] = Variable<int>(code.value);
    }
    if (userCode.present) {
      map['user_code'] = Variable<int>(userCode.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(
        $RecurringTransactionsTable.$converterkind.toSql(kind.value),
      );
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (valueCents.present) {
      map['value_cents'] = Variable<int>(valueCents.value);
    }
    if (dayOfMonth.present) {
      map['day_of_month'] = Variable<int>(dayOfMonth.value);
    }
    if (nextDueDate.present) {
      map['next_due_date'] = Variable<DateTime>(nextDueDate.value);
    }
    if (active.present) {
      map['active'] = Variable<bool>(active.value);
    }
    if (categoryCode.present) {
      map['category_code'] = Variable<int>(categoryCode.value);
    }
    if (subcategoryCode.present) {
      map['subcategory_code'] = Variable<int>(subcategoryCode.value);
    }
    if (paymentMethod.present) {
      map['payment_method'] = Variable<String>(
        $RecurringTransactionsTable.$converterpaymentMethodn.toSql(
          paymentMethod.value,
        ),
      );
    }
    if (creditCardCode.present) {
      map['credit_card_code'] = Variable<int>(creditCardCode.value);
    }
    if (institution.present) {
      map['institution'] = Variable<String>(institution.value);
    }
    if (source.present) {
      map['source'] = Variable<String>(source.value);
    }
    if (incomeType.present) {
      map['income_type'] = Variable<String>(incomeType.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('RecurringTransactionsCompanion(')
          ..write('code: $code, ')
          ..write('userCode: $userCode, ')
          ..write('kind: $kind, ')
          ..write('title: $title, ')
          ..write('valueCents: $valueCents, ')
          ..write('dayOfMonth: $dayOfMonth, ')
          ..write('nextDueDate: $nextDueDate, ')
          ..write('active: $active, ')
          ..write('categoryCode: $categoryCode, ')
          ..write('subcategoryCode: $subcategoryCode, ')
          ..write('paymentMethod: $paymentMethod, ')
          ..write('creditCardCode: $creditCardCode, ')
          ..write('institution: $institution, ')
          ..write('source: $source, ')
          ..write('incomeType: $incomeType')
          ..write(')'))
        .toString();
  }
}

class $ScheduledTransactionsTable extends ScheduledTransactions
    with TableInfo<$ScheduledTransactionsTable, ScheduledTransaction> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ScheduledTransactionsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _codeMeta = const VerificationMeta('code');
  @override
  late final GeneratedColumn<int> code = GeneratedColumn<int>(
    'code',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _userCodeMeta = const VerificationMeta(
    'userCode',
  );
  @override
  late final GeneratedColumn<int> userCode = GeneratedColumn<int>(
    'user_code',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES users (code) ON DELETE CASCADE',
    ),
  );
  @override
  late final GeneratedColumnWithTypeConverter<RecurringKind, String> kind =
      GeneratedColumn<String>(
        'kind',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<RecurringKind>(
        $ScheduledTransactionsTable.$converterkind,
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
  static const VerificationMeta _valueCentsMeta = const VerificationMeta(
    'valueCents',
  );
  @override
  late final GeneratedColumn<int> valueCents = GeneratedColumn<int>(
    'value_cents',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _scheduledDateMeta = const VerificationMeta(
    'scheduledDate',
  );
  @override
  late final GeneratedColumn<DateTime> scheduledDate =
      GeneratedColumn<DateTime>(
        'scheduled_date',
        aliasedName,
        false,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _executedMeta = const VerificationMeta(
    'executed',
  );
  @override
  late final GeneratedColumn<bool> executed = GeneratedColumn<bool>(
    'executed',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("executed" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _executedAtMeta = const VerificationMeta(
    'executedAt',
  );
  @override
  late final GeneratedColumn<DateTime> executedAt = GeneratedColumn<DateTime>(
    'executed_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _categoryCodeMeta = const VerificationMeta(
    'categoryCode',
  );
  @override
  late final GeneratedColumn<int> categoryCode = GeneratedColumn<int>(
    'category_code',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES expense_categories (code) ON DELETE SET NULL',
    ),
  );
  static const VerificationMeta _subcategoryCodeMeta = const VerificationMeta(
    'subcategoryCode',
  );
  @override
  late final GeneratedColumn<int> subcategoryCode = GeneratedColumn<int>(
    'subcategory_code',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES expense_subcategories (code) ON DELETE SET NULL',
    ),
  );
  @override
  late final GeneratedColumnWithTypeConverter<PaymentMethod?, String>
  paymentMethod =
      GeneratedColumn<String>(
        'payment_method',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      ).withConverter<PaymentMethod?>(
        $ScheduledTransactionsTable.$converterpaymentMethodn,
      );
  static const VerificationMeta _creditCardCodeMeta = const VerificationMeta(
    'creditCardCode',
  );
  @override
  late final GeneratedColumn<int> creditCardCode = GeneratedColumn<int>(
    'credit_card_code',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES credit_cards (code) ON DELETE SET NULL',
    ),
  );
  static const VerificationMeta _installmentsMeta = const VerificationMeta(
    'installments',
  );
  @override
  late final GeneratedColumn<int> installments = GeneratedColumn<int>(
    'installments',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  static const VerificationMeta _institutionMeta = const VerificationMeta(
    'institution',
  );
  @override
  late final GeneratedColumn<String> institution = GeneratedColumn<String>(
    'institution',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _sourceMeta = const VerificationMeta('source');
  @override
  late final GeneratedColumn<String> source = GeneratedColumn<String>(
    'source',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _incomeTypeMeta = const VerificationMeta(
    'incomeType',
  );
  @override
  late final GeneratedColumn<String> incomeType = GeneratedColumn<String>(
    'income_type',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    code,
    userCode,
    kind,
    title,
    valueCents,
    scheduledDate,
    executed,
    executedAt,
    categoryCode,
    subcategoryCode,
    paymentMethod,
    creditCardCode,
    installments,
    institution,
    source,
    incomeType,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'scheduled_transactions';
  @override
  VerificationContext validateIntegrity(
    Insertable<ScheduledTransaction> instance, {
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
    if (data.containsKey('user_code')) {
      context.handle(
        _userCodeMeta,
        userCode.isAcceptableOrUnknown(data['user_code']!, _userCodeMeta),
      );
    } else if (isInserting) {
      context.missing(_userCodeMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('value_cents')) {
      context.handle(
        _valueCentsMeta,
        valueCents.isAcceptableOrUnknown(data['value_cents']!, _valueCentsMeta),
      );
    } else if (isInserting) {
      context.missing(_valueCentsMeta);
    }
    if (data.containsKey('scheduled_date')) {
      context.handle(
        _scheduledDateMeta,
        scheduledDate.isAcceptableOrUnknown(
          data['scheduled_date']!,
          _scheduledDateMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_scheduledDateMeta);
    }
    if (data.containsKey('executed')) {
      context.handle(
        _executedMeta,
        executed.isAcceptableOrUnknown(data['executed']!, _executedMeta),
      );
    }
    if (data.containsKey('executed_at')) {
      context.handle(
        _executedAtMeta,
        executedAt.isAcceptableOrUnknown(data['executed_at']!, _executedAtMeta),
      );
    }
    if (data.containsKey('category_code')) {
      context.handle(
        _categoryCodeMeta,
        categoryCode.isAcceptableOrUnknown(
          data['category_code']!,
          _categoryCodeMeta,
        ),
      );
    }
    if (data.containsKey('subcategory_code')) {
      context.handle(
        _subcategoryCodeMeta,
        subcategoryCode.isAcceptableOrUnknown(
          data['subcategory_code']!,
          _subcategoryCodeMeta,
        ),
      );
    }
    if (data.containsKey('credit_card_code')) {
      context.handle(
        _creditCardCodeMeta,
        creditCardCode.isAcceptableOrUnknown(
          data['credit_card_code']!,
          _creditCardCodeMeta,
        ),
      );
    }
    if (data.containsKey('installments')) {
      context.handle(
        _installmentsMeta,
        installments.isAcceptableOrUnknown(
          data['installments']!,
          _installmentsMeta,
        ),
      );
    }
    if (data.containsKey('institution')) {
      context.handle(
        _institutionMeta,
        institution.isAcceptableOrUnknown(
          data['institution']!,
          _institutionMeta,
        ),
      );
    }
    if (data.containsKey('source')) {
      context.handle(
        _sourceMeta,
        source.isAcceptableOrUnknown(data['source']!, _sourceMeta),
      );
    }
    if (data.containsKey('income_type')) {
      context.handle(
        _incomeTypeMeta,
        incomeType.isAcceptableOrUnknown(data['income_type']!, _incomeTypeMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {code};
  @override
  ScheduledTransaction map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ScheduledTransaction(
      code: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}code'],
      )!,
      userCode: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}user_code'],
      )!,
      kind: $ScheduledTransactionsTable.$converterkind.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}kind'],
        )!,
      ),
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      valueCents: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}value_cents'],
      )!,
      scheduledDate: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}scheduled_date'],
      )!,
      executed: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}executed'],
      )!,
      executedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}executed_at'],
      ),
      categoryCode: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}category_code'],
      ),
      subcategoryCode: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}subcategory_code'],
      ),
      paymentMethod: $ScheduledTransactionsTable.$converterpaymentMethodn
          .fromSql(
            attachedDatabase.typeMapping.read(
              DriftSqlType.string,
              data['${effectivePrefix}payment_method'],
            ),
          ),
      creditCardCode: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}credit_card_code'],
      ),
      installments: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}installments'],
      )!,
      institution: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}institution'],
      )!,
      source: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source'],
      ),
      incomeType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}income_type'],
      ),
    );
  }

  @override
  $ScheduledTransactionsTable createAlias(String alias) {
    return $ScheduledTransactionsTable(attachedDatabase, alias);
  }

  static TypeConverter<RecurringKind, String> $converterkind =
      const RecurringKindConverter();
  static TypeConverter<PaymentMethod, String> $converterpaymentMethod =
      const PaymentMethodConverter();
  static TypeConverter<PaymentMethod?, String?> $converterpaymentMethodn =
      NullAwareTypeConverter.wrap($converterpaymentMethod);
}

class ScheduledTransaction extends DataClass
    implements Insertable<ScheduledTransaction> {
  final int code;
  final int userCode;

  /// Reutiliza `RecurringKind` (`expense` ou `income`).
  final RecurringKind kind;
  final String title;

  /// Valor programado em centavos; só altera saldo após efetivação.
  final int valueCents;
  final DateTime scheduledDate;
  final bool executed;
  final DateTime? executedAt;
  final int? categoryCode;
  final int? subcategoryCode;
  final PaymentMethod? paymentMethod;
  final int? creditCardCode;
  final int installments;
  final String institution;
  final String? source;
  final String? incomeType;
  const ScheduledTransaction({
    required this.code,
    required this.userCode,
    required this.kind,
    required this.title,
    required this.valueCents,
    required this.scheduledDate,
    required this.executed,
    this.executedAt,
    this.categoryCode,
    this.subcategoryCode,
    this.paymentMethod,
    this.creditCardCode,
    required this.installments,
    required this.institution,
    this.source,
    this.incomeType,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['code'] = Variable<int>(code);
    map['user_code'] = Variable<int>(userCode);
    {
      map['kind'] = Variable<String>(
        $ScheduledTransactionsTable.$converterkind.toSql(kind),
      );
    }
    map['title'] = Variable<String>(title);
    map['value_cents'] = Variable<int>(valueCents);
    map['scheduled_date'] = Variable<DateTime>(scheduledDate);
    map['executed'] = Variable<bool>(executed);
    if (!nullToAbsent || executedAt != null) {
      map['executed_at'] = Variable<DateTime>(executedAt);
    }
    if (!nullToAbsent || categoryCode != null) {
      map['category_code'] = Variable<int>(categoryCode);
    }
    if (!nullToAbsent || subcategoryCode != null) {
      map['subcategory_code'] = Variable<int>(subcategoryCode);
    }
    if (!nullToAbsent || paymentMethod != null) {
      map['payment_method'] = Variable<String>(
        $ScheduledTransactionsTable.$converterpaymentMethodn.toSql(
          paymentMethod,
        ),
      );
    }
    if (!nullToAbsent || creditCardCode != null) {
      map['credit_card_code'] = Variable<int>(creditCardCode);
    }
    map['installments'] = Variable<int>(installments);
    map['institution'] = Variable<String>(institution);
    if (!nullToAbsent || source != null) {
      map['source'] = Variable<String>(source);
    }
    if (!nullToAbsent || incomeType != null) {
      map['income_type'] = Variable<String>(incomeType);
    }
    return map;
  }

  ScheduledTransactionsCompanion toCompanion(bool nullToAbsent) {
    return ScheduledTransactionsCompanion(
      code: Value(code),
      userCode: Value(userCode),
      kind: Value(kind),
      title: Value(title),
      valueCents: Value(valueCents),
      scheduledDate: Value(scheduledDate),
      executed: Value(executed),
      executedAt: executedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(executedAt),
      categoryCode: categoryCode == null && nullToAbsent
          ? const Value.absent()
          : Value(categoryCode),
      subcategoryCode: subcategoryCode == null && nullToAbsent
          ? const Value.absent()
          : Value(subcategoryCode),
      paymentMethod: paymentMethod == null && nullToAbsent
          ? const Value.absent()
          : Value(paymentMethod),
      creditCardCode: creditCardCode == null && nullToAbsent
          ? const Value.absent()
          : Value(creditCardCode),
      installments: Value(installments),
      institution: Value(institution),
      source: source == null && nullToAbsent
          ? const Value.absent()
          : Value(source),
      incomeType: incomeType == null && nullToAbsent
          ? const Value.absent()
          : Value(incomeType),
    );
  }

  factory ScheduledTransaction.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ScheduledTransaction(
      code: serializer.fromJson<int>(json['code']),
      userCode: serializer.fromJson<int>(json['userCode']),
      kind: serializer.fromJson<RecurringKind>(json['kind']),
      title: serializer.fromJson<String>(json['title']),
      valueCents: serializer.fromJson<int>(json['valueCents']),
      scheduledDate: serializer.fromJson<DateTime>(json['scheduledDate']),
      executed: serializer.fromJson<bool>(json['executed']),
      executedAt: serializer.fromJson<DateTime?>(json['executedAt']),
      categoryCode: serializer.fromJson<int?>(json['categoryCode']),
      subcategoryCode: serializer.fromJson<int?>(json['subcategoryCode']),
      paymentMethod: serializer.fromJson<PaymentMethod?>(json['paymentMethod']),
      creditCardCode: serializer.fromJson<int?>(json['creditCardCode']),
      installments: serializer.fromJson<int>(json['installments']),
      institution: serializer.fromJson<String>(json['institution']),
      source: serializer.fromJson<String?>(json['source']),
      incomeType: serializer.fromJson<String?>(json['incomeType']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'code': serializer.toJson<int>(code),
      'userCode': serializer.toJson<int>(userCode),
      'kind': serializer.toJson<RecurringKind>(kind),
      'title': serializer.toJson<String>(title),
      'valueCents': serializer.toJson<int>(valueCents),
      'scheduledDate': serializer.toJson<DateTime>(scheduledDate),
      'executed': serializer.toJson<bool>(executed),
      'executedAt': serializer.toJson<DateTime?>(executedAt),
      'categoryCode': serializer.toJson<int?>(categoryCode),
      'subcategoryCode': serializer.toJson<int?>(subcategoryCode),
      'paymentMethod': serializer.toJson<PaymentMethod?>(paymentMethod),
      'creditCardCode': serializer.toJson<int?>(creditCardCode),
      'installments': serializer.toJson<int>(installments),
      'institution': serializer.toJson<String>(institution),
      'source': serializer.toJson<String?>(source),
      'incomeType': serializer.toJson<String?>(incomeType),
    };
  }

  ScheduledTransaction copyWith({
    int? code,
    int? userCode,
    RecurringKind? kind,
    String? title,
    int? valueCents,
    DateTime? scheduledDate,
    bool? executed,
    Value<DateTime?> executedAt = const Value.absent(),
    Value<int?> categoryCode = const Value.absent(),
    Value<int?> subcategoryCode = const Value.absent(),
    Value<PaymentMethod?> paymentMethod = const Value.absent(),
    Value<int?> creditCardCode = const Value.absent(),
    int? installments,
    String? institution,
    Value<String?> source = const Value.absent(),
    Value<String?> incomeType = const Value.absent(),
  }) => ScheduledTransaction(
    code: code ?? this.code,
    userCode: userCode ?? this.userCode,
    kind: kind ?? this.kind,
    title: title ?? this.title,
    valueCents: valueCents ?? this.valueCents,
    scheduledDate: scheduledDate ?? this.scheduledDate,
    executed: executed ?? this.executed,
    executedAt: executedAt.present ? executedAt.value : this.executedAt,
    categoryCode: categoryCode.present ? categoryCode.value : this.categoryCode,
    subcategoryCode: subcategoryCode.present
        ? subcategoryCode.value
        : this.subcategoryCode,
    paymentMethod: paymentMethod.present
        ? paymentMethod.value
        : this.paymentMethod,
    creditCardCode: creditCardCode.present
        ? creditCardCode.value
        : this.creditCardCode,
    installments: installments ?? this.installments,
    institution: institution ?? this.institution,
    source: source.present ? source.value : this.source,
    incomeType: incomeType.present ? incomeType.value : this.incomeType,
  );
  ScheduledTransaction copyWithCompanion(ScheduledTransactionsCompanion data) {
    return ScheduledTransaction(
      code: data.code.present ? data.code.value : this.code,
      userCode: data.userCode.present ? data.userCode.value : this.userCode,
      kind: data.kind.present ? data.kind.value : this.kind,
      title: data.title.present ? data.title.value : this.title,
      valueCents: data.valueCents.present
          ? data.valueCents.value
          : this.valueCents,
      scheduledDate: data.scheduledDate.present
          ? data.scheduledDate.value
          : this.scheduledDate,
      executed: data.executed.present ? data.executed.value : this.executed,
      executedAt: data.executedAt.present
          ? data.executedAt.value
          : this.executedAt,
      categoryCode: data.categoryCode.present
          ? data.categoryCode.value
          : this.categoryCode,
      subcategoryCode: data.subcategoryCode.present
          ? data.subcategoryCode.value
          : this.subcategoryCode,
      paymentMethod: data.paymentMethod.present
          ? data.paymentMethod.value
          : this.paymentMethod,
      creditCardCode: data.creditCardCode.present
          ? data.creditCardCode.value
          : this.creditCardCode,
      installments: data.installments.present
          ? data.installments.value
          : this.installments,
      institution: data.institution.present
          ? data.institution.value
          : this.institution,
      source: data.source.present ? data.source.value : this.source,
      incomeType: data.incomeType.present
          ? data.incomeType.value
          : this.incomeType,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ScheduledTransaction(')
          ..write('code: $code, ')
          ..write('userCode: $userCode, ')
          ..write('kind: $kind, ')
          ..write('title: $title, ')
          ..write('valueCents: $valueCents, ')
          ..write('scheduledDate: $scheduledDate, ')
          ..write('executed: $executed, ')
          ..write('executedAt: $executedAt, ')
          ..write('categoryCode: $categoryCode, ')
          ..write('subcategoryCode: $subcategoryCode, ')
          ..write('paymentMethod: $paymentMethod, ')
          ..write('creditCardCode: $creditCardCode, ')
          ..write('installments: $installments, ')
          ..write('institution: $institution, ')
          ..write('source: $source, ')
          ..write('incomeType: $incomeType')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    code,
    userCode,
    kind,
    title,
    valueCents,
    scheduledDate,
    executed,
    executedAt,
    categoryCode,
    subcategoryCode,
    paymentMethod,
    creditCardCode,
    installments,
    institution,
    source,
    incomeType,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ScheduledTransaction &&
          other.code == this.code &&
          other.userCode == this.userCode &&
          other.kind == this.kind &&
          other.title == this.title &&
          other.valueCents == this.valueCents &&
          other.scheduledDate == this.scheduledDate &&
          other.executed == this.executed &&
          other.executedAt == this.executedAt &&
          other.categoryCode == this.categoryCode &&
          other.subcategoryCode == this.subcategoryCode &&
          other.paymentMethod == this.paymentMethod &&
          other.creditCardCode == this.creditCardCode &&
          other.installments == this.installments &&
          other.institution == this.institution &&
          other.source == this.source &&
          other.incomeType == this.incomeType);
}

class ScheduledTransactionsCompanion
    extends UpdateCompanion<ScheduledTransaction> {
  final Value<int> code;
  final Value<int> userCode;
  final Value<RecurringKind> kind;
  final Value<String> title;
  final Value<int> valueCents;
  final Value<DateTime> scheduledDate;
  final Value<bool> executed;
  final Value<DateTime?> executedAt;
  final Value<int?> categoryCode;
  final Value<int?> subcategoryCode;
  final Value<PaymentMethod?> paymentMethod;
  final Value<int?> creditCardCode;
  final Value<int> installments;
  final Value<String> institution;
  final Value<String?> source;
  final Value<String?> incomeType;
  const ScheduledTransactionsCompanion({
    this.code = const Value.absent(),
    this.userCode = const Value.absent(),
    this.kind = const Value.absent(),
    this.title = const Value.absent(),
    this.valueCents = const Value.absent(),
    this.scheduledDate = const Value.absent(),
    this.executed = const Value.absent(),
    this.executedAt = const Value.absent(),
    this.categoryCode = const Value.absent(),
    this.subcategoryCode = const Value.absent(),
    this.paymentMethod = const Value.absent(),
    this.creditCardCode = const Value.absent(),
    this.installments = const Value.absent(),
    this.institution = const Value.absent(),
    this.source = const Value.absent(),
    this.incomeType = const Value.absent(),
  });
  ScheduledTransactionsCompanion.insert({
    this.code = const Value.absent(),
    required int userCode,
    required RecurringKind kind,
    required String title,
    required int valueCents,
    required DateTime scheduledDate,
    this.executed = const Value.absent(),
    this.executedAt = const Value.absent(),
    this.categoryCode = const Value.absent(),
    this.subcategoryCode = const Value.absent(),
    this.paymentMethod = const Value.absent(),
    this.creditCardCode = const Value.absent(),
    this.installments = const Value.absent(),
    this.institution = const Value.absent(),
    this.source = const Value.absent(),
    this.incomeType = const Value.absent(),
  }) : userCode = Value(userCode),
       kind = Value(kind),
       title = Value(title),
       valueCents = Value(valueCents),
       scheduledDate = Value(scheduledDate);
  static Insertable<ScheduledTransaction> custom({
    Expression<int>? code,
    Expression<int>? userCode,
    Expression<String>? kind,
    Expression<String>? title,
    Expression<int>? valueCents,
    Expression<DateTime>? scheduledDate,
    Expression<bool>? executed,
    Expression<DateTime>? executedAt,
    Expression<int>? categoryCode,
    Expression<int>? subcategoryCode,
    Expression<String>? paymentMethod,
    Expression<int>? creditCardCode,
    Expression<int>? installments,
    Expression<String>? institution,
    Expression<String>? source,
    Expression<String>? incomeType,
  }) {
    return RawValuesInsertable({
      if (code != null) 'code': code,
      if (userCode != null) 'user_code': userCode,
      if (kind != null) 'kind': kind,
      if (title != null) 'title': title,
      if (valueCents != null) 'value_cents': valueCents,
      if (scheduledDate != null) 'scheduled_date': scheduledDate,
      if (executed != null) 'executed': executed,
      if (executedAt != null) 'executed_at': executedAt,
      if (categoryCode != null) 'category_code': categoryCode,
      if (subcategoryCode != null) 'subcategory_code': subcategoryCode,
      if (paymentMethod != null) 'payment_method': paymentMethod,
      if (creditCardCode != null) 'credit_card_code': creditCardCode,
      if (installments != null) 'installments': installments,
      if (institution != null) 'institution': institution,
      if (source != null) 'source': source,
      if (incomeType != null) 'income_type': incomeType,
    });
  }

  ScheduledTransactionsCompanion copyWith({
    Value<int>? code,
    Value<int>? userCode,
    Value<RecurringKind>? kind,
    Value<String>? title,
    Value<int>? valueCents,
    Value<DateTime>? scheduledDate,
    Value<bool>? executed,
    Value<DateTime?>? executedAt,
    Value<int?>? categoryCode,
    Value<int?>? subcategoryCode,
    Value<PaymentMethod?>? paymentMethod,
    Value<int?>? creditCardCode,
    Value<int>? installments,
    Value<String>? institution,
    Value<String?>? source,
    Value<String?>? incomeType,
  }) {
    return ScheduledTransactionsCompanion(
      code: code ?? this.code,
      userCode: userCode ?? this.userCode,
      kind: kind ?? this.kind,
      title: title ?? this.title,
      valueCents: valueCents ?? this.valueCents,
      scheduledDate: scheduledDate ?? this.scheduledDate,
      executed: executed ?? this.executed,
      executedAt: executedAt ?? this.executedAt,
      categoryCode: categoryCode ?? this.categoryCode,
      subcategoryCode: subcategoryCode ?? this.subcategoryCode,
      paymentMethod: paymentMethod ?? this.paymentMethod,
      creditCardCode: creditCardCode ?? this.creditCardCode,
      installments: installments ?? this.installments,
      institution: institution ?? this.institution,
      source: source ?? this.source,
      incomeType: incomeType ?? this.incomeType,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (code.present) {
      map['code'] = Variable<int>(code.value);
    }
    if (userCode.present) {
      map['user_code'] = Variable<int>(userCode.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(
        $ScheduledTransactionsTable.$converterkind.toSql(kind.value),
      );
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (valueCents.present) {
      map['value_cents'] = Variable<int>(valueCents.value);
    }
    if (scheduledDate.present) {
      map['scheduled_date'] = Variable<DateTime>(scheduledDate.value);
    }
    if (executed.present) {
      map['executed'] = Variable<bool>(executed.value);
    }
    if (executedAt.present) {
      map['executed_at'] = Variable<DateTime>(executedAt.value);
    }
    if (categoryCode.present) {
      map['category_code'] = Variable<int>(categoryCode.value);
    }
    if (subcategoryCode.present) {
      map['subcategory_code'] = Variable<int>(subcategoryCode.value);
    }
    if (paymentMethod.present) {
      map['payment_method'] = Variable<String>(
        $ScheduledTransactionsTable.$converterpaymentMethodn.toSql(
          paymentMethod.value,
        ),
      );
    }
    if (creditCardCode.present) {
      map['credit_card_code'] = Variable<int>(creditCardCode.value);
    }
    if (installments.present) {
      map['installments'] = Variable<int>(installments.value);
    }
    if (institution.present) {
      map['institution'] = Variable<String>(institution.value);
    }
    if (source.present) {
      map['source'] = Variable<String>(source.value);
    }
    if (incomeType.present) {
      map['income_type'] = Variable<String>(incomeType.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ScheduledTransactionsCompanion(')
          ..write('code: $code, ')
          ..write('userCode: $userCode, ')
          ..write('kind: $kind, ')
          ..write('title: $title, ')
          ..write('valueCents: $valueCents, ')
          ..write('scheduledDate: $scheduledDate, ')
          ..write('executed: $executed, ')
          ..write('executedAt: $executedAt, ')
          ..write('categoryCode: $categoryCode, ')
          ..write('subcategoryCode: $subcategoryCode, ')
          ..write('paymentMethod: $paymentMethod, ')
          ..write('creditCardCode: $creditCardCode, ')
          ..write('installments: $installments, ')
          ..write('institution: $institution, ')
          ..write('source: $source, ')
          ..write('incomeType: $incomeType')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $UsersTable users = $UsersTable(this);
  late final $ExpenseCategoriesTable expenseCategories =
      $ExpenseCategoriesTable(this);
  late final $ExpenseSubcategoriesTable expenseSubcategories =
      $ExpenseSubcategoriesTable(this);
  late final $FinancialInstitutionsTable financialInstitutions =
      $FinancialInstitutionsTable(this);
  late final $InvestmentCategoriesTable investmentCategories =
      $InvestmentCategoriesTable(this);
  late final $InvestmentGoalsTable investmentGoals = $InvestmentGoalsTable(
    this,
  );
  late final $IncomesTable incomes = $IncomesTable(this);
  late final $InvestmentsTable investments = $InvestmentsTable(this);
  late final $CreditCardsTable creditCards = $CreditCardsTable(this);
  late final $InvoicesTable invoices = $InvoicesTable(this);
  late final $ExpensesTable expenses = $ExpensesTable(this);
  late final $RecurringTransactionsTable recurringTransactions =
      $RecurringTransactionsTable(this);
  late final $ScheduledTransactionsTable scheduledTransactions =
      $ScheduledTransactionsTable(this);
  late final UsersDao usersDao = UsersDao(this as AppDatabase);
  late final CategoriesDao categoriesDao = CategoriesDao(this as AppDatabase);
  late final InstitutionsDao institutionsDao = InstitutionsDao(
    this as AppDatabase,
  );
  late final TransactionsDao transactionsDao = TransactionsDao(
    this as AppDatabase,
  );
  late final CardsDao cardsDao = CardsDao(this as AppDatabase);
  late final InvestmentsDao investmentsDao = InvestmentsDao(
    this as AppDatabase,
  );
  late final RecurringDao recurringDao = RecurringDao(this as AppDatabase);
  late final ScheduledDao scheduledDao = ScheduledDao(this as AppDatabase);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    users,
    expenseCategories,
    expenseSubcategories,
    financialInstitutions,
    investmentCategories,
    investmentGoals,
    incomes,
    investments,
    creditCards,
    invoices,
    expenses,
    recurringTransactions,
    scheduledTransactions,
  ];
  @override
  StreamQueryUpdateRules get streamUpdateRules => const StreamQueryUpdateRules([
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'users',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('expense_categories', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'expense_categories',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('expense_subcategories', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'users',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('financial_institutions', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'users',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('investment_categories', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'users',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('investment_goals', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'users',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('incomes', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'users',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('investments', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'users',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('credit_cards', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'credit_cards',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('invoices', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'users',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('expenses', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'invoices',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('expenses', kind: UpdateKind.update)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'expense_categories',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('expenses', kind: UpdateKind.update)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'expense_subcategories',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('expenses', kind: UpdateKind.update)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'users',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('recurring_transactions', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'expense_categories',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('recurring_transactions', kind: UpdateKind.update)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'expense_subcategories',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('recurring_transactions', kind: UpdateKind.update)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'credit_cards',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('recurring_transactions', kind: UpdateKind.update)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'users',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('scheduled_transactions', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'expense_categories',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('scheduled_transactions', kind: UpdateKind.update)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'expense_subcategories',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('scheduled_transactions', kind: UpdateKind.update)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'credit_cards',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('scheduled_transactions', kind: UpdateKind.update)],
    ),
  ]);
}

typedef $$UsersTableCreateCompanionBuilder =
    UsersCompanion Function({
      Value<int> code,
      required String name,
      Value<String> password,
      Value<bool> onboardingCompleted,
    });
typedef $$UsersTableUpdateCompanionBuilder =
    UsersCompanion Function({
      Value<int> code,
      Value<String> name,
      Value<String> password,
      Value<bool> onboardingCompleted,
    });

final class $$UsersTableReferences
    extends BaseReferences<_$AppDatabase, $UsersTable, User> {
  $$UsersTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$ExpenseCategoriesTable, List<ExpenseCategory>>
  _expenseCategoriesRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.expenseCategories,
        aliasName: 'users__code__expense_categories__user_code',
      );

  $$ExpenseCategoriesTableProcessedTableManager get expenseCategoriesRefs {
    final manager = $$ExpenseCategoriesTableTableManager(
      $_db,
      $_db.expenseCategories,
    ).filter((f) => f.userCode.code.sqlEquals($_itemColumn<int>('code')!));

    final cache = $_typedResult.readTableOrNull(
      _expenseCategoriesRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<
    $FinancialInstitutionsTable,
    List<FinancialInstitution>
  >
  _financialInstitutionsRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.financialInstitutions,
        aliasName: 'users__code__financial_institutions__user_code',
      );

  $$FinancialInstitutionsTableProcessedTableManager
  get financialInstitutionsRefs {
    final manager = $$FinancialInstitutionsTableTableManager(
      $_db,
      $_db.financialInstitutions,
    ).filter((f) => f.userCode.code.sqlEquals($_itemColumn<int>('code')!));

    final cache = $_typedResult.readTableOrNull(
      _financialInstitutionsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<
    $InvestmentCategoriesTable,
    List<InvestmentCategory>
  >
  _investmentCategoriesRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.investmentCategories,
        aliasName: 'users__code__investment_categories__user_code',
      );

  $$InvestmentCategoriesTableProcessedTableManager
  get investmentCategoriesRefs {
    final manager = $$InvestmentCategoriesTableTableManager(
      $_db,
      $_db.investmentCategories,
    ).filter((f) => f.userCode.code.sqlEquals($_itemColumn<int>('code')!));

    final cache = $_typedResult.readTableOrNull(
      _investmentCategoriesRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$InvestmentGoalsTable, List<InvestmentGoal>>
  _investmentGoalsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.investmentGoals,
    aliasName: 'users__code__investment_goals__user_code',
  );

  $$InvestmentGoalsTableProcessedTableManager get investmentGoalsRefs {
    final manager = $$InvestmentGoalsTableTableManager(
      $_db,
      $_db.investmentGoals,
    ).filter((f) => f.userCode.code.sqlEquals($_itemColumn<int>('code')!));

    final cache = $_typedResult.readTableOrNull(
      _investmentGoalsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$IncomesTable, List<Income>> _incomesRefsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.incomes,
    aliasName: 'users__code__incomes__user_code',
  );

  $$IncomesTableProcessedTableManager get incomesRefs {
    final manager = $$IncomesTableTableManager(
      $_db,
      $_db.incomes,
    ).filter((f) => f.userCode.code.sqlEquals($_itemColumn<int>('code')!));

    final cache = $_typedResult.readTableOrNull(_incomesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$InvestmentsTable, List<Investment>>
  _investmentsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.investments,
    aliasName: 'users__code__investments__user_code',
  );

  $$InvestmentsTableProcessedTableManager get investmentsRefs {
    final manager = $$InvestmentsTableTableManager(
      $_db,
      $_db.investments,
    ).filter((f) => f.userCode.code.sqlEquals($_itemColumn<int>('code')!));

    final cache = $_typedResult.readTableOrNull(_investmentsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$CreditCardsTable, List<CreditCard>>
  _creditCardsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.creditCards,
    aliasName: 'users__code__credit_cards__user_code',
  );

  $$CreditCardsTableProcessedTableManager get creditCardsRefs {
    final manager = $$CreditCardsTableTableManager(
      $_db,
      $_db.creditCards,
    ).filter((f) => f.userCode.code.sqlEquals($_itemColumn<int>('code')!));

    final cache = $_typedResult.readTableOrNull(_creditCardsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$ExpensesTable, List<Expense>> _expensesRefsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.expenses,
    aliasName: 'users__code__expenses__user_code',
  );

  $$ExpensesTableProcessedTableManager get expensesRefs {
    final manager = $$ExpensesTableTableManager(
      $_db,
      $_db.expenses,
    ).filter((f) => f.userCode.code.sqlEquals($_itemColumn<int>('code')!));

    final cache = $_typedResult.readTableOrNull(_expensesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<
    $RecurringTransactionsTable,
    List<RecurringTransaction>
  >
  _recurringTransactionsRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.recurringTransactions,
        aliasName: 'users__code__recurring_transactions__user_code',
      );

  $$RecurringTransactionsTableProcessedTableManager
  get recurringTransactionsRefs {
    final manager = $$RecurringTransactionsTableTableManager(
      $_db,
      $_db.recurringTransactions,
    ).filter((f) => f.userCode.code.sqlEquals($_itemColumn<int>('code')!));

    final cache = $_typedResult.readTableOrNull(
      _recurringTransactionsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<
    $ScheduledTransactionsTable,
    List<ScheduledTransaction>
  >
  _scheduledTransactionsRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.scheduledTransactions,
        aliasName: 'users__code__scheduled_transactions__user_code',
      );

  $$ScheduledTransactionsTableProcessedTableManager
  get scheduledTransactionsRefs {
    final manager = $$ScheduledTransactionsTableTableManager(
      $_db,
      $_db.scheduledTransactions,
    ).filter((f) => f.userCode.code.sqlEquals($_itemColumn<int>('code')!));

    final cache = $_typedResult.readTableOrNull(
      _scheduledTransactionsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$UsersTableFilterComposer extends Composer<_$AppDatabase, $UsersTable> {
  $$UsersTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get code => $composableBuilder(
    column: $table.code,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get password => $composableBuilder(
    column: $table.password,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get onboardingCompleted => $composableBuilder(
    column: $table.onboardingCompleted,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> expenseCategoriesRefs(
    Expression<bool> Function($$ExpenseCategoriesTableFilterComposer f) f,
  ) {
    final $$ExpenseCategoriesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.code,
      referencedTable: $db.expenseCategories,
      getReferencedColumn: (t) => t.userCode,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ExpenseCategoriesTableFilterComposer(
            $db: $db,
            $table: $db.expenseCategories,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> financialInstitutionsRefs(
    Expression<bool> Function($$FinancialInstitutionsTableFilterComposer f) f,
  ) {
    final $$FinancialInstitutionsTableFilterComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.code,
          referencedTable: $db.financialInstitutions,
          getReferencedColumn: (t) => t.userCode,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$FinancialInstitutionsTableFilterComposer(
                $db: $db,
                $table: $db.financialInstitutions,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }

  Expression<bool> investmentCategoriesRefs(
    Expression<bool> Function($$InvestmentCategoriesTableFilterComposer f) f,
  ) {
    final $$InvestmentCategoriesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.code,
      referencedTable: $db.investmentCategories,
      getReferencedColumn: (t) => t.userCode,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$InvestmentCategoriesTableFilterComposer(
            $db: $db,
            $table: $db.investmentCategories,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> investmentGoalsRefs(
    Expression<bool> Function($$InvestmentGoalsTableFilterComposer f) f,
  ) {
    final $$InvestmentGoalsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.code,
      referencedTable: $db.investmentGoals,
      getReferencedColumn: (t) => t.userCode,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$InvestmentGoalsTableFilterComposer(
            $db: $db,
            $table: $db.investmentGoals,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> incomesRefs(
    Expression<bool> Function($$IncomesTableFilterComposer f) f,
  ) {
    final $$IncomesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.code,
      referencedTable: $db.incomes,
      getReferencedColumn: (t) => t.userCode,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$IncomesTableFilterComposer(
            $db: $db,
            $table: $db.incomes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> investmentsRefs(
    Expression<bool> Function($$InvestmentsTableFilterComposer f) f,
  ) {
    final $$InvestmentsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.code,
      referencedTable: $db.investments,
      getReferencedColumn: (t) => t.userCode,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$InvestmentsTableFilterComposer(
            $db: $db,
            $table: $db.investments,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> creditCardsRefs(
    Expression<bool> Function($$CreditCardsTableFilterComposer f) f,
  ) {
    final $$CreditCardsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.code,
      referencedTable: $db.creditCards,
      getReferencedColumn: (t) => t.userCode,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CreditCardsTableFilterComposer(
            $db: $db,
            $table: $db.creditCards,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> expensesRefs(
    Expression<bool> Function($$ExpensesTableFilterComposer f) f,
  ) {
    final $$ExpensesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.code,
      referencedTable: $db.expenses,
      getReferencedColumn: (t) => t.userCode,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ExpensesTableFilterComposer(
            $db: $db,
            $table: $db.expenses,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> recurringTransactionsRefs(
    Expression<bool> Function($$RecurringTransactionsTableFilterComposer f) f,
  ) {
    final $$RecurringTransactionsTableFilterComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.code,
          referencedTable: $db.recurringTransactions,
          getReferencedColumn: (t) => t.userCode,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$RecurringTransactionsTableFilterComposer(
                $db: $db,
                $table: $db.recurringTransactions,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }

  Expression<bool> scheduledTransactionsRefs(
    Expression<bool> Function($$ScheduledTransactionsTableFilterComposer f) f,
  ) {
    final $$ScheduledTransactionsTableFilterComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.code,
          referencedTable: $db.scheduledTransactions,
          getReferencedColumn: (t) => t.userCode,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$ScheduledTransactionsTableFilterComposer(
                $db: $db,
                $table: $db.scheduledTransactions,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }
}

class $$UsersTableOrderingComposer
    extends Composer<_$AppDatabase, $UsersTable> {
  $$UsersTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get code => $composableBuilder(
    column: $table.code,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get password => $composableBuilder(
    column: $table.password,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get onboardingCompleted => $composableBuilder(
    column: $table.onboardingCompleted,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$UsersTableAnnotationComposer
    extends Composer<_$AppDatabase, $UsersTable> {
  $$UsersTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get code =>
      $composableBuilder(column: $table.code, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get password =>
      $composableBuilder(column: $table.password, builder: (column) => column);

  GeneratedColumn<bool> get onboardingCompleted => $composableBuilder(
    column: $table.onboardingCompleted,
    builder: (column) => column,
  );

  Expression<T> expenseCategoriesRefs<T extends Object>(
    Expression<T> Function($$ExpenseCategoriesTableAnnotationComposer a) f,
  ) {
    final $$ExpenseCategoriesTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.code,
          referencedTable: $db.expenseCategories,
          getReferencedColumn: (t) => t.userCode,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$ExpenseCategoriesTableAnnotationComposer(
                $db: $db,
                $table: $db.expenseCategories,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }

  Expression<T> financialInstitutionsRefs<T extends Object>(
    Expression<T> Function($$FinancialInstitutionsTableAnnotationComposer a) f,
  ) {
    final $$FinancialInstitutionsTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.code,
          referencedTable: $db.financialInstitutions,
          getReferencedColumn: (t) => t.userCode,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$FinancialInstitutionsTableAnnotationComposer(
                $db: $db,
                $table: $db.financialInstitutions,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }

  Expression<T> investmentCategoriesRefs<T extends Object>(
    Expression<T> Function($$InvestmentCategoriesTableAnnotationComposer a) f,
  ) {
    final $$InvestmentCategoriesTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.code,
          referencedTable: $db.investmentCategories,
          getReferencedColumn: (t) => t.userCode,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$InvestmentCategoriesTableAnnotationComposer(
                $db: $db,
                $table: $db.investmentCategories,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }

  Expression<T> investmentGoalsRefs<T extends Object>(
    Expression<T> Function($$InvestmentGoalsTableAnnotationComposer a) f,
  ) {
    final $$InvestmentGoalsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.code,
      referencedTable: $db.investmentGoals,
      getReferencedColumn: (t) => t.userCode,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$InvestmentGoalsTableAnnotationComposer(
            $db: $db,
            $table: $db.investmentGoals,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> incomesRefs<T extends Object>(
    Expression<T> Function($$IncomesTableAnnotationComposer a) f,
  ) {
    final $$IncomesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.code,
      referencedTable: $db.incomes,
      getReferencedColumn: (t) => t.userCode,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$IncomesTableAnnotationComposer(
            $db: $db,
            $table: $db.incomes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> investmentsRefs<T extends Object>(
    Expression<T> Function($$InvestmentsTableAnnotationComposer a) f,
  ) {
    final $$InvestmentsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.code,
      referencedTable: $db.investments,
      getReferencedColumn: (t) => t.userCode,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$InvestmentsTableAnnotationComposer(
            $db: $db,
            $table: $db.investments,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> creditCardsRefs<T extends Object>(
    Expression<T> Function($$CreditCardsTableAnnotationComposer a) f,
  ) {
    final $$CreditCardsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.code,
      referencedTable: $db.creditCards,
      getReferencedColumn: (t) => t.userCode,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CreditCardsTableAnnotationComposer(
            $db: $db,
            $table: $db.creditCards,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> expensesRefs<T extends Object>(
    Expression<T> Function($$ExpensesTableAnnotationComposer a) f,
  ) {
    final $$ExpensesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.code,
      referencedTable: $db.expenses,
      getReferencedColumn: (t) => t.userCode,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ExpensesTableAnnotationComposer(
            $db: $db,
            $table: $db.expenses,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> recurringTransactionsRefs<T extends Object>(
    Expression<T> Function($$RecurringTransactionsTableAnnotationComposer a) f,
  ) {
    final $$RecurringTransactionsTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.code,
          referencedTable: $db.recurringTransactions,
          getReferencedColumn: (t) => t.userCode,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$RecurringTransactionsTableAnnotationComposer(
                $db: $db,
                $table: $db.recurringTransactions,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }

  Expression<T> scheduledTransactionsRefs<T extends Object>(
    Expression<T> Function($$ScheduledTransactionsTableAnnotationComposer a) f,
  ) {
    final $$ScheduledTransactionsTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.code,
          referencedTable: $db.scheduledTransactions,
          getReferencedColumn: (t) => t.userCode,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$ScheduledTransactionsTableAnnotationComposer(
                $db: $db,
                $table: $db.scheduledTransactions,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }
}

class $$UsersTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $UsersTable,
          User,
          $$UsersTableFilterComposer,
          $$UsersTableOrderingComposer,
          $$UsersTableAnnotationComposer,
          $$UsersTableCreateCompanionBuilder,
          $$UsersTableUpdateCompanionBuilder,
          (User, $$UsersTableReferences),
          User,
          PrefetchHooks Function({
            bool expenseCategoriesRefs,
            bool financialInstitutionsRefs,
            bool investmentCategoriesRefs,
            bool investmentGoalsRefs,
            bool incomesRefs,
            bool investmentsRefs,
            bool creditCardsRefs,
            bool expensesRefs,
            bool recurringTransactionsRefs,
            bool scheduledTransactionsRefs,
          })
        > {
  $$UsersTableTableManager(_$AppDatabase db, $UsersTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$UsersTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$UsersTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$UsersTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> code = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> password = const Value.absent(),
                Value<bool> onboardingCompleted = const Value.absent(),
              }) => UsersCompanion(
                code: code,
                name: name,
                password: password,
                onboardingCompleted: onboardingCompleted,
              ),
          createCompanionCallback:
              ({
                Value<int> code = const Value.absent(),
                required String name,
                Value<String> password = const Value.absent(),
                Value<bool> onboardingCompleted = const Value.absent(),
              }) => UsersCompanion.insert(
                code: code,
                name: name,
                password: password,
                onboardingCompleted: onboardingCompleted,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$UsersTable, User>(table),
                  $$UsersTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                expenseCategoriesRefs = false,
                financialInstitutionsRefs = false,
                investmentCategoriesRefs = false,
                investmentGoalsRefs = false,
                incomesRefs = false,
                investmentsRefs = false,
                creditCardsRefs = false,
                expensesRefs = false,
                recurringTransactionsRefs = false,
                scheduledTransactionsRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (expenseCategoriesRefs) db.expenseCategories,
                    if (financialInstitutionsRefs) db.financialInstitutions,
                    if (investmentCategoriesRefs) db.investmentCategories,
                    if (investmentGoalsRefs) db.investmentGoals,
                    if (incomesRefs) db.incomes,
                    if (investmentsRefs) db.investments,
                    if (creditCardsRefs) db.creditCards,
                    if (expensesRefs) db.expenses,
                    if (recurringTransactionsRefs) db.recurringTransactions,
                    if (scheduledTransactionsRefs) db.scheduledTransactions,
                  ],
                  addJoins: null,
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (expenseCategoriesRefs)
                        await $_getPrefetchedDataByColumns<
                          User,
                          $UsersTable,
                          ExpenseCategory,
                          $ExpenseCategoriesTable
                        >(
                          currentTable: table,
                          referencedTable: $$UsersTableReferences
                              ._expenseCategoriesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$UsersTableReferences(
                                db,
                                table,
                                p0,
                              ).expenseCategoriesRefs,
                          currentColumn: 'code',
                          referencedColumn: 'user_code',
                          typedResults: items,
                        ),
                      if (financialInstitutionsRefs)
                        await $_getPrefetchedDataByColumns<
                          User,
                          $UsersTable,
                          FinancialInstitution,
                          $FinancialInstitutionsTable
                        >(
                          currentTable: table,
                          referencedTable: $$UsersTableReferences
                              ._financialInstitutionsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$UsersTableReferences(
                                db,
                                table,
                                p0,
                              ).financialInstitutionsRefs,
                          currentColumn: 'code',
                          referencedColumn: 'user_code',
                          typedResults: items,
                        ),
                      if (investmentCategoriesRefs)
                        await $_getPrefetchedDataByColumns<
                          User,
                          $UsersTable,
                          InvestmentCategory,
                          $InvestmentCategoriesTable
                        >(
                          currentTable: table,
                          referencedTable: $$UsersTableReferences
                              ._investmentCategoriesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$UsersTableReferences(
                                db,
                                table,
                                p0,
                              ).investmentCategoriesRefs,
                          currentColumn: 'code',
                          referencedColumn: 'user_code',
                          typedResults: items,
                        ),
                      if (investmentGoalsRefs)
                        await $_getPrefetchedDataByColumns<
                          User,
                          $UsersTable,
                          InvestmentGoal,
                          $InvestmentGoalsTable
                        >(
                          currentTable: table,
                          referencedTable: $$UsersTableReferences
                              ._investmentGoalsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$UsersTableReferences(
                                db,
                                table,
                                p0,
                              ).investmentGoalsRefs,
                          currentColumn: 'code',
                          referencedColumn: 'user_code',
                          typedResults: items,
                        ),
                      if (incomesRefs)
                        await $_getPrefetchedDataByColumns<
                          User,
                          $UsersTable,
                          Income,
                          $IncomesTable
                        >(
                          currentTable: table,
                          referencedTable: $$UsersTableReferences
                              ._incomesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$UsersTableReferences(db, table, p0).incomesRefs,
                          currentColumn: 'code',
                          referencedColumn: 'user_code',
                          typedResults: items,
                        ),
                      if (investmentsRefs)
                        await $_getPrefetchedDataByColumns<
                          User,
                          $UsersTable,
                          Investment,
                          $InvestmentsTable
                        >(
                          currentTable: table,
                          referencedTable: $$UsersTableReferences
                              ._investmentsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$UsersTableReferences(
                                db,
                                table,
                                p0,
                              ).investmentsRefs,
                          currentColumn: 'code',
                          referencedColumn: 'user_code',
                          typedResults: items,
                        ),
                      if (creditCardsRefs)
                        await $_getPrefetchedDataByColumns<
                          User,
                          $UsersTable,
                          CreditCard,
                          $CreditCardsTable
                        >(
                          currentTable: table,
                          referencedTable: $$UsersTableReferences
                              ._creditCardsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$UsersTableReferences(
                                db,
                                table,
                                p0,
                              ).creditCardsRefs,
                          currentColumn: 'code',
                          referencedColumn: 'user_code',
                          typedResults: items,
                        ),
                      if (expensesRefs)
                        await $_getPrefetchedDataByColumns<
                          User,
                          $UsersTable,
                          Expense,
                          $ExpensesTable
                        >(
                          currentTable: table,
                          referencedTable: $$UsersTableReferences
                              ._expensesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$UsersTableReferences(
                                db,
                                table,
                                p0,
                              ).expensesRefs,
                          currentColumn: 'code',
                          referencedColumn: 'user_code',
                          typedResults: items,
                        ),
                      if (recurringTransactionsRefs)
                        await $_getPrefetchedDataByColumns<
                          User,
                          $UsersTable,
                          RecurringTransaction,
                          $RecurringTransactionsTable
                        >(
                          currentTable: table,
                          referencedTable: $$UsersTableReferences
                              ._recurringTransactionsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$UsersTableReferences(
                                db,
                                table,
                                p0,
                              ).recurringTransactionsRefs,
                          currentColumn: 'code',
                          referencedColumn: 'user_code',
                          typedResults: items,
                        ),
                      if (scheduledTransactionsRefs)
                        await $_getPrefetchedDataByColumns<
                          User,
                          $UsersTable,
                          ScheduledTransaction,
                          $ScheduledTransactionsTable
                        >(
                          currentTable: table,
                          referencedTable: $$UsersTableReferences
                              ._scheduledTransactionsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$UsersTableReferences(
                                db,
                                table,
                                p0,
                              ).scheduledTransactionsRefs,
                          currentColumn: 'code',
                          referencedColumn: 'user_code',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$UsersTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $UsersTable,
      User,
      $$UsersTableFilterComposer,
      $$UsersTableOrderingComposer,
      $$UsersTableAnnotationComposer,
      $$UsersTableCreateCompanionBuilder,
      $$UsersTableUpdateCompanionBuilder,
      (User, $$UsersTableReferences),
      User,
      PrefetchHooks Function({
        bool expenseCategoriesRefs,
        bool financialInstitutionsRefs,
        bool investmentCategoriesRefs,
        bool investmentGoalsRefs,
        bool incomesRefs,
        bool investmentsRefs,
        bool creditCardsRefs,
        bool expensesRefs,
        bool recurringTransactionsRefs,
        bool scheduledTransactionsRefs,
      })
    >;
typedef $$ExpenseCategoriesTableCreateCompanionBuilder =
    ExpenseCategoriesCompanion Function({
      Value<int> code,
      required int userCode,
      required String name,
      required int colorHex,
      Value<bool> isDefault,
      Value<bool> isCollection,
      Value<bool> isArchived,
      Value<String> institution,
    });
typedef $$ExpenseCategoriesTableUpdateCompanionBuilder =
    ExpenseCategoriesCompanion Function({
      Value<int> code,
      Value<int> userCode,
      Value<String> name,
      Value<int> colorHex,
      Value<bool> isDefault,
      Value<bool> isCollection,
      Value<bool> isArchived,
      Value<String> institution,
    });

final class $$ExpenseCategoriesTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $ExpenseCategoriesTable,
          ExpenseCategory
        > {
  $$ExpenseCategoriesTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $UsersTable _userCodeTable(_$AppDatabase db) =>
      db.users.createAlias('expense_categories__user_code__users__code');

  $$UsersTableProcessedTableManager get userCode {
    final $_column = $_itemColumn<int>('user_code')!;

    final manager = $$UsersTableTableManager(
      $_db,
      $_db.users,
    ).filter((f) => f.code.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_userCodeTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<
    $ExpenseSubcategoriesTable,
    List<ExpenseSubcategory>
  >
  _expenseSubcategoriesRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.expenseSubcategories,
        aliasName:
            'expense_categories__code__expense_subcategories__category_code',
      );

  $$ExpenseSubcategoriesTableProcessedTableManager
  get expenseSubcategoriesRefs {
    final manager = $$ExpenseSubcategoriesTableTableManager(
      $_db,
      $_db.expenseSubcategories,
    ).filter((f) => f.categoryCode.code.sqlEquals($_itemColumn<int>('code')!));

    final cache = $_typedResult.readTableOrNull(
      _expenseSubcategoriesRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$ExpensesTable, List<Expense>> _expensesRefsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.expenses,
    aliasName: 'expense_categories__code__expenses__category_code',
  );

  $$ExpensesTableProcessedTableManager get expensesRefs {
    final manager = $$ExpensesTableTableManager(
      $_db,
      $_db.expenses,
    ).filter((f) => f.categoryCode.code.sqlEquals($_itemColumn<int>('code')!));

    final cache = $_typedResult.readTableOrNull(_expensesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<
    $RecurringTransactionsTable,
    List<RecurringTransaction>
  >
  _recurringTransactionsRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.recurringTransactions,
        aliasName:
            'expense_categories__code__recurring_transactions__category_code',
      );

  $$RecurringTransactionsTableProcessedTableManager
  get recurringTransactionsRefs {
    final manager = $$RecurringTransactionsTableTableManager(
      $_db,
      $_db.recurringTransactions,
    ).filter((f) => f.categoryCode.code.sqlEquals($_itemColumn<int>('code')!));

    final cache = $_typedResult.readTableOrNull(
      _recurringTransactionsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<
    $ScheduledTransactionsTable,
    List<ScheduledTransaction>
  >
  _scheduledTransactionsRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.scheduledTransactions,
        aliasName:
            'expense_categories__code__scheduled_transactions__category_code',
      );

  $$ScheduledTransactionsTableProcessedTableManager
  get scheduledTransactionsRefs {
    final manager = $$ScheduledTransactionsTableTableManager(
      $_db,
      $_db.scheduledTransactions,
    ).filter((f) => f.categoryCode.code.sqlEquals($_itemColumn<int>('code')!));

    final cache = $_typedResult.readTableOrNull(
      _scheduledTransactionsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$ExpenseCategoriesTableFilterComposer
    extends Composer<_$AppDatabase, $ExpenseCategoriesTable> {
  $$ExpenseCategoriesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get code => $composableBuilder(
    column: $table.code,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get colorHex => $composableBuilder(
    column: $table.colorHex,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isDefault => $composableBuilder(
    column: $table.isDefault,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isCollection => $composableBuilder(
    column: $table.isCollection,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isArchived => $composableBuilder(
    column: $table.isArchived,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get institution => $composableBuilder(
    column: $table.institution,
    builder: (column) => ColumnFilters(column),
  );

  $$UsersTableFilterComposer get userCode {
    final $$UsersTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.userCode,
      referencedTable: $db.users,
      getReferencedColumn: (t) => t.code,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$UsersTableFilterComposer(
            $db: $db,
            $table: $db.users,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> expenseSubcategoriesRefs(
    Expression<bool> Function($$ExpenseSubcategoriesTableFilterComposer f) f,
  ) {
    final $$ExpenseSubcategoriesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.code,
      referencedTable: $db.expenseSubcategories,
      getReferencedColumn: (t) => t.categoryCode,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ExpenseSubcategoriesTableFilterComposer(
            $db: $db,
            $table: $db.expenseSubcategories,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> expensesRefs(
    Expression<bool> Function($$ExpensesTableFilterComposer f) f,
  ) {
    final $$ExpensesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.code,
      referencedTable: $db.expenses,
      getReferencedColumn: (t) => t.categoryCode,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ExpensesTableFilterComposer(
            $db: $db,
            $table: $db.expenses,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> recurringTransactionsRefs(
    Expression<bool> Function($$RecurringTransactionsTableFilterComposer f) f,
  ) {
    final $$RecurringTransactionsTableFilterComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.code,
          referencedTable: $db.recurringTransactions,
          getReferencedColumn: (t) => t.categoryCode,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$RecurringTransactionsTableFilterComposer(
                $db: $db,
                $table: $db.recurringTransactions,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }

  Expression<bool> scheduledTransactionsRefs(
    Expression<bool> Function($$ScheduledTransactionsTableFilterComposer f) f,
  ) {
    final $$ScheduledTransactionsTableFilterComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.code,
          referencedTable: $db.scheduledTransactions,
          getReferencedColumn: (t) => t.categoryCode,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$ScheduledTransactionsTableFilterComposer(
                $db: $db,
                $table: $db.scheduledTransactions,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }
}

class $$ExpenseCategoriesTableOrderingComposer
    extends Composer<_$AppDatabase, $ExpenseCategoriesTable> {
  $$ExpenseCategoriesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get code => $composableBuilder(
    column: $table.code,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get colorHex => $composableBuilder(
    column: $table.colorHex,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isDefault => $composableBuilder(
    column: $table.isDefault,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isCollection => $composableBuilder(
    column: $table.isCollection,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isArchived => $composableBuilder(
    column: $table.isArchived,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get institution => $composableBuilder(
    column: $table.institution,
    builder: (column) => ColumnOrderings(column),
  );

  $$UsersTableOrderingComposer get userCode {
    final $$UsersTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.userCode,
      referencedTable: $db.users,
      getReferencedColumn: (t) => t.code,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$UsersTableOrderingComposer(
            $db: $db,
            $table: $db.users,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ExpenseCategoriesTableAnnotationComposer
    extends Composer<_$AppDatabase, $ExpenseCategoriesTable> {
  $$ExpenseCategoriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get code =>
      $composableBuilder(column: $table.code, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<int> get colorHex =>
      $composableBuilder(column: $table.colorHex, builder: (column) => column);

  GeneratedColumn<bool> get isDefault =>
      $composableBuilder(column: $table.isDefault, builder: (column) => column);

  GeneratedColumn<bool> get isCollection => $composableBuilder(
    column: $table.isCollection,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isArchived => $composableBuilder(
    column: $table.isArchived,
    builder: (column) => column,
  );

  GeneratedColumn<String> get institution => $composableBuilder(
    column: $table.institution,
    builder: (column) => column,
  );

  $$UsersTableAnnotationComposer get userCode {
    final $$UsersTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.userCode,
      referencedTable: $db.users,
      getReferencedColumn: (t) => t.code,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$UsersTableAnnotationComposer(
            $db: $db,
            $table: $db.users,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> expenseSubcategoriesRefs<T extends Object>(
    Expression<T> Function($$ExpenseSubcategoriesTableAnnotationComposer a) f,
  ) {
    final $$ExpenseSubcategoriesTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.code,
          referencedTable: $db.expenseSubcategories,
          getReferencedColumn: (t) => t.categoryCode,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$ExpenseSubcategoriesTableAnnotationComposer(
                $db: $db,
                $table: $db.expenseSubcategories,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }

  Expression<T> expensesRefs<T extends Object>(
    Expression<T> Function($$ExpensesTableAnnotationComposer a) f,
  ) {
    final $$ExpensesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.code,
      referencedTable: $db.expenses,
      getReferencedColumn: (t) => t.categoryCode,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ExpensesTableAnnotationComposer(
            $db: $db,
            $table: $db.expenses,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> recurringTransactionsRefs<T extends Object>(
    Expression<T> Function($$RecurringTransactionsTableAnnotationComposer a) f,
  ) {
    final $$RecurringTransactionsTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.code,
          referencedTable: $db.recurringTransactions,
          getReferencedColumn: (t) => t.categoryCode,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$RecurringTransactionsTableAnnotationComposer(
                $db: $db,
                $table: $db.recurringTransactions,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }

  Expression<T> scheduledTransactionsRefs<T extends Object>(
    Expression<T> Function($$ScheduledTransactionsTableAnnotationComposer a) f,
  ) {
    final $$ScheduledTransactionsTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.code,
          referencedTable: $db.scheduledTransactions,
          getReferencedColumn: (t) => t.categoryCode,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$ScheduledTransactionsTableAnnotationComposer(
                $db: $db,
                $table: $db.scheduledTransactions,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }
}

class $$ExpenseCategoriesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ExpenseCategoriesTable,
          ExpenseCategory,
          $$ExpenseCategoriesTableFilterComposer,
          $$ExpenseCategoriesTableOrderingComposer,
          $$ExpenseCategoriesTableAnnotationComposer,
          $$ExpenseCategoriesTableCreateCompanionBuilder,
          $$ExpenseCategoriesTableUpdateCompanionBuilder,
          (ExpenseCategory, $$ExpenseCategoriesTableReferences),
          ExpenseCategory,
          PrefetchHooks Function({
            bool userCode,
            bool expenseSubcategoriesRefs,
            bool expensesRefs,
            bool recurringTransactionsRefs,
            bool scheduledTransactionsRefs,
          })
        > {
  $$ExpenseCategoriesTableTableManager(
    _$AppDatabase db,
    $ExpenseCategoriesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ExpenseCategoriesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ExpenseCategoriesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ExpenseCategoriesTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> code = const Value.absent(),
                Value<int> userCode = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<int> colorHex = const Value.absent(),
                Value<bool> isDefault = const Value.absent(),
                Value<bool> isCollection = const Value.absent(),
                Value<bool> isArchived = const Value.absent(),
                Value<String> institution = const Value.absent(),
              }) => ExpenseCategoriesCompanion(
                code: code,
                userCode: userCode,
                name: name,
                colorHex: colorHex,
                isDefault: isDefault,
                isCollection: isCollection,
                isArchived: isArchived,
                institution: institution,
              ),
          createCompanionCallback:
              ({
                Value<int> code = const Value.absent(),
                required int userCode,
                required String name,
                required int colorHex,
                Value<bool> isDefault = const Value.absent(),
                Value<bool> isCollection = const Value.absent(),
                Value<bool> isArchived = const Value.absent(),
                Value<String> institution = const Value.absent(),
              }) => ExpenseCategoriesCompanion.insert(
                code: code,
                userCode: userCode,
                name: name,
                colorHex: colorHex,
                isDefault: isDefault,
                isCollection: isCollection,
                isArchived: isArchived,
                institution: institution,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ExpenseCategoriesTable, ExpenseCategory>(table),
                  $$ExpenseCategoriesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                userCode = false,
                expenseSubcategoriesRefs = false,
                expensesRefs = false,
                recurringTransactionsRefs = false,
                scheduledTransactionsRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (expenseSubcategoriesRefs) db.expenseSubcategories,
                    if (expensesRefs) db.expenses,
                    if (recurringTransactionsRefs) db.recurringTransactions,
                    if (scheduledTransactionsRefs) db.scheduledTransactions,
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
                        if (userCode) {
                          state =
                              state.withJoin(
                                    currentTable: table,
                                    currentColumn: table.userCode,
                                    referencedTable:
                                        $$ExpenseCategoriesTableReferences
                                            ._userCodeTable(db),
                                    referencedColumn:
                                        $$ExpenseCategoriesTableReferences
                                            ._userCodeTable(db)
                                            .code,
                                  )
                                  as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (expenseSubcategoriesRefs)
                        await $_getPrefetchedDataByColumns<
                          ExpenseCategory,
                          $ExpenseCategoriesTable,
                          ExpenseSubcategory,
                          $ExpenseSubcategoriesTable
                        >(
                          currentTable: table,
                          referencedTable: $$ExpenseCategoriesTableReferences
                              ._expenseSubcategoriesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ExpenseCategoriesTableReferences(
                                db,
                                table,
                                p0,
                              ).expenseSubcategoriesRefs,
                          currentColumn: 'code',
                          referencedColumn: 'category_code',
                          typedResults: items,
                        ),
                      if (expensesRefs)
                        await $_getPrefetchedDataByColumns<
                          ExpenseCategory,
                          $ExpenseCategoriesTable,
                          Expense,
                          $ExpensesTable
                        >(
                          currentTable: table,
                          referencedTable: $$ExpenseCategoriesTableReferences
                              ._expensesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ExpenseCategoriesTableReferences(
                                db,
                                table,
                                p0,
                              ).expensesRefs,
                          currentColumn: 'code',
                          referencedColumn: 'category_code',
                          typedResults: items,
                        ),
                      if (recurringTransactionsRefs)
                        await $_getPrefetchedDataByColumns<
                          ExpenseCategory,
                          $ExpenseCategoriesTable,
                          RecurringTransaction,
                          $RecurringTransactionsTable
                        >(
                          currentTable: table,
                          referencedTable: $$ExpenseCategoriesTableReferences
                              ._recurringTransactionsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ExpenseCategoriesTableReferences(
                                db,
                                table,
                                p0,
                              ).recurringTransactionsRefs,
                          currentColumn: 'code',
                          referencedColumn: 'category_code',
                          typedResults: items,
                        ),
                      if (scheduledTransactionsRefs)
                        await $_getPrefetchedDataByColumns<
                          ExpenseCategory,
                          $ExpenseCategoriesTable,
                          ScheduledTransaction,
                          $ScheduledTransactionsTable
                        >(
                          currentTable: table,
                          referencedTable: $$ExpenseCategoriesTableReferences
                              ._scheduledTransactionsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ExpenseCategoriesTableReferences(
                                db,
                                table,
                                p0,
                              ).scheduledTransactionsRefs,
                          currentColumn: 'code',
                          referencedColumn: 'category_code',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$ExpenseCategoriesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ExpenseCategoriesTable,
      ExpenseCategory,
      $$ExpenseCategoriesTableFilterComposer,
      $$ExpenseCategoriesTableOrderingComposer,
      $$ExpenseCategoriesTableAnnotationComposer,
      $$ExpenseCategoriesTableCreateCompanionBuilder,
      $$ExpenseCategoriesTableUpdateCompanionBuilder,
      (ExpenseCategory, $$ExpenseCategoriesTableReferences),
      ExpenseCategory,
      PrefetchHooks Function({
        bool userCode,
        bool expenseSubcategoriesRefs,
        bool expensesRefs,
        bool recurringTransactionsRefs,
        bool scheduledTransactionsRefs,
      })
    >;
typedef $$ExpenseSubcategoriesTableCreateCompanionBuilder =
    ExpenseSubcategoriesCompanion Function({
      Value<int> code,
      required int categoryCode,
      required String name,
    });
typedef $$ExpenseSubcategoriesTableUpdateCompanionBuilder =
    ExpenseSubcategoriesCompanion Function({
      Value<int> code,
      Value<int> categoryCode,
      Value<String> name,
    });

final class $$ExpenseSubcategoriesTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $ExpenseSubcategoriesTable,
          ExpenseSubcategory
        > {
  $$ExpenseSubcategoriesTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $ExpenseCategoriesTable _categoryCodeTable(_$AppDatabase db) =>
      db.expenseCategories.createAlias(
        'expense_subcategories__category_code__expense_categories__code',
      );

  $$ExpenseCategoriesTableProcessedTableManager get categoryCode {
    final $_column = $_itemColumn<int>('category_code')!;

    final manager = $$ExpenseCategoriesTableTableManager(
      $_db,
      $_db.expenseCategories,
    ).filter((f) => f.code.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_categoryCodeTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$ExpensesTable, List<Expense>> _expensesRefsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.expenses,
    aliasName: 'expense_subcategories__code__expenses__subcategory_code',
  );

  $$ExpensesTableProcessedTableManager get expensesRefs {
    final manager = $$ExpensesTableTableManager($_db, $_db.expenses).filter(
      (f) => f.subcategoryCode.code.sqlEquals($_itemColumn<int>('code')!),
    );

    final cache = $_typedResult.readTableOrNull(_expensesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<
    $RecurringTransactionsTable,
    List<RecurringTransaction>
  >
  _recurringTransactionsRefsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.recurringTransactions,
    aliasName:
        'expense_subcategories__code__recurring_transactions__subcategory_code',
  );

  $$RecurringTransactionsTableProcessedTableManager
  get recurringTransactionsRefs {
    final manager =
        $$RecurringTransactionsTableTableManager(
          $_db,
          $_db.recurringTransactions,
        ).filter(
          (f) => f.subcategoryCode.code.sqlEquals($_itemColumn<int>('code')!),
        );

    final cache = $_typedResult.readTableOrNull(
      _recurringTransactionsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<
    $ScheduledTransactionsTable,
    List<ScheduledTransaction>
  >
  _scheduledTransactionsRefsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.scheduledTransactions,
    aliasName:
        'expense_subcategories__code__scheduled_transactions__subcategory_code',
  );

  $$ScheduledTransactionsTableProcessedTableManager
  get scheduledTransactionsRefs {
    final manager =
        $$ScheduledTransactionsTableTableManager(
          $_db,
          $_db.scheduledTransactions,
        ).filter(
          (f) => f.subcategoryCode.code.sqlEquals($_itemColumn<int>('code')!),
        );

    final cache = $_typedResult.readTableOrNull(
      _scheduledTransactionsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$ExpenseSubcategoriesTableFilterComposer
    extends Composer<_$AppDatabase, $ExpenseSubcategoriesTable> {
  $$ExpenseSubcategoriesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get code => $composableBuilder(
    column: $table.code,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  $$ExpenseCategoriesTableFilterComposer get categoryCode {
    final $$ExpenseCategoriesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.categoryCode,
      referencedTable: $db.expenseCategories,
      getReferencedColumn: (t) => t.code,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ExpenseCategoriesTableFilterComposer(
            $db: $db,
            $table: $db.expenseCategories,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> expensesRefs(
    Expression<bool> Function($$ExpensesTableFilterComposer f) f,
  ) {
    final $$ExpensesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.code,
      referencedTable: $db.expenses,
      getReferencedColumn: (t) => t.subcategoryCode,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ExpensesTableFilterComposer(
            $db: $db,
            $table: $db.expenses,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> recurringTransactionsRefs(
    Expression<bool> Function($$RecurringTransactionsTableFilterComposer f) f,
  ) {
    final $$RecurringTransactionsTableFilterComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.code,
          referencedTable: $db.recurringTransactions,
          getReferencedColumn: (t) => t.subcategoryCode,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$RecurringTransactionsTableFilterComposer(
                $db: $db,
                $table: $db.recurringTransactions,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }

  Expression<bool> scheduledTransactionsRefs(
    Expression<bool> Function($$ScheduledTransactionsTableFilterComposer f) f,
  ) {
    final $$ScheduledTransactionsTableFilterComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.code,
          referencedTable: $db.scheduledTransactions,
          getReferencedColumn: (t) => t.subcategoryCode,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$ScheduledTransactionsTableFilterComposer(
                $db: $db,
                $table: $db.scheduledTransactions,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }
}

class $$ExpenseSubcategoriesTableOrderingComposer
    extends Composer<_$AppDatabase, $ExpenseSubcategoriesTable> {
  $$ExpenseSubcategoriesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get code => $composableBuilder(
    column: $table.code,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  $$ExpenseCategoriesTableOrderingComposer get categoryCode {
    final $$ExpenseCategoriesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.categoryCode,
      referencedTable: $db.expenseCategories,
      getReferencedColumn: (t) => t.code,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ExpenseCategoriesTableOrderingComposer(
            $db: $db,
            $table: $db.expenseCategories,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ExpenseSubcategoriesTableAnnotationComposer
    extends Composer<_$AppDatabase, $ExpenseSubcategoriesTable> {
  $$ExpenseSubcategoriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get code =>
      $composableBuilder(column: $table.code, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  $$ExpenseCategoriesTableAnnotationComposer get categoryCode {
    final $$ExpenseCategoriesTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.categoryCode,
          referencedTable: $db.expenseCategories,
          getReferencedColumn: (t) => t.code,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$ExpenseCategoriesTableAnnotationComposer(
                $db: $db,
                $table: $db.expenseCategories,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return composer;
  }

  Expression<T> expensesRefs<T extends Object>(
    Expression<T> Function($$ExpensesTableAnnotationComposer a) f,
  ) {
    final $$ExpensesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.code,
      referencedTable: $db.expenses,
      getReferencedColumn: (t) => t.subcategoryCode,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ExpensesTableAnnotationComposer(
            $db: $db,
            $table: $db.expenses,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> recurringTransactionsRefs<T extends Object>(
    Expression<T> Function($$RecurringTransactionsTableAnnotationComposer a) f,
  ) {
    final $$RecurringTransactionsTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.code,
          referencedTable: $db.recurringTransactions,
          getReferencedColumn: (t) => t.subcategoryCode,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$RecurringTransactionsTableAnnotationComposer(
                $db: $db,
                $table: $db.recurringTransactions,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }

  Expression<T> scheduledTransactionsRefs<T extends Object>(
    Expression<T> Function($$ScheduledTransactionsTableAnnotationComposer a) f,
  ) {
    final $$ScheduledTransactionsTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.code,
          referencedTable: $db.scheduledTransactions,
          getReferencedColumn: (t) => t.subcategoryCode,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$ScheduledTransactionsTableAnnotationComposer(
                $db: $db,
                $table: $db.scheduledTransactions,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }
}

class $$ExpenseSubcategoriesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ExpenseSubcategoriesTable,
          ExpenseSubcategory,
          $$ExpenseSubcategoriesTableFilterComposer,
          $$ExpenseSubcategoriesTableOrderingComposer,
          $$ExpenseSubcategoriesTableAnnotationComposer,
          $$ExpenseSubcategoriesTableCreateCompanionBuilder,
          $$ExpenseSubcategoriesTableUpdateCompanionBuilder,
          (ExpenseSubcategory, $$ExpenseSubcategoriesTableReferences),
          ExpenseSubcategory,
          PrefetchHooks Function({
            bool categoryCode,
            bool expensesRefs,
            bool recurringTransactionsRefs,
            bool scheduledTransactionsRefs,
          })
        > {
  $$ExpenseSubcategoriesTableTableManager(
    _$AppDatabase db,
    $ExpenseSubcategoriesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ExpenseSubcategoriesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ExpenseSubcategoriesTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$ExpenseSubcategoriesTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> code = const Value.absent(),
                Value<int> categoryCode = const Value.absent(),
                Value<String> name = const Value.absent(),
              }) => ExpenseSubcategoriesCompanion(
                code: code,
                categoryCode: categoryCode,
                name: name,
              ),
          createCompanionCallback:
              ({
                Value<int> code = const Value.absent(),
                required int categoryCode,
                required String name,
              }) => ExpenseSubcategoriesCompanion.insert(
                code: code,
                categoryCode: categoryCode,
                name: name,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ExpenseSubcategoriesTable, ExpenseSubcategory>(
                    table,
                  ),
                  $$ExpenseSubcategoriesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                categoryCode = false,
                expensesRefs = false,
                recurringTransactionsRefs = false,
                scheduledTransactionsRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (expensesRefs) db.expenses,
                    if (recurringTransactionsRefs) db.recurringTransactions,
                    if (scheduledTransactionsRefs) db.scheduledTransactions,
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
                        if (categoryCode) {
                          state =
                              state.withJoin(
                                    currentTable: table,
                                    currentColumn: table.categoryCode,
                                    referencedTable:
                                        $$ExpenseSubcategoriesTableReferences
                                            ._categoryCodeTable(db),
                                    referencedColumn:
                                        $$ExpenseSubcategoriesTableReferences
                                            ._categoryCodeTable(db)
                                            .code,
                                  )
                                  as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (expensesRefs)
                        await $_getPrefetchedDataByColumns<
                          ExpenseSubcategory,
                          $ExpenseSubcategoriesTable,
                          Expense,
                          $ExpensesTable
                        >(
                          currentTable: table,
                          referencedTable: $$ExpenseSubcategoriesTableReferences
                              ._expensesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ExpenseSubcategoriesTableReferences(
                                db,
                                table,
                                p0,
                              ).expensesRefs,
                          currentColumn: 'code',
                          referencedColumn: 'subcategory_code',
                          typedResults: items,
                        ),
                      if (recurringTransactionsRefs)
                        await $_getPrefetchedDataByColumns<
                          ExpenseSubcategory,
                          $ExpenseSubcategoriesTable,
                          RecurringTransaction,
                          $RecurringTransactionsTable
                        >(
                          currentTable: table,
                          referencedTable: $$ExpenseSubcategoriesTableReferences
                              ._recurringTransactionsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ExpenseSubcategoriesTableReferences(
                                db,
                                table,
                                p0,
                              ).recurringTransactionsRefs,
                          currentColumn: 'code',
                          referencedColumn: 'subcategory_code',
                          typedResults: items,
                        ),
                      if (scheduledTransactionsRefs)
                        await $_getPrefetchedDataByColumns<
                          ExpenseSubcategory,
                          $ExpenseSubcategoriesTable,
                          ScheduledTransaction,
                          $ScheduledTransactionsTable
                        >(
                          currentTable: table,
                          referencedTable: $$ExpenseSubcategoriesTableReferences
                              ._scheduledTransactionsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ExpenseSubcategoriesTableReferences(
                                db,
                                table,
                                p0,
                              ).scheduledTransactionsRefs,
                          currentColumn: 'code',
                          referencedColumn: 'subcategory_code',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$ExpenseSubcategoriesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ExpenseSubcategoriesTable,
      ExpenseSubcategory,
      $$ExpenseSubcategoriesTableFilterComposer,
      $$ExpenseSubcategoriesTableOrderingComposer,
      $$ExpenseSubcategoriesTableAnnotationComposer,
      $$ExpenseSubcategoriesTableCreateCompanionBuilder,
      $$ExpenseSubcategoriesTableUpdateCompanionBuilder,
      (ExpenseSubcategory, $$ExpenseSubcategoriesTableReferences),
      ExpenseSubcategory,
      PrefetchHooks Function({
        bool categoryCode,
        bool expensesRefs,
        bool recurringTransactionsRefs,
        bool scheduledTransactionsRefs,
      })
    >;
typedef $$FinancialInstitutionsTableCreateCompanionBuilder =
    FinancialInstitutionsCompanion Function({
      Value<int> code,
      required int userCode,
      required String name,
      Value<int> colorHex,
    });
typedef $$FinancialInstitutionsTableUpdateCompanionBuilder =
    FinancialInstitutionsCompanion Function({
      Value<int> code,
      Value<int> userCode,
      Value<String> name,
      Value<int> colorHex,
    });

final class $$FinancialInstitutionsTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $FinancialInstitutionsTable,
          FinancialInstitution
        > {
  $$FinancialInstitutionsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $UsersTable _userCodeTable(_$AppDatabase db) =>
      db.users.createAlias('financial_institutions__user_code__users__code');

  $$UsersTableProcessedTableManager get userCode {
    final $_column = $_itemColumn<int>('user_code')!;

    final manager = $$UsersTableTableManager(
      $_db,
      $_db.users,
    ).filter((f) => f.code.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_userCodeTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$FinancialInstitutionsTableFilterComposer
    extends Composer<_$AppDatabase, $FinancialInstitutionsTable> {
  $$FinancialInstitutionsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get code => $composableBuilder(
    column: $table.code,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get colorHex => $composableBuilder(
    column: $table.colorHex,
    builder: (column) => ColumnFilters(column),
  );

  $$UsersTableFilterComposer get userCode {
    final $$UsersTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.userCode,
      referencedTable: $db.users,
      getReferencedColumn: (t) => t.code,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$UsersTableFilterComposer(
            $db: $db,
            $table: $db.users,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$FinancialInstitutionsTableOrderingComposer
    extends Composer<_$AppDatabase, $FinancialInstitutionsTable> {
  $$FinancialInstitutionsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get code => $composableBuilder(
    column: $table.code,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get colorHex => $composableBuilder(
    column: $table.colorHex,
    builder: (column) => ColumnOrderings(column),
  );

  $$UsersTableOrderingComposer get userCode {
    final $$UsersTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.userCode,
      referencedTable: $db.users,
      getReferencedColumn: (t) => t.code,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$UsersTableOrderingComposer(
            $db: $db,
            $table: $db.users,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$FinancialInstitutionsTableAnnotationComposer
    extends Composer<_$AppDatabase, $FinancialInstitutionsTable> {
  $$FinancialInstitutionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get code =>
      $composableBuilder(column: $table.code, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<int> get colorHex =>
      $composableBuilder(column: $table.colorHex, builder: (column) => column);

  $$UsersTableAnnotationComposer get userCode {
    final $$UsersTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.userCode,
      referencedTable: $db.users,
      getReferencedColumn: (t) => t.code,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$UsersTableAnnotationComposer(
            $db: $db,
            $table: $db.users,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$FinancialInstitutionsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $FinancialInstitutionsTable,
          FinancialInstitution,
          $$FinancialInstitutionsTableFilterComposer,
          $$FinancialInstitutionsTableOrderingComposer,
          $$FinancialInstitutionsTableAnnotationComposer,
          $$FinancialInstitutionsTableCreateCompanionBuilder,
          $$FinancialInstitutionsTableUpdateCompanionBuilder,
          (FinancialInstitution, $$FinancialInstitutionsTableReferences),
          FinancialInstitution,
          PrefetchHooks Function({bool userCode})
        > {
  $$FinancialInstitutionsTableTableManager(
    _$AppDatabase db,
    $FinancialInstitutionsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$FinancialInstitutionsTableFilterComposer(
                $db: db,
                $table: table,
              ),
          createOrderingComposer: () =>
              $$FinancialInstitutionsTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$FinancialInstitutionsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> code = const Value.absent(),
                Value<int> userCode = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<int> colorHex = const Value.absent(),
              }) => FinancialInstitutionsCompanion(
                code: code,
                userCode: userCode,
                name: name,
                colorHex: colorHex,
              ),
          createCompanionCallback:
              ({
                Value<int> code = const Value.absent(),
                required int userCode,
                required String name,
                Value<int> colorHex = const Value.absent(),
              }) => FinancialInstitutionsCompanion.insert(
                code: code,
                userCode: userCode,
                name: name,
                colorHex: colorHex,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<
                    $FinancialInstitutionsTable,
                    FinancialInstitution
                  >(table),
                  $$FinancialInstitutionsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({userCode = false}) {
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
                    if (userCode) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.userCode,
                                referencedTable:
                                    $$FinancialInstitutionsTableReferences
                                        ._userCodeTable(db),
                                referencedColumn:
                                    $$FinancialInstitutionsTableReferences
                                        ._userCodeTable(db)
                                        .code,
                              )
                              as T;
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

typedef $$FinancialInstitutionsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $FinancialInstitutionsTable,
      FinancialInstitution,
      $$FinancialInstitutionsTableFilterComposer,
      $$FinancialInstitutionsTableOrderingComposer,
      $$FinancialInstitutionsTableAnnotationComposer,
      $$FinancialInstitutionsTableCreateCompanionBuilder,
      $$FinancialInstitutionsTableUpdateCompanionBuilder,
      (FinancialInstitution, $$FinancialInstitutionsTableReferences),
      FinancialInstitution,
      PrefetchHooks Function({bool userCode})
    >;
typedef $$InvestmentCategoriesTableCreateCompanionBuilder =
    InvestmentCategoriesCompanion Function({
      Value<int> code,
      required int userCode,
      required String name,
      required int colorHex,
      Value<bool> isDefault,
    });
typedef $$InvestmentCategoriesTableUpdateCompanionBuilder =
    InvestmentCategoriesCompanion Function({
      Value<int> code,
      Value<int> userCode,
      Value<String> name,
      Value<int> colorHex,
      Value<bool> isDefault,
    });

final class $$InvestmentCategoriesTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $InvestmentCategoriesTable,
          InvestmentCategory
        > {
  $$InvestmentCategoriesTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $UsersTable _userCodeTable(_$AppDatabase db) =>
      db.users.createAlias('investment_categories__user_code__users__code');

  $$UsersTableProcessedTableManager get userCode {
    final $_column = $_itemColumn<int>('user_code')!;

    final manager = $$UsersTableTableManager(
      $_db,
      $_db.users,
    ).filter((f) => f.code.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_userCodeTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$InvestmentCategoriesTableFilterComposer
    extends Composer<_$AppDatabase, $InvestmentCategoriesTable> {
  $$InvestmentCategoriesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get code => $composableBuilder(
    column: $table.code,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get colorHex => $composableBuilder(
    column: $table.colorHex,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isDefault => $composableBuilder(
    column: $table.isDefault,
    builder: (column) => ColumnFilters(column),
  );

  $$UsersTableFilterComposer get userCode {
    final $$UsersTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.userCode,
      referencedTable: $db.users,
      getReferencedColumn: (t) => t.code,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$UsersTableFilterComposer(
            $db: $db,
            $table: $db.users,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$InvestmentCategoriesTableOrderingComposer
    extends Composer<_$AppDatabase, $InvestmentCategoriesTable> {
  $$InvestmentCategoriesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get code => $composableBuilder(
    column: $table.code,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get colorHex => $composableBuilder(
    column: $table.colorHex,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isDefault => $composableBuilder(
    column: $table.isDefault,
    builder: (column) => ColumnOrderings(column),
  );

  $$UsersTableOrderingComposer get userCode {
    final $$UsersTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.userCode,
      referencedTable: $db.users,
      getReferencedColumn: (t) => t.code,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$UsersTableOrderingComposer(
            $db: $db,
            $table: $db.users,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$InvestmentCategoriesTableAnnotationComposer
    extends Composer<_$AppDatabase, $InvestmentCategoriesTable> {
  $$InvestmentCategoriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get code =>
      $composableBuilder(column: $table.code, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<int> get colorHex =>
      $composableBuilder(column: $table.colorHex, builder: (column) => column);

  GeneratedColumn<bool> get isDefault =>
      $composableBuilder(column: $table.isDefault, builder: (column) => column);

  $$UsersTableAnnotationComposer get userCode {
    final $$UsersTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.userCode,
      referencedTable: $db.users,
      getReferencedColumn: (t) => t.code,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$UsersTableAnnotationComposer(
            $db: $db,
            $table: $db.users,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$InvestmentCategoriesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $InvestmentCategoriesTable,
          InvestmentCategory,
          $$InvestmentCategoriesTableFilterComposer,
          $$InvestmentCategoriesTableOrderingComposer,
          $$InvestmentCategoriesTableAnnotationComposer,
          $$InvestmentCategoriesTableCreateCompanionBuilder,
          $$InvestmentCategoriesTableUpdateCompanionBuilder,
          (InvestmentCategory, $$InvestmentCategoriesTableReferences),
          InvestmentCategory,
          PrefetchHooks Function({bool userCode})
        > {
  $$InvestmentCategoriesTableTableManager(
    _$AppDatabase db,
    $InvestmentCategoriesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$InvestmentCategoriesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$InvestmentCategoriesTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$InvestmentCategoriesTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> code = const Value.absent(),
                Value<int> userCode = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<int> colorHex = const Value.absent(),
                Value<bool> isDefault = const Value.absent(),
              }) => InvestmentCategoriesCompanion(
                code: code,
                userCode: userCode,
                name: name,
                colorHex: colorHex,
                isDefault: isDefault,
              ),
          createCompanionCallback:
              ({
                Value<int> code = const Value.absent(),
                required int userCode,
                required String name,
                required int colorHex,
                Value<bool> isDefault = const Value.absent(),
              }) => InvestmentCategoriesCompanion.insert(
                code: code,
                userCode: userCode,
                name: name,
                colorHex: colorHex,
                isDefault: isDefault,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$InvestmentCategoriesTable, InvestmentCategory>(
                    table,
                  ),
                  $$InvestmentCategoriesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({userCode = false}) {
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
                    if (userCode) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.userCode,
                                referencedTable:
                                    $$InvestmentCategoriesTableReferences
                                        ._userCodeTable(db),
                                referencedColumn:
                                    $$InvestmentCategoriesTableReferences
                                        ._userCodeTable(db)
                                        .code,
                              )
                              as T;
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

typedef $$InvestmentCategoriesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $InvestmentCategoriesTable,
      InvestmentCategory,
      $$InvestmentCategoriesTableFilterComposer,
      $$InvestmentCategoriesTableOrderingComposer,
      $$InvestmentCategoriesTableAnnotationComposer,
      $$InvestmentCategoriesTableCreateCompanionBuilder,
      $$InvestmentCategoriesTableUpdateCompanionBuilder,
      (InvestmentCategory, $$InvestmentCategoriesTableReferences),
      InvestmentCategory,
      PrefetchHooks Function({bool userCode})
    >;
typedef $$InvestmentGoalsTableCreateCompanionBuilder =
    InvestmentGoalsCompanion Function({
      Value<int> code,
      required int userCode,
      required String name,
      required int targetCents,
      required String iconKey,
      Value<DateTime?> deadline,
    });
typedef $$InvestmentGoalsTableUpdateCompanionBuilder =
    InvestmentGoalsCompanion Function({
      Value<int> code,
      Value<int> userCode,
      Value<String> name,
      Value<int> targetCents,
      Value<String> iconKey,
      Value<DateTime?> deadline,
    });

final class $$InvestmentGoalsTableReferences
    extends
        BaseReferences<_$AppDatabase, $InvestmentGoalsTable, InvestmentGoal> {
  $$InvestmentGoalsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $UsersTable _userCodeTable(_$AppDatabase db) =>
      db.users.createAlias('investment_goals__user_code__users__code');

  $$UsersTableProcessedTableManager get userCode {
    final $_column = $_itemColumn<int>('user_code')!;

    final manager = $$UsersTableTableManager(
      $_db,
      $_db.users,
    ).filter((f) => f.code.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_userCodeTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$InvestmentGoalsTableFilterComposer
    extends Composer<_$AppDatabase, $InvestmentGoalsTable> {
  $$InvestmentGoalsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get code => $composableBuilder(
    column: $table.code,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get targetCents => $composableBuilder(
    column: $table.targetCents,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get iconKey => $composableBuilder(
    column: $table.iconKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get deadline => $composableBuilder(
    column: $table.deadline,
    builder: (column) => ColumnFilters(column),
  );

  $$UsersTableFilterComposer get userCode {
    final $$UsersTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.userCode,
      referencedTable: $db.users,
      getReferencedColumn: (t) => t.code,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$UsersTableFilterComposer(
            $db: $db,
            $table: $db.users,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$InvestmentGoalsTableOrderingComposer
    extends Composer<_$AppDatabase, $InvestmentGoalsTable> {
  $$InvestmentGoalsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get code => $composableBuilder(
    column: $table.code,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get targetCents => $composableBuilder(
    column: $table.targetCents,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get iconKey => $composableBuilder(
    column: $table.iconKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get deadline => $composableBuilder(
    column: $table.deadline,
    builder: (column) => ColumnOrderings(column),
  );

  $$UsersTableOrderingComposer get userCode {
    final $$UsersTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.userCode,
      referencedTable: $db.users,
      getReferencedColumn: (t) => t.code,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$UsersTableOrderingComposer(
            $db: $db,
            $table: $db.users,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$InvestmentGoalsTableAnnotationComposer
    extends Composer<_$AppDatabase, $InvestmentGoalsTable> {
  $$InvestmentGoalsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get code =>
      $composableBuilder(column: $table.code, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<int> get targetCents => $composableBuilder(
    column: $table.targetCents,
    builder: (column) => column,
  );

  GeneratedColumn<String> get iconKey =>
      $composableBuilder(column: $table.iconKey, builder: (column) => column);

  GeneratedColumn<DateTime> get deadline =>
      $composableBuilder(column: $table.deadline, builder: (column) => column);

  $$UsersTableAnnotationComposer get userCode {
    final $$UsersTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.userCode,
      referencedTable: $db.users,
      getReferencedColumn: (t) => t.code,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$UsersTableAnnotationComposer(
            $db: $db,
            $table: $db.users,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$InvestmentGoalsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $InvestmentGoalsTable,
          InvestmentGoal,
          $$InvestmentGoalsTableFilterComposer,
          $$InvestmentGoalsTableOrderingComposer,
          $$InvestmentGoalsTableAnnotationComposer,
          $$InvestmentGoalsTableCreateCompanionBuilder,
          $$InvestmentGoalsTableUpdateCompanionBuilder,
          (InvestmentGoal, $$InvestmentGoalsTableReferences),
          InvestmentGoal,
          PrefetchHooks Function({bool userCode})
        > {
  $$InvestmentGoalsTableTableManager(
    _$AppDatabase db,
    $InvestmentGoalsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$InvestmentGoalsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$InvestmentGoalsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$InvestmentGoalsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> code = const Value.absent(),
                Value<int> userCode = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<int> targetCents = const Value.absent(),
                Value<String> iconKey = const Value.absent(),
                Value<DateTime?> deadline = const Value.absent(),
              }) => InvestmentGoalsCompanion(
                code: code,
                userCode: userCode,
                name: name,
                targetCents: targetCents,
                iconKey: iconKey,
                deadline: deadline,
              ),
          createCompanionCallback:
              ({
                Value<int> code = const Value.absent(),
                required int userCode,
                required String name,
                required int targetCents,
                required String iconKey,
                Value<DateTime?> deadline = const Value.absent(),
              }) => InvestmentGoalsCompanion.insert(
                code: code,
                userCode: userCode,
                name: name,
                targetCents: targetCents,
                iconKey: iconKey,
                deadline: deadline,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$InvestmentGoalsTable, InvestmentGoal>(table),
                  $$InvestmentGoalsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({userCode = false}) {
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
                    if (userCode) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.userCode,
                                referencedTable:
                                    $$InvestmentGoalsTableReferences
                                        ._userCodeTable(db),
                                referencedColumn:
                                    $$InvestmentGoalsTableReferences
                                        ._userCodeTable(db)
                                        .code,
                              )
                              as T;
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

typedef $$InvestmentGoalsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $InvestmentGoalsTable,
      InvestmentGoal,
      $$InvestmentGoalsTableFilterComposer,
      $$InvestmentGoalsTableOrderingComposer,
      $$InvestmentGoalsTableAnnotationComposer,
      $$InvestmentGoalsTableCreateCompanionBuilder,
      $$InvestmentGoalsTableUpdateCompanionBuilder,
      (InvestmentGoal, $$InvestmentGoalsTableReferences),
      InvestmentGoal,
      PrefetchHooks Function({bool userCode})
    >;
typedef $$IncomesTableCreateCompanionBuilder =
    IncomesCompanion Function({
      Value<int> code,
      required int userCode,
      required int valueCents,
      required String institution,
      required DateTime date,
      required String source,
      required String type,
      Value<int> colorHex,
    });
typedef $$IncomesTableUpdateCompanionBuilder =
    IncomesCompanion Function({
      Value<int> code,
      Value<int> userCode,
      Value<int> valueCents,
      Value<String> institution,
      Value<DateTime> date,
      Value<String> source,
      Value<String> type,
      Value<int> colorHex,
    });

final class $$IncomesTableReferences
    extends BaseReferences<_$AppDatabase, $IncomesTable, Income> {
  $$IncomesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $UsersTable _userCodeTable(_$AppDatabase db) =>
      db.users.createAlias('incomes__user_code__users__code');

  $$UsersTableProcessedTableManager get userCode {
    final $_column = $_itemColumn<int>('user_code')!;

    final manager = $$UsersTableTableManager(
      $_db,
      $_db.users,
    ).filter((f) => f.code.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_userCodeTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$IncomesTableFilterComposer
    extends Composer<_$AppDatabase, $IncomesTable> {
  $$IncomesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get code => $composableBuilder(
    column: $table.code,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get valueCents => $composableBuilder(
    column: $table.valueCents,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get institution => $composableBuilder(
    column: $table.institution,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get colorHex => $composableBuilder(
    column: $table.colorHex,
    builder: (column) => ColumnFilters(column),
  );

  $$UsersTableFilterComposer get userCode {
    final $$UsersTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.userCode,
      referencedTable: $db.users,
      getReferencedColumn: (t) => t.code,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$UsersTableFilterComposer(
            $db: $db,
            $table: $db.users,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$IncomesTableOrderingComposer
    extends Composer<_$AppDatabase, $IncomesTable> {
  $$IncomesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get code => $composableBuilder(
    column: $table.code,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get valueCents => $composableBuilder(
    column: $table.valueCents,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get institution => $composableBuilder(
    column: $table.institution,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get colorHex => $composableBuilder(
    column: $table.colorHex,
    builder: (column) => ColumnOrderings(column),
  );

  $$UsersTableOrderingComposer get userCode {
    final $$UsersTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.userCode,
      referencedTable: $db.users,
      getReferencedColumn: (t) => t.code,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$UsersTableOrderingComposer(
            $db: $db,
            $table: $db.users,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$IncomesTableAnnotationComposer
    extends Composer<_$AppDatabase, $IncomesTable> {
  $$IncomesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get code =>
      $composableBuilder(column: $table.code, builder: (column) => column);

  GeneratedColumn<int> get valueCents => $composableBuilder(
    column: $table.valueCents,
    builder: (column) => column,
  );

  GeneratedColumn<String> get institution => $composableBuilder(
    column: $table.institution,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get date =>
      $composableBuilder(column: $table.date, builder: (column) => column);

  GeneratedColumn<String> get source =>
      $composableBuilder(column: $table.source, builder: (column) => column);

  GeneratedColumn<String> get type =>
      $composableBuilder(column: $table.type, builder: (column) => column);

  GeneratedColumn<int> get colorHex =>
      $composableBuilder(column: $table.colorHex, builder: (column) => column);

  $$UsersTableAnnotationComposer get userCode {
    final $$UsersTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.userCode,
      referencedTable: $db.users,
      getReferencedColumn: (t) => t.code,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$UsersTableAnnotationComposer(
            $db: $db,
            $table: $db.users,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$IncomesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $IncomesTable,
          Income,
          $$IncomesTableFilterComposer,
          $$IncomesTableOrderingComposer,
          $$IncomesTableAnnotationComposer,
          $$IncomesTableCreateCompanionBuilder,
          $$IncomesTableUpdateCompanionBuilder,
          (Income, $$IncomesTableReferences),
          Income,
          PrefetchHooks Function({bool userCode})
        > {
  $$IncomesTableTableManager(_$AppDatabase db, $IncomesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$IncomesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$IncomesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$IncomesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> code = const Value.absent(),
                Value<int> userCode = const Value.absent(),
                Value<int> valueCents = const Value.absent(),
                Value<String> institution = const Value.absent(),
                Value<DateTime> date = const Value.absent(),
                Value<String> source = const Value.absent(),
                Value<String> type = const Value.absent(),
                Value<int> colorHex = const Value.absent(),
              }) => IncomesCompanion(
                code: code,
                userCode: userCode,
                valueCents: valueCents,
                institution: institution,
                date: date,
                source: source,
                type: type,
                colorHex: colorHex,
              ),
          createCompanionCallback:
              ({
                Value<int> code = const Value.absent(),
                required int userCode,
                required int valueCents,
                required String institution,
                required DateTime date,
                required String source,
                required String type,
                Value<int> colorHex = const Value.absent(),
              }) => IncomesCompanion.insert(
                code: code,
                userCode: userCode,
                valueCents: valueCents,
                institution: institution,
                date: date,
                source: source,
                type: type,
                colorHex: colorHex,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$IncomesTable, Income>(table),
                  $$IncomesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({userCode = false}) {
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
                    if (userCode) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.userCode,
                                referencedTable: $$IncomesTableReferences
                                    ._userCodeTable(db),
                                referencedColumn: $$IncomesTableReferences
                                    ._userCodeTable(db)
                                    .code,
                              )
                              as T;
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

typedef $$IncomesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $IncomesTable,
      Income,
      $$IncomesTableFilterComposer,
      $$IncomesTableOrderingComposer,
      $$IncomesTableAnnotationComposer,
      $$IncomesTableCreateCompanionBuilder,
      $$IncomesTableUpdateCompanionBuilder,
      (Income, $$IncomesTableReferences),
      Income,
      PrefetchHooks Function({bool userCode})
    >;
typedef $$InvestmentsTableCreateCompanionBuilder =
    InvestmentsCompanion Function({
      Value<int> code,
      required int userCode,
      required String type,
      required int valueCents,
      required String institution,
      Value<String> sourceInstitution,
      required DateTime date,
      Value<int> colorHex,
    });
typedef $$InvestmentsTableUpdateCompanionBuilder =
    InvestmentsCompanion Function({
      Value<int> code,
      Value<int> userCode,
      Value<String> type,
      Value<int> valueCents,
      Value<String> institution,
      Value<String> sourceInstitution,
      Value<DateTime> date,
      Value<int> colorHex,
    });

final class $$InvestmentsTableReferences
    extends BaseReferences<_$AppDatabase, $InvestmentsTable, Investment> {
  $$InvestmentsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $UsersTable _userCodeTable(_$AppDatabase db) =>
      db.users.createAlias('investments__user_code__users__code');

  $$UsersTableProcessedTableManager get userCode {
    final $_column = $_itemColumn<int>('user_code')!;

    final manager = $$UsersTableTableManager(
      $_db,
      $_db.users,
    ).filter((f) => f.code.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_userCodeTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$InvestmentsTableFilterComposer
    extends Composer<_$AppDatabase, $InvestmentsTable> {
  $$InvestmentsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get code => $composableBuilder(
    column: $table.code,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get valueCents => $composableBuilder(
    column: $table.valueCents,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get institution => $composableBuilder(
    column: $table.institution,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sourceInstitution => $composableBuilder(
    column: $table.sourceInstitution,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get colorHex => $composableBuilder(
    column: $table.colorHex,
    builder: (column) => ColumnFilters(column),
  );

  $$UsersTableFilterComposer get userCode {
    final $$UsersTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.userCode,
      referencedTable: $db.users,
      getReferencedColumn: (t) => t.code,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$UsersTableFilterComposer(
            $db: $db,
            $table: $db.users,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$InvestmentsTableOrderingComposer
    extends Composer<_$AppDatabase, $InvestmentsTable> {
  $$InvestmentsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get code => $composableBuilder(
    column: $table.code,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get valueCents => $composableBuilder(
    column: $table.valueCents,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get institution => $composableBuilder(
    column: $table.institution,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sourceInstitution => $composableBuilder(
    column: $table.sourceInstitution,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get colorHex => $composableBuilder(
    column: $table.colorHex,
    builder: (column) => ColumnOrderings(column),
  );

  $$UsersTableOrderingComposer get userCode {
    final $$UsersTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.userCode,
      referencedTable: $db.users,
      getReferencedColumn: (t) => t.code,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$UsersTableOrderingComposer(
            $db: $db,
            $table: $db.users,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$InvestmentsTableAnnotationComposer
    extends Composer<_$AppDatabase, $InvestmentsTable> {
  $$InvestmentsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get code =>
      $composableBuilder(column: $table.code, builder: (column) => column);

  GeneratedColumn<String> get type =>
      $composableBuilder(column: $table.type, builder: (column) => column);

  GeneratedColumn<int> get valueCents => $composableBuilder(
    column: $table.valueCents,
    builder: (column) => column,
  );

  GeneratedColumn<String> get institution => $composableBuilder(
    column: $table.institution,
    builder: (column) => column,
  );

  GeneratedColumn<String> get sourceInstitution => $composableBuilder(
    column: $table.sourceInstitution,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get date =>
      $composableBuilder(column: $table.date, builder: (column) => column);

  GeneratedColumn<int> get colorHex =>
      $composableBuilder(column: $table.colorHex, builder: (column) => column);

  $$UsersTableAnnotationComposer get userCode {
    final $$UsersTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.userCode,
      referencedTable: $db.users,
      getReferencedColumn: (t) => t.code,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$UsersTableAnnotationComposer(
            $db: $db,
            $table: $db.users,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$InvestmentsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $InvestmentsTable,
          Investment,
          $$InvestmentsTableFilterComposer,
          $$InvestmentsTableOrderingComposer,
          $$InvestmentsTableAnnotationComposer,
          $$InvestmentsTableCreateCompanionBuilder,
          $$InvestmentsTableUpdateCompanionBuilder,
          (Investment, $$InvestmentsTableReferences),
          Investment,
          PrefetchHooks Function({bool userCode})
        > {
  $$InvestmentsTableTableManager(_$AppDatabase db, $InvestmentsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$InvestmentsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$InvestmentsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$InvestmentsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> code = const Value.absent(),
                Value<int> userCode = const Value.absent(),
                Value<String> type = const Value.absent(),
                Value<int> valueCents = const Value.absent(),
                Value<String> institution = const Value.absent(),
                Value<String> sourceInstitution = const Value.absent(),
                Value<DateTime> date = const Value.absent(),
                Value<int> colorHex = const Value.absent(),
              }) => InvestmentsCompanion(
                code: code,
                userCode: userCode,
                type: type,
                valueCents: valueCents,
                institution: institution,
                sourceInstitution: sourceInstitution,
                date: date,
                colorHex: colorHex,
              ),
          createCompanionCallback:
              ({
                Value<int> code = const Value.absent(),
                required int userCode,
                required String type,
                required int valueCents,
                required String institution,
                Value<String> sourceInstitution = const Value.absent(),
                required DateTime date,
                Value<int> colorHex = const Value.absent(),
              }) => InvestmentsCompanion.insert(
                code: code,
                userCode: userCode,
                type: type,
                valueCents: valueCents,
                institution: institution,
                sourceInstitution: sourceInstitution,
                date: date,
                colorHex: colorHex,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$InvestmentsTable, Investment>(table),
                  $$InvestmentsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({userCode = false}) {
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
                    if (userCode) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.userCode,
                                referencedTable: $$InvestmentsTableReferences
                                    ._userCodeTable(db),
                                referencedColumn: $$InvestmentsTableReferences
                                    ._userCodeTable(db)
                                    .code,
                              )
                              as T;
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

typedef $$InvestmentsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $InvestmentsTable,
      Investment,
      $$InvestmentsTableFilterComposer,
      $$InvestmentsTableOrderingComposer,
      $$InvestmentsTableAnnotationComposer,
      $$InvestmentsTableCreateCompanionBuilder,
      $$InvestmentsTableUpdateCompanionBuilder,
      (Investment, $$InvestmentsTableReferences),
      Investment,
      PrefetchHooks Function({bool userCode})
    >;
typedef $$CreditCardsTableCreateCompanionBuilder =
    CreditCardsCompanion Function({
      Value<int> code,
      required int userCode,
      required String name,
      required String institution,
      required int limitCents,
      required int closingDay,
      required int dueDay,
      Value<int> colorHex,
    });
typedef $$CreditCardsTableUpdateCompanionBuilder =
    CreditCardsCompanion Function({
      Value<int> code,
      Value<int> userCode,
      Value<String> name,
      Value<String> institution,
      Value<int> limitCents,
      Value<int> closingDay,
      Value<int> dueDay,
      Value<int> colorHex,
    });

final class $$CreditCardsTableReferences
    extends BaseReferences<_$AppDatabase, $CreditCardsTable, CreditCard> {
  $$CreditCardsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $UsersTable _userCodeTable(_$AppDatabase db) =>
      db.users.createAlias('credit_cards__user_code__users__code');

  $$UsersTableProcessedTableManager get userCode {
    final $_column = $_itemColumn<int>('user_code')!;

    final manager = $$UsersTableTableManager(
      $_db,
      $_db.users,
    ).filter((f) => f.code.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_userCodeTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$InvoicesTable, List<Invoice>> _invoicesRefsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.invoices,
    aliasName: 'credit_cards__code__invoices__credit_card_code',
  );

  $$InvoicesTableProcessedTableManager get invoicesRefs {
    final manager = $$InvoicesTableTableManager($_db, $_db.invoices).filter(
      (f) => f.creditCardCode.code.sqlEquals($_itemColumn<int>('code')!),
    );

    final cache = $_typedResult.readTableOrNull(_invoicesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<
    $RecurringTransactionsTable,
    List<RecurringTransaction>
  >
  _recurringTransactionsRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.recurringTransactions,
        aliasName:
            'credit_cards__code__recurring_transactions__credit_card_code',
      );

  $$RecurringTransactionsTableProcessedTableManager
  get recurringTransactionsRefs {
    final manager =
        $$RecurringTransactionsTableTableManager(
          $_db,
          $_db.recurringTransactions,
        ).filter(
          (f) => f.creditCardCode.code.sqlEquals($_itemColumn<int>('code')!),
        );

    final cache = $_typedResult.readTableOrNull(
      _recurringTransactionsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<
    $ScheduledTransactionsTable,
    List<ScheduledTransaction>
  >
  _scheduledTransactionsRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.scheduledTransactions,
        aliasName:
            'credit_cards__code__scheduled_transactions__credit_card_code',
      );

  $$ScheduledTransactionsTableProcessedTableManager
  get scheduledTransactionsRefs {
    final manager =
        $$ScheduledTransactionsTableTableManager(
          $_db,
          $_db.scheduledTransactions,
        ).filter(
          (f) => f.creditCardCode.code.sqlEquals($_itemColumn<int>('code')!),
        );

    final cache = $_typedResult.readTableOrNull(
      _scheduledTransactionsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$CreditCardsTableFilterComposer
    extends Composer<_$AppDatabase, $CreditCardsTable> {
  $$CreditCardsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get code => $composableBuilder(
    column: $table.code,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get institution => $composableBuilder(
    column: $table.institution,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get limitCents => $composableBuilder(
    column: $table.limitCents,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get closingDay => $composableBuilder(
    column: $table.closingDay,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get dueDay => $composableBuilder(
    column: $table.dueDay,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get colorHex => $composableBuilder(
    column: $table.colorHex,
    builder: (column) => ColumnFilters(column),
  );

  $$UsersTableFilterComposer get userCode {
    final $$UsersTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.userCode,
      referencedTable: $db.users,
      getReferencedColumn: (t) => t.code,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$UsersTableFilterComposer(
            $db: $db,
            $table: $db.users,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> invoicesRefs(
    Expression<bool> Function($$InvoicesTableFilterComposer f) f,
  ) {
    final $$InvoicesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.code,
      referencedTable: $db.invoices,
      getReferencedColumn: (t) => t.creditCardCode,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$InvoicesTableFilterComposer(
            $db: $db,
            $table: $db.invoices,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> recurringTransactionsRefs(
    Expression<bool> Function($$RecurringTransactionsTableFilterComposer f) f,
  ) {
    final $$RecurringTransactionsTableFilterComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.code,
          referencedTable: $db.recurringTransactions,
          getReferencedColumn: (t) => t.creditCardCode,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$RecurringTransactionsTableFilterComposer(
                $db: $db,
                $table: $db.recurringTransactions,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }

  Expression<bool> scheduledTransactionsRefs(
    Expression<bool> Function($$ScheduledTransactionsTableFilterComposer f) f,
  ) {
    final $$ScheduledTransactionsTableFilterComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.code,
          referencedTable: $db.scheduledTransactions,
          getReferencedColumn: (t) => t.creditCardCode,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$ScheduledTransactionsTableFilterComposer(
                $db: $db,
                $table: $db.scheduledTransactions,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }
}

class $$CreditCardsTableOrderingComposer
    extends Composer<_$AppDatabase, $CreditCardsTable> {
  $$CreditCardsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get code => $composableBuilder(
    column: $table.code,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get institution => $composableBuilder(
    column: $table.institution,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get limitCents => $composableBuilder(
    column: $table.limitCents,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get closingDay => $composableBuilder(
    column: $table.closingDay,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get dueDay => $composableBuilder(
    column: $table.dueDay,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get colorHex => $composableBuilder(
    column: $table.colorHex,
    builder: (column) => ColumnOrderings(column),
  );

  $$UsersTableOrderingComposer get userCode {
    final $$UsersTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.userCode,
      referencedTable: $db.users,
      getReferencedColumn: (t) => t.code,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$UsersTableOrderingComposer(
            $db: $db,
            $table: $db.users,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$CreditCardsTableAnnotationComposer
    extends Composer<_$AppDatabase, $CreditCardsTable> {
  $$CreditCardsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get code =>
      $composableBuilder(column: $table.code, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get institution => $composableBuilder(
    column: $table.institution,
    builder: (column) => column,
  );

  GeneratedColumn<int> get limitCents => $composableBuilder(
    column: $table.limitCents,
    builder: (column) => column,
  );

  GeneratedColumn<int> get closingDay => $composableBuilder(
    column: $table.closingDay,
    builder: (column) => column,
  );

  GeneratedColumn<int> get dueDay =>
      $composableBuilder(column: $table.dueDay, builder: (column) => column);

  GeneratedColumn<int> get colorHex =>
      $composableBuilder(column: $table.colorHex, builder: (column) => column);

  $$UsersTableAnnotationComposer get userCode {
    final $$UsersTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.userCode,
      referencedTable: $db.users,
      getReferencedColumn: (t) => t.code,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$UsersTableAnnotationComposer(
            $db: $db,
            $table: $db.users,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> invoicesRefs<T extends Object>(
    Expression<T> Function($$InvoicesTableAnnotationComposer a) f,
  ) {
    final $$InvoicesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.code,
      referencedTable: $db.invoices,
      getReferencedColumn: (t) => t.creditCardCode,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$InvoicesTableAnnotationComposer(
            $db: $db,
            $table: $db.invoices,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> recurringTransactionsRefs<T extends Object>(
    Expression<T> Function($$RecurringTransactionsTableAnnotationComposer a) f,
  ) {
    final $$RecurringTransactionsTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.code,
          referencedTable: $db.recurringTransactions,
          getReferencedColumn: (t) => t.creditCardCode,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$RecurringTransactionsTableAnnotationComposer(
                $db: $db,
                $table: $db.recurringTransactions,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }

  Expression<T> scheduledTransactionsRefs<T extends Object>(
    Expression<T> Function($$ScheduledTransactionsTableAnnotationComposer a) f,
  ) {
    final $$ScheduledTransactionsTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.code,
          referencedTable: $db.scheduledTransactions,
          getReferencedColumn: (t) => t.creditCardCode,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$ScheduledTransactionsTableAnnotationComposer(
                $db: $db,
                $table: $db.scheduledTransactions,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }
}

class $$CreditCardsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CreditCardsTable,
          CreditCard,
          $$CreditCardsTableFilterComposer,
          $$CreditCardsTableOrderingComposer,
          $$CreditCardsTableAnnotationComposer,
          $$CreditCardsTableCreateCompanionBuilder,
          $$CreditCardsTableUpdateCompanionBuilder,
          (CreditCard, $$CreditCardsTableReferences),
          CreditCard,
          PrefetchHooks Function({
            bool userCode,
            bool invoicesRefs,
            bool recurringTransactionsRefs,
            bool scheduledTransactionsRefs,
          })
        > {
  $$CreditCardsTableTableManager(_$AppDatabase db, $CreditCardsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CreditCardsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CreditCardsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CreditCardsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> code = const Value.absent(),
                Value<int> userCode = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> institution = const Value.absent(),
                Value<int> limitCents = const Value.absent(),
                Value<int> closingDay = const Value.absent(),
                Value<int> dueDay = const Value.absent(),
                Value<int> colorHex = const Value.absent(),
              }) => CreditCardsCompanion(
                code: code,
                userCode: userCode,
                name: name,
                institution: institution,
                limitCents: limitCents,
                closingDay: closingDay,
                dueDay: dueDay,
                colorHex: colorHex,
              ),
          createCompanionCallback:
              ({
                Value<int> code = const Value.absent(),
                required int userCode,
                required String name,
                required String institution,
                required int limitCents,
                required int closingDay,
                required int dueDay,
                Value<int> colorHex = const Value.absent(),
              }) => CreditCardsCompanion.insert(
                code: code,
                userCode: userCode,
                name: name,
                institution: institution,
                limitCents: limitCents,
                closingDay: closingDay,
                dueDay: dueDay,
                colorHex: colorHex,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$CreditCardsTable, CreditCard>(table),
                  $$CreditCardsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                userCode = false,
                invoicesRefs = false,
                recurringTransactionsRefs = false,
                scheduledTransactionsRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (invoicesRefs) db.invoices,
                    if (recurringTransactionsRefs) db.recurringTransactions,
                    if (scheduledTransactionsRefs) db.scheduledTransactions,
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
                        if (userCode) {
                          state =
                              state.withJoin(
                                    currentTable: table,
                                    currentColumn: table.userCode,
                                    referencedTable:
                                        $$CreditCardsTableReferences
                                            ._userCodeTable(db),
                                    referencedColumn:
                                        $$CreditCardsTableReferences
                                            ._userCodeTable(db)
                                            .code,
                                  )
                                  as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (invoicesRefs)
                        await $_getPrefetchedDataByColumns<
                          CreditCard,
                          $CreditCardsTable,
                          Invoice,
                          $InvoicesTable
                        >(
                          currentTable: table,
                          referencedTable: $$CreditCardsTableReferences
                              ._invoicesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$CreditCardsTableReferences(
                                db,
                                table,
                                p0,
                              ).invoicesRefs,
                          currentColumn: 'code',
                          referencedColumn: 'credit_card_code',
                          typedResults: items,
                        ),
                      if (recurringTransactionsRefs)
                        await $_getPrefetchedDataByColumns<
                          CreditCard,
                          $CreditCardsTable,
                          RecurringTransaction,
                          $RecurringTransactionsTable
                        >(
                          currentTable: table,
                          referencedTable: $$CreditCardsTableReferences
                              ._recurringTransactionsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$CreditCardsTableReferences(
                                db,
                                table,
                                p0,
                              ).recurringTransactionsRefs,
                          currentColumn: 'code',
                          referencedColumn: 'credit_card_code',
                          typedResults: items,
                        ),
                      if (scheduledTransactionsRefs)
                        await $_getPrefetchedDataByColumns<
                          CreditCard,
                          $CreditCardsTable,
                          ScheduledTransaction,
                          $ScheduledTransactionsTable
                        >(
                          currentTable: table,
                          referencedTable: $$CreditCardsTableReferences
                              ._scheduledTransactionsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$CreditCardsTableReferences(
                                db,
                                table,
                                p0,
                              ).scheduledTransactionsRefs,
                          currentColumn: 'code',
                          referencedColumn: 'credit_card_code',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$CreditCardsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CreditCardsTable,
      CreditCard,
      $$CreditCardsTableFilterComposer,
      $$CreditCardsTableOrderingComposer,
      $$CreditCardsTableAnnotationComposer,
      $$CreditCardsTableCreateCompanionBuilder,
      $$CreditCardsTableUpdateCompanionBuilder,
      (CreditCard, $$CreditCardsTableReferences),
      CreditCard,
      PrefetchHooks Function({
        bool userCode,
        bool invoicesRefs,
        bool recurringTransactionsRefs,
        bool scheduledTransactionsRefs,
      })
    >;
typedef $$InvoicesTableCreateCompanionBuilder =
    InvoicesCompanion Function({
      Value<int> code,
      required int creditCardCode,
      required int referenceMonth,
      required int referenceYear,
      required InvoiceStatus status,
      Value<DateTime?> paidAt,
    });
typedef $$InvoicesTableUpdateCompanionBuilder =
    InvoicesCompanion Function({
      Value<int> code,
      Value<int> creditCardCode,
      Value<int> referenceMonth,
      Value<int> referenceYear,
      Value<InvoiceStatus> status,
      Value<DateTime?> paidAt,
    });

final class $$InvoicesTableReferences
    extends BaseReferences<_$AppDatabase, $InvoicesTable, Invoice> {
  $$InvoicesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $CreditCardsTable _creditCardCodeTable(_$AppDatabase db) => db
      .creditCards
      .createAlias('invoices__credit_card_code__credit_cards__code');

  $$CreditCardsTableProcessedTableManager get creditCardCode {
    final $_column = $_itemColumn<int>('credit_card_code')!;

    final manager = $$CreditCardsTableTableManager(
      $_db,
      $_db.creditCards,
    ).filter((f) => f.code.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_creditCardCodeTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$ExpensesTable, List<Expense>> _expensesRefsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.expenses,
    aliasName: 'invoices__code__expenses__invoice_code',
  );

  $$ExpensesTableProcessedTableManager get expensesRefs {
    final manager = $$ExpensesTableTableManager(
      $_db,
      $_db.expenses,
    ).filter((f) => f.invoiceCode.code.sqlEquals($_itemColumn<int>('code')!));

    final cache = $_typedResult.readTableOrNull(_expensesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$InvoicesTableFilterComposer
    extends Composer<_$AppDatabase, $InvoicesTable> {
  $$InvoicesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get code => $composableBuilder(
    column: $table.code,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get referenceMonth => $composableBuilder(
    column: $table.referenceMonth,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get referenceYear => $composableBuilder(
    column: $table.referenceYear,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<InvoiceStatus, InvoiceStatus, String>
  get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<DateTime> get paidAt => $composableBuilder(
    column: $table.paidAt,
    builder: (column) => ColumnFilters(column),
  );

  $$CreditCardsTableFilterComposer get creditCardCode {
    final $$CreditCardsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.creditCardCode,
      referencedTable: $db.creditCards,
      getReferencedColumn: (t) => t.code,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CreditCardsTableFilterComposer(
            $db: $db,
            $table: $db.creditCards,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> expensesRefs(
    Expression<bool> Function($$ExpensesTableFilterComposer f) f,
  ) {
    final $$ExpensesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.code,
      referencedTable: $db.expenses,
      getReferencedColumn: (t) => t.invoiceCode,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ExpensesTableFilterComposer(
            $db: $db,
            $table: $db.expenses,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$InvoicesTableOrderingComposer
    extends Composer<_$AppDatabase, $InvoicesTable> {
  $$InvoicesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get code => $composableBuilder(
    column: $table.code,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get referenceMonth => $composableBuilder(
    column: $table.referenceMonth,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get referenceYear => $composableBuilder(
    column: $table.referenceYear,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get paidAt => $composableBuilder(
    column: $table.paidAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$CreditCardsTableOrderingComposer get creditCardCode {
    final $$CreditCardsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.creditCardCode,
      referencedTable: $db.creditCards,
      getReferencedColumn: (t) => t.code,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CreditCardsTableOrderingComposer(
            $db: $db,
            $table: $db.creditCards,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$InvoicesTableAnnotationComposer
    extends Composer<_$AppDatabase, $InvoicesTable> {
  $$InvoicesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get code =>
      $composableBuilder(column: $table.code, builder: (column) => column);

  GeneratedColumn<int> get referenceMonth => $composableBuilder(
    column: $table.referenceMonth,
    builder: (column) => column,
  );

  GeneratedColumn<int> get referenceYear => $composableBuilder(
    column: $table.referenceYear,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<InvoiceStatus, String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<DateTime> get paidAt =>
      $composableBuilder(column: $table.paidAt, builder: (column) => column);

  $$CreditCardsTableAnnotationComposer get creditCardCode {
    final $$CreditCardsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.creditCardCode,
      referencedTable: $db.creditCards,
      getReferencedColumn: (t) => t.code,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CreditCardsTableAnnotationComposer(
            $db: $db,
            $table: $db.creditCards,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> expensesRefs<T extends Object>(
    Expression<T> Function($$ExpensesTableAnnotationComposer a) f,
  ) {
    final $$ExpensesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.code,
      referencedTable: $db.expenses,
      getReferencedColumn: (t) => t.invoiceCode,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ExpensesTableAnnotationComposer(
            $db: $db,
            $table: $db.expenses,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$InvoicesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $InvoicesTable,
          Invoice,
          $$InvoicesTableFilterComposer,
          $$InvoicesTableOrderingComposer,
          $$InvoicesTableAnnotationComposer,
          $$InvoicesTableCreateCompanionBuilder,
          $$InvoicesTableUpdateCompanionBuilder,
          (Invoice, $$InvoicesTableReferences),
          Invoice,
          PrefetchHooks Function({bool creditCardCode, bool expensesRefs})
        > {
  $$InvoicesTableTableManager(_$AppDatabase db, $InvoicesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$InvoicesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$InvoicesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$InvoicesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> code = const Value.absent(),
                Value<int> creditCardCode = const Value.absent(),
                Value<int> referenceMonth = const Value.absent(),
                Value<int> referenceYear = const Value.absent(),
                Value<InvoiceStatus> status = const Value.absent(),
                Value<DateTime?> paidAt = const Value.absent(),
              }) => InvoicesCompanion(
                code: code,
                creditCardCode: creditCardCode,
                referenceMonth: referenceMonth,
                referenceYear: referenceYear,
                status: status,
                paidAt: paidAt,
              ),
          createCompanionCallback:
              ({
                Value<int> code = const Value.absent(),
                required int creditCardCode,
                required int referenceMonth,
                required int referenceYear,
                required InvoiceStatus status,
                Value<DateTime?> paidAt = const Value.absent(),
              }) => InvoicesCompanion.insert(
                code: code,
                creditCardCode: creditCardCode,
                referenceMonth: referenceMonth,
                referenceYear: referenceYear,
                status: status,
                paidAt: paidAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$InvoicesTable, Invoice>(table),
                  $$InvoicesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({creditCardCode = false, expensesRefs = false}) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [if (expensesRefs) db.expenses],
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
                        if (creditCardCode) {
                          state =
                              state.withJoin(
                                    currentTable: table,
                                    currentColumn: table.creditCardCode,
                                    referencedTable: $$InvoicesTableReferences
                                        ._creditCardCodeTable(db),
                                    referencedColumn: $$InvoicesTableReferences
                                        ._creditCardCodeTable(db)
                                        .code,
                                  )
                                  as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (expensesRefs)
                        await $_getPrefetchedDataByColumns<
                          Invoice,
                          $InvoicesTable,
                          Expense,
                          $ExpensesTable
                        >(
                          currentTable: table,
                          referencedTable: $$InvoicesTableReferences
                              ._expensesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$InvoicesTableReferences(
                                db,
                                table,
                                p0,
                              ).expensesRefs,
                          currentColumn: 'code',
                          referencedColumn: 'invoice_code',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$InvoicesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $InvoicesTable,
      Invoice,
      $$InvoicesTableFilterComposer,
      $$InvoicesTableOrderingComposer,
      $$InvoicesTableAnnotationComposer,
      $$InvoicesTableCreateCompanionBuilder,
      $$InvoicesTableUpdateCompanionBuilder,
      (Invoice, $$InvoicesTableReferences),
      Invoice,
      PrefetchHooks Function({bool creditCardCode, bool expensesRefs})
    >;
typedef $$ExpensesTableCreateCompanionBuilder =
    ExpensesCompanion Function({
      Value<int> code,
      required int userCode,
      required String type,
      required int valueCents,
      required DateTime date,
      required PaymentMethod paymentMethod,
      Value<int?> invoiceCode,
      Value<int?> categoryCode,
      Value<int?> subcategoryCode,
      Value<String> institution,
    });
typedef $$ExpensesTableUpdateCompanionBuilder =
    ExpensesCompanion Function({
      Value<int> code,
      Value<int> userCode,
      Value<String> type,
      Value<int> valueCents,
      Value<DateTime> date,
      Value<PaymentMethod> paymentMethod,
      Value<int?> invoiceCode,
      Value<int?> categoryCode,
      Value<int?> subcategoryCode,
      Value<String> institution,
    });

final class $$ExpensesTableReferences
    extends BaseReferences<_$AppDatabase, $ExpensesTable, Expense> {
  $$ExpensesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $UsersTable _userCodeTable(_$AppDatabase db) =>
      db.users.createAlias('expenses__user_code__users__code');

  $$UsersTableProcessedTableManager get userCode {
    final $_column = $_itemColumn<int>('user_code')!;

    final manager = $$UsersTableTableManager(
      $_db,
      $_db.users,
    ).filter((f) => f.code.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_userCodeTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $InvoicesTable _invoiceCodeTable(_$AppDatabase db) =>
      db.invoices.createAlias('expenses__invoice_code__invoices__code');

  $$InvoicesTableProcessedTableManager? get invoiceCode {
    final $_column = $_itemColumn<int>('invoice_code');
    if ($_column == null) return null;
    final manager = $$InvoicesTableTableManager(
      $_db,
      $_db.invoices,
    ).filter((f) => f.code.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_invoiceCodeTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $ExpenseCategoriesTable _categoryCodeTable(_$AppDatabase db) => db
      .expenseCategories
      .createAlias('expenses__category_code__expense_categories__code');

  $$ExpenseCategoriesTableProcessedTableManager? get categoryCode {
    final $_column = $_itemColumn<int>('category_code');
    if ($_column == null) return null;
    final manager = $$ExpenseCategoriesTableTableManager(
      $_db,
      $_db.expenseCategories,
    ).filter((f) => f.code.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_categoryCodeTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $ExpenseSubcategoriesTable _subcategoryCodeTable(_$AppDatabase db) =>
      db.expenseSubcategories.createAlias(
        'expenses__subcategory_code__expense_subcategories__code',
      );

  $$ExpenseSubcategoriesTableProcessedTableManager? get subcategoryCode {
    final $_column = $_itemColumn<int>('subcategory_code');
    if ($_column == null) return null;
    final manager = $$ExpenseSubcategoriesTableTableManager(
      $_db,
      $_db.expenseSubcategories,
    ).filter((f) => f.code.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_subcategoryCodeTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$ExpensesTableFilterComposer
    extends Composer<_$AppDatabase, $ExpensesTable> {
  $$ExpensesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get code => $composableBuilder(
    column: $table.code,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get valueCents => $composableBuilder(
    column: $table.valueCents,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<PaymentMethod, PaymentMethod, String>
  get paymentMethod => $composableBuilder(
    column: $table.paymentMethod,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<String> get institution => $composableBuilder(
    column: $table.institution,
    builder: (column) => ColumnFilters(column),
  );

  $$UsersTableFilterComposer get userCode {
    final $$UsersTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.userCode,
      referencedTable: $db.users,
      getReferencedColumn: (t) => t.code,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$UsersTableFilterComposer(
            $db: $db,
            $table: $db.users,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$InvoicesTableFilterComposer get invoiceCode {
    final $$InvoicesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.invoiceCode,
      referencedTable: $db.invoices,
      getReferencedColumn: (t) => t.code,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$InvoicesTableFilterComposer(
            $db: $db,
            $table: $db.invoices,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ExpenseCategoriesTableFilterComposer get categoryCode {
    final $$ExpenseCategoriesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.categoryCode,
      referencedTable: $db.expenseCategories,
      getReferencedColumn: (t) => t.code,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ExpenseCategoriesTableFilterComposer(
            $db: $db,
            $table: $db.expenseCategories,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ExpenseSubcategoriesTableFilterComposer get subcategoryCode {
    final $$ExpenseSubcategoriesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.subcategoryCode,
      referencedTable: $db.expenseSubcategories,
      getReferencedColumn: (t) => t.code,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ExpenseSubcategoriesTableFilterComposer(
            $db: $db,
            $table: $db.expenseSubcategories,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ExpensesTableOrderingComposer
    extends Composer<_$AppDatabase, $ExpensesTable> {
  $$ExpensesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get code => $composableBuilder(
    column: $table.code,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get valueCents => $composableBuilder(
    column: $table.valueCents,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get paymentMethod => $composableBuilder(
    column: $table.paymentMethod,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get institution => $composableBuilder(
    column: $table.institution,
    builder: (column) => ColumnOrderings(column),
  );

  $$UsersTableOrderingComposer get userCode {
    final $$UsersTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.userCode,
      referencedTable: $db.users,
      getReferencedColumn: (t) => t.code,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$UsersTableOrderingComposer(
            $db: $db,
            $table: $db.users,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$InvoicesTableOrderingComposer get invoiceCode {
    final $$InvoicesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.invoiceCode,
      referencedTable: $db.invoices,
      getReferencedColumn: (t) => t.code,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$InvoicesTableOrderingComposer(
            $db: $db,
            $table: $db.invoices,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ExpenseCategoriesTableOrderingComposer get categoryCode {
    final $$ExpenseCategoriesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.categoryCode,
      referencedTable: $db.expenseCategories,
      getReferencedColumn: (t) => t.code,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ExpenseCategoriesTableOrderingComposer(
            $db: $db,
            $table: $db.expenseCategories,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ExpenseSubcategoriesTableOrderingComposer get subcategoryCode {
    final $$ExpenseSubcategoriesTableOrderingComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.subcategoryCode,
          referencedTable: $db.expenseSubcategories,
          getReferencedColumn: (t) => t.code,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$ExpenseSubcategoriesTableOrderingComposer(
                $db: $db,
                $table: $db.expenseSubcategories,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return composer;
  }
}

class $$ExpensesTableAnnotationComposer
    extends Composer<_$AppDatabase, $ExpensesTable> {
  $$ExpensesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get code =>
      $composableBuilder(column: $table.code, builder: (column) => column);

  GeneratedColumn<String> get type =>
      $composableBuilder(column: $table.type, builder: (column) => column);

  GeneratedColumn<int> get valueCents => $composableBuilder(
    column: $table.valueCents,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get date =>
      $composableBuilder(column: $table.date, builder: (column) => column);

  GeneratedColumnWithTypeConverter<PaymentMethod, String> get paymentMethod =>
      $composableBuilder(
        column: $table.paymentMethod,
        builder: (column) => column,
      );

  GeneratedColumn<String> get institution => $composableBuilder(
    column: $table.institution,
    builder: (column) => column,
  );

  $$UsersTableAnnotationComposer get userCode {
    final $$UsersTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.userCode,
      referencedTable: $db.users,
      getReferencedColumn: (t) => t.code,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$UsersTableAnnotationComposer(
            $db: $db,
            $table: $db.users,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$InvoicesTableAnnotationComposer get invoiceCode {
    final $$InvoicesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.invoiceCode,
      referencedTable: $db.invoices,
      getReferencedColumn: (t) => t.code,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$InvoicesTableAnnotationComposer(
            $db: $db,
            $table: $db.invoices,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ExpenseCategoriesTableAnnotationComposer get categoryCode {
    final $$ExpenseCategoriesTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.categoryCode,
          referencedTable: $db.expenseCategories,
          getReferencedColumn: (t) => t.code,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$ExpenseCategoriesTableAnnotationComposer(
                $db: $db,
                $table: $db.expenseCategories,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return composer;
  }

  $$ExpenseSubcategoriesTableAnnotationComposer get subcategoryCode {
    final $$ExpenseSubcategoriesTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.subcategoryCode,
          referencedTable: $db.expenseSubcategories,
          getReferencedColumn: (t) => t.code,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$ExpenseSubcategoriesTableAnnotationComposer(
                $db: $db,
                $table: $db.expenseSubcategories,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return composer;
  }
}

class $$ExpensesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ExpensesTable,
          Expense,
          $$ExpensesTableFilterComposer,
          $$ExpensesTableOrderingComposer,
          $$ExpensesTableAnnotationComposer,
          $$ExpensesTableCreateCompanionBuilder,
          $$ExpensesTableUpdateCompanionBuilder,
          (Expense, $$ExpensesTableReferences),
          Expense,
          PrefetchHooks Function({
            bool userCode,
            bool invoiceCode,
            bool categoryCode,
            bool subcategoryCode,
          })
        > {
  $$ExpensesTableTableManager(_$AppDatabase db, $ExpensesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ExpensesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ExpensesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ExpensesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> code = const Value.absent(),
                Value<int> userCode = const Value.absent(),
                Value<String> type = const Value.absent(),
                Value<int> valueCents = const Value.absent(),
                Value<DateTime> date = const Value.absent(),
                Value<PaymentMethod> paymentMethod = const Value.absent(),
                Value<int?> invoiceCode = const Value.absent(),
                Value<int?> categoryCode = const Value.absent(),
                Value<int?> subcategoryCode = const Value.absent(),
                Value<String> institution = const Value.absent(),
              }) => ExpensesCompanion(
                code: code,
                userCode: userCode,
                type: type,
                valueCents: valueCents,
                date: date,
                paymentMethod: paymentMethod,
                invoiceCode: invoiceCode,
                categoryCode: categoryCode,
                subcategoryCode: subcategoryCode,
                institution: institution,
              ),
          createCompanionCallback:
              ({
                Value<int> code = const Value.absent(),
                required int userCode,
                required String type,
                required int valueCents,
                required DateTime date,
                required PaymentMethod paymentMethod,
                Value<int?> invoiceCode = const Value.absent(),
                Value<int?> categoryCode = const Value.absent(),
                Value<int?> subcategoryCode = const Value.absent(),
                Value<String> institution = const Value.absent(),
              }) => ExpensesCompanion.insert(
                code: code,
                userCode: userCode,
                type: type,
                valueCents: valueCents,
                date: date,
                paymentMethod: paymentMethod,
                invoiceCode: invoiceCode,
                categoryCode: categoryCode,
                subcategoryCode: subcategoryCode,
                institution: institution,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ExpensesTable, Expense>(table),
                  $$ExpensesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                userCode = false,
                invoiceCode = false,
                categoryCode = false,
                subcategoryCode = false,
              }) {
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
                        if (userCode) {
                          state =
                              state.withJoin(
                                    currentTable: table,
                                    currentColumn: table.userCode,
                                    referencedTable: $$ExpensesTableReferences
                                        ._userCodeTable(db),
                                    referencedColumn: $$ExpensesTableReferences
                                        ._userCodeTable(db)
                                        .code,
                                  )
                                  as T;
                        }
                        if (invoiceCode) {
                          state =
                              state.withJoin(
                                    currentTable: table,
                                    currentColumn: table.invoiceCode,
                                    referencedTable: $$ExpensesTableReferences
                                        ._invoiceCodeTable(db),
                                    referencedColumn: $$ExpensesTableReferences
                                        ._invoiceCodeTable(db)
                                        .code,
                                  )
                                  as T;
                        }
                        if (categoryCode) {
                          state =
                              state.withJoin(
                                    currentTable: table,
                                    currentColumn: table.categoryCode,
                                    referencedTable: $$ExpensesTableReferences
                                        ._categoryCodeTable(db),
                                    referencedColumn: $$ExpensesTableReferences
                                        ._categoryCodeTable(db)
                                        .code,
                                  )
                                  as T;
                        }
                        if (subcategoryCode) {
                          state =
                              state.withJoin(
                                    currentTable: table,
                                    currentColumn: table.subcategoryCode,
                                    referencedTable: $$ExpensesTableReferences
                                        ._subcategoryCodeTable(db),
                                    referencedColumn: $$ExpensesTableReferences
                                        ._subcategoryCodeTable(db)
                                        .code,
                                  )
                                  as T;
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

typedef $$ExpensesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ExpensesTable,
      Expense,
      $$ExpensesTableFilterComposer,
      $$ExpensesTableOrderingComposer,
      $$ExpensesTableAnnotationComposer,
      $$ExpensesTableCreateCompanionBuilder,
      $$ExpensesTableUpdateCompanionBuilder,
      (Expense, $$ExpensesTableReferences),
      Expense,
      PrefetchHooks Function({
        bool userCode,
        bool invoiceCode,
        bool categoryCode,
        bool subcategoryCode,
      })
    >;
typedef $$RecurringTransactionsTableCreateCompanionBuilder =
    RecurringTransactionsCompanion Function({
      Value<int> code,
      required int userCode,
      required RecurringKind kind,
      required String title,
      required int valueCents,
      required int dayOfMonth,
      required DateTime nextDueDate,
      Value<bool> active,
      Value<int?> categoryCode,
      Value<int?> subcategoryCode,
      Value<PaymentMethod?> paymentMethod,
      Value<int?> creditCardCode,
      Value<String?> institution,
      Value<String?> source,
      Value<String?> incomeType,
    });
typedef $$RecurringTransactionsTableUpdateCompanionBuilder =
    RecurringTransactionsCompanion Function({
      Value<int> code,
      Value<int> userCode,
      Value<RecurringKind> kind,
      Value<String> title,
      Value<int> valueCents,
      Value<int> dayOfMonth,
      Value<DateTime> nextDueDate,
      Value<bool> active,
      Value<int?> categoryCode,
      Value<int?> subcategoryCode,
      Value<PaymentMethod?> paymentMethod,
      Value<int?> creditCardCode,
      Value<String?> institution,
      Value<String?> source,
      Value<String?> incomeType,
    });

final class $$RecurringTransactionsTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $RecurringTransactionsTable,
          RecurringTransaction
        > {
  $$RecurringTransactionsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $UsersTable _userCodeTable(_$AppDatabase db) =>
      db.users.createAlias('recurring_transactions__user_code__users__code');

  $$UsersTableProcessedTableManager get userCode {
    final $_column = $_itemColumn<int>('user_code')!;

    final manager = $$UsersTableTableManager(
      $_db,
      $_db.users,
    ).filter((f) => f.code.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_userCodeTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $ExpenseCategoriesTable _categoryCodeTable(_$AppDatabase db) =>
      db.expenseCategories.createAlias(
        'recurring_transactions__category_code__expense_categories__code',
      );

  $$ExpenseCategoriesTableProcessedTableManager? get categoryCode {
    final $_column = $_itemColumn<int>('category_code');
    if ($_column == null) return null;
    final manager = $$ExpenseCategoriesTableTableManager(
      $_db,
      $_db.expenseCategories,
    ).filter((f) => f.code.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_categoryCodeTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $ExpenseSubcategoriesTable _subcategoryCodeTable(_$AppDatabase db) =>
      db.expenseSubcategories.createAlias(
        'recurring_transactions__subcategory_code__expense_subcategories__code',
      );

  $$ExpenseSubcategoriesTableProcessedTableManager? get subcategoryCode {
    final $_column = $_itemColumn<int>('subcategory_code');
    if ($_column == null) return null;
    final manager = $$ExpenseSubcategoriesTableTableManager(
      $_db,
      $_db.expenseSubcategories,
    ).filter((f) => f.code.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_subcategoryCodeTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $CreditCardsTable _creditCardCodeTable(_$AppDatabase db) =>
      db.creditCards.createAlias(
        'recurring_transactions__credit_card_code__credit_cards__code',
      );

  $$CreditCardsTableProcessedTableManager? get creditCardCode {
    final $_column = $_itemColumn<int>('credit_card_code');
    if ($_column == null) return null;
    final manager = $$CreditCardsTableTableManager(
      $_db,
      $_db.creditCards,
    ).filter((f) => f.code.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_creditCardCodeTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$RecurringTransactionsTableFilterComposer
    extends Composer<_$AppDatabase, $RecurringTransactionsTable> {
  $$RecurringTransactionsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get code => $composableBuilder(
    column: $table.code,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<RecurringKind, RecurringKind, String>
  get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get valueCents => $composableBuilder(
    column: $table.valueCents,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get dayOfMonth => $composableBuilder(
    column: $table.dayOfMonth,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get nextDueDate => $composableBuilder(
    column: $table.nextDueDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get active => $composableBuilder(
    column: $table.active,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<PaymentMethod?, PaymentMethod, String>
  get paymentMethod => $composableBuilder(
    column: $table.paymentMethod,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<String> get institution => $composableBuilder(
    column: $table.institution,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get incomeType => $composableBuilder(
    column: $table.incomeType,
    builder: (column) => ColumnFilters(column),
  );

  $$UsersTableFilterComposer get userCode {
    final $$UsersTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.userCode,
      referencedTable: $db.users,
      getReferencedColumn: (t) => t.code,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$UsersTableFilterComposer(
            $db: $db,
            $table: $db.users,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ExpenseCategoriesTableFilterComposer get categoryCode {
    final $$ExpenseCategoriesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.categoryCode,
      referencedTable: $db.expenseCategories,
      getReferencedColumn: (t) => t.code,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ExpenseCategoriesTableFilterComposer(
            $db: $db,
            $table: $db.expenseCategories,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ExpenseSubcategoriesTableFilterComposer get subcategoryCode {
    final $$ExpenseSubcategoriesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.subcategoryCode,
      referencedTable: $db.expenseSubcategories,
      getReferencedColumn: (t) => t.code,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ExpenseSubcategoriesTableFilterComposer(
            $db: $db,
            $table: $db.expenseSubcategories,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$CreditCardsTableFilterComposer get creditCardCode {
    final $$CreditCardsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.creditCardCode,
      referencedTable: $db.creditCards,
      getReferencedColumn: (t) => t.code,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CreditCardsTableFilterComposer(
            $db: $db,
            $table: $db.creditCards,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$RecurringTransactionsTableOrderingComposer
    extends Composer<_$AppDatabase, $RecurringTransactionsTable> {
  $$RecurringTransactionsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get code => $composableBuilder(
    column: $table.code,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get valueCents => $composableBuilder(
    column: $table.valueCents,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get dayOfMonth => $composableBuilder(
    column: $table.dayOfMonth,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get nextDueDate => $composableBuilder(
    column: $table.nextDueDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get active => $composableBuilder(
    column: $table.active,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get paymentMethod => $composableBuilder(
    column: $table.paymentMethod,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get institution => $composableBuilder(
    column: $table.institution,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get incomeType => $composableBuilder(
    column: $table.incomeType,
    builder: (column) => ColumnOrderings(column),
  );

  $$UsersTableOrderingComposer get userCode {
    final $$UsersTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.userCode,
      referencedTable: $db.users,
      getReferencedColumn: (t) => t.code,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$UsersTableOrderingComposer(
            $db: $db,
            $table: $db.users,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ExpenseCategoriesTableOrderingComposer get categoryCode {
    final $$ExpenseCategoriesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.categoryCode,
      referencedTable: $db.expenseCategories,
      getReferencedColumn: (t) => t.code,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ExpenseCategoriesTableOrderingComposer(
            $db: $db,
            $table: $db.expenseCategories,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ExpenseSubcategoriesTableOrderingComposer get subcategoryCode {
    final $$ExpenseSubcategoriesTableOrderingComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.subcategoryCode,
          referencedTable: $db.expenseSubcategories,
          getReferencedColumn: (t) => t.code,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$ExpenseSubcategoriesTableOrderingComposer(
                $db: $db,
                $table: $db.expenseSubcategories,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return composer;
  }

  $$CreditCardsTableOrderingComposer get creditCardCode {
    final $$CreditCardsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.creditCardCode,
      referencedTable: $db.creditCards,
      getReferencedColumn: (t) => t.code,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CreditCardsTableOrderingComposer(
            $db: $db,
            $table: $db.creditCards,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$RecurringTransactionsTableAnnotationComposer
    extends Composer<_$AppDatabase, $RecurringTransactionsTable> {
  $$RecurringTransactionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get code =>
      $composableBuilder(column: $table.code, builder: (column) => column);

  GeneratedColumnWithTypeConverter<RecurringKind, String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<int> get valueCents => $composableBuilder(
    column: $table.valueCents,
    builder: (column) => column,
  );

  GeneratedColumn<int> get dayOfMonth => $composableBuilder(
    column: $table.dayOfMonth,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get nextDueDate => $composableBuilder(
    column: $table.nextDueDate,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get active =>
      $composableBuilder(column: $table.active, builder: (column) => column);

  GeneratedColumnWithTypeConverter<PaymentMethod?, String> get paymentMethod =>
      $composableBuilder(
        column: $table.paymentMethod,
        builder: (column) => column,
      );

  GeneratedColumn<String> get institution => $composableBuilder(
    column: $table.institution,
    builder: (column) => column,
  );

  GeneratedColumn<String> get source =>
      $composableBuilder(column: $table.source, builder: (column) => column);

  GeneratedColumn<String> get incomeType => $composableBuilder(
    column: $table.incomeType,
    builder: (column) => column,
  );

  $$UsersTableAnnotationComposer get userCode {
    final $$UsersTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.userCode,
      referencedTable: $db.users,
      getReferencedColumn: (t) => t.code,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$UsersTableAnnotationComposer(
            $db: $db,
            $table: $db.users,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ExpenseCategoriesTableAnnotationComposer get categoryCode {
    final $$ExpenseCategoriesTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.categoryCode,
          referencedTable: $db.expenseCategories,
          getReferencedColumn: (t) => t.code,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$ExpenseCategoriesTableAnnotationComposer(
                $db: $db,
                $table: $db.expenseCategories,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return composer;
  }

  $$ExpenseSubcategoriesTableAnnotationComposer get subcategoryCode {
    final $$ExpenseSubcategoriesTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.subcategoryCode,
          referencedTable: $db.expenseSubcategories,
          getReferencedColumn: (t) => t.code,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$ExpenseSubcategoriesTableAnnotationComposer(
                $db: $db,
                $table: $db.expenseSubcategories,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return composer;
  }

  $$CreditCardsTableAnnotationComposer get creditCardCode {
    final $$CreditCardsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.creditCardCode,
      referencedTable: $db.creditCards,
      getReferencedColumn: (t) => t.code,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CreditCardsTableAnnotationComposer(
            $db: $db,
            $table: $db.creditCards,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$RecurringTransactionsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $RecurringTransactionsTable,
          RecurringTransaction,
          $$RecurringTransactionsTableFilterComposer,
          $$RecurringTransactionsTableOrderingComposer,
          $$RecurringTransactionsTableAnnotationComposer,
          $$RecurringTransactionsTableCreateCompanionBuilder,
          $$RecurringTransactionsTableUpdateCompanionBuilder,
          (RecurringTransaction, $$RecurringTransactionsTableReferences),
          RecurringTransaction,
          PrefetchHooks Function({
            bool userCode,
            bool categoryCode,
            bool subcategoryCode,
            bool creditCardCode,
          })
        > {
  $$RecurringTransactionsTableTableManager(
    _$AppDatabase db,
    $RecurringTransactionsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$RecurringTransactionsTableFilterComposer(
                $db: db,
                $table: table,
              ),
          createOrderingComposer: () =>
              $$RecurringTransactionsTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$RecurringTransactionsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> code = const Value.absent(),
                Value<int> userCode = const Value.absent(),
                Value<RecurringKind> kind = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<int> valueCents = const Value.absent(),
                Value<int> dayOfMonth = const Value.absent(),
                Value<DateTime> nextDueDate = const Value.absent(),
                Value<bool> active = const Value.absent(),
                Value<int?> categoryCode = const Value.absent(),
                Value<int?> subcategoryCode = const Value.absent(),
                Value<PaymentMethod?> paymentMethod = const Value.absent(),
                Value<int?> creditCardCode = const Value.absent(),
                Value<String?> institution = const Value.absent(),
                Value<String?> source = const Value.absent(),
                Value<String?> incomeType = const Value.absent(),
              }) => RecurringTransactionsCompanion(
                code: code,
                userCode: userCode,
                kind: kind,
                title: title,
                valueCents: valueCents,
                dayOfMonth: dayOfMonth,
                nextDueDate: nextDueDate,
                active: active,
                categoryCode: categoryCode,
                subcategoryCode: subcategoryCode,
                paymentMethod: paymentMethod,
                creditCardCode: creditCardCode,
                institution: institution,
                source: source,
                incomeType: incomeType,
              ),
          createCompanionCallback:
              ({
                Value<int> code = const Value.absent(),
                required int userCode,
                required RecurringKind kind,
                required String title,
                required int valueCents,
                required int dayOfMonth,
                required DateTime nextDueDate,
                Value<bool> active = const Value.absent(),
                Value<int?> categoryCode = const Value.absent(),
                Value<int?> subcategoryCode = const Value.absent(),
                Value<PaymentMethod?> paymentMethod = const Value.absent(),
                Value<int?> creditCardCode = const Value.absent(),
                Value<String?> institution = const Value.absent(),
                Value<String?> source = const Value.absent(),
                Value<String?> incomeType = const Value.absent(),
              }) => RecurringTransactionsCompanion.insert(
                code: code,
                userCode: userCode,
                kind: kind,
                title: title,
                valueCents: valueCents,
                dayOfMonth: dayOfMonth,
                nextDueDate: nextDueDate,
                active: active,
                categoryCode: categoryCode,
                subcategoryCode: subcategoryCode,
                paymentMethod: paymentMethod,
                creditCardCode: creditCardCode,
                institution: institution,
                source: source,
                incomeType: incomeType,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<
                    $RecurringTransactionsTable,
                    RecurringTransaction
                  >(table),
                  $$RecurringTransactionsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                userCode = false,
                categoryCode = false,
                subcategoryCode = false,
                creditCardCode = false,
              }) {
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
                        if (userCode) {
                          state =
                              state.withJoin(
                                    currentTable: table,
                                    currentColumn: table.userCode,
                                    referencedTable:
                                        $$RecurringTransactionsTableReferences
                                            ._userCodeTable(db),
                                    referencedColumn:
                                        $$RecurringTransactionsTableReferences
                                            ._userCodeTable(db)
                                            .code,
                                  )
                                  as T;
                        }
                        if (categoryCode) {
                          state =
                              state.withJoin(
                                    currentTable: table,
                                    currentColumn: table.categoryCode,
                                    referencedTable:
                                        $$RecurringTransactionsTableReferences
                                            ._categoryCodeTable(db),
                                    referencedColumn:
                                        $$RecurringTransactionsTableReferences
                                            ._categoryCodeTable(db)
                                            .code,
                                  )
                                  as T;
                        }
                        if (subcategoryCode) {
                          state =
                              state.withJoin(
                                    currentTable: table,
                                    currentColumn: table.subcategoryCode,
                                    referencedTable:
                                        $$RecurringTransactionsTableReferences
                                            ._subcategoryCodeTable(db),
                                    referencedColumn:
                                        $$RecurringTransactionsTableReferences
                                            ._subcategoryCodeTable(db)
                                            .code,
                                  )
                                  as T;
                        }
                        if (creditCardCode) {
                          state =
                              state.withJoin(
                                    currentTable: table,
                                    currentColumn: table.creditCardCode,
                                    referencedTable:
                                        $$RecurringTransactionsTableReferences
                                            ._creditCardCodeTable(db),
                                    referencedColumn:
                                        $$RecurringTransactionsTableReferences
                                            ._creditCardCodeTable(db)
                                            .code,
                                  )
                                  as T;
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

typedef $$RecurringTransactionsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $RecurringTransactionsTable,
      RecurringTransaction,
      $$RecurringTransactionsTableFilterComposer,
      $$RecurringTransactionsTableOrderingComposer,
      $$RecurringTransactionsTableAnnotationComposer,
      $$RecurringTransactionsTableCreateCompanionBuilder,
      $$RecurringTransactionsTableUpdateCompanionBuilder,
      (RecurringTransaction, $$RecurringTransactionsTableReferences),
      RecurringTransaction,
      PrefetchHooks Function({
        bool userCode,
        bool categoryCode,
        bool subcategoryCode,
        bool creditCardCode,
      })
    >;
typedef $$ScheduledTransactionsTableCreateCompanionBuilder =
    ScheduledTransactionsCompanion Function({
      Value<int> code,
      required int userCode,
      required RecurringKind kind,
      required String title,
      required int valueCents,
      required DateTime scheduledDate,
      Value<bool> executed,
      Value<DateTime?> executedAt,
      Value<int?> categoryCode,
      Value<int?> subcategoryCode,
      Value<PaymentMethod?> paymentMethod,
      Value<int?> creditCardCode,
      Value<int> installments,
      Value<String> institution,
      Value<String?> source,
      Value<String?> incomeType,
    });
typedef $$ScheduledTransactionsTableUpdateCompanionBuilder =
    ScheduledTransactionsCompanion Function({
      Value<int> code,
      Value<int> userCode,
      Value<RecurringKind> kind,
      Value<String> title,
      Value<int> valueCents,
      Value<DateTime> scheduledDate,
      Value<bool> executed,
      Value<DateTime?> executedAt,
      Value<int?> categoryCode,
      Value<int?> subcategoryCode,
      Value<PaymentMethod?> paymentMethod,
      Value<int?> creditCardCode,
      Value<int> installments,
      Value<String> institution,
      Value<String?> source,
      Value<String?> incomeType,
    });

final class $$ScheduledTransactionsTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $ScheduledTransactionsTable,
          ScheduledTransaction
        > {
  $$ScheduledTransactionsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $UsersTable _userCodeTable(_$AppDatabase db) =>
      db.users.createAlias('scheduled_transactions__user_code__users__code');

  $$UsersTableProcessedTableManager get userCode {
    final $_column = $_itemColumn<int>('user_code')!;

    final manager = $$UsersTableTableManager(
      $_db,
      $_db.users,
    ).filter((f) => f.code.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_userCodeTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $ExpenseCategoriesTable _categoryCodeTable(_$AppDatabase db) =>
      db.expenseCategories.createAlias(
        'scheduled_transactions__category_code__expense_categories__code',
      );

  $$ExpenseCategoriesTableProcessedTableManager? get categoryCode {
    final $_column = $_itemColumn<int>('category_code');
    if ($_column == null) return null;
    final manager = $$ExpenseCategoriesTableTableManager(
      $_db,
      $_db.expenseCategories,
    ).filter((f) => f.code.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_categoryCodeTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $ExpenseSubcategoriesTable _subcategoryCodeTable(_$AppDatabase db) =>
      db.expenseSubcategories.createAlias(
        'scheduled_transactions__subcategory_code__expense_subcategories__code',
      );

  $$ExpenseSubcategoriesTableProcessedTableManager? get subcategoryCode {
    final $_column = $_itemColumn<int>('subcategory_code');
    if ($_column == null) return null;
    final manager = $$ExpenseSubcategoriesTableTableManager(
      $_db,
      $_db.expenseSubcategories,
    ).filter((f) => f.code.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_subcategoryCodeTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $CreditCardsTable _creditCardCodeTable(_$AppDatabase db) =>
      db.creditCards.createAlias(
        'scheduled_transactions__credit_card_code__credit_cards__code',
      );

  $$CreditCardsTableProcessedTableManager? get creditCardCode {
    final $_column = $_itemColumn<int>('credit_card_code');
    if ($_column == null) return null;
    final manager = $$CreditCardsTableTableManager(
      $_db,
      $_db.creditCards,
    ).filter((f) => f.code.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_creditCardCodeTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$ScheduledTransactionsTableFilterComposer
    extends Composer<_$AppDatabase, $ScheduledTransactionsTable> {
  $$ScheduledTransactionsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get code => $composableBuilder(
    column: $table.code,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<RecurringKind, RecurringKind, String>
  get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get valueCents => $composableBuilder(
    column: $table.valueCents,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get scheduledDate => $composableBuilder(
    column: $table.scheduledDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get executed => $composableBuilder(
    column: $table.executed,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get executedAt => $composableBuilder(
    column: $table.executedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<PaymentMethod?, PaymentMethod, String>
  get paymentMethod => $composableBuilder(
    column: $table.paymentMethod,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<int> get installments => $composableBuilder(
    column: $table.installments,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get institution => $composableBuilder(
    column: $table.institution,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get incomeType => $composableBuilder(
    column: $table.incomeType,
    builder: (column) => ColumnFilters(column),
  );

  $$UsersTableFilterComposer get userCode {
    final $$UsersTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.userCode,
      referencedTable: $db.users,
      getReferencedColumn: (t) => t.code,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$UsersTableFilterComposer(
            $db: $db,
            $table: $db.users,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ExpenseCategoriesTableFilterComposer get categoryCode {
    final $$ExpenseCategoriesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.categoryCode,
      referencedTable: $db.expenseCategories,
      getReferencedColumn: (t) => t.code,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ExpenseCategoriesTableFilterComposer(
            $db: $db,
            $table: $db.expenseCategories,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ExpenseSubcategoriesTableFilterComposer get subcategoryCode {
    final $$ExpenseSubcategoriesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.subcategoryCode,
      referencedTable: $db.expenseSubcategories,
      getReferencedColumn: (t) => t.code,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ExpenseSubcategoriesTableFilterComposer(
            $db: $db,
            $table: $db.expenseSubcategories,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$CreditCardsTableFilterComposer get creditCardCode {
    final $$CreditCardsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.creditCardCode,
      referencedTable: $db.creditCards,
      getReferencedColumn: (t) => t.code,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CreditCardsTableFilterComposer(
            $db: $db,
            $table: $db.creditCards,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ScheduledTransactionsTableOrderingComposer
    extends Composer<_$AppDatabase, $ScheduledTransactionsTable> {
  $$ScheduledTransactionsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get code => $composableBuilder(
    column: $table.code,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get valueCents => $composableBuilder(
    column: $table.valueCents,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get scheduledDate => $composableBuilder(
    column: $table.scheduledDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get executed => $composableBuilder(
    column: $table.executed,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get executedAt => $composableBuilder(
    column: $table.executedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get paymentMethod => $composableBuilder(
    column: $table.paymentMethod,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get installments => $composableBuilder(
    column: $table.installments,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get institution => $composableBuilder(
    column: $table.institution,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get incomeType => $composableBuilder(
    column: $table.incomeType,
    builder: (column) => ColumnOrderings(column),
  );

  $$UsersTableOrderingComposer get userCode {
    final $$UsersTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.userCode,
      referencedTable: $db.users,
      getReferencedColumn: (t) => t.code,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$UsersTableOrderingComposer(
            $db: $db,
            $table: $db.users,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ExpenseCategoriesTableOrderingComposer get categoryCode {
    final $$ExpenseCategoriesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.categoryCode,
      referencedTable: $db.expenseCategories,
      getReferencedColumn: (t) => t.code,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ExpenseCategoriesTableOrderingComposer(
            $db: $db,
            $table: $db.expenseCategories,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ExpenseSubcategoriesTableOrderingComposer get subcategoryCode {
    final $$ExpenseSubcategoriesTableOrderingComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.subcategoryCode,
          referencedTable: $db.expenseSubcategories,
          getReferencedColumn: (t) => t.code,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$ExpenseSubcategoriesTableOrderingComposer(
                $db: $db,
                $table: $db.expenseSubcategories,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return composer;
  }

  $$CreditCardsTableOrderingComposer get creditCardCode {
    final $$CreditCardsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.creditCardCode,
      referencedTable: $db.creditCards,
      getReferencedColumn: (t) => t.code,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CreditCardsTableOrderingComposer(
            $db: $db,
            $table: $db.creditCards,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ScheduledTransactionsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ScheduledTransactionsTable> {
  $$ScheduledTransactionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get code =>
      $composableBuilder(column: $table.code, builder: (column) => column);

  GeneratedColumnWithTypeConverter<RecurringKind, String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<int> get valueCents => $composableBuilder(
    column: $table.valueCents,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get scheduledDate => $composableBuilder(
    column: $table.scheduledDate,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get executed =>
      $composableBuilder(column: $table.executed, builder: (column) => column);

  GeneratedColumn<DateTime> get executedAt => $composableBuilder(
    column: $table.executedAt,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<PaymentMethod?, String> get paymentMethod =>
      $composableBuilder(
        column: $table.paymentMethod,
        builder: (column) => column,
      );

  GeneratedColumn<int> get installments => $composableBuilder(
    column: $table.installments,
    builder: (column) => column,
  );

  GeneratedColumn<String> get institution => $composableBuilder(
    column: $table.institution,
    builder: (column) => column,
  );

  GeneratedColumn<String> get source =>
      $composableBuilder(column: $table.source, builder: (column) => column);

  GeneratedColumn<String> get incomeType => $composableBuilder(
    column: $table.incomeType,
    builder: (column) => column,
  );

  $$UsersTableAnnotationComposer get userCode {
    final $$UsersTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.userCode,
      referencedTable: $db.users,
      getReferencedColumn: (t) => t.code,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$UsersTableAnnotationComposer(
            $db: $db,
            $table: $db.users,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ExpenseCategoriesTableAnnotationComposer get categoryCode {
    final $$ExpenseCategoriesTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.categoryCode,
          referencedTable: $db.expenseCategories,
          getReferencedColumn: (t) => t.code,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$ExpenseCategoriesTableAnnotationComposer(
                $db: $db,
                $table: $db.expenseCategories,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return composer;
  }

  $$ExpenseSubcategoriesTableAnnotationComposer get subcategoryCode {
    final $$ExpenseSubcategoriesTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.subcategoryCode,
          referencedTable: $db.expenseSubcategories,
          getReferencedColumn: (t) => t.code,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$ExpenseSubcategoriesTableAnnotationComposer(
                $db: $db,
                $table: $db.expenseSubcategories,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return composer;
  }

  $$CreditCardsTableAnnotationComposer get creditCardCode {
    final $$CreditCardsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.creditCardCode,
      referencedTable: $db.creditCards,
      getReferencedColumn: (t) => t.code,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CreditCardsTableAnnotationComposer(
            $db: $db,
            $table: $db.creditCards,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ScheduledTransactionsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ScheduledTransactionsTable,
          ScheduledTransaction,
          $$ScheduledTransactionsTableFilterComposer,
          $$ScheduledTransactionsTableOrderingComposer,
          $$ScheduledTransactionsTableAnnotationComposer,
          $$ScheduledTransactionsTableCreateCompanionBuilder,
          $$ScheduledTransactionsTableUpdateCompanionBuilder,
          (ScheduledTransaction, $$ScheduledTransactionsTableReferences),
          ScheduledTransaction,
          PrefetchHooks Function({
            bool userCode,
            bool categoryCode,
            bool subcategoryCode,
            bool creditCardCode,
          })
        > {
  $$ScheduledTransactionsTableTableManager(
    _$AppDatabase db,
    $ScheduledTransactionsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ScheduledTransactionsTableFilterComposer(
                $db: db,
                $table: table,
              ),
          createOrderingComposer: () =>
              $$ScheduledTransactionsTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$ScheduledTransactionsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> code = const Value.absent(),
                Value<int> userCode = const Value.absent(),
                Value<RecurringKind> kind = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<int> valueCents = const Value.absent(),
                Value<DateTime> scheduledDate = const Value.absent(),
                Value<bool> executed = const Value.absent(),
                Value<DateTime?> executedAt = const Value.absent(),
                Value<int?> categoryCode = const Value.absent(),
                Value<int?> subcategoryCode = const Value.absent(),
                Value<PaymentMethod?> paymentMethod = const Value.absent(),
                Value<int?> creditCardCode = const Value.absent(),
                Value<int> installments = const Value.absent(),
                Value<String> institution = const Value.absent(),
                Value<String?> source = const Value.absent(),
                Value<String?> incomeType = const Value.absent(),
              }) => ScheduledTransactionsCompanion(
                code: code,
                userCode: userCode,
                kind: kind,
                title: title,
                valueCents: valueCents,
                scheduledDate: scheduledDate,
                executed: executed,
                executedAt: executedAt,
                categoryCode: categoryCode,
                subcategoryCode: subcategoryCode,
                paymentMethod: paymentMethod,
                creditCardCode: creditCardCode,
                installments: installments,
                institution: institution,
                source: source,
                incomeType: incomeType,
              ),
          createCompanionCallback:
              ({
                Value<int> code = const Value.absent(),
                required int userCode,
                required RecurringKind kind,
                required String title,
                required int valueCents,
                required DateTime scheduledDate,
                Value<bool> executed = const Value.absent(),
                Value<DateTime?> executedAt = const Value.absent(),
                Value<int?> categoryCode = const Value.absent(),
                Value<int?> subcategoryCode = const Value.absent(),
                Value<PaymentMethod?> paymentMethod = const Value.absent(),
                Value<int?> creditCardCode = const Value.absent(),
                Value<int> installments = const Value.absent(),
                Value<String> institution = const Value.absent(),
                Value<String?> source = const Value.absent(),
                Value<String?> incomeType = const Value.absent(),
              }) => ScheduledTransactionsCompanion.insert(
                code: code,
                userCode: userCode,
                kind: kind,
                title: title,
                valueCents: valueCents,
                scheduledDate: scheduledDate,
                executed: executed,
                executedAt: executedAt,
                categoryCode: categoryCode,
                subcategoryCode: subcategoryCode,
                paymentMethod: paymentMethod,
                creditCardCode: creditCardCode,
                installments: installments,
                institution: institution,
                source: source,
                incomeType: incomeType,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<
                    $ScheduledTransactionsTable,
                    ScheduledTransaction
                  >(table),
                  $$ScheduledTransactionsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                userCode = false,
                categoryCode = false,
                subcategoryCode = false,
                creditCardCode = false,
              }) {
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
                        if (userCode) {
                          state =
                              state.withJoin(
                                    currentTable: table,
                                    currentColumn: table.userCode,
                                    referencedTable:
                                        $$ScheduledTransactionsTableReferences
                                            ._userCodeTable(db),
                                    referencedColumn:
                                        $$ScheduledTransactionsTableReferences
                                            ._userCodeTable(db)
                                            .code,
                                  )
                                  as T;
                        }
                        if (categoryCode) {
                          state =
                              state.withJoin(
                                    currentTable: table,
                                    currentColumn: table.categoryCode,
                                    referencedTable:
                                        $$ScheduledTransactionsTableReferences
                                            ._categoryCodeTable(db),
                                    referencedColumn:
                                        $$ScheduledTransactionsTableReferences
                                            ._categoryCodeTable(db)
                                            .code,
                                  )
                                  as T;
                        }
                        if (subcategoryCode) {
                          state =
                              state.withJoin(
                                    currentTable: table,
                                    currentColumn: table.subcategoryCode,
                                    referencedTable:
                                        $$ScheduledTransactionsTableReferences
                                            ._subcategoryCodeTable(db),
                                    referencedColumn:
                                        $$ScheduledTransactionsTableReferences
                                            ._subcategoryCodeTable(db)
                                            .code,
                                  )
                                  as T;
                        }
                        if (creditCardCode) {
                          state =
                              state.withJoin(
                                    currentTable: table,
                                    currentColumn: table.creditCardCode,
                                    referencedTable:
                                        $$ScheduledTransactionsTableReferences
                                            ._creditCardCodeTable(db),
                                    referencedColumn:
                                        $$ScheduledTransactionsTableReferences
                                            ._creditCardCodeTable(db)
                                            .code,
                                  )
                                  as T;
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

typedef $$ScheduledTransactionsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ScheduledTransactionsTable,
      ScheduledTransaction,
      $$ScheduledTransactionsTableFilterComposer,
      $$ScheduledTransactionsTableOrderingComposer,
      $$ScheduledTransactionsTableAnnotationComposer,
      $$ScheduledTransactionsTableCreateCompanionBuilder,
      $$ScheduledTransactionsTableUpdateCompanionBuilder,
      (ScheduledTransaction, $$ScheduledTransactionsTableReferences),
      ScheduledTransaction,
      PrefetchHooks Function({
        bool userCode,
        bool categoryCode,
        bool subcategoryCode,
        bool creditCardCode,
      })
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$UsersTableTableManager get users =>
      $$UsersTableTableManager(_db, _db.users);
  $$ExpenseCategoriesTableTableManager get expenseCategories =>
      $$ExpenseCategoriesTableTableManager(_db, _db.expenseCategories);
  $$ExpenseSubcategoriesTableTableManager get expenseSubcategories =>
      $$ExpenseSubcategoriesTableTableManager(_db, _db.expenseSubcategories);
  $$FinancialInstitutionsTableTableManager get financialInstitutions =>
      $$FinancialInstitutionsTableTableManager(_db, _db.financialInstitutions);
  $$InvestmentCategoriesTableTableManager get investmentCategories =>
      $$InvestmentCategoriesTableTableManager(_db, _db.investmentCategories);
  $$InvestmentGoalsTableTableManager get investmentGoals =>
      $$InvestmentGoalsTableTableManager(_db, _db.investmentGoals);
  $$IncomesTableTableManager get incomes =>
      $$IncomesTableTableManager(_db, _db.incomes);
  $$InvestmentsTableTableManager get investments =>
      $$InvestmentsTableTableManager(_db, _db.investments);
  $$CreditCardsTableTableManager get creditCards =>
      $$CreditCardsTableTableManager(_db, _db.creditCards);
  $$InvoicesTableTableManager get invoices =>
      $$InvoicesTableTableManager(_db, _db.invoices);
  $$ExpensesTableTableManager get expenses =>
      $$ExpensesTableTableManager(_db, _db.expenses);
  $$RecurringTransactionsTableTableManager get recurringTransactions =>
      $$RecurringTransactionsTableTableManager(_db, _db.recurringTransactions);
  $$ScheduledTransactionsTableTableManager get scheduledTransactions =>
      $$ScheduledTransactionsTableTableManager(_db, _db.scheduledTransactions);
}
