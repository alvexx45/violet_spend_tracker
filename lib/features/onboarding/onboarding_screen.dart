import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../core/database/app_database.dart';
import '../../core/database/daos/institutions_dao.dart';
import '../../core/database/providers/database_providers.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/app_typography.dart';
import '../../core/widgets/pill_action_button.dart';

class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({
    super.key,
    required this.user,
  });

  final User user;

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  late final TextEditingController _nameController;
  final Set<String> _selectedInstitutions = {'Nubank', 'Itaú'};
  final List<String> _customInstitutions = [];
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(
      text: widget.user.name == 'Usuário' ? '' : widget.user.name,
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _addCustomInstitution() async {
    final controller = TextEditingController();
    final added = await showDialog<String>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text('Outra instituição', style: AppTypography.sectionTitle),
          content: TextField(
            controller: controller,
            autofocus: true,
            textCapitalization: TextCapitalization.words,
            style: AppTypography.itemTitle,
            decoration: const InputDecoration(
              hintText: 'Nome do banco ou corretora',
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
              label: 'Adicionar',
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
    Future<void>.delayed(
      const Duration(milliseconds: 400),
      controller.dispose,
    );

    if (added != null && added.isNotEmpty) {
      setState(() {
        if (!_customInstitutions.contains(added) &&
            !InstitutionsDao.popularBrazilianInstitutions.contains(added)) {
          _customInstitutions.add(added);
        }
        _selectedInstitutions.add(added);
      });
    }
  }

  Future<void> _finish() async {
    final name = _nameController.text.trim();
    if (name.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Digite seu nome para continuar.')),
      );
      return;
    }

    setState(() => _isSaving = true);
    try {
      final db = ref.read(appDatabaseProvider);
      await db.categoriesDao.seedDefaultCategoriesIfEmpty(widget.user.code);
      if (_selectedInstitutions.isNotEmpty) {
        await db.institutionsDao.saveSelectedInstitutions(
          userCode: widget.user.code,
          names: _selectedInstitutions,
        );
      }
      await db.usersDao.completeOnboarding(
        userCode: widget.user.code,
        name: name,
      );
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final allOptions = [
      ...InstitutionsDao.popularBrazilianInstitutions,
      ..._customInstitutions,
    ];

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.screenMargin,
            24,
            AppSpacing.screenMargin,
            32,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    decoration: const BoxDecoration(
                      color: AppColors.accentLime,
                      shape: BoxShape.circle,
                    ),
                    alignment: Alignment.center,
                    child: const Icon(
                      LucideIcons.wallet,
                      size: 22,
                      color: AppColors.inkBlack,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Bem-vindo ao Violet Finance Tracker',
                            style: AppTypography.greeting),
                        Text(
                          '100% offline e sob seu controle.',
                          style: AppTypography.subtitle,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 28),
              Text('Como devemos te chamar?', style: AppTypography.sectionTitle),
              const SizedBox(height: 6),
              Text(
                'Seu nome aparece apenas na saudação inicial.',
                style: AppTypography.subtitle,
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _nameController,
                textCapitalization: TextCapitalization.words,
                style: AppTypography.itemTitle,
                decoration: const InputDecoration(
                  hintText: 'Seu primeiro nome',
                ),
              ),
              const SizedBox(height: 28),
              Text(
                'Quais bancos e corretoras você usa?',
                style: AppTypography.sectionTitle,
              ),
              const SizedBox(height: 6),
              Text(
                'Selecione as instituições que você utiliza para simplificar o cadastro de receitas, cartões e investimentos. Você pode adicionar outras depois.',
                style: AppTypography.subtitle,
              ),
              const SizedBox(height: 16),
              Wrap(
                spacing: 8,
                runSpacing: 10,
                children: [
                  ...allOptions.map((name) {
                    final selected = _selectedInstitutions.contains(name);
                    return GestureDetector(
                      onTap: () {
                        setState(() {
                          if (selected) {
                            _selectedInstitutions.remove(name);
                          } else {
                            _selectedInstitutions.add(name);
                          }
                        });
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 15,
                          vertical: 10,
                        ),
                        decoration: ShapeDecoration(
                          color: selected
                              ? AppColors.accentLime
                              : AppColors.surfaceNeutral,
                          shape: const StadiumBorder(),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            if (selected) ...[
                              const Icon(
                                LucideIcons.check,
                                size: 15,
                                color: AppColors.inkBlack,
                              ),
                              const SizedBox(width: 6),
                            ],
                            Text(
                              name,
                              style: AppTypography.button(
                                color: AppColors.inkBlack,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }),
                  GestureDetector(
                    onTap: _addCustomInstitution,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 15,
                        vertical: 10,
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
                            size: 15,
                            color: AppColors.textOnDark,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            'Outros',
                            style: AppTypography.button(
                              color: AppColors.textOnDark,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 32),
              PillActionButton(
                label: 'Começar',
                icon: LucideIcons.arrowRight,
                isLoading: _isSaving,
                onPressed: _finish,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
