import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../database/enums.dart';
import '../database/models/financial_models.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';
import '../theme/app_typography.dart';
import '../utils/currency_formatter.dart';
import '../utils/date_formatter.dart';

class ActivityListTile extends StatelessWidget {
  const ActivityListTile({
    super.key,
    required this.item,
    this.onTap,
    this.hideAmount = false,
  });

  final RecentActivityItem item;
  final VoidCallback? onTap;
  final bool hideAmount;

  @override
  Widget build(BuildContext context) {
    final isEntry = item.isEntry;
    final customColor =
        item.categoryColorHex != null ? Color(item.categoryColorHex!) : null;

    final badgeBg = customColor != null
        ? customColor.withValues(alpha: 0.16)
        : (isEntry ? AppColors.incomeBadgeBg : AppColors.expenseBadgeBg);
    final badgeIconColor = customColor ??
        (isEntry ? AppColors.incomeBadgeIcon : AppColors.expenseBadgeIcon);

    final iconData = switch (item.kind) {
      ActivityKind.income => LucideIcons.arrowDownLeft,
      ActivityKind.investment => LucideIcons.trendingUp,
      ActivityKind.expense => item.paymentMethod == PaymentMethod.creditCard
          ? LucideIcons.creditCard
          : LucideIcons.arrowUpRight,
    };

    final relativeDate = DateFormatter.formatRelativeDateTime(item.date);
    final formattedValue = hideAmount
        ? 'R\$ ••••'
        : CurrencyFormatter.formatCents(item.signedCents, signed: true);

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Row(
          children: [
            Container(
              width: AppSpacing.circleSize,
              height: AppSpacing.circleSize,
              decoration: BoxDecoration(
                color: badgeBg,
                shape: BoxShape.circle,
              ),
              alignment: Alignment.center,
              child: Icon(
                iconData,
                size: 19,
                color: badgeIconColor,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.itemTitle,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${item.subtitle} • $relativeDate',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.subtitle,
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Text(
              formattedValue,
              style: AppTypography.itemAmount.copyWith(
                color: isEntry ? AppColors.incomeBadgeIcon : AppColors.inkBlack,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
