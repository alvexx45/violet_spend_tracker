import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../core/database/app_database.dart';
import '../../core/database/providers/database_providers.dart';
import '../../core/notifications/notification_service.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/app_typography.dart';
import '../../core/utils/password_hasher.dart';
import '../../core/widgets/floating_pill_nav_bar.dart';
import '../../core/widgets/pill_action_button.dart';
import '../cards/cards_screen.dart';
import '../collections/collections_screen.dart';
import '../home/home_screen.dart';
import '../investments/investments_screen.dart';
import '../onboarding/onboarding_screen.dart';

class AppShellScreen extends ConsumerStatefulWidget {
  const AppShellScreen({super.key});

  @override
  ConsumerState<AppShellScreen> createState() => _AppShellScreenState();
}

class _AppShellScreenState extends ConsumerState<AppShellScreen> {
  static const List<Widget> _pages = [
    HomeScreen(),
    CardsScreen(),
    CollectionsScreen(),
    InvestmentsScreen(),
  ];

  late final PageController _pageController;
  bool _syncedNotifications = false;

  @override
  void initState() {
    super.initState();
    _pageController = PageController(
      initialPage: ref.read(activeNavigationTabProvider).clamp(0, _pages.length - 1),
    );
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final currentTab = ref.watch(activeNavigationTabProvider);
    final userAsync = ref.watch(activeUserProvider);
    final unlocked = ref.watch(sessionUnlockedProvider);
    final recurringAsync = ref.watch(recurringTransactionsProvider);
    final pendingInvoicesAsync = ref.watch(pendingInvoicesProvider);

    ref.listen<int>(activeNavigationTabProvider, (previous, next) {
      final safeNext = next.clamp(0, _pages.length - 1);
      if (_pageController.hasClients) {
        final currentPage = _pageController.page?.round() ?? safeNext;
        if (currentPage != safeNext) {
          unawaited(
            _pageController.animateToPage(
              safeNext,
              duration: const Duration(milliseconds: 240),
              curve: Curves.easeOutCubic,
            ),
          );
        }
      }
    });

    final user = userAsync.value;
    if (user == null) {
      return const Scaffold(
        backgroundColor: AppColors.background,
        body: Center(child: CircularProgressIndicator()),
      );
    }

    if (!user.onboardingCompleted) {
      return OnboardingScreen(user: user);
    }

    final requiresUnlock = user.password.isNotEmpty && !unlocked;
    if (requiresUnlock) {
      return _LocalLockScreen(user: user);
    }

    if (!_syncedNotifications &&
        recurringAsync.hasValue &&
        pendingInvoicesAsync.hasValue) {
      _syncedNotifications = true;
      unawaited(
        NotificationService.instance.syncRelevantNotifications(
          recurringItems: recurringAsync.value ?? const [],
          pendingInvoices: pendingInvoicesAsync.value ?? const [],
        ),
      );
    }

    final safeIndex = currentTab.clamp(0, _pages.length - 1);
    final isWide = MediaQuery.sizeOf(context).width >= 840;

    if (isWide) {
      return Scaffold(
        backgroundColor: AppColors.background,
        body: SafeArea(
          child: Row(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 20, 0, 20),
                child: _DesktopSideNav(
                  currentIndex: safeIndex,
                  onSelected: (index) =>
                      ref.read(activeNavigationTabProvider.notifier).setTab(index),
                ),
              ),
              Expanded(
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 920),
                    child: IndexedStack(
                      index: safeIndex,
                      children: _pages,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      extendBody: true,
      backgroundColor: AppColors.background,
      body: PageView(
        controller: _pageController,
        onPageChanged: (index) {
          if (ref.read(activeNavigationTabProvider) != index) {
            ref.read(activeNavigationTabProvider.notifier).setTab(index);
          }
        },
        children: _pages,
      ),
      bottomNavigationBar: FloatingPillNavBar(
        currentIndex: safeIndex,
        onSelected: (index) =>
            ref.read(activeNavigationTabProvider.notifier).setTab(index),
      ),
    );
  }
}

class _DesktopSideNav extends StatelessWidget {
  const _DesktopSideNav({
    required this.currentIndex,
    required this.onSelected,
  });

  final int currentIndex;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    const items = [
      (icon: LucideIcons.house, label: 'Início'),
      (icon: LucideIcons.creditCard, label: 'Crédito'),
      (icon: LucideIcons.folderKanban, label: 'Coleções'),
      (icon: LucideIcons.trendingUp, label: 'Investimentos'),
    ];

    return Container(
      width: 212,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.inkBlack,
        borderRadius: BorderRadius.circular(28),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(8, 10, 8, 22),
            child: Row(
              children: [
                Container(
                  width: 34,
                  height: 34,
                  decoration: const BoxDecoration(
                    color: AppColors.accentLime,
                    shape: BoxShape.circle,
                  ),
                  alignment: Alignment.center,
                  child: const Icon(
                    LucideIcons.wallet,
                    size: 17,
                    color: AppColors.inkBlack,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Violet Finance Tracker',
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.itemTitle.copyWith(
                      color: AppColors.textOnDark,
                      fontSize: 13.5,
                    ),
                  ),
                ),
              ],
            ),
          ),
          ...List.generate(items.length, (index) {
            final item = items[index];
            final selected = index == currentIndex;
            return Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Material(
                color: selected ? AppColors.accentLime : Colors.transparent,
                shape: const StadiumBorder(),
                child: InkWell(
                  onTap: () => onSelected(index),
                  customBorder: const StadiumBorder(),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 12,
                    ),
                    child: Row(
                      children: [
                        Icon(
                          item.icon,
                          size: 18,
                          color: selected
                              ? AppColors.inkBlack
                              : AppColors.textOnDark,
                        ),
                        const SizedBox(width: 10),
                        Text(
                          item.label,
                          style: AppTypography.button(
                            color: selected
                                ? AppColors.inkBlack
                                : AppColors.textOnDark,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          }),
          const Spacer(),
          Padding(
            padding: const EdgeInsets.all(8),
            child: Text(
              '100% offline',
              style: AppTypography.subtitle.copyWith(
                color: Colors.white.withValues(alpha: 0.55),
                fontSize: 12,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _LocalLockScreen extends ConsumerStatefulWidget {
  const _LocalLockScreen({required this.user});

  final User user;

  @override
  ConsumerState<_LocalLockScreen> createState() => _LocalLockScreenState();
}

class _LocalLockScreenState extends ConsumerState<_LocalLockScreen> {
  final _passwordController = TextEditingController();
  String? _errorText;

  @override
  void dispose() {
    _passwordController.dispose();
    super.dispose();
  }

  void _tryUnlock() {
    final ok = PasswordHasher.verify(
      _passwordController.text,
      widget.user.password,
    );
    if (ok) {
      ref.read(sessionUnlockedProvider.notifier).unlock();
    } else {
      setState(() => _errorText = 'Senha incorreta.');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.screenMargin),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 380),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Center(
                    child: Container(
                      width: 56,
                      height: 56,
                      decoration: const BoxDecoration(
                        color: AppColors.accentLime,
                        shape: BoxShape.circle,
                      ),
                      alignment: Alignment.center,
                      child: const Icon(
                        LucideIcons.lock,
                        size: 24,
                        color: AppColors.inkBlack,
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),
                  Text(
                    'Olá, ${widget.user.name}',
                    textAlign: TextAlign.center,
                    style: AppTypography.greeting,
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Digite sua senha local para acessar seus dados.',
                    textAlign: TextAlign.center,
                    style: AppTypography.subtitle,
                  ),
                  const SizedBox(height: 24),
                  TextField(
                    controller: _passwordController,
                    obscureText: true,
                    autofocus: true,
                    onSubmitted: (_) => _tryUnlock(),
                    style: AppTypography.itemTitle,
                    decoration: InputDecoration(
                      hintText: 'Senha ou PIN',
                      errorText: _errorText,
                    ),
                  ),
                  const SizedBox(height: 16),
                  PillActionButton(
                    label: 'Desbloquear',
                    icon: LucideIcons.lockOpen,
                    onPressed: _tryUnlock,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
