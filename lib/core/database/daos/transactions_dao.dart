import 'package:drift/drift.dart';

import '../app_database.dart';
import '../enums.dart';
import '../models/financial_models.dart';
import '../tables.dart';
import 'categories_dao.dart';

part 'transactions_dao.drift.dart';

@DriftAccessor(
  tables: [
    Users,
    Incomes,
    Expenses,
    CreditCards,
    Invoices,
    Investments,
    ExpenseCategories,
    ExpenseSubcategories,
  ],
)
class TransactionsDao extends DatabaseAccessor<AppDatabase>
    with _$TransactionsDaoMixin {
  TransactionsDao(super.db);

  /// Saldo disponível em conta (em centavos):
  /// `SUM(Incomes) - SUM(Expenses à vista) - SUM(Faturas pagas) - SUM(Investments)`.
  Stream<int> watchAvailableBalanceCents(int userCode) {
    const sql = '''
      SELECT
        COALESCE((SELECT SUM(value_cents) FROM incomes WHERE user_code = ?), 0)
        - COALESCE((SELECT SUM(value_cents) FROM expenses WHERE user_code = ? AND invoice_code IS NULL), 0)
        - COALESCE((
            SELECT SUM(e.value_cents)
            FROM expenses e
            INNER JOIN invoices inv ON inv.code = e.invoice_code
            WHERE e.user_code = ? AND inv.status = 'paid'
          ), 0)
        - COALESCE((SELECT SUM(value_cents) FROM investments WHERE user_code = ?), 0)
        AS available_balance_cents
    ''';

    return customSelect(
      sql,
      variables: [
        Variable.withInt(userCode),
        Variable.withInt(userCode),
        Variable.withInt(userCode),
        Variable.withInt(userCode),
      ],
      readsFrom: {incomes, expenses, invoices, investments},
    ).watchSingle().map((row) => row.read<int>('available_balance_cents'));
  }

  Future<int> getAvailableBalanceCents(int userCode) {
    return watchAvailableBalanceCents(userCode).first;
  }

  Future<int> addIncome({
    required int userCode,
    required int valueCents,
    required String institution,
    required DateTime date,
    required String source,
    required String type,
    int? colorHex,
  }) {
    _assertPositiveCents(valueCents);
    final resolvedColor = colorHex ?? CategoriesDao.colorHexForIncomeType(type);
    return into(incomes).insert(
      IncomesCompanion.insert(
        userCode: userCode,
        valueCents: valueCents,
        institution: institution.trim(),
        date: date,
        source: source.trim(),
        type: type.trim(),
        colorHex: Value(resolvedColor),
      ),
    );
  }

  Future<void> updateIncome({
    required int code,
    required int valueCents,
    required String institution,
    required DateTime date,
    required String source,
    required String type,
    int? colorHex,
  }) async {
    _assertPositiveCents(valueCents);
    final resolvedColor = colorHex ?? CategoriesDao.colorHexForIncomeType(type);
    await (update(incomes)..where((tbl) => tbl.code.equals(code))).write(
      IncomesCompanion(
        valueCents: Value(valueCents),
        institution: Value(institution.trim()),
        date: Value(date),
        source: Value(source.trim()),
        type: Value(type.trim()),
        colorHex: Value(resolvedColor),
      ),
    );
  }

  Future<int> deleteIncome(int code) {
    return (delete(incomes)..where((tbl) => tbl.code.equals(code))).go();
  }

  Future<Income?> getIncomeByCode(int code) {
    return (select(incomes)..where((tbl) => tbl.code.equals(code)))
        .getSingleOrNull();
  }

  /// Registra uma despesa aplicando a regra automática de alocação em fatura
  /// quando `paymentMethod == PaymentMethod.creditCard`.
  Future<int> addExpense({
    required int userCode,
    required String type,
    required int valueCents,
    required DateTime date,
    required PaymentMethod paymentMethod,
    int? creditCardCode,
    int? categoryCode,
    int? subcategoryCode,
  }) {
    _assertPositiveCents(valueCents);

    return transaction(() async {
      final resolvedInvoiceCode = await _resolveInvoiceCodeForExpense(
        date: date,
        paymentMethod: paymentMethod,
        creditCardCode: creditCardCode,
      );

      return into(expenses).insert(
        ExpensesCompanion.insert(
          userCode: userCode,
          type: type.trim(),
          valueCents: valueCents,
          date: date,
          paymentMethod: paymentMethod,
          invoiceCode: Value(resolvedInvoiceCode),
          categoryCode: Value(categoryCode),
          subcategoryCode: Value(subcategoryCode),
        ),
      );
    });
  }

  Future<void> updateExpense({
    required int code,
    required String type,
    required int valueCents,
    required DateTime date,
    required PaymentMethod paymentMethod,
    int? creditCardCode,
    int? categoryCode,
    int? subcategoryCode,
  }) async {
    _assertPositiveCents(valueCents);

    await transaction(() async {
      final resolvedInvoiceCode = await _resolveInvoiceCodeForExpense(
        date: date,
        paymentMethod: paymentMethod,
        creditCardCode: creditCardCode,
      );

      await (update(expenses)..where((tbl) => tbl.code.equals(code))).write(
        ExpensesCompanion(
          type: Value(type.trim()),
          valueCents: Value(valueCents),
          date: Value(date),
          paymentMethod: Value(paymentMethod),
          invoiceCode: Value(resolvedInvoiceCode),
          categoryCode: Value(categoryCode),
          subcategoryCode: Value(subcategoryCode),
        ),
      );
    });
  }

  Future<int> deleteExpense(int code) {
    return (delete(expenses)..where((tbl) => tbl.code.equals(code))).go();
  }

  Future<Expense?> getExpenseByCode(int code) {
    return (select(expenses)..where((tbl) => tbl.code.equals(code)))
        .getSingleOrNull();
  }

  Future<int?> getCardCodeForInvoice(int? invoiceCode) async {
    if (invoiceCode == null) {
      return null;
    }
    final inv = await (select(invoices)
          ..where((tbl) => tbl.code.equals(invoiceCode)))
        .getSingleOrNull();
    return inv?.creditCardCode;
  }

  /// Lista unificada e reativa de movimentações recentes (entradas, saídas e aportes).
  Stream<List<RecentActivityItem>> watchRecentActivities(
    int userCode, {
    int? limit,
  }) {
    const sql = '''
      SELECT
        'income' AS kind,
        code AS entity_code,
        source AS title,
        type || ' • ' || institution AS subtitle,
        value_cents,
        date,
        NULL AS payment_method,
        NULL AS invoice_code,
        NULL AS category_code,
        NULL AS subcategory_code,
        color_hex AS category_color_hex
      FROM incomes
      WHERE user_code = ?

      UNION ALL

      SELECT
        'expense' AS kind,
        e.code AS entity_code,
        e.type AS title,
        e.payment_method AS subtitle,
        e.value_cents,
        e.date,
        e.payment_method,
        e.invoice_code,
        e.category_code,
        e.subcategory_code,
        c.color_hex AS category_color_hex
      FROM expenses e
      LEFT JOIN expense_categories c ON c.code = e.category_code
      WHERE e.user_code = ?

      UNION ALL

      SELECT
        'investment' AS kind,
        code AS entity_code,
        'Aporte • ' || type AS title,
        institution AS subtitle,
        value_cents,
        date,
        NULL AS payment_method,
        NULL AS invoice_code,
        NULL AS category_code,
        NULL AS subcategory_code,
        color_hex AS category_color_hex
      FROM investments
      WHERE user_code = ?

      ORDER BY date DESC, entity_code DESC
    ''';

    return customSelect(
      sql,
      variables: [
        Variable.withInt(userCode),
        Variable.withInt(userCode),
        Variable.withInt(userCode),
      ],
      readsFrom: {incomes, expenses, investments, expenseCategories},
    ).watch().map((rows) {
      final mapped = rows.map((row) {
        final rawKind = row.read<String>('kind');
        final rawMethod = row.readNullable<String>('payment_method');
        final method =
            rawMethod != null ? PaymentMethod.fromDb(rawMethod) : null;

        final kind = switch (rawKind) {
          'income' => ActivityKind.income,
          'investment' => ActivityKind.investment,
          _ => ActivityKind.expense,
        };

        final subtitle = kind == ActivityKind.expense && method != null
            ? method.label
            : row.read<String>('subtitle');

        return RecentActivityItem(
          kind: kind,
          entityCode: row.read<int>('entity_code'),
          title: row.read<String>('title'),
          subtitle: subtitle,
          valueCents: row.read<int>('value_cents'),
          date: row.read<DateTime>('date'),
          paymentMethod: method,
          invoiceCode: row.readNullable<int>('invoice_code'),
          categoryCode: row.readNullable<int>('category_code'),
          subcategoryCode: row.readNullable<int>('subcategory_code'),
          categoryColorHex: row.readNullable<int>('category_color_hex'),
        );
      }).toList();

      if (limit != null && mapped.length > limit) {
        return mapped.sublist(0, limit);
      }
      return mapped;
    });
  }

  /// Série mensal de receitas e despesas para gráfico de barras (`fl_chart`).
  Stream<List<MonthlyCashFlowPoint>> watchMonthlyCashFlow(
    int userCode, {
    int months = 6,
  }) {
    const sql = '''
      SELECT 'income' AS kind, value_cents, date FROM incomes WHERE user_code = ?
      UNION ALL
      SELECT 'expense' AS kind, value_cents, date FROM expenses WHERE user_code = ?
    ''';

    return customSelect(
      sql,
      variables: [
        Variable.withInt(userCode),
        Variable.withInt(userCode),
      ],
      readsFrom: {incomes, expenses},
    ).watch().map((rows) {
      final now = DateTime.now();
      final periods = <({int year, int month})>[];
      for (var i = months - 1; i >= 0; i--) {
        final d = DateTime(now.year, now.month - i, 1);
        periods.add((year: d.year, month: d.month));
      }

      final incomeByPeriod = <(int, int), int>{};
      final expenseByPeriod = <(int, int), int>{};

      for (final row in rows) {
        final kind = row.read<String>('kind');
        final cents = row.read<int>('value_cents');
        final dt = row.read<DateTime>('date');
        final key = (dt.year, dt.month);
        if (kind == 'income') {
          incomeByPeriod[key] = (incomeByPeriod[key] ?? 0) + cents;
        } else {
          expenseByPeriod[key] = (expenseByPeriod[key] ?? 0) + cents;
        }
      }

      return periods.map((p) {
        final key = (p.year, p.month);
        return MonthlyCashFlowPoint(
          month: p.month,
          year: p.year,
          incomeCents: incomeByPeriod[key] ?? 0,
          expenseCents: expenseByPeriod[key] ?? 0,
        );
      }).toList();
    });
  }

  /// Distribuição de despesas por categoria no mês/ano especificado.
  Stream<List<ExpenseCategorySlice>> watchExpenseBreakdownByCategory(
    int userCode, {
    required int month,
    required int year,
  }) {
    const sql = '''
      SELECT
        COALESCE(c.name, e.type) AS category_name,
        COALESCE(c.color_hex, 0xFF3B82C4) AS color_hex,
        e.value_cents AS value_cents,
        e.date AS date
      FROM expenses e
      LEFT JOIN expense_categories c ON c.code = e.category_code
      WHERE e.user_code = ?
    ''';

    return customSelect(
      sql,
      variables: [Variable.withInt(userCode)],
      readsFrom: {expenses, expenseCategories},
    ).watch().map((rows) {
      final totals = <String, ({int cents, int colorHex})>{};
      var grandTotal = 0;

      for (final row in rows) {
        final dt = row.read<DateTime>('date');
        if (dt.month != month || dt.year != year) continue;

        final rawName = row.read<String>('category_name');
        final cleanName = rawName.split(' • ').first.trim();
        final colorHex = row.read<int>('color_hex');
        final cents = row.read<int>('value_cents');
        grandTotal += cents;

        final current = totals[cleanName];
        totals[cleanName] = (
          cents: (current?.cents ?? 0) + cents,
          colorHex: current?.colorHex ?? colorHex,
        );
      }

      if (grandTotal <= 0) {
        return const <ExpenseCategorySlice>[];
      }

      final slices = totals.entries.map((entry) {
        return ExpenseCategorySlice(
          name: entry.key,
          colorHex: entry.value.colorHex,
          totalCents: entry.value.cents,
          percentage: (entry.value.cents * 100.0) / grandTotal,
        );
      }).toList()
        ..sort((a, b) => b.totalCents.compareTo(a.totalCents));

      return slices;
    });
  }

  Future<int?> _resolveInvoiceCodeForExpense({
    required DateTime date,
    required PaymentMethod paymentMethod,
    required int? creditCardCode,
  }) async {
    if (paymentMethod != PaymentMethod.creditCard) {
      return null;
    }

    if (creditCardCode == null) {
      throw ArgumentError(
        'creditCardCode é obrigatório quando o método de pagamento é credit_card.',
      );
    }

    final card = await (select(creditCards)
          ..where((tbl) => tbl.code.equals(creditCardCode)))
        .getSingleOrNull();
    if (card == null) {
      throw StateError('Cartão de crédito ($creditCardCode) não encontrado.');
    }

    final targetPeriod = InvoicePeriod.fromPurchaseDate(
      purchaseDate: date,
      closingDay: card.closingDay,
    );

    final existingInvoice = await (select(invoices)
          ..where(
            (tbl) =>
                tbl.creditCardCode.equals(card.code) &
                tbl.referenceMonth.equals(targetPeriod.month) &
                tbl.referenceYear.equals(targetPeriod.year),
          ))
        .getSingleOrNull();

    if (existingInvoice != null) {
      return existingInvoice.code;
    }

    return into(invoices).insert(
      InvoicesCompanion.insert(
        creditCardCode: card.code,
        referenceMonth: targetPeriod.month,
        referenceYear: targetPeriod.year,
        status: InvoiceStatus.open,
      ),
    );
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
