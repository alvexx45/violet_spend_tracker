import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../core/database/app_database.dart';
import '../../core/database/enums.dart';
import '../../core/database/providers/database_providers.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/app_typography.dart';
import '../../core/utils/currency_formatter.dart';
import '../../core/utils/date_formatter.dart';
import '../../core/widgets/circular_icon_button.dart';
import '../../core/widgets/pill_action_button.dart';
import '../../core/widgets/section_header.dart';
import '../transactions/transaction_form_sheet.dart';

class ScheduledScreen extends ConsumerWidget {
  const ScheduledScreen({super.key});

  static Future<void> open(BuildContext context) {
    return Navigator.of(context).push<void>(
      MaterialPageRoute(builder: (_) => const ScheduledScreen()),
    );
  }

  static Future<void> showExecuteDialog(
    BuildContext context,
    WidgetRef ref,
    ScheduledTransaction item,
  ) async {
    final amountController = TextEditingController(
      text: CurrencyFormatter.formatCents(item.valueCents),
    );

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        final isIncome = item.kind == RecurringKind.income;
        return AlertDialog(
          title: Text(
            isIncome ? 'Efetivar receita' : 'Efetivar pagamento',
            style: AppTypography.sectionTitle,
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(item.title, style: AppTypography.itemTitle),
              const SizedBox(height: 4),
              Text(
                'Programado para ${DateFormatter.formatShortDate(item.scheduledDate)}.${item.installments > 1 ? ' (${item.installments}x no cartão)' : ''}',
                style: AppTypography.subtitle,
              ),
              const SizedBox(height: 14),
              Text('Valor final', style: AppTypography.subtitle),
              const SizedBox(height: 6),
              TextField(
                controller: amountController,
                keyboardType: TextInputType.number,
                inputFormatters: const [BrlCentInputFormatter()],
                style: AppTypography.cardMetric,
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: Text('Cancelar', style: AppTypography.sectionLink),
            ),
            PillActionButton(
              label: 'Efetivar',
              icon: LucideIcons.check,
              onPressed: () => Navigator.of(dialogContext).pop(true),
            ),
          ],
        );
      },
    );

    final parsedCents =
        CurrencyFormatter.parseDigitsToCents(amountController.text);
    Future<void>.delayed(
      const Duration(milliseconds: 400),
      amountController.dispose,
    );

    if (confirmed == true && parsedCents > 0) {
      final db = ref.read(appDatabaseProvider);
      await db.scheduledDao.executeScheduled(
        scheduledCode: item.code,
        overrideValueCents: parsedCents,
      );
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('${item.title} efetivado com sucesso.')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scheduledAsync = ref.watch(scheduledTransactionsProvider);
    final items = scheduledAsync.value ?? const <ScheduledTransaction>[];

    var totalIncomesCents = 0;
    var totalExpensesCents = 0;
    for (final item in items) {
      if (item.kind == RecurringKind.income) {
        totalIncomesCents += item.valueCents;
      } else {
        totalExpensesCents += item.valueCents;
      }
    }

    final now = DateTime.now();
    final endOfToday = DateTime(now.year, now.month, now.day, 23, 59, 59);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 760),
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.screenMargin,
                16,
                AppSpacing.screenMargin,
                36,
              ),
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
                          'Programados',
                          style: AppTypography.greeting,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: _ScheduledMetricCard(
                          label: 'A receber',
                          value: CurrencyFormatter.formatCents(
                            totalIncomesCents,
                          ),
                          bgColor: AppColors.incomeBadgeBg,
                          accentColor: AppColors.incomeBadgeIcon,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _ScheduledMetricCard(
                          label: 'A pagar',
                          value: CurrencyFormatter.formatCents(
                            totalExpensesCents,
                          ),
                          bgColor: AppColors.pastelPink,
                          accentColor: AppColors.progressFill,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Expanded(
                        child: PillActionButton(
                          label: '+ Pagamento',
                          onPressed: () => unawaited(
                            TransactionFormSheet.showExpense(
                              context,
                              initialScheduled: true,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: AppSpacing.sideButtonGap),
                      Expanded(
                        child: PillActionButton(
                          label: '+ Receita',
                          icon: LucideIcons.arrowDownLeft,
                          onPressed: () => unawaited(
                            TransactionFormSheet.showIncome(
                              context,
                              initialScheduled: true,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.sectionGap),
                  SectionHeader(
                    title: 'Agendamentos pendentes (${items.length})',
                  ),
                  const SizedBox(height: 10),
                  if (items.isEmpty)
                    Container(
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        color: AppColors.surfaceNeutral,
                        borderRadius:
                            BorderRadius.circular(AppSpacing.cardRadius),
                      ),
                      child: Column(
                        children: [
                          const Icon(
                            LucideIcons.calendarClock,
                            size: 26,
                            color: AppColors.textSecondary,
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Nenhum agendamento pendente',
                            style: AppTypography.itemTitle,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Programe pagamentos futuros ou receitas previstas sem alterar seu saldo antes da data.',
                            textAlign: TextAlign.center,
                            style: AppTypography.subtitle,
                          ),
                        ],
                      ),
                    )
                  else
                    ...items.map((item) {
                      final isIncome = item.kind == RecurringKind.income;
                      final isDue = !item.scheduledDate.isAfter(endOfToday);
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: isDue
                                ? AppColors.accentLimeSoft
                                : AppColors.surfaceNeutral,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Container(
                                    width: 40,
                                    height: 40,
                                    decoration: BoxDecoration(
                                      color: isIncome
                                          ? AppColors.incomeBadgeBg
                                          : AppColors.expenseBadgeBg,
                                      shape: BoxShape.circle,
                                    ),
                                    alignment: Alignment.center,
                                    child: Icon(
                                      isIncome
                                          ? LucideIcons.arrowDownLeft
                                          : LucideIcons.calendarClock,
                                      size: 18,
                                      color: isIncome
                                          ? AppColors.incomeBadgeIcon
                                          : AppColors.expenseBadgeIcon,
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          item.title,
                                          style: AppTypography.itemTitle,
                                        ),
                                        Text(
                                          '${DateFormatter.formatShortDate(item.scheduledDate)}'
                                          '${item.institution.isNotEmpty ? ' • ${item.institution}' : ''}'
                                          '${item.installments > 1 ? ' • ${item.installments}x' : ''}',
                                          style: AppTypography.subtitle,
                                        ),
                                      ],
                                    ),
                                  ),
                                  Text(
                                    CurrencyFormatter.formatCents(
                                      item.valueCents,
                                      signed: true,
                                    ),
                                    style: AppTypography.itemAmount.copyWith(
                                      color: isIncome
                                          ? AppColors.incomeBadgeIcon
                                          : AppColors.inkBlack,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 12),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.end,
                                children: [
                                  TextButton(
                                    onPressed: () async {
                                      final db = ref.read(appDatabaseProvider);
                                      await db.scheduledDao
                                          .deleteScheduled(item.code);
                                    },
                                    child: Text(
                                      'Excluir',
                                      style: AppTypography.button(
                                        color: AppColors.dangerText,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  GestureDetector(
                                    onTap: () => unawaited(
                                      showExecuteDialog(context, ref, item),
                                    ),
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 14,
                                        vertical: 8,
                                      ),
                                      decoration: const ShapeDecoration(
                                        color: AppColors.inkBlack,
                                        shape: StadiumBorder(),
                                      ),
                                      child: Text(
                                        'Efetivar agora',
                                        style: AppTypography.button(
                                          color: AppColors.textOnDark,
                                        ).copyWith(fontSize: 12.5),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      );
                    }),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ScheduledMetricCard extends StatelessWidget {
  const _ScheduledMetricCard({
    required this.label,
    required this.value,
    required this.bgColor,
    required this.accentColor,
  });

  final String label;
  final String value;
  final Color bgColor;
  final Color accentColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: AppTypography.subtitle.copyWith(color: accentColor),
          ),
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
