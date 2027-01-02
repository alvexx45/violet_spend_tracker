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
import '../../core/widgets/activity_list_tile.dart';
import '../../core/widgets/balance_hero_card.dart';
import '../../core/widgets/circular_icon_button.dart';
import '../../core/widgets/limit_progress_bar.dart';
import '../../core/widgets/pill_action_button.dart';
import '../../core/widgets/section_header.dart';
import '../activity/recent_activity_screen.dart';
import '../backup/backup_screen.dart';
import '../cards/card_form_sheet.dart';
import '../investments/investment_form_sheet.dart';
import '../recurring/recurring_screen.dart';
import '../scheduled/scheduled_screen.dart';
import '../transactions/transaction_form_sheet.dart';
import '../tutorial/tutorial_screen.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  final PageController _balancePageController = PageController();
  int _balancePageIndex = 0;
  int _chartTab = 0; // 0 = Mensal, 1 = Categorias, 2 = Crédito
  int _categoryChartKind = 0; // 0 = Despesas, 1 = Receitas

  @override
  void dispose() {
    _balancePageController.dispose();
    super.dispose();
  }

  Future<void> _openActivityItem(
    BuildContext context,
    RecentActivityItem item,
  ) async {
    final db = ref.read(appDatabaseProvider);
    if (item.kind == ActivityKind.expense) {
      final expense = await db.transactionsDao.getExpenseByCode(item.entityCode);
      if (expense != null && context.mounted) {
        await TransactionFormSheet.showExpense(
          context,
          existingExpense: expense,
        );
      }
    } else if (item.kind == ActivityKind.income) {
      final income = await db.transactionsDao.getIncomeByCode(item.entityCode);
      if (income != null && context.mounted) {
        await TransactionFormSheet.showIncome(
          context,
          existingIncome: income,
        );
      }
    } else {
      final inv = await db.investmentsDao.getInvestmentByCode(item.entityCode);
      if (inv != null && context.mounted) {
        await InvestmentFormSheet.show(
          context,
          existingInvestment: inv,
        );
      }
    }
  }

  void _showNotificationsSheet(
    BuildContext context,
    List<RecurringTransaction> pendingRecurring,
    List<InvoiceMonthlyView> pendingInvoices,
  ) {
    unawaited(
      showModalBottomSheet<void>(
        context: context,
        useSafeArea: true,
        isScrollControlled: true,
        builder: (sheetContext) {
          return Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.screenMargin,
              18,
              AppSpacing.screenMargin,
              28,
            ),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Alertas e confirmações',
                          style: AppTypography.sectionTitle),
                      CircularIconButton(
                        icon: LucideIcons.x,
                        onTap: () => Navigator.of(sheetContext).pop(),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  if (pendingRecurring.isNotEmpty) ...[
                    Text('Recorrências aguardando confirmação',
                        style: AppTypography.subtitle),
                    const SizedBox(height: 8),
                    ...pendingRecurring.map((item) {
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: AppColors.accentLime,
                            borderRadius: BorderRadius.circular(18),
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(item.title,
                                        style: AppTypography.itemTitle),
                                    Text(
                                      '${item.kind.label} • ${CurrencyFormatter.formatCents(item.valueCents)}',
                                      style: AppTypography.subtitle.copyWith(
                                        color: AppColors.inkBlack,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              GestureDetector(
                                onTap: () {
                                  Navigator.of(sheetContext).pop();
                                  unawaited(
                                    RecurringScreen.showConfirmDialog(
                                      context,
                                      ref,
                                      item,
                                    ),
                                  );
                                },
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 8,
                                  ),
                                  decoration: const ShapeDecoration(
                                    color: AppColors.inkBlack,
                                    shape: StadiumBorder(),
                                  ),
                                  child: Text(
                                    'Confirmar',
                                    style: AppTypography.button(
                                      color: AppColors.textOnDark,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    }),
                    const SizedBox(height: 10),
                  ],
                  if (pendingInvoices.isNotEmpty) ...[
                    Text('Faturas em aberto', style: AppTypography.subtitle),
                    const SizedBox(height: 8),
                    ...pendingInvoices.take(4).map((inv) {
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: InkWell(
                          onTap: () {
                            Navigator.of(sheetContext).pop();
                            ref
                                .read(selectedCardCodeProvider.notifier)
                                .selectCard(inv.card.code);
                            ref
                                .read(selectedInvoicePeriodProvider.notifier)
                                .setPeriod(inv.period);
                            ref
                                .read(activeNavigationTabProvider.notifier)
                                .setTab(1);
                          },
                          borderRadius: BorderRadius.circular(18),
                          child: Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: AppColors.pastelPink,
                              borderRadius: BorderRadius.circular(18),
                            ),
                            child: Row(
                              children: [
                                const Icon(
                                  LucideIcons.creditCard,
                                  size: 19,
                                  color: AppColors.progressFill,
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        '${inv.card.name} • ${DateFormatter.formatShortMonthYear(inv.period.month, inv.period.year)}',
                                        style: AppTypography.itemTitle,
                                      ),
                                      Text(
                                        'Vence em ${DateFormatter.formatShortDate(inv.dueDate)}',
                                        style: AppTypography.subtitle,
                                      ),
                                    ],
                                  ),
                                ),
                                Text(
                                  CurrencyFormatter.formatCents(inv.totalCents),
                                  style: AppTypography.itemAmount,
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    }),
                  ],
                  if (pendingRecurring.isEmpty && pendingInvoices.isEmpty)
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: AppColors.surfaceNeutral,
                        borderRadius: BorderRadius.circular(18),
                      ),
                      child: Text(
                        'Nenhum alerta ou confirmação pendente no momento.',
                        style: AppTypography.subtitle,
                      ),
                    ),
                  const SizedBox(height: 12),
                  PillActionButton(
                    label: 'Gerenciar recorrências',
                    icon: LucideIcons.repeat,
                    onPressed: () {
                      Navigator.of(sheetContext).pop();
                      unawaited(RecurringScreen.open(context));
                    },
                  ),
                  const SizedBox(height: 8),
                  PillActionButton(
                    label: 'Pagamentos e receitas programados',
                    icon: LucideIcons.calendarClock,
                    backgroundColor: AppColors.surfaceNeutral,
                    foregroundColor: AppColors.inkBlack,
                    onPressed: () {
                      Navigator.of(sheetContext).pop();
                      unawaited(ScheduledScreen.open(context));
                    },
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final userAsync = ref.watch(activeUserProvider);
    final balanceAsync = ref.watch(availableBalanceCentsProvider);
    final institutionBalances =
        ref.watch(institutionBalancesProvider).value ?? const [];
    final isBalanceVisible = ref.watch(balanceVisibilityProvider);
    final cardsAsync = ref.watch(cardLimitSummariesProvider);
    final selectedCardCode = ref.watch(selectedCardCodeProvider);
    final totalInvestedAsync = ref.watch(totalInvestedCentsProvider);
    final recentAsync = ref.watch(recentActivitiesProvider);
    final cashFlowAsync = ref.watch(monthlyCashFlowProvider);
    final categorySlicesAsync = ref.watch(currentMonthExpenseBreakdownProvider);
    final incomeSlicesAsync = ref.watch(currentMonthIncomeBreakdownProvider);
    final pendingInvoices =
        ref.watch(pendingInvoicesProvider).value ?? const [];
    final pendingRecurring =
        ref.watch(pendingRecurringTransactionsProvider).value ?? const [];

    final userName = userAsync.value?.name ?? 'Usuário';
    final firstName = userName.trim().split(' ').first;
    final userInitial =
        firstName.isNotEmpty ? firstName[0].toUpperCase() : 'U';

    final balanceCents = balanceAsync.value ?? 0;
    final totalInvestedCents = totalInvestedAsync.value ?? 0;
    final cardSummaries = cardsAsync.value ?? const [];

    CreditCardLimitSummary? activeCardSummary;
    if (cardSummaries.isNotEmpty) {
      activeCardSummary = cardSummaries.firstWhere(
        (c) => c.card.code == selectedCardCode,
        orElse: () => cardSummaries.first,
      );
    }

    final totalAlerts = pendingRecurring.length + pendingInvoices.length;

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
            // 1. Topo da tela inicial (avatar abre Dados)
            Row(
              children: [
                GestureDetector(
                  onTap: () => unawaited(BackupScreen.open(context)),
                  child: Container(
                    width: AppSpacing.circleSize,
                    height: AppSpacing.circleSize,
                    decoration: const BoxDecoration(
                      color: AppColors.inkBlack,
                      shape: BoxShape.circle,
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      userInitial,
                      style: AppTypography.itemTitle.copyWith(
                        color: AppColors.accentLime,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Olá, $firstName!',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.greeting,
                  ),
                ),
                CircularIconButton(
                  icon: LucideIcons.bookOpen,
                  tooltip: 'Guia de uso',
                  onTap: () => unawaited(TutorialScreen.open(context)),
                ),
                const SizedBox(width: 8),
                CircularIconButton(
                  icon: LucideIcons.bell,
                  badgeCount: totalAlerts,
                  tooltip: 'Alertas e confirmações',
                  onTap: () => _showNotificationsSheet(
                    context,
                    pendingRecurring,
                    pendingInvoices,
                  ),
                ),
              ],
            ),

            const SizedBox(height: AppSpacing.sectionGap),

            // 2. Slider do card de saldo disponível (cada instituição)
            _BalanceHeroSlider(
              controller: _balancePageController,
              currentIndex: _balancePageIndex,
              onPageChanged: (index) =>
                  setState(() => _balancePageIndex = index),
              totalBalanceCents: balanceCents,
              institutions: institutionBalances,
              isVisible: isBalanceVisible,
              onCardTap: () => unawaited(RecentActivityScreen.open(context)),
              onToggleVisibility: () =>
                  ref.read(balanceVisibilityProvider.notifier).toggle(),
              onChipTap: () => unawaited(RecurringScreen.open(context)),
              onScheduledChipTap: () =>
                  unawaited(ScheduledScreen.open(context)),
            ),

            const SizedBox(height: 16),

            // 3. Linha de ações rápidas
            Row(
              children: [
                Expanded(
                  child: PillActionButton(
                    label: '+ Despesa',
                    onPressed: () => TransactionFormSheet.showExpense(context),
                  ),
                ),
                const SizedBox(width: AppSpacing.sideButtonGap),
                Expanded(
                  child: PillActionButton(
                    label: 'Receita',
                    icon: LucideIcons.arrowDownLeft,
                    onPressed: () => TransactionFormSheet.showIncome(context),
                  ),
                ),
              ],
            ),

            if (pendingRecurring.isNotEmpty) ...[
              const SizedBox(height: 16),
              _PendingRecurringBanner(
                items: pendingRecurring,
                onConfirmTap: (item) => unawaited(
                  RecurringScreen.showConfirmDialog(context, ref, item),
                ),
              ),
            ],

            const SizedBox(height: AppSpacing.sectionGap),

            // 4. Seção de Gráficos (Mensal, Categorias e Crédito)
            _ChartsSectionCard(
              activeTab: _chartTab,
              onTabChanged: (tab) => setState(() => _chartTab = tab),
              categoryChartKind: _categoryChartKind,
              onCategoryKindChanged: (kind) =>
                  setState(() => _categoryChartKind = kind),
              monthlyPoints: cashFlowAsync.value ?? const [],
              expenseCategorySlices: categorySlicesAsync.value ?? const [],
              incomeCategorySlices: incomeSlicesAsync.value ?? const [],
              cardSummaries: cardSummaries,
              hideAmounts: !isBalanceVisible,
            ),

            const SizedBox(height: 16),

            // 5. Card de crédito e limite (#FCECF3)
            _CreditLimitHighlightCard(
              summary: activeCardSummary,
              hideAmounts: !isBalanceVisible,
              onTap: () {
                if (activeCardSummary == null) {
                  unawaited(CardFormSheet.show(context));
                } else {
                  ref.read(activeNavigationTabProvider.notifier).setTab(1);
                }
              },
            ),

            const SizedBox(height: 16),

            // 6. Card de investimentos (#EEF4FA)
            _InvestmentsHighlightCard(
              totalInvestedCents: totalInvestedCents,
              hideAmounts: !isBalanceVisible,
              onTap: () =>
                  ref.read(activeNavigationTabProvider.notifier).setTab(3),
            ),

            const SizedBox(height: AppSpacing.sectionGap),

            // 7. Atividade recente na tela inicial (com atalho para tela completa)
            SectionHeader(
              title: 'Atividade recente',
              actionLabel: 'Ver tudo',
              onActionTap: () => unawaited(RecentActivityScreen.open(context)),
            ),
            const SizedBox(height: 10),
            recentAsync.when(
              loading: () => const Padding(
                padding: EdgeInsets.symmetric(vertical: 28),
                child: Center(child: CircularProgressIndicator()),
              ),
              error: (error, _) => Padding(
                padding: const EdgeInsets.symmetric(vertical: 16),
                child: Text(
                  'Erro ao carregar atividades: $error',
                  style: AppTypography.subtitle,
                ),
              ),
              data: (items) {
                if (items.isEmpty) {
                  return Container(
                    padding: const EdgeInsets.all(AppSpacing.cardPadding),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceNeutral,
                      borderRadius:
                          BorderRadius.circular(AppSpacing.cardRadius),
                    ),
                    child: Column(
                      children: [
                        const Icon(
                          LucideIcons.wallet,
                          size: 26,
                          color: AppColors.textSecondary,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Sem lançamentos ainda',
                          style: AppTypography.itemTitle,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Registre sua primeira receita ou despesa usando os botões acima.',
                          textAlign: TextAlign.center,
                          style: AppTypography.subtitle,
                        ),
                      ],
                    ),
                  );
                }

                return Column(
                  children: items.take(6).map((item) {
                    return ActivityListTile(
                      item: item,
                      hideAmount: !isBalanceVisible,
                      onTap: () => unawaited(_openActivityItem(context, item)),
                    );
                  }).toList(),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _PendingRecurringBanner extends StatelessWidget {
  const _PendingRecurringBanner({
    required this.items,
    required this.onConfirmTap,
  });

  final List<RecurringTransaction> items;
  final ValueChanged<RecurringTransaction> onConfirmTap;

  @override
  Widget build(BuildContext context) {
    final first = items.first;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surfaceNeutral,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: const BoxDecoration(
              color: AppColors.accentLime,
              shape: BoxShape.circle,
            ),
            alignment: Alignment.center,
            child: const Icon(
              LucideIcons.bellRing,
              size: 18,
              color: AppColors.inkBlack,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  items.length == 1
                      ? 'Confirmar: ${first.title}'
                      : '${items.length} recorrências pendentes',
                  style: AppTypography.itemTitle,
                ),
                Text(
                  '${first.kind.label} de ${CurrencyFormatter.formatCents(first.valueCents)} aguardando sua confirmação.',
                  style: AppTypography.subtitle,
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          GestureDetector(
            onTap: () => onConfirmTap(first),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: const ShapeDecoration(
                color: AppColors.inkBlack,
                shape: StadiumBorder(),
              ),
              child: Text(
                'Confirmar',
                style: AppTypography.button(color: AppColors.textOnDark),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _BalanceHeroSlider extends StatelessWidget {
  const _BalanceHeroSlider({
    required this.controller,
    required this.currentIndex,
    required this.onPageChanged,
    required this.totalBalanceCents,
    required this.institutions,
    required this.isVisible,
    required this.onCardTap,
    required this.onToggleVisibility,
    required this.onChipTap,
    required this.onScheduledChipTap,
  });

  final PageController controller;
  final int currentIndex;
  final ValueChanged<int> onPageChanged;
  final int totalBalanceCents;
  final List<InstitutionBalanceSummary> institutions;
  final bool isVisible;
  final VoidCallback onCardTap;
  final VoidCallback onToggleVisibility;
  final VoidCallback onChipTap;
  final VoidCallback onScheduledChipTap;

  @override
  Widget build(BuildContext context) {
    final pageCount = institutions.length;
    if (pageCount == 0) {
      return BalanceHeroCard(
        title: 'Saldo disponível',
        balanceCents: totalBalanceCents,
        isVisible: isVisible,
        showActivityCue: true,
        onCardTap: onCardTap,
        onToggleVisibility: onToggleVisibility,
        chipLabel: 'Recorrências',
        chipIcon: LucideIcons.repeat,
        onChipTap: onChipTap,
        secondaryChipLabel: 'Programados',
        secondaryChipIcon: LucideIcons.calendarClock,
        onSecondaryChipTap: onScheduledChipTap,
      );
    }

    final safeIndex = currentIndex >= pageCount ? 0 : currentIndex;

    return Column(
      children: [
        SizedBox(
          height: 238,
          child: PageView.builder(
            controller: controller,
            itemCount: pageCount,
            onPageChanged: onPageChanged,
            itemBuilder: (context, index) {
              final inst = institutions[index];
              return BalanceHeroCard(
                title: inst.name,
                cardColorHex: inst.colorHex,
                balanceCents: inst.balanceCents,
                isVisible: isVisible,
                showActivityCue: true,
                onCardTap: onCardTap,
                onToggleVisibility: onToggleVisibility,
                chipLabel: 'Recorrências',
                chipIcon: LucideIcons.repeat,
                onChipTap: onChipTap,
                secondaryChipLabel: 'Programados',
                secondaryChipIcon: LucideIcons.calendarClock,
                onSecondaryChipTap: onScheduledChipTap,
              );
            },
          ),
        ),
        if (pageCount > 1) ...[
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              IconButton(
                visualDensity: VisualDensity.compact,
                iconSize: 18,
                onPressed: safeIndex > 0
                    ? () => controller.animateToPage(
                          safeIndex - 1,
                          duration: const Duration(milliseconds: 220),
                          curve: Curves.easeOutCubic,
                        )
                    : null,
                icon: const Icon(LucideIcons.chevronLeft),
              ),
              ...List.generate(pageCount, (index) {
                final isActive = index == safeIndex;
                final dotColor = Color(institutions[index].colorHex);
                return GestureDetector(
                  onTap: () {
                    controller.animateToPage(
                      index,
                      duration: const Duration(milliseconds: 220),
                      curve: Curves.easeOutCubic,
                    );
                  },
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
                    margin: const EdgeInsets.symmetric(horizontal: 3),
                    width: isActive ? 20 : 7,
                    height: 7,
                    decoration: BoxDecoration(
                      color: isActive ? dotColor : const Color(0xFFD8DBE0),
                      borderRadius: BorderRadius.circular(99),
                    ),
                  ),
                );
              }),
              IconButton(
                visualDensity: VisualDensity.compact,
                iconSize: 18,
                onPressed: safeIndex < pageCount - 1
                    ? () => controller.animateToPage(
                          safeIndex + 1,
                          duration: const Duration(milliseconds: 220),
                          curve: Curves.easeOutCubic,
                        )
                    : null,
                icon: const Icon(LucideIcons.chevronRight),
              ),
            ],
          ),
        ],
      ],
    );
  }
}

class _ChartsSectionCard extends StatelessWidget {
  const _ChartsSectionCard({
    required this.activeTab,
    required this.onTabChanged,
    required this.categoryChartKind,
    required this.onCategoryKindChanged,
    required this.monthlyPoints,
    required this.expenseCategorySlices,
    required this.incomeCategorySlices,
    required this.cardSummaries,
    required this.hideAmounts,
  });

  final int activeTab;
  final ValueChanged<int> onTabChanged;
  final int categoryChartKind;
  final ValueChanged<int> onCategoryKindChanged;
  final List<MonthlyCashFlowPoint> monthlyPoints;
  final List<ExpenseCategorySlice> expenseCategorySlices;
  final List<ExpenseCategorySlice> incomeCategorySlices;
  final List<CreditCardLimitSummary> cardSummaries;
  final bool hideAmounts;

  @override
  Widget build(BuildContext context) {
    final currentMonthPoint =
        monthlyPoints.isNotEmpty ? monthlyPoints.last : null;

    return Container(
      padding: const EdgeInsets.all(AppSpacing.cardPadding),
      decoration: BoxDecoration(
        color: AppColors.surfaceNeutral,
        borderRadius: BorderRadius.circular(AppSpacing.cardRadius),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Gráficos', style: AppTypography.sectionTitle),
              const SizedBox(height: 10),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Container(
                  padding: const EdgeInsets.all(3),
                  decoration: const ShapeDecoration(
                    color: AppColors.background,
                    shape: StadiumBorder(),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _MiniTab(
                        label: 'Mensal',
                        selected: activeTab == 0,
                        onTap: () => onTabChanged(0),
                      ),
                      _MiniTab(
                        label: 'Categorias',
                        selected: activeTab == 1,
                        onTap: () => onTabChanged(1),
                      ),
                      _MiniTab(
                        label: 'Crédito',
                        selected: activeTab == 2,
                        onTap: () => onTabChanged(2),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          if (activeTab == 0)
            _buildMonthlyBarChart(currentMonthPoint)
          else if (activeTab == 1)
            _buildCategoryPieChart()
          else
            _buildCreditCardsChart(),
        ],
      ),
    );
  }

  Widget _buildMonthlyBarChart(MonthlyCashFlowPoint? current) {
    var maxCents = 0;
    for (final p in monthlyPoints) {
      if (p.incomeCents > maxCents) maxCents = p.incomeCents;
      if (p.expenseCents > maxCents) maxCents = p.expenseCents;
    }

    if (monthlyPoints.isEmpty || maxCents == 0) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 20),
        child: Text(
          'Cadastre receitas e despesas para visualizar o comparativo mensal.',
          textAlign: TextAlign.center,
          style: AppTypography.subtitle,
        ),
      );
    }

    return Column(
      children: [
        if (current != null) ...[
          Row(
            children: [
              Expanded(
                child: _LegendMetric(
                  dotColor: AppColors.incomeBadgeIcon,
                  label: 'Receitas do mês',
                  value: hideAmounts
                      ? 'R\$ ••••'
                      : CurrencyFormatter.formatCents(current.incomeCents),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _LegendMetric(
                  dotColor: AppColors.progressFill,
                  label: 'Despesas do mês',
                  value: hideAmounts
                      ? 'R\$ ••••'
                      : CurrencyFormatter.formatCents(current.expenseCents),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
        ],
        SizedBox(
          height: 155,
          child: BarChart(
            BarChartData(
              alignment: BarChartAlignment.spaceAround,
              maxY: (maxCents / 100.0) * 1.15,
              barTouchData: BarTouchData(enabled: false),
              gridData: const FlGridData(show: false),
              borderData: FlBorderData(show: false),
              titlesData: FlTitlesData(
                topTitles: const AxisTitles(
                  sideTitles: SideTitles(showTitles: false),
                ),
                rightTitles: const AxisTitles(
                  sideTitles: SideTitles(showTitles: false),
                ),
                leftTitles: const AxisTitles(
                  sideTitles: SideTitles(showTitles: false),
                ),
                bottomTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    getTitlesWidget: (value, _) {
                      final idx = value.toInt();
                      if (idx < 0 || idx >= monthlyPoints.length) {
                        return const SizedBox.shrink();
                      }
                      return Padding(
                        padding: const EdgeInsets.only(top: 6),
                        child: Text(
                          DateFormatter.formatShortMonth(
                            monthlyPoints[idx].month,
                          ),
                          style: AppTypography.subtitle.copyWith(fontSize: 11),
                        ),
                      );
                    },
                  ),
                ),
              ),
              barGroups: List.generate(monthlyPoints.length, (i) {
                final p = monthlyPoints[i];
                return BarChartGroupData(
                  x: i,
                  barsSpace: 4,
                  barRods: [
                    BarChartRodData(
                      toY: p.incomeCents / 100.0,
                      width: 10,
                      color: AppColors.incomeBadgeIcon,
                      borderRadius: BorderRadius.circular(99),
                    ),
                    BarChartRodData(
                      toY: p.expenseCents / 100.0,
                      width: 10,
                      color: AppColors.progressFill,
                      borderRadius: BorderRadius.circular(99),
                    ),
                  ],
                );
              }),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildCategoryPieChart() {
    final isExpense = categoryChartKind == 0;
    final slices = isExpense ? expenseCategorySlices : incomeCategorySlices;

    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(3),
          decoration: const ShapeDecoration(
            color: AppColors.background,
            shape: StadiumBorder(),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              _MiniTab(
                label: 'Despesas',
                selected: isExpense,
                onTap: () => onCategoryKindChanged(0),
              ),
              _MiniTab(
                label: 'Receitas',
                selected: !isExpense,
                onTap: () => onCategoryKindChanged(1),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        if (slices.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 20),
            child: Text(
              isExpense
                  ? 'Nenhuma despesa registrada neste mês para exibir por categoria.'
                  : 'Nenhuma receita registrada neste mês para exibir por categoria.',
              textAlign: TextAlign.center,
              style: AppTypography.subtitle,
            ),
          )
        else ...[
          SizedBox(
            height: 155,
            child: PieChart(
              PieChartData(
                sectionsSpace: 3,
                centerSpaceRadius: 42,
                sections: slices.map((slice) {
                  return PieChartSectionData(
                    value: slice.totalCents.toDouble(),
                    color: Color(slice.colorHex),
                    radius: 26,
                    showTitle: false,
                  );
                }).toList(),
              ),
            ),
          ),
          const SizedBox(height: 14),
          ...slices.take(5).map((slice) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 6),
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
                      style: AppTypography.subtitle.copyWith(
                        color: AppColors.inkBlack,
                      ),
                    ),
                  ),
                  Text(
                    hideAmounts
                        ? 'R\$ ••••'
                        : '${CurrencyFormatter.formatCents(slice.totalCents)} (${slice.percentage.round()}%)',
                    style: AppTypography.subtitleTabular.copyWith(
                      color: AppColors.inkBlack,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            );
          }),
        ],
      ],
    );
  }

  Widget _buildCreditCardsChart() {
    if (cardSummaries.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 20),
        child: Text(
          'Cadastre um cartão de crédito para acompanhar o uso de limite no gráfico.',
          textAlign: TextAlign.center,
          style: AppTypography.subtitle,
        ),
      );
    }

    var totalCommitted = 0;
    var totalAvailable = 0;
    var maxLimit = 0;
    for (final s in cardSummaries) {
      totalCommitted += s.committedCents;
      totalAvailable += s.availableCents < 0 ? 0 : s.availableCents;
      if (s.limitCents > maxLimit) maxLimit = s.limitCents;
    }

    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: _LegendMetric(
                dotColor: AppColors.progressFill,
                label: 'Comprometido',
                value: hideAmounts
                    ? 'R\$ ••••'
                    : CurrencyFormatter.formatCents(totalCommitted),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _LegendMetric(
                dotColor: AppColors.inkBlack,
                label: 'Disponível',
                value: hideAmounts
                    ? 'R\$ ••••'
                    : CurrencyFormatter.formatCents(totalAvailable),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        SizedBox(
          height: 155,
          child: BarChart(
            BarChartData(
              alignment: BarChartAlignment.spaceAround,
              maxY: maxLimit > 0 ? (maxLimit / 100.0) * 1.15 : 100,
              barTouchData: BarTouchData(enabled: false),
              gridData: const FlGridData(show: false),
              borderData: FlBorderData(show: false),
              titlesData: FlTitlesData(
                topTitles: const AxisTitles(
                  sideTitles: SideTitles(showTitles: false),
                ),
                rightTitles: const AxisTitles(
                  sideTitles: SideTitles(showTitles: false),
                ),
                leftTitles: const AxisTitles(
                  sideTitles: SideTitles(showTitles: false),
                ),
                bottomTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    getTitlesWidget: (value, _) {
                      final idx = value.toInt();
                      if (idx < 0 || idx >= cardSummaries.length) {
                        return const SizedBox.shrink();
                      }
                      final name = cardSummaries[idx].card.name;
                      final shortName =
                          name.length > 9 ? '${name.substring(0, 8)}…' : name;
                      return Padding(
                        padding: const EdgeInsets.only(top: 6),
                        child: Text(
                          shortName,
                          style: AppTypography.subtitle.copyWith(fontSize: 11),
                        ),
                      );
                    },
                  ),
                ),
              ),
              barGroups: List.generate(cardSummaries.length, (i) {
                final s = cardSummaries[i];
                final avail = s.availableCents < 0 ? 0 : s.availableCents;
                return BarChartGroupData(
                  x: i,
                  barsSpace: 4,
                  barRods: [
                    BarChartRodData(
                      toY: s.committedCents / 100.0,
                      width: 12,
                      color: AppColors.progressFill,
                      borderRadius: BorderRadius.circular(99),
                    ),
                    BarChartRodData(
                      toY: avail / 100.0,
                      width: 12,
                      color: AppColors.inkBlack,
                      borderRadius: BorderRadius.circular(99),
                    ),
                  ],
                );
              }),
            ),
          ),
        ),
      ],
    );
  }
}

class _MiniTab extends StatelessWidget {
  const _MiniTab({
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
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: ShapeDecoration(
          color: selected ? AppColors.inkBlack : Colors.transparent,
          shape: const StadiumBorder(),
        ),
        child: Text(
          label,
          style: AppTypography.button(
            color: selected ? AppColors.textOnDark : AppColors.inkBlack,
          ).copyWith(fontSize: 12),
        ),
      ),
    );
  }
}

class _LegendMetric extends StatelessWidget {
  const _LegendMetric({
    required this.dotColor,
    required this.label,
    required this.value,
  });

  final Color dotColor;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                  color: dotColor,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.subtitle.copyWith(fontSize: 11.5),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(value, style: AppTypography.itemAmount),
        ],
      ),
    );
  }
}

class _CreditLimitHighlightCard extends StatelessWidget {
  const _CreditLimitHighlightCard({
    required this.summary,
    required this.hideAmounts,
    required this.onTap,
  });

  final CreditCardLimitSummary? summary;
  final bool hideAmounts;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.cardPadding),
        decoration: BoxDecoration(
          color: AppColors.pastelPink,
          borderRadius: BorderRadius.circular(AppSpacing.cardRadius),
        ),
        child: summary == null
            ? Row(
                children: [
                  Container(
                    width: AppSpacing.circleSize,
                    height: AppSpacing.circleSize,
                    decoration: const BoxDecoration(
                      color: AppColors.progressTrack,
                      shape: BoxShape.circle,
                    ),
                    alignment: Alignment.center,
                    child: const Icon(
                      LucideIcons.creditCard,
                      size: 19,
                      color: AppColors.progressFill,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Adicionar cartão de crédito',
                          style: AppTypography.itemTitle,
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'Controle faturas mensais e limite disponível.',
                          style: AppTypography.subtitle,
                        ),
                      ],
                    ),
                  ),
                  const Icon(
                    LucideIcons.plus,
                    size: 20,
                    color: AppColors.inkBlack,
                  ),
                ],
              )
            : Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Row(
                          children: [
                            const Icon(
                              LucideIcons.creditCard,
                              size: 18,
                              color: AppColors.progressFill,
                            ),
                            const SizedBox(width: 8),
                            Flexible(
                              child: Text(
                                '${summary!.card.name} • ${summary!.card.institution}',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: AppTypography.itemTitle,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: const ShapeDecoration(
                          color: AppColors.progressTrack,
                          shape: StadiumBorder(),
                        ),
                        child: Text(
                          '${summary!.usedPercentage}% usado',
                          style: AppTypography.button(
                            color: AppColors.progressFill,
                          ).copyWith(fontSize: 12),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  LimitProgressBar(progress: summary!.usedProgress),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          hideAmounts
                              ? 'R\$ •••• de R\$ ••••'
                              : '${CurrencyFormatter.formatCents(summary!.committedCents)} de ${CurrencyFormatter.formatCents(summary!.limitCents)}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTypography.subtitleTabular.copyWith(
                            color: AppColors.inkBlack,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Flexible(
                        child: Text(
                          hideAmounts
                              ? 'Livre: R\$ ••••'
                              : 'Livre: ${CurrencyFormatter.formatCents(summary!.availableCents)}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          textAlign: TextAlign.right,
                          style: AppTypography.subtitleTabular,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
      ),
    );
  }
}

class _InvestmentsHighlightCard extends StatelessWidget {
  const _InvestmentsHighlightCard({
    required this.totalInvestedCents,
    required this.hideAmounts,
    required this.onTap,
  });

  final int totalInvestedCents;
  final bool hideAmounts;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final displayTotal = hideAmounts
        ? 'R\$ •••••'
        : CurrencyFormatter.formatCents(totalInvestedCents);

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.cardPadding),
        decoration: BoxDecoration(
          color: AppColors.pastelBlue,
          borderRadius: BorderRadius.circular(AppSpacing.cardRadius),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Total investido', style: AppTypography.subtitle),
                  const SizedBox(height: 4),
                  Text(displayTotal, style: AppTypography.cardMetric),
                ],
              ),
            ),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('Investimentos', style: AppTypography.sectionLink),
                const SizedBox(width: 4),
                const Icon(
                  LucideIcons.arrowRight,
                  size: 16,
                  color: AppColors.inkBlack,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
