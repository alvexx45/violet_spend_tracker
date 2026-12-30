import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../core/database/enums.dart';
import '../../core/database/models/financial_models.dart';
import '../../core/database/providers/database_providers.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/app_typography.dart';
import '../../core/utils/currency_formatter.dart';
import '../../core/utils/date_formatter.dart';
import '../../core/widgets/activity_list_tile.dart';
import '../../core/widgets/balance_hero_card.dart';
import '../../core/widgets/circular_icon_button.dart';
import '../investments/investment_form_sheet.dart';
import '../transactions/transaction_form_sheet.dart';

enum _PeriodPreset {
  all('Todos'),
  today('Hoje'),
  last7Days('7 dias'),
  last30Days('30 dias'),
  thisMonth('Este mês'),
  custom('Personalizado');

  const _PeriodPreset(this.label);
  final String label;
}

class RecentActivityScreen extends ConsumerStatefulWidget {
  const RecentActivityScreen({super.key});

  static Future<void> open(BuildContext context) {
    return Navigator.of(context).push<void>(
      MaterialPageRoute(builder: (_) => const RecentActivityScreen()),
    );
  }

  @override
  ConsumerState<RecentActivityScreen> createState() =>
      _RecentActivityScreenState();
}

class _RecentActivityScreenState extends ConsumerState<RecentActivityScreen> {
  final _searchController = TextEditingController();
  String _searchQuery = '';
  ActivityKind? _kindFilter;
  _PeriodPreset _periodPreset = _PeriodPreset.all;
  DateTimeRange? _customRange;
  int? _categoryCodeFilter;
  int? _subcategoryCodeFilter;
  PaymentMethod? _paymentMethodFilter;
  String? _institutionFilter;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  bool get _hasActiveFilters =>
      _searchQuery.isNotEmpty ||
      _kindFilter != null ||
      _periodPreset != _PeriodPreset.all ||
      _categoryCodeFilter != null ||
      _subcategoryCodeFilter != null ||
      _paymentMethodFilter != null ||
      _institutionFilter != null;

  void _clearFilters() {
    setState(() {
      _searchController.clear();
      _searchQuery = '';
      _kindFilter = null;
      _periodPreset = _PeriodPreset.all;
      _customRange = null;
      _categoryCodeFilter = null;
      _subcategoryCodeFilter = null;
      _paymentMethodFilter = null;
      _institutionFilter = null;
    });
  }

