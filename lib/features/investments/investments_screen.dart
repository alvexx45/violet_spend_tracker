import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../core/database/models/financial_models.dart';
import '../../core/database/providers/database_providers.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/app_typography.dart';
import '../../core/utils/currency_formatter.dart';
import '../../core/utils/date_formatter.dart';
import '../../core/widgets/circular_icon_button.dart';
import '../../core/widgets/pill_action_button.dart';
import '../../core/widgets/section_header.dart';
import 'investment_form_sheet.dart';

class InvestmentsScreen extends ConsumerStatefulWidget {
  const InvestmentsScreen({super.key});

  @override
  ConsumerState<InvestmentsScreen> createState() => _InvestmentsScreenState();
}

class _InvestmentsScreenState extends ConsumerState<InvestmentsScreen> {
  int _touchedIndex = -1;

  @override
  Widget build(BuildContext context) {
    final totalAsync = ref.watch(totalInvestedCentsProvider);
    final allocationAsync = ref.watch(investmentAllocationProvider);
    final investmentsAsync = ref.watch(userInvestmentsProvider);

    final totalCents = totalAsync.value ?? 0;
    final slices = allocationAsync.value ?? const [];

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
                CircularIconButton(
                  icon: LucideIcons.plus,
                  tooltip: 'Novo aporte',
                  onTap: () => InvestmentFormSheet.show(context),
                ),
              ],
            ),
            const SizedBox(height: 20),

            // Card pastelBlue de patrimônio investido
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
                  const SizedBox(height: 16),
                  PillActionButton(
                    label: '+ Registrar novo aporte',
                    onPressed: () => InvestmentFormSheet.show(context),
                  ),
                ],
              ),
            ),

            const SizedBox(height: AppSpacing.sectionGap),

            // Gráfico de alocação com fl_chart
            if (slices.isNotEmpty) ...[
              const SectionHeader(title: 'Alocação por classe'),
              const SizedBox(height: 12),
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
            ],

            const SectionHeader(title: 'Histórico de aportes'),
            const SizedBox(height: 10),
            investmentsAsync.when(
              loading: () => const Padding(
                padding: EdgeInsets.symmetric(vertical: 28),
                child: Center(child: CircularProgressIndicator()),
              ),
              error: (err, _) => Text(
                'Erro ao carregar aportes: $err',
                style: AppTypography.subtitle,
              ),
              data: (investments) {
                if (investments.isEmpty) {
                  return Container(
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceNeutral,
                      borderRadius:
                          BorderRadius.circular(AppSpacing.cardRadius),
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
                          'Registre seus aportes para visualizar a distribuição da carteira em gráfico.',
                          textAlign: TextAlign.center,
                          style: AppTypography.subtitle,
                        ),
                      ],
                    ),
                  );
                }

                return Column(
                  children: investments.map((inv) {
                    final invColor = Color(inv.colorHex);
                    return InkWell(
                      onTap: () => InvestmentFormSheet.show(
                        context,
                        existingInvestment: inv,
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
                                color: invColor.withValues(alpha: 0.16),
                                shape: BoxShape.circle,
                              ),
                              alignment: Alignment.center,
                              child: Icon(
                                LucideIcons.trendingUp,
                                size: 19,
                                color: invColor,
                              ),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(inv.type, style: AppTypography.itemTitle),
                                  Text(
                                    '${inv.institution} • ${DateFormatter.formatRelativeDate(inv.date)}',
                                    style: AppTypography.subtitle,
                                  ),
                                ],
                              ),
                            ),
                            Text(
                              CurrencyFormatter.formatCents(inv.valueCents),
                              style: AppTypography.itemAmount,
                            ),
                            const SizedBox(width: 8),
                            const Icon(
                              LucideIcons.pencil,
                              size: 15,
                              color: AppColors.textSecondary,
                            ),
                          ],
                        ),
                      ),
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
