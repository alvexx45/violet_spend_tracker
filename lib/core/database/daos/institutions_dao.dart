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

  /// Paleta exclusiva para instituições financeiras, sem sobreposição com
  /// despesas, receitas ou investimentos.
  static const List<int> institutionPaletteHex = [
    0xFF6A1B9A,
    0xFF004D40,
    0xFF263238,
    0xFF37474F,
    0xFFBF360C,
    0xFF827717,
    0xFF01579B,
    0xFF4A148C,
    0xFF880E4F,
    0xFF3E2723,
    0xFF1A237E,
    0xFF006064,
    0xFFE65100,
    0xFF546E7A,
    0xFF4E342E,
    0xFF0D47A1,
    0xFF212121,
    0xFF616161,
  ];

  Future<Set<int>> getUsedColorHexes(int userCode) async {
    final rows = await (select(financialInstitutions)
          ..where((tbl) => tbl.userCode.equals(userCode)))
        .get();
    return rows.map((e) => e.colorHex).toSet();
  }

  Future<int> _pickUniqueColor(int userCode, int? preferredColorHex) async {
    final used = await getUsedColorHexes(userCode);
    if (preferredColorHex != null && !used.contains(preferredColorHex)) {
      return preferredColorHex;
    }
    final free = institutionPaletteHex
        .where((hex) => !used.contains(hex))
        .firstOrNull;
    if (free != null) {
      return free;
    }
    throw StateError('Todas as cores exclusivas de instituições estão em uso.');
  }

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
    int? colorHex,
  }) async {
    final trimmed = name.trim();
    if (trimmed.isEmpty) {
      return;
    }
    final existing = await (select(financialInstitutions)
          ..where(
            (tbl) => tbl.userCode.equals(userCode) & tbl.name.equals(trimmed),
          ))
        .getSingleOrNull();
    if (existing != null) {
      return;
    }
    final resolvedColor = await _pickUniqueColor(userCode, colorHex);
    await into(financialInstitutions).insert(
      FinancialInstitutionsCompanion.insert(
        userCode: userCode,
        name: trimmed,
        colorHex: Value(resolvedColor),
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
        await addInstitution(userCode: userCode, name: raw);
      }
    });
  }

  Future<void> updateInstitutionColor({
    required int code,
    required int userCode,
    required int colorHex,
  }) async {
    final others = await (select(financialInstitutions)
          ..where(
            (tbl) => tbl.userCode.equals(userCode) & tbl.code.equals(code).not(),
          ))
        .get();
    if (others.any((e) => e.colorHex == colorHex)) {
      throw StateError('Essa cor já está em uso por outra instituição.');
    }
    await (update(financialInstitutions)..where((tbl) => tbl.code.equals(code)))
        .write(FinancialInstitutionsCompanion(colorHex: Value(colorHex)));
  }

  Future<int> deleteInstitution(int code) {
    return (delete(financialInstitutions)
          ..where((tbl) => tbl.code.equals(code)))
        .go();
  }
}
