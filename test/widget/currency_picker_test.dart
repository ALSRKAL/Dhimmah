import 'package:dhimmah/core/money/currency.dart';
import 'package:dhimmah/core/theme/app_theme.dart';
import 'package:dhimmah/core/widgets/currency_picker_sheet.dart';
import 'package:dhimmah/core/widgets/form_fields.dart';
import 'package:dhimmah/data/database/app_database.dart';
import 'package:dhimmah/data/repositories/settings_repository_impl.dart';
import 'package:dhimmah/l10n/enum_labels.dart';
import 'package:dhimmah/l10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/app_harness.dart';

/// Choosing a currency from the full list, and what the amount beside it does
/// when the currency changes.
void main() {
  Widget app(Widget body, {String language = 'ar', double scale = 1}) =>
      MaterialApp(
        theme: AppTheme.light(),
        locale: Locale(language),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: const <LocalizationsDelegate<Object>>[
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        builder: (BuildContext context, Widget? child) => MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(textScaler: TextScaler.linear(scale)),
          child: child!,
        ),
        home: Scaffold(body: body),
      );

  void phone(WidgetTester tester, double width, double height) {
    tester.view.physicalSize = Size(width, height);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
  }

  group('the sheet', () {
    Future<void> open(
      WidgetTester tester, {
      required ValueChanged<AppCurrency?> onPicked,
      AppCurrency value = AppCurrency.usd,
      AppCurrency? suggested,
      List<AppCurrency> inUse = const <AppCurrency>[],
      String language = 'ar',
      double scale = 1,
    }) async {
      await tester.pumpWidget(
        app(
          Builder(
            builder: (BuildContext context) => TextButton(
              onPressed: () async => onPicked(
                await pickCurrency(
                  context,
                  value: value,
                  suggested: suggested,
                  inUse: inUse,
                ),
              ),
              child: const Text('open'),
            ),
          ),
          language: language,
          scale: scale,
        ),
      );
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
    }

    testWidgets('typing narrows it, and a tap returns the currency', (
      WidgetTester tester,
    ) async {
      AppCurrency? picked;
      await open(tester, onPicked: (AppCurrency? c) => picked = c);
      await tester.enterText(find.byType(TextField), 'اردن');
      await tester.pump();
      expect(find.byType(ListTile), findsOneWidget);
      await tester.tap(find.text('دينار أردني'));
      await tester.pumpAndSettle();
      expect(picked, AppCurrency.jod);
    });

    testWidgets('an Arabic app is searched in English too', (
      WidgetTester tester,
    ) async {
      await open(tester, onPicked: (_) {});
      await tester.enterText(find.byType(TextField), 'kuwait');
      await tester.pump();
      expect(find.text('دينار كويتي'), findsOneWidget);
    });

    testWidgets('nothing found says so, and clearing brings the list back', (
      WidgetTester tester,
    ) async {
      await open(tester, onPicked: (_) {});
      await tester.enterText(find.byType(TextField), 'زززز');
      await tester.pump();
      expect(find.text('لا توجد عملة بهذا الاسم.'), findsOneWidget);
      await tester.tap(find.widgetWithText(TextButton, 'مسح'));
      await tester.pump();
      expect(find.text('عملات عربية'), findsOneWidget);
    });

    testWidgets('each currency is listed once, the likely ones first', (
      WidgetTester tester,
    ) async {
      phone(tester, 411, 4000);
      await open(
        tester,
        onPicked: (_) {},
        suggested: AppCurrency.yer,
        inUse: <AppCurrency>[AppCurrency.kwd, AppCurrency.usd],
      );
      expect(find.byType(ListTile), findsNWidgets(AppCurrency.values.length));
      final List<double> tops = <double>[
        for (final String name in <String>[
          'الأقرب إليك', 'ريال يمني', 'دولار أمريكي', 'دينار كويتي',
          'عملات عربية', 'ريال سعودي', 'عملات أخرى', 'يورو', //
        ])
          tester.getTopLeft(find.text(name)).dy,
      ];
      expect(tops, List<double>.of(tops)..sort());
    });

    for (final (double width, double scale, String language)
        in <(double, double, String)>[
      for (final double width in <double>[360, 411])
        for (final double scale in <double>[1, 1.3])
          for (final String language in <String>['ar', 'en'])
            (width, scale, language),
    ]) {
      testWidgets('every row fits at $width × $scale in $language', (
        WidgetTester tester,
      ) async {
        phone(tester, width, 6000);
        await open(
          tester,
          onPicked: (_) {},
          suggested: AppCurrency.mru,
          language: language,
          scale: scale,
        );
        expect(tester.takeException(), isNull);
        final AppLocalizations l10n = lookupAppLocalizations(Locale(language));
        for (final AppCurrency currency in AppCurrency.values) {
          expect(find.text(currency.label(l10n)), findsOneWidget);
        }
      });
    }

    testWidgets('it stays usable above a keyboard on a small phone', (
      WidgetTester tester,
    ) async {
      phone(tester, 360, 640);
      tester.view.viewInsets = const FakeViewPadding(bottom: 300);
      tester.view.viewPadding = const FakeViewPadding(top: 30);
      tester.view.padding = const FakeViewPadding(top: 30);
      await open(tester, onPicked: (_) {}, scale: 1.5);
      await tester.enterText(find.byType(TextField), 'زززز');
      await tester.pump();
      expect(tester.takeException(), isNull);
      expect(find.byType(TextField).hitTestable(), findsOneWidget);
      expect(
        tester.getTopLeft(find.byType(BottomSheet)).dy,
        greaterThanOrEqualTo(30),
        reason: 'the drag handle is under the status bar',
      );
    });
  });

  group('the amount when the currency under it changes', () {
    /// A form in miniature: it holds minor units, as the real ones do.
    Future<({int? Function() minor, void Function(AppCurrency) change})> form(
      WidgetTester tester, {
      required AppCurrency currency,
      required int? initial,
    }) async {
      int? minor = initial;
      AppCurrency current = currency;
      late StateSetter rebuild;
      await tester.pumpWidget(
        app(
          StatefulBuilder(
            builder: (BuildContext context, StateSetter setState) {
              rebuild = setState;
              return AmountField(
                label: 'المبلغ',
                currency: current,
                initialMinor: minor,
                onChanged: (int value) => setState(() => minor = value),
                onRejected: () => setState(() => minor = null),
              );
            },
          ),
        ),
      );
      return (
        minor: () => minor,
        change: (AppCurrency c) => rebuild(() => current = c),
      );
    }

    String shown(WidgetTester tester) =>
        tester.widget<EditableText>(find.byType(EditableText)).controller.text;

    testWidgets('the figure stays, and is counted in the new minor units', (
      WidgetTester tester,
    ) async {
      final f = await form(tester, currency: AppCurrency.usd, initial: 1050);
      f.change(AppCurrency.kwd);
      await tester.pumpAndSettle();
      expect(shown(tester), '10.50');
      expect(f.minor(), 10500);
    });

    testWidgets('spare zeros go, so ten never reads as ten thousand', (
      WidgetTester tester,
    ) async {
      final f = await form(tester, currency: AppCurrency.kwd, initial: 10000);
      expect(shown(tester), '10.000');
      f.change(AppCurrency.usd);
      await tester.pumpAndSettle();
      expect(shown(tester), '10.00');
      expect(f.minor(), 1000);
      f.change(AppCurrency.jpy);
      await tester.pumpAndSettle();
      expect(shown(tester), '10');
      expect(f.minor(), 10);
    });

    testWidgets('a fraction it cannot hold is refused, never cut', (
      WidgetTester tester,
    ) async {
      final f = await form(tester, currency: AppCurrency.kwd, initial: 10125);
      f.change(AppCurrency.usd);
      await tester.pumpAndSettle();
      expect(shown(tester), '10.125', reason: 'what was typed is not touched');
      expect(f.minor(), isNull);
      expect(
        find.text('هذه العملة تقبل خانتين عشريتين على الأكثر.'),
        findsOneWidget,
      );
      // And back again is a good amount.
      f.change(AppCurrency.kwd);
      await tester.pumpAndSettle();
      expect(f.minor(), 10125);
      expect(find.textContaining('خانتين'), findsNothing);
    });

    testWidgets('typing a fraction where there are none says why', (
      WidgetTester tester,
    ) async {
      final f = await form(tester, currency: AppCurrency.jpy, initial: null);
      await tester.enterText(find.byType(EditableText), '10.5');
      await tester.pumpAndSettle();
      expect(f.minor(), isNull);
      expect(find.text('هذه العملة بلا كسور. اكتب مبلغًا صحيحًا.'),
          findsOneWidget);
      await tester.enterText(find.byType(EditableText), '105');
      await tester.pumpAndSettle();
      expect(f.minor(), 105);
      expect(find.textContaining('بلا كسور'), findsNothing);
    });
  });

  testWidgets('the first run can pick a currency outside the short list', (
    WidgetTester tester,
  ) async {
    final AppDatabase db = AppDatabase.memory();
    addTearDown(db.close);
    await pumpDhimmah(tester, db: db, onboardingCompleted: false);
    await tester.pumpAndSettle();
    await tester.tap(find.text('ابدأ الآن'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('كل العملات'));
    await tester.pumpAndSettle();
    expect(find.byType(CurrencyPickerSheet), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'قطر');
    await tester.pump();
    await tester.tap(find.text('ريال قطري'));
    await tester.pumpAndSettle();
    // Back on the step, it is there and it is the one chosen.
    expect(find.text('ريال قطري'), findsOneWidget);
    await tester.tap(find.text('التالي'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('ليس الآن'));
    await tester.pumpAndSettle();
    expect(
      (await SettingsRepositoryImpl(db).get()).defaultCurrency,
      AppCurrency.qar,
    );
  });

  testWidgets('a keyboard that dips below nothing as it leaves is harmless', (
    WidgetTester tester,
  ) async {
    // What an iPhone did while the list was closing: see
    // `KeyboardInsets`.
    final AppDatabase db = AppDatabase.memory();
    addTearDown(db.close);
    addTearDown(tester.view.reset);
    await pumpDhimmah(tester, db: db, onboardingCompleted: false);
    await tester.pumpAndSettle();
    await tester.tap(find.text('ابدأ الآن'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('كل العملات'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'كويت');
    tester.view.viewInsets = const FakeViewPadding(bottom: 300);
    await tester.pump();
    await tester.tap(find.text('دينار كويتي'));
    for (final double height in <double>[200, 40, -1, -3, -0.5, 0]) {
      tester.view.viewInsets = FakeViewPadding(bottom: height);
      await tester.pump(const Duration(milliseconds: 16));
      expect(tester.takeException(), isNull, reason: 'at $height');
    }
    await tester.pumpAndSettle();
    expect(find.text('دينار كويتي'), findsOneWidget);
  });
}
