import 'package:drift/drift.dart';

import '../../utils/password_hasher.dart';
import '../app_database.dart';
import '../tables.dart';

part 'users_dao.drift.dart';

@DriftAccessor(tables: [Users])
class UsersDao extends DatabaseAccessor<AppDatabase> with _$UsersDaoMixin {
  UsersDao(super.db);

  Future<int> createUser({
    required String name,
    String plainPassword = '',
    bool onboardingCompleted = false,
  }) {
    return into(users).insert(
      UsersCompanion.insert(
        name: name.trim(),
        password: Value(PasswordHasher.hash(plainPassword)),
        onboardingCompleted: Value(onboardingCompleted),
      ),
    );
  }

  Future<User?> getPrimaryUser() {
    return (select(users)
          ..orderBy([(tbl) => OrderingTerm.asc(tbl.code)])
          ..limit(1))
        .getSingleOrNull();
  }

  Stream<User?> watchPrimaryUser() {
    return (select(users)
          ..orderBy([(tbl) => OrderingTerm.asc(tbl.code)])
          ..limit(1))
        .watchSingleOrNull();
  }

  Future<User> ensureDefaultUser() async {
    final existing = await getPrimaryUser();
    if (existing != null) {
      return existing;
    }
    final code = await createUser(
      name: 'Usuário',
      onboardingCompleted: false,
    );
    return (select(users)..where((tbl) => tbl.code.equals(code))).getSingle();
  }

  Future<void> updateName({
    required int userCode,
    required String name,
  }) async {
    await (update(users)..where((tbl) => tbl.code.equals(userCode))).write(
      UsersCompanion(
        name: Value(name.trim()),
      ),
    );
  }

  Future<void> completeOnboarding({
    required int userCode,
    required String name,
  }) async {
    await (update(users)..where((tbl) => tbl.code.equals(userCode))).write(
      UsersCompanion(
        name: Value(name.trim()),
        onboardingCompleted: const Value(true),
      ),
    );
  }

  Future<void> updateLockPassword({
    required int userCode,
    required String plainPassword,
  }) async {
    await (update(users)..where((tbl) => tbl.code.equals(userCode))).write(
      UsersCompanion(
        password: Value(PasswordHasher.hash(plainPassword)),
      ),
    );
  }

  Future<bool> verifyUserPassword({
    required int userCode,
    required String plainPassword,
  }) async {
    final user = await (select(users)..where((tbl) => tbl.code.equals(userCode)))
        .getSingleOrNull();
    if (user == null) {
      return false;
    }
    return PasswordHasher.verify(plainPassword, user.password);
  }
}
