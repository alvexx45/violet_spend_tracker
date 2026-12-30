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
    final controller = TextEditingController();
    final added = await showDialog<String>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text('Nova instituição', style: AppTypography.sectionTitle),
          content: TextField(
            controller: controller,
            autofocus: true,
            textCapitalization: TextCapitalization.words,
            style: AppTypography.itemTitle,
            decoration: const InputDecoration(
              hintText: 'Ex.: Banco Safra, Nomad, Rico',
            ),
            onSubmitted: (value) {
              if (value.trim().isNotEmpty) {
                Navigator.of(dialogContext).pop(value.trim());
              }
            },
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
                  Navigator.of(dialogContext).pop(text);
                }
              },
            ),
          ],
        );
      },
    );
    controller.dispose();

    if (added != null && added.isNotEmpty) {
      final db = ref.read(appDatabaseProvider);
      final userCode = await ref.read(activeUserCodeProvider.future);
      await db.institutionsDao.addInstitution(userCode: userCode, name: added);
      onSelected(added);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final institutionsAsync = ref.watch(userInstitutionsProvider);
    final saved = institutionsAsync.value ?? const [];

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
                  child: Text(
                    name,
                    style: AppTypography.button(color: AppColors.inkBlack),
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
