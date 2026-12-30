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
import '../../core/widgets/investment_goal_icon.dart';
import '../../core/widgets/pill_action_button.dart';
import '../../core/widgets/section_header.dart';
import 'investment_form_sheet.dart';
import 'investment_goal_detail_screen.dart';
import 'investment_goal_form_sheet.dart';

class InvestmentsScreen extends ConsumerStatefulWidget {
  const InvestmentsScreen({super.key});

  @override
  ConsumerState<InvestmentsScreen> createState() => _InvestmentsScreenState();
}

class _InvestmentsScreenState extends ConsumerState<InvestmentsScreen> {
  int _touchedIndex = -1;

  void _showManageInvestmentsSheet(
    BuildContext context,
    List<Investment> investments,
  ) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (sheetContext) {
        return DraggableScrollableSheet(
          expand: false,
          initialChildSize: 0.65,
          maxChildSize: 0.9,
          minChildSize: 0.4,
          builder: (_, scrollController) {
            return Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.screenMargin,
                16,
                AppSpacing.screenMargin,
                24,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Gerenciar aportes',
                          style: AppTypography.sectionTitle),
                      CircularIconButton(
                        icon: LucideIcons.x,
                        onTap: () => Navigator.of(sheetContext).pop(),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Expanded(
                    child: investments.isEmpty
                        ? Center(
                            child: Text(
                              'Nenhum aporte registrado.',
                              style: AppTypography.subtitle,
                            ),
                          )
                        : ListView.builder(
                            controller: scrollController,
                            itemCount: investments.length,
                            itemBuilder: (context, index) {
                              final inv = investments[index];
                              final color = Color(inv.colorHex);
                              final routeText = inv.sourceInstitution
                                          .isNotEmpty &&
                                      inv.sourceInstitution != inv.institution
                                  ? '${inv.sourceInstitution} -> ${inv.institution}'
                                  : inv.institution;
                              return InkWell(
                                onTap: () {
                                  Navigator.of(sheetContext).pop();
                                  InvestmentFormSheet.show(
                                    context,
                                    existingInvestment: inv,
                                  );
                                },
                                borderRadius: BorderRadius.circular(18),
                                child: Padding(
                                  padding:
                                      const EdgeInsets.symmetric(vertical: 10),
                                  child: Row(
                                    children: [
                                      Container(
                                        width: AppSpacing.circleSize,
                                        height: AppSpacing.circleSize,
                                        decoration: BoxDecoration(
                                          color: color.withValues(alpha: 0.16),
                                          shape: BoxShape.circle,
                                        ),
                                        alignment: Alignment.center,
                                        child: Icon(
                                          LucideIcons.trendingUp,
                                          size: 18,
                                          color: color,
                                        ),
                                      ),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(inv.type,
                                                style: AppTypography.itemTitle),
                                            Text(
                                              '$routeText • ${DateFormatter.formatRelativeDate(inv.date)}',
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: AppTypography.subtitle,
                                            ),
                                          ],
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      Text(
                                        CurrencyFormatter.formatCents(
                                          inv.valueCents,
                                        ),
                                        style: AppTypography.itemAmount,
                                      ),
                                      const SizedBox(width: 6),
                                      const Icon(
                                        LucideIcons.pencil,
                                        size: 15,
                                        color: AppColors.textSecondary,
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            },
                          ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final totalAsync = ref.watch(totalInvestedCentsProvider);
    final allocationAsync = ref.watch(investmentAllocationProvider);
    final investmentsAsync = ref.watch(userInvestmentsProvider);
    final goalsAsync = ref.watch(investmentGoalsProvider);

    final totalCents = totalAsync.value ?? 0;
    final slices = allocationAsync.value ?? const [];
    final investments = investmentsAsync.value ?? const <Investment>[];
    final goals = goalsAsync.value ?? const <InvestmentGoal>[];

    final depositsCount = investments.length;
    final averageCents =
        depositsCount > 0 ? (totalCents / depositsCount).round() : 0;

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
                Text('Investimentos', style: AppTypography.greeting),
                Row(
                  children: [
                    if (investments.isNotEmpty) ...[
                      CircularIconButton(
                        icon: LucideIcons.pencil,
                        tooltip: 'Editar ou excluir aportes',
                        onTap: () =>
                            _showManageInvestmentsSheet(context, investments),
                      ),
                      const SizedBox(width: 8),
                    ],
                    CircularIconButton(
                      icon: LucideIcons.plus,
                      tooltip: 'Novo aporte',
                      onTap: () => InvestmentFormSheet.show(context),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 20),

            // Card pastelBlue consolidado com estatísticas conjuntas
            Container(
              padding: const EdgeInsets.all(AppSpacing.cardPadding),
              decoration: BoxDecoration(
                color: AppColors.pastelBlue,
                borderRadius: BorderRadius.circular(AppSpacing.cardRadius),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Patrimônio investido', style: AppTypography.subtitle),
                  const SizedBox(height: 6),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Text(
                      CurrencyFormatter.formatCents(totalCents),
                      style: AppTypography.heroBalance.copyWith(fontSize: 34),
                    ),
                  ),
                  const SizedBox(height: 14),
                  _StatMiniTile(
                    label: 'Média por aporte',
                    value: CurrencyFormatter.formatCents(averageCents),
                  ),
                  const SizedBox(height: 16),
                  PillActionButton(
                    label: '+ Registrar novo aporte',
                    onPressed: () => InvestmentFormSheet.show(context),
                  ),
                ],
              ),
            ),

            const SizedBox(height: AppSpacing.sectionGap),

            // Gráfico consolidado de alocação por categoria
            const SectionHeader(title: 'Estatísticas da carteira'),
            const SizedBox(height: 12),
            if (slices.isEmpty)
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: AppColors.surfaceNeutral,
                  borderRadius: BorderRadius.circular(AppSpacing.cardRadius),
                ),
                child: Column(
                  children: [
                    const Icon(
                      LucideIcons.chartPie,
                      size: 26,
                      color: AppColors.textSecondary,
                    ),
                    const SizedBox(height: 10),
                    Text(
                      'Nenhum aporte cadastrado',
                      style: AppTypography.itemTitle,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Registre seus aportes para compor as estatísticas e a distribuição por categoria.',
                      textAlign: TextAlign.center,
                      style: AppTypography.subtitle,
                    ),
                  ],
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
                      height: 200,
                      child: PieChart(
                        PieChartData(
                          sectionsSpace: 3,
                          centerSpaceRadius: 48,
                          pieTouchData: PieTouchData(
                            touchCallback: (event, response) {
                              setState(() {
                                if (!event.isInterestedForInteractions ||
                                    response == null ||
                                    response.touchedSection == null) {
                                  _touchedIndex = -1;
                                  return;
                                }
                                _touchedIndex = response
                                    .touchedSection!.touchedSectionIndex;
                              });
                            },
                          ),
                          sections: _buildChartSections(slices),
                        ),
                      ),
                    ),
                    const SizedBox(height: 18),
                    ...List.generate(slices.length, (index) {
                      final slice = slices[index];
                      final color = Color(slice.colorHex);
                      return Padding(
                        padding: const EdgeInsets.symmetric(vertical: 5),
                        child: Row(
                          children: [
                            Container(
                              width: 12,
                              height: 12,
                              decoration: BoxDecoration(
                                color: color,
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                slice.type,
                                style: AppTypography.itemTitle,
                              ),
                            ),
                            Text(
                              '${slice.percentage.toStringAsFixed(1)}%',
                              style: AppTypography.subtitleTabular,
                            ),
                            const SizedBox(width: 12),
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

            const SizedBox(height: AppSpacing.sectionGap),

            // Metas de investimento com ícones personalizados
            SectionHeader(
              title: 'Metas de investimento',
              actionLabel: '+ Nova meta',
              onActionTap: () => InvestmentGoalFormSheet.show(context),
            ),
            const SizedBox(height: 10),
            if (goals.isEmpty)
              GestureDetector(
                onTap: () => InvestmentGoalFormSheet.show(context),
                child: Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceNeutral,
                    borderRadius: BorderRadius.circular(AppSpacing.cardRadius),
                  ),
                  child: Row(
                    children: [
                      const InvestmentGoalIcon(iconKey: 'trophy', size: 48),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Crie sua primeira meta',
                              style: AppTypography.itemTitle,
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'Acompanhe o progresso do patrimônio investido em direção aos seus objetivos.',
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
                  ),
                ),
              )
            else
              Column(
                children: goals.map((goal) {
                  final ratio = goal.targetCents > 0
                      ? (totalCents / goal.targetCents).clamp(0.0, 1.0)
                      : 0.0;
                  final percent = (ratio * 100).round();
                  final isReached = totalCents >= goal.targetCents;

                  return Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: InkWell(
                      onTap: () => InvestmentGoalDetailScreen.open(
                        context,
                        goal.code,
                      ),
                      borderRadius:
                          BorderRadius.circular(AppSpacing.cardRadius),
                      child: Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: isReached
                              ? AppColors.accentLimeSoft
                              : AppColors.surfaceNeutral,
                          borderRadius:
                              BorderRadius.circular(AppSpacing.cardRadius),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                InvestmentGoalIcon(
                                  iconKey: goal.iconKey,
                                  size: 46,
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        goal.name,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: AppTypography.itemTitle,
                                      ),
                                      Text(
                                        goal.deadline != null
                                            ? 'Prazo: ${DateFormatter.formatShortDate(goal.deadline!)}'
                                            : (isReached
                                                ? 'Meta atingida'
                                                : 'Toque para ver detalhes'),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: AppTypography.subtitle,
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
                                  decoration: ShapeDecoration(
                                    color: isReached
                                        ? AppColors.inkBlack
                                        : AppColors.background,
                                    shape: const StadiumBorder(),
                                  ),
                                  child: Text(
                                    '$percent%',
                                    style: AppTypography.button(
                                      color: isReached
                                          ? AppColors.accentLime
                                          : AppColors.inkBlack,
                                    ).copyWith(fontSize: 12),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            ClipRRect(
                              borderRadius: BorderRadius.circular(99),
                              child: LinearProgressIndicator(
                                value: ratio,
                                minHeight: 8,
                                backgroundColor: isReached
                                    ? AppColors.background
                                    : const Color(0xFFE0E3E8),
                                valueColor: AlwaysStoppedAnimation<Color>(
                                  isReached
                                      ? AppColors.incomeBadgeIcon
                                      : AppColors.inkBlack,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
          ],
        ),
      ),
    );
  }

  List<PieChartSectionData> _buildChartSections(
    List<InvestmentAllocationSlice> slices,
  ) {
    return List.generate(slices.length, (index) {
      final slice = slices[index];
      final isTouched = index == _touchedIndex;
      final color = Color(slice.colorHex);
      const textColor = AppColors.textOnDark;

      return PieChartSectionData(
        value: slice.totalCents.toDouble(),
        color: color,
        radius: isTouched ? 54 : 46,
        showTitle: slice.percentage >= 8,
        title: '${slice.percentage.round()}%',
        titleStyle: AppTypography.button(color: textColor).copyWith(
          fontSize: 11,
        ),
      );
    });
  }
}

class _StatMiniTile extends StatelessWidget {
  const _StatMiniTile({
    required this.label,
    required this.value,
  });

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
          Text(
            label,
            style: AppTypography.subtitle.copyWith(fontSize: 11.5),
          ),
          const SizedBox(height: 3),
          Text(value, style: AppTypography.itemAmount),
        ],
      ),
    );
  }
}
