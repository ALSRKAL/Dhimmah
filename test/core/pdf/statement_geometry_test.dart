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
import 'package:pdf/widgets.dart' as pw;

import 'pdf_inspector.dart';

/// What the rendered page actually contains.
///
/// These assert on the PDF's own drawing instructions rather than on the widget
/// tree that produced them, because the interesting failures are the ones where
/// the layout code was doing exactly what it was told and the page still came
/// out wrong. The one this file was written for: a long Arabic debt title whose
/// last word was printed past the right margin and clipped, because the width it
/// was wrapped against belonged to a different string from the one that was
/// drawn.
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

  // The document's own geometry. A statement is A4 with 38pt side margins.
  const double pageWidth = 595.276;
  const double margin = 38;
  const double leftEdge = margin;
  const double rightEdge = pageWidth - margin;

  /// How far past a margin a run may land before it counts as overflow.
  ///
  /// The renderer measures a line with kerning applied and then writes the
  /// font's per-glyph widths into the file, so a shaped Arabic word is drawn
  /// about a point and a half wider than it was measured — 0.3% of the column,
  /// and it lands the last word of a right-aligned line just past the margin.
  /// That is the renderer's own arithmetic, not the layout's: the widest
  /// overshoot measured across every sample is 1.44pt, where the defect this
  /// file exists for was 9.3pt and a real clip. The tolerance is set from the
  /// measurement rather than the other way round, and the negative control below
  /// keeps it honest.
  const double measurementSlack = 2.0;

  Future<Uint8List> render(
    StatementData data, {
    AppLanguage language = AppLanguage.arabic,
    NumeralsStyle numerals = NumeralsStyle.latin,
  }) async {
    final AppLocalizations l10n =
        lookupAppLocalizations(Locale(language.code));
    final AppFormatting formatting = AppFormatting(
      language: language,
      numerals: numerals,
      defaultCurrency: data.currency,
      localizations: l10n,
    );
    return StatementDocument(
      data: data,
      localizations: l10n,
      formatting: formatting,
      regularFont: regular,
      semiBoldFont: semiBold,
      mark: mark,
    ).build().save();
  }


/// A PNG's pixel width, read from its own header.
int pngWidth(ByteData png) =>
    (png.getUint8(16) << 24) |
    (png.getUint8(17) << 16) |
    (png.getUint8(18) << 8) |
    png.getUint8(19);

/// A PNG's pixel height, read from its own header.
int pngHeight(ByteData png) =>
    (png.getUint8(20) << 24) |
    (png.getUint8(21) << 16) |
    (png.getUint8(22) << 8) |
    png.getUint8(23);

/// How a shaped word is drawn: the renderer arranges a right-to-left line from
/// the reading side, so a word's glyphs appear in reverse of the order they were
/// shaped in. Comparing against the logical form would fail on every correct
/// document.
String visual(String logicalWord) =>
    shapeArabic(logicalWord).split('').reversed.join();

/// The run text a word is drawn as: Arabic is shaped and reversed, a number or
/// a Latin word is left as written by the renderer.
String drawnWord(String logicalWord) =>
    containsArabic(logicalWord) ? visual(logicalWord) : logicalWord;

