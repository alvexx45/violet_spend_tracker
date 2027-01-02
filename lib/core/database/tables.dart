// ignore_for_file: recursive_getters

import 'package:drift/drift.dart';

import 'enums.dart';

@DataClassName('User')
class Users extends Table {
  IntColumn get code => integer().autoIncrement()();

  TextColumn get name => text()();

  /// Hash SHA-256 local para bloqueio opcional do aplicativo. String vazia quando desativado.
  TextColumn get password => text().withDefault(const Constant(''))();

  /// Indica se o usuário concluiu a configuração inicial (nome e instituições).
  BoolColumn get onboardingCompleted =>
      boolean().withDefault(const Constant(false))();
}

@DataClassName('ExpenseCategory')
class ExpenseCategories extends Table {
  IntColumn get code => integer().autoIncrement()();

  IntColumn get userCode =>
      integer().references(Users, #code, onDelete: KeyAction.cascade)();

  TextColumn get name => text()();

  /// Cor ARGB em inteiro (ex.: 0xFFE67E22).
  IntColumn get colorHex => integer()();

  BoolColumn get isDefault => boolean().withDefault(const Constant(false))();

  /// Quando `true`, esta categoria representa uma Coleção de despesas,
  /// e suas subcategorias representam as categorias exclusivas da coleção.
  BoolColumn get isCollection => boolean().withDefault(const Constant(false))();

  /// Quando `true`, a coleção está arquivada e suas despesas ficam somente leitura.
  BoolColumn get isArchived => boolean().withDefault(const Constant(false))();

  /// Instituição financeira à qual esta coleção está vinculada (vazio para categorias padrão).
  TextColumn get institution => text().withDefault(const Constant(''))();

  @override
  List<Set<Column<Object>>> get uniqueKeys => [
        {userCode, name},
      ];
}

@DataClassName('ExpenseSubcategory')
class ExpenseSubcategories extends Table {
  IntColumn get code => integer().autoIncrement()();

  IntColumn get categoryCode => integer()
      .references(ExpenseCategories, #code, onDelete: KeyAction.cascade)();

  TextColumn get name => text()();

  @override
  List<Set<Column<Object>>> get uniqueKeys => [
        {categoryCode, name},
      ];
}

@DataClassName('FinancialInstitution')
class FinancialInstitutions extends Table {
  IntColumn get code => integer().autoIncrement()();

  IntColumn get userCode =>
      integer().references(Users, #code, onDelete: KeyAction.cascade)();

  TextColumn get name => text()();

  /// Cor única ARGB atribuída à instituição financeira.
  IntColumn get colorHex => integer().withDefault(const Constant(0xFF546E7A))();

  @override
  List<Set<Column<Object>>> get uniqueKeys => [
        {userCode, name},
      ];
}

@DataClassName('InvestmentCategory')
class InvestmentCategories extends Table {
  IntColumn get code => integer().autoIncrement()();

  IntColumn get userCode =>
      integer().references(Users, #code, onDelete: KeyAction.cascade)();

  TextColumn get name => text()();

  /// Cor exclusiva ARGB atribuída à categoria de investimento.
  IntColumn get colorHex => integer()();

  BoolColumn get isDefault => boolean().withDefault(const Constant(false))();

  @override
  List<Set<Column<Object>>> get uniqueKeys => [
        {userCode, name},
      ];
}

@DataClassName('InvestmentGoal')
class InvestmentGoals extends Table {
  IntColumn get code => integer().autoIncrement()();

  IntColumn get userCode =>
      integer().references(Users, #code, onDelete: KeyAction.cascade)();

  TextColumn get name => text()();

  /// Meta monetária armazenada estritamente em centavos.
  IntColumn get targetCents => integer()();

  /// Chave do ícone personalizado da meta (ex.: house, car, travel, emergency).
  TextColumn get iconKey => text()();

  DateTimeColumn get deadline => dateTime().nullable()();
}

@DataClassName('Income')
class Incomes extends Table {
  IntColumn get code => integer().autoIncrement()();

  IntColumn get userCode =>
      integer().references(Users, #code, onDelete: KeyAction.cascade)();

  /// Valor monetário armazenado estritamente em centavos.
  IntColumn get valueCents => integer()();

  TextColumn get institution => text()();

  DateTimeColumn get date => dateTime()();

  TextColumn get source => text()();

  TextColumn get type => text()();

  /// Cor única atribuída à receita/tipo de receita (ARGB).
  IntColumn get colorHex => integer().withDefault(const Constant(0xFF2E7D32))();
}

@DataClassName('Investment')
class Investments extends Table {
  IntColumn get code => integer().autoIncrement()();

  IntColumn get userCode =>
      integer().references(Users, #code, onDelete: KeyAction.cascade)();

  TextColumn get type => text()();

  /// Valor do aporte armazenado estritamente em centavos.
  IntColumn get valueCents => integer()();

  TextColumn get institution => text()();

  /// Instituição de origem de onde saiu o dinheiro para o aporte.
  TextColumn get sourceInstitution => text().withDefault(const Constant(''))();

  DateTimeColumn get date => dateTime()();

  /// Cor exclusiva atribuída pela categoria de investimento (ARGB).
  IntColumn get colorHex => integer().withDefault(const Constant(0xFF1565C0))();
}

@DataClassName('CreditCard')
class CreditCards extends Table {
  IntColumn get code => integer().autoIncrement()();