  Future<void> _pickCustomDateRange() async {
    final now = DateTime.now();
    final picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
      initialDateRange: _customRange ??
          DateTimeRange(
            start: now.subtract(const Duration(days: 30)),
            end: now,
          ),
      locale: const Locale('pt', 'BR'),
    );
    if (picked != null && mounted) {
      setState(() {
        _customRange = picked;
        _periodPreset = _PeriodPreset.custom;
      });
    }
  }

  Future<void> _openActivityItem(RecentActivityItem item) async {
    final db = ref.read(appDatabaseProvider);
    if (item.kind == ActivityKind.expense) {
      final expense = await db.transactionsDao.getExpenseByCode(item.entityCode);
      if (expense != null && mounted) {
        await TransactionFormSheet.showExpense(
          context,
          existingExpense: expense,
        );
      }
    } else if (item.kind == ActivityKind.income) {
      final income = await db.transactionsDao.getIncomeByCode(item.entityCode);
      if (income != null && mounted) {
        await TransactionFormSheet.showIncome(
          context,
          existingIncome: income,
        );
      }
    } else {
      final inv = await db.investmentsDao.getInvestmentByCode(item.entityCode);
      if (inv != null && mounted) {
        await InvestmentFormSheet.show(
          context,
          existingInvestment: inv,
        );
      }
    }
  }

  List<RecentActivityItem> _applyFilters(List<RecentActivityItem> items) {
    final now = DateTime.now();
    final startOfToday = DateTime(now.year, now.month, now.day);
    final query = _searchQuery.trim().toLowerCase();

    return items.where((item) {
      if (_kindFilter != null && item.kind != _kindFilter) {
        return false;
      }

      if (_paymentMethodFilter != null &&
          item.paymentMethod != _paymentMethodFilter) {
        return false;
      }

      if (_categoryCodeFilter != null &&
          item.categoryCode != _categoryCodeFilter) {
        return false;
      }

      if (_subcategoryCodeFilter != null &&
          item.subcategoryCode != _subcategoryCodeFilter) {
        return false;
      }

      if (_institutionFilter != null) {
        final itemInst = (item.institution ?? '').trim().toLowerCase();
        if (itemInst != _institutionFilter!.trim().toLowerCase()) {
          return false;
        }
      }

      final itemDay = DateTime(item.date.year, item.date.month, item.date.day);
      switch (_periodPreset) {
        case _PeriodPreset.all:
          break;
        case _PeriodPreset.today:
          if (itemDay != startOfToday) return false;
        case _PeriodPreset.last7Days:
          final cutoff = startOfToday.subtract(const Duration(days: 6));
          if (itemDay.isBefore(cutoff)) return false;
        case _PeriodPreset.last30Days:
          final cutoff = startOfToday.subtract(const Duration(days: 29));
          if (itemDay.isBefore(cutoff)) return false;
        case _PeriodPreset.thisMonth:
          if (item.date.year != now.year || item.date.month != now.month) {
            return false;
          }
        case _PeriodPreset.custom:
          if (_customRange != null) {
            final start = DateTime(
              _customRange!.start.year,
              _customRange!.start.month,
              _customRange!.start.day,
            );
            final end = DateTime(
              _customRange!.end.year,
              _customRange!.end.month,
              _customRange!.end.day,
            );
            if (itemDay.isBefore(start) || itemDay.isAfter(end)) {
              return false;
            }
          }
      }

      if (query.isNotEmpty) {
        final formatted =
            CurrencyFormatter.formatCents(item.valueCents).toLowerCase();
        final haystack =
            '${item.title} ${item.subtitle} $formatted'.toLowerCase();
        if (!haystack.contains(query)) {
          return false;
        }
      }

      return true;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final balanceCents = ref.watch(availableBalanceCentsProvider).value ?? 0;
    final isVisible = ref.watch(balanceVisibilityProvider);
    final allAsync = ref.watch(allActivitiesProvider);
    final categories =
        ref.watch(expenseCategoriesWithSubsProvider).value ?? const [];
    final institutions =
        ref.watch(userInstitutionsProvider).value ?? const [];

    CategoryWithSubcategories? selectedCategoryGroup;
    if (_categoryCodeFilter != null) {
      for (final g in categories) {
        if (g.category.code == _categoryCodeFilter) {
          selectedCategoryGroup = g;
          break;
        }
      }
    }

    final showExpenseFilters =
        _kindFilter == null || _kindFilter == ActivityKind.expense;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.screenMargin,
                16,
                AppSpacing.screenMargin,
                0,
              ),
              sliver: SliverToBoxAdapter(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        CircularIconButton(
                          icon: LucideIcons.arrowLeft,
                          onTap: () => Navigator.of(context).pop(),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            'Atividade recente',
                            style: AppTypography.greeting,
                          ),
                        ),
                        if (_hasActiveFilters)
                          TextButton(
                            onPressed: _clearFilters,
                            child: Text(
                              'Limpar',
                              style: AppTypography.sectionLink,
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 16),

                    // Card de saldo mantido no topo da tela de atividade recente
                    BalanceHeroCard(
                      balanceCents: balanceCents,
                      isVisible: isVisible,
                      onToggleVisibility: () =>
                          ref.read(balanceVisibilityProvider.notifier).toggle(),
                    ),

                    const SizedBox(height: 16),

                    // Campo de pesquisa
                    TextField(
                      controller: _searchController,
                      onChanged: (value) =>
                          setState(() => _searchQuery = value),
                      style: AppTypography.itemTitle,
                      decoration: InputDecoration(
                        hintText: 'Pesquisar movimentação, categoria ou banco',
                        prefixIcon: const Icon(
                          LucideIcons.search,
                          size: 18,
                          color: AppColors.textSecondary,
                        ),
                        suffixIcon: _searchQuery.isNotEmpty
                            ? IconButton(
                                icon: const Icon(
                                  LucideIcons.x,
                                  size: 16,
                                  color: AppColors.textSecondary,
                                ),
                                onPressed: () {
                                  _searchController.clear();
                                  setState(() => _searchQuery = '');
                                },
                              )
                            : null,
                      ),
                    ),

                    const SizedBox(height: 14),

                    // Filtro 1: Tipo (Despesa / Receita / Investimento)
                    Text('Tipo', style: AppTypography.subtitle),
                    const SizedBox(height: 6),
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          _FilterPill(
                            label: 'Todos',
                            selected: _kindFilter == null,
                            onTap: () => setState(() => _kindFilter = null),
                          ),
                          _FilterPill(
                            label: 'Despesas',
                            selected: _kindFilter == ActivityKind.expense,
                            onTap: () => setState(
                              () => _kindFilter = ActivityKind.expense,
                            ),
                          ),
                          _FilterPill(
                            label: 'Receitas',
                            selected: _kindFilter == ActivityKind.income,
                            onTap: () => setState(() {
                              _kindFilter = ActivityKind.income;
                              _categoryCodeFilter = null;
                              _subcategoryCodeFilter = null;
                              _paymentMethodFilter = null;
                            }),
                          ),
                          _FilterPill(
                            label: 'Investimentos',
                            selected: _kindFilter == ActivityKind.investment,
                            onTap: () => setState(() {
                              _kindFilter = ActivityKind.investment;
                              _categoryCodeFilter = null;
                              _subcategoryCodeFilter = null;
                              _paymentMethodFilter = null;
                            }),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 12),

                    // Filtro 2: Período
                    Text('Período', style: AppTypography.subtitle),
                    const SizedBox(height: 6),
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: _PeriodPreset.values.map((preset) {
                          final selected = _periodPreset == preset;
                          final label = preset == _PeriodPreset.custom &&
                                  _customRange != null
                              ? '${DateFormatter.formatShortDate(_customRange!.start)} - ${DateFormatter.formatShortDate(_customRange!.end)}'
                              : preset.label;
                          return _FilterPill(
                            label: label,
                            selected: selected,
                            onTap: () {
                              if (preset == _PeriodPreset.custom) {
                                unawaited(_pickCustomDateRange());
                              } else {
                                setState(() => _periodPreset = preset);
                              }
                            },
                          );
                        }).toList(),
                      ),
                    ),

                    if (institutions.isNotEmpty) ...[
                      const SizedBox(height: 12),

                      // Filtro por instituição financeira (atividade recente permanece global)
                      Text('Instituição', style: AppTypography.subtitle),
                      const SizedBox(height: 6),
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: [
                            _FilterPill(
                              label: 'Todas',
                              selected: _institutionFilter == null,
                              onTap: () =>
                                  setState(() => _institutionFilter = null),
                            ),
                            ...institutions.map((inst) {
                              final selected = _institutionFilter == inst.name;
                              return _FilterPill(
                                label: inst.name,
                                dotColor: Color(inst.colorHex),
                                selected: selected,
                                onTap: () => setState(
                                  () => _institutionFilter =
                                      selected ? null : inst.name,
                                ),
                              );
                            }),
                          ],
                        ),
                      ),
                    ],

                    if (showExpenseFilters) ...[
                      const SizedBox(height: 12),

                      // Filtro 3: Categoria e Subcategoria
                      Text('Categoria', style: AppTypography.subtitle),
                      const SizedBox(height: 6),
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: [
                            _FilterPill(
                              label: 'Todas',
                              selected: _categoryCodeFilter == null,
                              onTap: () => setState(() {
                                _categoryCodeFilter = null;
                                _subcategoryCodeFilter = null;
                              }),
                            ),
                            ...categories.map((group) {
                              final cat = group.category;
                              final selected = _categoryCodeFilter == cat.code;
                              return _FilterPill(
                                label: cat.name,
                                dotColor: Color(cat.colorHex),
                                selected: selected,
                                onTap: () => setState(() {
                                  _categoryCodeFilter =
                                      selected ? null : cat.code;
                                  _subcategoryCodeFilter = null;
                                }),
                              );
                            }),
                          ],
                        ),
                      ),
                      if (selectedCategoryGroup != null &&
                          selectedCategoryGroup.subcategories.isNotEmpty) ...[
                        const SizedBox(height: 10),
                        Text('Subcategoria', style: AppTypography.subtitle),
                        const SizedBox(height: 6),
                        SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Row(
                            children: [
                              _FilterPill(
                                label: 'Todas',
                                selected: _subcategoryCodeFilter == null,
                                onTap: () => setState(
                                  () => _subcategoryCodeFilter = null,
                                ),
                              ),
                              ...selectedCategoryGroup.subcategories.map((sub) {
                                final selected =
                                    _subcategoryCodeFilter == sub.code;
                                return _FilterPill(
                                  label: sub.name,
                                  selected: selected,
                                  onTap: () => setState(
                                    () => _subcategoryCodeFilter =
                                        selected ? null : sub.code,
                                  ),
                                );
                              }),
                            ],
                          ),
                        ),
                      ],

                      const SizedBox(height: 12),

                      // Filtro 4: Método de pagamento
                      Text('Método de pagamento', style: AppTypography.subtitle),
                      const SizedBox(height: 6),
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: [
                            _FilterPill(
                              label: 'Todos',
                              selected: _paymentMethodFilter == null,
                              onTap: () =>
                                  setState(() => _paymentMethodFilter = null),
                            ),
                            ...PaymentMethod.values.map((method) {
                              final selected = _paymentMethodFilter == method;
                              return _FilterPill(
                                label: method.label,
                                selected: selected,
                                onTap: () => setState(
                                  () => _paymentMethodFilter =
                                      selected ? null : method,
                                ),
                              );
                            }),
                          ],
                        ),
                      ),
                    ],
                    const SizedBox(height: 16),
                  ],
                ),
              ),
            ),

            // Lista filtrada
            allAsync.when(
              loading: () => const SliverFillRemaining(
                child: Center(child: CircularProgressIndicator()),
              ),
              error: (err, _) => SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.screenMargin),
                  child: Text(
                    'Erro ao carregar atividades: $err',
                    style: AppTypography.subtitle,
                  ),
                ),
              ),
              data: (allItems) {
                final filtered = _applyFilters(allItems);
                var netCents = 0;
                for (final item in filtered) {
                  netCents += item.signedCents;
                }

                if (filtered.isEmpty) {
                  return SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.screenMargin,
                        vertical: 20,
                      ),
                      child: Container(
                        padding: const EdgeInsets.all(24),
                        decoration: BoxDecoration(
                          color: AppColors.surfaceNeutral,
                          borderRadius:
                              BorderRadius.circular(AppSpacing.cardRadius),
                        ),
                        child: Text(
                          _hasActiveFilters
                              ? 'Nenhuma movimentação encontrada com os filtros selecionados.'
                              : 'Nenhuma movimentação registrada ainda.',
                          textAlign: TextAlign.center,
                          style: AppTypography.subtitle,
                        ),
                      ),
                    ),
                  );
                }

                return SliverPadding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.screenMargin,
                    0,
                    AppSpacing.screenMargin,
                    32,
                  ),
                  sliver: SliverList(
                    delegate: SliverChildBuilderDelegate(
                      (context, index) {
                        if (index == 0) {
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 8),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  '${filtered.length} ${filtered.length == 1 ? 'lançamento' : 'lançamentos'}',
                                  style: AppTypography.subtitle,
                                ),
                                Text(
                                  isVisible
                                      ? CurrencyFormatter.formatCents(
                                          netCents,
                                          signed: true,
                                        )
                                      : 'R\$ ••••',
                                  style: AppTypography.subtitleTabular.copyWith(
                                    fontWeight: FontWeight.w600,
                                    color: netCents >= 0
                                        ? AppColors.incomeBadgeIcon
                                        : AppColors.inkBlack,
                                  ),
                                ),
                              ],
                            ),
                          );
                        }
                        final item = filtered[index - 1];
                        return ActivityListTile(
                          item: item,
                          hideAmount: !isVisible,
                          onTap: () => unawaited(_openActivityItem(item)),
                        );
                      },
                      childCount: filtered.length + 1,
                    ),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _FilterPill extends StatelessWidget {
  const _FilterPill({
    required this.label,
    required this.selected,
    required this.onTap,
    this.dotColor,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final Color? dotColor;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 8),
          decoration: ShapeDecoration(
            color: selected ? AppColors.inkBlack : AppColors.surfaceNeutral,
            shape: const StadiumBorder(),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (dotColor != null) ...[
                Container(
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: dotColor,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 6),
              ],
              Text(
                label,
                style: AppTypography.button(
                  color: selected ? AppColors.textOnDark : AppColors.inkBlack,
                ).copyWith(fontSize: 12.5),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