/// The line that draws every one of [words].
///
/// A phrase is not one run — the renderer draws a run per word, in visual order
/// — so a label has to be looked for word by word. Looking for its first word
/// alone finds the wrong line: «تاريخ» starts both «تاريخ الاستحقاق» in the
/// summary and «تاريخ الإصدار» in the header.
List<PdfRun> lineWithAllWords(PdfInspection page, String phrase) {
  final List<String> wanted =
      phrase.split(' ').map(visual).toList(growable: false);
  for (final List<PdfRun> line in page.lines) {
    final String drawn = line.map((PdfRun run) => run.text).join(' ');
    if (wanted.every(drawn.contains)) return line;
  }
  return const <PdfRun>[];
}

  double maxOf(double a, double b) => a > b ? a : b;

  /// Nothing may be drawn outside the margins. A run that starts or ends past
  /// them is either clipped by the viewer or printed into the paper's edge.
  void expectInsideMargins(PdfInspection page, String what) {
    for (final PdfRun run in page.runs) {
      expect(
        run.x,
        greaterThanOrEqualTo(leftEdge - measurementSlack),
        reason: '$what: a run starts left of the margin — $run',
      );
      expect(
        run.right,
        lessThanOrEqualTo(rightEdge + measurementSlack),
        reason: '$what: a run ends past the right margin — $run',
      );
      // Nothing may leave the page itself, whatever the renderer's arithmetic
      // does: this is the bound that means "clipped".
      expect(run.x, greaterThanOrEqualTo(0));
      expect(run.right, lessThanOrEqualTo(pageWidth));
    }
  }

  group('a statement with a multi-person record', () {
    test('prints it as an ordinary line, and names nobody else', () async {
      final AppLocalizations l10n = lookupAppLocalizations(const Locale('ar'));
      final PdfInspection page = inspectPdf(
        await render(
          _arabicStatement(
            title: 'فاتورة العشاء',
            extraDebts: <String>['سلفة'],
          ),
        ),
      );

      // Two records put the breakdown table on the page, and the record that is
      // linked to several people is simply one of its rows: its own title, its
      // own figures, and no heading or block of its own.
      expect(
        lineWithAllWords(page, 'فاتورة العشاء'),
        isNotEmpty,
        reason: 'the record has to be named',
      );
      expect(
        lineWithAllWords(page, l10n.reportDebtsBreakdown),
        isNotEmpty,
        reason: 'and to be one row of the ordinary breakdown',
      );
      expect(
        lineWithAllWords(page, 'علي محمد'),
        isEmpty,
        reason: 'a statement speaks for one person, and never names the '
            'others the record is also linked to',
      );
      expectInsideMargins(page, 'a multi-person record');
    });

    test('stays inside the margins when there are several of them', () async {
      final AppLocalizations l10n = lookupAppLocalizations(const Locale('ar'));
      final PdfInspection page = inspectPdf(
        await render(
          _arabicStatement(
            title: 'مشاركة في مصاريف رحلة الصيف الطويلة إلى الجنوب',
            extraDebts: <String>['سلفة', 'قرض', 'إيجار', 'مصاريف', 'فواتير'],
          ),
        ),
      );

      // Long titles and a dozen rows: the table grows and nothing may run off
      // the page. There is no participants column for it to grow into either.
      expectInsideMargins(page, 'several records');
      expect(lineWithAllWords(page, l10n.reportColumnDebt), isNotEmpty);
    });
  });

  group('a period', () {
    final AppLocalizations l10n = lookupAppLocalizations(const Locale('ar'));

    test('prints an opening row and stays inside the page', () async {
      final PdfInspection page = inspectPdf(
        await render(
          _arabicStatement(
            periodFrom: DateTime(2026, 3),
            periodTo: DateTime(2026, 8, 31),
            openingBalanceMinor: 412500,
            closingBalanceMinor: 227500,
          ),
        ),
      );
      expectInsideMargins(page, 'a period');
      // The row that says where the period began, and the dates in the header
      // that say which days it covers.
      expect(
        lineWithAllWords(page, l10n.reportOpeningBalance),
        isNotEmpty,
        reason: 'the opening balance is the first row of the movements',
      );
      expect(
        lineWithAllWords(page, l10n.reportClosingBalance),
        isNotEmpty,
        reason: 'and the closing balance is still the last',
      );
      expect(
        lineWithAllWords(page, l10n.reportPeriod),
        isNotEmpty,
        reason: 'the header has to say the period it covers',
      );
    });

    test('the period reads from its first day to its last', () async {
      final AppFormatting formatting = AppFormatting(
        language: AppLanguage.arabic,
        numerals: NumeralsStyle.latin,
        defaultCurrency: AppCurrency.inr,
        localizations: l10n,
      );
      final String value = l10n.reportPeriodRange(
        formatting.date(DateTime(2026, 8, 9)),
        formatting.date(DateTime(2026, 11, 7)),
      );
      final List<String> expected =
          value.split(' ').map(drawnWord).toList(growable: false);
      final PdfInspection page = inspectPdf(
        await render(
          _arabicStatement(
            periodFrom: DateTime(2026, 8, 9),
            periodTo: DateTime(2026, 11, 7),
            openingBalanceMinor: 412500,
            closingBalanceMinor: 227500,
          ),
        ),
      );
      final List<PdfRun> line = page.lines.firstWhere(
        (List<PdfRun> line) => expected.every(
          (String word) =>
              line.any((PdfRun run) => run.text == word),
        ),
        orElse: () => const <PdfRun>[],
      );
      expect(line, isNotEmpty, reason: 'the header has to state the period');
      // The page is drawn left to right and read right to left, so the line
      // reversed is the order a reader sees: each day in turn.
      expect(
        line.reversed.map((PdfRun run) => run.text).toList(),
        expected,
        reason: 'each day stays between the two words that bound it',
      );
    });

    test('the English period reads the same way round', () async {
      final AppLocalizations english =
          lookupAppLocalizations(const Locale('en'));
      final AppFormatting formatting = AppFormatting(
        language: AppLanguage.english,
        numerals: NumeralsStyle.latin,
        defaultCurrency: AppCurrency.inr,
        localizations: english,
      );
      final String value = english.reportPeriodRange(
        formatting.date(DateTime(2026, 8, 9)),
        formatting.date(DateTime(2026, 11, 7)),
      );
      final List<String> expected =
          value.split(' ').map(drawnWord).toList(growable: false);
      final PdfInspection page = inspectPdf(
        await render(
          _arabicStatement(
            language: AppLanguage.english,
            periodFrom: DateTime(2026, 8, 9),
            periodTo: DateTime(2026, 11, 7),
          ),
          language: AppLanguage.english,
        ),
      );
      final List<PdfRun> line = page.lines.firstWhere(
        (List<PdfRun> line) => expected.every(
          (String word) =>
              line.any((PdfRun run) => run.text == word),
        ),
        orElse: () => const <PdfRun>[],
      );
      expect(line, isNotEmpty, reason: 'the header has to state the period');
      expect(
        line.map((PdfRun run) => run.text).toList(),
        expected,
      );
    });

    test('there is no opening row without a period', () async {
      final PdfInspection page = inspectPdf(await render(_arabicStatement()));
      expect(
        lineWithAllWords(page, l10n.reportOpeningBalance),
        isEmpty,
        reason: 'without a period the first row is the first movement',
      );
      expect(
        lineWithAllWords(page, l10n.reportPeriodUntil),
        isNotEmpty,
        reason: 'and the header says the statement runs to its issue date',
      );
    });

    test('an empty period still prints both balances', () async {
      final PdfInspection page = inspectPdf(
        await render(
          _arabicStatement(
            payments: 0,
            periodFrom: DateTime(2026, 9),
            periodTo: DateTime(2026, 9, 20),
            openingBalanceMinor: 6850000,
            closingBalanceMinor: 6850000,
          ),
        ),
      );
      expectInsideMargins(page, 'an empty period');
      expect(lineWithAllWords(page, l10n.reportOpeningBalance), isNotEmpty);
      expect(lineWithAllWords(page, l10n.reportClosingBalance), isNotEmpty);
    });

    test('the status column and badge belong to today, so a period leaves '
        'them out', () async {
      final PdfInspection withPeriod = inspectPdf(
        await render(
          _arabicStatement(
            extraDebts: <String>['سلفة'],
            periodFrom: DateTime(2026, 3),
            periodTo: DateTime(2026, 8, 31),
            openingBalanceMinor: 412500,
            closingBalanceMinor: 227500,
          ),
        ),
      );
      expect(
        lineWithAllWords(withPeriod, l10n.reportColumnStatus),
        isEmpty,
        reason: 'a period has no status to state',
      );
      expect(
        lineWithAllWords(withPeriod, l10n.statusOverdue),
        isEmpty,
        reason: 'and no badge stating one',
      );

      // The contrast that keeps the assertion honest: the same document without
      // a period still states both.
      final PdfInspection unbounded = inspectPdf(
        await render(_arabicStatement(extraDebts: <String>['سلفة'])),
      );
      expect(
        lineWithAllWords(unbounded, l10n.reportColumnStatus),
        isNotEmpty,
      );
      expect(lineWithAllWords(unbounded, l10n.statusOverdue), isNotEmpty);
    });
  });

  group('no text leaves the page', () {
    test('a long Arabic statement stays inside the margins', () async {
      final PdfInspection page = inspectPdf(await render(_arabicStatement()));
      expectInsideMargins(page, 'Arabic');
      expect(page.runs, isNotEmpty);
    });

    test('the English statement stays inside the margins', () async {
      final PdfInspection page = inspectPdf(
        await render(
          _arabicStatement(language: AppLanguage.english),
          language: AppLanguage.english,
        ),
      );
      expectInsideMargins(page, 'English');
      expect(page.runs, isNotEmpty);
    });

    test('a debt title that cannot be broken does not overflow', () async {
      // The pathological case: one token wider than its column, with no space
      // to break at. It has to be broken by the renderer rather than run off
      // the page.
      final PdfInspection page = inspectPdf(
        await render(
          _arabicStatement(
            title: 'mohammed.abdulrahman.alshami.1990@verylongdomainname.example',
          ),
        ),
      );
      expectInsideMargins(page, 'unbreakable title');
    });

    test('a long note wraps instead of running off', () async {
      final PdfInspection page = inspectPdf(
        await render(
          _arabicStatement(
            notes: 'ملاحظة طويلة جدًا ' * 40,
            options: const StatementOptions(includeNotes: true),
          ),
        ),
      );
      expectInsideMargins(page, 'long note');
    });

    test('a large amount in a narrow column stays inside', () async {
      final PdfInspection page = inspectPdf(
        await render(_arabicStatement(amountMinor: 125000050)),
      );
      expectInsideMargins(page, 'large amount');
    });
  });

  group('reading order', () {
    test('an Arabic line is drawn right to left', () async {
      // The renderer is given the words in logical order and a right-to-left
      // direction, and arranges each line from the right. Read back from the
      // page, the leftmost run must therefore be the last word.
      final PdfInspection page = inspectPdf(
        await render(_arabicStatement()),
      );

      final List<PdfRun> line = page.lineContaining(visual('أحمد'));
      expect(line, isNotEmpty, reason: 'the name was not drawn');

      final List<String> drawn =
          line.map((PdfRun run) => run.text).toList();
      final List<String> logical = <String>[
        'أحمد',
        'محمد',
        'عبد',
        'الرحمن',
        'الشامي',
      ].map(visual).toList();

      // Left to right on the page is last word first.
      expect(drawn, logical.reversed.toList());
    });

    test('a numeric line is not reversed', () async {
      // Numbers are a left-to-right run inside a right-to-left document, and a
      // renderer that reversed every word would turn `₹ 45,500` into
      // `45,500 ₹` — a column of amounts nobody could read.
      final PdfInspection page = inspectPdf(await render(_arabicStatement()));

      final List<PdfRun> line = page.lineContaining('45,500');
      expect(line, isNotEmpty, reason: 'the remaining amount was not drawn');
      expect(
        line.map((PdfRun run) => run.text).join(' '),
        '₹ 45,500',
        reason: 'the amount was reordered',
      );
    });

    test('Arabic-Indic numerals keep their own order too', () async {
      // The numeral style is a user setting, so the statement has to be right
      // in both. Arabic-Indic digits are a separate Unicode block, and the font
      // covers them — but they are still an Arabic Number run, and a renderer
      // that mirrored them would print ٠٠٥٤ for ٤٥٠٠.
      final PdfInspection page = inspectPdf(
        await render(_arabicStatement(), numerals: NumeralsStyle.arabicIndic),
      );
      expectInsideMargins(page, 'Arabic-Indic numerals');

      // The grouping separator stays a Latin comma: the app maps digit shapes
      // and nothing else, so the statement and the screen agree.
      final List<PdfRun> line = page.lineContaining('٤٥,٥٠٠');
      expect(
        line,
        isNotEmpty,
        reason: 'the remaining amount was not drawn in Arabic-Indic digits',
      );
      expect(line.map((PdfRun run) => run.text).join(' '), '₹ ٤٥,٥٠٠');
    });

    test('an English line is drawn left to right', () async {
      final PdfInspection page = inspectPdf(
        await render(
          _arabicStatement(language: AppLanguage.english, name: 'Ahmed Mohammed'),
          language: AppLanguage.english,
        ),
      );
      final List<PdfRun> line = page.lineContaining('Ahmed');
      expect(line, isNotEmpty);
      expect(
        line.map((PdfRun run) => run.text).join(' '),
        startsWith('Ahmed Mohammed'),
      );
    });
  });

  group('what the statement says', () {
    test('a date keeps the space before its year', () async {
      // The renderer placed the words of an Arabic line by their ink rather
      // than their advance, and beside a number the space closed: the issue
      // date printed as «سبتمبر2026», about 0.8pt apart where a space is 2.24.
      // Set word by word and placed by advance, the month is one space from
      // each neighbour.
      final PdfInspection page = inspectPdf(await render(_arabicStatement()));
      final List<PdfRun> line = page.lineContaining(visual('سبتمبر'));
      expect(line, isNotEmpty, reason: 'the issue date was not drawn');

      final PdfRun month =
          line.firstWhere((PdfRun run) => run.text == visual('سبتمبر'));
      final PdfRun year = line.firstWhere((PdfRun run) => run.text == '2026');
      final PdfRun day = line.firstWhere((PdfRun run) => run.text == '23');
      // Read right to left: the day, the month, then the year.
      expect(day.x, greaterThan(month.x));
      expect(month.x, greaterThan(year.x));
      final double beforeMonth = day.x - month.right;
      final double afterMonth = month.x - year.right;
      expect(afterMonth, greaterThan(2.0),
          reason: 'the month and the year are a space apart');
      expect(afterMonth, closeTo(beforeMonth, 0.05),
          reason: 'and the month is not pushed towards either neighbour');
    });

    test('the other party is introduced once, not as a second statement',
        () async {
      final AppLocalizations l10n = lookupAppLocalizations(const Locale('ar'));
      final PdfInspection page = inspectPdf(await render(_arabicStatement()));
      expect(lineWithAllWords(page, l10n.reportStatementFor), isNotEmpty);
      // Both words on one line: «كشف» alone also opens «كشف الحركات», the
      // heading over the history, which is a different thing.
      final List<String> title = l10n.reportStatementTitle
          .split(' ')
          .map(visual)
          .toList(growable: false);
      expect(
        page.lines
            .where(
              (List<PdfRun> line) => title.every(
                (String word) => line.any((PdfRun run) => run.text == word),
              ),
            )
            .length,
        1,
        reason: '«كشف حساب» was the header and the party card both',
      );
    });

    test('who it is from is printed when a name is given, and only then',
        () async {
      final AppLocalizations l10n = lookupAppLocalizations(const Locale('en'));
      final PdfInspection named = inspectPdf(
        await render(
          _arabicStatement(
            language: AppLanguage.english,
            options: const StatementOptions(issuerName: '  Mohammed Alsrkal '),
          ),
          language: AppLanguage.english,
        ),
      );
      // The label and the name are set at different sizes, so they are two
      // runs on two baselines: each is looked for on its own.
      final String label = '${l10n.reportIssuerLabel}:';
      expect(
        named.lineContaining('Alsrkal').map((PdfRun run) => run.text).join(' '),
        'Mohammed Alsrkal',
        reason: 'trimmed, and printed as typed',
      );
      expect(named.runs.where((PdfRun run) => run.text == label), hasLength(1));
      expectInsideMargins(named, 'issuer');

      // No name, no label: an empty "From:" reads as a field left blank.
      final PdfInspection anonymous = inspectPdf(
        await render(
          _arabicStatement(language: AppLanguage.english),
          language: AppLanguage.english,
        ),
      );
      expect(anonymous.runs.where((PdfRun run) => run.text == label), isEmpty);
    });

    test('a long issuer name wraps inside the page', () async {
      final PdfInspection page = inspectPdf(
        await render(
          _arabicStatement(
            options: StatementOptions(
              issuerName: 'محمد عبد الله السركال ' * 6,
            ),
          ),
        ),
      );
      expectInsideMargins(page, 'long issuer');
    });

    test("a payment's note is printed under it only with notes on", () async {
      String words(PdfInspection page) =>
          page.runs.map((PdfRun run) => run.text).join(' ');
      final PdfInspection off = inspectPdf(
        await render(
          _arabicStatement(
            language: AppLanguage.english,
            paymentNote: 'Bank transfer 7741',
          ),
          language: AppLanguage.english,
        ),
      );
      expect(words(off), isNot(contains('7741')),
          reason: 'off by default: a note is often the user\'s own reminder');

      final PdfInspection on = inspectPdf(
        await render(
          _arabicStatement(
            language: AppLanguage.english,
            paymentNote: 'Bank transfer 7741',
            options: const StatementOptions(includeNotes: true),
          ),
          language: AppLanguage.english,
        ),
      );
      expect(words(on), contains('7741'));
      expectInsideMargins(on, 'payment notes');

      final PdfInspection arabic = inspectPdf(
        await render(
          _arabicStatement(
            paymentNote: 'حوالة بنكية رقم 7741 من حساب الراتب ' * 3,
            options: const StatementOptions(includeNotes: true),
          ),
        ),
      );
      expect(words(arabic), contains(visual('حوالة')));
      expectInsideMargins(arabic, 'long Arabic payment notes');
    });

    test('a statement of one debt names the debt', () async {
      // With one debt there is no breakdown table, and the title used to
      // appear nowhere on the page.
      final PdfInspection page = inspectPdf(
        await render(_arabicStatement(title: 'فاتورة خدمات')),
      );
      expect(lineWithAllWords(page, 'فاتورة خدمات'), isNotEmpty);
    });

    test('what is left is said by name, not as "I" or "me"', () async {
      // Read in English, whose words the page keeps as they are written. The
      // user owes here, so the money is the person's: "Owed to <name>". It used
      // to read "I still owe", which is true for whoever made the statement and
      // backwards for whoever is sent it.
      final PdfInspection page = inspectPdf(
        await render(
          _arabicStatement(
            language: AppLanguage.english,
            name: 'Ahmed Mohammed',
          ),
          language: AppLanguage.english,
        ),
      );
      expect(
        page.lineContaining('Owed').map((PdfRun run) => run.text).join(' '),
        'Owed to Ahmed Mohammed',
        reason: 'the figure alone does not say who owes whom',
      );
    });

    test('an Arabic name does not turn an English sentence round', () async {
      // It read "owes أحمد", which says he is the one owed.
      for (final (String name, String expected) in <(String, String)>[
        ('أحمد', '${visual('أحمد')} owes'),
        ('أحمد علي', '${visual('علي')} ${visual('أحمد')} owes'),
        ('أحمد 2', '2 ${visual('أحمد')} owes'),
      ]) {
        final PdfInspection page = inspectPdf(
          await render(
            _arabicStatement(
              language: AppLanguage.english,
              name: name,
              direction: DebtDirection.owedToMe,
            ),
            language: AppLanguage.english,
          ),
        );
        expect(
          page.lineContaining('owes').map((PdfRun run) => run.text).join(' '),
          expected,
        );
      }
    });

    test('the other way round, the person is the one who owes', () async {
      final PdfInspection page = inspectPdf(
        await render(
          _arabicStatement(
            language: AppLanguage.english,
            name: 'Ahmed Mohammed',
            direction: DebtDirection.owedToMe,
          ),
          language: AppLanguage.english,
        ),
      );
      expect(
        page.lineContaining('owes').map((PdfRun run) => run.text).join(' '),
        'Ahmed Mohammed owes',
      );
    });

    test('nothing on the page speaks as the person who made it', () async {
      // Every shape of statement, in both languages: one side, the other, both.
      // «لي» and «عليّ», "I owe" and "owed to me" are the maker's words. The
      // page is sent to the other party, who would read each of them reversed.
      for (final AppLanguage language in AppLanguage.values) {
        for (final List<String> extra in <List<String>>[
          const <String>[],
          const <String>['سلفة', 'Loan'],
        ]) {
          for (final DebtDirection direction in DebtDirection.values) {
            final PdfInspection page = inspectPdf(
              await render(
                _arabicStatement(
                  language: language,
                  extraDebts: extra,
                  direction: direction,
                  payments: 6,
                ),
                language: language,
              ),
            );
            final List<String> words =
                page.runs.map((PdfRun run) => run.text).toList();
            final String all = ' ${words.join(' ')} ';
            for (final String forbidden in <String>[
              visual('لي'),
              visual('عليّ'),
              visual('عليَّ'),
            ]) {
              expect(
                words,
                isNot(contains(forbidden)),
                reason: '${language.name}: the page says «$forbidden»',
              );
            }
            for (final String forbidden in <String>[
              ' I ',
              ' me ',
              ' Me ',
              ' my ',
            ]) {
              expect(
                all,
                isNot(contains(forbidden)),
                reason: '${language.name}: the page says "$forbidden"',
              );
            }
          }
        }
      }
    });

    test('the history ends on the figure the page leads with', () async {
      final AppLocalizations l10n = lookupAppLocalizations(const Locale('en'));
      final PdfInspection page = inspectPdf(
        await render(
          _arabicStatement(language: AppLanguage.english),
          language: AppLanguage.english,
        ),
      );
      // The fixture's last entry leaves 67,500 standing.
      expect(
        page
            .lineContaining(l10n.reportClosingBalance.split(' ').first)
            .map((PdfRun run) => run.text)
            .join(' '),
        '${l10n.reportClosingBalance} ₹ 67,500',
      );
    });

    test('a debt and a payment sit in different columns', () async {
      // They used to share one "amount" column, and whether a line raised the
      // balance or lowered it could only be learned from its description.
      final PdfInspection page = inspectPdf(
        await render(
          _arabicStatement(language: AppLanguage.english),
          language: AppLanguage.english,
        ),
      );
      final PdfRun payment = page
          .lineContaining('35,000')
          .firstWhere((PdfRun run) => run.text == '35,000');
      final PdfRun debt = page
          .lineContaining('34,500')
          .firstWhere((PdfRun run) => run.text == '34,500');
      expect(
        (payment.right - debt.right).abs(),
        greaterThan(40),
        reason: 'the two amounts end at the same edge, so share a column',
      );
    });

    test('an Arabic table gives each column its own width', () async {
      // The renderer keys a width by where a cell is drawn, and an Arabic table
      // draws its columns in reverse: the title, the widest column, was given
      // the due date's narrow width and broke over several lines.
      final PdfInspection page = inspectPdf(
        await render(_arabicStatement(extraDebts: <String>['سلفة'])),
      );
      const String title = 'مشاركة في مصاريف السفر';
      final Set<String> words = title.split(' ').map(visual).toSet();
      final List<PdfRun> drawn = lineWithAllWords(page, title)
          .where((PdfRun run) => words.contains(run.text))
          .toList();
      expect(drawn, hasLength(words.length),
          reason: 'the title was broken over several lines');

      // The title column is the first 22% of a two-sided table, from the right.
      const double titleColumn = (rightEdge - leftEdge) * 0.22;
      for (final PdfRun run in drawn) {
        expect(run.x, greaterThanOrEqualTo(rightEdge - titleColumn),
            reason: 'the title left its column — $run');
        expect(run.right, lessThanOrEqualTo(rightEdge + measurementSlack),
            reason: 'the title ran past the margin — $run');
      }
    });

    test('a two-sided balance keeps its figure on the column edge', () async {
      // The side is named first, so the figure sits against the edge like the
      // amounts beside it. Named after it, the figure moved with the width of
      // the word. The word is the person's — «له», "Is owed" — because the
      // user owing is the person being owed.
      final PdfInspection english = inspectPdf(
        await render(
          _arabicStatement(
            language: AppLanguage.english,
            extraDebts: <String>['Loan'],
          ),
          language: AppLanguage.english,
        ),
      );
      expect(
        english.lineContaining('67,500').map((PdfRun run) => run.text).join(' '),
        endsWith('Is owed · ₹ 67,500'),
      );

      final PdfInspection arabic = inspectPdf(
        await render(_arabicStatement(extraDebts: <String>['سلفة'])),
      );
      final List<PdfRun> line = arabic.lineContaining('67,500');
      // The balance is the leftmost column of an Arabic table.
      expect(
        line.map((PdfRun run) => run.text).join(' '),
        startsWith('₹ 67,500 · ${visual('له')}'),
      );
      expect(line.first.x, lessThan(leftEdge + 8),
          reason: 'the figure is against the far edge of its column');
    });

    test('debts both ways are stated apart, with their difference', () async {
      final AppLocalizations l10n = lookupAppLocalizations(const Locale('ar'));
      // One debt the user owes, 45,500, and one owed to them, 8,500.
      final PdfInspection arabic = inspectPdf(
        await render(_arabicStatement(extraDebts: <String>['سلفة'])),
      );
      expect(arabic.lineContaining('37,000'), isNotEmpty,
          reason: '45,500 owed by the user less 8,500 owed to them');
      expect(
        lineWithAllWords(arabic, l10n.detailTotal),
        isEmpty,
        reason: 'a total adding both sides describes no one',
      );
      expectInsideMargins(arabic, 'debts both ways');

      final PdfInspection english = inspectPdf(
        await render(
          _arabicStatement(
            language: AppLanguage.english,
            extraDebts: <String>['Loan'],
          ),
          language: AppLanguage.english,
        ),
      );
      expect(
        english.lineContaining('Net').map((PdfRun run) => run.text).join(' '),
        startsWith('Net owed to'),
      );
    });
  });

  group('the reading side', () {
    // A heading is the one thing on a page that has to start where the eye
    // starts. These were laid out as rows only as wide as their own text, so the
    // page put them against the left margin: «ملخص الحساب» sat under the
    // document number instead of over the summary it names.
    test('an Arabic heading starts at the right margin', () async {
      final AppLocalizations l10n =
          lookupAppLocalizations(const Locale('ar'));
      final PdfInspection page = inspectPdf(
        await render(
          // The breakdown only appears when there is more than one debt.
          _arabicStatement(extraDebts: <String>['قرض سيارة']),
        ),
      );

      for (final String title in <String>[
        l10n.reportAccountSummary,
        l10n.reportDebtsBreakdown,
        l10n.reportMovementsTitle,
      ]) {
        final List<PdfRun> line = lineWithAllWords(page, title);
        expect(line, isNotEmpty, reason: '"$title" was not drawn');
        final double right = line
            .map((PdfRun run) => run.right)
            .reduce((double a, double b) => a > b ? a : b);
        expect(
          right,
          greaterThan(rightEdge - 12),
          reason: '"$title" does not start at the reading side — '
              'its rightmost run ends at ${right.toStringAsFixed(1)}',
        );
      }
    });

    test('the summary facts start at the right margin', () async {
      final AppLocalizations l10n =
          lookupAppLocalizations(const Locale('ar'));
      final PdfInspection page = inspectPdf(await render(_arabicStatement()));

      // The currency note is the whole row, so its rightmost run is the row's.
      final List<PdfRun> currency = lineWithAllWords(page, l10n.fieldCurrency);
      expect(currency, isNotEmpty, reason: 'the currency note was not drawn');
      expect(
        currency.map((PdfRun run) => run.right).reduce(maxOf),
        greaterThan(rightEdge - 12),
        reason: 'the currency note does not start at the reading side',
      );

      // The status row is the badge and then the due date. The badge's word is
      // not the rightmost ink — the dot that leads it is — so the assertion is
      // the property that matters rather than a position: the row is on the
      // reading side of the page, and the badge comes before the date in it.
      final List<PdfRun> status = lineWithAllWords(page, l10n.statusOverdue);
      expect(status, isNotEmpty, reason: 'the status badge was not drawn');
      final double statusRight =
          status.map((PdfRun run) => run.right).reduce(maxOf);
      expect(
        statusRight,
        greaterThan((leftEdge + rightEdge) / 2),
        reason: 'the status row is not on the reading side',
      );

      // Both are on the same baseline, so the question is which comes first in
      // reading order: in a right-to-left row, the rightmost run is the one read
      // first, and that has to be the status word.
      expect(
        lineWithAllWords(page, l10n.detailDueOn),
        isNotEmpty,
        reason: 'the due date was not drawn',
      );
      final PdfRun rightmost = status.reduce(
        (PdfRun a, PdfRun b) => a.right > b.right ? a : b,
      );
      expect(
        rightmost.text,
        contains(visual(l10n.statusOverdue)),
        reason: 'the badge is not the first thing read in its row',
      );
    });

    test('the English statement keeps its headings on the left', () async {
      // The same rows, the other way round: a fix that right-aligned everything
      // would be just as wrong.
      final AppLocalizations l10n =
          lookupAppLocalizations(const Locale('en'));
      final PdfInspection page = inspectPdf(
        await render(
          _arabicStatement(language: AppLanguage.english),
          language: AppLanguage.english,
        ),
      );
      final List<PdfRun> line =
          page.lineContaining(l10n.reportAccountSummary.split(' ').first);
      expect(line, isNotEmpty);
      final double left =
          line.map((PdfRun run) => run.x).reduce((double a, double b) => a < b ? a : b);
      expect(left, lessThan(leftEdge + 12));
    });
  });

  group('pages', () {
    test('a long payment history flows onto more pages', () async {
      final PdfInspection page =
          inspectPdf(await render(_arabicStatement(payments: 300)));
      expect(page.pageCount, greaterThan(1));
      expectInsideMargins(page, 'multi-page');
    });

    test('the column header repeats on every page', () async {
      final PdfInspection page =
          inspectPdf(await render(_arabicStatement(payments: 300)));
      // The payment history's date column, drawn once per page.
      final int headerLines = page.lines
          .where(
            (List<PdfRun> line) =>
                line.any((PdfRun run) => run.text == visual('التاريخ')),
          )
          .length;
      expect(
        headerLines,
        page.pageCount,
        reason: 'the table header did not repeat on every page',
      );
    });

    test('a statement with no payments still renders its empty note', () async {
      final PdfInspection page =
          inspectPdf(await render(_arabicStatement(payments: 0)));
      expect(page.pageCount, 1);
      expectInsideMargins(page, 'no payments');
    });
  });

  group('the detector itself', () {
    test('an overflow that is really there is reported', () async {
      // A test that passes on both a correct and a broken document is worth
      // nothing, and the check above is only meaningful if it can fail. This
      // draws a line wider than the page on purpose, the way the old renderer
      // did by accident, and asserts the inspector sees it.
      final pw.Document document = pw.Document();
      document.addPage(
        pw.Page(
          pageFormat: PdfPageFormat.a4,
          theme: pw.ThemeData.withFont(base: pw.Font.ttf(regular)),
          margin: const pw.EdgeInsets.fromLTRB(38, 34, 38, 52),
          build: (pw.Context context) => pw.Text(
            'a line that is deliberately far too long to fit inside the '
            'content box of this page and must therefore be reported '
            'a line that is deliberately far too long to fit inside the '
            'content box of this page and must therefore be reported',
            softWrap: false,
            style: const pw.TextStyle(fontSize: 11),
          ),
        ),
      );
      final PdfInspection page = inspectPdf(await document.save());
      final Iterable<PdfRun> outside =
          page.runs.where((PdfRun run) => run.right > rightEdge + 20);
      expect(
        outside,
        isNotEmpty,
        reason: 'the inspector did not notice a line drawn past the margin',
      );
    });

    test('a document inside its margins reports nothing', () async {
      final PdfInspection page = inspectPdf(await render(_arabicStatement()));
      expect(
        page.runs.where(
          (PdfRun run) =>
              run.x < leftEdge - measurementSlack ||
              run.right > rightEdge + measurementSlack,
        ),
        isEmpty,
      );
    });
  });

  group('content survives the trip', () {
    test('every debt title in the source appears in the document', () async {
      final PdfInspection page = inspectPdf(
        await render(
          _arabicStatement(
            extraDebts: <String>['قرض سيارة', 'مشاركة في مصاريف السفر'],
          ),
        ),
      );
      // Word by word: the renderer draws one run per word, so a phrase is not a
      // contiguous string on the page even though it is one in the data.
      final String all = page.runs.map((PdfRun run) => run.text).join(' ');
      for (final String word in <String>['قرض', 'سيارة', 'مصاريف', 'السفر']) {
        expect(
          all.contains(visual(word)),
          isTrue,
          reason: '"$word" is missing from the document',
        );
      }
    });

    test('a name, title or note that opens with «لا» is printed', () async {
      // The renderer's bidirectional pass threw on any paragraph that starts
      // with a lam-alef, so none of these statements could be generated.
      final PdfInspection page = inspectPdf(
        await render(
          _arabicStatement(
            name: 'لانا',
            title: 'لابتوب',
            notes: 'لا توجد ملاحظات أخرى على هذا الدين. ' * 6,
            options: const StatementOptions(includeNotes: true),
          ),
        ),
      );
      final String all = page.runs.map((PdfRun run) => run.text).join(' ');
      expect(all, contains(visual('لانا')));
      expect(all, contains(visual('لابتوب')));
      expect(all, contains(visual('ملاحظات')));
      expectInsideMargins(page, 'lines that open with lam-alef');
    });

    test('every character on the page has a glyph in the font', () async {
      // A box in a word is invisible to every other check here: the text is
      // all there, it just cannot be read. The renderer joined a shadda and its
      // vowel into a ligature the font does not have, and «دفعة مسدَّدة» and
      // «تُسدَّد» printed one each.
      final PdfInspection page = inspectPdf(
        await render(
          _arabicStatement(
            title: 'مشاركة مُسدَّدة',
            notes: 'تُسدَّد على دفعات مِن الراتب، شهريًّا.',
            options: const StatementOptions(includeNotes: true),
          ),
        ),
      );
      final TtfParser regularFace = TtfParser(regular);
      final TtfParser semiBoldFace = TtfParser(semiBold);
      final Set<int> missing = <int>{
        for (final PdfRun run in page.runs)
          for (final int code in run.text.runes)
            if (!regularFace.charToGlyphIndexMap.containsKey(code) ||
                !semiBoldFace.charToGlyphIndexMap.containsKey(code))
              code,
      };
      expect(
        missing.map((int code) => code.toRadixString(16)),
        isEmpty,
        reason: 'these code points print as a box',
      );
      expect(
        page.runs.map((PdfRun run) => run.text).join(' '),
        contains('\u0651'),
        reason: 'the shadda itself is still drawn',
      );
    });

    test('a mixed Arabic and Latin note keeps both orders', () async {
      final PdfInspection page = inspectPdf(
        await render(
          _arabicStatement(
            notes: 'تم الدفع إلى Ahmed بمبلغ 1,250 INR',
            options: const StatementOptions(includeNotes: true),
          ),
        ),
      );
      expectInsideMargins(page, 'mixed note');
      final String all = page.runs.map((PdfRun run) => run.text).join(' ');
      // The Latin words are untouched and the Arabic is shaped.
      expect(all, contains('Ahmed'));
      expect(all, contains('1,250'));
      expect(all, contains('INR'));
      expect(all, contains(visual('الدفع')));
    });

    test('the brand mark is drawn, not skipped', () async {
      // The header carries the artwork itself. If the asset stopped loading the
      // document would still render, just without its logo — which is exactly
      // the kind of failure nothing else notices.
      final PdfInspection page = inspectPdf(await render(_arabicStatement()));
      expect(page.runs, isNotEmpty);
      expect(
        page.drawsImage,
        isTrue,
        reason: 'the mark was never drawn on any page',
      );
      // And it is the mark's own artwork, not a placeholder. The expectation is
      // read from the asset rather than written down, so re-exporting the
      // reference at a different size does not fail a test that is really about
      // whether the logo is in the document at all.
      final ByteData asset =
          await rootBundle.load('assets/icon/mark_document.png');
      expect(
        page.imageSize,
        <int>[pngWidth(asset), pngHeight(asset)],
        reason: 'the embedded image is not the document mark',
      );
    });
  });
}

