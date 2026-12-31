import 'package:flutter/material.dart';

import '../app/services.dart';
import '../domain/loan_rules.dart';
import '../domain/reservation_rules.dart';
import '../l10n/l10n.dart';
import '../models/app_user.dart';
import '../models/enums.dart';
import '../widgets/messages.dart';
import '../data/unit_lookup.dart';
import 'group_confirm_screen.dart';
import 'model_details_screen.dart';
import 'reservation_confirm_screen.dart';
import 'scan_screen.dart';
import 'staff/group_handover_screen.dart';
import 'staff/handover_screen.dart';
import 'staff/receive_return_screen.dart';

/// Opens the scanner (S-5) and routes what it reads:
///  - a device sticker `LABAI:<code>` → the page of that device's model,
///    where the student can book it,
///  - a reservation QR `LABAI-R:<id>` → the booking (a student sees their
///    own QR; staff go to the handover or the return).
Future<void> openScanFlow(BuildContext context, AppUser user) async {
  final raw = await Navigator.of(context).push<String>(
    MaterialPageRoute(builder: (_) => const ScanScreen()),
  );
  if (raw == null || !context.mounted) return;
  await routeScannedCode(context, user, raw);
}

Future<void> routeScannedCode(
    BuildContext context, AppUser user, String raw) async {
  try {
    final groupId = ReservationRules.parseGroupQr(raw);
    if (groupId != null) {
      await _openGroup(context, user, groupId);
      return;
    }
    final reservationId = ReservationRules.parseReservationQr(raw);
    if (reservationId != null) {
      await _openReservation(context, user, reservationId);
      return;
    }
    final code = LoanRules.normalizeCode(raw);
    final unitId = await resolveUnitId(raw);
    final catalog =
        Services.catalog.latest ?? await Services.catalog.watch().first;
    final unit =
        catalog.units.where((u) => u.id == unitId).firstOrNull;
    if (!context.mounted) return;
    if (unit == null) {
      showMessage(context, context.l10n.codeNotRecognised(code), error: true);
      return;
    }
    await Navigator.of(context).push(MaterialPageRoute(
      builder: (_) => ModelDetailsScreen(user: user, modelId: unit.modelId),
    ));
  } catch (e) {
    if (context.mounted) {
      showMessage(context, friendlyError(context, e), error: true);
    }
  }
}

/// F10: a group QR `LABAI-G:<id>`. Staff hand all the devices over together;
/// a student sees their own basket booking.
Future<void> _openGroup(BuildContext context, AppUser user, String id) async {
  final list = await Services.reservations
      .watchGroup(id, uid: user.isStaff ? null : user.uid)
      .first;
  if (!context.mounted) return;
  if (list.isEmpty) {
    showMessage(context, context.l10n.groupNotFound, error: true);
    return;
  }
  await Navigator.of(context).push(MaterialPageRoute(
    builder: (_) => user.isStaff
        ? GroupHandoverScreen(user: user, groupId: id)
        : GroupConfirmScreen(user: user, groupId: id),
  ));
}

Future<void> _openReservation(
    BuildContext context, AppUser user, String id) async {
  final reservation = await Services.reservations.get(id);
  if (!context.mounted) return;
  if (reservation == null) {
    showMessage(context, context.l10n.errReservationNotFound, error: true);
    return;
  }
  final Widget next;
  if (user.isStaff) {
    next = switch (reservation.status) {
      ReservationStatus.reserved =>
        HandoverScreen(user: user, reservationId: id),
      ReservationStatus.active =>
        ReceiveReturnScreen(user: user, reservationId: id),
      _ => ReservationConfirmScreen(user: user, reservationId: id),
    };
  } else if (reservation.userId == user.uid) {
    next = ReservationConfirmScreen(user: user, reservationId: id);
  } else {
    showMessage(context, context.l10n.errReservationNotFound, error: true);
    return;
  }
  await Navigator.of(context).push(MaterialPageRoute(builder: (_) => next));
}
