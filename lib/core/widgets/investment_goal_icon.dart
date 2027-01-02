import 'package:flutter/material.dart';

/// Metadados dos ícones personalizados para metas de investimento,
/// gerados na estética da logo do aplicativo.
class GoalIconSpec {
  const GoalIconSpec({
    required this.key,
    required this.label,
    required this.assetPath,
  });

  final String key;
  final String label;
  final String assetPath;
}

const List<GoalIconSpec> investmentGoalIconSpecs = [
  GoalIconSpec(
    key: 'emergency',
    label: 'Reserva',
    assetPath: 'assets/goal_icons/emergency.png',
  ),
  GoalIconSpec(
    key: 'house',
    label: 'Imóvel',
    assetPath: 'assets/goal_icons/house.png',
  ),
  GoalIconSpec(
    key: 'car',
    label: 'Veículo',
    assetPath: 'assets/goal_icons/car.png',
  ),
  GoalIconSpec(
    key: 'travel',
    label: 'Viagem',
    assetPath: 'assets/goal_icons/travel.png',
  ),
  GoalIconSpec(
    key: 'retirement',
    label: 'Futuro',
    assetPath: 'assets/goal_icons/retirement.png',
  ),
  GoalIconSpec(
    key: 'education',
    label: 'Estudos',
    assetPath: 'assets/goal_icons/education.png',
  ),
  GoalIconSpec(
    key: 'tech',
    label: 'Tech',
    assetPath: 'assets/goal_icons/tech.png',
  ),
  GoalIconSpec(
    key: 'trophy',
    label: 'Objetivo',
    assetPath: 'assets/goal_icons/trophy.png',
  ),
];

GoalIconSpec goalIconSpecByKey(String key) {
  for (final spec in investmentGoalIconSpecs) {
    if (spec.key == key) return spec;
  }
  return investmentGoalIconSpecs.first;
}

/// Ícone personalizado para metas de investimento, inspirado na estética da logo
/// (contornos grossos #141414, roxo vibrante, verde-limão #B4F55A e rosa pastel).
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
    return SizedBox(
      width: size,
      height: size,
      child: Image.asset(
        spec.assetPath,
        width: size,
        height: size,
        fit: BoxFit.contain,
        cacheWidth: 256,
        filterQuality: FilterQuality.medium,
      ),
    );
  }
}
