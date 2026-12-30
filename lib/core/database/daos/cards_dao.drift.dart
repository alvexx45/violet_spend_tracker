// dart format width=80
// ignore_for_file: type=lint
part of 'cards_dao.dart';

mixin _$CardsDaoMixin on DatabaseAccessor<AppDatabase> {
  $UsersTable get users => attachedDatabase.users;
  $CreditCardsTable get creditCards => attachedDatabase.creditCards;
  $InvoicesTable get invoices => attachedDatabase.invoices;
  $ExpenseCategoriesTable get expenseCategories =>
      attachedDatabase.expenseCategories;
  $ExpenseSubcategoriesTable get expenseSubcategories =>
      attachedDatabase.expenseSubcategories;
  $ExpensesTable get expenses => attachedDatabase.expenses;
  CardsDaoManager get managers => CardsDaoManager(this);
}

class CardsDaoManager {
  final _$CardsDaoMixin _db;
  CardsDaoManager(this._db);
  $$UsersTableTableManager get users =>
      $$UsersTableTableManager(_db.attachedDatabase, _db.users);
  $$CreditCardsTableTableManager get creditCards =>
      $$CreditCardsTableTableManager(_db.attachedDatabase, _db.creditCards);
  $$InvoicesTableTableManager get invoices =>
      $$InvoicesTableTableManager(_db.attachedDatabase, _db.invoices);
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
  $$ExpensesTableTableManager get expenses =>
      $$ExpensesTableTableManager(_db.attachedDatabase, _db.expenses);
}
