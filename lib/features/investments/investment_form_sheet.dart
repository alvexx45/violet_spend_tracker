import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../core/database/app_database.dart';
import '../../core/database/daos/investments_dao.dart';
import '../../core/database/providers/database_providers.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/app_typography.dart';
import '../../core/utils/currency_formatter.dart';
import '../../core/utils/date_formatter.dart';
import '../../core/widgets/circular_icon_button.dart';
import '../../core/widgets/institution_picker.dart';
import '../../core/widgets/pill_action_button.dart';

class InvestmentFormSheet extends ConsumerStatefulWidget {
  const InvestmentFormSheet({
    super.key,
    this.existingInvestment,
  });

  final Investment? existingInvestment;

  static Future<void> show(
    BuildContext context, {
    Investment? existingInvestment,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => InvestmentFormSheet(
        existingInvestment: existingInvestment,
      ),
    );
  }

  @override
  ConsumerState<InvestmentFormSheet> createState() =>
      _InvestmentFormSheetState();
}

class _InvestmentFormSheetState extends ConsumerState<InvestmentFormSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _amountController;
  late String _selectedCategoryName;
  late String _selectedInstitution;
  late String _selectedSourceInstitution;
  late DateTime _selectedDate;
  bool _isSaving = false;

  bool get _isEditing => widget.existingInvestment != null;

  @override
  void initState() {
    super.initState();
    final inv = widget.existingInvestment;
    _amountController = TextEditingController(
      text: inv != null ? CurrencyFormatter.formatCents(inv.valueCents) : '',
    );
    _selectedCategoryName = inv?.type ?? 'Tesouro Direto';
    _selectedInstitution = inv?.institution ?? '';
    _selectedSourceInstitution = inv?.sourceInstitution ?? '';
    _selectedDate = inv?.date ?? DateTime.now();
  }

  @override
  void dispose() {
    _amountController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
      locale: const Locale('pt', 'BR'),
    );
    if (picked != null) {
      setState(() => _selectedDate = picked);
    }
  }

  Future<void> _showCreateCategoryDialog(
    List<InvestmentCategory> existingCategories,
  ) async {
    final usedColors = existingCategories.map((c) => c.colorHex).toSet();
    final freeColors = InvestmentsDao.investmentPaletteHex
        .where((hex) => !usedColors.contains(hex))
        .toList();

    if (freeColors.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Todas as cores exclusivas de categorias já estão em uso.'),
        ),
      );
      return;
    }

    final nameController = TextEditingController();
    final autoColor = freeColors.first;

    final createdName = await showDialog<String>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text(
            'Nova categoria de investimento',
            style: AppTypography.sectionTitle,
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextField(
                controller: nameController,
                autofocus: true,
                textCapitalization: TextCapitalization.words,
                style: AppTypography.itemTitle,
                decoration: const InputDecoration(
                  hintText: 'Ex.: Previdência, ETF Internacional',
                ),
                onSubmitted: (value) {
                  if (value.trim().isNotEmpty) {
                    Navigator.of(dialogContext).pop(value.trim());
                  }
                },
              ),
              const SizedBox(height: 10),
              Text(
                'A cor será gerada automaticamente pelo aplicativo.',
                style: AppTypography.subtitle.copyWith(fontSize: 12),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: Text('Cancelar', style: AppTypography.sectionLink),
            ),
            PillActionButton(
              label: 'Cadastrar',
              onPressed: () {
                final name = nameController.text.trim();
                if (name.isNotEmpty) {
                  Navigator.of(dialogContext).pop(name);
                }
              },
            ),
          ],
        );
      },
    );
    Future<void>.delayed(
      const Duration(milliseconds: 400),
      nameController.dispose,
    );

    if (createdName != null && createdName.isNotEmpty) {
      final db = ref.read(appDatabaseProvider);
      final userCode = await ref.read(activeUserCodeProvider.future);
      try {
        await db.investmentsDao.createCategory(
          userCode: userCode,
          name: createdName,
          colorHex: autoColor,
        );
        if (mounted) {
          setState(() => _selectedCategoryName = createdName);
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Não foi possível criar a categoria: $e')),
          );
        }
      }
    }
  }

  Future<void> _handleDelete() async {
    final inv = widget.existingInvestment;
    if (inv == null) return;

    setState(() => _isSaving = true);
    try {
      final db = ref.read(appDatabaseProvider);
      await db.investmentsDao.deleteInvestment(inv.code);
      if (mounted) {
        Navigator.of(context).pop();
      }
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  Future<void> _handleSubmit() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final valueCents =
        CurrencyFormatter.parseDigitsToCents(_amountController.text);
    if (valueCents <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Informe um valor maior que R\$ 0,00.')),
      );
      return;
    }

    if (_selectedSourceInstitution.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Selecione a instituição de onde saiu o dinheiro.'),
        ),
      );
      return;
    }

    if (_selectedInstitution.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Selecione ou cadastre a corretora ou banco de destino.'),
        ),
      );
      return;
    }

    setState(() => _isSaving = true);
    try {
      final db = ref.read(appDatabaseProvider);
      final userCode = await ref.read(activeUserCodeProvider.future);
      if (_isEditing) {
        await db.investmentsDao.updateInvestment(
          code: widget.existingInvestment!.code,
          userCode: userCode,
          type: _selectedCategoryName,
          valueCents: valueCents,
          institution: _selectedInstitution,
          sourceInstitution: _selectedSourceInstitution,
          date: _selectedDate,
        );
      } else {
        await db.investmentsDao.addInvestment(
          userCode: userCode,
          type: _selectedCategoryName,
          valueCents: valueCents,
          institution: _selectedInstitution,
          sourceInstitution: _selectedSourceInstitution,
          date: _selectedDate,
        );
      }
      if (mounted) {
        Navigator.of(context).pop();
      }
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Falha ao salvar aporte: $error')),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final categoriesAsync = ref.watch(investmentCategoriesProvider);
    final categories = categoriesAsync.value ?? const <InvestmentCategory>[];

    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.screenMargin,
          16,
          AppSpacing.screenMargin,
          28,
        ),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppColors.surfaceNeutral,
                    borderRadius: BorderRadius.circular(99),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    _isEditing ? 'Editar aporte' : 'Novo aporte',
                    style: AppTypography.sectionTitle,
                  ),
                  Row(
                    children: [
                      if (_isEditing) ...[
                        CircularIconButton(
                          icon: LucideIcons.trash2,
                          backgroundColor: AppColors.dangerBg,
                          iconColor: AppColors.dangerText,
                          tooltip: 'Excluir aporte',
                          onTap: _handleDelete,
                        ),
                        const SizedBox(width: 8),
                      ],
                      CircularIconButton(
                        icon: LucideIcons.x,
                        onTap: () => Navigator.of(context).pop(),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 20),
              Text('Valor do aporte', style: AppTypography.subtitle),
              const SizedBox(height: 8),
              TextFormField(
                controller: _amountController,
                keyboardType: TextInputType.number,
                inputFormatters: const [BrlCentInputFormatter()],
                autofocus: !_isEditing,
                style: AppTypography.cardMetric,
                decoration: const InputDecoration(hintText: 'R\$ 0,00'),
                validator: (value) => (value == null ||
                        CurrencyFormatter.parseDigitsToCents(value) <= 0)
                    ? 'Informe o valor investido.'
                    : null,
              ),
              const SizedBox(height: 18),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Categoria do investimento', style: AppTypography.subtitle),
                  GestureDetector(
                    onTap: () => _showCreateCategoryDialog(categories),
                    child: Text(
                      '+ Nova categoria',
                      style: AppTypography.sectionLink,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: categories.map((cat) {
                  final selected = _selectedCategoryName == cat.name;
                  final chipColor = Color(cat.colorHex);
                  return GestureDetector(
                    onTap: () {
                      setState(() => _selectedCategoryName = cat.name);
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 13,
                        vertical: 9,
                      ),
                      decoration: ShapeDecoration(
                        color: selected ? chipColor : AppColors.surfaceNeutral,
                        shape: const StadiumBorder(),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 8,
                            height: 8,
                            decoration: BoxDecoration(
                              color: selected ? Colors.white : chipColor,
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 6),
                          Text(
                            cat.name,
                            style: AppTypography.button(
                              color: selected
                                  ? Colors.white
                                  : AppColors.inkBlack,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 16),
              InstitutionPicker(
                label: 'De onde saiu o dinheiro',
                selectedName: _selectedSourceInstitution,
                onSelected: (name) =>
                    setState(() => _selectedSourceInstitution = name),
              ),
              const SizedBox(height: 16),
              InstitutionPicker(
                label: 'Corretora ou banco de destino',
                selectedName: _selectedInstitution,
                onSelected: (name) =>
                    setState(() => _selectedInstitution = name),
              ),
              const SizedBox(height: 16),
              Text('Data do aporte', style: AppTypography.subtitle),
              const SizedBox(height: 8),
              InkWell(
                onTap: _pickDate,
                borderRadius: BorderRadius.circular(18),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 18,
                    vertical: 15,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceNeutral,
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        LucideIcons.calendar,
                        size: 18,
                        color: AppColors.inkBlack,
                      ),
                      const SizedBox(width: 10),
                      Text(
                        DateFormatter.formatShortDate(_selectedDate),
                        style: AppTypography.itemTitle,
                      ),
                      const Spacer(),
                      Text('Alterar', style: AppTypography.sectionLink),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),
              PillActionButton(
                label: _isEditing ? 'Salvar alterações' : 'Registrar aporte',
                icon: LucideIcons.check,
                isLoading: _isSaving,
                onPressed: _handleSubmit,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
