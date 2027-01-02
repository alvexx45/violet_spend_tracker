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
    FinancialInstitutions,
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

  /// Saldo disponível separado por cada instituição financeira cadastrada.
  Stream<List<InstitutionBalanceSummary>> watchInstitutionBalances(int userCode) {
    const sql = '''
      SELECT
        fi.code,
        fi.name,
        fi.color_hex,
        COALESCE((
          SELECT SUM(value_cents)
          FROM incomes
          WHERE user_code = fi.user_code AND LOWER(TRIM(institution)) = LOWER(TRIM(fi.name))
        ), 0)
        - COALESCE((
          SELECT SUM(value_cents)
          FROM expenses
          WHERE user_code = fi.user_code
            AND invoice_code IS NULL
            AND LOWER(TRIM(institution)) = LOWER(TRIM(fi.name))
        ), 0)
        - COALESCE((
          SELECT SUM(e.value_cents)
          FROM expenses e
          INNER JOIN invoices inv ON inv.code = e.invoice_code
          INNER JOIN credit_cards c ON c.code = inv.credit_card_code
          WHERE e.user_code = fi.user_code
            AND inv.status = 'paid'
            AND LOWER(TRIM(c.institution)) = LOWER(TRIM(fi.name))
        ), 0)
        - COALESCE((
          SELECT SUM(value_cents)
          FROM investments
          WHERE user_code = fi.user_code
            AND LOWER(TRIM(COALESCE(NULLIF(source_institution, ''), institution))) = LOWER(TRIM(fi.name))
        ), 0)
        AS balance_cents
      FROM financial_institutions fi
      WHERE fi.user_code = ?
      ORDER BY fi.name COLLATE NOCASE ASC
    ''';

    return customSelect(
      sql,
      variables: [Variable.withInt(userCode)],
      readsFrom: {
        financialInstitutions,
        incomes,
        expenses,
        invoices,
        creditCards,
        investments,
      },
    ).watch().map((rows) {
      return rows.map((row) {
        return InstitutionBalanceSummary(
          code: row.read<int>('code'),
          name: row.read<String>('name'),
          colorHex: row.read<int>('color_hex'),
          balanceCents: row.read<int>('balance_cents'),
        );
      }).toList();
    });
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
  ///
  /// Quando `installments > 1` no cartão de crédito, divide o valor total em
  /// centavos inteiros sem erro de arredondamento e aloca cada parcela na
  /// fatura mensal consecutiva correspondente.
  Future<int> addExpense({
    required int userCode,
    required String type,
    required int valueCents,
    required DateTime date,
    required PaymentMethod paymentMethod,
    int? creditCardCode,
    int? categoryCode,
    int? subcategoryCode,
    String institution = '',
    int installments = 1,
  }) {
    _assertPositiveCents(valueCents);
    if (installments < 1) {
      throw ArgumentError.value(
        installments,
        'installments',
        'O número de parcelas deve ser no mínimo 1.',
      );
    }

    return transaction(() async {
      if (paymentMethod == PaymentMethod.creditCard && installments > 1) {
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

        final firstPeriod = InvoicePeriod.fromPurchaseDate(
          purchaseDate: date,
          closingDay: card.closingDay,
        );
        final baseCents = valueCents ~/ installments;
        final remainder = valueCents % installments;
        final cleanType = type.trim();

        var firstInsertedCode = 0;
        for (var i = 0; i < installments; i++) {
          final totalMonths = (firstPeriod.year * 12) + (firstPeriod.month - 1) + i;
          final targetYear = totalMonths ~/ 12;
          final targetMonth = (totalMonths % 12) + 1;

          final invoiceCode = await _ensureInvoiceForPeriod(
            creditCardCode: card.code,
            referenceMonth: targetMonth,
            referenceYear: targetYear,
          );

          final parcelCents = baseCents + (i < remainder ? 1 : 0);
          final parcelDate = _addMonthsClamped(date, i);

          final inserted = await into(expenses).insert(
            ExpensesCompanion.insert(
              userCode: userCode,
              type: '$cleanType (${i + 1}/$installments)',
              valueCents: parcelCents,
              date: parcelDate,
              paymentMethod: paymentMethod,
              invoiceCode: Value(invoiceCode),
              categoryCode: Value(categoryCode),
              subcategoryCode: Value(subcategoryCode),
              institution: Value(card.institution.trim()),
            ),
          );
          if (i == 0) {
            firstInsertedCode = inserted;
          }
        }
        return firstInsertedCode;
      }

      final resolvedInvoiceCode = await _resolveInvoiceCodeForExpense(
        date: date,
        paymentMethod: paymentMethod,
        creditCardCode: creditCardCode,
      );

      final resolvedInstitution = await _resolveExpenseInstitution(
        paymentMethod: paymentMethod,
        creditCardCode: creditCardCode,
        fallback: institution,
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
          institution: Value(resolvedInstitution),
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
    String institution = '',
  }) async {
    _assertPositiveCents(valueCents);
    final existing = await getExpenseByCode(code);
    if (existing != null &&
        await db.categoriesDao.isCategoryArchived(existing.categoryCode)) {
      throw StateError(
        'Despesas de uma coleção arquivada são somente leitura.',
      );
    }

    await transaction(() async {
      final resolvedInvoiceCode = await _resolveInvoiceCodeForExpense(
        date: date,
        paymentMethod: paymentMethod,
        creditCardCode: creditCardCode,
      );

      final resolvedInstitution = await _resolveExpenseInstitution(
        paymentMethod: paymentMethod,
        creditCardCode: creditCardCode,
        fallback: institution,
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
          institution: Value(resolvedInstitution),
        ),
      );
    });
  }

  Future<String> _resolveExpenseInstitution({
    required PaymentMethod paymentMethod,
    required int? creditCardCode,
    required String fallback,
  }) async {
    if (paymentMethod == PaymentMethod.creditCard && creditCardCode != null) {
      final card = await (select(creditCards)
            ..where((tbl) => tbl.code.equals(creditCardCode)))
          .getSingleOrNull();
      if (card != null && card.institution.trim().isNotEmpty) {
        return card.institution.trim();
      }
    }
    return fallback.trim();
  }

  Future<int> deleteExpense(int code) async {
    final existing = await getExpenseByCode(code);
    if (existing != null &&
        await db.categoriesDao.isCategoryArchived(existing.categoryCode)) {
      throw StateError(
        'Despesas de uma coleção arquivada são somente leitura.',
      );
    }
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
    final sql = '''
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
        color_hex AS category_color_hex,
        institution AS institution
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
        c.color_hex AS category_color_hex,
        COALESCE(NULLIF(e.institution, ''), card.institution, '') AS institution
      FROM expenses e
      LEFT JOIN expense_categories c ON c.code = e.category_code
      LEFT JOIN invoices inv ON inv.code = e.invoice_code
      LEFT JOIN credit_cards card ON card.code = inv.credit_card_code
      WHERE e.user_code = ?

      UNION ALL

      SELECT
        'investment' AS kind,
        code AS entity_code,
        'Aporte • ' || type AS title,
        CASE
          WHEN source_institution != '' AND source_institution != institution
            THEN source_institution || ' → ' || institution
          ELSE institution
        END AS subtitle,
        value_cents,
        date,
        NULL AS payment_method,
        NULL AS invoice_code,
        NULL AS category_code,
        NULL AS subcategory_code,
        color_hex AS category_color_hex,
        institution AS institution
      FROM investments
      WHERE user_code = ?

      ORDER BY date DESC, entity_code DESC
      ${limit != null ? 'LIMIT ?' : ''}
    ''';

    final variables = <Variable<Object>>[
      Variable.withInt(userCode),
      Variable.withInt(userCode),
      Variable.withInt(userCode),
      if (limit != null) Variable.withInt(limit),
    ];

    return customSelect(
      sql,
      variables: variables,
      readsFrom: {
        incomes,
        expenses,
        investments,
        expenseCategories,
        invoices,
        creditCards,
      },
    ).watch().map((rows) {
      return rows.map((row) {
        final rawKind = row.read<String>('kind');
        final rawMethod = row.readNullable<String>('payment_method');
        final method =
            rawMethod != null ? PaymentMethod.fromDb(rawMethod) : null;

        final kind = switch (rawKind) {
          'income' => ActivityKind.income,
          'investment' => ActivityKind.investment,
          _ => ActivityKind.expense,
        };

        final rawInstitution = row.readNullable<String>('institution') ?? '';
        final subtitle = kind == ActivityKind.expense && method != null
            ? (rawInstitution.isNotEmpty
                ? '${method.label} • $rawInstitution'
                : method.label)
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
          institution: rawInstitution.isEmpty ? null : rawInstitution,
        );
      }).toList();
    });
  }

  /// Série mensal de receitas e despesas para gráfico de barras (`fl_chart`).
  Stream<List<MonthlyCashFlowPoint>> watchMonthlyCashFlow(
    int userCode, {
    int months = 6,
  }) {
    final now = DateTime.now();
    final startWindow = DateTime(now.year, now.month - (months - 1), 1);

    const sql = '''
      SELECT 'income' AS kind, value_cents, date
      FROM incomes
      WHERE user_code = ? AND date >= ?
      UNION ALL
      SELECT 'expense' AS kind, value_cents, date
      FROM expenses
      WHERE user_code = ? AND date >= ?
    ''';

    return customSelect(
      sql,
      variables: [
        Variable.withInt(userCode),
        Variable.withDateTime(startWindow),
        Variable.withInt(userCode),
        Variable.withDateTime(startWindow),
      ],
      readsFrom: {incomes, expenses},
    ).watch().map((rows) {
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
    final startOfMonth = DateTime(year, month, 1);
    final startOfNextMonth = DateTime(year, month + 1, 1);

    const sql = '''
      SELECT
        COALESCE(c.name, e.type) AS category_name,
        COALESCE(c.color_hex, 0xFF3B82C4) AS color_hex,
        e.value_cents AS value_cents
      FROM expenses e
      LEFT JOIN expense_categories c ON c.code = e.category_code
      WHERE e.user_code = ? AND e.date >= ? AND e.date < ?
    ''';

    return customSelect(
      sql,
      variables: [
        Variable.withInt(userCode),
        Variable.withDateTime(startOfMonth),
        Variable.withDateTime(startOfNextMonth),
      ],
      readsFrom: {expenses, expenseCategories},
    ).watch().map((rows) {
      final totals = <String, ({int cents, int colorHex})>{};
      var grandTotal = 0;

      for (final row in rows) {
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

  /// Distribuição de receitas por tipo no mês/ano especificado.
  Stream<List<ExpenseCategorySlice>> watchIncomeBreakdownByCategory(
    int userCode, {
    required int month,
    required int year,
  }) {
    final startOfMonth = DateTime(year, month, 1);
    final startOfNextMonth = DateTime(year, month + 1, 1);

    const sql = '''
      SELECT
        type AS category_name,
        color_hex AS color_hex,
        value_cents AS value_cents
      FROM incomes
      WHERE user_code = ? AND date >= ? AND date < ?
    ''';

    return customSelect(
      sql,
      variables: [
        Variable.withInt(userCode),
        Variable.withDateTime(startOfMonth),
        Variable.withDateTime(startOfNextMonth),
      ],
      readsFrom: {incomes},
    ).watch().map((rows) {
      final totals = <String, ({int cents, int colorHex})>{};
      var grandTotal = 0;

      for (final row in rows) {
        final name = row.read<String>('category_name').trim();
        final colorHex = row.read<int>('color_hex');
        final cents = row.read<int>('value_cents');
        grandTotal += cents;

        final current = totals[name];
        totals[name] = (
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

  /// Lista despesas pertencentes a uma coleção específica (`categoryCode`),
  /// de forma global (`month == null`) ou mensal (`month` e `year` informados).
  Stream<List<Expense>> watchExpensesForCollection(
    int collectionCode, {
    int? month,
    int? year,
  }) {
    final query = select(expenses)
      ..where((tbl) {
        final byCollection = tbl.categoryCode.equals(collectionCode);
        if (month != null && year != null) {
          final start = DateTime(year, month, 1);
          final end = DateTime(year, month + 1, 1);
          return byCollection &
              tbl.date.isBiggerOrEqualValue(start) &
              tbl.date.isSmallerThanValue(end);
        }
        return byCollection;
      })
      ..orderBy([
        (tbl) => OrderingTerm.desc(tbl.date),
        (tbl) => OrderingTerm.desc(tbl.code),
      ]);
    return query.watch();
  }

  /// Gráfico de despesas de uma coleção agrupadas pelas categorias exclusivas
  /// da coleção (armazenadas em `ExpenseSubcategories`), global ou mensal.
  Stream<List<ExpenseCategorySlice>> watchCollectionBreakdown(
    int collectionCode, {
    int? month,
    int? year,
  }) {
    const subPalette = [
      0xFF6A28B3,
      0xFFC8286B,
      0xFF1565C0,
      0xFF00897B,
      0xFFE67E22,
      0xFF283593,
      0xFF558B2F,
      0xFFAD1457,
      0xFF0277BD,
      0xFF6D4C41,
    ];

    final hasMonthFilter = month != null && year != null;
    final dateFilter = hasMonthFilter ? 'AND e.date >= ? AND e.date < ?' : '';
    final sql = '''
      SELECT
        COALESCE(s.name, 'Geral') AS sub_name,
        COALESCE(SUM(e.value_cents), 0) AS total_cents
      FROM expenses e
      LEFT JOIN expense_subcategories s ON s.code = e.subcategory_code
      WHERE e.category_code = ? $dateFilter
      GROUP BY COALESCE(s.name, 'Geral')
      ORDER BY total_cents DESC
    ''';

    final variables = <Variable<Object>>[
      Variable.withInt(collectionCode),
      if (hasMonthFilter) ...[
        Variable.withDateTime(DateTime(year, month, 1)),
        Variable.withDateTime(DateTime(year, month + 1, 1)),
      ],
    ];

    return customSelect(
      sql,
      variables: variables,
      readsFrom: {expenses, expenseSubcategories},
    ).watch().map((rows) {
      final grandTotal = rows.fold<int>(
        0,
        (acc, row) => acc + row.read<int>('total_cents'),
      );
      if (grandTotal <= 0) {
        return const <ExpenseCategorySlice>[];
      }
      return List.generate(rows.length, (index) {
        final row = rows[index];
        final name = row.read<String>('sub_name');
        final cents = row.read<int>('total_cents');
        return ExpenseCategorySlice(
          name: name,
          colorHex: subPalette[index % subPalette.length],
          totalCents: cents,
          percentage: (cents * 100.0) / grandTotal,
        );
      });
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

    return _ensureInvoiceForPeriod(
      creditCardCode: card.code,
      referenceMonth: targetPeriod.month,
      referenceYear: targetPeriod.year,
    );
  }

  Future<int> _ensureInvoiceForPeriod({
    required int creditCardCode,
    required int referenceMonth,
    required int referenceYear,
  }) async {
    final existingInvoice = await (select(invoices)
          ..where(
            (tbl) =>
                tbl.creditCardCode.equals(creditCardCode) &
                tbl.referenceMonth.equals(referenceMonth) &
                tbl.referenceYear.equals(referenceYear),
          ))
        .getSingleOrNull();

    if (existingInvoice != null) {
      return existingInvoice.code;
    }

    return into(invoices).insert(
      InvoicesCompanion.insert(
        creditCardCode: creditCardCode,
        referenceMonth: referenceMonth,
        referenceYear: referenceYear,
        status: InvoiceStatus.open,
      ),
    );
  }

  DateTime _addMonthsClamped(DateTime date, int monthsToAdd) {
    final totalMonths = (date.year * 12) + (date.month - 1) + monthsToAdd;
    final targetYear = totalMonths ~/ 12;
    final targetMonth = (totalMonths % 12) + 1;
    final lastDay = DateTime(targetYear, targetMonth + 1, 0).day;
    final clampedDay = date.day > lastDay ? lastDay : date.day;
    return DateTime(
      targetYear,
      targetMonth,
      clampedDay,
      date.hour,
      date.minute,
      date.second,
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
