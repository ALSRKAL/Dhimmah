import 'currency.dart';

/// Moving a stored amount between two numbers of decimals, exactly or not at
/// all.
///
/// An amount is an integer count of minor units, so a record whose currency is
/// corrected from one with two decimals to one with three has to have every
/// stored figure multiplied by ten — otherwise 10.00 becomes 1.000, a tenth of
/// what the user typed, silently. Going the other way divides, and division is
/// only allowed when nothing is left over: rounding would invent or drop money
/// the user never entered.

/// [minorUnits] counted in [fromDecimals] places, counted in [toDecimals]
/// places; null when it cannot be written there without losing a digit.
int? rescaleMinor(
  int minorUnits, {
  required int fromDecimals,
  required int toDecimals,
}) {
  if (fromDecimals == toDecimals) return minorUnits;
  if (toDecimals > fromDecimals) {
    return minorUnits * AppCurrency.minorFactorFor(toDecimals - fromDecimals);
  }
  final int divisor = AppCurrency.minorFactorFor(fromDecimals - toDecimals);
  if (minorUnits % divisor != 0) return null;
  return minorUnits ~/ divisor;
}

/// Thrown when a record's figures cannot be written in its new currency as they
/// are: a fraction the currency has no place for, or a figure past its ceiling.
///
/// The form shows a message in the user's language; nothing has been written
/// when this is thrown.
class CurrencyChangeNotPossibleException implements Exception {
  const CurrencyChangeNotPossibleException(this.from, this.to);

  final AppCurrency from;
  final AppCurrency to;

  @override
  String toString() => 'CurrencyChangeNotPossibleException('
      '${from.code} → ${to.code})';
}
