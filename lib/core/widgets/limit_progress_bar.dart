import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_theme.dart';

class LimitProgressBar extends StatelessWidget {
  const LimitProgressBar({
    super.key,
    required this.progress,
    this.fillColor = AppColors.progressFill,
    this.trackColor = AppColors.progressTrack,
  });

  final double progress;
  final Color fillColor;
  final Color trackColor;

  @override
  Widget build(BuildContext context) {
    final clamped = progress.clamp(0.0, 1.0);

    return ClipRRect(
      borderRadius: BorderRadius.circular(AppSpacing.pillRadius),
      child: SizedBox(
        height: AppSpacing.progressHeight,
        width: double.infinity,
        child: ColoredBox(
          color: trackColor,
          child: Align(
            alignment: Alignment.centerLeft,
            child: FractionallySizedBox(
              widthFactor: clamped,
              child: Container(
                decoration: BoxDecoration(
                  color: fillColor,
                  borderRadius: BorderRadius.circular(AppSpacing.pillRadius),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
