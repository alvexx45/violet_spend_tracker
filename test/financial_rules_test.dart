import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:violet_spend_tracker/core/database/app_database.dart';
import 'package:violet_spend_tracker/core/database/enums.dart';
import 'package:violet_spend_tracker/core/database/services/database_backup_service.dart';
import 'package:violet_spend_tracker/core/utils/currency_formatter.dart';

void main() {
  late AppDatabase db;
  late int userCode;

  setUp(() async {
    db = AppDatabase.inMemory(seedDefaultUser: false);
    userCode = await db.usersDao.createUser(
      name: 'Marina Costa',
    );
  });

  tearDown(() async {
    await db.close();
  });

  group('Alocação automática de faturas por closingDay', () {
    test(
      'vincula compra antes do closingDay na fatura do mês atual e compra no closingDay ou após na fatura seguinte',
      () async {
        final cardCode = await db.cardsDao.createCreditCard(
          userCode: userCode,
          name: 'Cartão Principal',
          institution: 'Nubank',
          limitCents: 500000, // R$ 5.000,00
          closingDay: 10,
          dueDay: 17,
        );

        // Dia 09/05 (antes do fechamento dia 10) -> fatura 05/2026
        final beforeClosingExpenseCode = await db.transactionsDao.addExpense(
          userCode: userCode,
          type: 'Supermercado',
          valueCents: 45900,
          date: DateTime(2026, 5, 9),
          paymentMethod: PaymentMethod.creditCard,
          creditCardCode: cardCode,
        );

        // Dia 10/05 (igual ao fechamento dia 10) -> fatura 06/2026
        final onClosingExpenseCode = await db.transactionsDao.addExpense(
          userCode: userCode,
          type: 'Farmácia',
          valueCents: 12500,
          date: DateTime(2026, 5, 10),
          paymentMethod: PaymentMethod.creditCard,
          creditCardCode: cardCode,
        );

        // Dia 18/12 (após fechamento em dezembro) -> fatura 01/2027
        final decemberRolloverCode = await db.transactionsDao.addExpense(
          userCode: userCode,
          type: 'Passagem',
          valueCents: 89000,
          date: DateTime(2026, 12, 18),
          paymentMethod: PaymentMethod.creditCard,
          creditCardCode: cardCode,
        );

        final expBefore = await db.transactionsDao
            .getExpenseByCode(beforeClosingExpenseCode);
        final expOnClosing =
            await db.transactionsDao.getExpenseByCode(onClosingExpenseCode);
        final expDecember =
            await db.transactionsDao.getExpenseByCode(decemberRolloverCode);

        final mayInvoice = await db.cardsDao.getInvoiceByPeriod(
          creditCardCode: cardCode,
          referenceMonth: 5,
          referenceYear: 2026,
        );
        final juneInvoice = await db.cardsDao.getInvoiceByPeriod(
          creditCardCode: cardCode,
          referenceMonth: 6,
          referenceYear: 2026,
        );
        final janNextYearInvoice = await db.cardsDao.getInvoiceByPeriod(
          creditCardCode: cardCode,
          referenceMonth: 1,
          referenceYear: 2027,
        );

        expect(mayInvoice, isNotNull);
        expect(juneInvoice, isNotNull);
        expect(janNextYearInvoice, isNotNull);

        expect(expBefore!.invoiceCode, equals(mayInvoice!.code));
        expect(expOnClosing!.invoiceCode, equals(juneInvoice!.code));
        expect(expDecember!.invoiceCode, equals(janNextYearInvoice!.code));

        expect(
          await db.cardsDao.getInvoiceTotalCents(mayInvoice.code),
          equals(45900),
        );
        expect(
          await db.cardsDao.getInvoiceTotalCents(juneInvoice.code),
          equals(12500),
        );
      },
    );
  });

  group('Garantia de fatura única por mês e cartão', () {
    test(
      'reutiliza a mesma fatura ao lançar múltiplas compras no mesmo ciclo e bloqueia duplicidade via constraint UNIQUE',
      () async {
        final cardCode = await db.cardsDao.createCreditCard(
          userCode: userCode,
          name: 'Black',
          institution: 'Itaú',
          limitCents: 1000000,
          closingDay: 15,
          dueDay: 22,
        );

        final firstExpenseCode = await db.transactionsDao.addExpense(
          userCode: userCode,
          type: 'Restaurante',
          valueCents: 18000,
          date: DateTime(2026, 7, 3),
          paymentMethod: PaymentMethod.creditCard,
          creditCardCode: cardCode,
        );

        final secondExpenseCode = await db.transactionsDao.addExpense(
          userCode: userCode,
          type: 'Livros',
          valueCents: 9500,
          date: DateTime(2026, 7, 14),
          paymentMethod: PaymentMethod.creditCard,
          creditCardCode: cardCode,
        );

        final firstExpense =
            await db.transactionsDao.getExpenseByCode(firstExpenseCode);
        final secondExpense =
            await db.transactionsDao.getExpenseByCode(secondExpenseCode);

        expect(firstExpense!.invoiceCode, isNotNull);
        expect(firstExpense.invoiceCode, equals(secondExpense!.invoiceCode));

        final allCardInvoices =
            await db.cardsDao.getInvoicesForCard(cardCode);
        expect(allCardInvoices.length, equals(1));

        final totalCents = await db.cardsDao
            .getInvoiceTotalCents(allCardInvoices.single.code);
        expect(totalCents, equals(27500));

        // Tentativa direta de violar UNIQUE(creditCardCode, referenceMonth, referenceYear)
        await expectLater(
          db.into(db.invoices).insert(
                InvoicesCompanion.insert(
                  creditCardCode: cardCode,
                  referenceMonth: 7,
                  referenceYear: 2026,
                  status: InvoiceStatus.open,
                ),
              ),
          throwsA(isA<SqliteException>()),
        );
      },
    );
  });

  group('Limite disponível, pagamento de fatura e saldo em conta', () {
    test(
      'compromete o limite em faturas abertas/fechadas e libera imediatamente ao marcar fatura como paid',
      () async {
        await db.transactionsDao.addIncome(
          userCode: userCode,
          valueCents: 800000, // R$ 8.000,00
          institution: 'Nubank',
          date: DateTime(2026, 5, 1),
          source: 'Salário',
          type: 'Recorrente',
        );

        // Despesa à vista (Pix): reduz saldo disponível imediatamente
        await db.transactionsDao.addExpense(
          userCode: userCode,
          type: 'Condomínio',
          valueCents: 100000, // R$ 1.000,00
          date: DateTime(2026, 5, 5),
          paymentMethod: PaymentMethod.pix,
        );

        // Aporte em investimento: reduz saldo disponível em conta
        await db.investmentsDao.addInvestment(
          userCode: userCode,
          type: 'Tesouro Selic',
          valueCents: 150000, // R$ 1.500,00
          institution: 'Tesouro Direto',
          date: DateTime(2026, 5, 6),
        );

        final cardCode = await db.cardsDao.createCreditCard(
          userCode: userCode,
          name: 'Cartão Viagem',
          institution: 'XP',
          limitCents: 600000, // R$ 6.000,00
          closingDay: 10,
          dueDay: 18,
        );

        // Fatura 05/2026: R$ 1.200,00
        await db.transactionsDao.addExpense(
          userCode: userCode,
          type: 'Eletrônicos',
          valueCents: 120000,
          date: DateTime(2026, 5, 4),
          paymentMethod: PaymentMethod.creditCard,
          creditCardCode: cardCode,
        );

        // Fatura 06/2026: R$ 800,00
        await db.transactionsDao.addExpense(
          userCode: userCode,
          type: 'Hotel',
          valueCents: 80000,
          date: DateTime(2026, 5, 12),
          paymentMethod: PaymentMethod.creditCard,
          creditCardCode: cardCode,
        );

        final beforePaymentSummary =
            await db.cardsDao.getCardLimitSummary(cardCode);
        expect(beforePaymentSummary, isNotNull);
        expect(beforePaymentSummary!.committedCents, equals(200000));
        expect(beforePaymentSummary.availableCents, equals(400000));

        // Antes de pagar a fatura, compras no cartão NÃO descontam do saldo em conta:
        // 800000 - 100000 (Pix) - 150000 (Investimento) = 550000
        expect(
          await db.transactionsDao.getAvailableBalanceCents(userCode),
          equals(550000),
        );

        final mayInvoice = await db.cardsDao.getInvoiceByPeriod(
          creditCardCode: cardCode,
          referenceMonth: 5,
          referenceYear: 2026,
        );
        expect(mayInvoice, isNotNull);

        await db.cardsDao.closeInvoice(mayInvoice!.code);
        final afterCloseSummary =
            await db.cardsDao.getCardLimitSummary(cardCode);
        expect(afterCloseSummary!.committedCents, equals(200000));

        final paymentTime = DateTime(2026, 5, 17, 14, 30);
        await db.cardsDao.payInvoice(mayInvoice.code, paidAt: paymentTime);

        final paidInvoice = await db.cardsDao.getInvoiceByPeriod(
          creditCardCode: cardCode,
          referenceMonth: 5,
          referenceYear: 2026,
        );
        expect(paidInvoice!.status, equals(InvoiceStatus.paid));
        expect(paidInvoice.paidAt, isNotNull);

        // Limite da fatura de maio (120000) foi liberado; resta apenas junho (80000)
        final afterPaymentSummary =
            await db.cardsDao.getCardLimitSummary(cardCode);
        expect(afterPaymentSummary!.committedCents, equals(80000));
        expect(afterPaymentSummary.availableCents, equals(520000));

        // Saldo em conta agora reflete o pagamento da fatura de maio:
        // 550000 - 120000 = 430000
        expect(
          await db.transactionsDao.getAvailableBalanceCents(userCode),
          equals(430000),
        );
      },
    );
  });

  group('Backup portátil VACUUM INTO e restauração de arquivo único', () {
    test(
      'gera snapshot .db íntegro via VACUUM INTO e restaura substituindo o arquivo ativo',
      () async {
        final tempDir = await Directory.systemTemp.createTemp('violet_backup_');
        addTearDown(() async {
          if (tempDir.existsSync()) {
            await tempDir.delete(recursive: true);
          }
        });

        final activeDbFile = File(p.join(tempDir.path, 'active.db'));
        var fileDb = AppDatabase(
          executor: NativeDatabase(activeDbFile),
          seedDefaultUser: false,
        );

        final localUser = await fileDb.usersDao.createUser(
          name: 'Rafael',
        );
        await fileDb.transactionsDao.addIncome(
          userCode: localUser,
          valueCents: 325099,
          institution: 'Inter',
          date: DateTime(2026, 8, 1),
          source: 'Consultoria',
          type: 'Extra',
        );

        const backupService = DatabaseBackupService();
        final snapshotFile = await backupService.createVacuumSnapshot(
          fileDb,
          destinationDirectory: tempDir,
          customFileName: 'snapshot_export.db',
        );

        expect(snapshotFile.existsSync(), isTrue);
        await backupService.validateBackupFile(snapshotFile);

        // Altera o banco ativo após o backup para comprovar a restauração
        await fileDb.transactionsDao.addExpense(
          userCode: localUser,
          type: 'Imprevisto',
          valueCents: 100000,
          date: DateTime(2026, 8, 2),
          paymentMethod: PaymentMethod.cash,
        );
        expect(
          await fileDb.transactionsDao.getAvailableBalanceCents(localUser),
          equals(225099),
        );

        await backupService.restoreFromFile(
          sourceFile: snapshotFile,
          closeActiveDatabase: fileDb.close,
          targetDatabaseFile: activeDbFile,
        );

        // Reabre a conexão sobre o arquivo restaurado
        fileDb = AppDatabase(
          executor: NativeDatabase(activeDbFile),
          seedDefaultUser: false,
        );
        expect(
          await fileDb.transactionsDao.getAvailableBalanceCents(localUser),
          equals(325099),
        );
        await fileDb.close();
      },
    );
  });

  group('Conversão monetária em centavos', () {
    test('extrai dígitos diretamente para centavos sem ponto flutuante', () {
      expect(CurrencyFormatter.parseDigitsToCents('R\$ 2.540,95'), equals(254095));
      expect(CurrencyFormatter.parseDigitsToCents('0,05'), equals(5));
      expect(CurrencyFormatter.parseDigitsToCents(''), equals(0));
    });
  });

  group('Categorias com subcategorias e limite de 15 categorias', () {
    test('semeia categorias padrão e bloqueia a 16ª categoria', () async {
      await db.categoriesDao.seedDefaultCategoriesIfEmpty(userCode);
      final initialCount = await db.categoriesDao.getCategoryCount(userCode);
      expect(initialCount, greaterThan(0));
      expect(initialCount, lessThan(15));

      for (var i = initialCount; i < 15; i++) {
        await db.categoriesDao.createCategory(
          userCode: userCode,
          name: 'Categoria Extra $i',
          colorHex: 0xFF16A085,
        );
      }

      expect(await db.categoriesDao.getCategoryCount(userCode), equals(15));

      await expectLater(
        db.categoriesDao.createCategory(
          userCode: userCode,
          name: 'Categoria 16',
          colorHex: 0xFF8E44AD,
        ),
        throwsA(isA<StateError>()),
      );
    });
  });

  group('Recorrências e confirmação explícita do usuário', () {
    test(
      'não altera o saldo ao criar recorrência e só lança após confirmação do usuário',
      () async {
        await db.transactionsDao.addIncome(
          userCode: userCode,
          valueCents: 300000,
          institution: 'Nubank',
          date: DateTime(2026, 5, 1),
          source: 'Salário',
          type: 'Recorrente',
        );

        final recCode = await db.recurringDao.createRecurringExpense(
          userCode: userCode,
          title: 'Moradia • Internet',
          valueCents: 12000,
          dayOfMonth: 10,
          nextDueDate: DateTime(2026, 5, 10),
          paymentMethod: PaymentMethod.pix,
        );

        // Saldo permanece intacto antes da confirmação
        expect(
          await db.transactionsDao.getAvailableBalanceCents(userCode),
          equals(300000),
        );

        final pending = await db.recurringDao.getPending(
          userCode,
          referenceDate: DateTime(2026, 5, 10),
        );
        expect(pending.length, equals(1));

        // Confirma com valor ajustado para R$ 135,00
        await db.recurringDao.confirmOccurrence(
          recurringCode: recCode,
          overrideValueCents: 13500,
          confirmedDate: DateTime(2026, 5, 10),
        );

        expect(
          await db.transactionsDao.getAvailableBalanceCents(userCode),
          equals(286500),
        );

        final pendingAfter = await db.recurringDao.getPending(
          userCode,
          referenceDate: DateTime(2026, 5, 10),
        );
        expect(pendingAfter, isEmpty);
      },
    );
  });

  group('Cores únicas e edição/exclusão de investimentos', () {
    test('garante cores exclusivas entre categorias e edita/exclui investimento',
        () async {
      await db.categoriesDao.seedDefaultCategoriesIfEmpty(userCode);
      await db.categoriesDao.createCategory(
        userCode: userCode,
        name: 'Pets',
        colorHex: 0xFFE67E22, // cor já usada em Alimentação: deve receber outra
      );
      final usedColors = await db.categoriesDao.getUsedColorHexes(userCode);
      final totalCats = await db.categoriesDao.getCategoryCount(userCode);
      expect(usedColors.length, equals(totalCats));

      final invCode = await db.investmentsDao.addInvestment(
        userCode: userCode,
        type: 'Tesouro Direto',
        valueCents: 100000,
        institution: 'XP Investimentos',
        date: DateTime(2026, 6, 1),
        colorHex: 0xFF1565C0,
      );

      await db.investmentsDao.updateInvestment(
        code: invCode,
        type: 'FIIs',
        valueCents: 250000,
        institution: 'BTG Pactual',
        date: DateTime(2026, 6, 2),
        colorHex: 0xFF283593,
      );

      final updated = await db.investmentsDao.getInvestmentByCode(invCode);
      expect(updated, isNotNull);
      expect(updated!.type, equals('FIIs'));
      expect(updated.valueCents, equals(250000));
      expect(updated.colorHex, equals(0xFF283593));

      await db.investmentsDao.deleteInvestment(invCode);
      expect(await db.investmentsDao.getInvestmentByCode(invCode), isNull);
    });
  });
}
