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
import '../../core/widgets/circular_icon_button.dart';
import '../../core/widgets/limit_progress_bar.dart';
import '../../core/widgets/pill_action_button.dart';
import '../../core/widgets/section_header.dart';
import '../transactions/transaction_form_sheet.dart';
import 'card_form_sheet.dart';

class CardsScreen extends ConsumerWidget {
  const CardsScreen({super.key});

  Future<void> _confirmPayInvoice(
    BuildContext context,
    WidgetRef ref,
    InvoiceMonthlyView invoiceView,
  ) async {
    final invoice = invoiceView.invoice;
    if (invoice == null || invoiceView.isPaid) {
      return;
    }

    final formattedTotal =
        CurrencyFormatter.formatCents(invoiceView.totalCents);
    final monthLabel = DateFormatter.formatMonthYear(
      invoiceView.period.month,
      invoiceView.period.year,
    );

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text('Pagar fatura?', style: AppTypography.sectionTitle),
          content: Text(
            'A fatura de $monthLabel ($formattedTotal) será marcada como paga hoje, liberando o limite no cartão ${invoiceView.card.name} e debitando o valor do saldo em conta.',
            style: AppTypography.subtitle.copyWith(color: AppColors.inkBlack),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: Text('Cancelar', style: AppTypography.sectionLink),
            ),
            PillActionButton(
              label: 'Confirmar pagamento',
              icon: LucideIcons.check,
              onPressed: () => Navigator.of(dialogContext).pop(true),
            ),
          ],
        );
      },
    );

    if (confirmed == true) {
      final db = ref.read(appDatabaseProvider);
      await db.cardsDao.payInvoice(invoice.code);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Fatura paga. $formattedTotal liberados no limite.'),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cardsAsync = ref.watch(cardLimitSummariesProvider);
    final selectedCode = ref.watch(selectedCardCodeProvider);
    final period = ref.watch(selectedInvoicePeriodProvider);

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
                Text('Crédito', style: AppTypography.greeting),
                CircularIconButton(
                  icon: LucideIcons.plus,
                  tooltip: 'Novo cartão',
                  onTap: () => CardFormSheet.show(context),
                ),
              ],
            ),
            const SizedBox(height: 20),
            cardsAsync.when(
              loading: () => const Padding(
                padding: EdgeInsets.symmetric(vertical: 40),
                child: Center(child: CircularProgressIndicator()),
              ),
              error: (err, _) => Text(
                'Erro ao carregar cartões: $err',
                style: AppTypography.subtitle,
              ),
              data: (summaries) {
                if (summaries.isEmpty) {
                  return Container(
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: AppColors.pastelPink,
                      borderRadius:
                          BorderRadius.circular(AppSpacing.cardRadius),
                    ),
                    child: Column(
                      children: [
                        Container(
                          width: 52,
                          height: 52,
                          decoration: const BoxDecoration(
                            color: AppColors.progressTrack,
                            shape: BoxShape.circle,
                          ),
                          alignment: Alignment.center,
                          child: const Icon(
                            LucideIcons.creditCard,
                            size: 24,
                            color: AppColors.progressFill,
                          ),
                        ),
                        const SizedBox(height: 14),
                        Text(
                          'Cadastre seu primeiro cartão',
                          style: AppTypography.sectionTitle,
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Acompanhe o limite comprometido e aloque compras automaticamente na fatura correta conforme o dia de fechamento.',
                          textAlign: TextAlign.center,
                          style: AppTypography.subtitle,
                        ),
                        const SizedBox(height: 18),
                        PillActionButton(
                          label: '+ Cadastrar cartão',
                          onPressed: () => CardFormSheet.show(context),
                        ),
                      ],
                    ),
                  );
                }

                final activeSummary = summaries.firstWhere(
                  (s) => s.card.code == selectedCode,
                  orElse: () => summaries.first,
                );
                final activeCard = activeSummary.card;

                final invoiceAsync = ref.watch(
                  monthlyInvoiceProvider((
                    creditCardCode: activeCard.code,
                    month: period.month,
                    year: period.year,
                  )),
                );

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Seletor horizontal de cartões
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: summaries.map((summary) {
                          final isSelected =
                              summary.card.code == activeCard.code;
                          return Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: GestureDetector(
                              onTap: () => ref
                                  .read(selectedCardCodeProvider.notifier)
                                  .selectCard(summary.card.code),
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                  vertical: 10,
                                ),
                                decoration: ShapeDecoration(
                                  color: isSelected
                                      ? AppColors.inkBlack
                                      : AppColors.surfaceNeutral,
                                  shape: const StadiumBorder(),
                                ),
                                child: Text(
                                  summary.card.name,
                                  style: AppTypography.button(
                                    color: isSelected
                                        ? AppColors.textOnDark
                                        : AppColors.inkBlack,
                                  ),
                                ),
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                    ),

                    const SizedBox(height: 18),

                    // Card pastelPink de limite disponível
                    Container(
                      padding: const EdgeInsets.all(AppSpacing.cardPadding),
                      decoration: BoxDecoration(
                        color: AppColors.pastelPink,
                        borderRadius:
                            BorderRadius.circular(AppSpacing.cardRadius),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      '${activeCard.name} • ${activeCard.institution}',
                                      style: AppTypography.sectionTitle,
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      'Fecha dia ${activeCard.closingDay} • Vence dia ${activeCard.dueDay}',
                                      style: AppTypography.subtitle,
                                    ),
                                  ],
                                ),
                              ),
                              CircularIconButton(
                                icon: LucideIcons.pencil,
                                backgroundColor: AppColors.progressTrack,
                                iconColor: AppColors.inkBlack,
                                tooltip: 'Editar cartão',
                                onTap: () => CardFormSheet.show(
                                  context,
                                  existingCard: activeCard,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 18),
                          Text(
                            'Limite disponível',
                            style: AppTypography.subtitle,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            CurrencyFormatter.formatCents(
                              activeSummary.availableCents,
                            ),
                            style: AppTypography.cardMetric,
                          ),
                          const SizedBox(height: 14),
                          LimitProgressBar(progress: activeSummary.usedProgress),
                          const SizedBox(height: 10),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                '${CurrencyFormatter.formatCents(activeSummary.committedCents)} de ${CurrencyFormatter.formatCents(activeSummary.limitCents)}',
                                style: AppTypography.subtitleTabular.copyWith(
                                  color: AppColors.inkBlack,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              Text(
                                '${activeSummary.usedPercentage}% comprometido',
                                style: AppTypography.subtitleTabular.copyWith(
                                  color: AppColors.progressFill,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: AppSpacing.sectionGap),

                    // Navegador de faturas por mês/ano
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        CircularIconButton(
                          icon: LucideIcons.chevronLeft,
                          onTap: () => ref
                              .read(selectedInvoicePeriodProvider.notifier)
                              .previous(),
                        ),
                        Column(
                          children: [
                            Text(
                              DateFormatter.formatMonthYear(
                                period.month,
                                period.year,
                              ),
                              style: AppTypography.sectionTitle,
                            ),
                            Text(
                              'Competência da fatura',
                              style: AppTypography.subtitle,
                            ),
                          ],
                        ),
                        CircularIconButton(
                          icon: LucideIcons.chevronRight,
                          onTap: () => ref
                              .read(selectedInvoicePeriodProvider.notifier)
                              .next(),
                        ),
                      ],
                    ),

                    const SizedBox(height: 16),

                    // Resumo da fatura mensal + botão Pagar fatura
                    invoiceAsync.when(
                      loading: () => const Padding(
                        padding: EdgeInsets.symmetric(vertical: 24),
                        child: Center(child: CircularProgressIndicator()),
                      ),
                      error: (err, _) => Text(
                        'Erro ao carregar fatura: $err',
                        style: AppTypography.subtitle,
                      ),
                      data: (invoiceView) {
                        if (invoiceView == null) {
                          return const SizedBox.shrink();
                        }

                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Container(
                              padding:
                                  const EdgeInsets.all(AppSpacing.cardPadding),
                              decoration: BoxDecoration(
                                color: AppColors.surfaceNeutral,
                                borderRadius: BorderRadius.circular(
                                  AppSpacing.cardRadius,
                                ),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(
                                        'Total da fatura',
                                        style: AppTypography.subtitle,
                                      ),
                                      _InvoiceStatusBadge(view: invoiceView),
                                    ],
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    CurrencyFormatter.formatCents(
                                      invoiceView.totalCents,
                                    ),
                                    style: AppTypography.cardMetric,
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    invoiceView.isPaid &&
                                            invoiceView.invoice?.paidAt != null
                                        ? 'Paga em ${DateFormatter.formatShortDate(invoiceView.invoice!.paidAt!)}'
                                        : 'Vencimento em ${DateFormatter.formatShortDate(invoiceView.dueDate)}',
                                    style: AppTypography.subtitle,
                                  ),
                                  const SizedBox(height: 16),
                                  Row(
                                    children: [
                                      Expanded(
                                        child: PillActionButton(
                                          label: invoiceView.isPaid
                                              ? 'Fatura quitada'
                                              : 'Pagar fatura',
                                          icon: LucideIcons.circleCheck,
                                          onPressed: invoiceView.canBePaid
                                              ? () => _confirmPayInvoice(
                                                    context,
                                                    ref,
                                                    invoiceView,
                                                  )
                                              : null,
                                        ),
                                      ),
                                      const SizedBox(
                                        width: AppSpacing.sideButtonGap,
                                      ),
                                      CircularIconButton(
                                        icon: LucideIcons.plus,
                                        backgroundColor: AppColors.accentLime,
                                        iconColor: AppColors.inkBlack,
                                        tooltip: 'Nova compra neste cartão',
                                        onTap: () =>
                                            TransactionFormSheet.showExpense(
                                          context,
                                          initialCardCode: activeCard.code,
                                          initialPaymentMethod:
                                              PaymentMethod.creditCard,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: AppSpacing.sectionGap),
                            SectionHeader(
                              title:
                                  'Compras na fatura (${invoiceView.expenses.length})',
                            ),
                            const SizedBox(height: 10),
                            if (invoiceView.expenses.isEmpty)
                              Container(
                                padding: const EdgeInsets.all(20),
                                decoration: BoxDecoration(
                                  color: AppColors.surfaceNeutral,
                                  borderRadius: BorderRadius.circular(
                                    AppSpacing.cardRadius,
                                  ),
                                ),
                                child: Text(
                                  'Nenhuma despesa alocada para esta fatura.',
                                  textAlign: TextAlign.center,
                                  style: AppTypography.subtitle,
                                ),
                              )
                            else
                              ...invoiceView.expenses.map((expense) {
                                return InkWell(
                                  onTap: () => TransactionFormSheet.showExpense(
                                    context,
                                    existingExpense: expense,
                                    initialCardCode: activeCard.code,
                                  ),
                                  borderRadius: BorderRadius.circular(18),
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 10,
                                    ),
                                    child: Row(
                                      children: [
                                        Container(
                                          width: AppSpacing.circleSize,
                                          height: AppSpacing.circleSize,
                                          decoration: const BoxDecoration(
                                            color: AppColors.expenseBadgeBg,
                                            shape: BoxShape.circle,
                                          ),
                                          alignment: Alignment.center,
                                          child: const Icon(
                                            LucideIcons.creditCard,
                                            size: 19,
                                            color: AppColors.expenseBadgeIcon,
                                          ),
                                        ),
                                        const SizedBox(width: 14),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                expense.type,
                                                style: AppTypography.itemTitle,
                                              ),
                                              Text(
                                                'Compra em ${DateFormatter.formatShortDate(expense.date)}',
                                                style: AppTypography.subtitle,
                                              ),
                                            ],
                                          ),
                                        ),
                                        Text(
                                          CurrencyFormatter.formatCents(
                                            expense.valueCents,
                                          ),
                                          style: AppTypography.itemAmount,
                                        ),
                                      ],
                                    ),
                                  ),
                                );
                              }),
                          ],
                        );
                      },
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

class _InvoiceStatusBadge extends StatelessWidget {
  const _InvoiceStatusBadge({required this.view});

  final InvoiceMonthlyView view;

  @override
  Widget build(BuildContext context) {
    final (bg, fg, label) = switch (view.status) {
      InvoiceStatus.paid => (
          AppColors.incomeBadgeBg,
          AppColors.incomeBadgeIcon,
          'Paga',
        ),
      InvoiceStatus.closed => (
          AppColors.pastelPink,
          AppColors.progressFill,
          'Fechada',
        ),
      InvoiceStatus.open => (
          AppColors.pastelBlue,
          AppColors.expenseBadgeIcon,
          view.totalCents == 0 ? 'Sem lançamentos' : 'Aberta',
        ),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
      decoration: ShapeDecoration(
        color: bg,
        shape: const StadiumBorder(),
      ),
      child: Text(
        label,
        style: AppTypography.button(color: fg).copyWith(fontSize: 12),
      ),
    );
  }
}
