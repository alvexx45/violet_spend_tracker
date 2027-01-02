// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'database_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(appDatabase)
final appDatabaseProvider = AppDatabaseProvider._();

final class AppDatabaseProvider
    extends $FunctionalProvider<AppDatabase, AppDatabase, AppDatabase>
    with $Provider<AppDatabase> {
  AppDatabaseProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'appDatabaseProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$appDatabaseHash();

  @$internal
  @override
  $ProviderElement<AppDatabase> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  AppDatabase create(Ref ref) {
    return appDatabase(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AppDatabase value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AppDatabase>(value),
    );
  }
}

String _$appDatabaseHash() => r'59cce38d45eeaba199eddd097d8e149d66f9f3e1';

@ProviderFor(databaseBackupService)
final databaseBackupServiceProvider = DatabaseBackupServiceProvider._();

final class DatabaseBackupServiceProvider
    extends
        $FunctionalProvider<
          DatabaseBackupService,
          DatabaseBackupService,
          DatabaseBackupService
        >
    with $Provider<DatabaseBackupService> {
  DatabaseBackupServiceProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'databaseBackupServiceProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$databaseBackupServiceHash();

  @$internal
  @override
  $ProviderElement<DatabaseBackupService> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  DatabaseBackupService create(Ref ref) {
    return databaseBackupService(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(DatabaseBackupService value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<DatabaseBackupService>(value),
    );
  }
}

String _$databaseBackupServiceHash() =>
    r'c60c8999ce938365b84f8046d10de83194c92c91';

@ProviderFor(activeUser)
final activeUserProvider = ActiveUserProvider._();

final class ActiveUserProvider
    extends $FunctionalProvider<AsyncValue<User?>, User?, Stream<User?>>
    with $FutureModifier<User?>, $StreamProvider<User?> {
  ActiveUserProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'activeUserProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$activeUserHash();

  @$internal
  @override
  $StreamProviderElement<User?> $createElement($ProviderPointer pointer) =>
      $StreamProviderElement(pointer);

  @override
  Stream<User?> create(Ref ref) {
    return activeUser(ref);
  }
}

String _$activeUserHash() => r'249089c26e43f34f623d6a9be48d01d2ec59cb01';

@ProviderFor(activeUserCode)
final activeUserCodeProvider = ActiveUserCodeProvider._();

final class ActiveUserCodeProvider
    extends $FunctionalProvider<AsyncValue<int>, int, FutureOr<int>>
    with $FutureModifier<int>, $FutureProvider<int> {
  ActiveUserCodeProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'activeUserCodeProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$activeUserCodeHash();

  @$internal
  @override
  $FutureProviderElement<int> $createElement($ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<int> create(Ref ref) {
    return activeUserCode(ref);
  }
}

String _$activeUserCodeHash() => r'fe89ed71b4f921b509c8a184caaa77edaf96a54d';

@ProviderFor(availableBalanceCents)
final availableBalanceCentsProvider = AvailableBalanceCentsProvider._();

final class AvailableBalanceCentsProvider
    extends $FunctionalProvider<AsyncValue<int>, int, Stream<int>>
    with $FutureModifier<int>, $StreamProvider<int> {
  AvailableBalanceCentsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'availableBalanceCentsProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$availableBalanceCentsHash();

  @$internal
  @override
  $StreamProviderElement<int> $createElement($ProviderPointer pointer) =>
      $StreamProviderElement(pointer);

  @override
  Stream<int> create(Ref ref) {
    return availableBalanceCents(ref);
  }
}

String _$availableBalanceCentsHash() =>
    r'b3e5cf600f4c75e174fcf9bcffeb6eda3b799960';

@ProviderFor(recentActivities)
final recentActivitiesProvider = RecentActivitiesProvider._();

final class RecentActivitiesProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<RecentActivityItem>>,
          List<RecentActivityItem>,
          Stream<List<RecentActivityItem>>
        >
    with
        $FutureModifier<List<RecentActivityItem>>,
        $StreamProvider<List<RecentActivityItem>> {
  RecentActivitiesProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'recentActivitiesProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$recentActivitiesHash();

  @$internal
  @override
  $StreamProviderElement<List<RecentActivityItem>> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<List<RecentActivityItem>> create(Ref ref) {
    return recentActivities(ref);
  }
}

String _$recentActivitiesHash() => r'96928168b6e5d962ff801e1ec177b5a9bfb0695a';

@ProviderFor(allActivities)
final allActivitiesProvider = AllActivitiesProvider._();

final class AllActivitiesProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<RecentActivityItem>>,
          List<RecentActivityItem>,
          Stream<List<RecentActivityItem>>
        >
    with
        $FutureModifier<List<RecentActivityItem>>,
        $StreamProvider<List<RecentActivityItem>> {
  AllActivitiesProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'allActivitiesProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$allActivitiesHash();

  @$internal
  @override
  $StreamProviderElement<List<RecentActivityItem>> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<List<RecentActivityItem>> create(Ref ref) {
    return allActivities(ref);
  }
}

String _$allActivitiesHash() => r'96bf5d63d0cad5eeb61517858ac43935d0578957';

@ProviderFor(monthlyCashFlow)
final monthlyCashFlowProvider = MonthlyCashFlowProvider._();

final class MonthlyCashFlowProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<MonthlyCashFlowPoint>>,
          List<MonthlyCashFlowPoint>,
          Stream<List<MonthlyCashFlowPoint>>
        >
    with
        $FutureModifier<List<MonthlyCashFlowPoint>>,
        $StreamProvider<List<MonthlyCashFlowPoint>> {
  MonthlyCashFlowProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'monthlyCashFlowProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$monthlyCashFlowHash();

  @$internal
  @override
  $StreamProviderElement<List<MonthlyCashFlowPoint>> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<List<MonthlyCashFlowPoint>> create(Ref ref) {
    return monthlyCashFlow(ref);
  }
}

String _$monthlyCashFlowHash() => r'bfd9743c558b5ccf347a29204712916c1971db45';

@ProviderFor(institutionBalances)
final institutionBalancesProvider = InstitutionBalancesProvider._();

final class InstitutionBalancesProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<InstitutionBalanceSummary>>,
          List<InstitutionBalanceSummary>,
          Stream<List<InstitutionBalanceSummary>>
        >
    with
        $FutureModifier<List<InstitutionBalanceSummary>>,
        $StreamProvider<List<InstitutionBalanceSummary>> {
  InstitutionBalancesProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'institutionBalancesProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$institutionBalancesHash();

  @$internal
  @override
  $StreamProviderElement<List<InstitutionBalanceSummary>> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<List<InstitutionBalanceSummary>> create(Ref ref) {
    return institutionBalances(ref);
  }
}

String _$institutionBalancesHash() =>
    r'f17022612e724c612c436ddedfeb42119702ef21';

@ProviderFor(currentMonthIncomeBreakdown)
final currentMonthIncomeBreakdownProvider =
    CurrentMonthIncomeBreakdownProvider._();

final class CurrentMonthIncomeBreakdownProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<ExpenseCategorySlice>>,
          List<ExpenseCategorySlice>,
          Stream<List<ExpenseCategorySlice>>
        >
    with
        $FutureModifier<List<ExpenseCategorySlice>>,
        $StreamProvider<List<ExpenseCategorySlice>> {
  CurrentMonthIncomeBreakdownProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'currentMonthIncomeBreakdownProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$currentMonthIncomeBreakdownHash();

  @$internal
  @override
  $StreamProviderElement<List<ExpenseCategorySlice>> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<List<ExpenseCategorySlice>> create(Ref ref) {
    return currentMonthIncomeBreakdown(ref);
  }
}

String _$currentMonthIncomeBreakdownHash() =>
    r'49a2da465a670d6249a575cb81f2e064a03752d5';

@ProviderFor(currentMonthExpenseBreakdown)
final currentMonthExpenseBreakdownProvider =
    CurrentMonthExpenseBreakdownProvider._();

final class CurrentMonthExpenseBreakdownProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<ExpenseCategorySlice>>,
          List<ExpenseCategorySlice>,
          Stream<List<ExpenseCategorySlice>>
        >
    with
        $FutureModifier<List<ExpenseCategorySlice>>,
        $StreamProvider<List<ExpenseCategorySlice>> {
  CurrentMonthExpenseBreakdownProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'currentMonthExpenseBreakdownProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$currentMonthExpenseBreakdownHash();

  @$internal
  @override
  $StreamProviderElement<List<ExpenseCategorySlice>> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<List<ExpenseCategorySlice>> create(Ref ref) {
    return currentMonthExpenseBreakdown(ref);
  }
}

String _$currentMonthExpenseBreakdownHash() =>
    r'6d76e2474313812308bbd62d84c877a98a709ce7';

@ProviderFor(expenseCategoriesWithSubs)
final expenseCategoriesWithSubsProvider = ExpenseCategoriesWithSubsProvider._();

final class ExpenseCategoriesWithSubsProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<CategoryWithSubcategories>>,
          List<CategoryWithSubcategories>,
          Stream<List<CategoryWithSubcategories>>
        >
    with
        $FutureModifier<List<CategoryWithSubcategories>>,
        $StreamProvider<List<CategoryWithSubcategories>> {
  ExpenseCategoriesWithSubsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'expenseCategoriesWithSubsProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$expenseCategoriesWithSubsHash();

  @$internal
  @override
  $StreamProviderElement<List<CategoryWithSubcategories>> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<List<CategoryWithSubcategories>> create(Ref ref) {
    return expenseCategoriesWithSubs(ref);
  }
}

String _$expenseCategoriesWithSubsHash() =>
    r'ce1e26333b5d12c76ee2d953d96634daee5c6890';

@ProviderFor(expenseCollections)
final expenseCollectionsProvider = ExpenseCollectionsProvider._();

final class ExpenseCollectionsProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<CategoryWithSubcategories>>,
          List<CategoryWithSubcategories>,
          Stream<List<CategoryWithSubcategories>>
        >
    with
        $FutureModifier<List<CategoryWithSubcategories>>,
        $StreamProvider<List<CategoryWithSubcategories>> {
  ExpenseCollectionsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'expenseCollectionsProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$expenseCollectionsHash();

  @$internal
  @override
  $StreamProviderElement<List<CategoryWithSubcategories>> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<List<CategoryWithSubcategories>> create(Ref ref) {
    return expenseCollections(ref);
  }
}

String _$expenseCollectionsHash() =>
    r'd2485724253ee0ee5bf68266ec3488bf706fcda1';

@ProviderFor(archivedExpenseCollections)
final archivedExpenseCollectionsProvider =
    ArchivedExpenseCollectionsProvider._();

final class ArchivedExpenseCollectionsProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<CategoryWithSubcategories>>,
          List<CategoryWithSubcategories>,
          Stream<List<CategoryWithSubcategories>>
        >
    with
        $FutureModifier<List<CategoryWithSubcategories>>,
        $StreamProvider<List<CategoryWithSubcategories>> {
  ArchivedExpenseCollectionsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'archivedExpenseCollectionsProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$archivedExpenseCollectionsHash();

  @$internal
  @override
  $StreamProviderElement<List<CategoryWithSubcategories>> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<List<CategoryWithSubcategories>> create(Ref ref) {
    return archivedExpenseCollections(ref);
  }
}

String _$archivedExpenseCollectionsHash() =>
    r'edd2714f03db09b067e4cdd47fa128254c6ab1d6';

@ProviderFor(collectionExpenses)
final collectionExpensesProvider = CollectionExpensesFamily._();

final class CollectionExpensesProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<Expense>>,
          List<Expense>,
          Stream<List<Expense>>
        >
    with $FutureModifier<List<Expense>>, $StreamProvider<List<Expense>> {
  CollectionExpensesProvider._({
    required CollectionExpensesFamily super.from,
    required CollectionFilterQuery super.argument,
  }) : super(
         retry: null,
         name: r'collectionExpensesProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$collectionExpensesHash();

  @override
  String toString() {
    return r'collectionExpensesProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $StreamProviderElement<List<Expense>> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<List<Expense>> create(Ref ref) {
    final argument = this.argument as CollectionFilterQuery;
    return collectionExpenses(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is CollectionExpensesProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$collectionExpensesHash() =>
    r'2ff8f381d6604131f2c6975017c03601caa6fc2c';

final class CollectionExpensesFamily extends $Family
    with
        $FunctionalFamilyOverride<
          Stream<List<Expense>>,
          CollectionFilterQuery
        > {
  CollectionExpensesFamily._()
    : super(
        retry: null,
        name: r'collectionExpensesProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  CollectionExpensesProvider call(CollectionFilterQuery query) =>
      CollectionExpensesProvider._(argument: query, from: this);

  @override
  String toString() => r'collectionExpensesProvider';
}

@ProviderFor(collectionBreakdown)
final collectionBreakdownProvider = CollectionBreakdownFamily._();

final class CollectionBreakdownProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<ExpenseCategorySlice>>,
          List<ExpenseCategorySlice>,
          Stream<List<ExpenseCategorySlice>>
        >
    with
        $FutureModifier<List<ExpenseCategorySlice>>,
        $StreamProvider<List<ExpenseCategorySlice>> {
  CollectionBreakdownProvider._({
    required CollectionBreakdownFamily super.from,
    required CollectionFilterQuery super.argument,
  }) : super(
         retry: null,
         name: r'collectionBreakdownProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$collectionBreakdownHash();

  @override
  String toString() {
    return r'collectionBreakdownProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $StreamProviderElement<List<ExpenseCategorySlice>> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<List<ExpenseCategorySlice>> create(Ref ref) {
    final argument = this.argument as CollectionFilterQuery;
    return collectionBreakdown(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is CollectionBreakdownProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$collectionBreakdownHash() =>
    r'0868203141cae791a65516ea94eea55b77388537';

final class CollectionBreakdownFamily extends $Family
    with
        $FunctionalFamilyOverride<
          Stream<List<ExpenseCategorySlice>>,
          CollectionFilterQuery
        > {
  CollectionBreakdownFamily._()
    : super(
        retry: null,
        name: r'collectionBreakdownProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  CollectionBreakdownProvider call(CollectionFilterQuery query) =>
      CollectionBreakdownProvider._(argument: query, from: this);

  @override
  String toString() => r'collectionBreakdownProvider';
}

@ProviderFor(userInstitutions)
final userInstitutionsProvider = UserInstitutionsProvider._();

final class UserInstitutionsProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<FinancialInstitution>>,
          List<FinancialInstitution>,
          Stream<List<FinancialInstitution>>
        >
    with
        $FutureModifier<List<FinancialInstitution>>,
        $StreamProvider<List<FinancialInstitution>> {
  UserInstitutionsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'userInstitutionsProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$userInstitutionsHash();

  @$internal
  @override
  $StreamProviderElement<List<FinancialInstitution>> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<List<FinancialInstitution>> create(Ref ref) {
    return userInstitutions(ref);
  }
}

String _$userInstitutionsHash() => r'20e8d144907d31ca146171f6b95c6eeb9f4d52ea';

@ProviderFor(recurringTransactions)
final recurringTransactionsProvider = RecurringTransactionsProvider._();

final class RecurringTransactionsProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<RecurringTransaction>>,
          List<RecurringTransaction>,
          Stream<List<RecurringTransaction>>
        >
    with
        $FutureModifier<List<RecurringTransaction>>,
        $StreamProvider<List<RecurringTransaction>> {
  RecurringTransactionsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'recurringTransactionsProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$recurringTransactionsHash();

  @$internal
  @override
  $StreamProviderElement<List<RecurringTransaction>> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<List<RecurringTransaction>> create(Ref ref) {
    return recurringTransactions(ref);
  }
}

String _$recurringTransactionsHash() =>
    r'b45e310969763d5602833fd3bf05541c7adff39f';

@ProviderFor(pendingRecurringTransactions)
final pendingRecurringTransactionsProvider =
    PendingRecurringTransactionsProvider._();

final class PendingRecurringTransactionsProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<RecurringTransaction>>,
          List<RecurringTransaction>,
          Stream<List<RecurringTransaction>>
        >
    with
        $FutureModifier<List<RecurringTransaction>>,
        $StreamProvider<List<RecurringTransaction>> {
  PendingRecurringTransactionsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'pendingRecurringTransactionsProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$pendingRecurringTransactionsHash();

  @$internal
  @override
  $StreamProviderElement<List<RecurringTransaction>> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<List<RecurringTransaction>> create(Ref ref) {
    return pendingRecurringTransactions(ref);
  }
}

String _$pendingRecurringTransactionsHash() =>
    r'3ab8b9f704a76456e084079ce15d9bb01463c025';

@ProviderFor(scheduledTransactions)
final scheduledTransactionsProvider = ScheduledTransactionsProvider._();

final class ScheduledTransactionsProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<ScheduledTransaction>>,
          List<ScheduledTransaction>,
          Stream<List<ScheduledTransaction>>
        >
    with
        $FutureModifier<List<ScheduledTransaction>>,
        $StreamProvider<List<ScheduledTransaction>> {
  ScheduledTransactionsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'scheduledTransactionsProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$scheduledTransactionsHash();

  @$internal
  @override
  $StreamProviderElement<List<ScheduledTransaction>> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<List<ScheduledTransaction>> create(Ref ref) {
    return scheduledTransactions(ref);
  }
}

String _$scheduledTransactionsHash() =>
    r'b746f59009e25fabc19fc2177a5f8cfe8716769a';

@ProviderFor(dueScheduledTransactions)
final dueScheduledTransactionsProvider = DueScheduledTransactionsProvider._();

final class DueScheduledTransactionsProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<ScheduledTransaction>>,
          List<ScheduledTransaction>,
          Stream<List<ScheduledTransaction>>
        >
    with
        $FutureModifier<List<ScheduledTransaction>>,
        $StreamProvider<List<ScheduledTransaction>> {
  DueScheduledTransactionsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'dueScheduledTransactionsProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$dueScheduledTransactionsHash();

  @$internal
  @override
  $StreamProviderElement<List<ScheduledTransaction>> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<List<ScheduledTransaction>> create(Ref ref) {
    return dueScheduledTransactions(ref);
  }
}

String _$dueScheduledTransactionsHash() =>
    r'c2901c6d4c1a766e8c352af5864fba5a87cd1afa';

@ProviderFor(cardLimitSummaries)
final cardLimitSummariesProvider = CardLimitSummariesProvider._();

final class CardLimitSummariesProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<CreditCardLimitSummary>>,
          List<CreditCardLimitSummary>,
          Stream<List<CreditCardLimitSummary>>
        >
    with
        $FutureModifier<List<CreditCardLimitSummary>>,
        $StreamProvider<List<CreditCardLimitSummary>> {
  CardLimitSummariesProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'cardLimitSummariesProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$cardLimitSummariesHash();

  @$internal
  @override
  $StreamProviderElement<List<CreditCardLimitSummary>> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<List<CreditCardLimitSummary>> create(Ref ref) {
    return cardLimitSummaries(ref);
  }
}

String _$cardLimitSummariesHash() =>
    r'ba32a03caac0e7f7e0556dc2bd6ba77bd6e70d4c';

@ProviderFor(monthlyInvoice)
final monthlyInvoiceProvider = MonthlyInvoiceFamily._();

final class MonthlyInvoiceProvider
    extends
        $FunctionalProvider<
          AsyncValue<InvoiceMonthlyView?>,
          InvoiceMonthlyView?,
          Stream<InvoiceMonthlyView?>
        >
    with
        $FutureModifier<InvoiceMonthlyView?>,
        $StreamProvider<InvoiceMonthlyView?> {
  MonthlyInvoiceProvider._({
    required MonthlyInvoiceFamily super.from,
    required MonthlyInvoiceQuery super.argument,
  }) : super(
         retry: null,
         name: r'monthlyInvoiceProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$monthlyInvoiceHash();

  @override
  String toString() {
    return r'monthlyInvoiceProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $StreamProviderElement<InvoiceMonthlyView?> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<InvoiceMonthlyView?> create(Ref ref) {
    final argument = this.argument as MonthlyInvoiceQuery;
    return monthlyInvoice(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is MonthlyInvoiceProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$monthlyInvoiceHash() => r'591d300a617c74935c3c8380747a573351210280';

final class MonthlyInvoiceFamily extends $Family
    with
        $FunctionalFamilyOverride<
          Stream<InvoiceMonthlyView?>,
          MonthlyInvoiceQuery
        > {
  MonthlyInvoiceFamily._()
    : super(
        retry: null,
        name: r'monthlyInvoiceProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  MonthlyInvoiceProvider call(MonthlyInvoiceQuery query) =>
      MonthlyInvoiceProvider._(argument: query, from: this);

  @override
  String toString() => r'monthlyInvoiceProvider';
}

@ProviderFor(pendingInvoices)
final pendingInvoicesProvider = PendingInvoicesProvider._();

final class PendingInvoicesProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<InvoiceMonthlyView>>,
          List<InvoiceMonthlyView>,
          Stream<List<InvoiceMonthlyView>>
        >
    with
        $FutureModifier<List<InvoiceMonthlyView>>,
        $StreamProvider<List<InvoiceMonthlyView>> {
  PendingInvoicesProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'pendingInvoicesProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$pendingInvoicesHash();

  @$internal
  @override
  $StreamProviderElement<List<InvoiceMonthlyView>> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<List<InvoiceMonthlyView>> create(Ref ref) {
    return pendingInvoices(ref);
  }
}

String _$pendingInvoicesHash() => r'6545f16ed3dd481356c35ff564f3f3a04c15c918';

@ProviderFor(totalInvestedCents)
final totalInvestedCentsProvider = TotalInvestedCentsProvider._();

final class TotalInvestedCentsProvider
    extends $FunctionalProvider<AsyncValue<int>, int, Stream<int>>
    with $FutureModifier<int>, $StreamProvider<int> {
  TotalInvestedCentsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'totalInvestedCentsProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$totalInvestedCentsHash();

  @$internal
  @override
  $StreamProviderElement<int> $createElement($ProviderPointer pointer) =>
      $StreamProviderElement(pointer);

  @override
  Stream<int> create(Ref ref) {
    return totalInvestedCents(ref);
  }
}

String _$totalInvestedCentsHash() =>
    r'38ade320d727ff9a552b7e799e49f76ee32b01d4';

@ProviderFor(userInvestments)
final userInvestmentsProvider = UserInvestmentsProvider._();

final class UserInvestmentsProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<Investment>>,
          List<Investment>,
          Stream<List<Investment>>
        >
    with $FutureModifier<List<Investment>>, $StreamProvider<List<Investment>> {
  UserInvestmentsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'userInvestmentsProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$userInvestmentsHash();

  @$internal
  @override
  $StreamProviderElement<List<Investment>> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<List<Investment>> create(Ref ref) {
    return userInvestments(ref);
  }
}

String _$userInvestmentsHash() => r'078d187d9b9fff3b458cf10938eba9b9f75a7f8c';

@ProviderFor(investmentAllocation)
final investmentAllocationProvider = InvestmentAllocationProvider._();

final class InvestmentAllocationProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<InvestmentAllocationSlice>>,
          List<InvestmentAllocationSlice>,
          Stream<List<InvestmentAllocationSlice>>
        >
    with
        $FutureModifier<List<InvestmentAllocationSlice>>,
        $StreamProvider<List<InvestmentAllocationSlice>> {
  InvestmentAllocationProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'investmentAllocationProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$investmentAllocationHash();

  @$internal
  @override
  $StreamProviderElement<List<InvestmentAllocationSlice>> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<List<InvestmentAllocationSlice>> create(Ref ref) {
    return investmentAllocation(ref);
  }
}

String _$investmentAllocationHash() =>
    r'8b13b4e21441a17145d369ffead8755a783cbf2a';

@ProviderFor(investmentCategories)
final investmentCategoriesProvider = InvestmentCategoriesProvider._();

final class InvestmentCategoriesProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<InvestmentCategory>>,
          List<InvestmentCategory>,
          Stream<List<InvestmentCategory>>
        >
    with
        $FutureModifier<List<InvestmentCategory>>,
        $StreamProvider<List<InvestmentCategory>> {
  InvestmentCategoriesProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'investmentCategoriesProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$investmentCategoriesHash();

  @$internal
  @override
  $StreamProviderElement<List<InvestmentCategory>> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<List<InvestmentCategory>> create(Ref ref) {
    return investmentCategories(ref);
  }
}

String _$investmentCategoriesHash() =>
    r'324eec4585b959afef7b1fb378858e1715c4e9a4';

@ProviderFor(investmentGoals)
final investmentGoalsProvider = InvestmentGoalsProvider._();

final class InvestmentGoalsProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<InvestmentGoal>>,
          List<InvestmentGoal>,
          Stream<List<InvestmentGoal>>
        >
    with
        $FutureModifier<List<InvestmentGoal>>,
        $StreamProvider<List<InvestmentGoal>> {
  InvestmentGoalsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'investmentGoalsProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$investmentGoalsHash();

  @$internal
  @override
  $StreamProviderElement<List<InvestmentGoal>> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<List<InvestmentGoal>> create(Ref ref) {
    return investmentGoals(ref);
  }
}

String _$investmentGoalsHash() => r'8f1fb30e30e64ada03a173a51ee96d4010585767';

@ProviderFor(databaseFileStats)
final databaseFileStatsProvider = DatabaseFileStatsProvider._();

final class DatabaseFileStatsProvider
    extends
        $FunctionalProvider<
          AsyncValue<DatabaseFileStats>,
          DatabaseFileStats,
          FutureOr<DatabaseFileStats>
        >
    with
        $FutureModifier<DatabaseFileStats>,
        $FutureProvider<DatabaseFileStats> {
  DatabaseFileStatsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'databaseFileStatsProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$databaseFileStatsHash();

  @$internal
  @override
  $FutureProviderElement<DatabaseFileStats> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<DatabaseFileStats> create(Ref ref) {
    return databaseFileStats(ref);
  }
}

String _$databaseFileStatsHash() => r'9121342bc250115c2b1e8109041dd78b5c47a2d8';

@ProviderFor(BalanceVisibility)
final balanceVisibilityProvider = BalanceVisibilityProvider._();

final class BalanceVisibilityProvider
    extends $NotifierProvider<BalanceVisibility, bool> {
  BalanceVisibilityProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'balanceVisibilityProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$balanceVisibilityHash();

  @$internal
  @override
  BalanceVisibility create() => BalanceVisibility();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(bool value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<bool>(value),
    );
  }
}

String _$balanceVisibilityHash() => r'4c14d089eea21d73ae0890c36bcca5b12bfb4e4d';

abstract class _$BalanceVisibility extends $Notifier<bool> {
  bool build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<bool, bool>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<bool, bool>,
              bool,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

@ProviderFor(ActiveNavigationTab)
final activeNavigationTabProvider = ActiveNavigationTabProvider._();

final class ActiveNavigationTabProvider
    extends $NotifierProvider<ActiveNavigationTab, int> {
  ActiveNavigationTabProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'activeNavigationTabProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$activeNavigationTabHash();

  @$internal
  @override
  ActiveNavigationTab create() => ActiveNavigationTab();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(int value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<int>(value),
    );
  }
}

String _$activeNavigationTabHash() =>
    r'6b46476d969bd1b52e2c6554923496dc514c94bb';

abstract class _$ActiveNavigationTab extends $Notifier<int> {
  int build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<int, int>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<int, int>,
              int,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

@ProviderFor(SelectedCardCode)
final selectedCardCodeProvider = SelectedCardCodeProvider._();

final class SelectedCardCodeProvider
    extends $NotifierProvider<SelectedCardCode, int?> {
  SelectedCardCodeProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'selectedCardCodeProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$selectedCardCodeHash();

  @$internal
  @override
  SelectedCardCode create() => SelectedCardCode();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(int? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<int?>(value),
    );
  }
}

String _$selectedCardCodeHash() => r'fd3b6fdbd27c3e8eac4ed65094a9faa641db0fe9';

abstract class _$SelectedCardCode extends $Notifier<int?> {
  int? build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<int?, int?>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<int?, int?>,
              int?,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

@ProviderFor(SelectedInvoicePeriod)
final selectedInvoicePeriodProvider = SelectedInvoicePeriodProvider._();

final class SelectedInvoicePeriodProvider
    extends $NotifierProvider<SelectedInvoicePeriod, InvoicePeriod> {
  SelectedInvoicePeriodProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'selectedInvoicePeriodProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$selectedInvoicePeriodHash();

  @$internal
  @override
  SelectedInvoicePeriod create() => SelectedInvoicePeriod();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(InvoicePeriod value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<InvoicePeriod>(value),
    );
  }
}

String _$selectedInvoicePeriodHash() =>
    r'54ee20b6df25931b33e36f1bc45e0b95d8e92966';

abstract class _$SelectedInvoicePeriod extends $Notifier<InvoicePeriod> {
  InvoicePeriod build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<InvoicePeriod, InvoicePeriod>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<InvoicePeriod, InvoicePeriod>,
              InvoicePeriod,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

@ProviderFor(SessionUnlocked)
final sessionUnlockedProvider = SessionUnlockedProvider._();

final class SessionUnlockedProvider
    extends $NotifierProvider<SessionUnlocked, bool> {
  SessionUnlockedProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'sessionUnlockedProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$sessionUnlockedHash();

  @$internal
  @override
  SessionUnlocked create() => SessionUnlocked();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(bool value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<bool>(value),
    );
  }
}

String _$sessionUnlockedHash() => r'21d6eefee4ad43900aee5bf189c6d721f85996dd';

abstract class _$SessionUnlocked extends $Notifier<bool> {
  bool build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<bool, bool>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<bool, bool>,
              bool,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
