import 'dart:async';

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../core/database/app_database.dart';
import '../../core/database/models/financial_models.dart';
import '../../core/database/providers/database_providers.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/app_typography.dart';
import '../../core/utils/currency_formatter.dart';
import '../../core/utils/date_formatter.dart';
import '../../core/widgets/circular_icon_button.dart';
import '../../core/widgets/institution_picker.dart';
import '../../core/widgets/pill_action_button.dart';
import '../../core/widgets/section_header.dart';
import '../categories/categories_sheet.dart';
import '../transactions/transaction_form_sheet.dart';

class CollectionsScreen extends ConsumerStatefulWidget {
  const CollectionsScreen({super.key});

  @override
  ConsumerState<CollectionsScreen> createState() => _CollectionsScreenState();
}

class _CollectionsScreenState extends ConsumerState<CollectionsScreen> {
  final PageController _pageController = PageController();
  int _selectedIndex = 0;
  String? _selectedInstitution;
  bool _showArchived = false;
  bool _isMonthlyScope = false; // false = Global, true = Mensal
  InvoicePeriod _selectedMonth = InvoicePeriod(
    month: DateTime.now().month,
    year: DateTime.now().year,
  );

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  Future<void> _showCreateCollectionDialog({String initialInstitution = ''}) async {
    final nameController = TextEditingController();
    final subsController = TextEditingController();
    var selectedInstitution = initialInstitution;

    final result = await showDialog<
        ({String name, String institution, List<String> categories})>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (dialogContext, setDialogState) {
            return AlertDialog(
              title: Text('Nova coleção', style: AppTypography.sectionTitle),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Nome da coleção', style: AppTypography.subtitle),
                    const SizedBox(height: 6),
                    TextField(
                      controller: nameController,
                      autofocus: true,
                      textCapitalization: TextCapitalization.sentences,
                      style: AppTypography.itemTitle,
                      decoration: const InputDecoration(
                        hintText: 'Ex.: Viagem, Reforma, Carro',
                      ),
                    ),
                    const SizedBox(height: 14),
                    InstitutionPicker(
                      label: 'Instituição financeira',
                      selectedName: selectedInstitution,
                      onSelected: (name) =>
                          setDialogState(() => selectedInstitution = name),
                    ),
                    const SizedBox(height: 14),
                    Text(
                      'Categorias exclusivas (separadas por vírgula)',
                      style: AppTypography.subtitle,
                    ),
                    const SizedBox(height: 6),
                    TextField(
                      controller: subsController,
                      textCapitalization: TextCapitalization.sentences,
                      style: AppTypography.itemTitle,
                      decoration: const InputDecoration(
                        hintText: 'Ex.: Passagem, Hotel, Alimentação',
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      'Nas despesas globais, esta coleção aparece como categoria e seus itens como subcategorias.',
                      style: AppTypography.subtitle.copyWith(fontSize: 12),
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(dialogContext).pop(),
                  child: Text('Cancelar', style: AppTypography.sectionLink),
                ),
                PillActionButton(
                  label: 'Criar coleção',
                  onPressed: () {
                    final name = nameController.text.trim();
                    if (name.isEmpty) return;
                    if (selectedInstitution.trim().isEmpty) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text(
                            'Selecione a instituição financeira da coleção.',
                          ),
                        ),
                      );
                      return;
                    }
                    final subs = subsController.text
                        .split(',')
                        .map((s) => s.trim())
                        .where((s) => s.isNotEmpty)
                        .toList();
                    Navigator.of(dialogContext).pop((
                      name: name,
                      institution: selectedInstitution.trim(),
                      categories: subs,
                    ));
                  },
                ),
              ],
            );
          },
        );
      },
    );

    Future<void>.delayed(const Duration(milliseconds: 400), () {
      nameController.dispose();
      subsController.dispose();
    });

    if (result == null) return;

    try {
      final db = ref.read(appDatabaseProvider);
      final userCode = await ref.read(activeUserCodeProvider.future);
      await db.categoriesDao.createCollection(
        userCode: userCode,
        name: result.name,
        institution: result.institution,
        initialCategories: result.categories,
      );
      if (mounted) {
        setState(() {
          _showArchived = false;
          _selectedInstitution = result.institution;
          _selectedIndex = 0;
        });
      }
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Não foi possível criar a coleção: $error')),
        );
      }
    }
  }

  Future<void> _toggleArchiveCollection(ExpenseCategory collection) async {
    final willArchive = !collection.isArchived;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text(
            willArchive ? 'Arquivar coleção?' : 'Restaurar coleção?',
            style: AppTypography.sectionTitle,
          ),
          content: Text(
            willArchive
                ? 'A coleção "${collection.name}" ficará arquivada e todas as suas despesas passarão para modo somente leitura.'
                : 'A coleção "${collection.name}" voltará para a lista ativa e suas despesas poderão ser editadas novamente.',
            style: AppTypography.subtitle.copyWith(color: AppColors.inkBlack),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: Text('Cancelar', style: AppTypography.sectionLink),
            ),
            PillActionButton(
              label: willArchive ? 'Arquivar' : 'Restaurar',
              icon: willArchive
                  ? LucideIcons.archive
                  : LucideIcons.archiveRestore,
              onPressed: () => Navigator.of(dialogContext).pop(true),
            ),
          ],
        );
      },
    );

    if (confirmed == true) {
      final db = ref.read(appDatabaseProvider);
      await db.categoriesDao.setCollectionArchived(
        code: collection.code,
        archived: willArchive,
      );
      if (mounted) {
        setState(() => _selectedIndex = 0);
      }
    }
  }

  Future<void> _confirmDeleteCollection(ExpenseCategory collection) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text('Excluir coleção?', style: AppTypography.sectionTitle),
          content: Text(
            'A coleção "${collection.name}" e suas categorias exclusivas serão removidas. As despesas já lançadas permanecem no histórico.',
            style: AppTypography.subtitle.copyWith(color: AppColors.inkBlack),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: Text('Cancelar', style: AppTypography.sectionLink),
            ),
            PillActionButton(
              label: 'Excluir',
              backgroundColor: AppColors.dangerText,
              onPressed: () => Navigator.of(dialogContext).pop(true),
            ),
          ],
        );
      },
    );

    if (confirmed == true) {
      final db = ref.read(appDatabaseProvider);
      await db.categoriesDao.deleteCategory(collection.code);
      if (mounted) {
        setState(() => _selectedIndex = 0);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final activeCollectionsAsync = ref.watch(expenseCollectionsProvider);
    final archivedCollectionsAsync =
        ref.watch(archivedExpenseCollectionsProvider);
    final institutions =
        ref.watch(userInstitutionsProvider).value ?? const <FinancialInstitution>[];
    final archivedCount = archivedCollectionsAsync.value?.length ?? 0;

    final collectionsAsync =
        _showArchived ? archivedCollectionsAsync : activeCollectionsAsync;
    final rawList = collectionsAsync.value ?? const <CategoryWithSubcategories>[];

    // Monta lista de instituições disponíveis para separar as coleções
    final institutionNames = <String>[
      for (final inst in institutions) inst.name,
      for (final c in rawList)
        if (c.category.institution.isNotEmpty &&
            !institutions.any((i) => i.name == c.category.institution))
          c.category.institution,
    ];
    final hasUnassigned = rawList.any((c) => c.category.institution.isEmpty);
    const unassignedKey = '';
    final allTabs = <String>[
      ...institutionNames,
      if (hasUnassigned) unassignedKey,
    ];

    String? effectiveInstitution = _selectedInstitution;
    if (allTabs.isNotEmpty &&
        (effectiveInstitution == null || !allTabs.contains(effectiveInstitution))) {
      effectiveInstitution = allTabs.first;
    }

    Color institutionColorFor(String name) {
      for (final inst in institutions) {
        if (inst.name == name) return Color(inst.colorHex);
      }
      return AppColors.inkBlack;
    }

    return SafeArea(
      bottom: false,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.screenMargin,
          16,
          AppSpacing.screenMargin,
          112,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  _showArchived ? 'Coleções arquivadas' : 'Coleções',
                  style: AppTypography.greeting,
                ),
                Row(
                  children: [
                    CircularIconButton(
                      icon: LucideIcons.archive,
                      badgeCount: _showArchived ? 0 : archivedCount,
                      backgroundColor: _showArchived
                          ? AppColors.inkBlack
                          : AppColors.surfaceNeutral,
                      iconColor: _showArchived
                          ? AppColors.accentLime
                          : AppColors.inkBlack,
                      tooltip: _showArchived
                          ? 'Ver coleções ativas'
                          : 'Ver coleções arquivadas',
                      onTap: () {
                        setState(() {
                          _showArchived = !_showArchived;
                          _selectedIndex = 0;
                        });
                      },
                    ),
                    if (!_showArchived) ...[
                      const SizedBox(width: 8),
                      CircularIconButton(
                        icon: LucideIcons.plus,
                        tooltip: 'Nova coleção',
                        onTap: () => unawaited(
                          _showCreateCollectionDialog(
                            initialInstitution: effectiveInstitution ?? '',
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ],
            ),
            if (allTabs.isNotEmpty) ...[
              const SizedBox(height: 14),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: allTabs.map((instName) {
                    final selected = instName == effectiveInstitution;
                    final label =
                        instName.isEmpty ? 'Sem instituição' : instName;
                    final dotColor = instName.isEmpty
                        ? AppColors.textSecondary
                        : institutionColorFor(instName);
                    return Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: GestureDetector(
                        onTap: () {
                          setState(() {
                            _selectedInstitution = instName;
                            _selectedIndex = 0;
                          });
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 9,
                          ),
                          decoration: ShapeDecoration(
                            color: selected
                                ? dotColor
                                : AppColors.surfaceNeutral,
                            shape: const StadiumBorder(),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                width: 8,
                                height: 8,
                                decoration: BoxDecoration(
                                  color: selected
                                      ? (dotColor.computeLuminance() < 0.45
                                          ? Colors.white
                                          : AppColors.inkBlack)
                                      : dotColor,
                                  shape: BoxShape.circle,
                                ),
                              ),
                              const SizedBox(width: 7),
                              Text(
                                label,
                                style: AppTypography.button(
                                  color: selected
                                      ? (dotColor.computeLuminance() < 0.45
                                          ? Colors.white
                                          : AppColors.inkBlack)
                                      : AppColors.inkBlack,
                                ).copyWith(fontSize: 12.5),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),
            ],
            const SizedBox(height: 18),
            collectionsAsync.when(
              loading: () => const Padding(
                padding: EdgeInsets.symmetric(vertical: 40),
                child: Center(child: CircularProgressIndicator()),
              ),
              error: (err, _) => Text(
                'Erro ao carregar coleções: $err',
                style: AppTypography.subtitle,
              ),
              data: (allCollections) {
                final collections = effectiveInstitution == null
                    ? allCollections
                    : allCollections
                        .where(
                          (c) =>
                              c.category.institution == effectiveInstitution,
                        )
                        .toList();
                if (collections.isEmpty) {
                  final instSuffix =
                      (effectiveInstitution != null &&
                              effectiveInstitution.isNotEmpty)
                          ? ' em $effectiveInstitution'
                          : '';
                  return Container(
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceNeutral,
                      borderRadius:
                          BorderRadius.circular(AppSpacing.cardRadius),
                    ),
                    child: Column(
                      children: [
                        Container(
                          width: 52,
                          height: 52,
                          decoration: const BoxDecoration(
                            color: AppColors.accentLime,
                            shape: BoxShape.circle,
                          ),
                          alignment: Alignment.center,
                          child: Icon(
                            _showArchived
                                ? LucideIcons.archive
                                : LucideIcons.folderKanban,
                            size: 24,
                            color: AppColors.inkBlack,
                          ),
                        ),
                        const SizedBox(height: 14),
                        Text(
                          _showArchived
                              ? 'Nenhuma coleção arquivada$instSuffix'
                              : 'Nenhuma coleção$instSuffix',
                          style: AppTypography.sectionTitle,
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 6),
                        Text(
                          _showArchived
                              ? 'Coleções arquivadas aparecem aqui com suas despesas em modo somente leitura.'
                              : 'Agrupe despesas de projetos, viagens ou reformas com categorias exclusivas e gráfico dedicado.',
                          textAlign: TextAlign.center,
                          style: AppTypography.subtitle,
                        ),
                        if (!_showArchived) ...[
                          const SizedBox(height: 18),
                          PillActionButton(
                            label: '+ Nova coleção',
                            onPressed: () => unawaited(
                              _showCreateCollectionDialog(
                                initialInstitution: effectiveInstitution ?? '',
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  );
                }

                final safeIndex = _selectedIndex >= collections.length
                    ? 0
                    : _selectedIndex;
                final activeGroup = collections[safeIndex];
                final activeCollection = activeGroup.category;
                final isArchived = activeCollection.isArchived;

                final filterQuery = (
                  collectionCode: activeCollection.code,
                  month: _isMonthlyScope ? _selectedMonth.month : null,
                  year: _isMonthlyScope ? _selectedMonth.year : null,
                );

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Alternador Global / Mensal da atividade da coleção
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(3),
                          decoration: const ShapeDecoration(
                            color: AppColors.surfaceNeutral,
                            shape: StadiumBorder(),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              _ScopePill(
                                label: 'Global',
                                selected: !_isMonthlyScope,
                                onTap: () =>
                                    setState(() => _isMonthlyScope = false),
                              ),
                              _ScopePill(
                                label: 'Mensal',
                                selected: _isMonthlyScope,
                                onTap: () =>
                                    setState(() => _isMonthlyScope = true),
                              ),
                            ],
                          ),
                        ),
                        if (_isMonthlyScope)
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                visualDensity: VisualDensity.compact,
                                iconSize: 18,
                                onPressed: () => setState(
                                  () => _selectedMonth =
                                      _selectedMonth.previousMonth(),
                                ),
                                icon: const Icon(LucideIcons.chevronLeft),
                              ),
                              Text(
                                DateFormatter.formatShortMonthYear(
                                  _selectedMonth.month,
                                  _selectedMonth.year,
                                ),
                                style: AppTypography.button(
                                  color: AppColors.inkBlack,
                                ),
                              ),
                              IconButton(
                                visualDensity: VisualDensity.compact,
                                iconSize: 18,
                                onPressed: () => setState(
                                  () => _selectedMonth =
                                      _selectedMonth.nextMonth(),
                                ),
                                icon: const Icon(LucideIcons.chevronRight),
                              ),
                            ],
                          ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    SizedBox(
                      height: 188,
                      child: PageView.builder(
                        controller: _pageController,
                        itemCount: collections.length,
                        onPageChanged: (idx) =>
                            setState(() => _selectedIndex = idx),
                        itemBuilder: (context, index) {
                          final group = collections[index];
                          final cardQuery = (
                            collectionCode: group.category.code,
                            month:
                                _isMonthlyScope ? _selectedMonth.month : null,
                            year: _isMonthlyScope ? _selectedMonth.year : null,
                          );
                          return _CollectionHeroCard(
                            group: group,
                            filterQuery: cardQuery,
                            scopeLabel: _isMonthlyScope
                                ? DateFormatter.formatShortMonthYear(
                                    _selectedMonth.month,
                                    _selectedMonth.year,
                                  )
                                : 'Global',
                            onAddExpense: group.category.isArchived
                                ? null
                                : () => unawaited(
                                      TransactionFormSheet.showExpense(
                                        context,
                                        initialCategoryCode:
                                            group.category.code,
                                        initialInstitution:
                                            group.category.institution.isNotEmpty
                                                ? group.category.institution
                                                : null,
                                        lockToCollection: true,
                                      ),
                                    ),
                            onToggleArchive: () => unawaited(
                              _toggleArchiveCollection(group.category),
                            ),
                            onDelete: group.category.isArchived
                                ? null
                                : () => unawaited(
                                      _confirmDeleteCollection(group.category),
                                    ),
                          );
                        },
                      ),
                    ),
                    if (collections.length > 1) ...[
                      const SizedBox(height: 10),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          IconButton(
                            visualDensity: VisualDensity.compact,
                            iconSize: 18,
                            onPressed: safeIndex > 0
                                ? () => _pageController.animateToPage(
                                      safeIndex - 1,
                                      duration:
                                          const Duration(milliseconds: 220),
                                      curve: Curves.easeOutCubic,
                                    )
                                : null,
                            icon: const Icon(LucideIcons.chevronLeft),
                          ),
                          ...List.generate(collections.length, (i) {
                            final active = i == safeIndex;
                            return GestureDetector(
                              onTap: () => _pageController.animateToPage(
                                i,
                                duration: const Duration(milliseconds: 220),
                                curve: Curves.easeOutCubic,
                              ),
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 180),
                                margin:
                                    const EdgeInsets.symmetric(horizontal: 3),
                                width: active ? 20 : 7,
                                height: 7,
                                decoration: BoxDecoration(
                                  color: active
                                      ? Color(collections[i].category.colorHex)
                                      : const Color(0xFFD8DBE0),
                                  borderRadius: BorderRadius.circular(99),
                                ),
                              ),
                            );
                          }),
                          IconButton(
                            visualDensity: VisualDensity.compact,
                            iconSize: 18,
                            onPressed: safeIndex < collections.length - 1
                                ? () => _pageController.animateToPage(
                                      safeIndex + 1,
                                      duration:
                                          const Duration(milliseconds: 220),
                                      curve: Curves.easeOutCubic,
                                    )
                                : null,
                            icon: const Icon(LucideIcons.chevronRight),
                          ),
                        ],
                      ),
                    ],
                    const SizedBox(height: AppSpacing.sectionGap),
                    SectionHeader(
                      title: 'Categorias da coleção',
                      actionLabel: isArchived ? null : '+ Adicionar',
                      onActionTap: isArchived
                          ? null
                          : () => unawaited(
                                CategoriesManagerSheet
                                    .showCreateSubcategoryDialog(
                                  context,
                                  ref,
                                  categoryCode: activeCollection.code,
                                  categoryName: activeCollection.name,
                                ),
                              ),
                    ),
                    const SizedBox(height: 8),
                    if (activeGroup.subcategories.isEmpty)
                      Text(
                        isArchived
                            ? 'Nenhuma categoria cadastrada nesta coleção.'
                            : 'Adicione categorias exclusivas para detalhar os gastos desta coleção.',
                        style: AppTypography.subtitle,
                      )
                    else
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: activeGroup.subcategories.map((sub) {
                          return Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 7,
                            ),
                            decoration: const ShapeDecoration(
                              color: AppColors.surfaceNeutral,
                              shape: StadiumBorder(),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  sub.name,
                                  style: AppTypography.button(
                                    color: AppColors.inkBlack,
                                  ).copyWith(fontSize: 12.5),
                                ),
                                if (!isArchived) ...[
                                  const SizedBox(width: 6),
                                  GestureDetector(
                                    onTap: () async {
                                      final db = ref.read(appDatabaseProvider);
                                      await db.categoriesDao
                                          .deleteSubcategory(sub.code);
                                    },
                                    child: const Icon(
                                      LucideIcons.x,
                                      size: 13,
                                      color: AppColors.textSecondary,
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          );
                        }).toList(),
                      ),
                    const SizedBox(height: AppSpacing.sectionGap),
                    _CollectionDetailsBody(
                      collection: activeCollection,
                      filterQuery: filterQuery,
                    ),
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _ScopePill extends StatelessWidget {
  const _ScopePill({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
        decoration: ShapeDecoration(
          color: selected ? AppColors.inkBlack : Colors.transparent,
          shape: const StadiumBorder(),
        ),
        child: Text(
          label,
          style: AppTypography.button(
            color: selected ? AppColors.textOnDark : AppColors.inkBlack,
          ).copyWith(fontSize: 12.5),
        ),
      ),
    );
  }
}

class _CollectionHeroCard extends ConsumerWidget {
  const _CollectionHeroCard({
    required this.group,
    required this.filterQuery,
    required this.scopeLabel,
    required this.onAddExpense,
    required this.onToggleArchive,
    required this.onDelete,
  });

  final CategoryWithSubcategories group;
  final CollectionFilterQuery filterQuery;
  final String scopeLabel;
  final VoidCallback? onAddExpense;
  final VoidCallback onToggleArchive;
  final VoidCallback? onDelete;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final expenses =
        ref.watch(collectionExpensesProvider(filterQuery)).value ?? const [];
    final totalCents =
        expenses.fold<int>(0, (acc, item) => acc + item.valueCents);
    final isArchived = group.category.isArchived;
    final bgColor = isArchived
        ? AppColors.surfaceNeutral
        : Color(group.category.colorHex);
    final isDark = !isArchived && bgColor.computeLuminance() < 0.45;
    final fg = isDark ? Colors.white : AppColors.inkBlack;
    final softBg = isDark
        ? Colors.white.withValues(alpha: 0.16)
        : AppColors.inkBlack.withValues(alpha: 0.08);

    return Container(
      padding: const EdgeInsets.all(AppSpacing.cardPadding),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(AppSpacing.cardRadius),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      group.category.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.sectionTitle.copyWith(color: fg),
                    ),
                    Text(
                      '${group.category.institution.isNotEmpty ? '${group.category.institution} • ' : ''}$scopeLabel • ${expenses.length} lançamentos',
                      style: AppTypography.subtitle.copyWith(
                        color: fg.withValues(alpha: 0.8),
                      ),
                    ),
                  ],
                ),
              ),
              Row(
                children: [
                  CircularIconButton(
                    icon: isArchived
                        ? LucideIcons.archiveRestore
                        : LucideIcons.archive,
                    backgroundColor: softBg,
                    iconColor: fg,
                    tooltip:
                        isArchived ? 'Restaurar coleção' : 'Arquivar coleção',
                    onTap: onToggleArchive,
                  ),
                  if (onDelete != null) ...[
                    const SizedBox(width: 6),
                    CircularIconButton(
                      icon: LucideIcons.trash2,
                      backgroundColor: softBg,
                      iconColor: fg,
                      tooltip: 'Excluir coleção',
                      onTap: onDelete!,
                    ),
                  ],
                ],
              ),
            ],
          ),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              CurrencyFormatter.formatCents(totalCents),
              style: AppTypography.heroBalance.copyWith(
                fontSize: 32,
                color: fg,
              ),
            ),
          ),
          if (isArchived)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
              decoration: ShapeDecoration(
                color: softBg,
                shape: const StadiumBorder(),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(LucideIcons.lock, size: 14, color: fg),
                  const SizedBox(width: 6),
                  Text(
                    'Arquivada (somente leitura)',
                    style: AppTypography.button(color: fg)
                        .copyWith(fontSize: 12),
                  ),
                ],
              ),
            )
          else
            GestureDetector(
              onTap: onAddExpense,
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                decoration: ShapeDecoration(
                  color: softBg,
                  shape: const StadiumBorder(),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(LucideIcons.plus, size: 15, color: fg),
                    const SizedBox(width: 6),
                    Text(
                      'Nova despesa na coleção',
                      style: AppTypography.button(color: fg),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _CollectionDetailsBody extends ConsumerWidget {
  const _CollectionDetailsBody({
    required this.collection,
    required this.filterQuery,
  });

  final ExpenseCategory collection;
  final CollectionFilterQuery filterQuery;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final slices =
        ref.watch(collectionBreakdownProvider(filterQuery)).value ??
            const <ExpenseCategorySlice>[];
    final expenses =
        ref.watch(collectionExpensesProvider(filterQuery)).value ??
            const <Expense>[];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SectionHeader(title: 'Gráfico da coleção'),
        const SizedBox(height: 12),
        if (slices.isEmpty)
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: AppColors.surfaceNeutral,
              borderRadius: BorderRadius.circular(AppSpacing.cardRadius),
            ),
            child: Text(
              'Nenhuma despesa registrada neste período para esta coleção.',
              textAlign: TextAlign.center,
              style: AppTypography.subtitle,
            ),
          )
        else
          Container(
            padding: const EdgeInsets.all(AppSpacing.cardPadding),
            decoration: BoxDecoration(
              color: AppColors.surfaceNeutral,
              borderRadius: BorderRadius.circular(AppSpacing.cardRadius),
            ),
            child: Column(
              children: [
                SizedBox(
                  height: 175,
                  child: PieChart(
                    PieChartData(
                      sectionsSpace: 3,
                      centerSpaceRadius: 44,
                      sections: slices.map((slice) {
                        return PieChartSectionData(
                          value: slice.totalCents.toDouble(),
                          color: Color(slice.colorHex),
                          radius: 36,
                          showTitle: slice.percentage >= 8,
                          title: '${slice.percentage.round()}%',
                          titleStyle: AppTypography.button(
                            color: Colors.white,
                          ).copyWith(fontSize: 11),
                        );
                      }).toList(),
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                ...slices.map((slice) {
                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Row(
                      children: [
                        Container(
                          width: 10,
                          height: 10,
                          decoration: BoxDecoration(
                            color: Color(slice.colorHex),
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            slice.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTypography.itemTitle,
                          ),
                        ),
                        Text(
                          '${slice.percentage.toStringAsFixed(0)}%',
                          style: AppTypography.subtitleTabular,
                        ),
                        const SizedBox(width: 10),
                        Text(
                          CurrencyFormatter.formatCents(slice.totalCents),
                          style: AppTypography.itemAmount,
                        ),
                      ],
                    ),
                  );
                }),
              ],
            ),
          ),
        if (expenses.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.sectionGap),
          SectionHeader(title: 'Despesas da coleção (${expenses.length})'),
          const SizedBox(height: 8),
          ...expenses.map((expense) {
            return InkWell(
              onTap: () => TransactionFormSheet.showExpense(
                context,
                existingExpense: expense,
                lockToCollection: true,
                readOnly: collection.isArchived,
              ),
              borderRadius: BorderRadius.circular(18),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 10),
                child: Row(
                  children: [
                    Container(
                      width: AppSpacing.circleSize,
                      height: AppSpacing.circleSize,
                      decoration: BoxDecoration(
                        color:
                            Color(collection.colorHex).withValues(alpha: 0.16),
                        shape: BoxShape.circle,
                      ),
                      alignment: Alignment.center,
                      child: Icon(
                        collection.isArchived
                            ? LucideIcons.lock
                            : LucideIcons.folderKanban,
                        size: 18,
                        color: Color(collection.colorHex),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            expense.type,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTypography.itemTitle,
                          ),
                          Text(
                            '${expense.paymentMethod.label} • ${DateFormatter.formatRelativeDateTime(expense.date)}',
                            style: AppTypography.subtitle,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      CurrencyFormatter.formatCents(expense.valueCents),
                      style: AppTypography.itemAmount,
                    ),
                  ],
                ),
              ),
            );
          }),
        ],
      ],
    );
  }
}
