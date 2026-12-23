import 'package:dhimmah/core/money/currency.dart';
import 'package:dhimmah/core/theme/app_theme.dart';
import 'package:dhimmah/core/widgets/form_fields.dart';
import 'package:dhimmah/data/database/app_database.dart';
import 'package:dhimmah/l10n/generated/app_localizations.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/app_harness.dart';

/// The key iOS's decimal keypad does not have.
///
/// iOS draws a number pad with no return key, so a field whose only input is
/// digits had no way to dismiss the keyboard. The bar above the keys is that
/// key: one "Done", at the trailing edge. Android's keypad has its own, so the
/// bar is not drawn there.
void main() {
  Future<void> pumpField(
    WidgetTester tester, {
    required TargetPlatform platform,
    ValueChanged<int>? onChanged,
  }) async {
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('ar'),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: const <LocalizationsDelegate<Object>>[
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        theme: AppTheme.light().copyWith(platform: platform),
        home: Scaffold(
          body: Padding(
            padding: const EdgeInsets.all(16),
            child: AmountField(
              label: 'المبلغ',
              currency: AppCurrency.inr,
              onChanged: onChanged ?? (int value) {},
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> focusField(WidgetTester tester) async {
    await tester.tap(find.byType(TextFormField));
    await tester.pumpAndSettle();
  }

  testWidgets('iOS shows a Done bar over the keyboard', (WidgetTester tester) async {
    await pumpField(tester, platform: TargetPlatform.iOS);
    expect(find.text('تم'), findsNothing, reason: 'not before the field is focused');

    await focusField(tester);
    expect(find.text('تم'), findsOneWidget);
  });

  testWidgets('Done leaves the field and takes the bar away',
      (WidgetTester tester) async {
    await pumpField(tester, platform: TargetPlatform.iOS);
    await focusField(tester);
    await tester.tap(find.text('تم'));
    await tester.pumpAndSettle();

    expect(find.text('تم'), findsNothing);
    final EditableText editable =
        tester.widget<EditableText>(find.byType(EditableText));
    expect(editable.focusNode.hasFocus, isFalse);
  });

  testWidgets('Android does not draw a second return key',
      (WidgetTester tester) async {
    await pumpField(tester, platform: TargetPlatform.android);
    await focusField(tester);
    expect(find.text('تم'), findsNothing);
  });

  testWidgets('the Done bar never covers the pinned Save button', (
    WidgetTester tester,
  ) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
    final AppDatabase db = AppDatabase.memory();
    addTearDown(db.close);
    addTearDown(tester.view.reset);
    await pumpDhimmah(tester, db: db);
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('إضافة'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('دين لي'));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(TextFormField).first);
    tester.view.viewInsets =
        FakeViewPadding(bottom: 300 * tester.view.devicePixelRatio);
    await tester.pumpAndSettle();

    final Rect bar = tester.getRect(
      find.ancestor(of: find.text('تم'), matching: find.byType(Material)).at(1),
    );
    final Rect save =
        tester.getRect(find.widgetWithText(FilledButton, 'حفظ الدين'));
    final double keys =
        tester.view.physicalSize.height / tester.view.devicePixelRatio - 300;
    expect(bar.bottom, moreOrLessEquals(keys), reason: 'on top of the keys');
    expect(save.bottom, lessThanOrEqualTo(bar.top));

    // Leaving the field gives the room back.
    await tester.tap(find.text('تم'));
    await tester.pumpAndSettle();
    expect(find.text('تم'), findsNothing);
    expect(
      tester.getRect(find.widgetWithText(FilledButton, 'حفظ الدين')).bottom,
      greaterThan(save.bottom + 40),
    );
    debugDefaultTargetPlatformOverride = null;
  });

  testWidgets('a comma typed on an iPhone keypad is the decimal point', (
    WidgetTester tester,
  ) async {
    tester.view
      ..physicalSize = const Size(390, 844)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    int? saved;
    await pumpField(
      tester,
      platform: TargetPlatform.iOS,
      onChanged: (int value) => saved = value,
    );
    await focusField(tester);
    String shown = '';
    for (final String key in '1,500'.split('')) {
      shown += key;
      tester.testTextInput.updateEditingValue(
        TextEditingValue(
          text: shown,
          selection: TextSelection.collapsed(offset: shown.length),
        ),
      );
      await tester.pump();
      shown = tester
          .widget<EditableText>(find.byType(EditableText))
          .controller
          .text;
    }
    expect(shown, '1.500');
    expect(saved, 150, reason: 'one and a half, not fifteen hundred');
  });
}
