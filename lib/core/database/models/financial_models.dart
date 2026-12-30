import '../app_database.dart';
import '../enums.dart';

/// Representa a competência mensal `(mês, ano)` de uma fatura.
class InvoicePeriod {
  const InvoicePeriod({
    required this.month,
    required this.year,
  });

  final int month;
  final int year;

  factory InvoicePeriod.fromPurchaseDate({
    required DateTime purchaseDate,
    required int closingDay,
  }) {
    if (closingDay < 1 || closingDay > 31) {
      throw RangeError.range(closingDay, 1, 31, 'closingDay');
    }
    if (purchaseDate.day >= closingDay) {
      if (purchaseDate.month == 12) {
        return InvoicePeriod(month: 1, year: purchaseDate.year + 1);
      }
      return InvoicePeriod(
        month: purchaseDate.month + 1,
        year: purchaseDate.year,
      );
    }
    return InvoicePeriod(
      month: purchaseDate.month,
      year: purchaseDate.year,
    );
  }

  InvoicePeriod previousMonth() {
    if (month == 1) {
      return InvoicePeriod(month: 12, year: year - 1);
    }
    return InvoicePeriod(month: month - 1, year: year);
  }

  InvoicePeriod nextMonth() {
    if (month == 12) {
      return InvoicePeriod(month: 1, year: year + 1);
    }
    return InvoicePeriod(month: month + 1, year: year);
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is InvoicePeriod &&
          runtimeType == other.runtimeType &&
          month == other.month &&
          year == other.year;

  @override
  int get hashCode => Object.hash(month, year);
}

/// Resumo reativo de limite de um cartão de crédito.
class CreditCardLimitSummary {
  const CreditCardLimitSummary({
    required this.card,
    required this.committedCents,
  });

  final CreditCard card;
  final int committedCents;

  int get limitCents => card.limitCents;

  int get availableCents => card.limitCents - committedCents;

  double get usedProgress {
    if (card.limitCents <= 0) {
      return 0;
    }
    final ratio = committedCents / card.limitCents;
    if (ratio < 0) return 0;
    if (ratio > 1) return 1;
    return ratio;
  }

  int get usedPercentage {
    if (card.limitCents <= 0) {
      return 0;
    }
    return ((committedCents * 100) / card.limitCents).round();
  }
}

/// Visão consolidada de uma fatura mensal e suas despesas vinculadas.
class InvoiceMonthlyView {
  const InvoiceMonthlyView({
    required this.card,
    required this.period,
    required this.invoice,
    required this.totalCents,
    required this.expenses,
  });

  final CreditCard card;
  final InvoicePeriod period;
  final Invoice? invoice;
  final int totalCents;
  final List<Expense> expenses;

  InvoiceStatus get status => invoice?.status ?? InvoiceStatus.open;

  bool get isPaid => status == InvoiceStatus.paid;

  bool get canBePaid => invoice != null && !isPaid && totalCents > 0;

  DateTime get dueDate {
    final lastDayOfMonth = DateTime(period.year, period.month + 1, 0).day;
    final clampedDay =
        card.dueDay > lastDayOfMonth ? lastDayOfMonth : card.dueDay;
    return DateTime(period.year, period.month, clampedDay);
  }
}

enum ActivityKind {
  income,
  expense,
  investment,
}

enum ActivityGrouping {
  day('Dia'),
  month('Mês'),
  year('Ano');

  const ActivityGrouping(this.label);
  final String label;
}

/// Item unificado para exibição na lista de atividades recentes.
class RecentActivityItem {
  const RecentActivityItem({
    required this.kind,
    required this.entityCode,
    required this.title,
    required this.subtitle,
    required this.valueCents,
    required this.date,
    this.paymentMethod,
    this.invoiceCode,
    this.categoryCode,
    this.subcategoryCode,
    this.categoryColorHex,
    this.institution,
  });

  final ActivityKind kind;
  final int entityCode;
  final String title;
  final String subtitle;
  final int valueCents;
  final DateTime date;
  final PaymentMethod? paymentMethod;
  final int? invoiceCode;
  final int? categoryCode;
  final int? subcategoryCode;
  final int? categoryColorHex;
  final String? institution;

  bool get isEntry => kind == ActivityKind.income;

  int get signedCents => isEntry ? valueCents : -valueCents;
}

/// Categoria de despesa com suas subcategorias associadas.
class CategoryWithSubcategories {
  const CategoryWithSubcategories({
    required this.category,
    required this.subcategories,
  });

  final ExpenseCategory category;
  final List<ExpenseSubcategory> subcategories;
}

/// Ponto mensal de receitas e despesas para gráfico de barras.
class MonthlyCashFlowPoint {
  const MonthlyCashFlowPoint({
    required this.month,
    required this.year,
    required this.incomeCents,
    required this.expenseCents,
  });

  final int month;
  final int year;
  final int incomeCents;
  final int expenseCents;
}

/// Fatia de despesas agrupadas por categoria para gráfico de rosca.
class ExpenseCategorySlice {
  const ExpenseCategorySlice({
    required this.name,
    required this.colorHex,
    required this.totalCents,
    required this.percentage,
  });

  final String name;
  final int colorHex;
  final int totalCents;
  final double percentage;
}

/// Saldo disponível calculado para uma instituição financeira específica.
class InstitutionBalanceSummary {
  const InstitutionBalanceSummary({
    required this.code,
    required this.name,
    required this.colorHex,
    required this.balanceCents,
  });

  final int code;
  final String name;
  final int colorHex;
  final int balanceCents;
}

/// Agrupamento por categoria de investimento para o gráfico `fl_chart`.
class InvestmentAllocationSlice {
  const InvestmentAllocationSlice({
    required this.type,
    required this.colorHex,
    required this.totalCents,
    required this.percentage,
  });

  final String type;
  final int colorHex;
  final int totalCents;
  final double percentage;
}

/// Diagnóstico do arquivo `.db` ativo no dispositivo.
class DatabaseFileStats {
  const DatabaseFileStats({
    required this.path,
    required this.sizeBytes,
    required this.lastModified,
    required this.incomesCount,
    required this.expensesCount,
    required this.cardsCount,
    required this.investmentsCount,
  });

  final String path;
  final int sizeBytes;
  final DateTime? lastModified;
  final int incomesCount;
  final int expensesCount;
  final int cardsCount;
  final int investmentsCount;

  int get totalRecords =>
      incomesCount + expensesCount + cardsCount + investmentsCount;

  String get formattedSize {
    if (sizeBytes < 1024) {
      return '$sizeBytes B';
    }
    final kb = sizeBytes / 1024.0;
    if (kb < 1024) {
      return '${kb.toStringAsFixed(1)} KB';
    }
    final mb = kb / 1024.0;
    return '${mb.toStringAsFixed(2)} MB';
  }
}
