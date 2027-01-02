import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:path/path.dart' as p;

import '../../core/database/app_database.dart';
import '../../core/database/daos/categories_dao.dart';
import '../../core/database/daos/institutions_dao.dart';
import '../../core/database/providers/database_providers.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/app_typography.dart';
import '../../core/utils/date_formatter.dart';
import '../../core/widgets/circular_icon_button.dart';
import '../../core/widgets/pill_action_button.dart';
import '../../core/widgets/section_header.dart';
import '../categories/categories_sheet.dart';
import '../recurring/recurring_screen.dart';
import '../scheduled/scheduled_screen.dart';

class BackupScreen extends ConsumerStatefulWidget {
  const BackupScreen({super.key});

  static Future<void> open(BuildContext context) {
    return Navigator.of(context).push<void>(
      MaterialPageRoute(builder: (_) => const BackupScreen()),
    );
  }

  @override
  ConsumerState<BackupScreen> createState() => _BackupScreenState();
}

class _BackupScreenState extends ConsumerState<BackupScreen> {
  bool _isExporting = false;
  bool _isRestoring = false;

  Future<void> _exportDatabase() async {
    setState(() => _isExporting = true);
    try {
      final db = ref.read(appDatabaseProvider);
      final backupService = ref.read(databaseBackupServiceProvider);
      await backupService.exportAndShare(db);
      ref.invalidate(databaseFileStatsProvider);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Backup SQLite (.db) gerado com sucesso.'),
          ),
        );
      }
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Falha ao exportar backup: $error')),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isExporting = false);
      }
    }
  }

  Future<void> _restoreDatabase() async {
    final backupService = ref.read(databaseBackupServiceProvider);
    final pickedFile = await backupService.pickBackupFile();
    if (pickedFile == null || !mounted) {
      return;
    }

    final fileName = p.basename(pickedFile.path);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text('Restaurar backup?', style: AppTypography.sectionTitle),
          content: Text(
            'A conexão atual será encerrada e seus dados locais serão substituídos pelo arquivo "$fileName".',
            style: AppTypography.subtitle.copyWith(color: AppColors.inkBlack),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: Text('Cancelar', style: AppTypography.sectionLink),
            ),
            PillActionButton(
              label: 'Restaurar',
              backgroundColor: AppColors.dangerText,
              onPressed: () => Navigator.of(dialogContext).pop(true),
            ),
          ],
        );
      },
    );

    if (confirmed != true) {
      return;
    }

    setState(() => _isRestoring = true);
    try {
      final activeDb = ref.read(appDatabaseProvider);
      await backupService.restoreFromFile(
        sourceFile: pickedFile,
        closeActiveDatabase: activeDb.close,
      );

      ref.invalidate(appDatabaseProvider);
      ref.invalidate(selectedCardCodeProvider);
      ref.invalidate(databaseFileStatsProvider);
      ref.read(sessionUnlockedProvider.notifier).lock();

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Backup restaurado com sucesso.'),
          ),
        );
      }
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Falha na restauração: $error')),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isRestoring = false);
      }
    }
  }

  void _openEditProfileSheet(BuildContext context, User user) {
    final nameCtrl = TextEditingController(text: user.name);
    final pinCtrl = TextEditingController();

    unawaited(
      showModalBottomSheet<void>(
        context: context,
        isScrollControlled: true,
        useSafeArea: true,
        builder: (sheetContext) {
          return Padding(
            padding: EdgeInsets.fromLTRB(
              AppSpacing.screenMargin,
              18,
              AppSpacing.screenMargin,
              MediaQuery.viewInsetsOf(sheetContext).bottom + 28,
            ),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Perfil e bloqueio',
                          style: AppTypography.sectionTitle),
                      CircularIconButton(
                        icon: LucideIcons.x,
                        onTap: () => Navigator.of(sheetContext).pop(),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  Text('Nome exibido na saudação',
                      style: AppTypography.subtitle),
                  const SizedBox(height: 6),
                  TextField(
                    controller: nameCtrl,
                    textCapitalization: TextCapitalization.words,
                    style: AppTypography.itemTitle,
                  ),
                  const SizedBox(height: 14),
                  Text(
                    user.password.isEmpty
                        ? 'Definir senha/PIN local (opcional)'
                        : 'Nova senha/PIN local (deixe vazio para manter)',
                    style: AppTypography.subtitle,
                  ),
                  const SizedBox(height: 6),
                  TextField(
                    controller: pinCtrl,
                    obscureText: true,
                    style: AppTypography.itemTitle,
                    decoration: const InputDecoration(
                      hintText: 'Bloqueio 100% offline',
                    ),
                  ),
                  if (user.password.isNotEmpty) ...[
                    const SizedBox(height: 10),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: TextButton.icon(
                        onPressed: () async {
                          final db = ref.read(appDatabaseProvider);
                          await db.usersDao.updateLockPassword(
                            userCode: user.code,
                            plainPassword: '',
                          );
                          if (sheetContext.mounted) {
                            Navigator.of(sheetContext).pop();
                          }
                        },
                        icon: const Icon(
                          LucideIcons.lockOpen,
                          size: 16,
                          color: AppColors.dangerText,
                        ),
                        label: Text(
                          'Remover bloqueio por senha',
                          style:
                              AppTypography.button(color: AppColors.dangerText),
                        ),
                      ),
                    ),
                  ],
                  const SizedBox(height: 20),
                  PillActionButton(
                    label: 'Salvar',
                    icon: LucideIcons.check,
                    onPressed: () async {
                      if (nameCtrl.text.trim().isEmpty) return;
                      final db = ref.read(appDatabaseProvider);
                      await db.usersDao.updateName(
                        userCode: user.code,
                        name: nameCtrl.text,
                      );
                      if (pinCtrl.text.trim().isNotEmpty) {
                        await db.usersDao.updateLockPassword(
                          userCode: user.code,
                          plainPassword: pinCtrl.text,
                        );
                        ref.read(sessionUnlockedProvider.notifier).unlock();
                      }
                      if (sheetContext.mounted) {
                        Navigator.of(sheetContext).pop();
                      }
                    },
                  ),
                ],
              ),
            ),
          );
        },
      ).whenComplete(() {
        Future<void>.delayed(const Duration(milliseconds: 400), () {
          nameCtrl.dispose();
          pinCtrl.dispose();
        });
      }),
    );
  }

  void _openInstitutionsManager(BuildContext context) {
    final addController = TextEditingController();
    unawaited(
      showModalBottomSheet<void>(
        context: context,
        isScrollControlled: true,
        useSafeArea: true,
        builder: (sheetContext) {
          return Consumer(
            builder: (context, modalRef, _) {
              final institutions =
                  modalRef.watch(userInstitutionsProvider).value ?? const [];
              return Padding(
                padding: EdgeInsets.fromLTRB(
                  AppSpacing.screenMargin,
                  18,
                  AppSpacing.screenMargin,
                  MediaQuery.viewInsetsOf(sheetContext).bottom + 28,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Instituições financeiras',
                            style: AppTypography.sectionTitle),
                        CircularIconButton(
                          icon: LucideIcons.x,
                          onTap: () => Navigator.of(sheetContext).pop(),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: addController,
                            textCapitalization: TextCapitalization.words,
                            style: AppTypography.itemTitle,
                            decoration: const InputDecoration(
                              hintText: 'Nova instituição (ex.: Rico, Nomad)',
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        CircularIconButton(
                          icon: LucideIcons.plus,
                          backgroundColor: AppColors.inkBlack,
                          iconColor: AppColors.textOnDark,
                          onTap: () async {
                            final name = addController.text.trim();
                            if (name.isEmpty) return;
                            final db = modalRef.read(appDatabaseProvider);
                            final userCode =
                                await modalRef.read(activeUserCodeProvider.future);
                            await db.institutionsDao.addInstitution(
                              userCode: userCode,
                              name: name,
                            );
                            addController.clear();
                          },
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    if (institutions.isEmpty)
                      Text(
                        'Nenhuma instituição cadastrada.',
                        style: AppTypography.subtitle,
                      )
                    else
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: institutions.map((inst) {
                          return GestureDetector(
                            onTap: () => _pickInstitutionColor(
                              sheetContext,
                              modalRef,
                              inst,
                              institutions,
                            ),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 13,
                                vertical: 8,
                              ),
                              decoration: const ShapeDecoration(
                                color: AppColors.surfaceNeutral,
                                shape: StadiumBorder(),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Container(
                                    width: 11,
                                    height: 11,
                                    decoration: BoxDecoration(
                                      color: Color(inst.colorHex),
                                      shape: BoxShape.circle,
                                    ),
                                  ),
                                  const SizedBox(width: 7),
                                  Text(
                                    inst.name,
                                    style: AppTypography.button(
                                      color: AppColors.inkBlack,
                                    ),
                                  ),
                                  const SizedBox(width: 6),
                                  GestureDetector(
                                    onTap: () async {
                                      final db =
                                          modalRef.read(appDatabaseProvider);
                                      await db.institutionsDao
                                          .deleteInstitution(inst.code);
                                    },
                                    child: const Icon(
                                      LucideIcons.x,
                                      size: 14,
                                      color: AppColors.textSecondary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        'Toque em uma instituição para alterar a cor exclusiva dela.',
                        style: AppTypography.subtitle.copyWith(fontSize: 12),
                      ),
                  ],
                ),
              );
            },
          );
        },
      ).whenComplete(() {
        Future<void>.delayed(
          const Duration(milliseconds: 400),
          addController.dispose,
        );
      }),
    );
  }

  Future<void> _pickInstitutionColor(
    BuildContext context,
    WidgetRef modalRef,
    FinancialInstitution inst,
    List<FinancialInstitution> allInstitutions,
  ) async {
    final usedColors = allInstitutions
        .where((i) => i.code != inst.code)
        .map((i) => i.colorHex)
        .toSet();
    final availableColors = InstitutionsDao.institutionPaletteHex
        .where((hex) => !usedColors.contains(hex) || hex == inst.colorHex)
        .toList();

    final picked = await showDialog<int>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text(
            'Cor de ${inst.name}',
            style: AppTypography.sectionTitle,
          ),
          content: Wrap(
            spacing: 10,
            runSpacing: 10,
            children: availableColors.map((hex) {
              final selected = hex == inst.colorHex;
              return GestureDetector(
                onTap: () => Navigator.of(dialogContext).pop(hex),
                child: Container(
                  width: 34,
                  height: 34,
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
                          size: 16,
                          color: Colors.white,
                        )
                      : null,
                ),
              );
            }).toList(),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: Text('Cancelar', style: AppTypography.sectionLink),
            ),
          ],
        );
      },
    );

    if (picked != null && picked != inst.colorHex) {
      final db = modalRef.read(appDatabaseProvider);
      await db.institutionsDao.updateInstitutionColor(
        code: inst.code,
        userCode: inst.userCode,
        colorHex: picked,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final statsAsync = ref.watch(databaseFileStatsProvider);
    final userAsync = ref.watch(activeUserProvider);
    final categories =
        ref.watch(expenseCategoriesWithSubsProvider).value ?? const [];
    final institutions = ref.watch(userInstitutionsProvider).value ?? const [];
    final recurring = ref.watch(recurringTransactionsProvider).value ?? const [];
    final scheduled = ref.watch(scheduledTransactionsProvider).value ?? const [];
    final user = userAsync.value;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.screenMargin,
            16,
            AppSpacing.screenMargin,
            36,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  CircularIconButton(
                    icon: LucideIcons.arrowLeft,
                    onTap: () => Navigator.of(context).pop(),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text('Dados e perfil', style: AppTypography.greeting),
                  ),
                ],
              ),
              const SizedBox(height: 20),

              // Perfil simplificado (apenas nome e ID)
              if (user != null) ...[
                Container(
                  padding: const EdgeInsets.all(AppSpacing.cardPadding),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceNeutral,
                    borderRadius: BorderRadius.circular(AppSpacing.cardRadius),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: AppSpacing.circleSize,
                        height: AppSpacing.circleSize,
                        decoration: const BoxDecoration(
                          color: AppColors.accentLime,
                          shape: BoxShape.circle,
                        ),
                        alignment: Alignment.center,
                        child: Icon(
                          user.password.isEmpty
                              ? LucideIcons.user
                              : LucideIcons.lock,
                          size: 19,
                          color: AppColors.inkBlack,
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(user.name, style: AppTypography.itemTitle),
                            Text(
                              user.password.isEmpty
                                  ? 'ID #${user.code} • Sem bloqueio ativo'
                                  : 'ID #${user.code} • Bloqueio local ativo',
                              style: AppTypography.subtitle,
                            ),
                          ],
                        ),
                      ),
                      CircularIconButton(
                        icon: LucideIcons.pencil,
                        backgroundColor: AppColors.background,
                        onTap: () => _openEditProfileSheet(context, user),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.sectionGap),
              ],

              const SectionHeader(title: 'Organização financeira'),
              const SizedBox(height: 12),
              _SettingsActionTile(
                icon: LucideIcons.tags,
                title: 'Categorias e subcategorias',
                subtitle:
                    '${categories.length} de ${CategoriesDao.maxCategoriesPerUser} categorias cadastradas',
                onTap: () => unawaited(CategoriesManagerSheet.show(context)),
              ),
              const SizedBox(height: 10),
              _SettingsActionTile(
                icon: LucideIcons.landmark,
                title: 'Instituições financeiras',
                subtitle: '${institutions.length} instituições salvas',
                onTap: () => _openInstitutionsManager(context),
              ),
              const SizedBox(height: 10),
              _SettingsActionTile(
                icon: LucideIcons.repeat,
                title: 'Despesas e receitas recorrentes',
                subtitle: '${recurring.length} recorrências configuradas',
                onTap: () => unawaited(RecurringScreen.open(context)),
              ),
              const SizedBox(height: 10),
              _SettingsActionTile(
                icon: LucideIcons.calendarClock,
                title: 'Pagamentos e receitas programados',
                subtitle: '${scheduled.length} agendamentos pendentes',
                onTap: () => unawaited(ScheduledScreen.open(context)),
              ),

              const SizedBox(height: AppSpacing.sectionGap),

              // Resumo do banco offline (sem exibir caminho do arquivo)
              const SectionHeader(title: 'Backup e restauração'),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(AppSpacing.cardPadding),
                decoration: BoxDecoration(
                  color: AppColors.pastelBlue,
                  borderRadius: BorderRadius.circular(AppSpacing.cardRadius),
                ),
                child: statsAsync.when(
                  loading: () => const Padding(
                    padding: EdgeInsets.symmetric(vertical: 16),
                    child: Center(child: CircularProgressIndicator()),
                  ),
                  error: (err, _) => Text(
                    'Erro ao consultar dados locais: $err',
                    style: AppTypography.subtitle,
                  ),
                  data: (stats) {
                    return Row(
                      children: [
                        Container(
                          width: AppSpacing.circleSize,
                          height: AppSpacing.circleSize,
                          decoration: const BoxDecoration(
                            color: AppColors.inkBlack,
                            shape: BoxShape.circle,
                          ),
                          alignment: Alignment.center,
                          child: const Icon(
                            LucideIcons.database,
                            size: 19,
                            color: AppColors.accentLime,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Armazenamento 100% offline',
                                style: AppTypography.itemTitle,
                              ),
                              Text(
                                'Tamanho: ${stats.formattedSize} • ${stats.totalRecords} registros',
                                style: AppTypography.subtitleTabular,
                              ),
                              if (stats.lastModified != null)
                                Text(
                                  'Última gravação: ${DateFormatter.formatDateTime(stats.lastModified!)}',
                                  style: AppTypography.subtitle,
                                ),
                            ],
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),
              const SizedBox(height: 14),
              PillActionButton(
                label: 'Exportar backup (.db)',
                icon: LucideIcons.share2,
                isLoading: _isExporting,
                onPressed: _exportDatabase,
              ),
              const SizedBox(height: 10),
              PillActionButton(
                label: 'Restaurar backup (.db)',
                icon: LucideIcons.upload,
                backgroundColor: AppColors.surfaceNeutral,
                foregroundColor: AppColors.inkBlack,
                isLoading: _isRestoring,
                onPressed: _restoreDatabase,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SettingsActionTile extends StatelessWidget {
  const _SettingsActionTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.surfaceNeutral,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: const BoxDecoration(
                color: AppColors.background,
                shape: BoxShape.circle,
              ),
              alignment: Alignment.center,
              child: Icon(icon, size: 18, color: AppColors.inkBlack),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: AppTypography.itemTitle),
                  Text(subtitle, style: AppTypography.subtitle),
                ],
              ),
            ),
            const Icon(
              LucideIcons.chevronRight,
              size: 18,
              color: AppColors.textSecondary,
            ),
          ],
        ),
      ),
    );
  }
}
