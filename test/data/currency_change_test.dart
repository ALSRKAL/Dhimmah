import 'dart:io';

import 'package:dhimmah/core/formatting/app_formatting.dart';
import 'package:dhimmah/core/money/currency.dart';
import 'package:dhimmah/core/money/rescale.dart';
import 'package:dhimmah/core/utils/dates.dart';
import 'package:dhimmah/core/utils/money_input.dart';
import 'package:dhimmah/data/database/app_database.dart';
import 'package:dhimmah/data/repositories/activity_repository_impl.dart';
import 'package:dhimmah/data/repositories/debt_repository_impl.dart';
import 'package:dhimmah/data/repositories/income_repository_impl.dart';
import 'package:dhimmah/data/repositories/obligation_repository_impl.dart';
import 'package:dhimmah/data/repositories/person_repository_impl.dart';
import 'package:dhimmah/data/repositories/reminder_repository_impl.dart';
import 'package:dhimmah/data/repositories/settings_repository_impl.dart';
import 'package:dhimmah/data/services/backup_restore_service.dart';
import 'package:dhimmah/data/services/backup_service.dart';
import 'package:dhimmah/data/services/data_export_service.dart';
import 'package:dhimmah/data/services/ledger_service.dart';
import 'package:dhimmah/domain/entities/debt.dart';
import 'package:dhimmah/domain/entities/drafts.dart';
import 'package:dhimmah/domain/entities/income.dart';
import 'package:dhimmah/domain/entities/ledger_views.dart';
import 'package:dhimmah/domain/entities/obligation.dart';
import 'package:dhimmah/domain/entities/payment.dart';
import 'package:dhimmah/domain/entities/person.dart';
import 'package:dhimmah/domain/enums/debt_enums.dart';
import 'package:dhimmah/domain/enums/obligation_enums.dart';
import 'package:dhimmah/domain/enums/preference_enums.dart';
import 'package:dhimmah/domain/enums/recurrence.dart';
import 'package:dhimmah/domain/services/amount_rules.dart';
import 'package:dhimmah/domain/services/backup_format.dart';
import 'package:dhimmah/domain/services/debt_calculator.dart';
import 'package:dhimmah/l10n/generated/app_localizations.dart';
import 'package:drift/drift.dart' show QueryRow;
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart' show Locale;
import 'package:flutter_test/flutter_test.dart';

import '../support/app_harness.dart';

