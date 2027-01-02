import 'package:drift/drift.dart';

import '../app_database.dart';
import '../enums.dart';
import '../tables.dart';

part 'scheduled_dao.drift.dart';

@DriftAccessor(tables: [ScheduledTransactions])
class ScheduledDao extends DatabaseAccessor<AppDatabase>
    with _$ScheduledDaoMixin {
  ScheduledDao(super.db);

  /// Retorna `true` quando a data/hora da transação está após a data/hora atual,
  /// exigindo marcação automática como programada.
  static bool shouldAutoSchedule(DateTime dateTime, {DateTime? now}) {
    final reference = now ?? DateTime.now();
    return dateTime.isAfter(reference);
  }

  Stream<List<ScheduledTransaction>> watchPending(int userCode) {
    return (select(scheduledTransactions)
          ..where(
            (tbl) =>
                tbl.userCode.equals(userCode) & tbl.executed.equals(false),
          )
          ..orderBy([(tbl) => OrderingTerm.asc(tbl.scheduledDate)]))
        .watch();
  }

  Stream<List<ScheduledTransaction>> watchDueTodayOrOverdue(
    int userCode, {
    DateTime? referenceDate,
  }) {
    final now = referenceDate ?? DateTime.now();
    return (select(scheduledTransactions)
          ..where(
            (tbl) =>
                tbl.userCode.equals(userCode) &
                tbl.executed.equals(false) &
                tbl.scheduledDate.isSmallerOrEqualValue(now),
          )
          ..orderBy([(tbl) => OrderingTerm.asc(tbl.scheduledDate)]))
        .watch();
  }

  Future<int> createScheduledExpense({
    required int userCode,
    required String title,
    required int valueCents,
    required DateTime scheduledDate,
    required PaymentMethod paymentMethod,
    int? categoryCode,
    int? subcategoryCode,
    int? creditCardCode,
    int installments = 1,
    String institution = '',
  }) {
    _assertPositiveCents(valueCents);
    if (installments < 1) {
      throw ArgumentError.value(
        installments,
        'installments',
        'O número de parcelas deve ser no mínimo 1.',
      );
    }
    return into(scheduledTransactions).insert(
      ScheduledTransactionsCompanion.insert(
        userCode: userCode,
        kind: RecurringKind.expense,
        title: title.trim(),
        valueCents: valueCents,
        scheduledDate: scheduledDate,
        categoryCode: Value(categoryCode),
        subcategoryCode: Value(subcategoryCode),
        paymentMethod: Value(paymentMethod),
        creditCardCode: Value(creditCardCode),
        installments: Value(installments),
        institution: Value(institution.trim()),
      ),
    );
  }

  Future<int> createScheduledIncome({
    required int userCode,
    required String title,
    required int valueCents,
    required DateTime scheduledDate,
    required String institution,
    required String source,
    required String incomeType,
  }) {
    _assertPositiveCents(valueCents);
    return into(scheduledTransactions).insert(
      ScheduledTransactionsCompanion.insert(
        userCode: userCode,
        kind: RecurringKind.income,
        title: title.trim(),
        valueCents: valueCents,
        scheduledDate: scheduledDate,
        institution: Value(institution.trim()),
        source: Value(source.trim()),
        incomeType: Value(incomeType.trim()),
      ),
    );
  }

  /// Efetiva o pagamento ou receita programada, lançando o valor real em
  /// `Expenses` (com parcelamento se houver) ou `Incomes`.
  Future<void> executeScheduled({
    required int scheduledCode,
    int? overrideValueCents,
    DateTime? executionDate,
  }) async {
    await transaction(() async {
      final item = await (select(scheduledTransactions)
            ..where((tbl) => tbl.code.equals(scheduledCode)))
          .getSingleOrNull();
      if (item == null || item.executed) {
        return;
      }

      final effectiveValueCents = overrideValueCents ?? item.valueCents;
      _assertPositiveCents(effectiveValueCents);
      final effectiveDate = executionDate ?? item.scheduledDate;

      if (item.kind == RecurringKind.expense) {
        await db.transactionsDao.addExpense(
          userCode: item.userCode,
          type: item.title,
          valueCents: effectiveValueCents,
          date: effectiveDate,
          paymentMethod: item.paymentMethod ?? PaymentMethod.pix,
          creditCardCode: item.creditCardCode,
          categoryCode: item.categoryCode,
          subcategoryCode: item.subcategoryCode,
          institution: item.institution,
          installments: item.installments,
        );
      } else {
        await db.transactionsDao.addIncome(
          userCode: item.userCode,
          valueCents: effectiveValueCents,
          institution: item.institution.isEmpty ? 'Conta' : item.institution,
          date: effectiveDate,
          source: item.source ?? item.title,
          type: item.incomeType ?? 'Extra',
        );
      }

      await (update(scheduledTransactions)
            ..where((tbl) => tbl.code.equals(scheduledCode)))
          .write(
        ScheduledTransactionsCompanion(
          valueCents: Value(effectiveValueCents),
          executed: const Value(true),
          executedAt: Value(DateTime.now()),
        ),
      );
    });
  }

  Future<int> deleteScheduled(int code) {
    return (delete(scheduledTransactions)
          ..where((tbl) => tbl.code.equals(code)))
        .go();
  }

  void _assertPositiveCents(int valueCents) {
    if (valueCents <= 0) {
      throw ArgumentError.value(
        valueCents,
        'valueCents',
        'O valor em centavos deve ser maior que zero.',
      );
    }
  }
}
