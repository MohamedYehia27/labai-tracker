import 'package:intl/intl.dart';

import '../l10n/l10n.dart';

/// "27 Nov · 16:00" in the given language, always with digits 0-9.
String formatDateTime(DateTime d, String lang) {
  final date = DateFormat('d MMM', lang).format(d);
  final time = DateFormat('HH:mm', lang).format(d);
  return westernDigits('$date · $time');
}

/// Translated length of time, such as "5 hours" or "30 minutes".
String formatDuration(AppLocalizations l, Duration d) {
  if (d.inDays >= 1 && d.inHours % 24 == 0) return l.daysCount(d.inDays);
  if (d.inHours >= 1) return l.hoursCount(d.inHours);
  return l.minutesCount(d.inMinutes);
}

/// "in 5 hours" / "3 hours overdue", translated.
String formatRemaining(AppLocalizations l, DateTime dueAt, DateTime now) {
  final diff = dueAt.difference(now);
  final amount = diff.inHours.abs() >= 1
      ? l.hoursCount(diff.inHours.abs())
      : l.minutesCount(diff.inMinutes.abs());
  return diff.isNegative ? l.overdueBy(amount) : l.inTime(amount);
}

/// "27 Nov" for a calendar day (the date part only), digits 0-9.
String formatDay(DateTime d, String lang) =>
    westernDigits(DateFormat('d MMM', lang).format(d));

/// "27 Nov 2026".
String formatDayYear(DateTime d, String lang) =>
    westernDigits(DateFormat('d MMM y', lang).format(d));

/// "Sun" for a calendar day.
String formatWeekday(DateTime d, String lang) =>
    DateFormat('E', lang).format(d);

/// Money in whole shekels: "1,700 ₪".
String formatMoney(int amount) => '${NumberFormat('#,###', 'en').format(amount)} ₪';
