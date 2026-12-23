import '../utils/search_text.dart';
import 'currency.dart';

/// Finding a currency by whatever a person calls it: its name, its country, its
/// code, its symbol, or a word people use for it.

/// The currencies of the Arab world, in the order a picker lists them.
///
/// The shekel is here because it is what is paid with in Palestine.
const List<AppCurrency> arabCurrencies = <AppCurrency>[
  AppCurrency.sar,
  AppCurrency.yer,
  AppCurrency.aed,
  AppCurrency.kwd,
  AppCurrency.qar,
  AppCurrency.bhd,
  AppCurrency.omr,
  AppCurrency.iqd,
  AppCurrency.jod,
  AppCurrency.syp,
  AppCurrency.lbp,
  AppCurrency.ils,
  AppCurrency.egp,
  AppCurrency.sdg,
  AppCurrency.lyd,
  AppCurrency.tnd,
  AppCurrency.dzd,
  AppCurrency.mad,
  AppCurrency.mru,
  AppCurrency.sos,
  AppCurrency.djf,
  AppCurrency.kmf,
];

/// Everything a currency is searched by besides its code, symbol and name.
///
/// Search data rather than interface text, so it lives here and not in the ARB
/// files: it is never shown, and both languages are searched at once whichever
/// one the app is in.
class _Words {
  const _Words(this.countries, [this.others = const <String>[]]);

  final List<String> countries;
  final List<String> others;
}

const Map<AppCurrency, _Words> _words = <AppCurrency, _Words>{
  AppCurrency.inr: _Words(<String>['الهند', 'India'], <String>['روبيه', 'rupees']),
  AppCurrency.usd: _Words(
    <String>[
      'أمريكا', 'الولايات المتحدة', 'America', 'United States', 'USA',
      'فلسطين', 'Palestine', 'الإكوادور', 'Ecuador', 'بنما', 'Panama', //
    ],
    <String>['دولارات', 'dollars', 'bucks'],
  ),
  AppCurrency.sar: _Words(
    <String>['السعودية', 'المملكة العربية السعودية', 'Saudi Arabia', 'KSA'],
    <String>['ريالات', 'riyals', 'rial'],
  ),
  AppCurrency.aed: _Words(
    <String>[
      'الإمارات', 'دبي', 'أبوظبي', 'الشارقة', 'United Arab Emirates', 'UAE',
      'Emirates', 'Dubai', 'Abu Dhabi', //
    ],
    <String>['دراهم', 'dirhams'],
  ),
  AppCurrency.yer: _Words(
    <String>['اليمن', 'صنعاء', 'عدن', 'Yemen'],
    <String>['ريالات', 'riyal'],
  ),
  AppCurrency.eur: _Words(
    <String>[
      'أوروبا', 'الاتحاد الأوروبي', 'ألمانيا', 'فرنسا', 'إيطاليا', 'إسبانيا',
      'هولندا', 'بلجيكا', 'النمسا', 'اليونان', 'البرتغال', 'إيرلندا', 'فنلندا',
      'قبرص', 'مالطا', 'كرواتيا', 'بلغاريا', 'سلوفاكيا', 'سلوفينيا',
      'لوكسمبورغ', 'إستونيا', 'لاتفيا', 'ليتوانيا', 'Europe', 'Germany',
      'France', 'Italy', 'Spain', 'Netherlands', 'Belgium', 'Austria', 'Greece',
      'Portugal', 'Ireland', 'Finland', 'Cyprus', 'Malta', 'Croatia',
      'Bulgaria', 'Slovakia', 'Slovenia', 'Luxembourg', 'Estonia', 'Latvia',
      'Lithuania', //
    ],
    <String>['يوروهات', 'أورو', 'euros'],
  ),
  AppCurrency.gbp: _Words(
    <String>[
      'بريطانيا', 'المملكة المتحدة', 'إنجلترا', 'إنكلترا', 'United Kingdom',
      'Britain', 'England', 'UK', //
    ],
    <String>['باوند', 'استرليني', 'sterling', 'quid'],
  ),
  AppCurrency.kwd: _Words(<String>['الكويت', 'Kuwait'], <String>['دنانير']),
  AppCurrency.qar: _Words(
    <String>['قطر', 'الدوحة', 'Qatar'],
    <String>['ريالات', 'rial'],
  ),
  AppCurrency.bhd: _Words(<String>['البحرين', 'Bahrain'], <String>['دنانير']),
  AppCurrency.omr: _Words(
    <String>['عمان', 'سلطنة عمان', 'مسقط', 'Oman'],
    <String>['ريالات', 'riyal'],
  ),
  AppCurrency.jod: _Words(
    <String>['الأردن', 'فلسطين', 'Jordan', 'Palestine'],
    <String>['دنانير'],
  ),
  AppCurrency.iqd: _Words(
    <String>['العراق', 'بغداد', 'كردستان', 'Iraq', 'Kurdistan'],
    <String>['دنانير'],
  ),
  AppCurrency.syp: _Words(
    <String>['سوريا', 'سورية', 'دمشق', 'Syria'],
    <String>['ليرات', 'lira', 'syrian'],
  ),
  AppCurrency.lbp: _Words(
    <String>['لبنان', 'بيروت', 'Lebanon'],
    <String>['ليرات', 'lira'],
  ),
  AppCurrency.ils: _Words(
    <String>['فلسطين', 'غزة', 'الضفة', 'القدس', 'Palestine', 'Gaza', 'West Bank'],
    <String>['شيقل', 'شواقل', 'شواكل', 'sheqel', 'NIS'],
  ),
  AppCurrency.egp: _Words(
    <String>['مصر', 'القاهرة', 'Egypt'],
    <String>['جنيهات', 'جنية'],
  ),
  AppCurrency.sdg: _Words(
    <String>['السودان', 'الخرطوم', 'Sudan'],
    <String>['جنيهات', 'جنية'],
  ),
  AppCurrency.lyd: _Words(
    <String>['ليبيا', 'طرابلس', 'Libya'],
    <String>['دنانير'],
  ),
  AppCurrency.tnd: _Words(<String>['تونس', 'Tunisia'], <String>['دنانير']),
  AppCurrency.dzd: _Words(
    <String>['الجزائر', 'الجزاير', 'Algeria'],
    <String>['دنانير'],
  ),
  AppCurrency.mad: _Words(
    <String>['المغرب', 'Morocco'],
    <String>['دراهم', 'dirhams'],
  ),
  AppCurrency.mru: _Words(
    <String>['موريتانيا', 'نواكشوط', 'Mauritania'],
    <String>['أوقيه'],
  ),
  AppCurrency.sos: _Words(
    <String>['الصومال', 'مقديشو', 'Somalia'],
    <String>['شلنات', 'shillings'],
  ),
  AppCurrency.djf: _Words(<String>['جيبوتي', 'Djibouti'], <String>['فرنكات']),
  AppCurrency.kmf: _Words(
    <String>['جزر القمر', 'القمر', 'Comoros'],
    <String>['فرنكات'],
  ),
  AppCurrency.tryLira: _Words(
    <String>['تركيا', 'إسطنبول', 'Turkey', 'Türkiye', 'Turkiye'],
    <String>['ليرات', 'TL'],
  ),
  AppCurrency.pkr: _Words(
    <String>['باكستان', 'Pakistan'],
    <String>['روبيه', 'rupees'],
  ),
  AppCurrency.cad: _Words(<String>['كندا', 'Canada'], <String>['dollars']),
  AppCurrency.aud: _Words(
    <String>['أستراليا', 'Australia'],
    <String>['dollars'],
  ),
  AppCurrency.chf: _Words(
    <String>['سويسرا', 'Switzerland', 'Liechtenstein'],
    <String>['فرنكات', 'francs'],
  ),
  AppCurrency.cny: _Words(
    <String>['الصين', 'China'],
    <String>['RMB', 'renminbi', 'ين صيني'],
  ),
  AppCurrency.myr: _Words(
    <String>['ماليزيا', 'Malaysia'],
    <String>['رنجت', 'رينجت', 'رنغت'],
  ),
  AppCurrency.jpy: _Words(<String>['اليابان', 'Japan'], <String>['yens']),
};

