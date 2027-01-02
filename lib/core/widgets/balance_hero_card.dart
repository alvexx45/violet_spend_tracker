import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../theme/app_colors.dart';
import '../theme/app_theme.dart';
import '../theme/app_typography.dart';
import '../utils/currency_formatter.dart';

/// Card principal de saldo disponível.
///
/// Usa a cor da instituição quando `cardColorHex` é informado,
/// ajustando o contraste do texto e dos chips automaticamente.
class BalanceHeroCard extends StatelessWidget {
  const BalanceHeroCard({
    super.key,
    required this.balanceCents,
    required this.isVisible,
    required this.onToggleVisibility,
    this.title = 'Saldo disponível',
    this.cardColorHex,
    this.institutionColorHex,
    this.onCardTap,
    this.onChipTap,
    this.chipLabel,
    this.chipIcon,
    this.onSecondaryChipTap,
    this.secondaryChipLabel,
    this.secondaryChipIcon,
    this.showActivityCue = false,
  });

  final int balanceCents;
  final bool isVisible;
  final VoidCallback onToggleVisibility;
  final String title;
  final int? cardColorHex;
  final int? institutionColorHex;
  final VoidCallback? onCardTap;
  final VoidCallback? onChipTap;
  final String? chipLabel;
  final IconData? chipIcon;
  final VoidCallback? onSecondaryChipTap;
  final String? secondaryChipLabel;
  final IconData? secondaryChipIcon;
  final bool showActivityCue;

  @override
  Widget build(BuildContext context) {
    final bgColor =
        cardColorHex != null ? Color(cardColorHex!) : AppColors.accentLime;
    final isDarkBg = cardColorHex != null && bgColor.computeLuminance() < 0.45;
    final fgColor = isDarkBg ? Colors.white : AppColors.inkBlack;
    final softBg = isDarkBg
        ? Colors.white.withValues(alpha: 0.16)
        : (cardColorHex != null
            ? AppColors.inkBlack.withValues(alpha: 0.08)
            : AppColors.accentLimeSoft);
    final badgeCircleBg = isDarkBg ? Colors.white : AppColors.inkBlack;
    final badgeIconColor = isDarkBg ? bgColor : AppColors.accentLime;

    final formattedBalance = isVisible
        ? CurrencyFormatter.formatCents(balanceCents)
        : 'R\$ •••••';

    return Material(
      color: bgColor,
      borderRadius: BorderRadius.circular(AppSpacing.cardRadius),
      child: InkWell(
        onTap: onCardTap,
        borderRadius: BorderRadius.circular(AppSpacing.cardRadius),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.cardPadding),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Row(
                      children: [
                        if (institutionColorHex != null &&
                            cardColorHex == null) ...[
                          Container(
                            width: 10,
                            height: 10,
                            decoration: BoxDecoration(
                              color: Color(institutionColorHex!),
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 7),
                        ],
                        Flexible(
                          child: Text(
                            title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTypography.itemTitle.copyWith(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: fgColor,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  GestureDetector(
                    onTap: onToggleVisibility,
                    behavior: HitTestBehavior.opaque,
                    child: Container(
                      width: 34,
                      height: 34,
                      decoration: BoxDecoration(
                        color: softBg,
                        shape: BoxShape.circle,
                      ),
                      alignment: Alignment.center,
                      child: Icon(
                        isVisible ? LucideIcons.eye : LucideIcons.eyeOff,
                        size: 17,
                        color: fgColor,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Text(
                  formattedBalance,
                  style: AppTypography.heroBalance.copyWith(color: fgColor),
                ),
              ),
              if (showActivityCue) ...[
                const SizedBox(height: 8),
                Row(
                  children: [
                    Icon(
                      LucideIcons.listFilter,
                      size: 14,
                      color: fgColor,
                    ),
                    const SizedBox(width: 6),
                    Flexible(
                      child: Text(
                        'Toque para ver a atividade recente',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.button(color: fgColor)
                            .copyWith(fontSize: 12),
                      ),
                    ),
                    const SizedBox(width: 4),
                    Icon(
                      LucideIcons.arrowRight,
                      size: 13,
                      color: fgColor,
                    ),
                  ],
                ),
              ],
              if (chipLabel != null) ...[
                const SizedBox(height: 14),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Expanded(
                      child: Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          GestureDetector(
                            onTap: onChipTap,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 8,
                              ),
                              decoration: ShapeDecoration(
                                color: softBg,
                                shape: const StadiumBorder(),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  if (chipIcon != null) ...[
                                    Icon(
                                      chipIcon,
                                      size: 14,
                                      color: fgColor,
                                    ),
                                    const SizedBox(width: 5),
                                  ],
                                  Text(
                                    chipLabel!,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: AppTypography.button(color: fgColor)
                                        .copyWith(fontSize: 12),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          if (secondaryChipLabel != null)
                            GestureDetector(
                              onTap: onSecondaryChipTap,
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 8,
                                ),
                                decoration: ShapeDecoration(
                                  color: softBg,
                                  shape: const StadiumBorder(),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    if (secondaryChipIcon != null) ...[
                                      Icon(
                                        secondaryChipIcon,
                                        size: 14,
                                        color: fgColor,
                                      ),
                                      const SizedBox(width: 5),
                                    ],
                                    Text(
                                      secondaryChipLabel!,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style:
                                          AppTypography.button(color: fgColor)
                                              .copyWith(fontSize: 12),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    SizedBox(
                      width: 54,
                      height: 40,
                      child: Stack(
                        alignment: Alignment.bottomRight,
                        children: [
                          Positioned(
                            left: 4,
                            bottom: 2,
                            child: Container(
                              width: 32,
                              height: 32,
                              decoration: BoxDecoration(
                                color: softBg,
                                shape: BoxShape.circle,
                              ),
                            ),
                          ),
                          Container(
                            width: 36,
                            height: 36,
                            decoration: BoxDecoration(
                              color: badgeCircleBg,
                              shape: BoxShape.circle,
                            ),
                            alignment: Alignment.center,
                            child: Icon(
                              LucideIcons.wallet,
                              size: 17,
                              color: badgeIconColor,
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
