import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../core/database/app_database.dart';
import '../../core/database/providers/database_providers.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/app_typography.dart';
import '../../core/utils/currency_formatter.dart';
import '../../core/utils/date_formatter.dart';
import '../../core/widgets/circular_icon_button.dart';
import '../../core/widgets/investment_goal_icon.dart';
import '../../core/widgets/pill_action_button.dart';

class InvestmentGoalFormSheet extends ConsumerStatefulWidget {
  const InvestmentGoalFormSheet({
    super.key,
    this.existingGoal,
  });

  final InvestmentGoal? existingGoal;

  static Future<void> show(
    BuildContext context, {
    InvestmentGoal? existingGoal,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => InvestmentGoalFormSheet(existingGoal: existingGoal),
    );
  }

  @override
  ConsumerState<InvestmentGoalFormSheet> createState() =>
      _InvestmentGoalFormSheetState();
}

class _InvestmentGoalFormSheetState
    extends ConsumerState<InvestmentGoalFormSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _targetController;
  late String _selectedIconKey;
  DateTime? _deadline;
  bool _isSaving = false;

  bool get _isEditing => widget.existingGoal != null;

  @override
  void initState() {
    super.initState();
    final goal = widget.existingGoal;
    _nameController = TextEditingController(text: goal?.name ?? '');
    _targetController = TextEditingController(
      text: goal != null ? CurrencyFormatter.formatCents(goal.targetCents) : '',
    );
    _selectedIconKey = goal?.iconKey ?? investmentGoalIconSpecs.first.key;
    _deadline = goal?.deadline;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _targetController.dispose();
    super.dispose();
  }

  Future<void> _pickDeadline() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _deadline ?? DateTime(now.year + 1, now.month, now.day),
      firstDate: now,
      lastDate: DateTime(2100),
      locale: const Locale('pt', 'BR'),
    );
    if (picked != null) {
      setState(() => _deadline = picked);
    }
  }

  Future<void> _handleDelete() async {
    final goal = widget.existingGoal;
    if (goal == null) return;

    setState(() => _isSaving = true);
    try {
      final db = ref.read(appDatabaseProvider);
      await db.investmentsDao.deleteGoal(goal.code);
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

    final targetCents =
        CurrencyFormatter.parseDigitsToCents(_targetController.text);
    if (targetCents <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Informe uma meta maior que R\$ 0,00.')),
      );
      return;
    }

    setState(() => _isSaving = true);
    try {
      final db = ref.read(appDatabaseProvider);
      if (_isEditing) {
        await db.investmentsDao.updateGoal(
          code: widget.existingGoal!.code,
          name: _nameController.text,
          targetCents: targetCents,
          iconKey: _selectedIconKey,
          deadline: _deadline,
        );
      } else {
        final userCode = await ref.read(activeUserCodeProvider.future);
        await db.investmentsDao.createGoal(
          userCode: userCode,
          name: _nameController.text,
          targetCents: targetCents,
          iconKey: _selectedIconKey,
          deadline: _deadline,
        );
      }
      if (mounted) {
        Navigator.of(context).pop();
      }
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Erro ao salvar meta: $error')),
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
                    _isEditing ? 'Editar meta' : 'Nova meta de investimento',
                    style: AppTypography.sectionTitle,
                  ),
                  Row(
                    children: [
                      if (_isEditing) ...[
                        CircularIconButton(
                          icon: LucideIcons.trash2,
                          backgroundColor: AppColors.dangerBg,
                          iconColor: AppColors.dangerText,
                          tooltip: 'Excluir meta',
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
              Text('Nome da meta', style: AppTypography.subtitle),
              const SizedBox(height: 8),
              TextFormField(
                controller: _nameController,
                textCapitalization: TextCapitalization.sentences,
                autofocus: !_isEditing,
                style: AppTypography.itemTitle,
                decoration: const InputDecoration(
                  hintText: 'Ex.: Reserva de emergência, Viagem',
                ),
                validator: (value) => (value == null || value.trim().isEmpty)
                    ? 'Informe o nome da meta.'
                    : null,
              ),
              const SizedBox(height: 16),
              Text('Valor da meta', style: AppTypography.subtitle),
              const SizedBox(height: 8),
              TextFormField(
                controller: _targetController,
                keyboardType: TextInputType.number,
                inputFormatters: const [BrlCentInputFormatter()],
                style: AppTypography.cardMetric,
                decoration: const InputDecoration(hintText: 'R\$ 0,00'),
                validator: (value) => (value == null ||
                        CurrencyFormatter.parseDigitsToCents(value) <= 0)
                    ? 'Informe o valor alvo.'
                    : null,
              ),
              const SizedBox(height: 18),
              Text('Ícone da meta', style: AppTypography.subtitle),
              const SizedBox(height: 10),
              Wrap(
                spacing: 12,
                runSpacing: 12,
                children: investmentGoalIconSpecs.map((spec) {
                  final selected = _selectedIconKey == spec.key;
                  return GestureDetector(
                    onTap: () => setState(() => _selectedIconKey = spec.key),
                    child: SizedBox(
                      width: 66,
                      child: Column(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(3),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(18),
                              border: selected
                                  ? Border.all(
                                      color: AppColors.inkBlack,
                                      width: 2.2,
                                    )
                                  : Border.all(
                                      color: Colors.transparent,
                                      width: 2.2,
                                    ),
                            ),
                            child: InvestmentGoalIcon(
                              iconKey: spec.key,
                              size: 48,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            spec.label,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTypography.subtitle.copyWith(
                              fontSize: 11.5,
                              fontWeight:
                                  selected ? FontWeight.w700 : FontWeight.w400,
                              color: selected
                                  ? AppColors.inkBlack
                                  : AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 18),
              Text('Prazo (opcional)', style: AppTypography.subtitle),
              const SizedBox(height: 8),
              InkWell(
                onTap: _pickDeadline,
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
                        _deadline != null
                            ? DateFormatter.formatShortDate(_deadline!)
                            : 'Sem prazo definido',
                        style: AppTypography.itemTitle,
                      ),
                      const Spacer(),
                      if (_deadline != null)
                        GestureDetector(
                          onTap: () => setState(() => _deadline = null),
                          child: Text(
                            'Remover',
                            style: AppTypography.subtitle.copyWith(
                              color: AppColors.dangerText,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        )
                      else
                        Text('Definir', style: AppTypography.sectionLink),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),
              PillActionButton(
                label: _isEditing ? 'Salvar meta' : 'Criar meta',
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
