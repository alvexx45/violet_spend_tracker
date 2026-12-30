import 'dart:async';

import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../core/database/daos/institutions_dao.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/app_typography.dart';
import '../../core/utils/currency_formatter.dart';
import '../../core/widgets/circular_icon_button.dart';
import '../../core/widgets/investment_goal_icon.dart';
import '../../core/widgets/pill_action_button.dart';
import '../activity/recent_activity_screen.dart';
import '../backup/backup_screen.dart';
import '../recurring/recurring_screen.dart';
import '../transactions/transaction_form_sheet.dart';

class _TutorialLesson {
  const _TutorialLesson({
    required this.level,
    required this.title,
    required this.summary,
    required this.icon,
    required this.accentColor,
    required this.tasks,
  });

  final String level;
  final String title;
  final String summary;
  final IconData icon;
  final Color accentColor;
  final List<String> tasks;
}

class TutorialScreen extends StatefulWidget {
  const TutorialScreen({super.key});

  static Future<void> open(BuildContext context) {
    return Navigator.of(context).push<void>(
      MaterialPageRoute(builder: (_) => const TutorialScreen()),
    );
  }

  @override
  State<TutorialScreen> createState() => _TutorialScreenState();
}

class _TutorialScreenState extends State<TutorialScreen> {
  static const List<_TutorialLesson> _lessons = [
    _TutorialLesson(
      level: 'Básico',
      title: 'Instituições e cores',
      summary: 'Cada banco ou corretora tem sua própria cor exclusiva.',
      icon: LucideIcons.landmark,
      accentColor: AppColors.accentLime,
      tasks: [
        'Escolha seu nome e suas instituições no primeiro uso.',
        'Cadastre novos bancos pelo botão "+ Outros" nos formulários.',
        'Altere a cor exclusiva em Dados -> Instituições financeiras.',
      ],
    ),
    _TutorialLesson(
      level: 'Básico',
      title: 'Saldo por instituição',
      summary: 'O card colorido alterna entre cada conta.',
      icon: LucideIcons.wallet,
      accentColor: AppColors.accentLimeSoft,
      tasks: [
        'Deslize o card de saldo na tela inicial para trocar de banco.',
        'Toque no ícone de olho para ocultar ou mostrar os valores.',
        'Toque no corpo do card para abrir a atividade recente completa.',
      ],
    ),
    _TutorialLesson(
      level: 'Básico',
      title: 'Receitas e despesas',
      summary: 'Registre entradas e saídas ligadas a uma instituição.',
      icon: LucideIcons.arrowLeftRight,
      accentColor: AppColors.incomeBadgeBg,
      tasks: [
        'Informe a instituição de pagamento em despesas à vista.',
        'Categorias e subcategorias recebem cores automáticas (até 15).',
        'Toque em qualquer item para editar ou excluir.',
      ],
    ),
    _TutorialLesson(
      level: 'Intermediário',
      title: 'Atividade recente e filtros',
      summary: 'A lista é global, com busca e filtro por instituição.',
      icon: LucideIcons.listFilter,
      accentColor: AppColors.surfaceNeutral,
      tasks: [
        'Pesquise por título, banco, categoria ou valor.',
        'Filtre por tipo, período personalizado, instituição e pagamento.',
        'Combine filtros de categoria e subcategoria para despesas.',
      ],
    ),
    _TutorialLesson(
      level: 'Intermediário',
      title: 'Gráficos interativos',
      summary: 'Acompanhe receitas, despesas, categorias e crédito.',
      icon: LucideIcons.chartColumn,
      accentColor: AppColors.pastelBlue,
      tasks: [
        'Mensal compara entradas e saídas dos últimos 6 meses.',
        'Categorias alterna entre Despesas e Receitas no slider interno.',
        'Crédito mostra limite comprometido e livre por cartão.',
      ],
    ),
    _TutorialLesson(
      level: 'Intermediário',
      title: 'Cartões e faturas',
      summary: 'Cada cartão tem sua cor, slider e alocação automática.',
      icon: LucideIcons.creditCard,
      accentColor: AppColors.pastelPink,
      tasks: [
        'Deslize o card na aba Crédito para trocar entre seus cartões.',
        'A tela abre automaticamente na próxima fatura não paga.',
        'Deslize a fatura ou use as setas para navegar entre meses.',
        'Ao pagar a fatura, o valor é debitado da instituição do cartão.',
      ],
    ),
    _TutorialLesson(
      level: 'Avançado',
      title: 'Recorrências e confirmações',
      summary: 'Nada altera seu saldo sem sua confirmação.',
      icon: LucideIcons.repeat,
      accentColor: AppColors.accentLimeSoft,
      tasks: [
        'Ative "Repetir todo mês" ao criar uma receita ou despesa.',
        'Confirme ou ajuste o valor quando o lembrete chegar.',
        'Pule um mês específico sem lançar movimentação no saldo.',
      ],
    ),
    _TutorialLesson(
      level: 'Avançado',
      title: 'Investimentos e metas',
      summary: 'Origem, destino, estatísticas e metas personalizadas.',
      icon: LucideIcons.trendingUp,
      accentColor: AppColors.pastelBlue,
      tasks: [
        'Escolha a instituição de origem e a instituição de destino.',
        'Todos os aportes aparecem juntos nas estatísticas e no gráfico.',
        'Toque em uma meta para abrir detalhes e ver quanto falta.',
        'Use o lápis no topo da aba Investimentos para editar ou excluir.',
      ],
    ),
    _TutorialLesson(
      level: 'Avançado',
      title: 'Dados, bloqueio e backup',
      summary: 'Tudo fica 100% offline em um arquivo SQLite único (.db).',
      icon: LucideIcons.database,
      accentColor: AppColors.surfaceNeutral,
      tasks: [
        'Abra Dados e perfil tocando no seu avatar na tela inicial.',
        'Ative uma senha local opcional (hash SHA-256).',
        'Exporte um snapshot .db via VACUUM INTO e restaure quando precisar.',
      ],
    ),
  ];

