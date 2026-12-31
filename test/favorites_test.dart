// ignore_for_file: prefer_const_constructors
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:labai_tracker/app/availability_watcher.dart';
import 'package:labai_tracker/app/favorites_controller.dart';
import 'package:labai_tracker/app/services.dart';
import 'package:labai_tracker/data/catalog_repository.dart';
import 'package:labai_tracker/data/favorites_repository.dart';
import 'package:labai_tracker/domain/favorites_rules.dart';
import 'package:labai_tracker/l10n/l10n.dart';
import 'package:labai_tracker/models/app_user.dart';
import 'package:labai_tracker/models/catalog.dart';
import 'package:labai_tracker/models/favorite.dart';
import 'package:labai_tracker/models/localized_text.dart';
import 'package:labai_tracker/screens/favorites_screen.dart';
import 'package:labai_tracker/widgets/availability_banners.dart';
import 'package:labai_tracker/widgets/favorite_button.dart';

/// In-memory favourites (what Firestore would hold).
class _FakeRepo extends Fake implements FavoritesRepository {
  final _controller = StreamController<List<Favorite>>.broadcast();
  final Map<String, Favorite> _docs = {};
  final notified = <String>[];

  void _push() => _controller.add(_docs.values.toList());

  @override
  Stream<List<Favorite>> watch(String uid) async* {
    yield _docs.values.toList();
    yield* _controller.stream;
  }

  @override
  Future<void> add(String uid, String modelId, {required bool notify}) async {
    _docs[modelId] = Favorite(
        modelId: modelId,
        notifyWhenAvailable: notify,
        createdAt: DateTime.now());
    _push();
  }

  @override
  Future<void> remove(String uid, String modelId) async {
    _docs.remove(modelId);
    _push();
  }

  @override
  Future<void> setNotify(String uid, String modelId, bool on) async {
    final f = _docs[modelId]!;
    _docs[modelId] = Favorite(
        modelId: modelId, notifyWhenAvailable: on, createdAt: f.createdAt);
    _push();
  }

  @override
  Future<void> markNotified(String uid, String modelId) async {
    notified.add(modelId);
    final f = _docs[modelId]!;
    _docs[modelId] = Favorite(
        modelId: modelId,
        notifyWhenAvailable: false,
        createdAt: f.createdAt,
        notifiedAt: DateTime.now());
    _push();
  }
}

class _LiveCatalog implements CatalogSource {
  _LiveCatalog(this.latest);

  @override
  Catalog? latest;
  final _c = StreamController<Catalog>.broadcast();

  void set(Catalog c) {
    latest = c;
    _c.add(c);
  }

  @override
  Object? get lastError => null;

  @override
  Stream<Catalog> watch() => _c.stream;

  @override
  Future<void> retry() async {}

  @override
  Future<void> reset() async {}
}

EquipmentUnit _unit(String id, String model, UnitStatus s) => EquipmentUnit(
    id: id,
    modelId: model,
    configName: '',
    branchId: 'lab',
    status: s,
    qrCode: 'LABAI:$id');

/// xps: [xpsFree] free units out of 2; uno: always free.
Catalog _catalog({int xpsFree = 0}) => Catalog(
      categories: [
        EquipmentCategory(
            id: 'laptops',
            name: LText({'en': 'Laptops'}),
            iconKey: 'laptop',
            colorHex: '#246C67'),
      ],
      models: [
        EquipmentModel(
            id: 'xps', categoryId: 'laptops', name: 'Dell XPS 15', specs: 'i7'),
        EquipmentModel(
            id: 'uno', categoryId: 'laptops', name: 'Arduino Uno', specs: 'R3'),
      ],
      units: [
        _unit('xps-1', 'xps', xpsFree >= 1 ? UnitStatus.available : UnitStatus.loaned),
        _unit('xps-2', 'xps', xpsFree >= 2 ? UnitStatus.available : UnitStatus.loaned),
        _unit('uno-1', 'uno', UnitStatus.available),
      ],
      branches: const [],
    );

