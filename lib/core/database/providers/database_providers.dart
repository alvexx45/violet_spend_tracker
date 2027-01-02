import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../app_database.dart';
import '../models/financial_models.dart';
import '../services/database_backup_service.dart';

part 'database_providers.g.dart';

typedef MonthlyInvoiceQuery = ({
  int creditCardCode,
  int month,
  int year,
});

typedef CollectionFilterQuery = ({
  int collectionCode,
  int? month,
  int? year,
});

@Riverpod(keepAlive: true)
AppDatabase appDatabase(Ref ref) {
  final db = AppDatabase();
  ref.onDispose(db.close);
  return db;
}

@Riverpod(keepAlive: true)
DatabaseBackupService databaseBackupService(Ref ref) {
  return const DatabaseBackupService();
}

@riverpod
Stream<User?> activeUser(Ref ref) {
  final db = ref.watch(appDatabaseProvider);
  return db.usersDao.watchPrimaryUser();
}

@riverpod
Future<int> activeUserCode(Ref ref) async {
  final db = ref.watch(appDatabaseProvider);
  final user = await db.usersDao.ensureDefaultUser();
  return user.code;
}

@riverpod
Stream<int> availableBalanceCents(Ref ref) async* {
  final db = ref.watch(appDatabaseProvider);
  final userCode = await ref.watch(activeUserCodeProvider.future);
  yield* db.transactionsDao.watchAvailableBalanceCents(userCode);
}

@riverpod
Stream<List<RecentActivityItem>> recentActivities(Ref ref) async* {
  final db = ref.watch(appDatabaseProvider);
  final userCode = await ref.watch(activeUserCodeProvider.future);
  yield* db.transactionsDao.watchRecentActivities(userCode, limit: 6);
}

@riverpod
Stream<List<RecentActivityItem>> allActivities(Ref ref) async* {
  final db = ref.watch(appDatabaseProvider);
  final userCode = await ref.watch(activeUserCodeProvider.future);
  yield* db.transactionsDao.watchRecentActivities(userCode);
}

@riverpod
Stream<List<MonthlyCashFlowPoint>> monthlyCashFlow(Ref ref) async* {
  final db = ref.watch(appDatabaseProvider);
  final userCode = await ref.watch(activeUserCodeProvider.future);
  yield* db.transactionsDao.watchMonthlyCashFlow(userCode, months: 6);
}

@riverpod
Stream<List<InstitutionBalanceSummary>> institutionBalances(Ref ref) async* {
  final db = ref.watch(appDatabaseProvider);
  final userCode = await ref.watch(activeUserCodeProvider.future);
  yield* db.transactionsDao.watchInstitutionBalances(userCode);
}

@riverpod
Stream<List<ExpenseCategorySlice>> currentMonthIncomeBreakdown(Ref ref) async* {
  final db = ref.watch(appDatabaseProvider);
  final userCode = await ref.watch(activeUserCodeProvider.future);
  final now = DateTime.now();
  yield* db.transactionsDao.watchIncomeBreakdownByCategory(
    userCode,
    month: now.month,
    year: now.year,
  );
}

@riverpod
Stream<List<ExpenseCategorySlice>> currentMonthExpenseBreakdown(Ref ref) async* {
  final db = ref.watch(appDatabaseProvider);
  final userCode = await ref.watch(activeUserCodeProvider.future);
  final now = DateTime.now();
  yield* db.transactionsDao.watchExpenseBreakdownByCategory(
    userCode,
    month: now.month,
    year: now.year,
  );
}

@riverpod
Stream<List<CategoryWithSubcategories>> expenseCategoriesWithSubs(
  Ref ref,
) async* {
  final db = ref.watch(appDatabaseProvider);
  final userCode = await ref.watch(activeUserCodeProvider.future);
  yield* db.categoriesDao.watchCategoriesWithSubcategories(userCode);
}

@riverpod
Stream<List<CategoryWithSubcategories>> expenseCollections(Ref ref) async* {
  final db = ref.watch(appDatabaseProvider);
  final userCode = await ref.watch(activeUserCodeProvider.future);
  yield* db.categoriesDao.watchCategoriesWithSubcategories(
    userCode,
    onlyCollections: true,
    onlyArchived: false,
  );
}

@riverpod
Stream<List<CategoryWithSubcategories>> archivedExpenseCollections(
  Ref ref,
) async* {
  final db = ref.watch(appDatabaseProvider);
  final userCode = await ref.watch(activeUserCodeProvider.future);
  yield* db.categoriesDao.watchCategoriesWithSubcategories(
    userCode,
    onlyCollections: true,
    onlyArchived: true,
  );
}

@riverpod
Stream<List<Expense>> collectionExpenses(
  Ref ref,
  CollectionFilterQuery query,
) {
  final db = ref.watch(appDatabaseProvider);
  return db.transactionsDao.watchExpensesForCollection(
    query.collectionCode,
    month: query.month,
    year: query.year,
  );
}

@riverpod
Stream<List<ExpenseCategorySlice>> collectionBreakdown(
  Ref ref,
  CollectionFilterQuery query,
) {
  final db = ref.watch(appDatabaseProvider);
  return db.transactionsDao.watchCollectionBreakdown(
    query.collectionCode,
    month: query.month,
    year: query.year,
  );
}