  IntColumn get userCode =>
      integer().references(Users, #code, onDelete: KeyAction.cascade)();

  TextColumn get name => text()();

  TextColumn get institution => text()();

  /// Limite total do cartão em centavos.
  IntColumn get limitCents => integer()();

  /// Dia de fechamento da fatura (1 a 31).
  IntColumn get closingDay =>
      integer().check(closingDay.isBetweenValues(1, 31))();

  /// Dia de vencimento da fatura (1 a 31).
  IntColumn get dueDay => integer().check(dueDay.isBetweenValues(1, 31))();

  /// Cor exclusiva ARGB atribuída ao cartão de crédito.
  IntColumn get colorHex => integer().withDefault(const Constant(0xFFFCECF3))();
}

@DataClassName('Invoice')
class Invoices extends Table {
  IntColumn get code => integer().autoIncrement()();

  IntColumn get creditCardCode =>
      integer().references(CreditCards, #code, onDelete: KeyAction.cascade)();

  IntColumn get referenceMonth =>
      integer().check(referenceMonth.isBetweenValues(1, 12))();

  IntColumn get referenceYear => integer()();

  TextColumn get status => text().map(const InvoiceStatusConverter())();

  DateTimeColumn get paidAt => dateTime().nullable()();

  @override
  List<Set<Column<Object>>> get uniqueKeys => [
        {creditCardCode, referenceMonth, referenceYear},
      ];
}

@DataClassName('Expense')
class Expenses extends Table {
  IntColumn get code => integer().autoIncrement()();

  IntColumn get userCode =>
      integer().references(Users, #code, onDelete: KeyAction.cascade)();

  /// Rótulo textual da despesa (categoria e subcategoria).
  TextColumn get type => text()();

  /// Valor da despesa armazenado estritamente em centavos.
  IntColumn get valueCents => integer()();

  DateTimeColumn get date => dateTime()();

  TextColumn get paymentMethod => text().map(const PaymentMethodConverter())();

  IntColumn get invoiceCode => integer()
      .nullable()
      .references(Invoices, #code, onDelete: KeyAction.setNull)();

  IntColumn get categoryCode => integer()
      .nullable()
      .references(ExpenseCategories, #code, onDelete: KeyAction.setNull)();

  IntColumn get subcategoryCode => integer()
      .nullable()
      .references(ExpenseSubcategories, #code, onDelete: KeyAction.setNull)();

  /// Instituição financeira de origem da despesa.
  TextColumn get institution => text().withDefault(const Constant(''))();
}

@DataClassName('RecurringTransaction')
class RecurringTransactions extends Table {
  IntColumn get code => integer().autoIncrement()();

  IntColumn get userCode =>
      integer().references(Users, #code, onDelete: KeyAction.cascade)();

  TextColumn get kind => text().map(const RecurringKindConverter())();

  TextColumn get title => text()();

  /// Valor previsto em centavos; só altera o saldo após confirmação do usuário.
  IntColumn get valueCents => integer()();

  IntColumn get dayOfMonth =>
      integer().check(dayOfMonth.isBetweenValues(1, 31))();

  DateTimeColumn get nextDueDate => dateTime()();

  BoolColumn get active => boolean().withDefault(const Constant(true))();

  // Campos opcionais para despesa recorrente
  IntColumn get categoryCode => integer()
      .nullable()
      .references(ExpenseCategories, #code, onDelete: KeyAction.setNull)();

  IntColumn get subcategoryCode => integer()
      .nullable()
      .references(ExpenseSubcategories, #code, onDelete: KeyAction.setNull)();

  TextColumn get paymentMethod =>
      text().nullable().map(const PaymentMethodConverter())();

  IntColumn get creditCardCode => integer()
      .nullable()
      .references(CreditCards, #code, onDelete: KeyAction.setNull)();

  // Campos opcionais para receita recorrente
  TextColumn get institution => text().nullable()();

  TextColumn get source => text().nullable()();

  TextColumn get incomeType => text().nullable()();
}

@DataClassName('ScheduledTransaction')
class ScheduledTransactions extends Table {
  IntColumn get code => integer().autoIncrement()();

  IntColumn get userCode =>
      integer().references(Users, #code, onDelete: KeyAction.cascade)();

  /// Reutiliza `RecurringKind` (`expense` ou `income`).
  TextColumn get kind => text().map(const RecurringKindConverter())();

  TextColumn get title => text()();

  /// Valor programado em centavos; só altera saldo após efetivação.
  IntColumn get valueCents => integer()();

  DateTimeColumn get scheduledDate => dateTime()();

  BoolColumn get executed => boolean().withDefault(const Constant(false))();

  DateTimeColumn get executedAt => dateTime().nullable()();

  // Campos opcionais para pagamento programado
  IntColumn get categoryCode => integer()
      .nullable()
      .references(ExpenseCategories, #code, onDelete: KeyAction.setNull)();

  IntColumn get subcategoryCode => integer()
      .nullable()
      .references(ExpenseSubcategories, #code, onDelete: KeyAction.setNull)();

  TextColumn get paymentMethod =>
      text().nullable().map(const PaymentMethodConverter())();

  IntColumn get creditCardCode => integer()
      .nullable()
      .references(CreditCards, #code, onDelete: KeyAction.setNull)();

  IntColumn get installments => integer().withDefault(const Constant(1))();

  // Campos de instituição e receita programada
  TextColumn get institution => text().withDefault(const Constant(''))();

  TextColumn get source => text().nullable()();

  TextColumn get incomeType => text().nullable()();
}
