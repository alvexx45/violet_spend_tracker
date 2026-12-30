import 'package:flutter/material.dart';

abstract final class AppColors {
  static const Color background = Color(0xFFFFFFFF);
  static const Color surfaceNeutral = Color(0xFFF5F6F8);
  static const Color accentLime = Color(0xFFB4F55A);
  static const Color accentLimeSoft = Color(0xFFD7FA9E);
  static const Color inkBlack = Color(0xFF141414);
  static const Color textSecondary = Color(0xFF5E626B);
  static const Color textOnDark = Color(0xFFFFFFFF);

  static const Color pastelPink = Color(0xFFFCECF3);
  static const Color progressFill = Color(0xFFC8286B);
  static const Color progressTrack = Color(0xFFEBD2DF);

  static const Color pastelBlue = Color(0xFFEEF4FA);

  static const Color incomeBadgeBg = Color(0xFFEBF9DC);
  static const Color incomeBadgeIcon = Color(0xFF55A630);

  static const Color expenseBadgeBg = Color(0xFFE8F3FC);
  static const Color expenseBadgeIcon = Color(0xFF3B82C4);

  static const Color dangerBg = Color(0xFFFEECEE);
  static const Color dangerText = Color(0xFFC81E3A);

  /// Paleta flat de apoio para fatias do gráfico de investimentos (`fl_chart`).
  static const List<Color> chartPalette = [
    inkBlack,
    accentLime,
    progressFill,
    expenseBadgeIcon,
    incomeBadgeIcon,
    Color(0xFF7B61FF),
  ];
}
