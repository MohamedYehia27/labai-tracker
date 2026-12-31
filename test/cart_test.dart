// ignore_for_file: prefer_const_constructors
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:labai_tracker/app/services.dart';
import 'package:labai_tracker/data/catalog_repository.dart';
import 'package:labai_tracker/data/reservation_repository.dart';
import 'package:labai_tracker/domain/cart_rules.dart';
import 'package:labai_tracker/domain/reservation_rules.dart';
import 'package:labai_tracker/l10n/l10n.dart';
import 'package:labai_tracker/models/app_user.dart';
import 'package:labai_tracker/models/catalog.dart';
import 'package:labai_tracker/models/enums.dart';
import 'package:labai_tracker/models/localized_text.dart';
import 'package:labai_tracker/models/payment_plan.dart';
import 'package:labai_tracker/models/reservation.dart';
import 'package:labai_tracker/screens/cart_screen.dart';
import 'package:labai_tracker/screens/my_loans_screen.dart';
import 'package:labai_tracker/widgets/primary_cta_button.dart';
import 'package:shared_preferences/shared_preferences.dart';

EquipmentUnit _unit(String id, String model,
        {List<Booking> bookings = const []}) =>
    EquipmentUnit(
        id: id,
        modelId: model,
        configName: '',
        branchId: 'lab',
        status: UnitStatus.available,
        qrCode: 'LABAI:$id',
        bookings: bookings);

class _Catalog implements CatalogSource {
  _Catalog(this.catalog);

  final Catalog catalog;

  @override
  Catalog? get latest => catalog;

  @override
  Object? get lastError => null;

  @override
  Stream<Catalog> watch() => const Stream.empty();

  @override
  Future<void> retry() async {}

  @override
  Future<void> reset() async {}
}

class _NoBookings extends Fake implements ReservationRepository {
  @override
  Stream<List<Reservation>> watchMine(String uid) => Stream.value(const []);
}

Catalog _catalog() => Catalog(
      categories: [
        EquipmentCategory(
            id: 'laptops',
            name: LText({'en': 'Laptops'}),
            iconKey: 'laptop',
            colorHex: '#246C67'),
      ],
      models: const [
        EquipmentModel(
            id: 'xps',
            categoryId: 'laptops',
            name: 'Dell XPS 15',
            specs: 'i7',
            dailyPrice: 15,
            deviceValue: 5000),
        EquipmentModel(
            id: 'uno',
            categoryId: 'laptops',
            name: 'Arduino Uno',
            specs: 'R3',
            dailyPrice: 5,
            deviceValue: 200),
      ],
      units: [_unit('xps-01', 'xps'), _unit('uno-01', 'uno')],
      branches: const [],
    );

