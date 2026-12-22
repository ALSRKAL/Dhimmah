/// The currencies Dhimmah can record.
///
/// A record always carries its own currency and Dhimmah never silently adds two
/// currencies together. Balances are reported per currency until a real
/// conversion layer exists.
enum AppCurrency {
  inr(code: 'INR', symbol: '₹', decimals: 2),
  usd(code: 'USD', symbol: r'$', decimals: 2),
  sar(code: 'SAR', symbol: '﷼', decimals: 2),
  aed(code: 'AED', symbol: 'د.إ', decimals: 2),
  yer(code: 'YER', symbol: '﷼', decimals: 2),
  eur(code: 'EUR', symbol: '€', decimals: 2),
  gbp(code: 'GBP', symbol: '£', decimals: 2);

  const AppCurrency({
    required this.code,
    required this.symbol,
    required this.decimals,
  });

  /// The ceiling every currency has unless it says otherwise: one billion
  /// major units. It is the ceiling every currency shipped up to 1.4.0 had.
  static const int defaultMaxMajor = 1000000000;

  /// ISO 4217 alphabetic code.
  final String code;

  /// The glyph shown next to an amount.
  final String symbol;

  /// ISO 4217 exponent: fractional digits in the minor unit.
  ///
  /// **Never change this for a currency that has shipped.** Every amount is
  /// stored as an integer count of minor units, so moving a currency from two
  /// decimals to three would make every stored amount in it worth a tenth of
  /// what the user typed. `currency_catalog_test.dart` pins the shipped values.
  final int decimals;

  /// The largest single amount, in major units, before the minor factor.
  ///
  /// Currencies with very large everyday figures may carry a higher ceiling so
  /// an ordinary amount is not refused. Raising it never touches stored data;
  /// lowering it would make existing records fail validation, so it only goes
  /// up.
  int get maxMajor => defaultMaxMajor;

  /// The multiplier between a major unit and its stored minor unit:
  /// 10^[decimals].
  int get minorFactor => minorFactorFor(decimals);

  /// 10^[decimals], computed with integers.
  static int minorFactorFor(int decimals) {
    int factor = 1;
    for (int i = 0; i < decimals; i++) {
      factor *= 10;
    }
    return factor;
  }

  static AppCurrency? tryParse(String? code) {
    if (code == null) return null;
    final String needle = code.trim().toUpperCase();
    for (final AppCurrency currency in AppCurrency.values) {
      if (currency.code == needle) return currency;
    }
    return null;
  }

  /// Parses a code, falling back to [fallback] when it is unknown.
  static AppCurrency parse(String? code, {AppCurrency fallback = AppCurrency.inr}) {
    return tryParse(code) ?? fallback;
  }

  /// Currencies whose symbol is shared with another currency. The UI shows the
  /// ISO code for these so an amount is never ambiguous.
  ///
  /// Computed from the catalogue rather than listed by hand, so a currency added
  /// later with a symbol already in use is caught without anyone remembering.
  bool get hasAmbiguousSymbol => _ambiguousSymbols.contains(symbol);

  static final Set<String> _ambiguousSymbols = () {
    final Set<String> seen = <String>{};
    final Set<String> shared = <String>{};
    for (final AppCurrency currency in AppCurrency.values) {
      if (!seen.add(currency.symbol)) shared.add(currency.symbol);
    }
    return shared;
  }();

  /// The code and the symbol together — `INR · ₹` — as the currency settings
  /// state it. One place, so the settings row and its picker cannot disagree.
  String get codeAndSymbol => '$code · $symbol';

  /// The symbol to print when [displayCurrency] is the user's default; a shared
  /// symbol keeps its ISO code so ﷼ never means two different things.
  String symbolFor({required bool isDefaultCurrency}) {
    if (hasAmbiguousSymbol && !isDefaultCurrency) return code;
    return symbol;
  }
}
