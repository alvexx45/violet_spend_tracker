import 'package:drift/drift.dart';

import '../app_database.dart';
import '../models/financial_models.dart';
import '../tables.dart';

part 'investments_dao.drift.dart';

@DriftAccessor(tables: [Investments])
class InvestmentsDao extends DatabaseAccessor<AppDatabase>
    with _$InvestmentsDaoMixin {
  InvestmentsDao(super.db);

  /// Paleta exclusiva para investimentos (tons azuis, índigo, ciano e ardósia),
  /// sem sobreposição com despesas nem receitas.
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

  static int defaultColorHexForType(String type) {
    const map = {
      'Tesouro Direto': 0xFF1565C0,
      'CDB / Renda Fixa': 0xFF0277BD,
      'FIIs': 0xFF283593,
      'Ações': 0xFF00838F,
      'Reserva': 0xFF3949AB,
      'Cripto': 0xFF455A64,
    };
    final normalized = type.trim();
    if (map.containsKey(normalized)) {
      return map[normalized]!;
    }
    return investmentPaletteHex[
        normalized.hashCode.abs() % investmentPaletteHex.length];
  }

  Future<int> addInvestment({
    required int userCode,
    required String type,
    required int valueCents,
    required String institution,
    required DateTime date,
    int? colorHex,
  }) {
    if (valueCents <= 0) {
      throw ArgumentError.value(
        valueCents,
        'valueCents',
        'O valor investido em centavos deve ser maior que zero.',
      );
    }

    final resolvedColor = colorHex ?? defaultColorHexForType(type);
    return into(investments).insert(
      InvestmentsCompanion.insert(
        userCode: userCode,
        type: type.trim(),
        valueCents: valueCents,
        institution: institution.trim(),
        date: date,
        colorHex: Value(resolvedColor),
      ),
    );
  }

  Future<void> updateInvestment({
    required int code,
    required String type,
    required int valueCents,
    required String institution,
    required DateTime date,
    required int colorHex,
  }) async {
    if (valueCents <= 0) {
      throw ArgumentError.value(
        valueCents,
        'valueCents',
        'O valor investido em centavos deve ser maior que zero.',
      );
    }

    await (update(investments)..where((tbl) => tbl.code.equals(code))).write(
      InvestmentsCompanion(
        type: Value(type.trim()),
        valueCents: Value(valueCents),
        institution: Value(institution.trim()),
        date: Value(date),
        colorHex: Value(colorHex),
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
        type,
        MAX(color_hex) AS color_hex,
        COALESCE(SUM(value_cents), 0) AS total_cents
      FROM investments
      WHERE user_code = ?
      GROUP BY type
      ORDER BY total_cents DESC
      ''',
      variables: [Variable.withInt(userCode)],
      readsFrom: {investments},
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
}
