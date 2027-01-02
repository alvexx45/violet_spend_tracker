import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../core/database/app_database.dart';
import '../../core/database/daos/categories_dao.dart';
import '../../core/database/daos/recurring_dao.dart';
import '../../core/database/daos/scheduled_dao.dart';
import '../../core/database/enums.dart';
import '../../core/database/models/financial_models.dart';
import '../../core/database/providers/database_providers.dart';
import '../../core/notifications/notification_service.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/app_typography.dart';
import '../../core/utils/currency_formatter.dart';
import '../../core/utils/date_formatter.dart';
import '../../core/widgets/circular_icon_button.dart';
import '../../core/widgets/institution_picker.dart';
import '../../core/widgets/pill_action_button.dart';
import '../cards/card_form_sheet.dart';
import '../categories/categories_sheet.dart';

enum TransactionMode {
  expense,
  income,
}

class TransactionFormSheet extends ConsumerStatefulWidget {
  const TransactionFormSheet({
    super.key,
    required this.mode,
    this.existingExpense,
    this.existingIncome,
    this.initialCardCode,
    this.initialPaymentMethod,
    this.initialCategoryCode,
    this.initialInstitution,
    this.lockToCollection = false,
    this.readOnly = false,
    this.initialRecurring = false,
    this.initialScheduled = false,
  });

  final TransactionMode mode;
  final Expense? existingExpense;
  final Income? existingIncome;
  final int? initialCardCode;
  final PaymentMethod? initialPaymentMethod;
  final int? initialCategoryCode;
  final String? initialInstitution;
  final bool lockToCollection;
  final bool readOnly;
  final bool initialRecurring;
  final bool initialScheduled;

  static Future<void> showExpense(
    BuildContext context, {
    Expense? existingExpense,
    int? initialCardCode,
    PaymentMethod? initialPaymentMethod,
    int? initialCategoryCode,
    String? initialInstitution,
    bool lockToCollection = false,
    bool readOnly = false,
    bool initialRecurring = false,
    bool initialScheduled = false,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => TransactionFormSheet(
        mode: TransactionMode.expense,
        existingExpense: existingExpense,
        initialCardCode: initialCardCode,
        initialPaymentMethod: initialPaymentMethod,
        initialCategoryCode: initialCategoryCode,
        initialInstitution: initialInstitution,
        lockToCollection: lockToCollection,
        readOnly: readOnly,
        initialRecurring: initialRecurring,
        initialScheduled: initialScheduled,
      ),
    );
  }

  static Future<void> showIncome(
    BuildContext context, {
    Income? existingIncome,
    bool initialRecurring = false,
    bool initialScheduled = false,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => TransactionFormSheet(
        mode: TransactionMode.income,
        existingIncome: existingIncome,
        initialRecurring: initialRecurring,
        initialScheduled: initialScheduled,
      ),
    );
  }

  @override
  ConsumerState<TransactionFormSheet> createState() =>
      _TransactionFormSheetState();
}

class _TransactionFormSheetState extends ConsumerState<TransactionFormSheet> {
  static const List<String> _incomeTypes = [
    'Salário',
    'Recorrente',
    'Extra',
    'Rendimento',
    'Reembolso',
  ];

  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _amountController;
  late final TextEditingController _typeController;
  late final TextEditingController _sourceController;
  late final TextEditingController _institutionController;
  late final TextEditingController _installmentsController;

  late DateTime _selectedDate;
  late PaymentMethod _paymentMethod;
  int? _selectedCardCode;
  int? _selectedCategoryCode;
  int? _selectedSubcategoryCode;
  bool _isRecurring = false;
  bool _isScheduled = false;
  bool _manualScheduled = false;
  bool _isSaving = false;
  bool _isArchivedCollection = false;

  bool get _isExpense => widget.mode == TransactionMode.expense;
  bool get _isEditing =>
      widget.existingExpense != null || widget.existingIncome != null;
  bool get _isReadOnly => widget.readOnly || _isArchivedCollection;
  bool get _isAutoScheduled =>
      !_isEditing &&
      !widget.initialRecurring &&
      ScheduledDao.shouldAutoSchedule(_selectedDate);
  bool get _effectiveScheduled => _isScheduled || _isAutoScheduled;

