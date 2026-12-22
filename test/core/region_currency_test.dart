import 'dart:ui' show Locale;

import 'package:dhimmah/core/money/currency.dart';
import 'package:dhimmah/core/money/region_currency.dart';
import 'package:flutter_test/flutter_test.dart';

/// Which currency the place a phone is in uses — from its time zone and its
/// languages, never its location.
void main() {
  group('the time zone names the place', () {
    test('every currency has a place a phone can be in', () {
      // One zone per currency. A currency added without a place here fails,
      // which is the point: it would never be suggested.
      const Map<AppCurrency, String> zones = <AppCurrency, String>{
        AppCurrency.inr: 'Asia/Kolkata',
        AppCurrency.usd: 'America/New_York',
        AppCurrency.sar: 'Asia/Riyadh',
        AppCurrency.aed: 'Asia/Dubai',
        AppCurrency.yer: 'Asia/Aden',
        AppCurrency.eur: 'Europe/Berlin',
        AppCurrency.gbp: 'Europe/London',
        AppCurrency.kwd: 'Asia/Kuwait',
        AppCurrency.qar: 'Asia/Qatar',
        AppCurrency.bhd: 'Asia/Bahrain',
        AppCurrency.omr: 'Asia/Muscat',
        AppCurrency.jod: 'Asia/Amman',
        AppCurrency.iqd: 'Asia/Baghdad',
        AppCurrency.syp: 'Asia/Damascus',
        AppCurrency.lbp: 'Asia/Beirut',
        AppCurrency.ils: 'Asia/Jerusalem',
        AppCurrency.egp: 'Africa/Cairo',
        AppCurrency.sdg: 'Africa/Khartoum',
        AppCurrency.lyd: 'Africa/Tripoli',
        AppCurrency.tnd: 'Africa/Tunis',
        AppCurrency.dzd: 'Africa/Algiers',
        AppCurrency.mad: 'Africa/Casablanca',
        AppCurrency.mru: 'Africa/Nouakchott',
        AppCurrency.sos: 'Africa/Mogadishu',
        AppCurrency.djf: 'Africa/Djibouti',
        AppCurrency.kmf: 'Indian/Comoro',
        AppCurrency.tryLira: 'Europe/Istanbul',
        AppCurrency.pkr: 'Asia/Karachi',
        AppCurrency.cad: 'America/Toronto',
        AppCurrency.aud: 'Australia/Sydney',
        AppCurrency.chf: 'Europe/Zurich',
        AppCurrency.cny: 'Asia/Shanghai',
        AppCurrency.myr: 'Asia/Kuala_Lumpur',
        AppCurrency.jpy: 'Asia/Tokyo',
      };
      for (final AppCurrency currency in AppCurrency.values) {
        expect(zones, contains(currency), reason: currency.code);
        expect(regionCurrency(timeZone: zones[currency]), currency);
      }
    });

    test('old names and far-off parts count too', () {
      expect(regionCurrency(timeZone: 'Asia/Calcutta'), AppCurrency.inr);
      expect(regionCurrency(timeZone: 'Pacific/Honolulu'), AppCurrency.usd);
      expect(regionCurrency(timeZone: 'America/Puerto_Rico'), AppCurrency.usd);
      expect(regionCurrency(timeZone: 'Atlantic/Canary'), AppCurrency.eur);
      expect(regionCurrency(timeZone: ' Asia/Aden '), AppCurrency.yer);
      expect(
        regionCurrency(timeZone: 'Europe/Sofia'),
        AppCurrency.eur,
        reason: 'Bulgaria has used the euro since 1 January 2026',
      );
    });

    test('it decides over the region the phone is set up for', () {
      // An Indian phone left in American English.
      expect(
        regionCurrency(
          timeZone: 'Asia/Kolkata',
          locales: const <Locale>[Locale('en', 'US')],
        ),
        AppCurrency.inr,
      );
      // A Yemeni phone with its Arabic set to Saudi Arabia.
      expect(
        regionCurrency(
          timeZone: 'Asia/Aden',
          locales: const <Locale>[Locale('ar', 'SA')],
        ),
        AppCurrency.yer,
      );
    });

    test('a place with another currency gets no suggestion, not a guess', () {
      // Tehran is a place, and its rial is not one Dhimmah records in. The
      // phone being in English does not make it American.
      expect(
        regionCurrency(
          timeZone: 'Asia/Tehran',
          locales: const <Locale>[Locale('en', 'US')],
        ),
        isNull,
      );
    });

    test('Palestine gets no suggestion: three currencies are in use', () {
      for (final String zone in <String>['Asia/Gaza', 'Asia/Hebron']) {
        expect(
          regionCurrency(
            timeZone: zone,
            locales: const <Locale>[Locale('ar', 'JO')],
          ),
          isNull,
          reason: zone,
        );
      }
      expect(
        regionCurrency(locales: const <Locale>[Locale('ar', 'PS')]),
        isNull,
      );
    });

    test('a neighbour on the same clock keeps its own currency', () {
      expect(regionCurrency(timeZone: 'Asia/Muscat'), AppCurrency.omr);
      expect(regionCurrency(timeZone: 'Asia/Dubai'), AppCurrency.aed);
    });
  });

  group('without a zone, the phone’s languages', () {
    test('the first one that names a country decides', () {
      expect(
        regionCurrency(locales: const <Locale>[Locale('ar', 'YE')]),
        AppCurrency.yer,
      );
      expect(
        regionCurrency(locales: const <Locale>[Locale('ar', 'KW')]),
        AppCurrency.kwd,
      );
      expect(
        regionCurrency(
          locales: const <Locale>[Locale('ar'), Locale('en', 'GB')],
        ),
        AppCurrency.gbp,
      );
      expect(
        regionCurrency(
          locales: const <Locale>[Locale('fr', 'FR'), Locale('ar', 'SA')],
        ),
        AppCurrency.eur,
      );
      expect(
        regionCurrency(
          locales: const <Locale>[Locale('fa', 'IR'), Locale('en', 'US')],
        ),
        isNull,
        reason: 'the first country named decides, even with no currency here',
      );
    });

    test('a zone that is no place is no zone', () {
      for (final String zone in <String>['UTC', 'Etc/GMT-3', 'GMT', '']) {
        expect(
          regionCurrency(
            timeZone: zone,
            locales: const <Locale>[Locale('ar', 'AE')],
          ),
          AppCurrency.aed,
          reason: zone,
        );
      }
    });

    test('a region that is not a country is passed over', () {
      expect(
        regionCurrency(
          locales: const <Locale>[Locale('es', '419'), Locale('en', 'US')],
        ),
        AppCurrency.usd,
      );
    });

    test('nothing to go on is no suggestion', () {
      expect(regionCurrency(), isNull);
      expect(
        regionCurrency(locales: const <Locale>[Locale('ar'), Locale('en')]),
        isNull,
      );
    });
  });
}
