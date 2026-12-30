// dart format width=80
// ignore_for_file: type=lint
part of 'institutions_dao.dart';

mixin _$InstitutionsDaoMixin on DatabaseAccessor<AppDatabase> {
  $UsersTable get users => attachedDatabase.users;
  $FinancialInstitutionsTable get financialInstitutions =>
      attachedDatabase.financialInstitutions;
  InstitutionsDaoManager get managers => InstitutionsDaoManager(this);
}

class InstitutionsDaoManager {
  final _$InstitutionsDaoMixin _db;
  InstitutionsDaoManager(this._db);
  $$UsersTableTableManager get users =>
      $$UsersTableTableManager(_db.attachedDatabase, _db.users);
  $$FinancialInstitutionsTableTableManager get financialInstitutions =>
      $$FinancialInstitutionsTableTableManager(
        _db.attachedDatabase,
        _db.financialInstitutions,
      );
}