  final PageController _pageController = PageController();
  int _currentIndex = 0;
  final Map<int, Set<int>> _checkedTasks = {};

  // Estados dos simuladores interativos
  int _demoInstColorHex = InstitutionsDao.institutionPaletteHex.first;
  bool _demoBalanceHidden = false;
  bool _demoCategoryExpense = true;
  double _demoPurchaseDay = 12;
  double _demoClosingDay = 10;
  bool _demoRecurringConfirmed = false;
  String _demoGoalIcon = 'emergency';
  double _demoGoalProgress = 0.62;

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _toggleTask(int lessonIndex, int taskIndex) {
    setState(() {
      final set = _checkedTasks.putIfAbsent(lessonIndex, () => <int>{});
      if (set.contains(taskIndex)) {
        set.remove(taskIndex);
      } else {
        set.add(taskIndex);
      }
    });
  }

  bool _isLessonDone(int lessonIndex) {
    final total = _lessons[lessonIndex].tasks.length;
    return (_checkedTasks[lessonIndex]?.length ?? 0) >= total;
  }

  int get _completedLessonsCount {
    var count = 0;
    for (var i = 0; i < _lessons.length; i++) {
      if (_isLessonDone(i)) count++;
    }
    return count;
  }

  void _goToPage(int index) {
    final clamped = index.clamp(0, _lessons.length - 1);
    _pageController.animateToPage(
      clamped,
      duration: const Duration(milliseconds: 260),
      curve: Curves.easeOutCubic,
    );
  }

