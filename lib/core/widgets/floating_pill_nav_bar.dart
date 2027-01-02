import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../theme/app_colors.dart';
import '../theme/app_theme.dart';

/// Barra de navegação inferior flutuante para dispositivos móveis.
/// Exibe somente os ícones das seções, mantendo rótulos em tooltips de acessibilidade.
class FloatingPillNavBar extends StatelessWidget {
  const FloatingPillNavBar({
    super.key,
    required this.currentIndex,
    required this.onSelected,
  });

  final int currentIndex;
  final ValueChanged<int> onSelected;

  static const List<({IconData icon, String label})> _items = [
    (icon: LucideIcons.house, label: 'Início'),
    (icon: LucideIcons.creditCard, label: 'Crédito'),
    (icon: LucideIcons.folderKanban, label: 'Coleções'),
    (icon: LucideIcons.trendingUp, label: 'Investimentos'),
  ];

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.bottomNavHorizontal,
          0,
          AppSpacing.bottomNavHorizontal,
          AppSpacing.bottomNavBottom,
        ),
        child: Container(
          padding: const EdgeInsets.all(6),
          decoration: const ShapeDecoration(
            color: AppColors.inkBlack,
            shape: StadiumBorder(),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: List.generate(_items.length, (index) {
              final item = _items[index];
              final isSelected = index == currentIndex;

              return Tooltip(
                message: item.label,
                child: GestureDetector(
                  onTap: () => onSelected(index),
                  behavior: HitTestBehavior.opaque,
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
                    curve: Curves.easeOutCubic,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 12,
                    ),
                    decoration: ShapeDecoration(
                      color: isSelected
                          ? AppColors.accentLime
                          : Colors.transparent,
                      shape: const StadiumBorder(),
                    ),
                    child: Icon(
                      item.icon,
                      size: 20,
                      color: isSelected
                          ? AppColors.inkBlack
                          : AppColors.textOnDark,
                    ),
                  ),
                ),
              );
            }),
          ),
        ),
      ),
    );
  }
}