void main() {
  final now = DateTime.utc(2026, 12, 1, 10);
  final range = DateRange.ofDays(DateTime.utc(2026, 12, 3), 3);

  group('CartRules.allocate', () {
    CartLine line(String model, List<EquipmentUnit> units) =>
        CartLine(item: CartItem(modelId: model), candidates: units);

    test('two lines of one model get two different units', () {
      final units = [_unit('a', 'm'), _unit('b', 'm')];
      final r = CartRules.allocate(
          lines: [line('m', units), line('m', units)], range: range, now: now);
      expect(r.toSet(), {'a', 'b'});
    });

    test('one unit cannot serve two lines', () {
      final units = [_unit('a', 'm')];
      final r = CartRules.allocate(
          lines: [line('m', units), line('m', units)], range: range, now: now);
      expect(r.where((u) => u == null).length, 1);
    });

    test('a unit booked on those days is not offered', () {
      final busy = _unit('a', 'm', bookings: [
        Booking(
            reservationId: 'x',
            range: DateRange.ofDays(DateTime.utc(2026, 12, 4), 1)),
      ]);
      final r = CartRules.allocate(
          lines: [line('m', [busy])], range: range, now: now);
      expect(r, [null]);
      final other = CartRules.allocate(
          lines: [line('m', [busy])],
          range: DateRange.ofDays(DateTime.utc(2026, 12, 8), 2),
          now: now);
      expect(other, ['a']);
    });

    test('a specific line is served before a general one', () {
      final a = _unit('a', 'm');
      final b = _unit('b', 'm');
      // line 0 may use a or b, line 1 only a
      final r = CartRules.allocate(
          lines: [line('m', [a, b]), line('m', [a])], range: range, now: now);
      expect(r, ['b', 'a']);
    });
  });

  test('the open-limit counts bookings and basket together', () {
    expect(CartRules.fitsOpenLimit(openCount: 0, items: 3), isTrue);
    expect(CartRules.fitsOpenLimit(openCount: 1, items: 3), isFalse);
    expect(CartRules.fitsOpenLimit(openCount: 2, items: 1), isTrue);
    expect(CartRules.fitsOpenLimit(openCount: 0, items: 0), isFalse);
  });

  test('group QR round trip, and it is not a reservation QR', () {
    final qr = ReservationRules.groupQrFor('abc123');
    expect(qr, 'LABAI-G:abc123');
    expect(ReservationRules.parseGroupQr(qr), 'abc123');
    expect(ReservationRules.parseGroupQr(' labai-g: abc123 '), 'abc123');
    expect(ReservationRules.parseGroupQr('LABAI-G:'), isNull);
    expect(ReservationRules.parseGroupQr('LABAI-R:abc'), isNull);
    expect(ReservationRules.parseReservationQr(qr), isNull);
  });

  group('CartController', () {
    test('keeps at most 3 devices and survives a restart', () async {
      SharedPreferences.setMockInitialValues({});
      final cart = Services.cart;
      await cart.attach('u1');
      expect(await cart.add(const CartItem(modelId: 'xps')), isTrue);
      expect(
          await cart.add(const CartItem(modelId: 'uno', configName: 'x')), isTrue);
      expect(await cart.add(const CartItem(modelId: 'xps')), isTrue);
      expect(await cart.add(const CartItem(modelId: 'xps')), isFalse);
      expect(cart.count, 3);

      // "restart": forget memory, load again from the device.
      cart.detach();
      expect(cart.count, 0);
      await cart.attach('u1');
      expect(cart.items.map((e) => e.modelId), ['xps', 'uno', 'xps']);
      expect(cart.items[1].configName, 'x');

      // another account does not see it
      cart.detach();
      await cart.attach('u2');
      expect(cart.count, 0);
      cart.detach();
      await cart.attach('u1');
      expect(cart.count, 3);

      await cart.removeAt(0);
      expect(cart.count, 2);
      await cart.clear();
      cart.detach();
      await cart.attach('u1');
      expect(cart.count, 0);
      cart.detach();
    });
  });

  test('reservations of one basket are grouped, others stay alone', () {
    Reservation r(String id, String? g) => Reservation(
          id: id,
          unitId: 'u',
          modelId: 'm',
          modelName: 'M',
          userId: 'u1',
          userName: 'U',
          startDate: DateTime.utc(2026, 12, 3),
          days: 3,
          endDate: DateTime.utc(2026, 12, 5),
          status: ReservationStatus.reserved,
          dailyPrice: 1,
          deviceValue: 1,
          payment: PaymentPlan.fromMap(const {}),
          groupId: g,
        );
    final out = groupedByBasket([r('1', 'g'), r('2', null), r('3', 'g'), r('4', 'h')]);
    expect(out.map((c) => c.map((e) => e.id).toList()),
        [['1', '3'], ['2'], ['4']]);
  });

  group('CartScreen', () {
    const user = AppUser(uid: 'u1', fullName: 'Dana Levi', studentNo: '123456');

    Future<void> pump(WidgetTester tester) async {
      tester.view.physicalSize = const Size(900, 3200);
      tester.view.devicePixelRatio = 2;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(MaterialApp(
        locale: const Locale('en'),
        supportedLocales: AppLanguage.supportedLocales,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        home: const CartScreen(user: user),
      ));
      await tester.pump();
      await tester.pump();
    }

    PrimaryCtaButton confirm(WidgetTester tester) =>
        tester.widget<PrimaryCtaButton>(find.byType(PrimaryCtaButton));

    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      await initializeDateFormatting();
      Services.catalog = _Catalog(_catalog());
      Services.reservations = _NoBookings();
      Services.cart.detach();
      await Services.cart.attach('u1');
    });

    tearDown(() => Services.cart.detach());

    testWidgets('an empty basket says so', (tester) async {
      await pump(tester);
      expect(find.text('Your basket is empty'), findsNothing);
      expect(find.textContaining('Your basket is empty'), findsOneWidget);
    });

    testWidgets('two devices with free units: prices, totals, confirm enabled',
        (tester) async {
      await Services.cart.add(const CartItem(modelId: 'xps'));
      await Services.cart.add(const CartItem(modelId: 'uno'));
      await pump(tester);
      expect(find.text('Available on these dates'), findsNWidgets(2));
      // 7 days: xps 105 + 5000*20% = 1000; uno 35 + 200*20% = 40
      expect(find.textContaining('105'), findsWidgets);
      expect(find.textContaining('1,000'), findsWidgets);
      expect(find.textContaining('Confirm booking of 2 devices'), findsOneWidget);
      expect(confirm(tester).onPressed, isNotNull);
    });

    testWidgets(
        'a device with no free unit is red, confirm is off until it is removed',
        (tester) async {
      // two laptops in the basket, only one unit exists
      await Services.cart.add(const CartItem(modelId: 'xps'));
      await Services.cart.add(const CartItem(modelId: 'xps'));
      await pump(tester);
      expect(find.text('Not available on these dates'), findsOneWidget);
      expect(find.text('Available on these dates'), findsOneWidget);
      expect(confirm(tester).onPressed, isNull);
      expect(find.textContaining('Remove the red device'), findsOneWidget);

      await tester.tap(find.byKey(const Key('cart-remove-1')));
      await tester.pump();
      await tester.pump();
      expect(find.text('Not available on these dates'), findsNothing);
      expect(confirm(tester).onPressed, isNotNull);
      expect(Services.cart.count, 1);
    });
  });
}
