
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;

import '../domain/jerusalem_time.dart';
import '../domain/reservation_rules.dart';
import '../l10n/l10n.dart';
import '../models/reservation.dart';

/// F6: local reminders, scheduled on the phone (no server, no Cloud Functions).
/// Times are Asia/Jerusalem:
///  - 08:00 on the pickup day of a reserved booking,
///  - 09:00 the day before the return date of an active loan,
///  - 09:00 on the return date.
/// Cancelled, expired and returned bookings lose their reminders.
class ReminderService {
  ReminderService({FlutterLocalNotificationsPlugin? plugin})
      : _plugin = plugin ?? FlutterLocalNotificationsPlugin();

  final FlutterLocalNotificationsPlugin _plugin;
  bool _ready = false;

  /// F11: called with the payload of a tapped notification (`model:<id>`).
  void Function(String payload)? onPayload;

  static const String modelPayloadPrefix = 'model:';

  static const int pickupHour = 8;
  static const int returnHour = 9;

  bool get _supported =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

  /// Call once at start. Asks for the notification permission (Android 13+).
  Future<void> init() async {
    if (_ready || !_supported) return;
    JerusalemTime.ensureInitialized();
    await _plugin.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings('@mipmap/ic_launcher'),
      ),
      onDidReceiveNotificationResponse: (response) {
        final payload = response.payload;
        if (payload != null) onPayload?.call(payload);
      },
    );
    await _plugin
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.requestNotificationsPermission();
    _ready = true;
  }

  /// F11: false when the student refused the notification permission.
  Future<bool> notificationsEnabled() async {
    if (!_supported) return true;
    await init();
    return await _plugin
            .resolvePlatformSpecificImplementation<
                AndroidFlutterLocalNotificationsPlugin>()
            ?.areNotificationsEnabled() ??
        true;
  }

  /// F11: the payload of the notification that started the app, if any.
  Future<String?> launchPayload() async {
    if (!_supported) return null;
    await init();
    final details = await _plugin.getNotificationAppLaunchDetails();
    return details?.didNotificationLaunchApp == true
        ? details?.notificationResponse?.payload
        : null;
  }

  /// F11-4: "[model] is available now"; tapping it opens the model page.
  Future<void> showAvailable(
      {required String modelId,
      required String title,
      required String body,
      required String channelName}) async {
    if (!_supported) return;
    await init();
    await _plugin.show(
      id: notificationId('avail-$modelId', 3),
      title: title,
      body: body,
      notificationDetails: NotificationDetails(
        android: AndroidNotificationDetails(
          'labai_availability',
          channelName,
          importance: Importance.high,
          priority: Priority.high,
        ),
      ),
      payload: '$modelPayloadPrefix$modelId',
    );
  }

  static const String chatPayloadPrefix = 'chat:';

  /// F12-8: a new chat message; tapping it opens that chat.
  Future<void> showChat(
      {required String studentUid,
      required String title,
      required String body,
      required String channelName}) async {
    if (!_supported) return;
    await init();
    await _plugin.show(
      id: notificationId('chat-$studentUid', 2),
      title: title,
      body: body,
      notificationDetails: NotificationDetails(
        android: AndroidNotificationDetails(
          'labai_chat',
          channelName,
          importance: Importance.high,
          priority: Priority.high,
        ),
      ),
      payload: '$chatPayloadPrefix$studentUid',
    );
  }

  /// Removes every scheduled reminder (sign out).
  Future<void> cancelAll() async {
    if (!_supported) return;
    await init();
    await _plugin.cancelAll();
  }

  /// Notification ids of one reservation: kind 0 pickup, 1 day before, 2 on the day.
  static int notificationId(String reservationId, int kind) {
    var hash = 0x811c9dc5;
    for (final unit in reservationId.codeUnits) {
      hash = ((hash ^ unit) * 0x01000193) & 0x1fffffff;
    }
    return hash * 4 + kind;
  }

  /// One planned reminder, kept pure so it can be unit tested.
  static List<PlannedReminder> plan(Reservation r, DateTime now) {
    final out = <PlannedReminder>[];
    void add(int kind, DateTime day, int hour) {
      final at = DateTime.utc(day.year, day.month, day.day, hour);
      if (at.isAfter(now)) out.add(PlannedReminder(kind, at));
    }

    if (r.isReserved && !r.isExpiredAt(now)) {
      add(0, r.startDate, pickupHour);
    } else if (r.isActive) {
      add(1, addDays(r.endDate, -1), returnHour);
      add(2, r.endDate, returnHour);
    }
    return out;
  }

  /// Makes the scheduled reminders match [reservations]. Safe to call often.
  Future<void> sync(List<Reservation> reservations, AppLocalizations l, String lang) async {
    if (!_supported) return;
    await init();
    final now = JerusalemTime.now();
    for (final r in reservations) {
      final wanted = {for (final p in plan(r, now)) p.kind: p};
      for (var kind = 0; kind < 3; kind++) {
        final id = notificationId(r.id, kind);
        final p = wanted[kind];
        if (p == null) {
          await _plugin.cancel(id: id);
          continue;
        }
        final title = switch (kind) {
          0 => l.notifPickupTitle,
          1 => l.notifReturnTomorrowTitle,
          _ => l.notifReturnTodayTitle,
        };
        final name = r.titleFor(lang);
        final body = switch (kind) {
          0 => l.notifPickupBody(name, ReservationRules.pickupDeadlineHour),
          1 => l.notifReturnTomorrowBody(name),
          _ => l.notifReturnTodayBody(name),
        };
        await _plugin.zonedSchedule(
          id: id,
          title: title,
          body: body,
          scheduledDate: tz.TZDateTime(JerusalemTime.location, p.at.year,
              p.at.month, p.at.day, p.at.hour),
          notificationDetails: NotificationDetails(
            android: AndroidNotificationDetails(
              'labai_reminders',
              l.notifChannelName,
              importance: Importance.high,
              priority: Priority.high,
            ),
          ),
          androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        );
      }
    }
  }
}

class PlannedReminder {
  const PlannedReminder(this.kind, this.at);

  final int kind;

  /// Jerusalem wall-clock time.
  final DateTime at;
}
