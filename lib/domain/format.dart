/// Date formatting without extra packages: "27 Nov · 16:00".
String formatDateTime(DateTime d) {
  const months = [
    'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
    'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
  ];
  String two(int n) => n.toString().padLeft(2, '0');
  return '${d.day} ${months[d.month - 1]} · ${two(d.hour)}:${two(d.minute)}';
}

/// "in 5 hours" / "3 hours overdue".
String formatRemaining(DateTime dueAt, DateTime now) {
  final diff = dueAt.difference(now);
  final hours = diff.inHours.abs();
  final minutes = diff.inMinutes.abs();
  String unit(int n, String word) => '$n $word${n == 1 ? '' : 's'}';
  final amount = hours >= 1 ? unit(hours, 'hour') : unit(minutes, 'minute');
  return diff.isNegative ? '$amount overdue' : 'in $amount';
}
