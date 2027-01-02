import 'package:drift/drift.dart';

import '../app_database.dart';
import '../enums.dart';
import '../models/financial_models.dart';
import '../tables.dart';

part 'cards_dao.drift.dart';

@DriftAccessor(tables: [CreditCards, Invoices, Expenses])
class CardsDao extends DatabaseAccessor<AppDatabase> with _$CardsDaoMixin {
  CardsDao(super.db);

  /// Paleta exclusiva para diferenciar cartões de crédito.
  static const List<int> cardPaletteHex = [
    0xFF7B1FA2, // Roxo
    0xFF141414, // Preto
    0xFF1565C0, // Azul
    0xFFC8286B, // Magenta
    0xFF00695C, // Esmeralda
    0xFFE65100, // Laranja
    0xFF283593, // Índigo
    0xFF455A64, // Grafite
    0xFF880E4F, // Bordô
    0xFF0277BD, // Oceano
  ];

  Future<Set<int>> getUsedCardColors(int userCode, {int? excludeCardCode}) async {
    final cards = await (select(creditCards)
          ..where((tbl) => tbl.userCode.equals(userCode)))
        .get();
    return cards
        .where((c) => excludeCardCode == null || c.code != excludeCardCode)
        .map((c) => c.colorHex)
        .toSet();
  }

  Future<int> _resolveCardColor(
    int userCode,
    int? preferredColorHex, {
    int? excludeCardCode,
  }) async {
    final used = await getUsedCardColors(
      userCode,
      excludeCardCode: excludeCardCode,
    );
    if (preferredColorHex != null && !used.contains(preferredColorHex)) {
      return preferredColorHex;
    }
    return cardPaletteHex.firstWhere(
      (hex) => !used.contains(hex),
      orElse: () => preferredColorHex ?? cardPaletteHex.first,
    );
  }

  Future<int> createCreditCard({
    required int userCode,
    required String name,
    required String institution,
    required int limitCents,
    required int closingDay,
    required int dueDay,
    int? colorHex,
  }) async {
    _validateCardFields(
      limitCents: limitCents,
      closingDay: closingDay,
      dueDay: dueDay,
    );
    final resolvedColor = await _resolveCardColor(userCode, colorHex);

    return into(creditCards).insert(
      CreditCardsCompanion.insert(
        userCode: userCode,
        name: name.trim(),
        institution: institution.trim(),
        limitCents: limitCents,
        closingDay: closingDay,
        dueDay: dueDay,
        colorHex: Value(resolvedColor),
      ),
    );
  }

  Future<void> updateCreditCard({
    required int code,
    required String name,
    required String institution,
    required int limitCents,
    required int closingDay,
    required int dueDay,
    int? colorHex,
  }) async {
    _validateCardFields(
      limitCents: limitCents,
      closingDay: closingDay,
      dueDay: dueDay,
    );

    final existing = await (select(creditCards)
          ..where((tbl) => tbl.code.equals(code)))
        .getSingleOrNull();
    final resolvedColor = existing != null
        ? await _resolveCardColor(
            existing.userCode,
            colorHex ?? existing.colorHex,
            excludeCardCode: code,
          )
        : (colorHex ?? cardPaletteHex.first);

    await (update(creditCards)..where((tbl) => tbl.code.equals(code))).write(
      CreditCardsCompanion(
        name: Value(name.trim()),
        institution: Value(institution.trim()),
        limitCents: Value(limitCents),
        closingDay: Value(closingDay),
        dueDay: Value(dueDay),
        colorHex: Value(resolvedColor),
      ),
    );
  }

  Future<int> deleteCreditCard(int code) {
    return (delete(creditCards)..where((tbl) => tbl.code.equals(code))).go();
  }

  Stream<List<CreditCard>> watchCards(int userCode) {
    return (select(creditCards)
          ..where((tbl) => tbl.userCode.equals(userCode))
          ..orderBy([(tbl) => OrderingTerm.asc(tbl.code)]))
        .watch();
  }

  /// Observa todos os cartões do usuário com o respectivo limite comprometido e disponível.
  Stream<List<CreditCardLimitSummary>> watchCardLimitSummaries(int userCode) {
    const sql = '''
      SELECT
        c.code,
        c.user_code,
        c.name,
        c.institution,
        c.limit_cents,
        c.closing_day,
        c.due_day,
        c.color_hex,
        COALESCE((
          SELECT SUM(e.value_cents)
          FROM expenses e
          INNER JOIN invoices inv ON inv.code = e.invoice_code
          WHERE inv.credit_card_code = c.code AND inv.status != 'paid'
        ), 0) AS committed_cents
      FROM credit_cards c
      WHERE c.user_code = ?
      ORDER BY c.code ASC
    ''';

    return customSelect(
      sql,
      variables: [Variable.withInt(userCode)],
      readsFrom: {creditCards, invoices, expenses},
    ).watch().map((rows) {
      return rows.map((row) {
        final card = CreditCard(
          code: row.read<int>('code'),
          userCode: row.read<int>('user_code'),
          name: row.read<String>('name'),
          institution: row.read<String>('institution'),
          limitCents: row.read<int>('limit_cents'),
          closingDay: row.read<int>('closing_day'),
          dueDay: row.read<int>('due_day'),
          colorHex: row.read<int>('color_hex'),
        );
        return CreditCardLimitSummary(
          card: card,
          committedCents: row.read<int>('committed_cents'),
        );
      }).toList();
    });
  }

