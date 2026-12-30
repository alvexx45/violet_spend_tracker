import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../database/daos/institutions_dao.dart';
import '../database/providers/database_providers.dart';
import '../theme/app_colors.dart';
import '../theme/app_typography.dart';
import 'pill_action_button.dart';

/// Seletor reutilizável de instituição financeira com opção "Outros"
/// para cadastrar uma nova instituição a qualquer momento.
class InstitutionPicker extends ConsumerWidget {
  const InstitutionPicker({
    super.key,
    required this.selectedName,
    required this.onSelected,
    this.label = 'Instituição financeira',
  });

  final String selectedName;
  final ValueChanged<String> onSelected;
  final String label;

  Future<void> _showAddInstitutionDialog(
    BuildContext context,
    WidgetRef ref,
  ) async {
    final db = ref.read(appDatabaseProvider);
    final userCode = await ref.read(activeUserCodeProvider.future);
    final usedColors = await db.institutionsDao.getUsedColorHexes(userCode);
    final freeColors = InstitutionsDao.institutionPaletteHex
        .where((hex) => !usedColors.contains(hex))
        .toList();

    if (!context.mounted) return;

    final controller = TextEditingController();
    var selectedColorHex = freeColors.isNotEmpty
        ? freeColors.first
        : InstitutionsDao.institutionPaletteHex.first;

    final added = await showDialog<({String name, int colorHex})>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: Text('Nova instituição', style: AppTypography.sectionTitle),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    TextField(
                      controller: controller,
                      autofocus: true,
                      textCapitalization: TextCapitalization.words,
                      style: AppTypography.itemTitle,
                      decoration: const InputDecoration(
                        hintText: 'Ex.: Banco Safra, Nomad, Rico',
                      ),
                    ),
                    if (freeColors.isNotEmpty) ...[
                      const SizedBox(height: 16),
                      Text(
                        'Cor exclusiva da instituição',
                        style: AppTypography.subtitle,
                      ),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 10,
                        runSpacing: 10,
                        children: freeColors.map((hex) {
                          final isSelected = selectedColorHex == hex;
                          return GestureDetector(
                            onTap: () =>
                                setDialogState(() => selectedColorHex = hex),
                            child: Container(
                              width: 32,
                              height: 32,
                              decoration: BoxDecoration(
                                color: Color(hex),
                                shape: BoxShape.circle,
                                border: isSelected
                                    ? Border.all(
                                        color: AppColors.inkBlack,
                                        width: 3,
                                      )
                                    : null,
                              ),
                              alignment: Alignment.center,
                              child: isSelected
                                  ? const Icon(
                                      LucideIcons.check,
                                      size: 15,
                                      color: Colors.white,
                                    )
                                  : null,
                            ),
                          );
                        }).toList(),
                      ),
                    ],
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(dialogContext).pop(),
                  child: Text('Cancelar', style: AppTypography.sectionLink),
                ),
                PillActionButton(
                  label: 'Cadastrar',
                  onPressed: () {
                    final text = controller.text.trim();
                    if (text.isNotEmpty) {
                      Navigator.of(dialogContext).pop(
                        (name: text, colorHex: selectedColorHex),
                      );
                    }
                  },
                ),
              ],
            );
          },
        );
      },
    );
    Future<void>.delayed(
      const Duration(milliseconds: 400),
      controller.dispose,
    );

    if (added != null && added.name.isNotEmpty) {
      await db.institutionsDao.addInstitution(
        userCode: userCode,
        name: added.name,
        colorHex: added.colorHex,
      );
      onSelected(added.name);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final institutionsAsync = ref.watch(userInstitutionsProvider);
    final saved = institutionsAsync.value ?? const [];

    final savedMap = {
      for (final inst in saved) inst.name.toLowerCase(): inst.colorHex,
    };

    final options = saved.isNotEmpty
        ? saved.map((e) => e.name).toList()
        : InstitutionsDao.popularBrazilianInstitutions.take(6).toList();

    if (selectedName.trim().isNotEmpty && !options.contains(selectedName.trim())) {
      options.insert(0, selectedName.trim());
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: AppTypography.subtitle),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            ...options.map((name) {
              final isSelected =
                  selectedName.trim().toLowerCase() == name.toLowerCase();
              final dotHex = savedMap[name.toLowerCase()];
              return GestureDetector(
                onTap: () => onSelected(name),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 9,
                  ),
                  decoration: ShapeDecoration(
                    color: isSelected
                        ? AppColors.accentLime
                        : AppColors.surfaceNeutral,
                    shape: const StadiumBorder(),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (dotHex != null) ...[
                        Container(
                          width: 8,
                          height: 8,
                          decoration: BoxDecoration(
                            color: Color(dotHex),
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 6),
                      ],
                      Text(
                        name,
                        style: AppTypography.button(color: AppColors.inkBlack),
                      ),
                    ],
                  ),
                ),
              );
            }),
            GestureDetector(
              onTap: () => _showAddInstitutionDialog(context, ref),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 9,
                ),
                decoration: const ShapeDecoration(
                  color: AppColors.inkBlack,
                  shape: StadiumBorder(),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      LucideIcons.plus,
                      size: 14,
                      color: AppColors.textOnDark,
                    ),
                    const SizedBox(width: 5),
                    Text(
                      'Outros',
                      style: AppTypography.button(color: AppColors.textOnDark),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
