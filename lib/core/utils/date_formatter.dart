import 'package:intl/intl.dart';

abstract final class DateFormatter {
  static final DateFormat _shortDate = DateFormat('dd/MM/yyyy', 'pt_BR');
  static final DateFormat _dayMonth = DateFormat('dd MMM', 'pt_BR');
  static final DateFormat _fullDay = DateFormat("d 'de' MMMM 'de' yyyy", 'pt_BR');
  static final DateFormat _monthYear = DateFormat("MMMM 'de' yyyy", 'pt_BR');
  static final DateFormat _shortMonthYear = DateFormat('MMM/yy', 'pt_BR');
  static final DateFormat _shortMonth = DateFormat('MMM', 'pt_BR');
  static final DateFormat _dateTime = DateFormat('dd/MM/yyyy HH:mm', 'pt_BR');

  static String formatShortDate(DateTime date) => _shortDate.format(date);

  static String formatDateTime(DateTime date) => _dateTime.format(date);

  /// Exibe "Hoje", "Ontem" ou a data abreviada em `pt_BR`.
  static String formatRelativeDate(DateTime date, {DateTime? now}) {
    final reference = now ?? DateTime.now();
    final today = DateTime(reference.year, reference.month, reference.day);
    final target = DateTime(date.year, date.month, date.day);
    final differenceDays = today.difference(target).inDays;

    if (differenceDays == 0) {
      return 'Hoje';
    }
    if (differenceDays == 1) {
      return 'Ontem';
    }
    if (target.year == today.year) {
      return _capitalize(_dayMonth.format(date).replaceAll('.', ''));
    }
    return _shortDate.format(date);
  }

  static String formatDayGroupHeader(DateTime date, {DateTime? now}) {
    final reference = now ?? DateTime.now();
    final today = DateTime(reference.year, reference.month, reference.day);
    final target = DateTime(date.year, date.month, date.day);
    final diff = today.difference(target).inDays;
    if (diff == 0) {
      return 'Hoje • ${_shortDate.format(date)}';
    }
    if (diff == 1) {
      return 'Ontem • ${_shortDate.format(date)}';
    }
    return _fullDay.format(date);
  }

  static String formatMonthYear(int month, int year) {
    final raw = _monthYear.format(DateTime(year, month));
    return _capitalize(raw);
  }

  static String formatShortMonthYear(int month, int year) {
    final raw = _shortMonthYear.format(DateTime(year, month)).replaceAll('.', '');
    return _capitalize(raw);
  }

  static String formatShortMonth(int month) {
    final raw = _shortMonth.format(DateTime(2026, month)).replaceAll('.', '');
    return _capitalize(raw);
  }

  static String _capitalize(String text) {
    if (text.isEmpty) {
      return text;
    }
    return '${text[0].toUpperCase()}${text.substring(1)}';
  }
}