// --- Fixtures ----------------------------------------------------------------

/// A statement with the shapes that break layout: a long name, a title with
/// spaces, several currencies' worth of amounts, and a configurable history.
StatementData _arabicStatement({
  /// The document's language, which is what decides its reading direction. The
  /// strings come from the localizations the caller passes, so a fixture with
  /// English words and an Arabic language is a right-to-left document that
  /// happens to be written in English — which is not the thing any test here
  /// means to check.
  AppLanguage language = AppLanguage.arabic,
  String name = 'أحمد محمد عبد الرحمن الشامي',
  String title = 'مشاركة في مصاريف السفر',
  String? notes,
  int payments = 3,
  int amountMinor = 4550000,
  List<String> extraDebts = const <String>[],
  DebtDirection direction = DebtDirection.iOwe,
  StatementOptions options = const StatementOptions(),
  String? paymentNote,
  DateTime? periodFrom,
  DateTime? periodTo,
  int openingBalanceMinor = 0,
  int? closingBalanceMinor,
}) {
  const AppCurrency currency = AppCurrency.inr;
  final DateTime today = DateTime(2026, 9, 23);

  return StatementData(
    documentNumber: 'DHM-2026-1234',
    generatedAt: today,
    language: language,
    personName: name,
    phone: '+967 771 234 567',
    currency: currency,
    totalMinor: 6850000,
    paidMinor: 2300000,
    remainingMinor: amountMinor,
    status: DebtLifecycleStatus.overdue,
    dueAt: DateTime(2026, 9, 17),
    debts: <StatementDebtLine>[
      StatementDebtLine(
        title: title,
        direction: direction,
        principal: const Money(6850000, currency),
        paid: const Money(2300000, currency),
        remaining: Money(amountMinor, currency),
        status: DebtLifecycleStatus.overdue,
        dueAt: DateTime(2026, 9, 17),
      ),
      for (final String extra in extraDebts)
        StatementDebtLine(
          title: extra,
          direction: direction.opposite,
          principal: const Money(850000, currency),
          paid: const Money(0, currency),
          remaining: const Money(850000, currency),
          status: DebtLifecycleStatus.upcoming,
          dueAt: DateTime(2026, 9, 26),
        ),
    ],
    entries: <StatementEntry>[
      for (int i = 0; i < payments; i++)
        StatementEntry(
          date: DateTime(2026, 3, 7).add(Duration(days: i * 5)),
          kind: i.isEven
              ? StatementEntryKind.payment
              : StatementEntryKind.debtCreated,
          direction: direction,
          amountMinor: 3500000 - i * 50000,
          balanceAfterMinor: 6850000 - i * 50000,
          balanceDirection: direction,
          currency: currency,
          debtTitle: i == 1 ? 'سلفة شخصية' : null,
          note: i.isEven ? paymentNote : null,
        ),
    ],
    options: options,
    notes: notes,
    periodFrom: periodFrom,
    periodTo: periodTo,
    openingBalanceMinor: openingBalanceMinor,
    closingBalanceMinor: closingBalanceMinor,
  );
}
