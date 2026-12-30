// dart format width=80
// ignore_for_file: type=lint
part of 'categories_dao.dart';

mixin _$CategoriesDaoMixin on DatabaseAccessor<AppDatabase> {
  $UsersTable get users => attachedDatabase.users;
  $ExpenseCategoriesTable get expenseCategories =>
      attachedDatabase.expenseCategories;
  $ExpenseSubcategoriesTable get expenseSubcategories =>
      attachedDatabase.expenseSubcategories;
  CategoriesDaoManager get managers => CategoriesDaoManager(this);
}

class CategoriesDaoManager {
  final _$CategoriesDaoMixin _db;
  CategoriesDaoManager(this._db);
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
}
