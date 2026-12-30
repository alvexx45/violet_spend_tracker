import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../core/database/app_database.dart';
import '../../core/database/providers/database_providers.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/app_typography.dart';
import '../../core/utils/currency_formatter.dart';
import '../../core/utils/date_formatter.dart';
import '../../core/widgets/circular_icon_button.dart';
import '../../core/widgets/investment_goal_icon.dart';
import '../../core/widgets/pill_action_button.dart';
import 'investment_goal_form_sheet.dart';

class InvestmentGoalDetailScreen extends ConsumerWidget {
  const InvestmentGoalDetailScreen({
    super.key,
    required this.goalCode,
  });

  final int goalCode;

  static Future<void> open(BuildContext context, int goalCode) {
    return Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (_) => InvestmentGoalDetailScreen(goalCode: goalCode),
      ),
    );
  }

  Future<void> _confirmDelete(
    BuildContext context,
    WidgetRef ref,
    InvestmentGoal goal,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text('Excluir meta?', style: AppTypography.sectionTitle),
          content: Text(
            'A meta "${goal.name}" será removida. Seus investimentos continuam registrados normalmente.',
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
      await db.investmentsDao.deleteGoal(goal.code);
      if (context.mounted) {
        Navigator.of(context).pop();
      }
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final goals = ref.watch(investmentGoalsProvider).value ?? const [];
    final totalCents = ref.watch(totalInvestedCentsProvider).value ?? 0;

    InvestmentGoal? goal;
    for (final g in goals) {
      if (g.code == goalCode) {
        goal = g;
        break;
      }
    }

    if (goal == null) {
      return Scaffold(
        backgroundColor: AppColors.background,
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.screenMargin),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CircularIconButton(
                  icon: LucideIcons.arrowLeft,
                  onTap: () => Navigator.of(context).pop(),
                ),
                const SizedBox(height: 24),
                Text('Meta não encontrada', style: AppTypography.sectionTitle),
              ],
            ),
          ),
        ),
      );
    }

    final activeGoal = goal;
    final remainingCents =
        (activeGoal.targetCents - totalCents).clamp(0, activeGoal.targetCents);
    final ratio = activeGoal.targetCents > 0
        ? (totalCents / activeGoal.targetCents).clamp(0.0, 1.0)
        : 0.0;
    final percent = (ratio * 100).round();
    final isReached = totalCents >= activeGoal.targetCents;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.screenMargin,
            16,
            AppSpacing.screenMargin,
            32,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  CircularIconButton(
                    icon: LucideIcons.arrowLeft,
                    onTap: () => Navigator.of(context).pop(),
                  ),
                  Row(
                    children: [
                      CircularIconButton(
                        icon: LucideIcons.pencil,
                        tooltip: 'Editar meta',
                        onTap: () => InvestmentGoalFormSheet.show(
                          context,
                          existingGoal: activeGoal,
                        ),
                      ),
                      const SizedBox(width: 8),
                      CircularIconButton(
                        icon: LucideIcons.trash2,
                        backgroundColor: AppColors.dangerBg,
                        iconColor: AppColors.dangerText,
                        tooltip: 'Excluir meta',
                        onTap: () => _confirmDelete(context, ref, activeGoal),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 24),

              // Card principal da meta
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: isReached
                      ? AppColors.accentLime
                      : AppColors.surfaceNeutral,
                  borderRadius: BorderRadius.circular(AppSpacing.cardRadius),
                ),
                child: Column(
                  children: [
                    InvestmentGoalIcon(iconKey: activeGoal.iconKey, size: 76),
                    const SizedBox(height: 16),
                    Text(
                      activeGoal.name,
                      textAlign: TextAlign.center,
                      style: AppTypography.greeting,
                    ),
                    const SizedBox(height: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 5,
                      ),
                      decoration: ShapeDecoration(
                        color: isReached
                            ? AppColors.inkBlack
                            : AppColors.background,
                        shape: const StadiumBorder(),
                      ),
                      child: Text(
                        isReached ? 'Meta atingida ($percent%)' : '$percent% concluído',
                        style: AppTypography.button(
                          color: isReached
                              ? AppColors.accentLime
                              : AppColors.inkBlack,
                        ).copyWith(fontSize: 12.5),
                      ),
                    ),
                    const SizedBox(height: 20),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(99),
                      child: LinearProgressIndicator(
                        value: ratio,
                        minHeight: 12,
                        backgroundColor: isReached
                            ? AppColors.accentLimeSoft
                            : const Color(0xFFE0E3E8),
                        valueColor: AlwaysStoppedAnimation<Color>(
                          isReached
                              ? AppColors.inkBlack
                              : AppColors.progressFill,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 16),

              // Quanto falta (em destaque na tela de detalhes)
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: AppColors.pastelPink,
                  borderRadius: BorderRadius.circular(AppSpacing.cardRadius),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      isReached ? 'Superávit além da meta' : 'Quanto falta para atingir',
                      style: AppTypography.subtitle,
                    ),
                    const SizedBox(height: 4),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: Text(
                        isReached
                            ? CurrencyFormatter.formatCents(
                                totalCents - activeGoal.targetCents,
                              )
                            : CurrencyFormatter.formatCents(remainingCents),
                        style: AppTypography.heroBalance.copyWith(fontSize: 32),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 16),

              Row(
                children: [
                  Expanded(
                    child: _DetailMetricCard(
                      label: 'Valor investido',
                      value: CurrencyFormatter.formatCents(totalCents),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _DetailMetricCard(
                      label: 'Valor da meta',
                      value: CurrencyFormatter.formatCents(
                        activeGoal.targetCents,
                      ),
                    ),
                  ),
                ],
              ),

              if (activeGoal.deadline != null) ...[
                const SizedBox(height: 12),
                _DetailMetricCard(
                  label: 'Prazo definido',
                  value: DateFormatter.formatShortDate(activeGoal.deadline!),
                ),
              ],

              const SizedBox(height: 24),
              PillActionButton(
                label: 'Editar meta',
                icon: LucideIcons.pencil,
                onPressed: () => InvestmentGoalFormSheet.show(
                  context,
                  existingGoal: activeGoal,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DetailMetricCard extends StatelessWidget {
  const _DetailMetricCard({
    required this.label,
    required this.value,
  });

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surfaceNeutral,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: AppTypography.subtitle),
          const SizedBox(height: 4),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(value, style: AppTypography.itemTitle),
          ),
        ],
      ),
    );
  }
}
