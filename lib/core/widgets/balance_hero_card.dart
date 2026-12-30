import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../theme/app_colors.dart';
import '../theme/app_theme.dart';
import '../theme/app_typography.dart';
import '../utils/currency_formatter.dart';

/// Card principal de saldo disponível (`#B4F55A`).
///
/// Na tela inicial, exibe indicação explícita para abrir a tela de
/// Atividade recente ao tocar no card.
class BalanceHeroCard extends StatelessWidget {
  const BalanceHeroCard({
    super.key,
    required this.balanceCents,
    required this.isVisible,
    required this.onToggleVisibility,
    this.onCardTap,
    this.onChipTap,
    this.chipLabel,
    this.chipIcon,
    this.showActivityCue = false,
  });

  final int balanceCents;
  final bool isVisible;
  final VoidCallback onToggleVisibility;
  final VoidCallback? onCardTap;
  final VoidCallback? onChipTap;
  final String? chipLabel;
  final IconData? chipIcon;
  final bool showActivityCue;

  @override
  Widget build(BuildContext context) {
    final formattedBalance = isVisible
        ? CurrencyFormatter.formatCents(balanceCents)
        : 'R\$ •••••';

    return Material(
      color: AppColors.accentLime,
      borderRadius: BorderRadius.circular(AppSpacing.cardRadius),
      child: InkWell(
        onTap: onCardTap,
        borderRadius: BorderRadius.circular(AppSpacing.cardRadius),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.cardPadding),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Saldo disponível',
                    style: AppTypography.itemTitle.copyWith(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  GestureDetector(
                    onTap: onToggleVisibility,
                    behavior: HitTestBehavior.opaque,
                    child: Container(
                      width: 34,
                      height: 34,
                      decoration: const BoxDecoration(
                        color: AppColors.accentLimeSoft,
                        shape: BoxShape.circle,
                      ),
                      alignment: Alignment.center,
                      child: Icon(
                        isVisible ? LucideIcons.eye : LucideIcons.eyeOff,
                        size: 17,
                        color: AppColors.inkBlack,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Text(
                  formattedBalance,
                  style: AppTypography.heroBalance,
                ),
              ),
              if (showActivityCue) ...[
                const SizedBox(height: 10),
                Row(
                  children: [
                    const Icon(
                      LucideIcons.listFilter,
                      size: 15,
                      color: AppColors.inkBlack,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      'Toque para ver a atividade recente',
                      style: AppTypography.button(color: AppColors.inkBlack)
                          .copyWith(fontSize: 12.5),
                    ),
                    const SizedBox(width: 4),
                    const Icon(
                      LucideIcons.arrowRight,
                      size: 14,
                      color: AppColors.inkBlack,
                    ),
                  ],
                ),
              ],
              if (chipLabel != null) ...[
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    GestureDetector(
                      onTap: onChipTap,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 9,
                        ),
                        decoration: const ShapeDecoration(
                          color: AppColors.accentLimeSoft,
                          shape: StadiumBorder(),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            if (chipIcon != null) ...[
                              Icon(
                                chipIcon,
                                size: 15,
                                color: AppColors.inkBlack,
                              ),
                              const SizedBox(width: 6),
                            ],
                            Text(
                              chipLabel!,
                              style:
                                  AppTypography.button(color: AppColors.inkBlack),
                            ),
                          ],
                        ),
                      ),
                    ),
                    SizedBox(
                      width: 64,
                      height: 44,
                      child: Stack(
                        alignment: Alignment.bottomRight,
                        children: [
                          Positioned(
                            left: 4,
                            bottom: 2,
                            child: Container(
                              width: 36,
                              height: 36,
                              decoration: const BoxDecoration(
                                color: AppColors.accentLimeSoft,
                                shape: BoxShape.circle,
                              ),
                            ),
                          ),
                          Container(
                            width: 40,
                            height: 40,
                            decoration: const BoxDecoration(
                              color: AppColors.inkBlack,
                              shape: BoxShape.circle,
                            ),
                            alignment: Alignment.center,
                            child: const Icon(
                              LucideIcons.wallet,
                              size: 19,
                              color: AppColors.accentLime,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
