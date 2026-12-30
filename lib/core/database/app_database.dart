import 'package:drift/drift.dart';
import 'package:drift/native.dart';

import 'daos/cards_dao.dart';
import 'daos/categories_dao.dart';
import 'daos/institutions_dao.dart';
import 'daos/investments_dao.dart';
import 'daos/recurring_dao.dart';
import 'daos/transactions_dao.dart';
import 'daos/users_dao.dart';
import 'enums.dart';
import 'services/database_backup_service.dart';
import 'tables.dart';

part 'app_database.drift.dart';

@DriftDatabase(
  tables: [
    Users,
    ExpenseCategories,
    ExpenseSubcategories,
    FinancialInstitutions,
    InvestmentCategories,
    InvestmentGoals,
    Incomes,
    Investments,
    CreditCards,
    Invoices,
    Expenses,
    RecurringTransactions,
  ],
  daos: [
    UsersDao,
    CategoriesDao,
    InstitutionsDao,
    TransactionsDao,
    CardsDao,
    InvestmentsDao,
    RecurringDao,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase({
    QueryExecutor? executor,
    this.seedDefaultUser = true,
  }) : super(executor ?? _openDefaultConnection());

  factory AppDatabase.inMemory({bool seedDefaultUser = false}) {
    return AppDatabase(
      executor: NativeDatabase.memory(),
      seedDefaultUser: seedDefaultUser,
    );
  }

  final bool seedDefaultUser;

  @override
  int get schemaVersion => 5;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onCreate: (Migrator m) async {
          await m.createAll();
          await _createIndexes();
        },
        onUpgrade: (Migrator m, int from, int to) async {
          if (from < 2) {
            await customStatement('PRAGMA foreign_keys = OFF;');
            await customStatement('''
              CREATE TABLE users_new (
                code INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
                name TEXT NOT NULL,
                password TEXT NOT NULL DEFAULT '',
                onboarding_completed INTEGER NOT NULL DEFAULT 0 CHECK (onboarding_completed IN (0, 1))
              );
            ''');
            await customStatement('''
              INSERT INTO users_new (code, name, password, onboarding_completed)
              SELECT code, name, password, 0 FROM users;
            ''');
            await customStatement('DROP TABLE users;');
            await customStatement('ALTER TABLE users_new RENAME TO users;');

            await m.createTable(expenseCategories);
            await m.createTable(expenseSubcategories);
            await m.createTable(financialInstitutions);
            await m.createTable(recurringTransactions);

            await customStatement(
              'ALTER TABLE expenses ADD COLUMN category_code INTEGER REFERENCES expense_categories(code) ON DELETE SET NULL;',
            );
            await customStatement(
              'ALTER TABLE expenses ADD COLUMN subcategory_code INTEGER REFERENCES expense_subcategories(code) ON DELETE SET NULL;',
            );
            await _createIndexes();
            await customStatement('PRAGMA foreign_keys = ON;');
          }
          if (from < 3) {
            await customStatement(
              'ALTER TABLE incomes ADD COLUMN color_hex INTEGER NOT NULL DEFAULT 4281236786;',
            );
            await customStatement(
              'ALTER TABLE investments ADD COLUMN color_hex INTEGER NOT NULL DEFAULT 4279592384;',
            );
          }
          if (from < 4) {
            await customStatement(
              'ALTER TABLE financial_institutions ADD COLUMN color_hex INTEGER NOT NULL DEFAULT 4283723386;',
            );
            await customStatement(
              "ALTER TABLE investments ADD COLUMN source_institution TEXT NOT NULL DEFAULT '';",
            );
            await customStatement(
              "ALTER TABLE expenses ADD COLUMN institution TEXT NOT NULL DEFAULT '';",
            );
            await m.createTable(investmentCategories);
            await m.createTable(investmentGoals);
          }
          if (from < 5) {
            await customStatement(
              'ALTER TABLE credit_cards ADD COLUMN color_hex INTEGER NOT NULL DEFAULT 4286578915;',
            );
          }
        },
        beforeOpen: (OpeningDetails details) async {
          await customStatement('PRAGMA foreign_keys = ON;');
          if (seedDefaultUser) {
            final user = await usersDao.ensureDefaultUser();
            await categoriesDao.seedDefaultCategoriesIfEmpty(user.code);
            await investmentsDao.seedDefaultCategoriesIfEmpty(user.code);
          }
        },
      );

  Future<void> _createIndexes() async {
    await customStatement(
      'CREATE INDEX IF NOT EXISTS idx_incomes_user_date ON incomes (user_code, date DESC);',
    );
    await customStatement(
      'CREATE INDEX IF NOT EXISTS idx_expenses_user_date ON expenses (user_code, date DESC);',
    );
    await customStatement(
      'CREATE INDEX IF NOT EXISTS idx_expenses_invoice ON expenses (invoice_code);',
    );
    await customStatement(
      'CREATE INDEX IF NOT EXISTS idx_investments_user_date ON investments (user_code, date DESC);',
    );
    await customStatement(
      'CREATE INDEX IF NOT EXISTS idx_recurring_user_due ON recurring_transactions (user_code, next_due_date);',
    );
  }

  static LazyDatabase _openDefaultConnection() {
    return LazyDatabase(() async {
      final dbFile = await DatabaseBackupService.resolveMainDatabaseFile();
      return NativeDatabase.createInBackground(dbFile);
    });
  }
}
