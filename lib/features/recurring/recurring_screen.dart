import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../core/database/app_database.dart';
import '../../core/database/enums.dart';
import '../../core/database/providers/database_providers.dart';
import '../../core/notifications/notification_service.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/app_typography.dart';
import '../../core/utils/currency_formatter.dart';
import '../../core/utils/date_formatter.dart';
import '../../core/widgets/circular_icon_button.dart';
import '../../core/widgets/pill_action_button.dart';
import '../../core/widgets/section_header.dart';
import '../transactions/transaction_form_sheet.dart';

class RecurringScreen extends ConsumerWidget {
  const RecurringScreen({super.key});

  static Future<void> open(BuildContext context) {
    return Navigator.of(context).push<void>(
      MaterialPageRoute(builder: (_) => const RecurringScreen()),
    );
  }

  static Future<void> showConfirmDialog(
    BuildContext context,
    WidgetRef ref,
    RecurringTransaction item,
  ) async {
    final amountController = TextEditingController(
      text: CurrencyFormatter.formatCents(item.valueCents),
    );

    final action = await showDialog<String>(
      context: context,
      builder: (dialogContext) {
        final isIncome = item.kind == RecurringKind.income;
        return AlertDialog(
          title: Text(
            isIncome ? 'Confirmar receita' : 'Confirmar despesa',
            style: AppTypography.sectionTitle,
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(item.title, style: AppTypography.itemTitle),
              const SizedBox(height: 4),
              Text(
                'Previsto para ${DateFormatter.formatShortDate(item.nextDueDate)}. O saldo só muda após sua confirmação.',
                style: AppTypography.subtitle,
              ),
              const SizedBox(height: 14),
              Text('Valor a confirmar', style: AppTypography.subtitle),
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
              onPressed: () => Navigator.of(dialogContext).pop('skip'),
              child: Text(
                'Pular mês',
                style: AppTypography.button(color: AppColors.textSecondary),
              ),
            ),
            PillActionButton(
              label: 'Confirmar',
              icon: LucideIcons.check,
              onPressed: () => Navigator.of(dialogContext).pop('confirm'),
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

    final db = ref.read(appDatabaseProvider);
    if (action == 'confirm' && parsedCents > 0) {
      await db.recurringDao.confirmOccurrence(
        recurringCode: item.code,
        overrideValueCents: parsedCents,
      );
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('${item.title} confirmado e lançado.')),
        );
      }
    } else if (action == 'skip') {
      await db.recurringDao.skipOccurrence(item.code);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('${item.title} adiado para o próximo mês.')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final allAsync = ref.watch(recurringTransactionsProvider);
    final pendingAsync = ref.watch(pendingRecurringTransactionsProvider);
    final pendingInvoices =
        ref.watch(pendingInvoicesProvider).value ?? const [];

    final all = allAsync.value ?? const [];
    final pending = pendingAsync.value ?? const [];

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
                children: [
                  CircularIconButton(
                    icon: LucideIcons.arrowLeft,
                    onTap: () => Navigator.of(context).pop(),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text('Recorrências', style: AppTypography.greeting),
                  ),
                  CircularIconButton(
                    icon: LucideIcons.bellRing,
                    tooltip: 'Sincronizar lembretes',
                    onTap: () async {
                      await NotificationService.instance
                          .syncRelevantNotifications(
                        recurringItems: all,
                        pendingInvoices: pendingInvoices,
                      );
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Notificações sincronizadas.'),
                          ),
                        );
                      }
                    },
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.pastelBlue,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  'Despesas e receitas recorrentes nunca alteram seu saldo sozinhas. Você recebe uma notificação e confirma ou ajusta o valor antes do lançamento.',
                  style: AppTypography.subtitle.copyWith(
                    color: AppColors.inkBlack,
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: PillActionButton(
                      label: '+ Despesa fixa',
                      onPressed: () => TransactionFormSheet.showExpense(
                        context,
                        initialRecurring: true,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: PillActionButton(
                      label: '+ Receita fixa',
                      backgroundColor: AppColors.surfaceNeutral,
                      foregroundColor: AppColors.inkBlack,
                      onPressed: () => TransactionFormSheet.showIncome(
                        context,
                        initialRecurring: true,
                      ),
                    ),
                  ),
                ],
              ),
              if (pending.isNotEmpty) ...[
                const SizedBox(height: AppSpacing.sectionGap),
                const SectionHeader(title: 'Aguardando confirmação'),
                const SizedBox(height: 12),
                ...pending.map((item) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: AppColors.accentLime,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(item.title, style: AppTypography.itemTitle),
                                Text(
                                  '${item.kind.label} • ${CurrencyFormatter.formatCents(item.valueCents)} • Vence ${DateFormatter.formatShortDate(item.nextDueDate)}',
                                  style: AppTypography.subtitle.copyWith(
                                    color: AppColors.inkBlack,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 10),
                          GestureDetector(
                            onTap: () => unawaited(
                              showConfirmDialog(context, ref, item),
                            ),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 9,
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
              ],
              const SizedBox(height: AppSpacing.sectionGap),
              const SectionHeader(title: 'Todas as recorrências'),
              const SizedBox(height: 12),
              if (all.isEmpty)
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceNeutral,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    'Nenhuma despesa ou receita recorrente configurada ainda.',
                    style: AppTypography.subtitle,
                  ),
                )
              else
                ...all.map((item) {
                  final isIncome = item.kind == RecurringKind.income;
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Container(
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
                                  : LucideIcons.repeat,
                              size: 18,
                              color: isIncome
                                  ? AppColors.incomeBadgeIcon
                                  : AppColors.expenseBadgeIcon,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(item.title, style: AppTypography.itemTitle),
                                Text(
                                  'Dia ${item.dayOfMonth} • Próximo: ${DateFormatter.formatShortDate(item.nextDueDate)}',
                                  style: AppTypography.subtitle,
                                ),
                                Text(
                                  CurrencyFormatter.formatCents(item.valueCents),
                                  style: AppTypography.itemAmount,
                                ),
                              ],
                            ),
                          ),
                          Switch(
                            value: item.active,
                            activeTrackColor: AppColors.accentLime,
                            activeThumbColor: AppColors.inkBlack,
                            onChanged: (val) async {
                              final db = ref.read(appDatabaseProvider);
                              await db.recurringDao.toggleActive(
                                code: item.code,
                                active: val,
                              );
                            },
                          ),
                          GestureDetector(
                            onTap: () async {
                              final db = ref.read(appDatabaseProvider);
                              await db.recurringDao.deleteRecurring(item.code);
                            },
                            child: const Padding(
                              padding: EdgeInsets.all(6),
                              child: Icon(
                                LucideIcons.trash2,
                                size: 17,
                                color: AppColors.dangerText,
                              ),
                            ),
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
    );
  }
}
