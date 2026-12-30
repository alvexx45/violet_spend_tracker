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
  static const List<String> _assetTypes = [
    'Tesouro Direto',
    'CDB / Renda Fixa',
    'FIIs',
    'Ações',
    'Reserva',
    'Cripto',
  ];

  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _amountController;
  late final TextEditingController _typeController;
  late String _selectedInstitution;
  late int _selectedColorHex;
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
    _typeController = TextEditingController(
      text: inv?.type ?? _assetTypes.first,
    );
    _selectedInstitution = inv?.institution ?? '';
    _selectedColorHex =
        inv?.colorHex ?? InvestmentsDao.defaultColorHexForType(_typeController.text);
    _selectedDate = inv?.date ?? DateTime.now();
  }

  @override
  void dispose() {
    _amountController.dispose();
    _typeController.dispose();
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

    if (_selectedInstitution.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Selecione ou cadastre a corretora ou banco.'),
        ),
      );
      return;
    }

    setState(() => _isSaving = true);
    try {
      final db = ref.read(appDatabaseProvider);
      if (_isEditing) {
        await db.investmentsDao.updateInvestment(
          code: widget.existingInvestment!.code,
          type: _typeController.text,
          valueCents: valueCents,
          institution: _selectedInstitution,
          date: _selectedDate,
          colorHex: _selectedColorHex,
        );
      } else {
        final userCode = await ref.read(activeUserCodeProvider.future);
        await db.investmentsDao.addInvestment(
          userCode: userCode,
          type: _typeController.text,
          valueCents: valueCents,
          institution: _selectedInstitution,
          date: _selectedDate,
          colorHex: _selectedColorHex,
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
              Text('Classe de ativo', style: AppTypography.subtitle),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: _assetTypes.map((asset) {
                  final selected = _typeController.text.trim() == asset;
                  final chipColor = Color(
                    InvestmentsDao.defaultColorHexForType(asset),
                  );
                  return GestureDetector(
                    onTap: () {
                      setState(() {
                        _typeController.text = asset;
                        _selectedColorHex =
                            InvestmentsDao.defaultColorHexForType(asset);
                      });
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
                            asset,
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
              const SizedBox(height: 10),
              TextFormField(
                controller: _typeController,
                textCapitalization: TextCapitalization.words,
                style: AppTypography.itemTitle,
                decoration: const InputDecoration(
                  hintText: 'Ou digite outra categoria',
                ),
                validator: (value) => (value == null || value.trim().isEmpty)
                    ? 'Informe a classe de ativo.'
                    : null,
              ),
              const SizedBox(height: 16),
              Text('Cor do investimento', style: AppTypography.subtitle),
              const SizedBox(height: 8),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: InvestmentsDao.investmentPaletteHex.map((hex) {
                  final isSelected = _selectedColorHex == hex;
                  return GestureDetector(
                    onTap: () => setState(() => _selectedColorHex = hex),
                    child: Container(
                      width: 32,
                      height: 32,
                      decoration: BoxDecoration(
                        color: Color(hex),
                        shape: BoxShape.circle,
                        border: isSelected
                            ? Border.all(color: AppColors.inkBlack, width: 3)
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
              const SizedBox(height: 16),
              InstitutionPicker(
                label: 'Corretora ou banco do investimento',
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
