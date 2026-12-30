import 'package:drift/drift.dart';

import '../app_database.dart';
import '../enums.dart';
import '../models/financial_models.dart';
import '../tables.dart';

part 'cards_dao.drift.dart';

@DriftAccessor(tables: [CreditCards, Invoices, Expenses])
class CardsDao extends DatabaseAccessor<AppDatabase> with _$CardsDaoMixin {
  CardsDao(super.db);

  Future<int> createCreditCard({
    required int userCode,
    required String name,
    required String institution,
    required int limitCents,
    required int closingDay,
    required int dueDay,
  }) {
    _validateCardFields(
      limitCents: limitCents,
      closingDay: closingDay,
      dueDay: dueDay,
    );

    return into(creditCards).insert(
      CreditCardsCompanion.insert(
        userCode: userCode,
        name: name.trim(),
        institution: institution.trim(),
        limitCents: limitCents,
        closingDay: closingDay,
        dueDay: dueDay,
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
  }) async {
    _validateCardFields(
      limitCents: limitCents,
      closingDay: closingDay,
      dueDay: dueDay,
    );

    await (update(creditCards)..where((tbl) => tbl.code.equals(code))).write(
      CreditCardsCompanion(
        name: Value(name.trim()),
        institution: Value(institution.trim()),
        limitCents: Value(limitCents),
        closingDay: Value(closingDay),
        dueDay: Value(dueDay),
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

  /// Lista faturas não pagas com despesas registradas para alertas de vencimento.
  Stream<List<InvoiceMonthlyView>> watchPendingInvoices(int userCode) {
    final triggerStream = customSelect(
      'SELECT 1',
      readsFrom: {creditCards, invoices, expenses},
    ).watch();

    return triggerStream.asyncMap((_) async {
      final userCards = await (select(creditCards)
            ..where((tbl) => tbl.userCode.equals(userCode)))
          .get();
      if (userCards.isEmpty) {
        return const <InvoiceMonthlyView>[];
      }

      final cardMap = {for (final card in userCards) card.code: card};
      final pending = await (select(invoices)
            ..where(
              (tbl) =>
                  tbl.creditCardCode.isIn(cardMap.keys) &
                  tbl.status.equalsValue(InvoiceStatus.paid).not(),
            )
            ..orderBy([
              (tbl) => OrderingTerm.asc(tbl.referenceYear),
              (tbl) => OrderingTerm.asc(tbl.referenceMonth),
            ]))
          .get();

      final results = <InvoiceMonthlyView>[];
      for (final inv in pending) {
        final totalCents = await getInvoiceTotalCents(inv.code);
        if (totalCents <= 0) {
          continue;
        }
        final card = cardMap[inv.creditCardCode]!;
        results.add(
          InvoiceMonthlyView(
            card: card,
            period: InvoicePeriod(
              month: inv.referenceMonth,
              year: inv.referenceYear,
            ),
            invoice: inv,
            totalCents: totalCents,
            expenses: const [],
          ),
        );
      }
      return results;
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
