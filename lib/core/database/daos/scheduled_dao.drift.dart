// dart format width=80
// ignore_for_file: type=lint
part of 'scheduled_dao.dart';

mixin _$ScheduledDaoMixin on DatabaseAccessor<AppDatabase> {
  $UsersTable get users => attachedDatabase.users;
  $ExpenseCategoriesTable get expenseCategories =>
      attachedDatabase.expenseCategories;
  $ExpenseSubcategoriesTable get expenseSubcategories =>
      attachedDatabase.expenseSubcategories;
  $CreditCardsTable get creditCards => attachedDatabase.creditCards;
  $ScheduledTransactionsTable get scheduledTransactions =>
      attachedDatabase.scheduledTransactions;
  ScheduledDaoManager get managers => ScheduledDaoManager(this);
}

class ScheduledDaoManager {
  final _$ScheduledDaoMixin _db;
  ScheduledDaoManager(this._db);
  $$UsersTableTableManager get users =>
      $$UsersTableTableManager(_db.attachedDatabase, _db.users);
  $$ExpenseCategoriesTableTableManager get expenseCategories =>
      $$ExpenseCategoriesTableTableManager(
        _db.attachedDatabase,
        _db.expenseCategories,
      );
  $$ExpenseSubcategoriesTableTableManager get expenseSubcategories =>
      $$ExpenseSubcategoriesTableTableManager(
        _db.attachedDatabase,
        _db.expenseSubcategories,
      );
  $$CreditCardsTableTableManager get creditCards =>
      $$CreditCardsTableTableManager(_db.attachedDatabase, _db.creditCards);
  $$ScheduledTransactionsTableTableManager get scheduledTransactions =>
      $$ScheduledTransactionsTableTableManager(
        _db.attachedDatabase,
        _db.scheduledTransactions,
      );
}