  void _showLessonIndexSheet() {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (sheetContext) {
        return Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.screenMargin,
            18,
            AppSpacing.screenMargin,
            24,
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Etapas do guia', style: AppTypography.sectionTitle),
                    CircularIconButton(
                      icon: LucideIcons.x,
                      onTap: () => Navigator.of(sheetContext).pop(),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                ...List.generate(_lessons.length, (i) {
                  final lesson = _lessons[i];
                  final done = _isLessonDone(i);
                  final isCurrent = i == _currentIndex;
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Material(
                      color: isCurrent
                          ? AppColors.accentLime
                          : AppColors.surfaceNeutral,
                      borderRadius: BorderRadius.circular(18),
                      child: InkWell(
                        onTap: () {
                          Navigator.of(sheetContext).pop();
                          _goToPage(i);
                        },
                        borderRadius: BorderRadius.circular(18),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 12,
                          ),
                          child: Row(
                            children: [
                              Icon(
                                done
                                    ? LucideIcons.circleCheck
                                    : lesson.icon,
                                size: 18,
                                color: AppColors.inkBlack,
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  '${i + 1}. ${lesson.title}',
                                  style: AppTypography.itemTitle,
                                ),
                              ),
                              Text(
                                lesson.level,
                                style: AppTypography.subtitle.copyWith(
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  );
                }),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildInteractiveLab(int index) {
    switch (index) {
      case 0:
        final color = Color(_demoInstColorHex);
        final isDark = color.computeLuminance() < 0.45;
        final fg = isDark ? Colors.white : AppColors.inkBlack;
        return _LabBox(
          title: 'Experimente: escolha a cor do card',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: color,
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Minha instituição',
                      style: AppTypography.itemTitle.copyWith(color: fg),
                    ),
                    Text(
                      'R\$ 2.450,00',
                      style: AppTypography.itemAmount.copyWith(color: fg),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: InstitutionsDao.institutionPaletteHex
                    .take(6)
                    .map((hex) {
                  final selected = hex == _demoInstColorHex;
                  return GestureDetector(
                    onTap: () => setState(() => _demoInstColorHex = hex),
                    child: Container(
                      width: 28,
                      height: 28,
                      decoration: BoxDecoration(
                        color: Color(hex),
                        shape: BoxShape.circle,
                        border: selected
                            ? Border.all(color: AppColors.inkBlack, width: 2.5)
                            : null,
                      ),
                    ),
                  );
                }).toList(),
              ),
            ],
          ),
        );

      case 1:
        return _LabBox(
          title: 'Experimente: ocultar saldo',
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Color(_demoInstColorHex),
              borderRadius: BorderRadius.circular(18),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Saldo do banco',
                      style: AppTypography.subtitle.copyWith(
                        color: Colors.white.withValues(alpha: 0.8),
                      ),
                    ),
                    Text(
                      _demoBalanceHidden ? 'R\$ •••••' : 'R\$ 3.180,50',
                      style: AppTypography.cardMetric
                          .copyWith(color: Colors.white),
                    ),
                  ],
                ),
                CircularIconButton(
                  icon: _demoBalanceHidden
                      ? LucideIcons.eyeOff
                      : LucideIcons.eye,
                  backgroundColor: Colors.white.withValues(alpha: 0.2),
                  iconColor: Colors.white,
                  onTap: () => setState(
                    () => _demoBalanceHidden = !_demoBalanceHidden,
                  ),
                ),
              ],
            ),
          ),
        );

      case 2:
        return _LabBox(
          title: 'Pratique agora',
          child: Row(
            children: [
              Expanded(
                child: PillActionButton(
                  label: '+ Despesa',
                  onPressed: () =>
                      unawaited(TransactionFormSheet.showExpense(context)),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: PillActionButton(
                  label: 'Receita',
                  icon: LucideIcons.arrowDownLeft,
                  onPressed: () =>
                      unawaited(TransactionFormSheet.showIncome(context)),
                ),
              ),
            ],
          ),
        );

      case 3:
        return _LabBox(
          title: 'Pratique agora',
          child: PillActionButton(
            label: 'Abrir Atividade recente',
            icon: LucideIcons.listFilter,
            onPressed: () => unawaited(RecentActivityScreen.open(context)),
          ),
        );

      case 4:
        return _LabBox(
          title: 'Experimente: alternar entre Despesas e Receitas',
          child: Column(
            children: [
              Container(
                padding: const EdgeInsets.all(3),
                decoration: const ShapeDecoration(
                  color: AppColors.background,
                  shape: StadiumBorder(),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _DemoTogglePill(
                      label: 'Despesas',
                      selected: _demoCategoryExpense,
                      onTap: () => setState(() => _demoCategoryExpense = true),
                    ),
                    _DemoTogglePill(
                      label: 'Receitas',
                      selected: !_demoCategoryExpense,
                      onTap: () => setState(() => _demoCategoryExpense = false),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              _DemoBarRow(
                label: _demoCategoryExpense ? 'Alimentação' : 'Salário',
                ratio: _demoCategoryExpense ? 0.65 : 0.85,
                color: _demoCategoryExpense
                    ? const Color(0xFFE67E22)
                    : AppColors.incomeBadgeIcon,
              ),
              const SizedBox(height: 6),
              _DemoBarRow(
                label: _demoCategoryExpense ? 'Transporte' : 'Extra',
                ratio: _demoCategoryExpense ? 0.35 : 0.25,
                color: _demoCategoryExpense
                    ? const Color(0xFFF39C12)
                    : const Color(0xFF00897B),
              ),
            ],
          ),
        );

      case 5:
        final nextMonth = _demoPurchaseDay.round() >= _demoClosingDay.round();
        return _LabBox(
          title: 'Simulador de fechamento de fatura',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Dia da compra: ${_demoPurchaseDay.round()}',
                style: AppTypography.subtitle,
              ),
              Slider(
                min: 1,
                max: 31,
                divisions: 30,
                value: _demoPurchaseDay,
                activeColor: AppColors.progressFill,
                onChanged: (v) => setState(() => _demoPurchaseDay = v),
              ),
              Text(
                'Dia de fechamento: ${_demoClosingDay.round()}',
                style: AppTypography.subtitle,
              ),
              Slider(
                min: 1,
                max: 31,
                divisions: 30,
                value: _demoClosingDay,
                activeColor: AppColors.inkBlack,
                onChanged: (v) => setState(() => _demoClosingDay = v),
              ),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: nextMonth
                      ? AppColors.pastelPink
                      : AppColors.accentLimeSoft,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Text(
                  nextMonth
                      ? 'Compra no dia ${_demoPurchaseDay.round()} (>= ${_demoClosingDay.round()}): entra na fatura do MÊS SEGUINTE.'
                      : 'Compra antes do dia ${_demoClosingDay.round()}: entra na fatura do MÊS ATUAL.',
                  style: AppTypography.button(color: AppColors.inkBlack)
                      .copyWith(fontSize: 12.5),
                ),
              ),
            ],
          ),
        );

      case 6:
        final balanceCents = _demoRecurringConfirmed ? 185000 : 200000;
        return _LabBox(
          title: 'Simulador de confirmação manual',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Saldo simulado', style: AppTypography.subtitle),
                  Text(
                    CurrencyFormatter.formatCents(balanceCents),
                    style: AppTypography.itemAmount,
                  ),
                ],
              ),
              const SizedBox(height: 10),
              PillActionButton(
                label: _demoRecurringConfirmed
                    ? 'Internet confirmada (-R\$ 150,00)'
                    : 'Confirmar Internet (R\$ 150,00)',
                icon: _demoRecurringConfirmed
                    ? LucideIcons.circleCheck
                    : LucideIcons.bellRing,
                backgroundColor: _demoRecurringConfirmed
                    ? AppColors.accentLime
                    : AppColors.inkBlack,
                foregroundColor: _demoRecurringConfirmed
                    ? AppColors.inkBlack
                    : AppColors.textOnDark,
                onPressed: () => setState(
                  () => _demoRecurringConfirmed = !_demoRecurringConfirmed,
                ),
              ),
              const SizedBox(height: 8),
              TextButton(
                onPressed: () => unawaited(RecurringScreen.open(context)),
                child: Text(
                  'Abrir Recorrências reais',
                  style: AppTypography.sectionLink,
                ),
              ),
            ],
          ),
        );

      case 7:
        const targetCents = 1000000; // R$ 10.000
        final currentCents = (targetCents * _demoGoalProgress).round();
        final remainingCents = targetCents - currentCents;
        return _LabBox(
          title: 'Simulador de meta com ícone personalizado',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: investmentGoalIconSpecs.take(4).map((spec) {
                  final selected = spec.key == _demoGoalIcon;
                  return GestureDetector(
                    onTap: () => setState(() => _demoGoalIcon = spec.key),
                    child: Container(
                      padding: const EdgeInsets.all(2),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(14),
                        border: selected
                            ? Border.all(color: AppColors.inkBlack, width: 2)
                            : Border.all(color: Colors.transparent, width: 2),
                      ),
                      child: InvestmentGoalIcon(iconKey: spec.key, size: 38),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 10),
              Slider(
                value: _demoGoalProgress,
                activeColor: AppColors.inkBlack,
                onChanged: (v) => setState(() => _demoGoalProgress = v),
              ),
              Text(
                '${(_demoGoalProgress * 100).round()}% concluído • Falta ${CurrencyFormatter.formatCents(remainingCents)}',
                style: AppTypography.subtitleTabular.copyWith(
                  color: AppColors.inkBlack,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        );

      case 8:
      default:
        return _LabBox(
          title: 'Pratique agora',
          child: PillActionButton(
            label: 'Abrir Dados e perfil',
            icon: LucideIcons.database,
            onPressed: () => unawaited(BackupScreen.open(context)),
          ),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final progressRatio = (_currentIndex + 1) / _lessons.length;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.screenMargin,
                    16,
                    AppSpacing.screenMargin,
                    8,
                  ),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          CircularIconButton(
                            icon: LucideIcons.arrowLeft,
                            onTap: () => Navigator.of(context).pop(),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Guia interativo',
                                  style: AppTypography.greeting,
                                ),
                                Text(
                                  'Etapa ${_currentIndex + 1} de ${_lessons.length} • $_completedLessonsCount concluídas',
                                  style: AppTypography.subtitle,
                                ),
                              ],
                            ),
                          ),
                          CircularIconButton(
                            icon: LucideIcons.list,
                            tooltip: 'Índice do guia',
                            onTap: _showLessonIndexSheet,
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(99),
                        child: LinearProgressIndicator(
                          value: progressRatio,
                          minHeight: 7,
                          backgroundColor: AppColors.surfaceNeutral,
                          valueColor: const AlwaysStoppedAnimation<Color>(
                            AppColors.inkBlack,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: PageView.builder(
                    controller: _pageController,
                    itemCount: _lessons.length,
                    onPageChanged: (idx) =>
                        setState(() => _currentIndex = idx),
                    itemBuilder: (context, index) {
                      final lesson = _lessons[index];
                      final checkedSet = _checkedTasks[index] ?? const {};

                      return SingleChildScrollView(
                        padding: const EdgeInsets.fromLTRB(
                          AppSpacing.screenMargin,
                          12,
                          AppSpacing.screenMargin,
                          16,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Container(
                              padding:
                                  const EdgeInsets.all(AppSpacing.cardPadding),
                              decoration: BoxDecoration(
                                color: lesson.accentColor,
                                borderRadius: BorderRadius.circular(
                                  AppSpacing.cardRadius,
                                ),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Container(
                                        width: 44,
                                        height: 44,
                                        decoration: const BoxDecoration(
                                          color: AppColors.inkBlack,
                                          shape: BoxShape.circle,
                                        ),
                                        alignment: Alignment.center,
                                        child: Icon(
                                          lesson.icon,
                                          size: 20,
                                          color: AppColors.accentLime,
                                        ),
                                      ),
                                      const SizedBox(width: 12),
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 12,
                                          vertical: 5,
                                        ),
                                        decoration: const ShapeDecoration(
                                          color: AppColors.background,
                                          shape: StadiumBorder(),
                                        ),
                                        child: Text(
                                          lesson.level,
                                          style: AppTypography.button(
                                            color: AppColors.inkBlack,
                                          ).copyWith(fontSize: 12),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 14),
                                  Text(
                                    lesson.title,
                                    style: AppTypography.greeting,
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    lesson.summary,
                                    style: AppTypography.subtitle.copyWith(
                                      color: AppColors.inkBlack,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 16),
                            _buildInteractiveLab(index),
                            const SizedBox(height: 16),
                            Text(
                              'Checklist desta etapa',
                              style: AppTypography.sectionTitle,
                            ),
                            const SizedBox(height: 8),
                            ...List.generate(lesson.tasks.length, (taskIdx) {
                              final checked = checkedSet.contains(taskIdx);
                              return Padding(
                                padding: const EdgeInsets.only(bottom: 8),
                                child: Material(
                                  color: checked
                                      ? AppColors.accentLimeSoft
                                      : AppColors.surfaceNeutral,
                                  borderRadius: BorderRadius.circular(18),
                                  clipBehavior: Clip.antiAlias,
                                  child: InkWell(
                                    onTap: () => _toggleTask(index, taskIdx),
                                    child: Padding(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 14,
                                        vertical: 13,
                                      ),
                                      child: Row(
                                        children: [
                                          Icon(
                                            checked
                                                ? LucideIcons.circleCheck
                                                : LucideIcons.circle,
                                            size: 20,
                                            color: AppColors.inkBlack,
                                          ),
                                          const SizedBox(width: 12),
                                          Expanded(
                                            child: Text(
                                              lesson.tasks[taskIdx],
                                              style: AppTypography.subtitle
                                                  .copyWith(
                                                color: AppColors.inkBlack,
                                                decoration: checked
                                                    ? TextDecoration.lineThrough
                                                    : null,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                              );
                            }),
                          ],
                        ),
                      );
                    },
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.screenMargin,
                    8,
                    AppSpacing.screenMargin,
                    20,
                  ),
                  child: Row(
                    children: [
                      if (_currentIndex > 0) ...[
                        Expanded(
                          child: PillActionButton(
                            label: 'Anterior',
                            icon: LucideIcons.arrowLeft,
                            backgroundColor: AppColors.surfaceNeutral,
                            foregroundColor: AppColors.inkBlack,
                            onPressed: () => _goToPage(_currentIndex - 1),
                          ),
                        ),
                        const SizedBox(width: 12),
                      ],
                      Expanded(
                        child: PillActionButton(
                          label: _currentIndex == _lessons.length - 1
                              ? 'Concluir guia'
                              : 'Próxima',
                          icon: _currentIndex == _lessons.length - 1
                              ? LucideIcons.check
                              : LucideIcons.arrowRight,
                          onPressed: () {
                            if (_currentIndex == _lessons.length - 1) {
                              Navigator.of(context).pop();
                            } else {
                              _goToPage(_currentIndex + 1);
                            }
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _LabBox extends StatelessWidget {
  const _LabBox({
    required this.title,
    required this.child,
  });

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surfaceNeutral,
        borderRadius: BorderRadius.circular(22),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(title, style: AppTypography.itemTitle),
          const SizedBox(height: 12),
          child,
        ],
      ),
    );
  }
}

class _DemoTogglePill extends StatelessWidget {
  const _DemoTogglePill({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
        decoration: ShapeDecoration(
          color: selected ? AppColors.inkBlack : Colors.transparent,
          shape: const StadiumBorder(),
        ),
        child: Text(
          label,
          style: AppTypography.button(
            color: selected ? AppColors.textOnDark : AppColors.inkBlack,
          ).copyWith(fontSize: 12.5),
        ),
      ),
    );
  }
}

class _DemoBarRow extends StatelessWidget {
  const _DemoBarRow({
    required this.label,
    required this.ratio,
    required this.color,
  });

  final String label;
  final double ratio;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        SizedBox(
          width: 92,
          child: Text(
            label,
            style: AppTypography.subtitle.copyWith(color: AppColors.inkBlack),
          ),
        ),
        Expanded(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(99),
            child: LinearProgressIndicator(
              value: ratio,
              minHeight: 10,
              backgroundColor: AppColors.background,
              valueColor: AlwaysStoppedAnimation<Color>(color),
            ),
          ),
        ),
      ],
    );
  }
}
