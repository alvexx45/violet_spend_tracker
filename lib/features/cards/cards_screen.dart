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
import '../../core/widgets/circular_icon_button.dart';
import '../../core/widgets/pill_action_button.dart';
import '../../core/widgets/section_header.dart';
import '../transactions/transaction_form_sheet.dart';
import 'card_form_sheet.dart';

class CardsScreen extends ConsumerStatefulWidget {
  const CardsScreen({super.key});

  @override
  ConsumerState<CardsScreen> createState() => _CardsScreenState();
}

class _CardsScreenState extends ConsumerState<CardsScreen> {
  final PageController _cardPageController = PageController();
  int? _lastResolvedCardCode;

  @override
  void dispose() {
    _cardPageController.dispose();
    super.dispose();
  }

  Future<void> _selectNextUnpaidPeriod(int cardCode) async {
    final db = ref.read(appDatabaseProvider);
    final nextPeriod = await db.cardsDao.getNextUnpaidInvoicePeriod(cardCode);
    if (!mounted) return;
    ref.read(selectedInvoicePeriodProvider.notifier).setPeriod(nextPeriod);
  }

  Future<void> _confirmPayInvoice(
    BuildContext context,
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
            'A fatura de $monthLabel ($formattedTotal) será marcada como paga hoje, liberando o limite no cartão ${invoiceView.card.name} e debitando o valor de ${invoiceView.card.institution}.',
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
      try {
        final db = ref.read(appDatabaseProvider);
        await db.cardsDao.payInvoice(invoice.code);
        ref.invalidate(cardLimitSummariesProvider);
        ref.invalidate(pendingInvoicesProvider);
        ref.invalidate(institutionBalancesProvider);
        ref.invalidate(availableBalanceCentsProvider);
        ref.invalidate(
          monthlyInvoiceProvider((
            creditCardCode: invoiceView.card.code,
            month: invoiceView.period.month,
            year: invoiceView.period.year,
          )),
        );
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                'Fatura de $monthLabel paga. $formattedTotal liberados no limite e debitados de ${invoiceView.card.institution}.',
              ),
            ),
          );
        }
      } catch (error) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Erro ao pagar fatura: $error'),
            ),
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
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

                var activeIndex = summaries
                    .indexWhere((s) => s.card.code == selectedCode);
                if (activeIndex < 0) activeIndex = 0;

                final activeSummary = summaries[activeIndex];
                final activeCard = activeSummary.card;

                if (_lastResolvedCardCode != activeCard.code) {
                  _lastResolvedCardCode = activeCard.code;
                  WidgetsBinding.instance.addPostFrameCallback((_) {
                    unawaited(_selectNextUnpaidPeriod(activeCard.code));
                  });
                }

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
                    // Slider de cartões de crédito com cor exclusiva por cartão
                    SizedBox(
                      height: 214,
                      child: PageView.builder(
                        controller: _cardPageController,
                        itemCount: summaries.length,
                        onPageChanged: (index) {
                          final cardCode = summaries[index].card.code;
                          ref
                              .read(selectedCardCodeProvider.notifier)
                              .selectCard(cardCode);
                        },
                        itemBuilder: (context, index) {
                          final summary = summaries[index];
                          return _CreditCardSliderTile(
                            summary: summary,
                            onEditTap: () => CardFormSheet.show(
                              context,
                              existingCard: summary.card,
                            ),
                          );
                        },
                      ),
                    ),

                    if (summaries.length > 1) ...[
                      const SizedBox(height: 10),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          IconButton(
                            visualDensity: VisualDensity.compact,
                            iconSize: 18,
                            onPressed: activeIndex > 0
                                ? () => _cardPageController.animateToPage(
                                      activeIndex - 1,
                                      duration:
                                          const Duration(milliseconds: 220),
                                      curve: Curves.easeOutCubic,
                                    )
                                : null,
                            icon: const Icon(LucideIcons.chevronLeft),
                          ),
                          ...List.generate(summaries.length, (index) {
                            final isActive = index == activeIndex;
                            final dotColor =
                                Color(summaries[index].card.colorHex);
                            return GestureDetector(
                              onTap: () {
                                _cardPageController.animateToPage(
                                  index,
                                  duration: const Duration(milliseconds: 220),
                                  curve: Curves.easeOutCubic,
                                );
                              },
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 180),
                                margin:
                                    const EdgeInsets.symmetric(horizontal: 3),
                                width: isActive ? 20 : 7,
                                height: 7,
                                decoration: BoxDecoration(
                                  color: isActive
                                      ? dotColor
                                      : const Color(0xFFD8DBE0),
                                  borderRadius: BorderRadius.circular(99),
                                ),
                              ),
                            );
                          }),
                          IconButton(
                            visualDensity: VisualDensity.compact,
                            iconSize: 18,
                            onPressed: activeIndex < summaries.length - 1
                                ? () => _cardPageController.animateToPage(
                                      activeIndex + 1,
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

                    // Navegador de faturas por mês/ano (aceita clique e deslize horizontal)
                    GestureDetector(
                      onHorizontalDragEnd: (details) {
                        final velocity = details.primaryVelocity ?? 0;
                        if (velocity < -180) {
                          ref
                              .read(selectedInvoicePeriodProvider.notifier)
                              .next();
                        } else if (velocity > 180) {
                          ref
                              .read(selectedInvoicePeriodProvider.notifier)
                              .previous();
                        }
                      },
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              CircularIconButton(
                                icon: LucideIcons.chevronLeft,
                                onTap: () => ref
                                    .read(
                                      selectedInvoicePeriodProvider.notifier,
                                    )
                                    .previous(),
                              ),
                              Expanded(
                                child: Column(
                                  children: [
                                    Text(
                                      DateFormatter.formatMonthYear(
                                        period.month,
                                        period.year,
                                      ),
                                      textAlign: TextAlign.center,
                                      style: AppTypography.sectionTitle,
                                    ),
                                    Text(
                                      'Deslize ou use as setas',
                                      textAlign: TextAlign.center,
                                      style: AppTypography.subtitle
                                          .copyWith(fontSize: 12),
                                    ),
                                  ],
                                ),
                              ),
                              CircularIconButton(
                                icon: LucideIcons.chevronRight,
                                onTap: () => ref
                                    .read(
                                      selectedInvoicePeriodProvider.notifier,
                                    )
                                    .next(),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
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
                                    padding: const EdgeInsets.all(
                                      AppSpacing.cardPadding,
                                    ),
                                    decoration: BoxDecoration(
                                      color: AppColors.surfaceNeutral,
                                      borderRadius: BorderRadius.circular(
                                        AppSpacing.cardRadius,
                                      ),
                                    ),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.spaceBetween,
                                          children: [
                                            Text(
                                              'Total da fatura',
                                              style: AppTypography.subtitle,
                                            ),
                                            _InvoiceStatusBadge(
                                              view: invoiceView,
                                            ),
                                          ],
                                        ),
                                        const SizedBox(height: 6),
                                        FittedBox(
                                          fit: BoxFit.scaleDown,
                                          alignment: Alignment.centerLeft,
                                          child: Text(
                                            CurrencyFormatter.formatCents(
                                              invoiceView.totalCents,
                                            ),
                                            style: AppTypography.cardMetric,
                                          ),
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          invoiceView.isPaid &&
                                                  invoiceView.invoice?.paidAt !=
                                                      null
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
                                              backgroundColor:
                                                  AppColors.accentLime,
                                              iconColor: AppColors.inkBlack,
                                              tooltip:
                                                  'Nova compra neste cartão',
                                              onTap: () => TransactionFormSheet
                                                  .showExpense(
                                                context,
                                                initialCardCode:
                                                    activeCard.code,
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
                                        onTap: () =>
                                            TransactionFormSheet.showExpense(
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
                                                  color:
                                                      AppColors.expenseBadgeBg,
                                                  shape: BoxShape.circle,
                                                ),
                                                alignment: Alignment.center,
                                                child: const Icon(
                                                  LucideIcons.creditCard,
                                                  size: 19,
                                                  color: AppColors
                                                      .expenseBadgeIcon,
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
                                                      style: AppTypography
                                                          .itemTitle,
                                                    ),
                                                    Text(
                                                      'Compra em ${DateFormatter.formatShortDate(expense.date)}',
                                                      style: AppTypography
                                                          .subtitle,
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
                      ),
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

class _CreditCardSliderTile extends StatelessWidget {
  const _CreditCardSliderTile({
    required this.summary,
    required this.onEditTap,
  });

  final CreditCardLimitSummary summary;
  final VoidCallback onEditTap;

  @override
  Widget build(BuildContext context) {
    final card = summary.card;
    final bgColor = Color(card.colorHex);
    final isDark = bgColor.computeLuminance() < 0.45;
    final fgColor = isDark ? Colors.white : AppColors.inkBlack;
    final softBg = isDark
        ? Colors.white.withValues(alpha: 0.16)
        : AppColors.inkBlack.withValues(alpha: 0.08);
    final trackColor = isDark
        ? Colors.white.withValues(alpha: 0.24)
        : AppColors.progressTrack;
    final fillColor = isDark ? AppColors.accentLime : AppColors.progressFill;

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
                      '${card.name} • ${card.institution}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.sectionTitle.copyWith(
                        color: fgColor,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Fecha dia ${card.closingDay} • Vence dia ${card.dueDay}',
                      style: AppTypography.subtitle.copyWith(
                        color: fgColor.withValues(alpha: 0.78),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              CircularIconButton(
                icon: LucideIcons.pencil,
                backgroundColor: softBg,
                iconColor: fgColor,
                tooltip: 'Editar cartão',
                onTap: onEditTap,
              ),
            ],
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Limite disponível',
                style: AppTypography.subtitle.copyWith(
                  color: fgColor.withValues(alpha: 0.78),
                ),
              ),
              const SizedBox(height: 2),
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Text(
                  CurrencyFormatter.formatCents(summary.availableCents),
                  style: AppTypography.cardMetric.copyWith(color: fgColor),
                ),
              ),
            ],
          ),
          Column(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(99),
                child: LinearProgressIndicator(
                  value: summary.usedProgress,
                  minHeight: 8,
                  backgroundColor: trackColor,
                  valueColor: AlwaysStoppedAnimation<Color>(fillColor),
                ),
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      '${CurrencyFormatter.formatCents(summary.committedCents)} de ${CurrencyFormatter.formatCents(summary.limitCents)}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.subtitleTabular.copyWith(
                        color: fgColor,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    '${summary.usedPercentage}% usado',
                    style: AppTypography.subtitleTabular.copyWith(
                      color: fgColor,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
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
