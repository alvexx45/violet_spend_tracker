import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:violet_spend_tracker/core/database/app_database.dart';
import 'package:violet_spend_tracker/core/database/daos/scheduled_dao.dart';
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
          type: 'Tesouro Direto',
          valueCents: 150000, // R$ 1.500,00
          institution: 'XP Investimentos',
          sourceInstitution: 'Nubank',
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

        // Testa snapshot compactado .db.gz (menor que .db) e restauração transparente
        final gzFile = await backupService.createCompressedSnapshot(
          fileDb,
          destinationDirectory: tempDir,
          customFileName: 'snapshot_export.db.gz',
        );
        expect(gzFile.existsSync(), isTrue);
        expect(await gzFile.length(), lessThan(await snapshotFile.length()));
        await backupService.validateBackupFile(gzFile);

        await fileDb.transactionsDao.addExpense(
          userCode: localUser,
          type: 'Outro gasto',
          valueCents: 50000,
          date: DateTime(2026, 8, 3),
          paymentMethod: PaymentMethod.cash,
        );
        await backupService.restoreFromFile(
          sourceFile: gzFile,
          closeActiveDatabase: fileDb.close,
          targetDatabaseFile: activeDbFile,
        );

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

      await db.investmentsDao.seedDefaultCategoriesIfEmpty(userCode);
      final invCode = await db.investmentsDao.addInvestment(
        userCode: userCode,
        type: 'Tesouro Direto',
        valueCents: 100000,
        institution: 'XP Investimentos',
        sourceInstitution: 'Itaú',
        date: DateTime(2026, 6, 1),
      );

      await db.investmentsDao.updateInvestment(
        code: invCode,
        userCode: userCode,
        type: 'FIIs',
        valueCents: 250000,
        institution: 'BTG Pactual',
        sourceInstitution: 'Nubank',
        date: DateTime(2026, 6, 2),
      );

      final updated = await db.investmentsDao.getInvestmentByCode(invCode);
      expect(updated, isNotNull);
      expect(updated!.type, equals('FIIs'));
      expect(updated.valueCents, equals(250000));
      expect(updated.sourceInstitution, equals('Nubank'));
      expect(updated.colorHex, equals(0xFF283593));

      await db.investmentsDao.deleteInvestment(invCode);
      expect(await db.investmentsDao.getInvestmentByCode(invCode), isNull);
    });
  });

  group('Separação por instituição, cores únicas e metas de investimento', () {
    test('calcula saldo por instituição descontando aporte da fonte de origem',
        () async {
      await db.institutionsDao.addInstitution(userCode: userCode, name: 'Nubank');
      await db.institutionsDao.addInstitution(userCode: userCode, name: 'Itaú');
      await db.institutionsDao
          .addInstitution(userCode: userCode, name: 'XP Investimentos');

      final insts = await db.institutionsDao.getInstitutions(userCode);
      expect(insts.map((e) => e.colorHex).toSet().length, equals(insts.length));

      await db.transactionsDao.addIncome(
        userCode: userCode,
        valueCents: 500000,
        institution: 'Itaú',
        date: DateTime(2026, 6, 1),
        source: 'Salário',
        type: 'Salário',
      );
      await db.transactionsDao.addIncome(
        userCode: userCode,
        valueCents: 100000,
        institution: 'Nubank',
        date: DateTime(2026, 6, 2),
        source: 'Freelance',
        type: 'Extra',
      );
      await db.transactionsDao.addExpense(
        userCode: userCode,
        type: 'Mercado',
        valueCents: 30000,
        date: DateTime(2026, 6, 3),
        paymentMethod: PaymentMethod.pix,
        institution: 'Nubank',
      );
      // Dinheiro sai do Itaú para investir na XP
      await db.investmentsDao.addInvestment(
        userCode: userCode,
        type: 'Tesouro Direto',
        valueCents: 200000,
        institution: 'XP Investimentos',
        sourceInstitution: 'Itaú',
        date: DateTime(2026, 6, 4),
      );

      final balances =
          await db.transactionsDao.watchInstitutionBalances(userCode).first;
      final byName = {for (final b in balances) b.name: b.balanceCents};

      expect(byName['Itaú'], equals(300000));
      expect(byName['Nubank'], equals(70000));
      expect(byName['XP Investimentos'], equals(0));
    });

    test('cria, atualiza e exclui metas de investimento', () async {
      final goalCode = await db.investmentsDao.createGoal(
        userCode: userCode,
        name: 'Reserva',
        targetCents: 1000000,
        iconKey: 'emergency',
      );
      final goals = await db.investmentsDao.watchGoals(userCode).first;
      expect(goals.length, equals(1));
      expect(goals.first.iconKey, equals('emergency'));

      await db.investmentsDao.updateGoal(
        code: goalCode,
        name: 'Reserva 12 meses',
        targetCents: 2000000,
        iconKey: 'house',
      );
      final updatedGoals = await db.investmentsDao.watchGoals(userCode).first;
      expect(updatedGoals.first.name, equals('Reserva 12 meses'));
      expect(updatedGoals.first.targetCents, equals(2000000));

      await db.investmentsDao.deleteGoal(goalCode);
      expect(await db.investmentsDao.watchGoals(userCode).first, isEmpty);
    });

    test('pagamento de fatura desconta da instituição do cartão e aponta próxima fatura aberta',
        () async {
      await db.institutionsDao.addInstitution(userCode: userCode, name: 'Itaú');
      await db.transactionsDao.addIncome(
        userCode: userCode,
        valueCents: 400000,
        institution: 'Itaú',
        date: DateTime(2026, 3, 1),
        source: 'Salário',
        type: 'Salário',
      );

      final card1 = await db.cardsDao.createCreditCard(
        userCode: userCode,
        name: 'Itaú Black',
        institution: 'Itaú',
        limitCents: 500000,
        closingDay: 10,
        dueDay: 17,
      );
      final card2 = await db.cardsDao.createCreditCard(
        userCode: userCode,
        name: 'Nubank Violeta',
        institution: 'Nubank',
        limitCents: 300000,
        closingDay: 5,
        dueDay: 12,
      );

      final cards = await db.cardsDao.watchCards(userCode).first;
      expect(cards.map((c) => c.colorHex).toSet().length, equals(cards.length));
      expect(card1, isNot(equals(card2)));

      // Fatura 03/2026 (R$ 1.000) e 04/2026 (R$ 500)
      await db.transactionsDao.addExpense(
        userCode: userCode,
        type: 'Compra Março',
        valueCents: 100000,
        date: DateTime(2026, 3, 5),
        paymentMethod: PaymentMethod.creditCard,
        creditCardCode: card1,
      );
      await db.transactionsDao.addExpense(
        userCode: userCode,
        type: 'Compra Abril',
        valueCents: 50000,
        date: DateTime(2026, 3, 12),
        paymentMethod: PaymentMethod.creditCard,
        creditCardCode: card1,
      );

      var nextPeriod = await db.cardsDao.getNextUnpaidInvoicePeriod(card1);
      expect(nextPeriod.month, equals(3));
      expect(nextPeriod.year, equals(2026));

      final marchInv = await db.cardsDao.getInvoiceByPeriod(
        creditCardCode: card1,
        referenceMonth: 3,
        referenceYear: 2026,
      );
      await db.cardsDao.payInvoice(marchInv!.code);

      // Saldo do Itaú deve cair de 400000 para 300000
      final balances =
          await db.transactionsDao.watchInstitutionBalances(userCode).first;
      final itauBalance =
          balances.firstWhere((b) => b.name == 'Itaú').balanceCents;
      expect(itauBalance, equals(300000));

      // Próxima fatura não paga agora deve ser 04/2026
      nextPeriod = await db.cardsDao.getNextUnpaidInvoicePeriod(card1);
      expect(nextPeriod.month, equals(4));
      expect(nextPeriod.year, equals(2026));
    });
  });

  group('Parcelamento no cartão e pagamentos/receitas programados', () {
    test('divide compra em parcelas exatas em centavos sem limite máximo e rejeita < 1',
        () async {
      final cardCode = await db.cardsDao.createCreditCard(
        userCode: userCode,
        name: 'Cartão Parcelado',
        institution: 'Nubank',
        limitCents: 1000000,
        closingDay: 10,
        dueDay: 17,
      );

      // R$ 100,00 em 3x -> 3334 + 3333 + 3333 = 10000 (05/2027, 06/2027, 07/2027)
      await db.transactionsDao.addExpense(
        userCode: userCode,
        type: 'Notebook',
        valueCents: 10000,
        date: DateTime(2027, 5, 5),
        paymentMethod: PaymentMethod.creditCard,
        creditCardCode: cardCode,
        installments: 3,
      );

      final invoices3x = await db.cardsDao.getInvoicesForCard(cardCode);
      expect(invoices3x.length, equals(3));

      final totals = <int>[];
      for (final inv in invoices3x) {
        totals.add(await db.cardsDao.getInvoiceTotalCents(inv.code));
      }
      expect(totals, equals([3334, 3333, 3333]));
      expect(totals.reduce((a, b) => a + b), equals(10000));

      // Sem limite máximo: 18x deve funcionar normalmente
      await db.transactionsDao.addExpense(
        userCode: userCode,
        type: 'Móvel',
        valueCents: 180000,
        date: DateTime(2027, 5, 5),
        paymentMethod: PaymentMethod.creditCard,
        creditCardCode: cardCode,
        installments: 18,
      );
      final invoices18x = await db.cardsDao.getInvoicesForCard(cardCode);
      expect(invoices18x.length, equals(18));

      // Mínimo 1x
      expect(
        () => db.transactionsDao.addExpense(
          userCode: userCode,
          type: 'Inválido',
          valueCents: 5000,
          date: DateTime(2027, 5, 5),
          paymentMethod: PaymentMethod.creditCard,
          creditCardCode: cardCode,
          installments: 0,
        ),
        throwsArgumentError,
      );
    });

    test('pagamentos e receitas programados só alteram saldo após efetivação',
        () async {
      final schedIncome = await db.scheduledDao.createScheduledIncome(
        userCode: userCode,
        title: 'Projeto Web',
        valueCents: 250000,
        scheduledDate: DateTime(2027, 2, 15),
        institution: 'Itaú',
        source: 'Projeto Web',
        incomeType: 'Extra',
      );
      final schedExpense = await db.scheduledDao.createScheduledExpense(
        userCode: userCode,
        title: 'Seguro Auto',
        valueCents: 80000,
        scheduledDate: DateTime(2027, 2, 20),
        paymentMethod: PaymentMethod.pix,
        institution: 'Itaú',
      );

      // Antes de efetivar, saldo continua 0
      expect(
        await db.transactionsDao.getAvailableBalanceCents(userCode),
        equals(0),
      );
      expect(
        (await db.scheduledDao.watchPending(userCode).first).length,
        equals(2),
      );

      await db.scheduledDao.executeScheduled(scheduledCode: schedIncome);
      expect(
        await db.transactionsDao.getAvailableBalanceCents(userCode),
        equals(250000),
      );

      await db.scheduledDao.executeScheduled(scheduledCode: schedExpense);
      expect(
        await db.transactionsDao.getAvailableBalanceCents(userCode),
        equals(170000),
      );
      expect(await db.scheduledDao.watchPending(userCode).first, isEmpty);
    });

    test('coleções aparecem como categoria global e suas categorias como subcategorias',
        () async {
      final collectionCode = await db.categoriesDao.createCollection(
        userCode: userCode,
        name: 'Viagem Europa',
        institution: 'Nubank',
        initialCategories: ['Passagem', 'Hotel'],
      );

      final allCats = await db.categoriesDao
          .watchCategoriesWithSubcategories(userCode)
          .first;
      final collectionGroup =
          allCats.firstWhere((g) => g.category.code == collectionCode);
      expect(collectionGroup.category.isCollection, isTrue);
      expect(collectionGroup.category.institution, equals('Nubank'));
      expect(
        collectionGroup.subcategories.map((s) => s.name).toList(),
        containsAll(['Passagem', 'Hotel']),
      );

      final hotelSub = collectionGroup.subcategories
          .firstWhere((s) => s.name == 'Hotel');
      await db.transactionsDao.addExpense(
        userCode: userCode,
        type: 'Viagem Europa • Hotel',
        valueCents: 120000,
        date: DateTime(2027, 4, 10),
        paymentMethod: PaymentMethod.pix,
        categoryCode: collectionCode,
        subcategoryCode: hotelSub.code,
        institution: 'Nubank',
      );

      final breakdown = await db.transactionsDao
          .watchCollectionBreakdown(collectionCode)
          .first;
      expect(breakdown.length, equals(1));
      expect(breakdown.first.name, equals('Hotel'));
      expect(breakdown.first.totalCents, equals(120000));
    });

    test('coleção suporta atividade global e mensal e bloqueia edição/exclusão quando arquivada',
        () async {
      final collectionCode = await db.categoriesDao.createCollection(
        userCode: userCode,
        name: 'Reforma Casa',
        initialCategories: ['Material', 'Mão de obra'],
      );

      final activeBefore = await db.categoriesDao
          .watchCategoriesWithSubcategories(
            userCode,
            onlyCollections: true,
            onlyArchived: false,
          )
          .first;
      final group =
          activeBefore.firstWhere((g) => g.category.code == collectionCode);
      final materialSub =
          group.subcategories.firstWhere((s) => s.name == 'Material');
      final laborSub =
          group.subcategories.firstWhere((s) => s.name == 'Mão de obra');

      final expMarch = await db.transactionsDao.addExpense(
        userCode: userCode,
        type: 'Reforma Casa • Material',
        valueCents: 150000,
        date: DateTime(2027, 3, 12),
        paymentMethod: PaymentMethod.pix,
        categoryCode: collectionCode,
        subcategoryCode: materialSub.code,
        institution: 'Itaú',
      );
      await db.transactionsDao.addExpense(
        userCode: userCode,
        type: 'Reforma Casa • Mão de obra',
        valueCents: 200000,
        date: DateTime(2027, 4, 8),
        paymentMethod: PaymentMethod.pix,
        categoryCode: collectionCode,
        subcategoryCode: laborSub.code,
        institution: 'Itaú',
      );

      // Global retorna ambas as despesas
      final globalItems = await db.transactionsDao
          .watchExpensesForCollection(collectionCode)
          .first;
      expect(globalItems.length, equals(2));

      // Mensal (março/2027) retorna apenas a despesa de março
      final marchItems = await db.transactionsDao
          .watchExpensesForCollection(collectionCode, month: 3, year: 2027)
          .first;
      expect(marchItems.length, equals(1));
      expect(marchItems.first.valueCents, equals(150000));

      final marchBreakdown = await db.transactionsDao
          .watchCollectionBreakdown(collectionCode, month: 3, year: 2027)
          .first;
      expect(marchBreakdown.length, equals(1));
      expect(marchBreakdown.first.name, equals('Material'));
      expect(marchBreakdown.first.totalCents, equals(150000));

      // Arquivar coleção move para lista de arquivadas e torna despesas somente leitura
      await db.categoriesDao.setCollectionArchived(
        code: collectionCode,
        archived: true,
      );

      final activeAfter = await db.categoriesDao
          .watchCategoriesWithSubcategories(
            userCode,
            onlyCollections: true,
            onlyArchived: false,
          )
          .first;
      expect(activeAfter.any((g) => g.category.code == collectionCode), isFalse);

      final archivedAfter = await db.categoriesDao
          .watchCategoriesWithSubcategories(
            userCode,
            onlyCollections: true,
            onlyArchived: true,
          )
          .first;
      expect(
        archivedAfter.any((g) => g.category.code == collectionCode),
        isTrue,
      );

      await expectLater(
        () => db.transactionsDao.updateExpense(
          code: expMarch,
          type: 'Tentativa edição',
          valueCents: 99900,
          date: DateTime(2027, 3, 12),
          paymentMethod: PaymentMethod.pix,
          categoryCode: collectionCode,
          subcategoryCode: materialSub.code,
          institution: 'Itaú',
        ),
        throwsStateError,
      );
      await expectLater(
        () => db.transactionsDao.deleteExpense(expMarch),
        throwsStateError,
      );

      // Desarquivar restaura permissão de edição
      await db.categoriesDao.setCollectionArchived(
        code: collectionCode,
        archived: false,
      );
      await db.transactionsDao.deleteExpense(expMarch);
      final remaining = await db.transactionsDao
          .watchExpensesForCollection(collectionCode)
          .first;
      expect(remaining.length, equals(1));
    });

    test('marca automaticamente como programada quando data/hora está no futuro',
        () async {
      final now = DateTime(2027, 1, 2, 11, 10);
      expect(
        ScheduledDao.shouldAutoSchedule(
          DateTime(2027, 1, 2, 11, 11),
          now: now,
        ),
        isTrue,
      );
      expect(
        ScheduledDao.shouldAutoSchedule(
          DateTime(2027, 1, 2, 11, 10),
          now: now,
        ),
        isFalse,
      );
      expect(
        ScheduledDao.shouldAutoSchedule(
          DateTime(2027, 1, 2, 11, 9),
          now: now,
        ),
        isFalse,
      );

      // Agendamento futuro no mesmo dia (15:00) não aparece como vencido às 11:10
      await db.scheduledDao.createScheduledExpense(
        userCode: userCode,
        title: 'Consulta',
        valueCents: 20000,
        scheduledDate: DateTime(2027, 1, 2, 15, 0),
        paymentMethod: PaymentMethod.pix,
        institution: 'Nubank',
      );
      final dueAt1110 = await db.scheduledDao
          .watchDueTodayOrOverdue(userCode, referenceDate: now)
          .first;
      expect(dueAt1110, isEmpty);

      final dueAt1500 = await db.scheduledDao
          .watchDueTodayOrOverdue(
            userCode,
            referenceDate: DateTime(2027, 1, 2, 15, 0),
          )
          .first;
      expect(dueAt1500.length, equals(1));
    });
  });
}
