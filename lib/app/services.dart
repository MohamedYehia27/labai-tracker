import 'package:flutter/widgets.dart';

import '../data/auth_service.dart';
import '../l10n/l10n.dart';
import '../data/catalog_repository.dart';
import '../data/damage_repository.dart';
import '../data/reservation_repository.dart';
import '../data/shift_repository.dart';
import '../data/staff_roster_repository.dart';
import '../services/reminder_service.dart';
import 'availability_watcher.dart';
import 'cart_controller.dart';
import 'favorites_controller.dart';
import 'locale_controller.dart';

/// Single place that holds the app's services.
/// Each field is created on first use, after Firebase.initializeApp().
class Services {
  Services._();

  static final LocaleController locale = LocaleController();
  static AuthService auth = AuthService();

  /// Not final so widget tests can plug in a fixed catalog.
  static CatalogSource catalog = CatalogRepository();
  static ReservationRepository reservations = ReservationRepository();
  static StaffRosterRepository roster = StaffRosterRepository();
  static final CartController cart = CartController();

  /// F11: favourites of the signed-in student, and the watcher that tells
  /// when a favourite becomes available. Not final so tests can replace them.
  static FavoritesController favorites = FavoritesController();
  static final GlobalKey<NavigatorState> navigatorKey =
      GlobalKey<NavigatorState>();
  static AvailabilityWatcher availability = AvailabilityWatcher(
    favorites: favorites,
    catalog: catalog,
    notify: (modelId, name) {
      final l = lookupAppLocalizations(Locale(locale.code));
      return reminders.showAvailable(
          modelId: modelId,
          title: l.notifAvailableTitle,
          body: l.notifAvailableBody(name),
          channelName: l.notifChannelName);
    },
  );
  static final ShiftRepository shifts = ShiftRepository();
  static final ReminderService reminders = ReminderService();
  static final DamageRepository damage = DamageRepository();

  /// Signs out and drops everything that belongs to the old account. The app
  /// goes to the language screen first, so no screen is still listening when
  /// the user disappears.
  static Future<void> signOut() async {
    await locale.clearChoice();
    await WidgetsBinding.instance.endOfFrame;
    try {
      await reminders.cancelAll();
    } catch (_) {
      // A reminder that cannot be removed must not stop the sign out.
    }
    cart.detach();
    availability.stop();
    favorites.detach();
    await catalog.reset();
    await auth.signOut();
  }
}
