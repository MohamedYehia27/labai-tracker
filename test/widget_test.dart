import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:labai_tracker/l10n/l10n.dart';
import 'package:labai_tracker/models/enums.dart';
import 'package:labai_tracker/widgets/reservation_widgets.dart';

void main() {
  testWidgets('ReservationStatusBadge shows a label for each status',
      (tester) async {
    for (final status in ReservationStatus.values) {
      await tester.pumpWidget(MaterialApp(
        locale: const Locale('en'),
        supportedLocales: AppLanguage.supportedLocales,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        home: Scaffold(body: ReservationStatusBadge(status: status)),
      ));
      final expected = {
        ReservationStatus.reserved: 'Reserved',
        ReservationStatus.active: 'Active',
        ReservationStatus.returned: 'Returned',
        ReservationStatus.cancelled: 'Cancelled',
        ReservationStatus.expired: 'Expired',
      }[status]!;
      expect(find.text(expected), findsOneWidget);
    }
  });
}
