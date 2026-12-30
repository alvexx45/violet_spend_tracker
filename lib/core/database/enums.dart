import 'package:drift/drift.dart';

/// Métodos de pagamento aceitos para uma despesa (`Expenses.paymentMethod`).
enum PaymentMethod {
  pix('pix', 'Pix'),
  debit('debit', 'Débito'),
  cash('cash', 'Dinheiro'),
  creditCard('credit_card', 'Cartão de crédito'),
  transfer('transfer', 'Transferência');

  const PaymentMethod(this.dbValue, this.label);

  final String dbValue;
  final String label;

  static PaymentMethod fromDb(String raw) {
    for (final method in PaymentMethod.values) {
      if (method.dbValue == raw) {
        return method;
      }
    }
    throw ArgumentError.value(raw, 'raw', 'Método de pagamento inválido.');
  }
}

class PaymentMethodConverter extends TypeConverter<PaymentMethod, String> {
  const PaymentMethodConverter();

  @override
  PaymentMethod fromSql(String fromDb) => PaymentMethod.fromDb(fromDb);

  @override
  String toSql(PaymentMethod value) => value.dbValue;
}

/// Estados possíveis de uma fatura mensal de cartão (`Invoices.status`).
enum InvoiceStatus {
  open('open', 'Aberta'),
  closed('closed', 'Fechada'),
  paid('paid', 'Paga');

  const InvoiceStatus(this.dbValue, this.label);

  final String dbValue;
  final String label;

  static InvoiceStatus fromDb(String raw) {
    for (final status in InvoiceStatus.values) {
      if (status.dbValue == raw) {
        return status;
      }
    }
    throw ArgumentError.value(raw, 'raw', 'Status de fatura inválido.');
  }
}

class InvoiceStatusConverter extends TypeConverter<InvoiceStatus, String> {
  const InvoiceStatusConverter();

  @override
  InvoiceStatus fromSql(String fromDb) => InvoiceStatus.fromDb(fromDb);

  @override
  String toSql(InvoiceStatus value) => value.dbValue;
}

/// Tipo de lançamento recorrente (`RecurringTransactions.kind`).
enum RecurringKind {
  expense('expense', 'Despesa'),
  income('income', 'Receita');

  const RecurringKind(this.dbValue, this.label);

  final String dbValue;
  final String label;

  static RecurringKind fromDb(String raw) {
    for (final kind in RecurringKind.values) {
      if (kind.dbValue == raw) {
        return kind;
      }
    }
    throw ArgumentError.value(raw, 'raw', 'Tipo recorrente inválido.');
  }
}

class RecurringKindConverter extends TypeConverter<RecurringKind, String> {
  const RecurringKindConverter();

  @override
  RecurringKind fromSql(String fromDb) => RecurringKind.fromDb(fromDb);

  @override
  String toSql(RecurringKind value) => value.dbValue;
}