/// Records in currencies that do not all keep two decimals.
///
/// A stored amount is a whole number of minor units, so the same integer is
/// 10.00 dollars and 1.000 dinars. Every test here is about a figure keeping its
/// value when what it is counted in changes — or the change being refused.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late AppDatabase db;
  late LedgerService service;
  late Person person;
  final DateTime now = DateTime(2026, 9, 15, 10);
  final DateTime today = dateOnly(now);

  setUp(() async {
    db = AppDatabase.memory();
    service = buildService(db, clock: () => now);
    person = await service.createPerson(const PersonDraft(name: 'أحمد'));
  });
  tearDown(() async => db.close());

  int minor(String text, AppCurrency c) => parseAmountToMinor(text, c)!;

  DebtDraft draft(String amount, AppCurrency currency) => DebtDraft(
        direction: DebtDirection.owedToMe,
        personIds: <String>[person.id],
        title: 'سلفة',
        principalMinor: minor(amount, currency),
        currency: currency,
        issuedAt: today,
      );

  Future<Debt> debtWith(
    String amount,
    AppCurrency currency,
    List<String> paid,
  ) async {
    final Debt debt = await service.createDebt(draft(amount, currency));
    for (final String payment in paid) {
      await service.recordPayment(
        debt.id,
        PaymentDraft(amountMinor: minor(payment, currency), paidAt: today),
      );
    }
    return debt;
  }

  Future<DebtView> viewOf(String id) async => DebtCalculator.buildView(
        debt: (await service.debts.getById(id))!,
        payments: await service.payments.forDebt(id),
        asOf: today,
        dueSoonWindowDays: 7,
      );

  /// Every row of every table, for "nothing moved".
  Future<String> fingerprint({bool settings = true}) async {
    final StringBuffer out = StringBuffer();
    final List<QueryRow> tables = await db
        .customSelect("SELECT name FROM sqlite_master WHERE type = 'table' "
            "AND name NOT LIKE 'sqlite_%' ORDER BY name")
        .get();
    for (final QueryRow table in tables) {
      final String name = table.read<String>('name');
      if (name == 'settings' && !settings) continue;
      for (final QueryRow row
          in await db.customSelect('SELECT * FROM "$name"').get()) {
        out.writeln('$name ${row.data}');
      }
    }
    return out.toString();
  }

  group('a debt with three payments', () {
    // From, to, and the figures as a person writes them in each.
    for (final (
          AppCurrency from,
          AppCurrency to,
          String amount,
          List<String> paid,
          String newAmount,
          String remaining
        ) in <(AppCurrency, AppCurrency, String, List<String>, String, String)>[
      (AppCurrency.usd, AppCurrency.kwd, '100', <String>['10', '20.50', '0.25'], '100', '69.250'),
      (AppCurrency.kwd, AppCurrency.usd, '100', <String>['10', '20.500', '0.250'], '100', '69.25'),
      (AppCurrency.usd, AppCurrency.jpy, '100', <String>['10', '20', '5'], '100', '65'),
      (AppCurrency.djf, AppCurrency.omr, '100', <String>['10', '20', '5'], '100', '65.000'),
      (AppCurrency.kwd, AppCurrency.kmf, '100', <String>['10', '20', '5'], '100', '65'),
      (AppCurrency.usd, AppCurrency.sar, '100', <String>['10', '20.50', '0.25'], '100', '69.25'),
    ]) {
      test('${from.code} to ${to.code} keeps every figure', () async {
        final Debt debt = await debtWith(amount, from, paid);
        await service.updateDebt(debt.id, draft(newAmount, to));

        final List<Payment> payments = await service.payments.forDebt(debt.id);
        expect(payments, hasLength(3));
        expect(payments.map((Payment p) => p.currency).toSet(), <AppCurrency>{to});
        expect(
          payments.map((Payment p) => p.amountMinor).toSet(),
          paid.map((String text) => minor(text, from)).map((int m) =>
              rescaleMinor(m,
                  fromDecimals: from.decimals, toDecimals: to.decimals)).toSet(),
        );
        final DebtView view = await viewOf(debt.id);
        expect(view.remainingMinor, minor(remaining, to));
      });
    }

    for (final (AppCurrency from, AppCurrency to, List<String> paid)
        in <(AppCurrency, AppCurrency, List<String>)>[
      // One payment of three is enough to refuse, wherever it is in the list.
      (AppCurrency.kwd, AppCurrency.usd, <String>['10', '20', '0.125']),
      (AppCurrency.kwd, AppCurrency.usd, <String>['0.125', '20', '10']),
      (AppCurrency.usd, AppCurrency.jpy, <String>['10', '5.50', '20']),
    ]) {
      test('${from.code} to ${to.code} with $paid is refused whole', () async {
        final Debt debt = await debtWith('100', from, paid);
        final String before = await fingerprint();
        await expectLater(
          () => service.updateDebt(debt.id, draft('100', to)),
          throwsA(isA<CurrencyChangeNotPossibleException>()),
        );
        expect(await fingerprint(), before, reason: 'nothing was written');
      });
    }

    test('a figure past the new ceiling is refused, not stored', () async {
      final Debt debt = await debtWith(
        '90000000000',
        AppCurrency.lbp,
        <String>['80000000000'],
      );
      final String before = await fingerprint();
      await expectLater(
        () => service.updateDebt(debt.id, draft('100', AppCurrency.usd)),
        throwsA(isA<CurrencyChangeNotPossibleException>()),
      );
      expect(await fingerprint(), before);
    });

    test('an undo after the change follows the record', () async {
      final Debt debt = await debtWith('100', AppCurrency.usd, <String>['10']);
      final Payment removed = (await service.payments.forDebt(debt.id)).single;
      await service.deletePayment(removed.id);
      await service.updateDebt(debt.id, draft('100', AppCurrency.kwd));
      await service.restorePaymentRecord(removed);

      final Payment back = (await service.payments.forDebt(debt.id)).single;
      expect(back.currency, AppCurrency.kwd);
      expect(back.amountMinor, 10000);
      expect((await viewOf(debt.id)).remainingMinor, 90000);
    });
  });

  group('a commitment', () {
    ObligationDraft rent(String amount, AppCurrency currency) =>
        ObligationDraft(
          name: 'إيجار',
          category: ObligationCategory.values.first,
          amountMinor: minor(amount, currency),
          currency: currency,
          frequency: RecurrenceFrequency.monthly,
          startAt: DateTime(2026, 7),
        );

    Future<List<ObligationOccurrence>> periods(String id) =>
        service.obligations.occurrencesFor(id);

    test('its periods keep their figure, and what was paid stays as paid',
        () async {
      final Obligation made =
          await service.createObligation(rent('100.50', AppCurrency.usd));
      // The oldest one, already due: the edit keeps it, where it replaces the
      // periods still to come.
      final ObligationOccurrence first = (await periods(made.id)).reduce(
        (ObligationOccurrence a, ObligationOccurrence b) =>
            a.dueAt.isBefore(b.dueAt) ? a : b,
      );
      expect(first.dueAt.isAfter(today), isFalse);
      await service.markObligationPaid(
        ObligationInstance(obligation: made, occurrence: first),
      );
      final int count = (await periods(made.id)).length;

      await service.updateObligation(made.id, rent('100.50', AppCurrency.kwd));

      final List<ObligationOccurrence> after = await periods(made.id);
      expect(after, hasLength(count));
      expect(
        after.map((ObligationOccurrence o) => o.amountMinor).toSet(),
        <int>{100500},
      );
      final Payment payment = (await service.payments.getAll()).single;
      expect(payment.currency, AppCurrency.usd);
      expect(payment.amountMinor, 10050);
    });

    test('a period that cannot be written in it refuses the change', () async {
      final Obligation made =
          await service.createObligation(rent('100.125', AppCurrency.kwd));
      final String before = await fingerprint();
      await expectLater(
        () => service.updateObligation(made.id, rent('100', AppCurrency.usd)),
        throwsA(isA<CurrencyChangeNotPossibleException>()),
      );
      expect(await fingerprint(), before);
    });
  });

  test('an income has nothing behind it, so it takes what was typed', () async {
    IncomeDraft salary(String amount, AppCurrency currency) => IncomeDraft(
          name: 'راتب',
          amountMinor: minor(amount, currency),
          currency: currency,
          frequency: RecurrenceFrequency.monthly,
          startAt: today,
        );
    final Income made =
        await service.createIncome(salary('500.125', AppCurrency.kwd));
    await service.updateIncome(made.id, salary('500', AppCurrency.jpy));
    final Income after = (await service.incomes.getById(made.id))!;
    expect(after.currency, AppCurrency.jpy);
    expect(after.amountMinor, 500);
  });

  test('changing the default currency touches no record', () async {
    await debtWith('100', AppCurrency.usd, <String>['10']);
    await debtWith('5.125', AppCurrency.kwd, <String>['1.005']);
    final String before = await fingerprint(settings: false);
    final SettingsRepositoryImpl settings = SettingsRepositoryImpl(db);
    await settings.save(
      (await settings.get()).copyWith(defaultCurrency: AppCurrency.kwd),
    );
    expect((await settings.get()).defaultCurrency, AppCurrency.kwd);
    expect(await fingerprint(settings: false), before);
  });

  test('sorting by amount reads the figure, not the stored integer', () async {
    // 5.000 dinars is stored as 5000; 40.00 dollars as 4000.
    final Debt dinars = await debtWith('5', AppCurrency.kwd, <String>[]);
    final Debt dollars = await debtWith('40', AppCurrency.usd, <String>[]);
    final List<DebtView> views = <DebtView>[
      await viewOf(dinars.id),
      await viewOf(dollars.id),
    ];
    expect(
      DebtCalculator.sort(views, DebtSortOrder.amountHighest, asOf: today)
          .map((DebtView v) => v.debt.id),
      <String>[dollars.id, dinars.id],
    );
    expect(
      DebtCalculator.sort(views, DebtSortOrder.amountLowest, asOf: today)
          .map((DebtView v) => v.debt.id),
      <String>[dinars.id, dollars.id],
    );
  });

  group('every currency leaves the app and comes back', () {
    late Directory dir;
    setUp(() async {
      dir = await Directory.systemTemp.createTemp('dhimmah-currency');
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(
        const MethodChannel('plugins.flutter.io/path_provider'),
        (MethodCall call) async => dir.path,
      );
      for (final AppCurrency currency in AppCurrency.values) {
        await service.createDebt(
          DebtDraft(
            direction: DebtDirection.iOwe,
            personIds: <String>[person.id],
            title: currency.code,
            principalMinor: 1234567,
            currency: currency,
            issuedAt: today,
          ),
        );
        await service.createDebt(
          DebtDraft(
            direction: DebtDirection.iOwe,
            personIds: <String>[person.id],
            title: '${currency.code} max',
            principalMinor: AmountRules.maxMinorFor(currency),
            currency: currency,
            issuedAt: today,
          ),
        );
      }
    });
    tearDown(() async => dir.delete(recursive: true));

    test('in a CSV, with its own decimals', () async {
      final AppLocalizations l10n = lookupAppLocalizations(const Locale('ar'));
      final String path = await DataExportService(
        people: PersonRepositoryImpl(db),
        debts: DebtRepositoryImpl(db),
        payments: PaymentRepositoryImpl(db),
        obligations: ObligationRepositoryImpl(db),
        incomes: IncomeRepositoryImpl(db),
        reminders: ReminderRepositoryImpl(db),
        activity: ActivityRepositoryImpl(db),
        localizations: l10n,
        formatting: AppFormatting(
          language: AppLanguage.arabic,
          numerals: NumeralsStyle.latin,
          defaultCurrency: AppCurrency.inr,
          localizations: l10n,
        ),
      ).export(ExportFormat.csv);
      final String csv = await File(path).readAsString();
      for (final AppCurrency currency in AppCurrency.values) {
        final String amount = switch (currency.decimals) {
          0 => '1234567',
          3 => '1234.567',
          _ => '12345.67',
        };
        expect(csv, contains(',$amount,${currency.code},'));
        final String max = switch (currency.decimals) {
          0 => '${currency.maxMajor}',
          3 => '${currency.maxMajor}.000',
          _ => '${currency.maxMajor}.00',
        };
        expect(csv, contains(',$max,${currency.code},'));
      }
    });

    test('in a backup, to the minor unit', () async {
      Future<Map<String, String>> debts() async => <String, String>{
            for (final Debt d in await service.debts.getAll())
              d.title: '${d.principalMinor} ${d.currency.code}',
          };
      final Map<String, String> before = await debts();
      expect(before, hasLength(AppCurrency.values.length * 2));

      final BackupService backups = BackupService(
        database: db,
        appVersion: '1.5.0+9',
        clock: () => now,
        directory: dir,
      );
      final BackupRestoreService restores = BackupRestoreService(
        database: db,
        backups: backups,
        rebuildDerivedState: () async {},
      );
      final ({File file, ParsedBackup backup}) written =
          await backups.create(kind: BackupKind.manual);
      await db.delete(db.debtPeople).go();
      await db.delete(db.debts).go();
      expect(await debts(), isEmpty);
      await restores.apply(
        backup: written.backup,
        mode: RestoreMode.replace,
      );
      expect(await debts(), before);
    });
  });
}