@riverpod
Stream<List<FinancialInstitution>> userInstitutions(Ref ref) async* {
  final db = ref.watch(appDatabaseProvider);
  final userCode = await ref.watch(activeUserCodeProvider.future);
  yield* db.institutionsDao.watchInstitutions(userCode);
}

@riverpod
Stream<List<RecurringTransaction>> recurringTransactions(Ref ref) async* {
  final db = ref.watch(appDatabaseProvider);
  final userCode = await ref.watch(activeUserCodeProvider.future);
  yield* db.recurringDao.watchAll(userCode);
}

@riverpod
Stream<List<RecurringTransaction>> pendingRecurringTransactions(
  Ref ref,
) async* {
  final db = ref.watch(appDatabaseProvider);
  final userCode = await ref.watch(activeUserCodeProvider.future);
  yield* db.recurringDao.watchPending(userCode);
}

@riverpod
Stream<List<ScheduledTransaction>> scheduledTransactions(Ref ref) async* {
  final db = ref.watch(appDatabaseProvider);
  final userCode = await ref.watch(activeUserCodeProvider.future);
  yield* db.scheduledDao.watchPending(userCode);
}

@riverpod
Stream<List<ScheduledTransaction>> dueScheduledTransactions(Ref ref) async* {
  final db = ref.watch(appDatabaseProvider);
  final userCode = await ref.watch(activeUserCodeProvider.future);
  yield* db.scheduledDao.watchDueTodayOrOverdue(userCode);
}

@riverpod
Stream<List<CreditCardLimitSummary>> cardLimitSummaries(Ref ref) async* {
  final db = ref.watch(appDatabaseProvider);
  final userCode = await ref.watch(activeUserCodeProvider.future);
  yield* db.cardsDao.watchCardLimitSummaries(userCode);
}

@riverpod
Stream<InvoiceMonthlyView?> monthlyInvoice(
  Ref ref,
  MonthlyInvoiceQuery query,
) {
  final db = ref.watch(appDatabaseProvider);
  return db.cardsDao.watchMonthlyInvoice(
    creditCardCode: query.creditCardCode,
    referenceMonth: query.month,
    referenceYear: query.year,
  );
}

@riverpod
Stream<List<InvoiceMonthlyView>> pendingInvoices(Ref ref) async* {
  final db = ref.watch(appDatabaseProvider);
  final userCode = await ref.watch(activeUserCodeProvider.future);
  yield* db.cardsDao.watchPendingInvoices(userCode);
}

@riverpod
Stream<int> totalInvestedCents(Ref ref) async* {
  final db = ref.watch(appDatabaseProvider);
  final userCode = await ref.watch(activeUserCodeProvider.future);
  yield* db.investmentsDao.watchTotalInvestedCents(userCode);
}

@riverpod
Stream<List<Investment>> userInvestments(Ref ref) async* {
  final db = ref.watch(appDatabaseProvider);
  final userCode = await ref.watch(activeUserCodeProvider.future);
  yield* db.investmentsDao.watchInvestments(userCode);
}

@riverpod
Stream<List<InvestmentAllocationSlice>> investmentAllocation(Ref ref) async* {
  final db = ref.watch(appDatabaseProvider);
  final userCode = await ref.watch(activeUserCodeProvider.future);
  yield* db.investmentsDao.watchAllocationByType(userCode);
}

@riverpod
Stream<List<InvestmentCategory>> investmentCategories(Ref ref) async* {
  final db = ref.watch(appDatabaseProvider);
  final userCode = await ref.watch(activeUserCodeProvider.future);
  yield* db.investmentsDao.watchCategories(userCode);
}

@riverpod
Stream<List<InvestmentGoal>> investmentGoals(Ref ref) async* {
  final db = ref.watch(appDatabaseProvider);
  final userCode = await ref.watch(activeUserCodeProvider.future);
  yield* db.investmentsDao.watchGoals(userCode);
}

@riverpod
Future<DatabaseFileStats> databaseFileStats(Ref ref) async {
  final db = ref.watch(appDatabaseProvider);
  final backupService = ref.watch(databaseBackupServiceProvider);
  ref.watch(availableBalanceCentsProvider);
  ref.watch(cardLimitSummariesProvider);
  return backupService.inspectDatabase(db);
}

@riverpod
class BalanceVisibility extends _$BalanceVisibility {
  @override
  bool build() => true;

  void toggle() => state = !state;
}

@riverpod
class ActiveNavigationTab extends _$ActiveNavigationTab {
  @override
  int build() => 0;

  void setTab(int index) {
    if (index >= 0 && index <= 3) {
      state = index;
    }
  }
}

@riverpod
class SelectedCardCode extends _$SelectedCardCode {
  @override
  int? build() => null;

  void selectCard(int? code) => state = code;
}

@riverpod
class SelectedInvoicePeriod extends _$SelectedInvoicePeriod {
  @override
  InvoicePeriod build() {
    final now = DateTime.now();
    return InvoicePeriod(month: now.month, year: now.year);
  }

  void previous() => state = state.previousMonth();

  void next() => state = state.nextMonth();

  void setPeriod(InvoicePeriod period) => state = period;
}

@Riverpod(keepAlive: true)
class SessionUnlocked extends _$SessionUnlocked {
  @override
  bool build() => false;

  void unlock() => state = true;

  void lock() => state = false;
}
