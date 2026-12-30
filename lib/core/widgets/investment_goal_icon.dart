import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// Metadados dos ícones personalizados para metas de investimento.
class GoalIconSpec {
  const GoalIconSpec({
    required this.key,
    required this.label,
    required this.bgColor,
    required this.fgColor,
    required this.accentColor,
  });

  final String key;
  final String label;
  final Color bgColor;
  final Color fgColor;
  final Color accentColor;
}

const List<GoalIconSpec> investmentGoalIconSpecs = [
  GoalIconSpec(
    key: 'emergency',
    label: 'Reserva',
    bgColor: AppColors.accentLimeSoft,
    fgColor: AppColors.inkBlack,
    accentColor: AppColors.accentLime,
  ),
  GoalIconSpec(
    key: 'house',
    label: 'Imóvel',
    bgColor: AppColors.pastelPink,
    fgColor: AppColors.inkBlack,
    accentColor: AppColors.progressFill,
  ),
  GoalIconSpec(
    key: 'car',
    label: 'Veículo',
    bgColor: AppColors.pastelBlue,
    fgColor: AppColors.inkBlack,
    accentColor: Color(0xFF1565C0),
  ),
  GoalIconSpec(
    key: 'travel',
    label: 'Viagem',
    bgColor: Color(0xFFE8F3FC),
    fgColor: AppColors.inkBlack,
    accentColor: Color(0xFF00838F),
  ),
  GoalIconSpec(
    key: 'retirement',
    label: 'Futuro',
    bgColor: AppColors.accentLime,
    fgColor: AppColors.inkBlack,
    accentColor: AppColors.background,
  ),
  GoalIconSpec(
    key: 'education',
    label: 'Estudos',
    bgColor: Color(0xFFF5F6F8),
    fgColor: AppColors.inkBlack,
    accentColor: AppColors.progressFill,
  ),
  GoalIconSpec(
    key: 'tech',
    label: 'Tech',
    bgColor: Color(0xFFEEF4FA),
    fgColor: AppColors.inkBlack,
    accentColor: Color(0xFF283593),
  ),
  GoalIconSpec(
    key: 'trophy',
    label: 'Objetivo',
    bgColor: AppColors.pastelPink,
    fgColor: AppColors.inkBlack,
    accentColor: AppColors.accentLime,
  ),
];

GoalIconSpec goalIconSpecByKey(String key) {
  for (final spec in investmentGoalIconSpecs) {
    if (spec.key == key) return spec;
  }
  return investmentGoalIconSpecs.first;
}

/// Ícone flat vetorial personalizado seguindo o design system do app
/// (cantos arredondados, blocos chapados e zero sombras).
class InvestmentGoalIcon extends StatelessWidget {
  const InvestmentGoalIcon({
    super.key,
    required this.iconKey,
    this.size = 44,
  });

  final String iconKey;
  final double size;

  @override
  Widget build(BuildContext context) {
    final spec = goalIconSpecByKey(iconKey);
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: spec.bgColor,
        borderRadius: BorderRadius.circular(size * 0.32),
      ),
      alignment: Alignment.center,
      child: CustomPaint(
        size: Size.square(size * 0.56),
        painter: _GoalIconPainter(
          iconKey: spec.key,
          fgColor: spec.fgColor,
          accentColor: spec.accentColor,
        ),
      ),
    );
  }
}

class _GoalIconPainter extends CustomPainter {
  const _GoalIconPainter({
    required this.iconKey,
    required this.fgColor,
    required this.accentColor,
  });

  final String iconKey;
  final Color fgColor;
  final Color accentColor;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final fg = Paint()
      ..color = fgColor
      ..style = PaintingStyle.fill;
    final accent = Paint()
      ..color = accentColor
      ..style = PaintingStyle.fill;

