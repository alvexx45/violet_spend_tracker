// dart format width=80
// ignore_for_file: type=lint
part of 'transactions_dao.dart';

mixin _$TransactionsDaoMixin on DatabaseAccessor<AppDatabase> {
  $UsersTable get users => attachedDatabase.users;
  $IncomesTable get incomes => attachedDatabase.incomes;
  $CreditCardsTable get creditCards => attachedDatabase.creditCards;
  $InvoicesTable get invoices => attachedDatabase.invoices;
  $ExpenseCategoriesTable get expenseCategories =>
      attachedDatabase.expenseCategories;
  $ExpenseSubcategoriesTable get expenseSubcategories =>
      attachedDatabase.expenseSubcategories;
  $ExpensesTable get expenses => attachedDatabase.expenses;
  $InvestmentsTable get investments => attachedDatabase.investments;
  $FinancialInstitutionsTable get financialInstitutions =>
      attachedDatabase.financialInstitutions;
  TransactionsDaoManager get managers => TransactionsDaoManager(this);
}

class TransactionsDaoManager {
  final _$TransactionsDaoMixin _db;
  TransactionsDaoManager(this._db);
  $$UsersTableTableManager get users =>
      $$UsersTableTableManager(_db.attachedDatabase, _db.users);
  $$IncomesTableTableManager get incomes =>
      $$IncomesTableTableManager(_db.attachedDatabase, _db.incomes);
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
  $$InvestmentsTableTableManager get investments =>
      $$InvestmentsTableTableManager(_db.attachedDatabase, _db.investments);
  $$FinancialInstitutionsTableTableManager get financialInstitutions =>
      $$FinancialInstitutionsTableTableManager(
        _db.attachedDatabase,
        _db.financialInstitutions,
      );
}
