import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:labai_tracker/app/services.dart';
import 'package:labai_tracker/data/catalog_repository.dart';
import 'package:labai_tracker/domain/format.dart';
import 'package:labai_tracker/l10n/l10n.dart';
import 'package:labai_tracker/models/app_user.dart';
import 'package:labai_tracker/models/catalog.dart';
import 'package:labai_tracker/models/localized_text.dart';
import 'package:labai_tracker/screens/catalog_screen.dart';
import 'package:labai_tracker/screens/home_tab.dart';

class _FixedCatalog implements CatalogSource {
  _FixedCatalog(this.catalog);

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

LText _l(String en, String ar, String he) =>
    LText({'en': en, 'ar': ar, 'he': he});

Catalog _catalog() => Catalog(
      categories: [
        EquipmentCategory(
            id: 'laptops',
            name: _l('Laptops', 'حواسيب محمولة', 'מחשבים ניידים'),
            iconKey: 'laptop',
            colorHex: '#246C67',
            tintHex: '#E3F0EE',
            order: 0),
        EquipmentCategory(
            id: 'boards',
            name: _l('Dev boards', 'لوحات تطوير', 'לוחות פיתוח'),
            iconKey: 'board',
            colorHex: '#4B6F2E',
            tintHex: '#EAF2E2',
            order: 1),
      ],
      models: [
        EquipmentModel(
          id: 'xps',
          categoryId: 'laptops',
          name: 'Dell XPS 15',
          specs: 'i7 · 32 GB',
          tags: [_l('AI / GPU', 'ذكاء اصطناعي / GPU', 'AI / GPU')],
          os: 'win',
        ),
        const EquipmentModel(
            id: 'uno', categoryId: 'boards', name: 'Arduino Uno', specs: 'R3'),
      ],
      units: const [
        EquipmentUnit(
            id: 'xps-01',
            modelId: 'xps',
            configName: '',
            branchId: 'lab',
            status: UnitStatus.available,
            qrCode: 'LABAI:xps-01'),
        EquipmentUnit(
            id: 'uno-01',
            modelId: 'uno',
            configName: '',
            branchId: 'lab',
            status: UnitStatus.loaned,
            qrCode: 'LABAI:uno-01'),
      ],
      branches: [
        Branch(
            id: 'lab',
            name: _l('Engineering lab', 'مختبر الهندسة', 'מעבדת הנדסה'),
            hours: _l('Open until 18:00', 'مفتوح حتى 18:00', 'פתוח עד 18:00'),
            location: _l('Bldg 3', 'مبنى 3', 'בניין 3')),
      ],
    );

const _user = AppUser(uid: 'u1', fullName: 'Dana Levi', studentNo: '123456');

Future<void> _pump(WidgetTester tester, String lang, Widget home) async {
  tester.view.physicalSize = const Size(900, 2400);
  tester.view.devicePixelRatio = 2;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(MaterialApp(
    locale: Locale(lang),
    supportedLocales: AppLanguage.supportedLocales,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    home: Scaffold(body: home),
  ));
  await tester.pump();
}

void main() {
  setUpAll(() async {
    await initializeDateFormatting();
    Services.catalog = _FixedCatalog(_catalog());
  });

  const expectations = {
    'en': (TextDirection.ltr, 'Categories', 'Laptops'),
    'ar': (TextDirection.rtl, 'الفئات', 'حواسيب محمولة'),
    'he': (TextDirection.rtl, 'קטגוריות', 'מחשבים ניידים'),
  };

  for (final entry in expectations.entries) {
    final lang = entry.key;
    final (direction, heading, category) = entry.value;

    testWidgets('Home in $lang: direction and translated text', (tester) async {
      await _pump(tester, lang,
          HomeTab(user: _user, loansStream: Stream.value(const [])));
      final context = tester.element(find.byType(HomeTab));
      expect(Directionality.of(context), direction);
      expect(find.text(heading), findsOneWidget);
      expect(find.text(category), findsWidgets);
      expect(tester.takeException(), isNull);
    });

    testWidgets('Catalog in $lang: direction and translated text',
        (tester) async {
      await _pump(tester, lang, const CatalogScreen(user: _user));
      final context = tester.element(find.byType(CatalogScreen));
      expect(Directionality.of(context), direction);
      expect(find.text(category), findsWidgets);
      expect(find.text(AppLocalizations.of(context).catalogTitle),
          findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }

  test('LText falls back to English, then to any language', () {
    expect(LText.fromRaw({'en': 'Cable', 'ar': 'كابل'}).of('he'), 'Cable');
    expect(LText.fromRaw('Old string').of('ar'), 'Old string');
    expect(LText.fromRaw({'he': 'כבל'}).of('ar'), 'כבל');
    expect(LText.fromRaw(null).of('en'), '');
    expect(localized({'en': 'A', 'ar': 'ب'}, const Locale('ar')), 'ب');
  });

  test('Numbers and dates use Western digits in every language', () {
    final d = DateTime(2026, 12, 15, 9, 5);
    for (final lang in ['en', 'ar', 'he']) {
      final text = formatDateTime(d, lang);
      expect(RegExp(r'[٠-٩۰-۹]').hasMatch(text), isFalse, reason: text);
      expect(text, contains('15'));
      expect(text, contains('09:05'));
    }
    expect(westernDigits('٠١٢٣٤٥٦٧٨٩'), '0123456789');
  });

  test('Plurals follow the language rules', () {
    final ar = lookupAppLocalizations(const Locale('ar'));
    final counts = [for (final n in [0, 1, 2, 3, 11, 100]) ar.daysCount(n)];
    expect(counts.toSet().length, counts.length);
    for (final c in counts) {
      expect(RegExp(r'[٠-٩]').hasMatch(c), isFalse, reason: c);
    }
    expect(lookupAppLocalizations(const Locale('en')).daysCount(1), '1 day');
    expect(lookupAppLocalizations(const Locale('en')).daysCount(2), '2 days');
  });
}