  /// Observa o limite comprometido e disponível de um único cartão.
  Stream<CreditCardLimitSummary?> watchSingleCardLimitSummary(
    int creditCardCode,
  ) {
    const sql = '''
      SELECT
        c.code,
        c.user_code,
        c.name,
        c.institution,
        c.limit_cents,
        c.closing_day,
        c.due_day,
        c.color_hex,
        COALESCE((
          SELECT SUM(e.value_cents)
          FROM expenses e
          INNER JOIN invoices inv ON inv.code = e.invoice_code
          WHERE inv.credit_card_code = c.code AND inv.status != 'paid'
        ), 0) AS committed_cents
      FROM credit_cards c
      WHERE c.code = ?
    ''';

    return customSelect(
      sql,
      variables: [Variable.withInt(creditCardCode)],
      readsFrom: {creditCards, invoices, expenses},
    ).watchSingleOrNull().map((row) {
      if (row == null) {
        return null;
      }
      final card = CreditCard(
        code: row.read<int>('code'),
        userCode: row.read<int>('user_code'),
        name: row.read<String>('name'),
        institution: row.read<String>('institution'),
        limitCents: row.read<int>('limit_cents'),
        closingDay: row.read<int>('closing_day'),
        dueDay: row.read<int>('due_day'),
        colorHex: row.read<int>('color_hex'),
      );
      return CreditCardLimitSummary(
        card: card,
        committedCents: row.read<int>('committed_cents'),
      );
    });
  }

  Future<CreditCardLimitSummary?> getCardLimitSummary(int creditCardCode) {
    return watchSingleCardLimitSummary(creditCardCode).first;
  }

  /// Calcula via SQL (`SUM(value_cents)`) o total de uma fatura específica.
  Future<int> getInvoiceTotalCents(int invoiceCode) async {
    final row = await customSelect(
      'SELECT COALESCE(SUM(value_cents), 0) AS total_cents FROM expenses WHERE invoice_code = ?',
      variables: [Variable.withInt(invoiceCode)],
      readsFrom: {expenses},
    ).getSingle();
    return row.read<int>('total_cents');
  }

  Future<Invoice?> getInvoiceByPeriod({
    required int creditCardCode,
    required int referenceMonth,
    required int referenceYear,
  }) {
    return (select(invoices)
          ..where(
            (tbl) =>
                tbl.creditCardCode.equals(creditCardCode) &
                tbl.referenceMonth.equals(referenceMonth) &
                tbl.referenceYear.equals(referenceYear),
          ))
        .getSingleOrNull();
  }

  Future<List<Invoice>> getInvoicesForCard(int creditCardCode) {
    return (select(invoices)
          ..where((tbl) => tbl.creditCardCode.equals(creditCardCode))
          ..orderBy([
            (tbl) => OrderingTerm.asc(tbl.referenceYear),
            (tbl) => OrderingTerm.asc(tbl.referenceMonth),
          ]))
        .get();
  }

  /// Observa a fatura de um cartão em um mês/ano específico, calculando o total via SQL
  /// (`SUM(value_cents)`) e listando suas despesas.
  Stream<InvoiceMonthlyView?> watchMonthlyInvoice({
    required int creditCardCode,
    required int referenceMonth,
    required int referenceYear,
  }) {
    final triggerStream = customSelect(
      'SELECT 1',
      readsFrom: {creditCards, invoices, expenses},
    ).watch();

    return triggerStream.asyncMap((_) async {
      final card = await (select(creditCards)
            ..where((tbl) => tbl.code.equals(creditCardCode)))
          .getSingleOrNull();
      if (card == null) {
        return null;
      }

      final invoice = await getInvoiceByPeriod(
        creditCardCode: creditCardCode,
        referenceMonth: referenceMonth,
        referenceYear: referenceYear,
      );

      if (invoice == null) {
        return InvoiceMonthlyView(
          card: card,
          period: InvoicePeriod(month: referenceMonth, year: referenceYear),
          invoice: null,
          totalCents: 0,
          expenses: const [],
        );
      }

      final totalCents = await getInvoiceTotalCents(invoice.code);
      final invoiceExpenses = await (select(expenses)
            ..where((tbl) => tbl.invoiceCode.equals(invoice.code))
            ..orderBy([
              (tbl) => OrderingTerm.desc(tbl.date),
              (tbl) => OrderingTerm.desc(tbl.code),
            ]))
          .get();

      return InvoiceMonthlyView(
        card: card,
        period: InvoicePeriod(month: referenceMonth, year: referenceYear),
        invoice: invoice,
        totalCents: totalCents,
        expenses: invoiceExpenses,
      );
    });
  }