  @override
  void initState() {
    super.initState();
    final expense = widget.existingExpense;
    final income = widget.existingIncome;

    final initialCents = expense?.valueCents ?? income?.valueCents ?? 0;
    _amountController = TextEditingController(
      text: initialCents > 0 ? CurrencyFormatter.formatCents(initialCents) : '',
    );
    _typeController = TextEditingController(
      text: expense?.type ?? income?.type ?? (_isExpense ? '' : _incomeTypes.first),
    );
    _sourceController = TextEditingController(text: income?.source ?? '');
    _institutionController = TextEditingController(
      text: income?.institution ??
          expense?.institution ??
          widget.initialInstitution ??
          '',
    );
    _installmentsController = TextEditingController(text: '1');

    _selectedDate = expense?.date ?? income?.date ?? DateTime.now();
    _paymentMethod = expense?.paymentMethod ??
        widget.initialPaymentMethod ??
        PaymentMethod.pix;
    _selectedCardCode = widget.initialCardCode;
    _selectedCategoryCode = expense?.categoryCode ?? widget.initialCategoryCode;
    _selectedSubcategoryCode = expense?.subcategoryCode;
    _isRecurring = widget.initialRecurring && !_isEditing;
    _isScheduled = widget.initialScheduled && !_isEditing && !_isRecurring;
    _manualScheduled = _isScheduled;

    if (expense != null && expense.categoryCode != null) {
      unawaited(
        Future.microtask(() async {
          final db = ref.read(appDatabaseProvider);
          final archived = await db.categoriesDao
              .isCategoryArchived(expense.categoryCode);
          if (mounted && archived) {
            setState(() => _isArchivedCollection = true);
          }
        }),
      );
    }

    if (expense != null && expense.invoiceCode != null) {
      unawaited(
        Future.microtask(() async {
          final db = ref.read(appDatabaseProvider);
          final cardCode = await db.transactionsDao
              .getCardCodeForInvoice(expense.invoiceCode);
          if (mounted && cardCode != null) {
            setState(() => _selectedCardCode = cardCode);
          }
        }),
      );
    }
  }

  @override
  void dispose() {
    _amountController.dispose();
    _typeController.dispose();
    _sourceController.dispose();
    _institutionController.dispose();
    _installmentsController.dispose();
    super.dispose();
  }

  int get _parsedInstallments {
    final parsed = int.tryParse(_installmentsController.text.trim()) ?? 1;
    return parsed < 1 ? 1 : parsed;
  }

