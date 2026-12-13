/// Date formatting without extra packages: "27.11 · 16:00".
String formatDateTime(DateTime d) {
  String two(int n) => n.toString().padLeft(2, '0');
  return '${two(d.day)}.${two(d.month)} · ${two(d.hour)}:${two(d.minute)}';
}

/// "בעוד 5 שעות" / "באיחור של 3 שעות".
String formatRemaining(DateTime dueAt, DateTime now) {
  final diff = dueAt.difference(now);
  final hours = diff.inHours.abs();
  final minutes = diff.inMinutes.abs();
  final amount = hours >= 1 ? '$hours שעות' : '$minutes דקות';
  return diff.isNegative ? 'באיחור של $amount' : 'בעוד $amount';
}
