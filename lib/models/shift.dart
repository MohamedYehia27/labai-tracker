import 'package:cloud_firestore/cloud_firestore.dart';

/// A rest inside a shift. [end] is null while the break is running. Times are
/// set by the server, and break time is not working time.
class ShiftBreak {
  const ShiftBreak({required this.start, this.end});

  final DateTime start;
  final DateTime? end;
}

/// One working shift of a staff member (collection `shifts`). [endAt] is
/// null while the shift is open. Times are set by the server.
class Shift {
  const Shift({
    required this.id,
    required this.uid,
    required this.fullName,
    required this.code,
    required this.startAt,
    this.endAt,
    this.editedBy,
    this.editedByName,
    this.editedAt,
    this.breaks = const [],
    this.onBreak = false,
  });

  /// Oldest first.
  final List<ShiftBreak> breaks;

  /// True while a break is running in an open shift.
  final bool onBreak;

  final String id;
  final String uid;
  final String fullName;

  /// The login code the person used when the shift started. The admin side
  /// uses it to find the roster entry (and so the hourly wage).
  final String code;
  final DateTime startAt;
  final DateTime? endAt;
  final String? editedBy;
  final String? editedByName;
  final DateTime? editedAt;

  bool get isOpen => endAt == null;
  bool get wasEdited => editedBy != null;

  factory Shift.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final d = doc.data() ?? const <String, dynamic>{};
    DateTime? t(String k) => (d[k] as Timestamp?)?.toDate();
    final onBreak = d['onBreak'] == true;
    final raw = d['breaks'] as Map? ?? const {};
    final breaks = <ShiftBreak>[];
    for (var i = 0; i < raw.length; i++) {
      final b = raw['$i'] as Map?;
      if (b == null) continue;
      // Pending server timestamps are null for a moment: treat them as now.
      // Only the last entry of a running break really has no end.
      final running = onBreak && i == raw.length - 1;
      breaks.add(ShiftBreak(
        start: (b['start'] as Timestamp?)?.toDate() ?? DateTime.now(),
        end: (b['end'] as Timestamp?)?.toDate() ??
            (running ? null : DateTime.now()),
      ));
    }
    return Shift(
      breaks: breaks,
      onBreak: onBreak,
      id: doc.id,
      uid: d['uid'] as String? ?? '',
      fullName: d['fullName'] as String? ?? '',
      code: d['code'] as String? ?? '',
      // A pending server timestamp is null for a moment: treat it as now.
      startAt: t('startAt') ?? DateTime.now(),
      endAt: t('endAt'),
      editedBy: d['editedBy'] as String?,
      editedByName: d['editedByName'] as String?,
      editedAt: t('editedAt'),
    );
  }
}