  void _applySelectedDateTime(DateTime nextDateTime) {
    final autoSchedule = !_isEditing &&
        !widget.initialRecurring &&
        ScheduledDao.shouldAutoSchedule(nextDateTime);
    setState(() {
      _selectedDate = nextDateTime;
      if (autoSchedule) {
        _isScheduled = true;
        _isRecurring = false;
      } else {
        _isScheduled = _manualScheduled && !_isRecurring;
      }
    });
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
      _applySelectedDateTime(
        DateTime(
          picked.year,
          picked.month,
          picked.day,
          _selectedDate.hour,
          _selectedDate.minute,
        ),
      );
    }
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_selectedDate),
      builder: (context, child) {
        return MediaQuery(
          data: MediaQuery.of(context).copyWith(alwaysUse24HourFormat: true),
          child: child ?? const SizedBox.shrink(),
        );
      },
    );
    if (picked != null) {
      _applySelectedDateTime(
        DateTime(
          _selectedDate.year,
          _selectedDate.month,
          _selectedDate.day,
          picked.hour,
          picked.minute,
        ),
      );
    }
  }

  Future<void> _handleDelete() async {
    setState(() => _isSaving = true);
    try {
      final db = ref.read(appDatabaseProvider);
      if (_isExpense && widget.existingExpense != null) {
        await db.transactionsDao.deleteExpense(widget.existingExpense!.code);
      } else if (!_isExpense && widget.existingIncome != null) {
        await db.transactionsDao.deleteIncome(widget.existingIncome!.code);
      }
      if (mounted) {
        Navigator.of(context).pop();
      }
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  Future<void> _handleSubmit(
    List<CreditCardLimitSummary> cards,
    List<CategoryWithSubcategories> categories,
  ) async {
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

    if (!_isExpense && _institutionController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Selecione ou cadastre a instituição.')),
      );
      return;
    }

    int? effectiveCardCode = _selectedCardCode;
    if (_isExpense && _paymentMethod == PaymentMethod.creditCard) {
      effectiveCardCode ??= cards.isNotEmpty ? cards.first.card.code : null;
      if (effectiveCardCode == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Cadastre ou selecione um cartão de crédito.'),
          ),
        );
        return;
      }
    }

    // Resolve label e códigos de categoria/subcategoria para despesa
    int? resolvedCategoryCode = _selectedCategoryCode;
    int? resolvedSubcategoryCode = _selectedSubcategoryCode;
    String resolvedExpenseLabel = _typeController.text.trim();

    if (_isExpense && categories.isNotEmpty) {
      final selectedGroup = categories.firstWhere(
        (g) => g.category.code == resolvedCategoryCode,
        orElse: () => categories.first,
      );
      resolvedCategoryCode = selectedGroup.category.code;
      ExpenseSubcategory? selectedSub;
      if (resolvedSubcategoryCode != null) {
        for (final sub in selectedGroup.subcategories) {
          if (sub.code == resolvedSubcategoryCode) {
            selectedSub = sub;
            break;
          }
        }
      }
      resolvedSubcategoryCode = selectedSub?.code;
      final baseLabel = selectedSub != null
          ? '${selectedGroup.category.name} • ${selectedSub.name}'
          : selectedGroup.category.name;
      if (resolvedExpenseLabel.isEmpty) {
        resolvedExpenseLabel = baseLabel;
      } else {
        resolvedExpenseLabel = '$baseLabel ($resolvedExpenseLabel)';
      }
    }

    if (_isExpense && resolvedExpenseLabel.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Selecione uma categoria de despesa.')),
      );
      return;
    }

    setState(() => _isSaving = true);
    try {
      final db = ref.read(appDatabaseProvider);
      final userCode = await ref.read(activeUserCodeProvider.future);

      final resolvedInstallments =
          (_isExpense && _paymentMethod == PaymentMethod.creditCard)
              ? _parsedInstallments
              : 1;
      final shouldSaveAsScheduled = _effectiveScheduled;

      if (_isExpense) {
        if (widget.existingExpense != null) {
          await db.transactionsDao.updateExpense(
            code: widget.existingExpense!.code,
            type: resolvedExpenseLabel,
            valueCents: valueCents,
            date: _selectedDate,
            paymentMethod: _paymentMethod,
            creditCardCode: effectiveCardCode,
            categoryCode: resolvedCategoryCode,
            subcategoryCode: resolvedSubcategoryCode,
            institution: _institutionController.text,
          );
        } else if (shouldSaveAsScheduled) {
          await db.scheduledDao.createScheduledExpense(
            userCode: userCode,
            title: resolvedExpenseLabel,
            valueCents: valueCents,
            scheduledDate: _selectedDate,
            paymentMethod: _paymentMethod,
            categoryCode: resolvedCategoryCode,
            subcategoryCode: resolvedSubcategoryCode,
            creditCardCode: effectiveCardCode,
            installments: resolvedInstallments,
            institution: _institutionController.text,
          );
        } else if (_isRecurring && widget.initialRecurring) {
          // Criado diretamente pela tela de Recorrências: não altera saldo até o usuário confirmar
          await db.recurringDao.createRecurringExpense(
            userCode: userCode,
            title: resolvedExpenseLabel,
            valueCents: valueCents,
            dayOfMonth: _selectedDate.day,
            nextDueDate: _selectedDate,
            paymentMethod: _paymentMethod,
            categoryCode: resolvedCategoryCode,
            subcategoryCode: resolvedSubcategoryCode,
            creditCardCode: effectiveCardCode,
          );
        } else {
          await db.transactionsDao.addExpense(
            userCode: userCode,
            type: resolvedExpenseLabel,
            valueCents: valueCents,
            date: _selectedDate,
            paymentMethod: _paymentMethod,
            creditCardCode: effectiveCardCode,
            categoryCode: resolvedCategoryCode,
            subcategoryCode: resolvedSubcategoryCode,
            institution: _institutionController.text,
            installments: resolvedInstallments,
          );
          if (_isRecurring) {
            final nextDate = RecurringDao.computeNextMonthDate(
              _selectedDate,
              _selectedDate.day,
            );
            await db.recurringDao.createRecurringExpense(
              userCode: userCode,
              title: resolvedExpenseLabel,
              valueCents: valueCents,
              dayOfMonth: _selectedDate.day,
              nextDueDate: nextDate,
              paymentMethod: _paymentMethod,
              categoryCode: resolvedCategoryCode,
              subcategoryCode: resolvedSubcategoryCode,
              creditCardCode: effectiveCardCode,
            );
          }
        }
      } else {
        if (widget.existingIncome != null) {
          await db.transactionsDao.updateIncome(
            code: widget.existingIncome!.code,
            valueCents: valueCents,
            institution: _institutionController.text,
            date: _selectedDate,
            source: _sourceController.text,
            type: _typeController.text,
          );
        } else if (shouldSaveAsScheduled) {
          await db.scheduledDao.createScheduledIncome(
            userCode: userCode,
            title: _sourceController.text.trim(),
            valueCents: valueCents,
            scheduledDate: _selectedDate,
            institution: _institutionController.text.trim(),
            source: _sourceController.text.trim(),
            incomeType: _typeController.text.trim(),
          );
        } else if (_isRecurring && widget.initialRecurring) {
          await db.recurringDao.createRecurringIncome(
            userCode: userCode,
            title: _sourceController.text.trim(),
            valueCents: valueCents,
            dayOfMonth: _selectedDate.day,
            nextDueDate: _selectedDate,
            institution: _institutionController.text.trim(),
            source: _sourceController.text.trim(),
            incomeType: _typeController.text.trim(),
          );
        } else {
          await db.transactionsDao.addIncome(
            userCode: userCode,
            valueCents: valueCents,
            institution: _institutionController.text,
            date: _selectedDate,
            source: _sourceController.text,
            type: _typeController.text,
          );
          if (_isRecurring) {
            final nextDate = RecurringDao.computeNextMonthDate(
              _selectedDate,
              _selectedDate.day,
            );
            await db.recurringDao.createRecurringIncome(
              userCode: userCode,
              title: _sourceController.text.trim(),
              valueCents: valueCents,
              dayOfMonth: _selectedDate.day,
              nextDueDate: nextDate,
              institution: _institutionController.text.trim(),
              source: _sourceController.text.trim(),
              incomeType: _typeController.text.trim(),
            );
          }
        }
      }

      if (_isRecurring) {
        final allRec = await db.recurringDao.watchAll(userCode).first;
        final pendingInv = await db.cardsDao.watchPendingInvoices(userCode).first;
        unawaited(
          NotificationService.instance.syncRelevantNotifications(
            recurringItems: allRec,
            pendingInvoices: pendingInv,
          ),
        );
      }

      if (mounted) {
        Navigator.of(context).pop();
      }
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Erro ao salvar lançamento: $error')),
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
    final cardsAsync = ref.watch(cardLimitSummariesProvider);
    final cards = cardsAsync.value ?? const <CreditCardLimitSummary>[];
    final categoriesAsync = ref.watch(expenseCategoriesWithSubsProvider);
    final categories =
        categoriesAsync.value ?? const <CategoryWithSubcategories>[];
    final archivedCollections = _isReadOnly
        ? (ref.watch(archivedExpenseCollectionsProvider).value ??
            const <CategoryWithSubcategories>[])
        : const <CategoryWithSubcategories>[];

    CategoryWithSubcategories? activeCategoryGroup;
    if (_isExpense) {
      for (final g in categories) {
        if (g.category.code == _selectedCategoryCode) {
          activeCategoryGroup = g;
          break;
        }
      }
      if (activeCategoryGroup == null) {
        for (final g in archivedCollections) {
          if (g.category.code == _selectedCategoryCode) {
            activeCategoryGroup = g;
            break;
          }
        }
      }
      if (activeCategoryGroup == null &&
          !widget.lockToCollection &&
          !_isReadOnly &&
          categories.isNotEmpty) {
        activeCategoryGroup = categories.first;
      }
    }

    CreditCard? activeCard;
    if (_isExpense &&
        _paymentMethod == PaymentMethod.creditCard &&
        cards.isNotEmpty) {
      final targetCode = _selectedCardCode ?? cards.first.card.code;
      activeCard = cards.map((s) => s.card).firstWhere(
            (c) => c.code == targetCode,
            orElse: () => cards.first.card,
          );
    }

    final title = _isReadOnly
        ? 'Detalhes da despesa'
        : (_isExpense
            ? (_isEditing
                ? 'Editar despesa'
                : (widget.lockToCollection
                    ? 'Nova despesa na coleção'
                    : (_effectiveScheduled
                        ? 'Pagamento programado'
                        : (widget.initialRecurring
                            ? 'Nova despesa recorrente'
                            : 'Nova despesa'))))
            : (_isEditing
                ? 'Editar receita'
                : (_effectiveScheduled
                    ? 'Receita programada'
                    : (widget.initialRecurring
                        ? 'Nova receita recorrente'
                        : 'Nova receita'))));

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
                  Text(title, style: AppTypography.sectionTitle),
                  Row(
                    children: [
                      if (_isEditing && !_isReadOnly) ...[
                        CircularIconButton(
                          icon: LucideIcons.trash2,
                          backgroundColor: AppColors.dangerBg,
                          iconColor: AppColors.dangerText,
                          tooltip: 'Excluir',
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
              if (_isReadOnly) ...[
                const SizedBox(height: 14),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceNeutral,
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        LucideIcons.archive,
                        size: 18,
                        color: AppColors.inkBlack,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'Coleção arquivada: esta despesa está em modo somente leitura.',
                          style: AppTypography.subtitle.copyWith(
                            color: AppColors.inkBlack,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 20),
              AbsorbPointer(
                absorbing: _isReadOnly,
                child: Opacity(
                  opacity: _isReadOnly ? 0.78 : 1.0,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
              Text('Valor em reais', style: AppTypography.subtitle),
              const SizedBox(height: 8),
              TextFormField(
                controller: _amountController,
                keyboardType: TextInputType.number,
                inputFormatters: const [BrlCentInputFormatter()],
                autofocus: !_isEditing,
                style: AppTypography.cardMetric,
                decoration: const InputDecoration(
                  hintText: 'R\$ 0,00',
                ),
                validator: (value) {
                  if (value == null ||
                      CurrencyFormatter.parseDigitsToCents(value) <= 0) {
                    return 'Digite um valor válido.';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 18),
              if (!_isExpense) ...[
                Text('Origem da receita', style: AppTypography.subtitle),
                const SizedBox(height: 8),
                TextFormField(
                  controller: _sourceController,
                  textCapitalization: TextCapitalization.sentences,
                  style: AppTypography.itemTitle,
                  decoration: const InputDecoration(
                    hintText: 'Ex.: Salário, Projeto freelance',
                  ),
                  validator: (value) => (value == null || value.trim().isEmpty)
                      ? 'Informe a origem da receita.'
                      : null,
                ),
                const SizedBox(height: 16),
                InstitutionPicker(
                  label: 'Instituição onde entrou a receita',
                  selectedName: _institutionController.text,
                  onSelected: (name) =>
                      setState(() => _institutionController.text = name),
                ),
                const SizedBox(height: 16),
                Text('Tipo de receita', style: AppTypography.subtitle),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: _incomeTypes.map((chip) {
                    final selected = _typeController.text.trim() == chip;
                    return GestureDetector(
                      onTap: () => setState(() => _typeController.text = chip),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 9,
                        ),
                        decoration: ShapeDecoration(
                          color: selected
                              ? AppColors.accentLime
                              : AppColors.surfaceNeutral,
                          shape: const StadiumBorder(),
                        ),
                        child: Text(
                          chip,
                          style: AppTypography.button(color: AppColors.inkBlack),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ] else ...[
                if (!widget.lockToCollection && !_isReadOnly) ...[
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Categoria (${categories.where((g) => !g.category.isCollection).length}/${CategoriesDao.maxCategoriesPerUser})',
                        style: AppTypography.subtitle,
                      ),
                      if (categories
                              .where((g) => !g.category.isCollection)
                              .length <
                          CategoriesDao.maxCategoriesPerUser)
                        GestureDetector(
                          onTap: () async {
                            final createdCode = await CategoriesManagerSheet
                                .showCreateCategoryDialog(
                              context,
                              ref,
                            );
                            if (createdCode != null && mounted) {
                              setState(() {
                                _selectedCategoryCode = createdCode;
                                _selectedSubcategoryCode = null;
                              });
                            }
                          },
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
                    children: categories.map((group) {
                      final cat = group.category;
                      final selected =
                          activeCategoryGroup?.category.code == cat.code;
                      final catColor = Color(cat.colorHex);
                      return GestureDetector(
                        onTap: () {
                          setState(() {
                            _selectedCategoryCode = cat.code;
                            _selectedSubcategoryCode = null;
                          });
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 13,
                            vertical: 9,
                          ),
                          decoration: ShapeDecoration(
                            color: selected
                                ? catColor
                                : AppColors.surfaceNeutral,
                            shape: const StadiumBorder(),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                width: 9,
                                height: 9,
                                decoration: BoxDecoration(
                                  color: selected ? Colors.white : catColor,
                                  shape: BoxShape.circle,
                                ),
                              ),
                              const SizedBox(width: 7),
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
                ] else if (activeCategoryGroup != null) ...[
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: Color(activeCategoryGroup.category.colorHex)
                          .withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 10,
                          height: 10,
                          decoration: BoxDecoration(
                            color: Color(activeCategoryGroup.category.colorHex),
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'Coleção: ${activeCategoryGroup.category.name}',
                            style: AppTypography.itemTitle,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
                if (activeCategoryGroup != null) ...[
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        widget.lockToCollection
                            ? 'Categoria da coleção'
                            : 'Subcategoria',
                        style: AppTypography.subtitle,
                      ),
                      GestureDetector(
                        onTap: () async {
                          final createdSub = await CategoriesManagerSheet
                              .showCreateSubcategoryDialog(
                            context,
                            ref,
                            categoryCode: activeCategoryGroup!.category.code,
                            categoryName: activeCategoryGroup.category.name,
                          );
                          if (createdSub != null && mounted) {
                            setState(
                              () => _selectedSubcategoryCode = createdSub,
                            );
                          }
                        },
                        child: Text(
                          widget.lockToCollection
                              ? '+ Nova categoria'
                              : '+ Nova subcategoria',
                          style: AppTypography.sectionLink,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: activeCategoryGroup.subcategories.map((sub) {
                      final selected = _selectedSubcategoryCode == sub.code;
                      return GestureDetector(
                        onTap: () => setState(
                          () => _selectedSubcategoryCode =
                              selected ? null : sub.code,
                        ),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 13,
                            vertical: 8,
                          ),
                          decoration: ShapeDecoration(
                            color: selected
                                ? AppColors.accentLime
                                : AppColors.surfaceNeutral,
                            shape: const StadiumBorder(),
                          ),
                          child: Text(
                            sub.name,
                            style:
                                AppTypography.button(color: AppColors.inkBlack),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ],
                const SizedBox(height: 14),
                Text('Observação (opcional)', style: AppTypography.subtitle),
                const SizedBox(height: 6),
                TextFormField(
                  controller: _typeController,
                  textCapitalization: TextCapitalization.sentences,
                  style: AppTypography.itemTitle,
                  decoration: const InputDecoration(
                    hintText: 'Ex.: Mercado do mês, Uber trabalho',
                  ),
                ),
              ],
              const SizedBox(height: 16),
              Text(
                widget.initialRecurring
                    ? 'Data e hora da primeira confirmação'
                    : 'Data e hora do lançamento',
                style: AppTypography.subtitle,
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    flex: 3,
                    child: InkWell(
                      onTap: _pickDate,
                      borderRadius: BorderRadius.circular(18),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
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
                            Expanded(
                              child: Text(
                                DateFormatter.formatShortDate(_selectedDate),
                                overflow: TextOverflow.ellipsis,
                                style: AppTypography.itemTitle,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    flex: 2,
                    child: InkWell(
                      onTap: _pickTime,
                      borderRadius: BorderRadius.circular(18),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 15,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.surfaceNeutral,
                          borderRadius: BorderRadius.circular(18),
                        ),
                        child: Row(
                          children: [
                            const Icon(
                              LucideIcons.clock,
                              size: 18,
                              color: AppColors.inkBlack,
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                DateFormatter.formatTime(_selectedDate),
                                overflow: TextOverflow.ellipsis,
                                style: AppTypography.itemTitle,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              if (!_isEditing) ...[
                const SizedBox(height: 14),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceNeutral,
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        LucideIcons.repeat,
                        size: 18,
                        color: AppColors.inkBlack,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Repetir todo mês',
                              style: AppTypography.itemTitle,
                            ),
                            Text(
                              'Notifica todo dia ${_selectedDate.day} para você confirmar o valor.',
                              style: AppTypography.subtitle.copyWith(
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Switch(
                        value: _isRecurring,
                        activeTrackColor: AppColors.accentLime,
                        activeThumbColor: AppColors.inkBlack,
                        onChanged: _isAutoScheduled
                            ? null
                            : (value) => setState(() {
                                  _isRecurring = value;
                                  if (value) {
                                    _isScheduled = false;
                                    _manualScheduled = false;
                                  }
                                }),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: _isAutoScheduled
                        ? AppColors.accentLimeSoft
                        : AppColors.surfaceNeutral,
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        LucideIcons.calendarClock,
                        size: 18,
                        color: AppColors.inkBlack,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Programar para a data e hora',
                              style: AppTypography.itemTitle,
                            ),
                            Text(
                              _isAutoScheduled
                                  ? 'Marcado automaticamente por estar após a data e hora atual.'
                                  : 'Fica agendado e só altera o saldo quando você efetivar.',
                              style: AppTypography.subtitle.copyWith(
                                fontSize: 12,
                                color: _isAutoScheduled
                                    ? AppColors.inkBlack
                                    : AppColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Switch(
                        value: _effectiveScheduled,
                        activeTrackColor: AppColors.accentLime,
                        activeThumbColor: AppColors.inkBlack,
                        onChanged: _isAutoScheduled
                            ? null
                            : (value) => setState(() {
                                  _isScheduled = value;
                                  _manualScheduled = value;
                                  if (value) _isRecurring = false;
                                }),
                      ),
                    ],
                  ),
                ),
              ],
              if (_isExpense) ...[
                const SizedBox(height: 18),
                Text('Método de pagamento', style: AppTypography.subtitle),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: PaymentMethod.values.map((method) {
                    final selected = _paymentMethod == method;
                    return GestureDetector(
                      onTap: () => setState(() => _paymentMethod = method),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 10,
                        ),
                        decoration: ShapeDecoration(
                          color: selected
                              ? AppColors.inkBlack
                              : AppColors.surfaceNeutral,
                          shape: const StadiumBorder(),
                        ),
                        child: Text(
                          method.label,
                          style: AppTypography.button(
                            color: selected
                                ? AppColors.textOnDark
                                : AppColors.inkBlack,
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
                if (_paymentMethod != PaymentMethod.creditCard) ...[
                  const SizedBox(height: 16),
                  InstitutionPicker(
                    label: 'Instituição de pagamento',
                    selectedName: _institutionController.text,
                    onSelected: (name) =>
                        setState(() => _institutionController.text = name),
                  ),
                ],
                if (_paymentMethod == PaymentMethod.creditCard) ...[
                  const SizedBox(height: 18),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Cartão de crédito', style: AppTypography.subtitle),
                      GestureDetector(
                        onTap: () => CardFormSheet.show(context),
                        child: Text(
                          '+ Novo cartão',
                          style: AppTypography.sectionLink,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  if (cards.isEmpty)
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: AppColors.pastelPink,
                        borderRadius: BorderRadius.circular(18),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            LucideIcons.creditCard,
                            size: 20,
                            color: AppColors.progressFill,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              'Nenhum cartão cadastrado. Toque em "+ Novo cartão" acima para lançar no crédito.',
                              style: AppTypography.subtitle.copyWith(
                                color: AppColors.inkBlack,
                              ),
                            ),
                          ),
                        ],
                      ),
                    )
                  else ...[
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: cards.map((summary) {
                        final card = summary.card;
                        final isSelected = activeCard?.code == card.code;
                        return GestureDetector(
                          onTap: () =>
                              setState(() => _selectedCardCode = card.code),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 10,
                            ),
                            decoration: ShapeDecoration(
                              color: isSelected
                                  ? AppColors.pastelPink
                                  : AppColors.surfaceNeutral,
                              shape: StadiumBorder(
                                side: isSelected
                                    ? const BorderSide(
                                        color: AppColors.progressFill,
                                        width: 1.4,
                                      )
                                    : BorderSide.none,
                              ),
                            ),
                            child: Text(
                              '${card.name} (${card.institution})',
                              style: AppTypography.button(
                                color: AppColors.inkBlack,
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                    if (activeCard != null) ...[
                      if (!_isEditing) ...[
                        const SizedBox(height: 14),
                        Text(
                          'Parcelas (mínimo 1x, sem limite máximo)',
                          style: AppTypography.subtitle,
                        ),
                        const SizedBox(height: 8),
                        TextFormField(
                          controller: _installmentsController,
                          keyboardType: TextInputType.number,
                          inputFormatters: [
                            FilteringTextInputFormatter.digitsOnly,
                          ],
                          onChanged: (_) => setState(() {}),
                          style: AppTypography.itemTitle,
                          decoration: const InputDecoration(
                            hintText: 'Ex.: 1, 3, 12, 24',
                            suffixText: 'x',
                          ),
                          validator: (value) {
                            final n = int.tryParse(value?.trim() ?? '');
                            if (n == null || n < 1) {
                              return 'Informe ao menos 1 parcela.';
                            }
                            return null;
                          },
                        ),
                      ],
                      const SizedBox(height: 12),
                      _InvoiceAllocationPreview(
                        card: activeCard,
                        purchaseDate: _selectedDate,
                        installments: _isEditing ? 1 : _parsedInstallments,
                        totalCents: CurrencyFormatter.parseDigitsToCents(
                          _amountController.text,
                        ),
                      ),
                    ],
                  ],
                ],
              ],
              const SizedBox(height: 24),
              if (!_isReadOnly)
                PillActionButton(
                  label: _isEditing
                      ? 'Salvar alterações'
                      : (_effectiveScheduled
                          ? 'Salvar agendamento'
                          : (widget.initialRecurring
                              ? 'Salvar recorrência'
                              : 'Confirmar lançamento')),
                  icon: LucideIcons.check,
                  isLoading: _isSaving,
                  onPressed: () => _handleSubmit(cards, categories),
                ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _InvoiceAllocationPreview extends StatelessWidget {
  const _InvoiceAllocationPreview({
    required this.card,
    required this.purchaseDate,
    this.installments = 1,
    this.totalCents = 0,
  });

  final CreditCard card;
  final DateTime purchaseDate;
  final int installments;
  final int totalCents;

  @override
  Widget build(BuildContext context) {
    final period = InvoicePeriod.fromPurchaseDate(
      purchaseDate: purchaseDate,
      closingDay: card.closingDay,
    );
    final allocatedNextMonth = purchaseDate.day >= card.closingDay;
    final periodLabel = DateFormatter.formatMonthYear(period.month, period.year);
    final perInstallmentCents =
        installments > 1 && totalCents > 0 ? totalCents ~/ installments : 0;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.pastelPink,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        children: [
          const Icon(
            LucideIcons.calendarCheck,
            size: 19,
            color: AppColors.progressFill,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  installments > 1
                      ? '${installments}x • 1ª parcela na fatura de $periodLabel'
                      : 'Alocada na fatura de $periodLabel',
                  style: AppTypography.itemTitle.copyWith(fontSize: 13.5),
                ),
                const SizedBox(height: 2),
                Text(
                  installments > 1 && perInstallmentCents > 0
                      ? 'Parcelas de ${CurrencyFormatter.formatCents(perInstallmentCents)} distribuídas nas próximas $installments faturas.'
                      : (allocatedNextMonth
                          ? 'Compra no dia ${purchaseDate.day} (fechamento dia ${card.closingDay}): entra no mês seguinte.'
                          : 'Compra antes do fechamento (dia ${card.closingDay}): entra no mês atual.'),
                  style: AppTypography.subtitle,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
