import 'package:dhimmah/core/money/currency.dart';
import 'package:dhimmah/core/money/currency_search.dart';
import 'package:dhimmah/l10n/enum_labels.dart';
import 'package:dhimmah/l10n/generated/app_localizations.dart';
import 'package:flutter/widgets.dart' show Locale;
import 'package:flutter_test/flutter_test.dart';

/// Finding a currency by what people type, in either language.
void main() {
  final List<AppLocalizations> languages = <AppLocalizations>[
    lookupAppLocalizations(const Locale('ar')),
    lookupAppLocalizations(const Locale('en')),
  ];
  List<String> namesOf(AppCurrency c) =>
      <String>[for (final AppLocalizations l in languages) c.label(l)];
  List<AppCurrency> search(String query) =>
      searchCurrencies(query, namesOf: namesOf);

  /// What is typed, and everything it finds — no more and no less.
  const Map<String, Set<AppCurrency>> exact = <String, Set<AppCurrency>>{
    'دينار': <AppCurrency>{
      AppCurrency.kwd, AppCurrency.bhd, AppCurrency.jod, AppCurrency.iqd,
      AppCurrency.lyd, AppCurrency.tnd, AppCurrency.dzd, //
    },
    'ريال': <AppCurrency>{
      AppCurrency.sar, AppCurrency.yer, AppCurrency.qar, AppCurrency.omr, //
    },
    'جنيه': <AppCurrency>{AppCurrency.gbp, AppCurrency.egp, AppCurrency.sdg},
    'ليرة': <AppCurrency>{
      AppCurrency.syp, AppCurrency.lbp, AppCurrency.tryLira, //
    },
    'فلسطين': <AppCurrency>{AppCurrency.ils, AppCurrency.jod, AppCurrency.usd},
    'مصر': <AppCurrency>{AppCurrency.egp},
    'egypt': <AppCurrency>{AppCurrency.egp},
    'الاردن': <AppCurrency>{AppCurrency.jod},
    'اردن': <AppCurrency>{AppCurrency.jod},
    'دينار الكويت': <AppCurrency>{AppCurrency.kwd},
    'دينار كويتي': <AppCurrency>{AppCurrency.kwd},
    'saudi riyal': <AppCurrency>{AppCurrency.sar},
    'شيقل': <AppCurrency>{AppCurrency.ils},
    'الجزاير': <AppCurrency>{AppCurrency.dzd},
  };

  /// What is typed, and what has to come first.
  const Map<String, AppCurrency> first = <String, AppCurrency>{
    'الكويت': AppCurrency.kwd,
    'كويت': AppCurrency.kwd,
    'kuwait': AppCurrency.kwd,
    'kwd': AppCurrency.kwd,
    'KWD': AppCurrency.kwd,
    ' د.ك ': AppCurrency.kwd,
    r'$': AppCurrency.usd,
    'دولار': AppCurrency.usd,
    'dollar': AppCurrency.usd,
    'عمان': AppCurrency.omr,
    'عُمان': AppCurrency.omr,
    'سوريا': AppCurrency.syp,
    'سورية': AppCurrency.syp,
    'ين': AppCurrency.jpy,
    'يورو': AppCurrency.eur,
    'ألمانيا': AppCurrency.eur,
    'uk': AppCurrency.gbp,
    'اليمن': AppCurrency.yer,
    'turk': AppCurrency.tryLira,
    '₺': AppCurrency.tryLira,
  };

  exact.forEach((String typed, Set<AppCurrency> wanted) {
    test('"$typed" finds exactly its currencies', () {
      expect(search(typed).toSet(), wanted);
    });
  });

  first.forEach((String typed, AppCurrency wanted) {
    test('"$typed" puts ${wanted.code} first', () {
      expect(search(typed), isNotEmpty);
      expect(search(typed).first, wanted);
    });
  });

  test('every currency is found by its code, symbol and both names', () {
    for (final AppCurrency currency in AppCurrency.values) {
      expect(search(currency.code).first, currency);
      expect(search(currency.symbol), contains(currency));
      for (final String name in namesOf(currency)) {
        expect(search(name).first, currency, reason: name);
      }
    }
  });

  test('nothing typed is everything, and nonsense is nothing', () {
    expect(search(''), AppCurrency.values);
    expect(search('   '), AppCurrency.values);
    expect(search('ال'), AppCurrency.values);
    expect(search('زززز'), isEmpty);
    expect(search('qqqq'), isEmpty);
  });

  test('the Arab list is the Arab world, each once', () {
    expect(arabCurrencies, hasLength(22));
    expect(arabCurrencies.toSet(), hasLength(22));
  });
}
