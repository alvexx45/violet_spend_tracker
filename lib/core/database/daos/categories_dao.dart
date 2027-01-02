import 'package:drift/drift.dart';

import '../app_database.dart';
import '../models/financial_models.dart';
import '../tables.dart';

part 'categories_dao.drift.dart';

@DriftAccessor(tables: [ExpenseCategories, ExpenseSubcategories])
class CategoriesDao extends DatabaseAccessor<AppDatabase>
    with _$CategoriesDaoMixin {
  CategoriesDao(super.db);

  static const int maxCategoriesPerUser = 15;

  /// 15 cores exclusivas para categorias de despesas (sem sobreposição com
  /// receitas nem investimentos).
  static const List<int> availablePaletteHex = [
    0xFFE67E22, // Laranja
    0xFFC0392B, // Carmesim
    0xFF8E44AD, // Roxo
    0xFFD81B60, // Pink
    0xFFF39C12, // Âmbar
    0xFF6D4C41, // Marrom
    0xFFAD1457, // Vinho
    0xFFEF6C00, // Tangerina
    0xFF7B1FA2, // Ametista
    0xFFE53935, // Vermelho vivo
    0xFFF9A825, // Mostarda
    0xFF5D4037, // Café
    0xFFC2185B, // Framboesa
    0xFFFF7043, // Coral
    0xFF9C27B0, // Violeta
  ];

  /// Cores exclusivas para tipos de receita (não repetem com despesas).
  static const Map<String, int> incomeTypeColorHex = {
    'Salário': 0xFF2E7D32,
    'Recorrente': 0xFF00897B,
    'Extra': 0xFF43A047,
    'Rendimento': 0xFF00695C,
    'Reembolso': 0xFF558B2F,
  };

  static int colorHexForIncomeType(String type) {
    final normalized = type.trim();
    if (incomeTypeColorHex.containsKey(normalized)) {
      return incomeTypeColorHex[normalized]!;
    }
    const fallback = [
      0xFF1B5E20,
      0xFF00796B,
      0xFF33691E,
      0xFF26A69A,
      0xFF689F38,
    ];
    return fallback[normalized.hashCode.abs() % fallback.length];
  }

  static const List<({String name, int colorHex, List<String> subs})>
      _defaultSeed = [
    (
      name: 'Alimentação',
      colorHex: 0xFFE67E22,
      subs: ['Supermercado', 'Fast food', 'Lanchonete', 'Restaurante', 'Padaria'],
    ),
    (
      name: 'Transporte',
      colorHex: 0xFFF39C12,
      subs: ['Ônibus', 'Uber', 'Combustível', 'Estacionamento'],
    ),
    (
      name: 'Saúde',
      colorHex: 0xFFC0392B,
      subs: ['Remédio', 'Plano de saúde', 'Consulta', 'Exames'],
    ),
    (
      name: 'Moradia',
      colorHex: 0xFF8E44AD,
      subs: ['Aluguel', 'Condomínio', 'Energia', 'Internet'],
    ),
    (
      name: 'Lazer',
      colorHex: 0xFFD81B60,
      subs: ['Cinema', 'Streaming', 'Viagem', 'Passeios'],
    ),
    (
      name: 'Educação',
      colorHex: 0xFF6D4C41,
      subs: ['Cursos', 'Livros', 'Mensalidade'],
    ),
    (
      name: 'Compras',
      colorHex: 0xFFAD1457,
      subs: ['Roupas', 'Eletrônicos', 'Casa'],
    ),
  ];

  Future<void> seedDefaultCategoriesIfEmpty(int userCode) async {
    final existingCount = await getCategoryCount(userCode);
    if (existingCount > 0) {
      return;
    }

    await transaction(() async {
      for (final item in _defaultSeed) {
        final categoryCode = await into(expenseCategories).insert(
          ExpenseCategoriesCompanion.insert(
            userCode: userCode,
            name: item.name,
            colorHex: item.colorHex,
            isDefault: const Value(true),
          ),
          mode: InsertMode.insertOrIgnore,
        );
        if (categoryCode > 0) {
          for (final subName in item.subs) {
            await into(expenseSubcategories).insert(
              ExpenseSubcategoriesCompanion.insert(
                categoryCode: categoryCode,
                name: subName,
              ),
              mode: InsertMode.insertOrIgnore,
            );
          }
        }
      }
    });
  }

  Future<int> getCategoryCount(int userCode) async {
    final row = await customSelect(
      'SELECT COUNT(*) AS cnt FROM expense_categories WHERE user_code = ? AND is_collection = 0',
      variables: [Variable.withInt(userCode)],
      readsFrom: {expenseCategories},
    ).getSingle();
    return row.read<int>('cnt');
  }

  Future<Set<int>> getUsedColorHexes(int userCode) async {
    final rows = await (select(expenseCategories)
          ..where((tbl) => tbl.userCode.equals(userCode)))
        .get();
    return rows.map((e) => e.colorHex).toSet();
  }

  Stream<List<CategoryWithSubcategories>> watchCategoriesWithSubcategories(
    int userCode, {
    bool? onlyCollections,
    bool? onlyArchived,
  }) {
    final collectionFilter = onlyCollections == null
        ? ''
        : 'AND c.is_collection = ${onlyCollections ? 1 : 0}';
    final archivedFilter = onlyArchived == null
        ? 'AND c.is_archived = 0'
        : 'AND c.is_archived = ${onlyArchived ? 1 : 0}';
    final query = customSelect(
      '''
      SELECT
        c.code AS c_code,
        c.user_code AS c_user_code,
        c.name AS c_name,
        c.color_hex AS c_color_hex,
        c.is_default AS c_is_default,
        c.is_collection AS c_is_collection,
        c.is_archived AS c_is_archived,
        c.institution AS c_institution,
        s.code AS s_code,
        s.name AS s_name
      FROM expense_categories c
      LEFT JOIN expense_subcategories s ON s.category_code = c.code
      WHERE c.user_code = ? $collectionFilter $archivedFilter
      ORDER BY c.is_collection ASC, c.is_default DESC, c.name COLLATE NOCASE ASC, s.name COLLATE NOCASE ASC
      ''',
      variables: [Variable.withInt(userCode)],
      readsFrom: {expenseCategories, expenseSubcategories},
    );

    return query.watch().map((rows) {
      final grouped = <int, ExpenseCategory>{};
      final subsByCategory = <int, List<ExpenseSubcategory>>{};

      for (final row in rows) {
        final catCode = row.read<int>('c_code');
        grouped.putIfAbsent(
          catCode,
          () => ExpenseCategory(
            code: catCode,
            userCode: row.read<int>('c_user_code'),
            name: row.read<String>('c_name'),
            colorHex: row.read<int>('c_color_hex'),
            isDefault: row.read<bool>('c_is_default'),
            isCollection: row.read<bool>('c_is_collection'),
            isArchived: row.read<bool>('c_is_archived'),
            institution: row.read<String>('c_institution'),
          ),
        );
        subsByCategory.putIfAbsent(catCode, () => []);

        final subCode = row.readNullable<int>('s_code');
        if (subCode != null) {
          subsByCategory[catCode]!.add(
            ExpenseSubcategory(
              code: subCode,
              categoryCode: catCode,
              name: row.read<String>('s_name'),
            ),
          );
        }
      }

      return grouped.entries.map((entry) {
        return CategoryWithSubcategories(
          category: entry.value,
          subcategories: subsByCategory[entry.key] ?? const [],
        );
      }).toList();
    });
  }

  /// Paleta estendida exclusiva para coleções de despesas (não sobrepõe
  /// despesas padrão, receitas, investimentos nem instituições).
  static const List<int> collectionPaletteHex = [
    0xFF00ACC1,
    0xFF7CB342,
    0xFFFB8C00,
    0xFF8E24AA,
    0xFFE91E63,
    0xFF3949AB,
    0xFF00897B,
    0xFFD84315,
    0xFF5E35B1,
    0xFFC0CA33,
  ];

  Future<int> createCollection({
    required int userCode,
    required String name,
    String institution = '',
    List<String> initialCategories = const [],
  }) async {
    final trimmed = name.trim();
    if (trimmed.isEmpty) {
      throw ArgumentError('O nome da coleção é obrigatório.');
    }

    final usedColors = await getUsedColorHexes(userCode);
    final freeColor = collectionPaletteHex
            .where((hex) => !usedColors.contains(hex))
            .firstOrNull ??
        availablePaletteHex
            .where((hex) => !usedColors.contains(hex))
            .firstOrNull ??
        collectionPaletteHex[trimmed.hashCode.abs() % collectionPaletteHex.length];

    return transaction(() async {
      final collectionCode = await into(expenseCategories).insert(
        ExpenseCategoriesCompanion.insert(
          userCode: userCode,
          name: trimmed,
          colorHex: freeColor,
          isDefault: const Value(false),
          isCollection: const Value(true),
          institution: Value(institution.trim()),
        ),
      );
      for (final rawSub in initialCategories) {
        final sub = rawSub.trim();
        if (sub.isEmpty) continue;
        await into(expenseSubcategories).insert(
          ExpenseSubcategoriesCompanion.insert(
            categoryCode: collectionCode,
            name: sub,
          ),
          mode: InsertMode.insertOrIgnore,
        );
      }
      return collectionCode;
    });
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

    final currentCount = await getCategoryCount(userCode);
    if (currentCount >= maxCategoriesPerUser) {
      throw StateError(
        'Limite máximo de $maxCategoriesPerUser categorias atingido.',
      );
    }

    final usedColors = await getUsedColorHexes(userCode);
    var resolvedColor = colorHex;
    if (usedColors.contains(resolvedColor)) {
      final freeColor = availablePaletteHex
          .where((hex) => !usedColors.contains(hex))
          .firstOrNull;
      if (freeColor == null) {
        throw StateError('Todas as cores exclusivas já estão em uso.');
      }
      resolvedColor = freeColor;
    }

    return into(expenseCategories).insert(
      ExpenseCategoriesCompanion.insert(
        userCode: userCode,
        name: trimmed,
        colorHex: resolvedColor,
        isDefault: const Value(false),
      ),
    );
  }

  Future<void> updateCategory({
    required int code,
    required String name,
    required int colorHex,
  }) async {
    await (update(expenseCategories)..where((tbl) => tbl.code.equals(code)))
        .write(
      ExpenseCategoriesCompanion(
        name: Value(name.trim()),
        colorHex: Value(colorHex),
      ),
    );
  }

  Future<void> setCollectionArchived({
    required int code,
    required bool archived,
  }) async {
    await (update(expenseCategories)..where((tbl) => tbl.code.equals(code)))
        .write(ExpenseCategoriesCompanion(isArchived: Value(archived)));
  }

  Future<bool> isCategoryArchived(int? categoryCode) async {
    if (categoryCode == null) return false;
    final cat = await getCategoryByCode(categoryCode);
    return cat?.isArchived ?? false;
  }

  Future<int> deleteCategory(int code) {
    return (delete(expenseCategories)..where((tbl) => tbl.code.equals(code)))
        .go();
  }

  Future<int> createSubcategory({
    required int categoryCode,
    required String name,
  }) {
    final trimmed = name.trim();
    if (trimmed.isEmpty) {
      throw ArgumentError('O nome da subcategoria é obrigatório.');
    }
    return into(expenseSubcategories).insert(
      ExpenseSubcategoriesCompanion.insert(
        categoryCode: categoryCode,
        name: trimmed,
      ),
    );
  }

  Future<int> deleteSubcategory(int code) {
    return (delete(expenseSubcategories)..where((tbl) => tbl.code.equals(code)))
        .go();
  }

  Future<ExpenseCategory?> getCategoryByCode(int code) {
    return (select(expenseCategories)..where((tbl) => tbl.code.equals(code)))
        .getSingleOrNull();
  }

  Future<ExpenseSubcategory?> getSubcategoryByCode(int code) {
    return (select(expenseSubcategories)..where((tbl) => tbl.code.equals(code)))
        .getSingleOrNull();
  }
}
