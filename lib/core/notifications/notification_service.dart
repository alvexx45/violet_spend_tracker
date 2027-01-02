import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

import '../database/app_database.dart';
import '../database/enums.dart';
import '../database/models/financial_models.dart';
import '../utils/currency_formatter.dart';
import '../utils/date_formatter.dart';

class NotificationService {
  NotificationService._();

  static final NotificationService instance = NotificationService._();

  static const String _channelId = 'violet_spend_alerts_v2';
  static const String _channelName = 'Alertas do Violet Finance Tracker';
  static const String _channelDescription =
      'Lembretes de lançamentos recorrentes e vencimentos de faturas com toque personalizado.';
  static const String _customSoundName = 'violet_chime';

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();
  bool _initialized = false;

  Future<void> initialize() async {
    if (_initialized ||
        kIsWeb ||
        defaultTargetPlatform != TargetPlatform.android) {
      return;
    }

    tz.initializeTimeZones();
    try {
      tz.setLocalLocation(tz.getLocation('America/Sao_Paulo'));
    } catch (_) {
      // Fallback to default timezone if lookup fails.
    }

    const androidInit = AndroidInitializationSettings('@mipmap/ic_launcher');
    const settings = InitializationSettings(android: androidInit);
    await _plugin.initialize(settings);

    final androidPlugin = _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    if (androidPlugin != null) {
      await androidPlugin.createNotificationChannel(
        const AndroidNotificationChannel(
          _channelId,
          _channelName,
          description: _channelDescription,
          importance: Importance.max,
          playSound: true,
          sound: RawResourceAndroidNotificationSound(_customSoundName),
          enableVibration: true,
        ),
      );
    }

    _initialized = true;
  }

  Future<bool> ensurePermissionGranted() async {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) {
      return false;
    }
    await initialize();
    final androidPlugin = _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    if (androidPlugin == null) {
      return false;
    }
    final alreadyEnabled = await androidPlugin.areNotificationsEnabled() ?? false;
    if (alreadyEnabled) {
      return true;
    }
    final granted = await androidPlugin.requestNotificationsPermission() ?? false;
    if (granted) {
      return true;
    }
    return await androidPlugin.areNotificationsEnabled() ?? false;
  }

  NotificationDetails _buildDetails() {
    const androidDetails = AndroidNotificationDetails(
      _channelId,
      _channelName,
      channelDescription: _channelDescription,
      importance: Importance.max,
      priority: Priority.max,
      playSound: true,
      sound: RawResourceAndroidNotificationSound(_customSoundName),
      enableVibration: true,
      icon: '@mipmap/ic_launcher',
      ticker: 'Violet Finance Tracker',
    );
    return const NotificationDetails(android: androidDetails);
  }

  Future<void> syncRelevantNotifications({
    required List<RecurringTransaction> recurringItems,
    required List<InvoiceMonthlyView> pendingInvoices,
  }) async {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) {
      return;
    }
    await initialize();
    final androidPlugin = _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    final enabled = await androidPlugin?.areNotificationsEnabled() ?? false;
    if (!enabled) {
      return;
    }

    await _plugin.cancelAll();

    final now = DateTime.now();
    final endOfToday = DateTime(now.year, now.month, now.day, 23, 59, 59);
    final details = _buildDetails();

    for (final item in recurringItems) {
      if (!item.active) continue;

      final notificationId = 20000 + item.code;
      final kindLabel =
          item.kind == RecurringKind.income ? 'receita' : 'despesa';
      final amount = CurrencyFormatter.formatCents(item.valueCents);

      if (!item.nextDueDate.isAfter(endOfToday)) {
        await _plugin.show(
          notificationId,
          'Confirmação pendente: ${item.title}',
          'Confirme a $kindLabel recorrente de $amount para atualizar seu saldo.',
          details,
        );
      } else {
        final scheduledDate = tz.TZDateTime(
          tz.local,
          item.nextDueDate.year,
          item.nextDueDate.month,
          item.nextDueDate.day,
          9,
          0,
        );
        if (scheduledDate.isAfter(tz.TZDateTime.now(tz.local))) {
          await _plugin.zonedSchedule(
            notificationId,
            'Lembrete recorrente: ${item.title}',
            'Chegou o dia de confirmar $kindLabel de $amount.',
            scheduledDate,
            details,
            androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
          );
        }
      }
    }

    for (final inv in pendingInvoices) {
      final invCode = inv.invoice?.code;
      if (invCode == null || inv.totalCents <= 0) continue;

      final reminderDay = inv.dueDate.subtract(const Duration(days: 2));
      final scheduledDate = tz.TZDateTime(
        tz.local,
        reminderDay.year,
        reminderDay.month,
        reminderDay.day,
        9,
        0,
      );
      if (scheduledDate.isAfter(tz.TZDateTime.now(tz.local))) {
        final amount = CurrencyFormatter.formatCents(inv.totalCents);
        final dueLabel = DateFormatter.formatShortDate(inv.dueDate);
        await _plugin.zonedSchedule(
          30000 + invCode,
          'Fatura ${inv.card.name} vence em breve',
          'Total atual de $amount com vencimento em $dueLabel.',
          scheduledDate,
          details,
          androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        );
      }
    }

    // Lembretes quinzenais (a cada 14 dias) para manter consistência nos investimentos
    await scheduleBiweeklyInvestmentReminders(details: details);
  }

  Future<void> scheduleBiweeklyInvestmentReminders({
    NotificationDetails? details,
  }) async {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) {
      return;
    }
    await initialize();
    final androidPlugin = _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    final enabled = await androidPlugin?.areNotificationsEnabled() ?? false;
    if (!enabled) {
      return;
    }

    final resolvedDetails = details ?? _buildDetails();
    final now = tz.TZDateTime.now(tz.local);
    // Agenda os próximos 6 lembretes quinzenais (14 em 14 dias às 9h)
    for (var i = 1; i <= 6; i++) {
      final target = tz.TZDateTime(
        tz.local,
        now.year,
        now.month,
        now.day + (14 * i),
        9,
        0,
      );
      await _plugin.zonedSchedule(
        40000 + i,
        'Hora de revisar seus investimentos',
        'Já se passaram 2 semanas. Acompanhe suas metas e faça um novo aporte.',
        target,
        resolvedDetails,
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      );
    }
  }
}
