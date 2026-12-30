import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'app_colors.dart';

abstract final class AppTypography {
  static const List<FontFeature> tabularFigures = [
    FontFeature.tabularFigures(),
  ];

  /// Saudação no topo: 20sp, w600, #141414
  static TextStyle get greeting => GoogleFonts.plusJakartaSans(
        fontSize: 20,
        fontWeight: FontWeight.w600,
        color: AppColors.inkBlack,
        height: 1.25,
      );

  /// Valor principal de saldo (Hero): 40sp, w700, letterSpacing -0.5, #141414
  static TextStyle get heroBalance => GoogleFonts.plusJakartaSans(
        fontSize: 40,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.5,
        color: AppColors.inkBlack,
        fontFeatures: tabularFigures,
        height: 1.15,
      );

  /// Destaque numérico secundário para cards de fatura e investimentos
  static TextStyle get cardMetric => GoogleFonts.plusJakartaSans(
        fontSize: 26,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.3,
        color: AppColors.inkBlack,
        fontFeatures: tabularFigures,
        height: 1.2,
      );

  /// Título de seção: 18sp, w700, #141414
  static TextStyle get sectionTitle => GoogleFonts.plusJakartaSans(
        fontSize: 18,
        fontWeight: FontWeight.w700,
        color: AppColors.inkBlack,
        height: 1.3,
      );

  /// Link de ação da seção ("Ver tudo"): 13sp, w600, #141414
  static TextStyle get sectionLink => GoogleFonts.plusJakartaSans(
        fontSize: 13,
        fontWeight: FontWeight.w600,
        color: AppColors.inkBlack,
        height: 1.3,
      );

  /// Título de card ou item de lista: 15sp, w600, #141414
  static TextStyle get itemTitle => GoogleFonts.plusJakartaSans(
        fontSize: 15,
        fontWeight: FontWeight.w600,
        color: AppColors.inkBlack,
        height: 1.3,
      );

  /// Valor monetário em linha de lista: 15sp, w700, tabularFigures
  static TextStyle get itemAmount => GoogleFonts.plusJakartaSans(
        fontSize: 15,
        fontWeight: FontWeight.w700,
        color: AppColors.inkBlack,
        fontFeatures: tabularFigures,
        height: 1.3,
      );

  /// Subtítulo, data ou rótulo de campo: 13sp, w400, #5E626B
  static TextStyle get subtitle => GoogleFonts.plusJakartaSans(
        fontSize: 13,
        fontWeight: FontWeight.w400,
        color: AppColors.textSecondary,
        height: 1.35,
      );

  /// Subtítulo com números tabulares (ex.: "R$ X de R$ Y")
  static TextStyle get subtitleTabular => GoogleFonts.plusJakartaSans(
        fontSize: 13,
        fontWeight: FontWeight.w500,
        color: AppColors.textSecondary,
        fontFeatures: tabularFigures,
        height: 1.35,
      );

  /// Texto de botão e navegação: 13sp, w600
  static TextStyle button({Color color = AppColors.textOnDark}) =>
      GoogleFonts.plusJakartaSans(
        fontSize: 13,
        fontWeight: FontWeight.w600,
        color: color,
        height: 1.2,
      );

  static TextTheme get textTheme =>
      GoogleFonts.plusJakartaSansTextTheme().copyWith(
        headlineLarge: heroBalance,
        headlineSmall: greeting,
        titleLarge: sectionTitle,
        titleMedium: itemTitle,
        bodyMedium: itemTitle.copyWith(fontWeight: FontWeight.w400),
        bodySmall: subtitle,
        labelLarge: button(color: AppColors.inkBlack),
      );
}
