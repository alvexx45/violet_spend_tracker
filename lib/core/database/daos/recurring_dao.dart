import 'package:drift/drift.dart';

import '../app_database.dart';
import '../enums.dart';
import '../tables.dart';

part 'recurring_dao.drift.dart';

@DriftAccessor(tables: [RecurringTransactions])
class RecurringDao extends DatabaseAccessor<AppDatabase>
    with _$RecurringDaoMixin {
  RecurringDao(super.db);

  Stream<List<RecurringTransaction>> watchAll(int userCode) {
    return (select(recurringTransactions)
          ..where((tbl) => tbl.userCode.equals(userCode))
          ..orderBy([
            (tbl) => OrderingTerm.desc(tbl.active),
            (tbl) => OrderingTerm.asc(tbl.nextDueDate),
          ]))
        .watch();
  }

  Stream<List<RecurringTransaction>> watchPending(
    int userCode, {
    DateTime? referenceDate,
  }) {
    final now = referenceDate ?? DateTime.now();
    final endOfDay = DateTime(now.year, now.month, now.day, 23, 59, 59);
    return (select(recurringTransactions)
          ..where(
            (tbl) =>
                tbl.userCode.equals(userCode) &
                tbl.active.equals(true) &
                tbl.nextDueDate.isSmallerOrEqualValue(endOfDay),
          )
          ..orderBy([(tbl) => OrderingTerm.asc(tbl.nextDueDate)]))
        .watch();
  }

  Future<List<RecurringTransaction>> getPending(
    int userCode, {
    DateTime? referenceDate,
  }) {
    return watchPending(userCode, referenceDate: referenceDate).first;
  }

  Future<int> createRecurringExpense({
    required int userCode,
    required String title,
    required int valueCents,
    required int dayOfMonth,
    required DateTime nextDueDate,
    required PaymentMethod paymentMethod,
    int? categoryCode,
    int? subcategoryCode,
    int? creditCardCode,
  }) {
    _assertPositiveCents(valueCents);
    return into(recurringTransactions).insert(
      RecurringTransactionsCompanion.insert(
        userCode: userCode,
        kind: RecurringKind.expense,
        title: title.trim(),
        valueCents: valueCents,
        dayOfMonth: dayOfMonth.clamp(1, 31),
        nextDueDate: nextDueDate,
        categoryCode: Value(categoryCode),
        subcategoryCode: Value(subcategoryCode),
        paymentMethod: Value(paymentMethod),
        creditCardCode: Value(creditCardCode),
      ),
    );
  }

  Future<int> createRecurringIncome({
    required int userCode,
    required String title,
    required int valueCents,
    required int dayOfMonth,
    required DateTime nextDueDate,
    required String institution,
    required String source,
    required String incomeType,
  }) {
    _assertPositiveCents(valueCents);
    return into(recurringTransactions).insert(
      RecurringTransactionsCompanion.insert(
        userCode: userCode,
        kind: RecurringKind.income,
        title: title.trim(),
        valueCents: valueCents,
        dayOfMonth: dayOfMonth.clamp(1, 31),
        nextDueDate: nextDueDate,
        institution: Value(institution.trim()),
        source: Value(source.trim()),
        incomeType: Value(incomeType.trim()),
      ),
    );
  }

  Future<void> toggleActive({
    required int code,
    required bool active,
  }) async {
    await (update(recurringTransactions)..where((tbl) => tbl.code.equals(code)))
        .write(RecurringTransactionsCompanion(active: Value(active)));
  }

  Future<int> deleteRecurring(int code) {
    return (delete(recurringTransactions)..where((tbl) => tbl.code.equals(code)))
        .go();
  }

  /// Confirma a ocorrência pendente de um lançamento recorrente.
  ///
  /// Somente mediante esta confirmação o valor é efetivamente lançado
  /// em `Expenses` ou `Incomes` (alterando saldo/fatura).
  Future<void> confirmOccurrence({
    required int recurringCode,
    int? overrideValueCents,
    DateTime? confirmedDate,
  }) async {
    await transaction(() async {
      final item = await (select(recurringTransactions)
            ..where((tbl) => tbl.code.equals(recurringCode)))
          .getSingleOrNull();
      if (item == null) {
        return;
      }

      final effectiveValueCents = overrideValueCents ?? item.valueCents;
      _assertPositiveCents(effectiveValueCents);
      final effectiveDate = confirmedDate ?? DateTime.now();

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
        );
      } else {
        await db.transactionsDao.addIncome(
          userCode: item.userCode,
          valueCents: effectiveValueCents,
          institution: item.institution ?? 'Conta',
          date: effectiveDate,
          source: item.source ?? item.title,
          type: item.incomeType ?? 'Recorrente',
        );
      }

      final nextDate = computeNextMonthDate(item.nextDueDate, item.dayOfMonth);
      await (update(recurringTransactions)
            ..where((tbl) => tbl.code.equals(recurringCode)))
          .write(
        RecurringTransactionsCompanion(
          valueCents: Value(effectiveValueCents),
          nextDueDate: Value(nextDate),
        ),
      );
    });
  }

  /// Pula a ocorrência atual sem registrar movimentação no saldo.
  Future<void> skipOccurrence(int recurringCode) async {
    final item = await (select(recurringTransactions)
          ..where((tbl) => tbl.code.equals(recurringCode)))
        .getSingleOrNull();
    if (item == null) {
      return;
    }
    final nextDate = computeNextMonthDate(item.nextDueDate, item.dayOfMonth);
    await (update(recurringTransactions)
          ..where((tbl) => tbl.code.equals(recurringCode)))
        .write(RecurringTransactionsCompanion(nextDueDate: Value(nextDate)));
  }

  static DateTime computeNextMonthDate(DateTime base, int dayOfMonth) {
    final targetMonth = base.month == 12 ? 1 : base.month + 1;
    final targetYear = base.month == 12 ? base.year + 1 : base.year;
    final lastDay = DateTime(targetYear, targetMonth + 1, 0).day;
    final clampedDay = dayOfMonth > lastDay ? lastDay : dayOfMonth;
    return DateTime(targetYear, targetMonth, clampedDay);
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
