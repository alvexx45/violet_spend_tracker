import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../core/database/app_database.dart';
import '../../core/database/daos/cards_dao.dart';
import '../../core/database/providers/database_providers.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/app_typography.dart';
import '../../core/utils/currency_formatter.dart';
import '../../core/widgets/circular_icon_button.dart';
import '../../core/widgets/institution_picker.dart';
import '../../core/widgets/pill_action_button.dart';

class CardFormSheet extends ConsumerStatefulWidget {
  const CardFormSheet({
    super.key,
    this.existingCard,
  });

  final CreditCard? existingCard;

  static Future<void> show(
    BuildContext context, {
    CreditCard? existingCard,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => CardFormSheet(existingCard: existingCard),
    );
  }

  @override
  ConsumerState<CardFormSheet> createState() => _CardFormSheetState();
}

class _CardFormSheetState extends ConsumerState<CardFormSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late String _selectedInstitution;
  late final TextEditingController _limitController;
  late final TextEditingController _closingDayController;
  late final TextEditingController _dueDayController;
  late int _selectedColorHex;
  bool _isSaving = false;

  bool get _isEditing => widget.existingCard != null;

  @override
  void initState() {
    super.initState();
    final card = widget.existingCard;
    _nameController = TextEditingController(text: card?.name ?? '');
    _selectedInstitution = card?.institution ?? '';
    _limitController = TextEditingController(
      text: card != null ? CurrencyFormatter.formatCents(card.limitCents) : '',
    );
    _closingDayController = TextEditingController(
      text: card != null ? '${card.closingDay}' : '10',
    );
    _dueDayController = TextEditingController(
      text: card != null ? '${card.dueDay}' : '17',
    );
    _selectedColorHex = card?.colorHex ?? CardsDao.cardPaletteHex.first;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _limitController.dispose();
    _closingDayController.dispose();
    _dueDayController.dispose();
    super.dispose();
  }

  String? _validateDay(String? value) {
    final parsed = int.tryParse(value?.trim() ?? '');
    if (parsed == null || parsed < 1 || parsed > 31) {
      return '1 a 31';
    }
    return null;
  }

  Future<void> _handleDelete() async {
    final card = widget.existingCard;
    if (card == null) return;

    setState(() => _isSaving = true);
    try {
      final db = ref.read(appDatabaseProvider);
      await db.cardsDao.deleteCreditCard(card.code);
      ref.read(selectedCardCodeProvider.notifier).selectCard(null);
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

    if (_selectedInstitution.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Selecione ou cadastre a instituição.')),
      );
      return;
    }

    final limitCents =
        CurrencyFormatter.parseDigitsToCents(_limitController.text);
    if (limitCents <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Informe um limite maior que R\$ 0,00.')),
      );
      return;
    }

    final closingDay = int.parse(_closingDayController.text.trim());
    final dueDay = int.parse(_dueDayController.text.trim());

    setState(() => _isSaving = true);
    try {
      final db = ref.read(appDatabaseProvider);
      if (_isEditing) {
        await db.cardsDao.updateCreditCard(
          code: widget.existingCard!.code,
          name: _nameController.text,
          institution: _selectedInstitution,
          limitCents: limitCents,
          closingDay: closingDay,
          dueDay: dueDay,
          colorHex: _selectedColorHex,
        );
      } else {
        final userCode = await ref.read(activeUserCodeProvider.future);
        final createdCode = await db.cardsDao.createCreditCard(
          userCode: userCode,
          name: _nameController.text,
          institution: _selectedInstitution,
          limitCents: limitCents,
          closingDay: closingDay,
          dueDay: dueDay,
          colorHex: _selectedColorHex,
        );
        ref.read(selectedCardCodeProvider.notifier).selectCard(createdCode);
      }

      if (mounted) {
        Navigator.of(context).pop();
      }
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Falha ao salvar cartão: $error')),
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
    final existingCards =
        ref.watch(cardLimitSummariesProvider).value ?? const [];
    final usedColors = existingCards
        .where(
          (s) =>
              widget.existingCard == null ||
              s.card.code != widget.existingCard!.code,
        )
        .map((s) => s.card.colorHex)
        .toSet();
    final availableColors = CardsDao.cardPaletteHex
        .where((hex) => !usedColors.contains(hex) || hex == _selectedColorHex)
        .toList();
    if (!_isEditing && usedColors.contains(_selectedColorHex) && availableColors.isNotEmpty) {
      _selectedColorHex = availableColors.first;
    }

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
                    _isEditing ? 'Editar cartão' : 'Novo cartão de crédito',
                    style: AppTypography.sectionTitle,
                  ),
                  Row(
                    children: [
                      if (_isEditing) ...[
                        CircularIconButton(
                          icon: LucideIcons.trash2,
                          backgroundColor: AppColors.dangerBg,
                          iconColor: AppColors.dangerText,
                          tooltip: 'Excluir cartão',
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
              Text('Apelido do cartão', style: AppTypography.subtitle),
              const SizedBox(height: 8),
              TextFormField(
                controller: _nameController,
                textCapitalization: TextCapitalization.words,
                style: AppTypography.itemTitle,
                decoration: const InputDecoration(
                  hintText: 'Ex.: Ultravioleta, Cartão Principal',
                ),
                validator: (value) => (value == null || value.trim().isEmpty)
                    ? 'Informe o apelido do cartão.'
                    : null,
              ),
              const SizedBox(height: 16),
              InstitutionPicker(
                label: 'Instituição emissora',
                selectedName: _selectedInstitution,
                onSelected: (name) =>
                    setState(() => _selectedInstitution = name),
              ),
              const SizedBox(height: 16),
              Text('Cor exclusiva do cartão', style: AppTypography.subtitle),
              const SizedBox(height: 8),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: availableColors.map((hex) {
                  final selected = _selectedColorHex == hex;
                  return GestureDetector(
                    onTap: () => setState(() => _selectedColorHex = hex),
                    child: Container(
                      width: 32,
                      height: 32,
                      decoration: BoxDecoration(
                        color: Color(hex),
                        shape: BoxShape.circle,
                        border: selected
                            ? Border.all(color: AppColors.inkBlack, width: 3)
                            : null,
                      ),
                      alignment: Alignment.center,
                      child: selected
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
              Text('Limite total do cartão', style: AppTypography.subtitle),
              const SizedBox(height: 8),
              TextFormField(
                controller: _limitController,
                keyboardType: TextInputType.number,
                inputFormatters: const [BrlCentInputFormatter()],
                style: AppTypography.cardMetric,
                decoration: const InputDecoration(
                  hintText: 'R\$ 5.000,00',
                ),
                validator: (value) => (value == null ||
                        CurrencyFormatter.parseDigitsToCents(value) <= 0)
                    ? 'Informe o limite total.'
                    : null,
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Dia de fechamento', style: AppTypography.subtitle),
                        const SizedBox(height: 8),
                        TextFormField(
                          controller: _closingDayController,
                          keyboardType: TextInputType.number,
                          inputFormatters: [
                            FilteringTextInputFormatter.digitsOnly,
                            LengthLimitingTextInputFormatter(2),
                          ],
                          style: AppTypography.itemTitle,
                          decoration: const InputDecoration(hintText: '1 a 31'),
                          validator: _validateDay,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sideButtonGap),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Dia de vencimento', style: AppTypography.subtitle),
                        const SizedBox(height: 8),
                        TextFormField(
                          controller: _dueDayController,
                          keyboardType: TextInputType.number,
                          inputFormatters: [
                            FilteringTextInputFormatter.digitsOnly,
                            LengthLimitingTextInputFormatter(2),
                          ],
                          style: AppTypography.itemTitle,
                          decoration: const InputDecoration(hintText: '1 a 31'),
                          validator: _validateDay,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              PillActionButton(
                label: _isEditing ? 'Salvar cartão' : 'Cadastrar cartão',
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
