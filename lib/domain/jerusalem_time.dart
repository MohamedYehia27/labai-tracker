import 'package:timezone/data/latest.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

/// College time. Pickup deadlines and reminders always use Asia/Jerusalem,
/// whatever the time zone of the phone is (F6).
class JerusalemTime {
  JerusalemTime._();

  static const String zoneName = 'Asia/Jerusalem';
  static bool _ready = false;

  static void ensureInitialized() {
    if (_ready) return;
    tzdata.initializeTimeZones();
    _ready = true;
  }

  static tz.Location get location {
    ensureInitialized();
    return tz.getLocation(zoneName);
  }

  /// The current wall-clock time in Jerusalem, as a plain [DateTime]
  /// (UTC flag set, only the calendar fields are meaningful). All the pure
  /// rules in `reservation_rules.dart` take this kind of value.
  static DateTime now() => wallClock(tz.TZDateTime.now(location));

  /// Wall-clock fields of [moment] in Jerusalem.
  static DateTime wallClock(DateTime moment) {
    final j = tz.TZDateTime.from(moment, location);
    return DateTime.utc(j.year, j.month, j.day, j.hour, j.minute, j.second);
  }

  /// A TZDateTime at the given Jerusalem wall-clock time.
  static tz.TZDateTime at(DateTime day, int hour, [int minute = 0]) =>
      tz.TZDateTime(location, day.year, day.month, day.day, hour, minute);
}
