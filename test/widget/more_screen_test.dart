import 'dart:io';

import 'package:dhimmah/app/providers.dart';
import 'package:dhimmah/app/router.dart';
import 'package:dhimmah/core/formatting/app_formatting.dart';
import 'package:dhimmah/core/links.dart';
import 'package:dhimmah/core/money/currency.dart';
import 'package:dhimmah/core/money/money.dart';
import 'package:dhimmah/core/utils/dates.dart';
import 'package:dhimmah/core/widgets/settings_tile.dart';
import 'package:dhimmah/data/database/app_database.dart';
import 'package:dhimmah/domain/entities/monthly_report.dart';
import 'package:dhimmah/domain/enums/preference_enums.dart';
import 'package:dhimmah/features/reminders/reminders_screen.dart';
import 'package:dhimmah/features/reports/reports_screen.dart';
import 'package:dhimmah/features/settings/backup_screen.dart';
import 'package:dhimmah/features/settings/settings_screen.dart';
import 'package:dhimmah/l10n/generated/app_localizations.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../support/app_harness.dart';
import '../support/fake_backup_location.dart';
import '../support/fake_file_gateway.dart';

/// The More tab opens with the month's movement and three working rows.
///
/// The card reads the same report the Reports screen reads — not a second sum
/// computed here — and it is the only way into Reports on this screen. Each row
/// still opens the screen it names.
void main() {
  late AppDatabase db;
  late Directory backups;

  setUp(() async {
    db = AppDatabase.memory();
    backups = await Directory.systemTemp.createTemp('dhimmah-more-screen');
  });
  tearDown(() async {
    await db.close();
    if (await backups.exists()) await backups.delete(recursive: true);
  });

  Future<void> settle(WidgetTester tester) async {
    for (int i = 0; i < 4; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 40)),
      );
      await tester.pump(const Duration(milliseconds: 250));
    }
  }

  Future<ProviderContainer> openMore(
    WidgetTester tester, {
    Future<bool> Function(Uri)? urlOpener,
  }) async {
    await seedLedger(db);
    final ProviderContainer container = await pumpDhimmah(
      tester,
      db: db,
      fileGateway: FakeFileGateway(),
      backupDirectory: backups,
      backupFolders: FakeBackupLocationRepository(),
      urlOpener: urlOpener,
    );
    await settle(tester);
    await tester.tap(find.text('المزيد').last);
    await settle(tester);
    return container;
  }

  testWidgets('the card shows the month figures from the report provider', (
    WidgetTester tester,
  ) async {
    final ProviderContainer container = await openMore(tester);

    final DateTime today = dateOnly(DateTime.now());
    final AppCurrency currency = container.read(currenciesInUseProvider).first;
    final MonthlyReport report = await container.read(
      monthlyReportProvider(
        (year: today.year, month: today.month, currency: currency),
      ).future,
    );
    final AppLocalizations l10n = lookupAppLocalizations(const Locale('ar'));
    final AppFormatting formatting = AppFormatting(
      language: AppLanguage.arabic,
      numerals: NumeralsStyle.latin,
      defaultCurrency: currency,
      localizations: l10n,
    );

    expect(find.text(l10n.reportDebtMovement), findsOneWidget);
    expect(
      find.text(formatting.amount(Money(report.receivedMinor, currency))),
      findsOneWidget,
    );
    expect(
      find.text(formatting.amount(Money(report.paidOutMinor, currency))),
      findsOneWidget,
    );
  });

  testWidgets('the month card opens the reports screen it names', (
    WidgetTester tester,
  ) async {
    await openMore(tester);

    await tester.tap(find.text('حركة ديون الشهر'));
    await settle(tester);

    expect(find.byType(ReportsScreen), findsOneWidget);
    final BuildContext inside = tester.element(find.byType(ReportsScreen));
    expect(GoRouterState.of(inside).uri.path, AppRoutes.reports);
  });

  testWidgets('there is no separate reports row', (
    WidgetTester tester,
  ) async {
    await openMore(tester);

    expect(find.text('التقارير'), findsNothing);
    expect(
      find.widgetWithText(SettingsTile, 'التقارير'),
      findsNothing,
      reason: 'the month card is the way into Reports on this screen',
    );
  });

  testWidgets('each row opens the screen it names', (
    WidgetTester tester,
  ) async {
    await openMore(tester);

    final List<(String, Type, String)> rows = <(String, Type, String)>[
      ('التذكيرات', RemindersScreen, AppRoutes.reminders),
      ('الإعدادات', SettingsScreen, AppRoutes.settings),
      (
        'النسخ الاحتياطي والاستعادة',
        BackupScreen,
        AppRoutes.backup,
      ),
    ];
    for (final (String title, Type screen, String path) in rows) {
      await tester.tap(find.text(title).last);
      await settle(tester);
      expect(find.byType(screen), findsOneWidget, reason: title);
      final BuildContext inside = tester.element(find.byType(screen));
      expect(GoRouterState.of(inside).uri.path, path, reason: title);
      GoRouter.of(inside).pop();
      await settle(tester);
    }
  });

  Future<void> tapRow(WidgetTester tester, String title) async {
    final Finder row = find.widgetWithText(SettingsTile, title);
    await tester.ensureVisible(row);
    await settle(tester);
    await tester.tap(row);
    await settle(tester);
  }

  testWidgets('rating opens the Play listing', (WidgetTester tester) async {
    final List<Uri> opened = <Uri>[];
    await openMore(
      tester,
      urlOpener: (Uri url) async {
        opened.add(url);
        return true;
      },
    );
    await tapRow(tester, 'قيّم التطبيق');

    expect(opened, <Uri>[AppLinks.playListing]);
    expect(
      opened.single.toString(),
      'https://play.google.com/store/apps/details?id=com.dhimmah.dhimmah',
    );
  });

  testWidgets('when nothing can open the listing, the screen says so', (
    WidgetTester tester,
  ) async {
    await openMore(tester, urlOpener: (Uri url) async => false);
    await tapRow(tester, 'قيّم التطبيق');

    expect(
      find.text('تعذّر فتح الرابط. تأكد من وجود متصفح على الجهاز.'),
      findsOneWidget,
    );
  });

  testWidgets('sharing hands the invitation to the share sheet', (
    WidgetTester tester,
  ) async {
    const MethodChannel channel =
        MethodChannel('dev.fluttercommunity.plus/share');
    final List<MethodCall> calls = <MethodCall>[];
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      channel,
      (MethodCall call) async {
        calls.add(call);
        return 'shared';
      },
    );
    addTearDown(
      () => tester.binding.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, null),
    );

    await openMore(tester);
    await tapRow(tester, 'شارك التطبيق');

    final Map<Object?, Object?> sent =
        calls.single.arguments as Map<Object?, Object?>;
    expect(sent['text'], contains(AppLinks.playListingFromShare.toString()));
    expect(sent['subject'], 'ذِمّة');
    // Nothing of the ledger goes with it.
    expect(sent['text'], isNot(contains('محمد')));
  });

  testWidgets('an iPhone is not offered the Play listing', (
    WidgetTester tester,
  ) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
    try {
      await openMore(tester);
      expect(find.text('الإعدادات'), findsWidgets);
      expect(find.text('قيّم التطبيق'), findsNothing);
      expect(find.text('شارك التطبيق'), findsNothing);
    } finally {
      debugDefaultTargetPlatformOverride = null;
    }
  });
}
