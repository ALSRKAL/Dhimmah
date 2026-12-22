import 'package:dhimmah/core/formatting/app_formatting.dart';
import 'package:dhimmah/core/money/currency.dart';
import 'package:dhimmah/core/money/money.dart';
import 'package:dhimmah/core/theme/app_theme.dart';
import 'package:dhimmah/core/widgets/app_card.dart';
import 'package:dhimmah/core/widgets/hero_amount.dart';
import 'package:dhimmah/domain/enums/preference_enums.dart';
import 'package:dhimmah/l10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

/// At the system's largest text an amount gets smaller; it is never cut and
/// never broken over two lines, because either one reads as another amount.
void main() {
  Future<void> pump(WidgetTester tester, Widget child) async {
    tester.view
      ..physicalSize = const Size(390, 844)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        locale: const Locale('ar'),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        builder: (BuildContext context, Widget? page) => MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(textScaler: const TextScaler.linear(3)),
          child: AppFormattingScope(
            formatting: AppFormatting(
              language: AppLanguage.arabic,
              numerals: NumeralsStyle.latin,
              defaultCurrency: AppCurrency.yer,
              localizations: AppLocalizations.of(context),
            ),
            child: page!,
          ),
        ),
        home: Scaffold(
          body: Padding(padding: const EdgeInsets.all(16), child: child),
        ),
      ),
    );
    await tester.pump(const Duration(seconds: 1));
  }

  void expectWhole(WidgetTester tester, String figure) {
    final RenderParagraph text =
        tester.renderObject<RenderParagraph>(find.textContaining(figure));
    expect(text.didExceedMaxLines, isFalse);
    expect(
      text.getBoxesForSelection(
        TextSelection(
          baseOffset: 0,
          extentOffset: text.text.toPlainText().length,
        ),
      ).map((TextBox box) => box.top.round()).toSet().length,
      lessThanOrEqualTo(2),
      reason: 'one line, give or take the sign drawn with another font',
    );
    final Rect drawn = tester.getRect(find.textContaining(figure));
    expect(drawn.left, greaterThanOrEqualTo(0));
    expect(drawn.right, lessThanOrEqualTo(390));
  }

  for (final bool animate in <bool>[true, false]) {
    testWidgets('the main balance, animated: $animate', (
      WidgetTester tester,
    ) async {
      await pump(
        tester,
        HeroAmount(
          const Money(123456789050, AppCurrency.yer),
          animate: animate,
        ),
      );
      expect(tester.takeException(), isNull);
      expectWhole(tester, '1,234,567,890.50');
    });
  }

  testWidgets('a figure in a detail row', (WidgetTester tester) async {
    await pump(
      tester,
      const DetailRow(
        label: 'إجمالي الدخل',
        value: '200,000.50',
        isAmount: true,
      ),
    );
    final double line = tester.getSize(find.text('200,000.50')).height;
    expectWhole(tester, '200,000.50');
    final RenderParagraph text =
        tester.renderObject<RenderParagraph>(find.text('200,000.50'));
    expect(text.getMaxIntrinsicHeight(double.infinity), line);
  });
}
