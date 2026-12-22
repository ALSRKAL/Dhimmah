import 'dart:typed_data';

import 'package:dhimmah/core/brand/brand_mark.dart';
import 'package:dhimmah/core/formatting/app_formatting.dart';
import 'package:dhimmah/core/money/currency.dart';
import 'package:dhimmah/core/money/money.dart';
import 'package:dhimmah/core/pdf/pdf_text.dart';
import 'package:dhimmah/core/pdf/statement_document.dart';
import 'package:dhimmah/core/pdf/statement_models.dart';
import 'package:dhimmah/domain/enums/debt_enums.dart';
import 'package:dhimmah/domain/enums/preference_enums.dart';
import 'package:dhimmah/l10n/generated/app_localizations.dart';
import 'package:flutter/material.dart' show Locale;
import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:pdf/pdf.dart';

import 'pdf_inspector.dart';

/// Money taken is red and money paid back is green, wherever a document prints
/// it, so the two are told apart without reading the column's name.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const AppCurrency currency = AppCurrency.inr;
  late ByteData regular;
  late ByteData semiBold;
  late BrandMark mark;

  setUpAll(() async {
    await initializeDateFormatting('ar');
    regular =
        await rootBundle.load('assets/fonts/IBMPlexSansArabic-Regular.ttf');
    semiBold =
        await rootBundle.load('assets/fonts/IBMPlexSansArabic-SemiBold.ttf');
    mark = await BrandMark.load();
  });

  final AppLocalizations l10n = lookupAppLocalizations(const Locale('ar'));
  final AppFormatting formatting = AppFormatting(
    language: AppLanguage.arabic,
    numerals: NumeralsStyle.latin,
    defaultCurrency: currency,
    localizations: l10n,
  );

  bool drawnIn(PdfRun run, PdfColor color) =>
      (run.fill[0] - color.red).abs() < 0.01 &&
      (run.fill[1] - color.green).abs() < 0.01 &&
      (run.fill[2] - color.blue).abs() < 0.01;

  /// Every run that draws [figure] is in [color], and there is one at least.
  void expectColor(PdfInspection page, String figure, PdfColor color) {
    final List<PdfRun> runs = page.runs
        .where((PdfRun run) => run.text.contains(figure))
        .toList(growable: false);
    expect(runs, isNotEmpty, reason: '$figure is not on the page');
    for (final PdfRun run in runs) {
      expect(drawnIn(run, color), isTrue, reason: '$run is ${run.fill}');
    }
  }

  StatementDebtLine line(
    String title,
    int total,
    int paid, {
    DebtDirection direction = DebtDirection.owedToMe,
    AppCurrency of = currency,
  }) => StatementDebtLine(
    title: title,
    direction: direction,
    principal: Money(total, of),
    paid: Money(paid, of),
    remaining: Money(total - paid, of),
    status: DebtLifecycleStatus.active,
  );

  StatementEntry entry(StatementEntryKind kind, int amount, int balance) =>
      StatementEntry(
        date: DateTime(2026, 9, 3),
        kind: kind,
        direction: DebtDirection.owedToMe,
        amountMinor: amount,
        balanceAfterMinor: balance,
        balanceDirection: DebtDirection.owedToMe,
        currency: currency,
      );

  Future<PdfInspection> statement(
    List<StatementDebtLine> debts,
    List<StatementEntry> entries, {
    AppCurrency of = currency,
  }) async {
    int sum(Money Function(StatementDebtLine) part) => debts.fold(
      0,
      (int total, StatementDebtLine debt) => total + part(debt).minorUnits,
    );
    return inspectPdf(
      await StatementDocument(
        data: StatementData(
          documentNumber: 'DHM-1',
          generatedAt: DateTime(2026, 12, 23),
          language: AppLanguage.arabic,
          personName: 'أحمد',
          phone: null,
          currency: of,
          totalMinor: sum((StatementDebtLine debt) => debt.principal),
          paidMinor: sum((StatementDebtLine debt) => debt.paid),
          remainingMinor: sum((StatementDebtLine debt) => debt.remaining),
          status: DebtLifecycleStatus.active,
          debts: debts,
          entries: entries,
          options: const StatementOptions(),
        ),
        localizations: l10n,
        formatting: formatting,
        regularFont: regular,
        semiBoldFont: semiBold,
        mark: mark,
      ).build().save(),
    );
  }

  test('a debt is red and a payment green, in every table', () async {
    final PdfInspection page = await statement(
      <StatementDebtLine>[
        line('بضاعة', 1110000, 222000),
        line('سلفة', 3330000, 444000),
      ],
      <StatementEntry>[
        entry(StatementEntryKind.debtCreated, 5550000, 7770000),
        entry(StatementEntryKind.payment, 666000, 8880000),
      ],
    );
    for (final String taken in <String>['11,100', '33,300', '44,400', '55,500']) {
      expectColor(page, taken, DocumentColors.debt);
    }
    for (final String paid in <String>['2,220', '4,440', '6,660']) {
      expectColor(
        page,
        paid,
        DocumentColors.settled,
      );
    }
    // What is left is neither: the balance stays in ink.
    expectColor(page, '77,700', DocumentColors.ink);
  });

  test('a two-sided summary colours each side', () async {
    final PdfInspection page = await statement(
      <StatementDebtLine>[
        line('بضاعة', 1110000, 0),
        line('إيجار', 300000, 0, direction: DebtDirection.iOwe),
      ],
      const <StatementEntry>[],
    );
    final List<PdfRun> owed = page.runs
        .where((PdfRun run) => run.text.contains('3,000'))
        .toList(growable: false);
    expect(
      owed.any((PdfRun run) => drawnIn(run, DocumentColors.settled)),
      isTrue,
    );
  });

  test('a receipt states the money paid in green', () async {
    final PdfInspection page = inspectPdf(
      await ReceiptDocument(
        data: ReceiptData(
          number: 'RCP-1',
          issuedAt: DateTime(2026, 12, 23),
          language: AppLanguage.arabic,
          personName: 'أحمد',
          direction: DebtDirection.owedToMe,
          amount: const Money(8500000, currency),
          paidAt: DateTime(2026, 12, 15),
          remainingNow: const Money(100000, currency),
          lines: const <ReceiptLine>[
            ReceiptLine(
              debtTitle: 'بضاعة',
              amount: Money(5500000, currency),
              remainingNow: Money(0, currency),
            ),
            ReceiptLine(
              debtTitle: 'جوال',
              amount: Money(3000000, currency),
              remainingNow: Money(100000, currency),
            ),
          ],
        ),
        localizations: l10n,
        formatting: formatting,
        regularFont: regular,
        semiBoldFont: semiBold,
        mark: mark,
      ).build().save(),
    );
    for (final String paid in <String>['85,000', '55,000', '30,000']) {
      expectColor(page, paid, DocumentColors.settled);
    }
  });

  // The rial's sign is a word of its own, so a narrow column could put it on a
  // line above the number it belongs to.
  test('an amount too wide for its column gets smaller, not broken', () async {
    final PdfInspection page = await statement(
      <StatementDebtLine>[
        line('بضاعة', 987654321050, 123456789050, of: AppCurrency.yer),
        line('سلفة', 11100000, 0, of: AppCurrency.yer),
      ],
      const <StatementEntry>[],
      of: AppCurrency.yer,
    );
    final List<PdfRun> amounts = page.runs
        .where((PdfRun run) => run.text.contains('1,234,567,890.50'))
        .toList(growable: false);
    // The summary, the debt's row and the total.
    expect(amounts, hasLength(3));
    for (final PdfRun amount in amounts) {
      expect(
        page.runs.any(
          (PdfRun run) =>
              run != amount &&
              run.page == amount.page &&
              (run.y - amount.y).abs() < 0.5 &&
              // Beside it, on whichever side the sign goes.
              ((run.x - amount.right).abs() < 8 ||
                  (amount.x - run.right).abs() < 8),
        ),
        isTrue,
        reason: 'the sign of $amount went to another line',
      );
    }
  });

  test('a mark after a number is drawn after it in Arabic', () {
    expect(markAfterNumber('2026،'), '،2026');
    expect(markAfterNumber('2026.'), '.2026');
    expect(markAfterNumber('12,500.50'), '12,500.50');
    expect(markAfterNumber('12:30'), '12:30');
    expect(markAfterNumber('أحمد،'), 'أحمد،');
    expect(markAfterNumber('60%'), '60%');
  });
}
