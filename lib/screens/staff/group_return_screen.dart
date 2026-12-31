import 'package:flutter/material.dart';

import '../../app/services.dart';
import '../../domain/format.dart';
import '../../domain/jerusalem_time.dart';
import '../../l10n/l10n.dart';
import '../../models/app_user.dart';
import '../../models/reservation.dart';
import '../../widgets/messages.dart';
import '../../widgets/reservation_widgets.dart';
import 'receive_return_screen.dart';

/// F10: the devices of one basket that are out on loan. Each device is
/// received back on its own (components check, late days, deposit), so this
/// page lists them and opens the normal return screen for the one tapped.
class GroupReturnScreen extends StatelessWidget {
  const GroupReturnScreen(
      {super.key, required this.user, required this.groupId});

  final AppUser user;
  final String groupId;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final lang = context.lang;
    return Scaffold(
      appBar: AppBar(title: Text(l.groupReturnTitle)),
      body: StreamBuilder<List<Reservation>>(
        stream: Services.reservations.watchGroup(groupId),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return EmptyState(
                icon: Icons.error_outline_rounded,
                message: friendlyError(context, snapshot.error!));
          }
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final list = snapshot.data!;
          if (list.isEmpty) {
            return EmptyState(
                icon: Icons.search_off_rounded, message: l.groupNotFound);
          }
          final now = JerusalemTime.now();
          return ListView(
            padding: EdgeInsetsDirectional.fromSTEB(
                20, 8, 20, MediaQuery.paddingOf(context).bottom + 28),
            children: [
              Text('${l.groupBadge(list.length)} · ${list.first.userName}',
                  style: const TextStyle(
                      fontSize: 20, fontWeight: FontWeight.w800)),
              const SizedBox(height: 4),
              Text(l.groupReturnHint),
              const SizedBox(height: 14),
              for (final r in list)
                Card(
                  child: ListTile(
                    key: Key('return-device-${r.id}'),
                    title: Text(r.titleFor(lang),
                        style: const TextStyle(fontWeight: FontWeight.w800)),
                    subtitle: Text(
                        '${l.unitCodeLabel(r.unitCode)} · ${l.returnAtOfficeBy(formatDayYear(r.endDate, lang))}'),
                    trailing:
                        ReservationStatusBadge(status: effectiveStatus(r, now)),
                    onTap: r.isActive
                        ? () => Navigator.of(context).push(MaterialPageRoute(
                              builder: (_) => ReceiveReturnScreen(
                                  user: user, reservationId: r.id),
                            ))
                        : null,
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}