/// The currencies [query] finds, best match first.
///
/// [namesOf] gives a currency's names, in every language they should be found
/// in. [among] is the order kept between equally good matches. A blank query
/// finds everything.
List<AppCurrency> searchCurrencies(
  String query, {
  required List<String> Function(AppCurrency currency) namesOf,
  List<AppCurrency> among = AppCurrency.values,
}) {
  final String needle = _fold(query);
  if (needle.isEmpty) return among;

  final List<List<AppCurrency>> byRank =
      List<List<AppCurrency>>.generate(_noMatch, (_) => <AppCurrency>[]);
  for (final AppCurrency currency in among) {
    final int rank = _rank(currency, needle, namesOf(currency));
    if (rank < _noMatch) byRank[rank].add(currency);
  }
  return <AppCurrency>[for (final List<AppCurrency> rank in byRank) ...rank];
}

const int _noMatch = 6;

int _rank(AppCurrency currency, String needle, List<String> names) {
  final String code = _fold(currency.code);
  if (code == needle || _fold(currency.symbol) == needle) return 0;

  final _Words? words = _words[currency];
  final List<String> foldedNames = names.map(_fold).toList();
  final List<String> countries =
      (words?.countries ?? const <String>[]).map(_fold).toList();
  bool begins(String text) => text.startsWith(needle);
  if (foldedNames.any(begins)) return 1;
  if (countries.any(begins)) return 2;

  // Every word typed has to begin a word of this currency's, so «دينار الكويت»
  // finds the Kuwaiti dinar and not every dinar.
  final Set<String> all = <String>{
    code,
    for (final String text in <String>[
      ...foldedNames,
      ...countries,
      ...(words?.others ?? const <String>[]).map(_fold),
    ])
      ...text.split(' '),
  };
  final List<String> typed = needle.split(' ');
  if (typed.every((String t) => all.any((String w) => w.startsWith(t)))) {
    return foldedNames.any((String n) => n.split(' ').any(begins)) ? 3 : 4;
  }
  // The middle of a word, for longer fragments only: two letters are inside
  // half the list.
  if (needle.length >= 3 && all.any((String w) => w.contains(needle))) return 5;
  return _noMatch;
}

/// Folded as every search in the app folds text, with the article dropped from
/// each word: «الكويت» and «كويت» are one country.
String _fold(String text) => foldForSearch(text.trim())
    .split(RegExp(r'\s+'))
    .map((String word) => word.startsWith('ال') ? word.substring(2) : word)
    .where((String word) => word.isNotEmpty)
    .join(' ');
