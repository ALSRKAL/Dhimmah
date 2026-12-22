import 'package:flutter/services.dart';
import 'package:intl/intl.dart';

import '../../domain/services/amount_rules.dart';
import '../money/currency.dart';
import '../money/rescale.dart';

/// Parsing and formatting for the amount input.
///
/// Kept away from the widget so the tricky part — accepting both numbering
/// systems and both grouping conventions without ever producing a `double` — can
/// be tested directly. Everything here works in integer minor units.

/// Western digits, Arabic-Indic digits, and the extended Arabic-Indic digits used
/// on Persian and Urdu keyboards.
const String _arabicIndicDigits = '٠١٢٣٤٥٦٧٨٩';
const String _extendedArabicDigits = '۰۱۲۳۴۵۶۷۸۹';

/// Characters that can only ever mean "decimal point": `.` in the West and `٫`
/// in Arabic.
const String _decimalCharacters = '.٫';

/// Thousands separators: `,` in the West and `٬` in Arabic, plus the space some
/// locales group with. A `,` can be a decimal point too: [_pointForComma].
const String _groupingCharacters = ',٬\u00A0 ';

/// Converts Arabic-Indic digits to ASCII so one parser handles every keyboard a
/// user might have.
String normaliseDigits(String input) {
  final StringBuffer buffer = StringBuffer();
  for (final int rune in input.runes) {
    final String character = String.fromCharCode(rune);
    final int arabic = _arabicIndicDigits.indexOf(character);
    if (arabic >= 0) {
      buffer.write(arabic);
      continue;
    }
    final int extended = _extendedArabicDigits.indexOf(character);
    if (extended >= 0) {
      buffer.write(extended);
      continue;
    }
    buffer.write(character);
  }
  return buffer.toString();
}

/// Rewrites a comma that can only be a decimal point as one.
///
/// Much of the world, Algeria, Morocco, Tunisia and Libya included, writes
/// twelve and a half as `12,5`. Taken for a thousands mark it was stored as
/// 125 with nothing said. A comma groups only when three digits follow it, so
/// one with one or two digits after it, or after a lone zero, is the point, and
/// so is one that closes a figure grouped with points (`1.234,56`). `1,500`
/// stays fifteen hundred here; where the keyboard settles it, see
/// [DecimalCommaFormatter].
String _pointForComma(String normalised) {
  if (_onlyCommaIsPoint.hasMatch(normalised)) {
    return normalised.replaceFirst(',', '.');
  }
  if (_groupedByPoints.hasMatch(normalised)) {
    return normalised.replaceAll('.', '').replaceFirst(',', '.');
  }
  return normalised;
}

final RegExp _onlyCommaIsPoint =
    RegExp(r'^(?:[0-9٬\s]*,[0-9]{1,2}|0*,[0-9]+)$');
final RegExp _groupedByPoints = RegExp(r'^[0-9]{1,3}(?:\.[0-9]{3})+,[0-9]+$');

/// Whether the decimal point is written `,` where the phone is.
bool writesDecimalComma(String language, String? country) {
  if (_commaCountries.contains(country)) return true;
  final String? known = Intl.verifiedLocale(
    country == null ? language : '${language}_$country',
    NumberFormat.localeExists,
    onFailure: (_) => null,
  );
  return known != null &&
      NumberFormat.decimalPattern(known).symbols.DECIMAL_SEP == ',';
}

/// Arab countries that write it so whatever the phone's language; `intl` only
/// knows Algeria's.
const Set<String> _commaCountries = <String>{'DZ', 'MA', 'TN', 'LY'};

/// Turns a comma typed on a keyboard whose comma is the decimal point into `.`,
/// so what is on screen reads one way only: one and a half dinars, typed
/// `1,500`, would otherwise be stored as fifteen hundred.
///
/// Only a comma typed by itself, and only the first separator: pasted text
/// keeps its own marks for [parseAmountToMinor] to read.
class DecimalCommaFormatter extends TextInputFormatter {
  const DecimalCommaFormatter();

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final int at = newValue.selection.baseOffset - 1;
    if (newValue.text.length != oldValue.text.length + 1 ||
        !newValue.selection.isCollapsed ||
        at < 0 ||
        newValue.text[at] != ',' ||
        oldValue.text.contains(RegExp('[,$_decimalCharacters]'))) {
      return newValue;
    }
    return newValue.copyWith(text: newValue.text.replaceRange(at, at + 1, '.'));
  }
}

/// How a string's separators should be read.
enum _SeparatorRole {
  /// No separator at all.
  absent,

  /// Exactly one: it marks the fraction.
  decimal,

  /// More than one: they can only be grouping marks.
  grouping,
}

