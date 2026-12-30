// dart format width=80
// ignore_for_file: type=lint
part of 'investments_dao.dart';

mixin _$InvestmentsDaoMixin on DatabaseAccessor<AppDatabase> {
  $UsersTable get users => attachedDatabase.users;
  $InvestmentsTable get investments => attachedDatabase.investments;
  $InvestmentCategoriesTable get investmentCategories =>
      attachedDatabase.investmentCategories;
  $InvestmentGoalsTable get investmentGoals => attachedDatabase.investmentGoals;
  InvestmentsDaoManager get managers => InvestmentsDaoManager(this);
}

class InvestmentsDaoManager {
  final _$InvestmentsDaoMixin _db;
  InvestmentsDaoManager(this._db);
  $$UsersTableTableManager get users =>
      $$UsersTableTableManager(_db.attachedDatabase, _db.users);
  $$InvestmentsTableTableManager get investments =>
      $$InvestmentsTableTableManager(_db.attachedDatabase, _db.investments);
  $$InvestmentCategoriesTableTableManager get investmentCategories =>
      $$InvestmentCategoriesTableTableManager(
        _db.attachedDatabase,
        _db.investmentCategories,
      );
  $$InvestmentGoalsTableTableManager get investmentGoals =>
      $$InvestmentGoalsTableTableManager(
        _db.attachedDatabase,
        _db.investmentGoals,
      );
}
