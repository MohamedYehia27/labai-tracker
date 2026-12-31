// ignore_for_file: prefer_const_constructors
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:labai_tracker/app/services.dart';
import 'package:labai_tracker/data/reservation_repository.dart';
import 'package:labai_tracker/domain/jerusalem_time.dart';
import 'package:labai_tracker/domain/pricing_rules.dart';
import 'package:labai_tracker/domain/reservation_rules.dart';
import 'package:labai_tracker/l10n/l10n.dart';
import 'package:labai_tracker/models/app_user.dart';
import 'package:labai_tracker/models/enums.dart';
import 'package:labai_tracker/models/payment_plan.dart';
import 'package:labai_tracker/models/reservation.dart';
import 'package:labai_tracker/screens/staff/staff_tasks.dart';

Reservation _r(String id, String? group, ReservationStatus status) {
  final start = addDays(dayOf(JerusalemTime.now()), 1);
  return Reservation(
    id: id,
    unitId: 'u-$id',
    modelId: 'm',
    modelName: 'Model $id',
    userId: 'stu',
    userName: 'Dana Levi',
    startDate: start,
    days: 3,
    endDate: addDays(start, 2),
    status: status,
    dailyPrice: 10,
    deviceValue: 100,
    payment: PaymentPlan.fromQuote(PricingRules.quote(
        dailyPrice: 10,
        deviceValue: 100,
        days: 3,
        method: PaymentMethod.cash,
        installments: 1)),
    groupId: group,
  );
}

class _Repo extends Fake implements ReservationRepository {
  _Repo(this.list);

  final List<Reservation> list;

  @override
  Stream<List<Reservation>> watchOpen() => Stream.value(list);

  @override
  Future<void> expireStale(Iterable<Reservation> list) async {}
}

void main() {
  const staff = AppUser(
      uid: 's1', fullName: 'Sam Staff', studentNo: '', role: 'staff');

  Future<void> pump(WidgetTester tester) async {
    tester.view.physicalSize = const Size(900, 2400);
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.reset);
    await initializeDateFormatting();
    await tester.pumpWidget(MaterialApp(
      locale: const Locale('en'),
      supportedLocales: AppLanguage.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      home: const Scaffold(
          body: SingleChildScrollView(child: StaffTasks(user: staff))),
    ));
    await tester.pump();
    await tester.pump();
  }

  testWidgets('three devices of one basket are one pickup card', (tester) async {
    Services.reservations = _Repo([
      _r('a', 'g1', ReservationStatus.reserved),
      _r('b', 'g1', ReservationStatus.reserved),
      _r('c', 'g1', ReservationStatus.reserved),
      _r('d', null, ReservationStatus.reserved),
    ]);
    await pump(tester);
    expect(find.text('Group booking · 3 devices · Dana Levi'), findsOneWidget);
    expect(find.byKey(const Key('group-task-g1')), findsOneWidget);
    // the single booking keeps its own card
    expect(find.text('Model d · u-d'), findsOneWidget);
    for (final id in ['a', 'b', 'c']) {
      expect(find.text('Model $id · u-$id'), findsNothing);
    }
  });

  testWidgets('active devices of one basket are one card too', (tester) async {
    Services.reservations = _Repo([
      _r('a', 'g2', ReservationStatus.active),
      _r('b', 'g2', ReservationStatus.active),
    ]);
    await pump(tester);
    await tester.tap(find.textContaining('Active'));
    await tester.pump();
    expect(find.text('Group booking · 2 devices · Dana Levi'), findsOneWidget);
  });
}
