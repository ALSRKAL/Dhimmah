import 'package:dhimmah/core/money/currency.dart';
import 'package:dhimmah/core/theme/app_icons.dart';
import 'package:dhimmah/core/theme/app_theme.dart';
import 'package:dhimmah/core/utils/dates.dart';
import 'package:dhimmah/core/widgets/app_card.dart';
import 'package:dhimmah/core/widgets/money_text.dart';
import 'package:dhimmah/core/widgets/record_rows.dart';
import 'package:dhimmah/data/database/app_database.dart';
import 'package:dhimmah/domain/entities/drafts.dart';
import 'package:dhimmah/domain/enums/debt_enums.dart';
import 'package:dhimmah/domain/enums/obligation_enums.dart';
import 'package:dhimmah/domain/enums/recurrence.dart';
import 'package:dhimmah/features/settings/pin_sheet.dart';
import 'package:dhimmah/l10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/intl.dart' show DateFormat;

import '../support/app_harness.dart';

/// What walking through the app by hand on two phones turned up, each kept from
/// coming back.
void main() {
  late AppDatabase db;
  final DateTime today = dateOnly(DateTime.now());

  setUp(() => db = AppDatabase.memory());
  tearDown(() async => db.close());

  void phone(WidgetTester tester) {
    tester.view.physicalSize = const Size(400, 860);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
  }

  Future<void> settle(WidgetTester tester) async {
    for (int i = 0; i < 4; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 40)),
      );
      await tester.pump(const Duration(milliseconds: 250));
    }
  }

  testWidgets('amounts in recent activity end at the edge of the card', (
    WidgetTester tester,
  ) async {
    phone(tester);
    await seedLedger(db);
    await pumpDhimmah(tester, db: db);
    await settle(tester);
    await tester.scrollUntilVisible(
      find.byType(ActivityRowTile).at(2),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await settle(tester);

    int measured = 0;
    for (final Element element in find.byType(ActivityRowTile).evaluate()) {
      final Finder tile = find.byElementPredicate((Element e) => e == element);
      final Finder amount = find.descendant(
        of: tile,
        matching: find.byType(MoneyText),
      );
      if (amount.evaluate().isEmpty) continue;
      measured++;
      // Arabic: the row ends on the left.
      expect(
        tester.getRect(amount).left - tester.getRect(tile).left,
        lessThanOrEqualTo(20),
        reason: 'the amount stands away from the end of its row',
      );
    }
    expect(measured, greaterThan(1));
  });

  testWidgets('a figure on the chart scale keeps its unit', (
    WidgetTester tester,
  ) async {
    phone(tester);
    final String person = (await buildService(db)
            .createPerson(const PersonDraft(name: 'خالد')))
        .id;
    await buildService(db).createDebt(
      DebtDraft(
        direction: DebtDirection.owedToMe,
        personIds: <String>[person],
        title: 'سلفة',
        principalMinor: 5000000,
        currency: AppCurrency.inr,
        issuedAt: today,
      ),
    );
    await pumpDhimmah(tester, db: db);
    await settle(tester);
    await tester.tap(find.text('المزيد').last);
    await settle(tester);
    await tester.tap(find.text('حركة ديون الشهر'));
    await settle(tester);
    await tester.scrollUntilVisible(
      find.textContaining(' ألف').first,
      200,
      scrollable: find.byType(Scrollable).last,
    );
    await settle(tester);

    for (final Element label in find.textContaining(' ألف').evaluate()) {
      final RenderParagraph text = tester.renderObject<RenderParagraph>(
        find.descendant(
          of: find.byElementPredicate((Element e) => e == label),
          matching: find.byType(RichText),
        ),
      );
      expect(
        text.size.width + 0.5,
        greaterThanOrEqualTo(text.getMaxIntrinsicWidth(double.infinity)),
        reason: '"${text.text.toPlainText()}" is cut',
      );
    }
  });

  testWidgets('a debt page states a far due date once', (
    WidgetTester tester,
  ) async {
    phone(tester);
    final String person = (await buildService(db)
            .createPerson(const PersonDraft(name: 'خالد')))
        .id;
    await buildService(db).createDebt(
      DebtDraft(
        direction: DebtDirection.iOwe,
        personIds: <String>[person],
        title: 'سلفة بعيدة',
        principalMinor: 5000000,
        currency: AppCurrency.inr,
        issuedAt: today,
        dueAt: addDays(today, 40),
      ),
    );
    await pumpDhimmah(tester, db: db);
    await settle(tester);
    await tester.tap(find.text('السجل').last);
    await settle(tester);
    await tester.tap(find.textContaining('سلفة بعيدة').first);
    await settle(tester);

    final Finder row = find.ancestor(
      of: find.text('تاريخ الاستحقاق'),
      matching: find.byType(DetailRow),
    );
    final String month = DateFormat.MMMM('ar').format(addDays(today, 40));
    expect(
      find.descendant(of: row, matching: find.textContaining(month)),
      findsOneWidget,
    );
    expect(
      find.descendant(of: row, matching: find.textContaining('40')),
      findsOneWidget,
      reason: 'the second line says how long is left',
    );
  });

  testWidgets('a commitment page states its next date once', (
    WidgetTester tester,
  ) async {
    phone(tester);
    await buildService(db).createObligation(
      ObligationDraft(
        name: 'إيجار',
        category: ObligationCategory.housing,
        amountMinor: 150000,
        currency: AppCurrency.inr,
        frequency: RecurrenceFrequency.yearly,
        startAt: addDays(today, 40),
      ),
    );
    await buildService(db).ensureOccurrences();
    await pumpDhimmah(tester, db: db);
    await settle(tester);
    await tester.tap(find.text('التزامات').last);
    await settle(tester);
    await tester.tap(find.text('إيجار').first);
    await settle(tester);

    final Finder row = find.ancestor(
      of: find.textContaining('الاستحقاق القادم'),
      matching: find.byType(DetailRow),
    );
    final String month = DateFormat.MMMM('ar').format(addDays(today, 40));
    expect(
      find.descendant(of: row, matching: find.textContaining(month)),
      findsOneWidget,
    );
  });

  testWidgets('the budget card points onward in Arabic', (
    WidgetTester tester,
  ) async {
    phone(tester);
    await buildService(db).createIncome(
      IncomeDraft(
        name: 'راتب',
        amountMinor: 500000,
        currency: AppCurrency.inr,
        frequency: RecurrenceFrequency.monthly,
        startAt: DateTime(today.year, today.month),
        dayOfMonth: 1,
      ),
    );
    await pumpDhimmah(tester, db: db);
    await settle(tester);
    await tester.tap(find.text('التزامات').last);
    await settle(tester);

    // The icon mirrors by itself, so the one that points onward in English is
    // the one that does in Arabic.
    final Finder card = find.byType(AppCard).first;
    expect(AppIcons.chevronRight.matchTextDirection, isTrue);
    expect(
      find.descendant(of: card, matching: find.byIcon(AppIcons.chevronRight)),
      findsOneWidget,
    );
    expect(
      find.descendant(of: card, matching: find.byIcon(AppIcons.chevronLeft)),
      findsNothing,
    );
  });

  testWidgets('the whole PIN sheet is on the screen when it opens', (
    WidgetTester tester,
  ) async {
    phone(tester);
    // The room an iPhone keeps for its home indicator.
    tester.view.padding = const FakeViewPadding(top: 59, bottom: 34);
    tester.view.viewPadding = const FakeViewPadding(top: 59, bottom: 34);
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          theme: AppTheme.light(),
          locale: const Locale('ar'),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: const <LocalizationsDelegate<Object>>[
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          home: Scaffold(
            body: Consumer(
              builder: (BuildContext context, WidgetRef ref, _) => TextButton(
                onPressed: () => createPin(context, ref),
                child: const Text('open'),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));

    final Iterable<ScrollableState> scrollables = tester
        .stateList<ScrollableState>(
          find.descendant(
            of: find.byType(PinSheet),
            matching: find.byType(Scrollable),
          ),
        );
    expect(scrollables, isNotEmpty);
    for (final ScrollableState scrollable in scrollables) {
      expect(
        scrollable.position.maxScrollExtent,
        0,
        reason: 'part of the sheet is below its edge',
      );
    }
  });
}
