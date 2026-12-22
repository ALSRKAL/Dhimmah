import 'package:dhimmah/core/money/currency.dart';
import 'package:dhimmah/core/money/money.dart';
import 'package:dhimmah/core/money/rescale.dart';
import 'package:dhimmah/core/utils/money_input.dart';
import 'package:dhimmah/domain/services/amount_rules.dart';
import 'package:flutter_test/flutter_test.dart';

/// What every currency in the catalogue must satisfy.
///
/// The loops run over [AppCurrency.values], so a currency added later is held to
/// the same rules without a new test.
void main() {
  /// Decimals of every currency that has reached a user's phone. Only ever add.
  const Map<String, int> shippedDecimals = <String, int>{
    'INR': 2,
    'USD': 2,
    'SAR': 2,
    'AED': 2,
    'YER': 2,
    'EUR': 2,
    'GBP': 2,
  };

  group('the catalogue', () {
    test('a shipped currency never changes its decimals', () {
      shippedDecimals.forEach((String code, int decimals) {
        expect(
          AppCurrency.tryParse(code)?.decimals,
          decimals,
          reason: 'the decimals of a shipped currency never change: every '
              'amount stored in $code would be worth something else',
        );
      });
    });

    test('every code is unique, three capitals, and reads back as itself', () {
      final Set<String> codes = <String>{};
      for (final AppCurrency currency in AppCurrency.values) {
        expect(currency.code, matches(RegExp(r'^[A-Z]{3}$')));
        expect(codes.add(currency.code), isTrue, reason: currency.code);
        // No code the app can write is ever read through the fallback.
        expect(AppCurrency.tryParse(currency.code), currency);
      }
    });

    test('a symbol is ambiguous exactly when two currencies share it', () {
      for (final AppCurrency currency in AppCurrency.values) {
        final int users = AppCurrency.values
            .where((AppCurrency c) => c.symbol == currency.symbol)
            .length;
        expect(currency.hasAmbiguousSymbol, users > 1, reason: currency.code);
      }
      expect(AppCurrency.sar.hasAmbiguousSymbol, isTrue);
      expect(AppCurrency.yer.hasAmbiguousSymbol, isTrue);
      expect(AppCurrency.aed.hasAmbiguousSymbol, isFalse);
    });

    test('the ceiling is safe to add up and to draw', () {
      const int maxInt64 = 0x7FFFFFFFFFFFFFFF;
      for (final AppCurrency currency in AppCurrency.values) {
        final int ceiling = AmountRules.maxMinorFor(currency);
        // 100,000 records, all at the ceiling.
        expect(ceiling, lessThanOrEqualTo(maxInt64 ~/ 100000),
            reason: currency.code);
        // The formatter divides as a double, exact up to 2^53.
        expect(ceiling, lessThan(1 << 53), reason: currency.code);
      }
    });

    test('the ceiling of a shipped currency is not lowered', () {
      for (final String code in shippedDecimals.keys) {
        expect(
          AmountRules.maxMinorFor(AppCurrency.tryParse(code)!),
          greaterThanOrEqualTo(AmountRules.maxMinor),
          reason: 'records already stored in $code would fail validation',
        );
      }
    });
  });

  group('typing and reading back, in every currency', () {
    for (final AppCurrency currency in AppCurrency.values) {
      test(currency.code, () {
        final int factor = currency.minorFactor;
        final int ceiling = AmountRules.maxMinorFor(currency);

        for (final int minor in <int>[
          1,
          factor,
          factor + 1,
          12345678,
          ceiling - 1,
          ceiling,
        ]) {
          final String text = formatMinorForInput(minor, currency);
          expect(parseAmountToMinor(text, currency), minor, reason: text);
          expect(fractionDigitsIn(text), currency.decimals, reason: text);
          expect(AmountRules.isValid(minor, currency), isTrue);
        }

        expect(AmountRules.isValid(0, currency), isFalse);
        expect(AmountRules.isValid(ceiling + 1, currency), isFalse);
        expect(
          parseAmountToMinor(
            formatMinorForInput(ceiling + 1, currency),
            currency,
          ),
          isNull,
        );

        if (currency.decimals == 0) {
          // `1.500` here is more likely fifteen hundred than one and a half.
          expect(parseAmountToMinor('1.5', currency), isNull);
          expect(parseAmountToMinor('1.500', currency), isNull);
          expect(parseAmountToMinor('1500', currency), 1500);
          expect(parseAmountToMinor('١٬٥٠٠', currency), 1500);
        } else {
          final int half = factor + factor ~/ 2;
          expect(parseAmountToMinor('1.5', currency), half);
          expect(parseAmountToMinor('١٫٥', currency), half);
          // Extra digits are cut, never rounded up.
          final String nines = '0.${'9' * (currency.decimals + 1)}';
          expect(parseAmountToMinor(nines, currency), factor - 1);
        }
      });
    }
  });

  group('moving an amount between numbers of decimals', () {
    int? move(int minor, int from, int to) =>
        rescaleMinor(minor, fromDecimals: from, toDecimals: to);

    test('more decimals is always exact', () {
      expect(move(1000, 2, 3), 10000);
      expect(move(5, 0, 3), 5000);
      expect(move(5, 0, 2), 500);
    });

    test('fewer decimals only when nothing is left over', () {
      expect(move(10000, 3, 2), 1000);
      expect(move(10005, 3, 2), isNull);
      expect(move(1000, 2, 0), 10);
      expect(move(1050, 2, 0), isNull);
    });

    test('the same decimals changes nothing', () {
      expect(move(1051, 2, 2), 1051);
      expect(move(0, 3, 2), 0);
    });

    test('there and back is the same amount', () {
      for (final int from in <int>[0, 2, 3]) {
        for (final int to in <int>[0, 2, 3]) {
          final int? there = move(777000, from, to);
          if (there != null) expect(move(there, to, from), 777000);
        }
      }
    });

    test('Money keeps its figure and takes the new currency', () {
      expect(
        const Money(1051, AppCurrency.inr).rescaleTo(AppCurrency.usd),
        const Money(1051, AppCurrency.usd),
      );
    });
  });
}
