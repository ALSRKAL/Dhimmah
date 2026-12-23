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

import 'pdf_inspector.dart';

/// A receipt and a statement in every currency, read back from the page.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late ByteData regular;
  late ByteData semiBold;
  late BrandMark mark;

  setUpAll(() async {
    await initializeDateFormatting('ar');
    await initializeDateFormatting('en');
    regular =
        await rootBundle.load('assets/fonts/IBMPlexSansArabic-Regular.ttf');
    semiBold =
        await rootBundle.load('assets/fonts/IBMPlexSansArabic-SemiBold.ttf');
    mark = await BrandMark.load();
  });

  Future<PdfInspection> receipt(
    AppCurrency currency,
    AppLanguage language, {
    String? note,
  }) {
    final AppLocalizations l10n = lookupAppLocalizations(Locale(language.code));
    return ReceiptDocument(
      data: ReceiptData(
        number: 'RCP-1',
        issuedAt: DateTime(2026, 11, 13),
        language: language,
        personName: 'Ahmed',
        direction: DebtDirection.owedToMe,
        // 4,321 and the smallest unit, so every decimal has to be drawn.
        amount: Money(4321 * currency.minorFactor + 1, currency),
        paidAt: DateTime(2026, 11, 10),
        remainingNow: Money(7000 * currency.minorFactor, currency),
        note: note,
      ),
      localizations: l10n,
      formatting: AppFormatting(
        language: language,
        numerals: NumeralsStyle.latin,
        defaultCurrency: currency,
        localizations: l10n,
      ),
      regularFont: regular,
      semiBoldFont: semiBold,
      mark: mark,
    ).build().save().then((Uint8List bytes) => inspectPdf(bytes));
  }

  /// A statement of one debt with one payment on it.
  Future<PdfInspection> statement(AppCurrency currency, AppLanguage language) {
    final AppLocalizations l10n = lookupAppLocalizations(Locale(language.code));
    final int remaining = 4321 * currency.minorFactor + 1;
    final int paid = 7000 * currency.minorFactor;
    return StatementDocument(
      data: StatementData(
        documentNumber: 'DHM-1',
        generatedAt: DateTime(2026, 11, 13),
        language: language,
        personName: 'Ahmed',
        phone: null,
        currency: currency,
        totalMinor: paid + remaining,
        paidMinor: paid,
        remainingMinor: remaining,
        status: DebtLifecycleStatus.active,
        debts: <StatementDebtLine>[
          StatementDebtLine(
            title: 'سلفة',
            direction: DebtDirection.iOwe,
            principal: Money(paid + remaining, currency),
            paid: Money(paid, currency),
            remaining: Money(remaining, currency),
            status: DebtLifecycleStatus.active,
          ),
        ],
        entries: <StatementEntry>[
          StatementEntry(
            date: DateTime(2026, 11, 10),
            kind: StatementEntryKind.payment,
            direction: DebtDirection.iOwe,
            amountMinor: paid,
            balanceAfterMinor: remaining,
            currency: currency,
          ),
        ],
        options: const StatementOptions(),
      ),
      localizations: l10n,
      formatting: AppFormatting(
        language: language,
        numerals: NumeralsStyle.latin,
        defaultCurrency: currency,
        localizations: l10n,
      ),
      regularFont: regular,
      semiBoldFont: semiBold,
      mark: mark,
    ).build().save().then((Uint8List bytes) => inspectPdf(bytes));
  }

  void expectAmounts(PdfInspection page, AppCurrency currency) {
    final String all = page.runs.map((PdfRun r) => r.text).join(' ');
    expect(
      all,
      contains(
        switch (currency.decimals) {
          0 => '4,322',
          3 => '4,321.001',
          _ => '4,321.01',
        },
      ),
    );
    expect(all, contains('7,000'));
    expect(all, isNot(contains('7,000.0')), reason: 'no empty decimals');
    final String symbol = containsArabic(currency.symbol)
        ? shapeArabic(currency.symbol).split('').reversed.join()
        : currency.symbol;
    expect(
      all.contains(symbol) || all.contains(currency.symbol),
      isTrue,
      reason: '${currency.symbol} is not on the page: $all',
    );
  }

  for (final AppCurrency currency in AppCurrency.values) {
    for (final AppLanguage language in AppLanguage.values) {
      test('a receipt in ${currency.code}, ${language.code}', () async {
        expectAmounts(await receipt(currency, language), currency);
      });
      test('a statement in ${currency.code}, ${language.code}', () async {
        expectAmounts(await statement(currency, language), currency);
      });
    }
  }

  group('a character that stands for several', () {
    // Everything the renderer's ordering pass takes apart and loses count of,
    // found by giving it each character on its own: ﷼ is one, and so are ½, ™,
    // … and ﷺ. One of them as a word in Arabic text used to stop the document
    // from being made.
    const List<(int, int)> ranges = <(int, int)>[
      (0xA8, 0xBE), (0x132, 0x149), (0x2017, 0x2057), (0x20A8, 0x20A8),
      (0x2100, 0x2189), (0x222C, 0x2230), (0x2469, 0x24B5), (0x3200, 0x33FF),
      (0xFB00, 0xFB17), (0xFBDD, 0xFBFB), (0xFC00, 0xFD3D), (0xFD50, 0xFD8F),
      (0xFD92, 0xFDC7), (0xFDF0, 0xFDFD), (0xFE70, 0xFE71), (0xFEF5, 0xFEFC), //
    ];
    final List<String> characters = <String>[
      for (final (int from, int to) in ranges)
        for (int code = from; code <= to; code++) String.fromCharCode(code),
    ];

    test('never stops a document, alone or against a word', () async {
      const int perPage = 40;
      for (int i = 0; i < characters.length; i += perPage) {
        final Iterable<String> some = characters.skip(i).take(perPage);
        await receipt(
          AppCurrency.yer,
          AppLanguage.arabic,
          note: <String>[
            'ملاحظة',
            for (final String c in some) ...<String>[c, 'ب$c', '$cب', '$c 5', '5$c'],
          ].join(' '),
        );
      }
    });

    test('a phrase is printed as its words', () async {
      final PdfInspection page = await receipt(
        AppCurrency.yer,
        AppLanguage.arabic,
        note: 'محمدﷺ',
      );
      final String all = page.runs.map((PdfRun r) => r.text).join(' ');
      for (final String word in <String>['محمد', 'صلى', 'عليه', 'وسلم']) {
        expect(all, contains(shapeArabic(word).split('').reversed.join()));
      }
    });

    test('the sign and its amount are both there when they touch', () async {
      final PdfInspection page = await receipt(
        AppCurrency.usd,
        AppLanguage.arabic,
        note: 'دفعت ﷼500 نقداً',
      );
      final List<String> runs =
          page.runs.map((PdfRun r) => r.text).toList();
      expect(runs, containsAll(<String>['﷼', '500']));
    });

    test('a word that mixes Arabic with a sign prints no empty box', () async {
      final PdfInspection page = await receipt(
        AppCurrency.usd,
        AppLanguage.arabic,
        note: 'محمد/علي دفعة(1) لانا2 أَحمد٢ ½كيلو سطر\r\nثانٍ',
      );
      final List<String> runs = page.runs.map((PdfRun r) => r.text).toList();
      String drawn(String word) => shapeArabic(word).split('').reversed.join();
      expect(runs, contains('${drawn('علي')}/${drawn('محمد')}'));
      expect(runs, contains('(1)${drawn('دفعة')}'));
      expect(runs, contains(startsWith('2')));
    });

    test('a word wider than the page is broken, and none of it is lost',
        () async {
      final String word = '${'ب' * 150}/${'ت' * 150}';
      final PdfInspection page = await receipt(
        AppCurrency.usd,
        AppLanguage.arabic,
        note: word,
      );
      int count(String letter) {
        // Its isolated, initial, medial and final forms.
        final int isolated = shapeArabic(letter).runes.single;
        return page.runs
            .expand((PdfRun run) => run.text.runes)
            .where((int code) => code >= isolated && code < isolated + 4)
            .length;
      }

      // The page has a ب or a ت of its own here and there.
      expect(count('ب'), greaterThanOrEqualTo(150));
      expect(count('ت'), greaterThanOrEqualTo(150));
      for (final PdfRun run in page.runs) {
        expect(run.x, greaterThanOrEqualTo(0), reason: 'off the page');
      }
    });
  });
}