/// Parses typed text into minor units, or null when it is not a usable amount.
///
/// Returns null rather than zero for empty or malformed input, so a form can tell
/// "nothing typed yet" apart from "the user typed zero".
///
/// The separator rule is the load-bearing part. `1.234.567` can only be a grouped
/// integer — reading the first dot as a decimal point would turn a million into
/// one and twenty-three. That kind of silent misreading is exactly what makes a
/// user stop trusting a ledger, so the reading is decided up front from the whole
/// string rather than from whichever character arrived first.
///
/// A currency without decimals has no fraction to drop: `1.500` typed for one is
/// far more likely to be fifteen hundred than one and a half, so it is refused
/// rather than read as 1.
int? parseAmountToMinor(String input, AppCurrency currency) {
  final String normalised = _pointForComma(normaliseDigits(input).trim());
  if (normalised.isEmpty) return null;

  int decimalMarkers = 0;
  for (final int rune in normalised.runes) {
    if (_decimalCharacters.contains(String.fromCharCode(rune))) {
      decimalMarkers++;
    }
  }
  final _SeparatorRole role = switch (decimalMarkers) {
    0 => _SeparatorRole.absent,
    1 => _SeparatorRole.decimal,
    _ => _SeparatorRole.grouping,
  };

  final StringBuffer digits = StringBuffer();
  bool seenDecimal = false;
  int decimalsSeen = 0;

  for (final int rune in normalised.runes) {
    final String character = String.fromCharCode(rune);
    if (character == '-') return null; // Amounts are always positive.
    if (RegExp(r'[0-9]').hasMatch(character)) {
      if (seenDecimal) {
        // Extra precision is dropped rather than rounded: the user is still
        // typing, and rounding mid-keystroke invents digits they did not enter.
        if (decimalsSeen >= currency.decimals) continue;
        decimalsSeen++;
      }
      digits.write(character);
      continue;
    }
    if (_groupingCharacters.contains(character)) continue;
    if (_decimalCharacters.contains(character)) {
      if (role == _SeparatorRole.decimal && !seenDecimal) {
        seenDecimal = true;
        digits.write('.');
      }
      continue;
    }
    return null;
  }

  final String cleaned = digits.toString();
  if (cleaned.isEmpty || cleaned == '.') return null;

  final List<String> parts = cleaned.split('.');
  final String whole = parts.first.isEmpty ? '0' : parts.first;
  final String fraction = parts.length > 1 ? parts[1] : '';

  final int? wholeValue = int.tryParse(whole);
  if (wholeValue == null) return null;
  // Checked before scaling: 64-bit arithmetic wraps round, so a large enough
  // whole part times the minor factor came back as a small, valid-looking
  // amount — 184467440737095517 read as 0.84.
  if (wholeValue > currency.maxMajor) return null;

  final int fractionValue;
  if (currency.decimals == 0) {
    if (fractionDigitsIn(normalised) > 0) return null;
    fractionValue = 0;
  } else {
    final String padded = fraction
        .padRight(currency.decimals, '0')
        .substring(0, currency.decimals);
    fractionValue = int.tryParse(padded.isEmpty ? '0' : padded) ?? 0;
  }

  final int minor = wholeValue * currency.minorFactor + fractionValue;
  if (minor < 0 || minor > AmountRules.maxMinorFor(currency)) return null;
  return minor;
}

/// How many digits follow the decimal point in [input], read by the same rule
/// as [parseAmountToMinor]: more than one point means they are grouping marks,
/// and there is no fraction.
int fractionDigitsIn(String input) {
  final String normalised = _pointForComma(normaliseDigits(input).trim());
  final List<String> parts = normalised.split(RegExp('[$_decimalCharacters]'));
  if (parts.length != 2) return 0;
  return RegExp('[0-9]').allMatches(parts[1]).length;
}

/// What the text in an amount field becomes when its currency is changed.
///
/// The figure on screen stays the figure: `10.5` in dollars is `10.5` in
/// dinars. Only text with more decimals than [to] keeps is rewritten, and only
/// when nothing is lost — `10.000` becomes `10.00`, which would otherwise read
/// as ten thousand. Null when the figure has a fraction [to] cannot hold.
String? amountTextForCurrency(
  String input, {
  required AppCurrency from,
  required AppCurrency to,
}) {
  if (fractionDigitsIn(input) <= to.decimals) return input;
  final int? minor = parseAmountToMinor(input, from);
  if (minor == null) return input;
  final int? rescaled = rescaleMinor(
    minor,
    fromDecimals: from.decimals,
    toDecimals: to.decimals,
  );
  return rescaled == null ? null : formatMinorForInput(rescaled, to);
}

/// Renders minor units as an editable string, without a currency symbol.
///
/// Integer arithmetic only, so it is exact at any size. The CSV export uses it
/// for the same reason.
String formatMinorForInput(int minorUnits, AppCurrency currency) {
  final int whole = minorUnits ~/ currency.minorFactor;
  final int fraction = minorUnits % currency.minorFactor;
  if (currency.decimals == 0) return whole.toString();
  final String fractionText = fraction.toString().padLeft(currency.decimals, '0');
  return '$whole.$fractionText';
}

/// Whether an amount is usable as a record's value.
///
/// The rule itself lives in the domain ([AmountRules]) so the service can enforce
/// the same one; this alias exists because the input helpers read better with it.
bool isAmountWithinRange(int minorUnits, AppCurrency currency) =>
    AmountRules.isValid(minorUnits, currency);
