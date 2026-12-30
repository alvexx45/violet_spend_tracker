import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../core/database/daos/categories_dao.dart';
import '../../core/database/providers/database_providers.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/app_typography.dart';
import '../../core/widgets/circular_icon_button.dart';
import '../../core/widgets/pill_action_button.dart';

class CategoriesManagerSheet extends ConsumerWidget {
  const CategoriesManagerSheet({super.key});

  static Future<void> show(BuildContext context) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => const CategoriesManagerSheet(),
    );
  }

  static Future<int?> showCreateCategoryDialog(
    BuildContext context,
    WidgetRef ref,
  ) async {
    final db = ref.read(appDatabaseProvider);
    final userCode = await ref.read(activeUserCodeProvider.future);
    final usedColors = await db.categoriesDao.getUsedColorHexes(userCode);
    final freeColors = CategoriesDao.availablePaletteHex
        .where((hex) => !usedColors.contains(hex))
        .toList();

    if (freeColors.isEmpty) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Limite de 15 categorias com cores únicas atingido.'),
          ),
        );
      }
      return null;
    }

    if (!context.mounted) return null;

    final nameController = TextEditingController();
    var selectedColorHex = freeColors.first;

    final result = await showDialog<({String name, int colorHex})>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: Text('Nova categoria', style: AppTypography.sectionTitle),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    TextField(
                      controller: nameController,
                      autofocus: true,
                      textCapitalization: TextCapitalization.sentences,
                      style: AppTypography.itemTitle,
                      decoration: const InputDecoration(
                        hintText: 'Ex.: Pets, Assinaturas, Viagem',
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Cor exclusiva da categoria',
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
                            width: 34,
                            height: 34,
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
                                    size: 16,
                                    color: Colors.white,
                                  )
                                : null,
                          ),
                        );
                      }).toList(),
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(dialogContext).pop(),
                  child: Text('Cancelar', style: AppTypography.sectionLink),
                ),
                PillActionButton(
                  label: 'Salvar',
                  onPressed: () {
                    final name = nameController.text.trim();
                    if (name.isNotEmpty) {
                      Navigator.of(dialogContext).pop(
                        (name: name, colorHex: selectedColorHex),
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
    nameController.dispose();

    if (result == null) return null;

    try {
      return await db.categoriesDao.createCategory(
        userCode: userCode,
        name: result.name,
        colorHex: result.colorHex,
      );
    } catch (error) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('$error')),
        );
      }
      return null;
    }
  }

  static Future<int?> showCreateSubcategoryDialog(
    BuildContext context,
    WidgetRef ref, {
    required int categoryCode,
    required String categoryName,
  }) async {
    final nameController = TextEditingController();
    final name = await showDialog<String>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text(
            'Nova subcategoria',
            style: AppTypography.sectionTitle,
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Em $categoryName', style: AppTypography.subtitle),
              const SizedBox(height: 10),
              TextField(
                controller: nameController,
                autofocus: true,
                textCapitalization: TextCapitalization.sentences,
                style: AppTypography.itemTitle,
                decoration: const InputDecoration(
                  hintText: 'Ex.: Delivery, Pedágio, Dentista',
                ),
                onSubmitted: (value) {
                  if (value.trim().isNotEmpty) {
                    Navigator.of(dialogContext).pop(value.trim());
                  }
                },
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: Text('Cancelar', style: AppTypography.sectionLink),
            ),
            PillActionButton(
              label: 'Adicionar',
              onPressed: () {
                final text = nameController.text.trim();
                if (text.isNotEmpty) {
                  Navigator.of(dialogContext).pop(text);
                }
              },
            ),
          ],
        );
      },
    );
    nameController.dispose();

    if (name == null || name.isEmpty) return null;

    try {
      final db = ref.read(appDatabaseProvider);
      return await db.categoriesDao.createSubcategory(
        categoryCode: categoryCode,
        name: name,
      );
    } catch (error) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Não foi possível adicionar: $error')),
        );
      }
      return null;
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final categoriesAsync = ref.watch(expenseCategoriesWithSubsProvider);

    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.85,
      maxChildSize: 0.95,
      minChildSize: 0.55,
      builder: (_, scrollController) {
        final categories = categoriesAsync.value ?? const [];
        final canAddMore =
            categories.length < CategoriesDao.maxCategoriesPerUser;

        return Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.screenMargin,
            16,
            AppSpacing.screenMargin,
            24,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Categorias de despesas',
                          style: AppTypography.sectionTitle),
                      Text(
                        '${categories.length} de ${CategoriesDao.maxCategoriesPerUser} categorias',
                        style: AppTypography.subtitle,
                      ),
                    ],
                  ),
                  CircularIconButton(
                    icon: LucideIcons.x,
                    onTap: () => Navigator.of(context).pop(),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              PillActionButton(
                label: canAddMore
                    ? 'Nova categoria (${categories.length}/15)'
                    : 'Limite de 15 categorias atingido',
                icon: LucideIcons.plus,
                backgroundColor:
                    canAddMore ? AppColors.inkBlack : AppColors.surfaceNeutral,
                foregroundColor: canAddMore
                    ? AppColors.textOnDark
                    : AppColors.textSecondary,
                onPressed: canAddMore
                    ? () => unawaited(showCreateCategoryDialog(context, ref))
                    : null,
              ),
              const SizedBox(height: 16),
              Expanded(
                child: ListView.separated(
                  controller: scrollController,
                  itemCount: categories.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 12),
                  itemBuilder: (context, index) {
                    final item = categories[index];
                    final cat = item.category;
                    final catColor = Color(cat.colorHex);

                    return Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: AppColors.surfaceNeutral,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Container(
                                width: 14,
                                height: 14,
                                decoration: BoxDecoration(
                                  color: catColor,
                                  shape: BoxShape.circle,
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  cat.name,
                                  style: AppTypography.itemTitle,
                                ),
                              ),
                              GestureDetector(
                                onTap: () => unawaited(
                                  showCreateSubcategoryDialog(
                                    context,
                                    ref,
                                    categoryCode: cat.code,
                                    categoryName: cat.name,
                                  ),
                                ),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 5,
                                  ),
                                  decoration: const ShapeDecoration(
                                    color: AppColors.background,
                                    shape: StadiumBorder(),
                                  ),
                                  child: Text(
                                    '+ Sub',
                                    style: AppTypography.button(
                                      color: AppColors.inkBlack,
                                    ).copyWith(fontSize: 12),
                                  ),
                                ),
                              ),
                              if (categories.length > 1) ...[
                                const SizedBox(width: 8),
                                GestureDetector(
                                  onTap: () async {
                                    final db = ref.read(appDatabaseProvider);
                                    await db.categoriesDao
                                        .deleteCategory(cat.code);
                                  },
                                  child: const Icon(
                                    LucideIcons.trash2,
                                    size: 16,
                                    color: AppColors.dangerText,
                                  ),
                                ),
                              ],
                            ],
                          ),
                          if (item.subcategories.isNotEmpty) ...[
                            const SizedBox(height: 10),
                            Wrap(
                              spacing: 6,
                              runSpacing: 6,
                              children: item.subcategories.map((sub) {
                                return Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 11,
                                    vertical: 6,
                                  ),
                                  decoration: const ShapeDecoration(
                                    color: AppColors.background,
                                    shape: StadiumBorder(),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Text(
                                        sub.name,
                                        style: AppTypography.subtitle.copyWith(
                                          color: AppColors.inkBlack,
                                          fontSize: 12.5,
                                        ),
                                      ),
                                      const SizedBox(width: 6),
                                      GestureDetector(
                                        onTap: () async {
                                          final db =
                                              ref.read(appDatabaseProvider);
                                          await db.categoriesDao
                                              .deleteSubcategory(sub.code);
                                        },
                                        child: const Icon(
                                          LucideIcons.x,
                                          size: 13,
                                          color: AppColors.textSecondary,
                                        ),
                                      ),
                                    ],
                                  ),
                                );
                              }).toList(),
                            ),
                          ],
                        ],
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