void main() {
  group('FavoritesRules', () {
    test('fires when free units go from none to one or more', () {
      expect(
          FavoritesRules.newlyAvailable(
              previousFree: {'a': 0}, currentFree: {'a': 1}, alerts: {'a'}),
          ['a']);
      expect(
          FavoritesRules.newlyAvailable(
              previousFree: {'a': 0}, currentFree: {'a': 3}, alerts: {'a'}),
          ['a']);
    });

    test('does not fire while it stays unavailable or stays available', () {
      expect(
          FavoritesRules.newlyAvailable(
              previousFree: {'a': 0}, currentFree: {'a': 0}, alerts: {'a'}),
          isEmpty);
      expect(
          FavoritesRules.newlyAvailable(
              previousFree: {'a': 2}, currentFree: {'a': 1}, alerts: {'a'}),
          isEmpty);
    });

    test('only models with an alert are looked at; unseen counts as none', () {
      expect(
          FavoritesRules.newlyAvailable(
              previousFree: const {},
              currentFree: {'a': 1, 'b': 1},
              alerts: {'a'}),
          ['a']);
    });

    test('the limit is 20 favourites', () {
      expect(FavoritesRules.maxFavorites, 20);
      expect(FavoritesRules.canAddAnother(19), isTrue);
      expect(FavoritesRules.canAddAnother(20), isFalse);
    });
  });

  group('FavoritesController', () {
    test('toggle adds and removes; an unavailable model gets its alert', () async {
      final c = FavoritesController(repository: _FakeRepo())..attach('u1');
      await Future<void>.delayed(Duration.zero);
      expect(await c.toggle('a', available: true), FavoriteResult.added);
      expect(c.isFavorite('a'), isTrue);
      expect(c.alertOn('a'), isFalse);
      expect(await c.toggle('b', available: false), FavoriteResult.added);
      expect(c.alertOn('b'), isTrue);
      expect(await c.toggle('a', available: true), FavoriteResult.removed);
      expect(c.isFavorite('a'), isFalse);
      c.detach();
    });

    test('the 21st favourite is refused', () async {
      final c = FavoritesController(repository: _FakeRepo())..attach('u1');
      await Future<void>.delayed(Duration.zero);
      for (var i = 0; i < 20; i++) {
        expect(await c.toggle('m$i', available: true), FavoriteResult.added);
      }
      expect(await c.toggle('extra', available: true), FavoriteResult.full);
      expect(c.count, 20);
      expect(await c.setNotify('extra', true), FavoriteResult.full);
      // an existing one can still be removed
      expect(await c.toggle('m3', available: true), FavoriteResult.removed);
      expect(await c.toggle('extra', available: true), FavoriteResult.added);
      c.detach();
    });

    test('the alert can be switched off by hand', () async {
      final c = FavoritesController(repository: _FakeRepo())..attach('u1');
      await Future<void>.delayed(Duration.zero);
      await c.toggle('b', available: false);
      await c.setNotify('b', false);
      expect(c.alertOn('b'), isFalse);
      expect(c.isFavorite('b'), isTrue);
      c.detach();
    });
  });

  group('AvailabilityWatcher', () {
    late _FakeRepo repo;
    late FavoritesController favorites;
    late _LiveCatalog catalog;
    late AvailabilityWatcher watcher;
    late List<String> notices;

    Future<void> settle() async {
      for (var i = 0; i < 6; i++) {
        await Future<void>.delayed(Duration.zero);
      }
    }

    setUp(() async {
      repo = _FakeRepo();
      favorites = FavoritesController(repository: repo)..attach('u1');
      catalog = _LiveCatalog(_catalog());
      notices = [];
      watcher = AvailabilityWatcher(
        favorites: favorites,
        catalog: catalog,
        notify: (id, name) async => notices.add('$id:$name'),
      );
      await settle();
    });

    tearDown(() {
      watcher.stop();
      favorites.detach();
    });

    test('one notice per availability, then the alert is off', () async {
      await favorites.toggle('xps', available: false); // alert on
      watcher.start();
      await settle();
      expect(notices, isEmpty);

      catalog.set(_catalog(xpsFree: 1)); // released
      await settle();
      expect(notices, ['xps:Dell XPS 15']);
      expect(repo.notified, ['xps']);
      expect(favorites.alertOn('xps'), isFalse);
      expect(watcher.banners.value, ['xps']);

      catalog.set(_catalog(xpsFree: 2)); // more units: no repeat
      await settle();
      catalog.set(_catalog()); // gone again
      await settle();
      catalog.set(_catalog(xpsFree: 1)); // back, but alert is off
      await settle();
      expect(notices.length, 1);
    });

    test('a model without an alert never notifies', () async {
      await favorites.toggle('xps', available: true); // heart only
      watcher.start();
      await settle();
      catalog.set(_catalog(xpsFree: 1));
      await settle();
      expect(notices, isEmpty);
      expect(watcher.banners.value, isEmpty);
    });

    test('free while the app was closed: only the Home bar, no notice', () async {
      await favorites.toggle('xps', available: false);
      catalog.latest = _catalog(xpsFree: 1); // opened after it became free
      watcher.start();
      await settle();
      expect(notices, isEmpty);
      expect(watcher.banners.value, ['xps']);
      expect(favorites.alertOn('xps'), isFalse);
      watcher.dismiss('xps');
      expect(watcher.banners.value, isEmpty);
    });
  });

  group('screens', () {
    const student = AppUser(uid: 'u1', fullName: 'Dana', studentNo: '1');
    late _FakeRepo repo;
    late _LiveCatalog catalog;

    Future<void> pump(WidgetTester tester, Widget home) async {
      tester.view.physicalSize = const Size(900, 2400);
      tester.view.devicePixelRatio = 2;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(MaterialApp(
        locale: const Locale('en'),
        supportedLocales: AppLanguage.supportedLocales,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        home: Scaffold(body: home),
      ));
      await tester.pump();
      await tester.pump();
    }

    setUp(() async {
      await initializeDateFormatting();
      repo = _FakeRepo();
      catalog = _LiveCatalog(_catalog());
      Services.catalog = catalog;
      Services.favorites = FavoritesController(repository: repo);
    });

    tearDown(() => Services.favorites.detach());

    testWidgets('the heart adds and removes a favourite', (tester) async {
      Services.favorites.attach('u1');
      await pump(tester, FavoriteButton(modelId: 'uno', available: true));
      expect(find.byIcon(Icons.favorite_border_rounded), findsOneWidget);
      await tester.tap(find.byKey(const Key('favorite-uno')));
      await tester.pump();
      expect(Services.favorites.isFavorite('uno'), isTrue);
      expect(find.byIcon(Icons.favorite_rounded), findsOneWidget);
      await tester.tap(find.byKey(const Key('favorite-uno')));
      await tester.pump();
      expect(Services.favorites.isFavorite('uno'), isFalse);
    });

    testWidgets('the heart on an unavailable model switches the alert on',
        (tester) async {
      Services.favorites.attach('u1');
      await pump(tester, FavoriteButton(modelId: 'xps', available: false));
      await tester.tap(find.byKey(const Key('favorite-xps')));
      await tester.pump();
      await tester.pump();
      expect(Services.favorites.alertOn('xps'), isTrue);
      expect(find.text("We'll send you a notification when it's available."),
          findsOneWidget);
    });

    testWidgets('staff (no favourites attached) see no heart', (tester) async {
      // nothing attached: that is how staff and admins are
      await pump(tester, FavoriteButton(modelId: 'uno', available: true));
      expect(find.byKey(const Key('favorite-uno')), findsNothing);
      expect(find.byType(Icon), findsNothing);
    });

    testWidgets('the favourites screen shows free units live and the switch',
        (tester) async {
      Services.favorites.attach('u1');
      await tester.runAsync(() async {
        await Future<void>.delayed(Duration.zero);
      });
      await Services.favorites.toggle('xps', available: false);
      await Services.favorites.toggle('uno', available: true);
      await pump(tester, FavoritesScreen(user: student));
      expect(find.text('0 of 2 available now'), findsOneWidget);
      expect(find.text('1 of 1 available now'), findsOneWidget);
      expect(find.byKey(const Key('notify-xps')), findsOneWidget);
      expect(find.byKey(const Key('notify-uno')), findsNothing);

      // live: a unit is released
      catalog.set(_catalog(xpsFree: 1));
      await tester.pump();
      await tester.pump();
      expect(find.text('1 of 2 available now'), findsOneWidget);
      expect(find.byKey(const Key('notify-xps')), findsNothing);

      // switch the alert off by hand
      catalog.set(_catalog());
      await tester.pump();
      await tester.pump();
      await tester.tap(find.byKey(const Key('notify-xps')));
      await tester.pump();
      expect(Services.favorites.alertOn('xps'), isFalse);
    });

    testWidgets('Home bar says the model is available now', (tester) async {
      final watcher = AvailabilityWatcher(
          favorites: Services.favorites,
          catalog: catalog,
          notify: (_, __) async {});
      Services.availability = watcher;
      watcher.banners.value = ['xps'];
      await pump(tester,
          AvailabilityBanners(user: student, catalog: _catalog(xpsFree: 1)));
      expect(find.text('Dell XPS 15 is available now'), findsOneWidget);
      await tester.tap(find.byTooltip('Close'));
      await tester.pump();
      expect(watcher.banners.value, isEmpty);
    });
  });
}
