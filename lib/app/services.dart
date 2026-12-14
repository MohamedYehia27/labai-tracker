import '../data/auth_service.dart';
import '../data/catalog_repository.dart';
import '../data/damage_repository.dart';
import '../data/reservation_repository.dart';
import '../data/shift_repository.dart';
import '../data/staff_roster_repository.dart';
import '../services/reminder_service.dart';
import 'locale_controller.dart';

/// Single place that holds the app's services.
/// Each field is created on first use, after Firebase.initializeApp().
class Services {
  Services._();

  static final LocaleController locale = LocaleController();
  static final AuthService auth = AuthService();

  /// Not final so widget tests can plug in a fixed catalog.
  static CatalogSource catalog = CatalogRepository();
  static final ReservationRepository reservations = ReservationRepository();
  static final StaffRosterRepository roster = StaffRosterRepository();
  static final ShiftRepository shifts = ShiftRepository();
  static final ReminderService reminders = ReminderService();
  static final DamageRepository damage = DamageRepository();
}
