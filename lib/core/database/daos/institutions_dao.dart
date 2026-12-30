import 'package:drift/drift.dart';

import '../app_database.dart';
import '../tables.dart';

part 'institutions_dao.drift.dart';

@DriftAccessor(tables: [FinancialInstitutions])
class InstitutionsDao extends DatabaseAccessor<AppDatabase>
    with _$InstitutionsDaoMixin {
  InstitutionsDao(super.db);

  static const List<String> popularBrazilianInstitutions = [
    'Nubank',
    'Itaú',
    'Bradesco',
    'Banco do Brasil',
    'Caixa',
    'Santander',
    'Inter',
    'C6 Bank',
    'BTG Pactual',
    'XP Investimentos',
    'Mercado Pago',
    'PicPay',
    'Sicredi',
    'PagBank',
  ];

  Stream<List<FinancialInstitution>> watchInstitutions(int userCode) {
    return (select(financialInstitutions)
          ..where((tbl) => tbl.userCode.equals(userCode))
          ..orderBy([(tbl) => OrderingTerm.asc(tbl.name)]))
        .watch();
  }

  Future<List<FinancialInstitution>> getInstitutions(int userCode) {
    return (select(financialInstitutions)
          ..where((tbl) => tbl.userCode.equals(userCode))
          ..orderBy([(tbl) => OrderingTerm.asc(tbl.name)]))
        .get();
  }

  Future<void> addInstitution({
    required int userCode,
    required String name,
  }) async {
    final trimmed = name.trim();
    if (trimmed.isEmpty) {
      return;
    }
    await into(financialInstitutions).insert(
      FinancialInstitutionsCompanion.insert(
        userCode: userCode,
        name: trimmed,
      ),
      mode: InsertMode.insertOrIgnore,
    );
  }

  Future<void> saveSelectedInstitutions({
    required int userCode,
    required Iterable<String> names,
  }) async {
    await transaction(() async {
      for (final raw in names) {
        final trimmed = raw.trim();
        if (trimmed.isEmpty) continue;
        await into(financialInstitutions).insert(
          FinancialInstitutionsCompanion.insert(
            userCode: userCode,
            name: trimmed,
          ),
          mode: InsertMode.insertOrIgnore,
        );
      }
    });
  }

  Future<int> deleteInstitution(int code) {
    return (delete(financialInstitutions)
          ..where((tbl) => tbl.code.equals(code)))
        .go();
  }
}
