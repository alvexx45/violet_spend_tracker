import 'package:drift/drift.dart';

import '../app_database.dart';
import '../models/financial_models.dart';
import '../tables.dart';

part 'investments_dao.drift.dart';

@DriftAccessor(tables: [Investments, InvestmentCategories, InvestmentGoals])
class InvestmentsDao extends DatabaseAccessor<AppDatabase>
    with _$InvestmentsDaoMixin {
  InvestmentsDao(super.db);

  /// Paleta exclusiva para categorias de investimento (tons azuis, índigo, ciano e ardósia),
  /// sem sobreposição com despesas, receitas ou instituições.
  static const List<int> investmentPaletteHex = [
    0xFF1565C0, // Azul Royal
    0xFF0277BD, // Azul Oceano
    0xFF283593, // Índigo Profundo
    0xFF00838F, // Ciano Escuro
    0xFF3949AB, // Azul Cobalto
    0xFF0288D1, // Azul Celeste
    0xFF455A64, // Ardósia
    0xFF1E88E5, // Azul Médio
  ];

  static const List<({String name, int colorHex})> _defaultCategories = [
    (name: 'Tesouro Direto', colorHex: 0xFF1565C0),
    (name: 'CDB / Renda Fixa', colorHex: 0xFF0277BD),
    (name: 'FIIs', colorHex: 0xFF283593),
    (name: 'Ações', colorHex: 0xFF00838F),
    (name: 'Reserva', colorHex: 0xFF3949AB),
    (name: 'Cripto', colorHex: 0xFF455A64),
  ];

  static int defaultColorHexForType(String type) {
    final normalized = type.trim();
    for (final cat in _defaultCategories) {
      if (cat.name == normalized) {
        return cat.colorHex;
      }
    }
    return investmentPaletteHex[
        normalized.hashCode.abs() % investmentPaletteHex.length];
  }

  Future<void> seedDefaultCategoriesIfEmpty(int userCode) async {
    final existing = await (select(investmentCategories)
          ..where((tbl) => tbl.userCode.equals(userCode)))
        .get();
    if (existing.isNotEmpty) {
      return;
    }
    await transaction(() async {
      for (final item in _defaultCategories) {
        await into(investmentCategories).insert(
          InvestmentCategoriesCompanion.insert(
            userCode: userCode,
            name: item.name,
            colorHex: item.colorHex,
            isDefault: const Value(true),
          ),
          mode: InsertMode.insertOrIgnore,
        );
      }
    });
  }

  Stream<List<InvestmentCategory>> watchCategories(int userCode) {
    return (select(investmentCategories)
          ..where((tbl) => tbl.userCode.equals(userCode))
          ..orderBy([
            (tbl) => OrderingTerm.desc(tbl.isDefault),
            (tbl) => OrderingTerm.asc(tbl.name),
          ]))
        .watch();
  }

  Future<List<InvestmentCategory>> getCategories(int userCode) {
    return (select(investmentCategories)
          ..where((tbl) => tbl.userCode.equals(userCode)))
        .get();
  }

  Future<Set<int>> getUsedCategoryColors(int userCode) async {
    final cats = await getCategories(userCode);
    return cats.map((c) => c.colorHex).toSet();
  }

  Future<int> createCategory({
    required int userCode,
    required String name,
    required int colorHex,
  }) async {
    final trimmed = name.trim();
    if (trimmed.isEmpty) {
      throw ArgumentError('O nome da categoria é obrigatório.');
    }
    final used = await getUsedCategoryColors(userCode);
    var resolvedColor = colorHex;
    if (used.contains(resolvedColor)) {
      final free = investmentPaletteHex
          .where((hex) => !used.contains(hex))
          .firstOrNull;
      if (free == null) {
        throw StateError('Todas as cores de categorias de investimento estão em uso.');
      }
      resolvedColor = free;
    }
    return into(investmentCategories).insert(
      InvestmentCategoriesCompanion.insert(
        userCode: userCode,
        name: trimmed,
        colorHex: resolvedColor,
        isDefault: const Value(false),
      ),
    );
  }

  Future<int> _resolveCategoryColor(int userCode, String type) async {
    final trimmed = type.trim();
    final existing = await (select(investmentCategories)
          ..where(
            (tbl) => tbl.userCode.equals(userCode) & tbl.name.equals(trimmed),
          ))
        .getSingleOrNull();
    if (existing != null) {
      return existing.colorHex;
    }
    return defaultColorHexForType(trimmed);
  }

  Future<int> addInvestment({
    required int userCode,
    required String type,
    required int valueCents,
    required String institution,
    required String sourceInstitution,
    required DateTime date,
  }) async {
    if (valueCents <= 0) {
      throw ArgumentError.value(
        valueCents,
        'valueCents',
        'O valor investido em centavos deve ser maior que zero.',
      );
    }

    final resolvedColor = await _resolveCategoryColor(userCode, type);
    return into(investments).insert(
      InvestmentsCompanion.insert(
        userCode: userCode,
        type: type.trim(),
        valueCents: valueCents,
        institution: institution.trim(),
        sourceInstitution: Value(sourceInstitution.trim()),
        date: date,
        colorHex: Value(resolvedColor),
      ),
    );
  }

  Future<void> updateInvestment({
    required int code,
    required int userCode,
    required String type,
    required int valueCents,
    required String institution,
    required String sourceInstitution,
    required DateTime date,
  }) async {
    if (valueCents <= 0) {
      throw ArgumentError.value(
        valueCents,
        'valueCents',
        'O valor investido em centavos deve ser maior que zero.',
      );
    }

    final resolvedColor = await _resolveCategoryColor(userCode, type);
    await (update(investments)..where((tbl) => tbl.code.equals(code))).write(
      InvestmentsCompanion(
        type: Value(type.trim()),
        valueCents: Value(valueCents),
        institution: Value(institution.trim()),
        sourceInstitution: Value(sourceInstitution.trim()),
        date: Value(date),
        colorHex: Value(resolvedColor),
      ),
    );
  }

  Future<Investment?> getInvestmentByCode(int code) {
    return (select(investments)..where((tbl) => tbl.code.equals(code)))
        .getSingleOrNull();
  }

  Future<int> deleteInvestment(int code) {
    return (delete(investments)..where((tbl) => tbl.code.equals(code))).go();
  }

  Stream<List<Investment>> watchInvestments(int userCode) {
    return (select(investments)
          ..where((tbl) => tbl.userCode.equals(userCode))
          ..orderBy([
            (tbl) => OrderingTerm.desc(tbl.date),
            (tbl) => OrderingTerm.desc(tbl.code),
          ]))
        .watch();
  }

  Stream<int> watchTotalInvestedCents(int userCode) {
    return customSelect(
      'SELECT COALESCE(SUM(value_cents), 0) AS total_cents FROM investments WHERE user_code = ?',
      variables: [Variable.withInt(userCode)],
      readsFrom: {investments},
    ).watchSingle().map((row) => row.read<int>('total_cents'));
  }

  Stream<List<InvestmentAllocationSlice>> watchAllocationByType(int userCode) {
    return customSelect(
      '''
      SELECT
        i.type,
        COALESCE(c.color_hex, MAX(i.color_hex)) AS color_hex,
        COALESCE(SUM(i.value_cents), 0) AS total_cents
      FROM investments i
      LEFT JOIN investment_categories c
        ON c.user_code = i.user_code AND c.name = i.type
      WHERE i.user_code = ?
      GROUP BY i.type
      ORDER BY total_cents DESC
      ''',
      variables: [Variable.withInt(userCode)],
      readsFrom: {investments, investmentCategories},
    ).watch().map((rows) {
      final grandTotal = rows.fold<int>(
        0,
        (acc, row) => acc + row.read<int>('total_cents'),
      );
      if (grandTotal <= 0) {
        return const <InvestmentAllocationSlice>[];
      }

      return rows.map((row) {
        final sliceCents = row.read<int>('total_cents');
        final type = row.read<String>('type');
        final colorHex =
            row.readNullable<int>('color_hex') ?? defaultColorHexForType(type);
        return InvestmentAllocationSlice(
          type: type,
          colorHex: colorHex,
          totalCents: sliceCents,
          percentage: (sliceCents * 100.0) / grandTotal,
        );
      }).toList();
    });
  }

  // --- Metas de investimento ---

  Stream<List<InvestmentGoal>> watchGoals(int userCode) {
    return (select(investmentGoals)
          ..where((tbl) => tbl.userCode.equals(userCode))
          ..orderBy([(tbl) => OrderingTerm.asc(tbl.code)]))
        .watch();
  }

  Future<int> createGoal({
    required int userCode,
    required String name,
    required int targetCents,
    required String iconKey,
    DateTime? deadline,
  }) {
    if (name.trim().isEmpty) {
      throw ArgumentError('O nome da meta é obrigatório.');
    }
    if (targetCents <= 0) {
      throw ArgumentError.value(
        targetCents,
        'targetCents',
        'A meta em centavos deve ser maior que zero.',
      );
    }
    return into(investmentGoals).insert(
      InvestmentGoalsCompanion.insert(
        userCode: userCode,
        name: name.trim(),
        targetCents: targetCents,
        iconKey: iconKey,
        deadline: Value(deadline),
      ),
    );
  }

  Future<void> updateGoal({
    required int code,
    required String name,
    required int targetCents,
    required String iconKey,
    DateTime? deadline,
  }) async {
    if (targetCents <= 0) {
      throw ArgumentError.value(
        targetCents,
        'targetCents',
        'A meta em centavos deve ser maior que zero.',
      );
    }
    await (update(investmentGoals)..where((tbl) => tbl.code.equals(code)))
        .write(
      InvestmentGoalsCompanion(
        name: Value(name.trim()),
        targetCents: Value(targetCents),
        iconKey: Value(iconKey),
        deadline: Value(deadline),
      ),
    );
  }

  Future<int> deleteGoal(int code) {
    return (delete(investmentGoals)..where((tbl) => tbl.code.equals(code)))
        .go();
  }
}