    switch (iconKey) {
      case 'emergency':
        final shield = Path()
          ..moveTo(w * 0.5, h * 0.06)
          ..lineTo(w * 0.9, h * 0.22)
          ..lineTo(w * 0.9, h * 0.52)
          ..quadraticBezierTo(w * 0.88, h * 0.82, w * 0.5, h * 0.95)
          ..quadraticBezierTo(w * 0.12, h * 0.82, w * 0.1, h * 0.52)
          ..lineTo(w * 0.1, h * 0.22)
          ..close();
        canvas.drawPath(shield, fg);
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromCenter(
              center: Offset(w * 0.5, h * 0.49),
              width: w * 0.18,
              height: h * 0.42,
            ),
            Radius.circular(w * 0.05),
          ),
          accent,
        );
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromCenter(
              center: Offset(w * 0.5, h * 0.49),
              width: w * 0.42,
              height: h * 0.18,
            ),
            Radius.circular(w * 0.05),
          ),
          accent,
        );
      case 'house':
        final roof = Path()
          ..moveTo(w * 0.5, h * 0.1)
          ..lineTo(w * 0.94, h * 0.48)
          ..lineTo(w * 0.06, h * 0.48)
          ..close();
        canvas.drawPath(roof, accent);
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(w * 0.18, h * 0.45, w * 0.64, h * 0.45),
            Radius.circular(w * 0.08),
          ),
          fg,
        );
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(w * 0.41, h * 0.63, w * 0.18, h * 0.27),
            Radius.circular(w * 0.05),
          ),
          accent,
        );
      case 'car':
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(w * 0.16, h * 0.26, w * 0.68, h * 0.34),
            Radius.circular(w * 0.14),
          ),
          accent,
        );
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(w * 0.06, h * 0.45, w * 0.88, h * 0.32),
            Radius.circular(w * 0.12),
          ),
          fg,
        );
        canvas.drawCircle(Offset(w * 0.28, h * 0.78), w * 0.13, fg);
        canvas.drawCircle(Offset(w * 0.72, h * 0.78), w * 0.13, fg);
        canvas.drawCircle(Offset(w * 0.28, h * 0.78), w * 0.055, accent);
        canvas.drawCircle(Offset(w * 0.72, h * 0.78), w * 0.055, accent);
      case 'travel':
        final plane = Path()
          ..moveTo(w * 0.12, h * 0.56)
          ..lineTo(w * 0.88, h * 0.18)
          ..lineTo(w * 0.66, h * 0.86)
          ..lineTo(w * 0.48, h * 0.6)
          ..close();
        canvas.drawPath(plane, fg);
        final wing = Path()
          ..moveTo(w * 0.48, h * 0.6)
          ..lineTo(w * 0.88, h * 0.18)
          ..lineTo(w * 0.52, h * 0.48)
          ..close();
        canvas.drawPath(wing, accent);
      case 'retirement':
        canvas.drawArc(
          Rect.fromCenter(
            center: Offset(w * 0.5, h * 0.64),
            width: w * 0.58,
            height: h * 0.58,
          ),
          3.14159,
          3.14159,
          true,
          accent,
        );
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(w * 0.08, h * 0.64, w * 0.84, h * 0.11),
            Radius.circular(w * 0.06),
          ),
          fg,
        );
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(w * 0.22, h * 0.8, w * 0.56, h * 0.1),
            Radius.circular(w * 0.05),
          ),
          fg,
        );
      case 'education':
        final cap = Path()
          ..moveTo(w * 0.5, h * 0.18)
          ..lineTo(w * 0.96, h * 0.4)
          ..lineTo(w * 0.5, h * 0.6)
          ..lineTo(w * 0.04, h * 0.4)
          ..close();
        canvas.drawPath(cap, fg);
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(w * 0.25, h * 0.52, w * 0.5, h * 0.24),
            Radius.circular(w * 0.08),
          ),
          accent,
        );
        canvas.drawCircle(Offset(w * 0.9, h * 0.66), w * 0.07, accent);
        canvas.drawRect(
          Rect.fromLTWH(w * 0.88, h * 0.4, w * 0.04, h * 0.24),
          fg,
        );
      case 'tech':
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(w * 0.12, h * 0.18, w * 0.76, h * 0.52),
            Radius.circular(w * 0.1),
          ),
          fg,
        );
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(w * 0.2, h * 0.26, w * 0.6, h * 0.36),
            Radius.circular(w * 0.05),
          ),
          accent,
        );
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(w * 0.04, h * 0.74, w * 0.92, h * 0.12),
            Radius.circular(w * 0.06),
          ),
          fg,
        );
      case 'trophy':
      default:
        canvas.drawRRect(
          RRect.fromRectAndCorners(
            Rect.fromLTWH(w * 0.22, h * 0.12, w * 0.56, h * 0.48),
            topLeft: Radius.circular(w * 0.06),
            topRight: Radius.circular(w * 0.06),
            bottomLeft: Radius.circular(w * 0.28),
            bottomRight: Radius.circular(w * 0.28),
          ),
          fg,
        );
        canvas.drawRect(
          Rect.fromLTWH(w * 0.44, h * 0.56, w * 0.12, h * 0.2),
          fg,
        );
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(w * 0.26, h * 0.74, w * 0.48, h * 0.14),
            Radius.circular(w * 0.06),
          ),
          accent,
        );
        canvas.drawCircle(Offset(w * 0.5, h * 0.34), w * 0.1, accent);
    }
  }

  @override
  bool shouldRepaint(covariant _GoalIconPainter oldDelegate) {
    return oldDelegate.iconKey != iconKey ||
        oldDelegate.fgColor != fgColor ||
        oldDelegate.accentColor != accentColor;
  }
}
