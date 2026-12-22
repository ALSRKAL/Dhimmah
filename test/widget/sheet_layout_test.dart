import 'package:dhimmah/core/formatting/app_formatting.dart';
import 'package:dhimmah/core/theme/app_theme.dart';
import 'package:dhimmah/core/widgets/bottom_sheet_shell.dart';
import 'package:dhimmah/domain/enums/preference_enums.dart';
import 'package:dhimmah/l10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';

void main() {
  for (final TextDirection direction in TextDirection.values) {
    testWidgets('a sheet title lines up with its content in $direction', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light(),
          home: Directionality(
            textDirection: direction,
            child: const Material(
              child: AppSheet(
                title: 'Title',
                child: Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: Text('Body'),
                ),
              ),
            ),
          ),
        ),
      );
      final Rect title = tester.getRect(find.text('Title'));
      final Rect body = tester.getRect(find.text('Body'));
      if (direction == TextDirection.rtl) {
        expect(title.right, body.right);
      } else {
        expect(title.left, body.left);
      }
    });
  }

  test('an Arabic date uses the same digits as the amounts next to it', () async {
    await initializeDateFormatting('ar');
    final DateFormatter dates = DateFormatter(
      language: AppLanguage.arabic,
      localizations: lookupAppLocalizations(const Locale('ar')),
    );
    expect(dates.medium(DateTime(2026, 12, 23)), contains('23'));
    expect(dates.long(DateTime(2026, 12, 23)), contains('2026'));
  });
}