  Future<void> closeInvoice(int invoiceCode) async {
    await (update(invoices)..where((tbl) => tbl.code.equals(invoiceCode)))
        .write(
      const InvoicesCompanion(
        status: Value(InvoiceStatus.closed),
      ),
    );
  }

  /// Marca uma fatura como `paid`, registra `paidAt` e libera imediatamente o limite.
  Future<void> payInvoice(
    int invoiceCode, {
    DateTime? paidAt,
  }) async {
    final timestamp = paidAt ?? DateTime.now();
    await (update(invoices)..where((tbl) => tbl.code.equals(invoiceCode)))
        .write(
      InvoicesCompanion(
        status: const Value(InvoiceStatus.paid),
        paidAt: Value(timestamp),
      ),
    );
  }

  Future<InvoicePeriod> getNextUnpaidInvoicePeriod(int creditCardCode) async {
    final unpaid = await (select(invoices)
          ..where(
            (tbl) =>
                tbl.creditCardCode.equals(creditCardCode) &
                tbl.status.equalsValue(InvoiceStatus.paid).not(),
          )
          ..orderBy([
            (tbl) => OrderingTerm.asc(tbl.referenceYear),
            (tbl) => OrderingTerm.asc(tbl.referenceMonth),
          ]))
        .get();
    for (final inv in unpaid) {
      final total = await getInvoiceTotalCents(inv.code);
      if (total > 0) {
        return InvoicePeriod(
          month: inv.referenceMonth,
          year: inv.referenceYear,
        );
      }
    }
    if (unpaid.isNotEmpty) {
      return InvoicePeriod(
        month: unpaid.first.referenceMonth,
        year: unpaid.first.referenceYear,
      );
    }
    final now = DateTime.now();
    return InvoicePeriod(month: now.month, year: now.year);
  }

  /// Lista faturas não pagas com despesas registradas em consulta única (`GROUP BY`),
  /// evitando queries N+1.
  Stream<List<InvoiceMonthlyView>> watchPendingInvoices(int userCode) {
    const sql = '''
      SELECT
        inv.code AS inv_code,
        inv.credit_card_code AS inv_card_code,
        inv.reference_month AS inv_month,
        inv.reference_year AS inv_year,
        inv.status AS inv_status,
        inv.paid_at AS inv_paid_at,
        c.code AS c_code,
        c.user_code AS c_user_code,
        c.name AS c_name,
        c.institution AS c_institution,
        c.limit_cents AS c_limit_cents,
        c.closing_day AS c_closing_day,
        c.due_day AS c_due_day,
        c.color_hex AS c_color_hex,
        COALESCE(SUM(e.value_cents), 0) AS total_cents
      FROM invoices inv
      INNER JOIN credit_cards c ON c.code = inv.credit_card_code
      INNER JOIN expenses e ON e.invoice_code = inv.code
      WHERE c.user_code = ? AND inv.status != 'paid'
      GROUP BY inv.code
      HAVING total_cents > 0
      ORDER BY inv.reference_year ASC, inv.reference_month ASC
    ''';

    return customSelect(
      sql,
      variables: [Variable.withInt(userCode)],
      readsFrom: {creditCards, invoices, expenses},
    ).watch().map((rows) {
      return rows.map((row) {
        final card = CreditCard(
          code: row.read<int>('c_code'),
          userCode: row.read<int>('c_user_code'),
          name: row.read<String>('c_name'),
          institution: row.read<String>('c_institution'),
          limitCents: row.read<int>('c_limit_cents'),
          closingDay: row.read<int>('c_closing_day'),
          dueDay: row.read<int>('c_due_day'),
          colorHex: row.read<int>('c_color_hex'),
        );
        final invoice = Invoice(
          code: row.read<int>('inv_code'),
          creditCardCode: row.read<int>('inv_card_code'),
          referenceMonth: row.read<int>('inv_month'),
          referenceYear: row.read<int>('inv_year'),
          status: InvoiceStatus.fromDb(row.read<String>('inv_status')),
          paidAt: row.readNullable<DateTime>('inv_paid_at'),
        );
        return InvoiceMonthlyView(
          card: card,
          period: InvoicePeriod(
            month: invoice.referenceMonth,
            year: invoice.referenceYear,
          ),
          invoice: invoice,
          totalCents: row.read<int>('total_cents'),
          expenses: const [],
        );
      }).toList();
    });
  }

  void _validateCardFields({
    required int limitCents,
    required int closingDay,
    required int dueDay,
  }) {
    if (limitCents <= 0) {
      throw ArgumentError.value(
        limitCents,
        'limitCents',
        'O limite do cartão em centavos deve ser maior que zero.',
      );
    }
    if (closingDay < 1 || closingDay > 31) {
      throw RangeError.range(closingDay, 1, 31, 'closingDay');
    }
    if (dueDay < 1 || dueDay > 31) {
      throw RangeError.range(dueDay, 1, 31, 'dueDay');
    }
  }
}
