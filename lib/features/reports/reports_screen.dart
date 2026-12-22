import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers.dart';
import '../../core/formatting/app_formatting.dart';
import '../../core/money/currency.dart';
import '../../core/money/money.dart';
import '../../core/theme/app_icons.dart';
import '../../core/theme/app_palette.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/utils/dates.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/async_value_view.dart';
import '../../core/widgets/empty_state.dart';
import '../../core/widgets/money_text.dart';
import '../../domain/entities/ledger_views.dart';
import '../../domain/entities/monthly_report.dart';
import '../../domain/enums/debt_enums.dart';
import '../../domain/services/monthly_report_builder.dart';
import '../../l10n/generated/app_localizations.dart';

/// The monthly report.
///
/// Cards carry the numbers and one chart carries the shape of the last few
/// months. No chart is drawn when there is nothing to compare, because an empty
/// axis looks like a failure rather than an absence of data.
class ReportsScreen extends ConsumerStatefulWidget {
  const ReportsScreen({this.initialMonth, super.key});

  /// The month to open on: a month-end summary opens the month it is about.
  /// The current month when absent, or when it names a month still to come.
  final DateTime? initialMonth;

  @override
  ConsumerState<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends ConsumerState<ReportsScreen> {
  late DateTime _month = _openingMonth();
  AppCurrency? _currency;

  DateTime _openingMonth() {
    final DateTime now = DateTime.now();
    final DateTime current = DateTime(now.year, now.month);
    final DateTime? asked = widget.initialMonth;
    if (asked == null) return current;
    final DateTime month = DateTime(asked.year, asked.month);
    return month.isAfter(current) ? current : month;
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations localizations = AppLocalizations.of(context);
    final List<AppCurrency> currencies = ref.watch(currenciesInUseProvider);
    final AppCurrency currency = _currency ?? currencies.first;

    if (_currency == null || !currencies.contains(_currency)) {
      _currency = currency;
    }

    final AsyncValue<MonthlyReport> report =
        ref.watch(monthlyReportProvider((year: _month.year, month: _month.month, currency: currency)));

    return Scaffold(
      appBar: AppBar(title: Text(localizations.reportMonthlyTitle)),
      body: AsyncValueView<MonthlyReport>(
        value: report,
        onRetry: () => ref.invalidate(
          monthlyReportProvider(
            (year: _month.year, month: _month.month, currency: currency),
          ),
        ),
        loading: const ListSkeleton(),
        builder: (BuildContext context, MonthlyReport data) {
          final bool isFuture = data.isFuture(ref.watch(todayProvider));
          // The insight counts what is outstanding today rather than at month
          // end, so the number means the same thing the dashboard's does. It is
          // scoped to the currency on screen: the report is one currency's
          // month, and an unscoped count let a report for ₹ announce debts that
          // are only late in $. Archived records are already out — the
          // calculator resolves `archived` before it resolves overdue.
          final DateTime asOf = ref.watch(todayProvider);
          final List<DebtView> views =
              (ref.watch(debtViewsProvider).value ?? const <DebtView>[])
                  .where((DebtView v) => v.currency == currency)
                  .toList();
          final int overdueCount = views
              .where((DebtView v) => v.status == DebtLifecycleStatus.overdue)
              .length;
          final int dueSoonCount = views
              .where((DebtView v) =>
                  v.status == DebtLifecycleStatus.dueSoon ||
                  v.status == DebtLifecycleStatus.dueToday)
              .length;
          final bool isCurrentMonth = _month.year == asOf.year &&
              _month.month == asOf.month;
          return ListView(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.lg,
              AppSpacing.sm,
              AppSpacing.lg,
              AppSpacing.massive,
            ),
            children: <Widget>[
              _MonthPicker(
                month: _month,
                onChanged: (DateTime value) => setState(() => _month = value),
                currencies: currencies,
                currency: currency,
                onCurrencyChanged: (AppCurrency value) =>
                    setState(() => _currency = value),
              ),
              const SizedBox(height: AppSpacing.lg),
              if (isFuture)
                AppCard(
                  child: Row(
                    children: <Widget>[
                      Icon(
                        AppIcons.info,
                        size: 18,
                        color: context.palette.textSecondary,
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Expanded(child: Text(localizations.reportFutureMonth)),
                    ],
                  ),
                )
              else if (data.isEmpty)
                EmptyState(
                  compact: true,
                  title: localizations.reportEmptyTitle,
                  body: localizations.reportEmptyBody,
                )
              else ...<Widget>[
                _HighlightCard(report: data),
                const SizedBox(height: AppSpacing.md),
                _InsightLine(
                  insight: monthlyInsightFor(
                    data,
                    overdueCount: overdueCount,
                    dueSoonCount: dueSoonCount,
                    isCurrentMonth: isCurrentMonth,
                  ),
                  overdueCount: overdueCount,
                  dueSoonCount: dueSoonCount,
                  closedCount: data.closedDebts,
                ),
                const SizedBox(height: AppSpacing.lg),
                _ReportGrid(report: data),
                const SizedBox(height: AppSpacing.xxl),
                SectionHeader(title: localizations.reportTrend(6)),
                _TrendChart(report: data),
                const SizedBox(height: AppSpacing.xxl),
                SectionHeader(title: localizations.reportCurrentPosition),
                _PositionCard(report: data),
              ],
            ],
          );
        },
      ),
    );
  }
}

class _MonthPicker extends StatelessWidget {
  const _MonthPicker({
    required this.month,
    required this.onChanged,
    required this.currencies,
    required this.currency,
    required this.onCurrencyChanged,
  });

  final DateTime month;
  final ValueChanged<DateTime> onChanged;
  final List<AppCurrency> currencies;
  final AppCurrency currency;
  final ValueChanged<AppCurrency> onCurrencyChanged;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final AppPalette palette = context.palette;

    return AppCard(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.sm,
      ),
      child: Row(
        children: <Widget>[
          IconButton(
            tooltip: MaterialLocalizations.of(context).previousMonthTooltip,
            icon: const Icon(AppIcons.chevronLeft, size: 22),
            onPressed: () =>
                onChanged(addMonths(month, -1)),
          ),
          Expanded(
            child: Center(
              child: Text(
                context.formatting.dates.monthYear(month),
                style: theme.textTheme.titleMedium,
              ),
            ),
          ),
          IconButton(
            tooltip: MaterialLocalizations.of(context).nextMonthTooltip,
            icon: const Icon(AppIcons.chevronRight, size: 22),
            // The future has no report, so the control stops at this month.
            onPressed: month.isBefore(DateTime(DateTime.now().year, DateTime.now().month))
                ? () => onChanged(addMonths(month, 1))
                : null,
          ),
          if (currencies.length > 1) ...<Widget>[
            Container(
              width: 1,
              height: 24,
              color: palette.border,
            ),
            const SizedBox(width: AppSpacing.sm),
            PopupMenuButton<AppCurrency>(
              initialValue: currency,
              tooltip: AppLocalizations.of(context).fieldCurrency,
              onSelected: onCurrencyChanged,
              itemBuilder: (BuildContext context) =>
                  <PopupMenuEntry<AppCurrency>>[
                for (final AppCurrency option in currencies)
                  PopupMenuItem<AppCurrency>(
                    value: option,
                    child: Text('${option.code} · ${option.symbol}'),
                  ),
              ],
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.sm,
                  vertical: AppSpacing.xs,
                ),
                child: Text(currency.code, style: theme.textTheme.labelLarge),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// The headline: what moved this month.
class _HighlightCard extends StatelessWidget {
  const _HighlightCard({required this.report});

  final MonthlyReport report;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations localizations = AppLocalizations.of(context);
    final AppPalette palette = context.palette;
    final ThemeData theme = Theme.of(context);
    final AppCurrency currency = report.currency;

    // Received and paid out go in opposite directions, so they are never added
    // together: the headline used to be their sum, a large green "total paid"
    // that was neither what came in nor what went out. Each side stands on its
    // own, and the difference between them is named for what it is.
    final int net = report.receivedMinor - report.paidOutMinor;

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            localizations.reportDebtMovement,
            style: theme.textTheme.labelMedium?.copyWith(
              color: palette.textSecondary,
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Expanded(
                child: _MiniStat(
                  label: localizations.reportReceived,
                  money: Money(report.receivedMinor, currency),
                  color: palette.owedToMe,
                  icon: AppIcons.arrowDownward,
                  large: true,
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: _MiniStat(
                  label: localizations.reportPaidOut,
                  money: Money(report.paidOutMinor, currency),
                  color: palette.iOwe,
                  icon: AppIcons.arrowUpward,
                  large: true,
                ),
              ),
            ],
          ),
          if (net != 0) ...<Widget>[
            const SizedBox(height: AppSpacing.md),
            Text(
              net > 0
                  ? localizations.reportNetReceived(
                      context.formatting.amount(Money(net, currency)),
                    )
                  : localizations.reportNetPaid(
                      context.formatting.amount(Money(-net, currency)),
                    ),
              style: theme.textTheme.bodySmall,
            ),
          ],
        ],
      ),
    );
  }
}

class _MiniStat extends StatelessWidget {
  const _MiniStat({
    required this.label,
    required this.money,
    required this.color,
    required this.icon,
    this.large = false,
  });

  final String label;
  final Money money;
  final Color color;
  final IconData icon;
  final bool large;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Row(
          children: <Widget>[
            Icon(icon, size: 13, color: color),
            const SizedBox(width: AppSpacing.xs),
            Expanded(
              child: Text(
                label,
                style: theme.textTheme.labelSmall,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
        const SizedBox(height: 3),
        MoneyText(
          money,
          color: color,
          style: large ? theme.textTheme.titleLarge : theme.textTheme.titleSmall,
          shrinkToFit: large,
        ),
      ],
    );
  }
}

class _ReportGrid extends StatelessWidget {
  const _ReportGrid({required this.report});

  final MonthlyReport report;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations localizations = AppLocalizations.of(context);
    final AppPalette palette = context.palette;
    final AppCurrency currency = report.currency;

    final List<_GridItem> items = <_GridItem>[
      _GridItem(
        label: localizations.reportNewDebts,
        value: context.formatting.amount(Money(report.newDebtMinor, currency)),
        icon: AppIcons.addCircle,
        color: palette.brand,
      ),
      _GridItem(
        label: localizations.reportObligations,
        value: context.formatting.amount(Money(report.obligationsMinor, currency)),
        icon: AppIcons.eventRepeat,
        color: palette.brand,
      ),
      _GridItem(
        label: localizations.reportOverdue,
        value: context.formatting.amount(Money(report.overdueMinor, currency)),
        icon: AppIcons.error,
        color: palette.overdue,
      ),
      _GridItem(
        label: localizations.reportClosedDebts,
        value: context.formatting.count(report.closedDebts),
        icon: AppIcons.checkCircle,
        color: palette.settled,
      ),
      _GridItem(
        label: localizations.reportActiveDebts,
        value: context.formatting.count(report.activeDebts),
        icon: AppIcons.pending,
        color: palette.neutralStatus,
      ),
      _GridItem(
        label: localizations.reportPeopleCount,
        value: context.formatting.count(report.peopleCount),
        icon: AppIcons.people,
        color: palette.neutralStatus,
      ),
    ];

    return Column(
      children: <Widget>[
        for (int i = 0; i < items.length; i += 2)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.md),
            child: Row(
              children: <Widget>[
                Expanded(child: _GridTile(item: items[i])),
                const SizedBox(width: AppSpacing.md),
                if (i + 1 < items.length)
                  Expanded(child: _GridTile(item: items[i + 1]))
                else
                  const Expanded(child: SizedBox.shrink()),
              ],
            ),
          ),
      ],
    );
  }
}

class _GridItem {
  const _GridItem({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
  });

  final String label;
  final String value;
  final IconData icon;
  final Color color;
}

class _GridTile extends StatelessWidget {
  const _GridTile({required this.item});

  final _GridItem item;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final AppPalette palette = context.palette;
    return AppCard(
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Row(
            children: <Widget>[
              Icon(item.icon, size: 15, color: item.color),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Text(
                  item.label,
                  style: theme.textTheme.labelSmall,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            item.value,
            style: theme.textTheme.titleMedium?.copyWith(
              color: palette.textPrimary,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}

/// A grouped bar chart of paid versus new debt over the last few months.
class _TrendChart extends StatelessWidget {
  const _TrendChart({required this.report});

  final MonthlyReport report;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations localizations = AppLocalizations.of(context);
    final AppPalette palette = context.palette;
    final ThemeData theme = Theme.of(context);

    final List<MonthlyTrendPoint> points = report.trend;
    final int maxMinor = points.fold<int>(0, (int previous, MonthlyTrendPoint p) {
      final int local = p.settledMinor > p.newDebtMinor ? p.settledMinor : p.newDebtMinor;
      return local > previous ? local : previous;
    });

    if (maxMinor == 0) {
      return AppCard(
        child: Text(
          localizations.reportEmptyTitle,
          style: theme.textTheme.bodyMedium,
        ),
      );
    }

    final double maxValue = maxMinor / report.currency.minorFactor;

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          // A legend flows rather than overflows. The two labels side by side
          // are wider than a 320-wide card at the largest text size in Arabic,
          // where the second entry ran 61 pixels past the card; a second line
          // costs nothing and keeps both labels whole.
          Wrap(
            spacing: AppSpacing.lg,
            runSpacing: AppSpacing.sm,
            children: <Widget>[
              _LegendDot(color: palette.settled, label: localizations.reportTrendSettled),
              _LegendDot(color: palette.gold, label: localizations.reportTrendNewDebt),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          SizedBox(
            height: 180,
            child: BarChart(
              BarChartData(
                maxY: maxValue * 1.15,
                alignment: BarChartAlignment.spaceAround,
                barTouchData: BarTouchData(
                  enabled: true,
                  touchTooltipData: BarTouchTooltipData(
                    getTooltipColor: (BarChartGroupData _) => palette.surfaceRaised,
                    getTooltipItem: (
                      BarChartGroupData group,
                      int groupIndex,
                      BarChartRodData rod,
                      int rodIndex,
                    ) {
                      final MonthlyTrendPoint point = points[groupIndex];
                      return BarTooltipItem(
                        '${context.formatting.dates.shortMonthYear(DateTime(point.year, point.month))}\n'
                        '${context.formatting.amount(Money((rod.toY * report.currency.minorFactor).round(), report.currency))}',
                        theme.textTheme.labelMedium ?? const TextStyle(),
                      );
                    },
                  ),
                ),
                titlesData: FlTitlesData(
                  topTitles: const AxisTitles(),
                  rightTitles: const AxisTitles(),
                  leftTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 52,
                      // On the grid lines, so each figure names a line.
                      interval: maxValue / 3,
                      getTitlesWidget: (double value, TitleMeta meta) {
                        // The chart's own top edge is not a grid line, and its
                        // label sat on top of the highest one's.
                        if (value == meta.max && value > maxValue) {
                          return const SizedBox.shrink();
                        }
                        return Padding(
                          padding: const EdgeInsetsDirectional.only(end: 6),
                          // Shrunk to fit, never cut: «12.5 ألف» lost its
                          // second word and read as twelve and a half.
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              _axisAmount(
                                localizations,
                                context.formatting,
                                value,
                              ),
                              style: theme.textTheme.labelSmall,
                              softWrap: false,
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 28,
                      getTitlesWidget: (double value, TitleMeta meta) {
                        final int index = value.round();
                        if (index < 0 || index >= points.length) {
                          return const SizedBox.shrink();
                        }
                        final MonthlyTrendPoint point = points[index];
                        return Padding(
                          padding: const EdgeInsets.only(top: 6),
                          // The month's name, not its number: "9" beside "10"
                          // asked the reader to count.
                          child: Text(
                            context.formatting.dates.shortMonth(
                              DateTime(point.year, point.month),
                            ),
                            style: theme.textTheme.labelSmall,
                            maxLines: 1,
                          ),
                        );
                      },
                    ),
                  ),
                ),
                gridData: FlGridData(
                  drawVerticalLine: false,
                  horizontalInterval: maxValue / 3,
                  getDrawingHorizontalLine: (double value) => FlLine(
                    color: palette.border,
                    strokeWidth: 1,
                  ),
                ),
                borderData: FlBorderData(show: false),
                barGroups: <BarChartGroupData>[
                  for (int i = 0; i < points.length; i++)
                    BarChartGroupData(
                      x: i,
                      barsSpace: 4,
                      barRods: <BarChartRodData>[
                        BarChartRodData(
                          toY: points[i].settledMinor / report.currency.minorFactor,
                          color: palette.settled,
                          width: 12,
                          borderRadius: const BorderRadius.vertical(
                            top: Radius.circular(4),
                          ),
                        ),
                        BarChartRodData(
                          toY: points[i].newDebtMinor / report.currency.minorFactor,
                          // Gold against green: a different hue and a different
                          // lightness, so the two series part even without
                          // colour. Two greens did not.
                          color: palette.gold,
                          width: 12,
                          borderRadius: const BorderRadius.vertical(
                            top: Radius.circular(4),
                          ),
                        ),
                      ],
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// A chart scale figure in the reader's own words: «٢٫٥ ألف», not `2.5K`.
String _axisAmount(
  AppLocalizations localizations,
  AppFormatting formatting,
  double value,
) {
  final double size = value.abs();
  if (size >= 1e9) {
    return localizations.chartBillions(formatting.money.decimal(size / 1e9));
  }
  if (size >= 1e6) {
    return localizations.chartMillions(formatting.money.decimal(size / 1e6));
  }
  if (size >= 1e3) {
    return localizations.chartThousands(formatting.money.decimal(size / 1e3));
  }
  return formatting.money.decimal(size, maxDecimals: 0);
}

class _LegendDot extends StatelessWidget {
  const _LegendDot({required this.color, required this.label});

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Container(
          width: 9,
          height: 9,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: AppSpacing.xs),
        // Wraps at the largest text size rather than running past the card.
        Flexible(
          child: Text(label, style: Theme.of(context).textTheme.labelSmall),
        ),
      ],
    );
  }
}

class _PositionCard extends StatelessWidget {
  const _PositionCard({required this.report});

  final MonthlyReport report;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations localizations = AppLocalizations.of(context);
    final AppPalette palette = context.palette;
    final AppCurrency currency = report.currency;

    return AppCard(
      child: Column(
        children: <Widget>[
          DetailRow(
            isAmount: true,
            icon: AppIcons.arrowUpward,
            label: localizations.dashboardIOwe,
            value: context.formatting.amount(Money(report.openIOweMinor, currency)),
            valueColor: palette.iOwe,
          ),
          DetailRow(
            isAmount: true,
            icon: AppIcons.arrowDownward,
            label: localizations.dashboardOwedToMe,
            value:
                context.formatting.amount(Money(report.openOwedToMeMinor, currency)),
            valueColor: palette.owedToMe,
          ),
          const AppDivider(),
          const SizedBox(height: AppSpacing.xs),
          DetailRow(
            icon: AppIcons.balance,
            label: localizations.dashboardNetPosition,
            value: context.formatting
                .amount(Money(report.openOwedToMeMinor - report.openIOweMinor, currency)),
            valueColor: palette.textPrimary,
          ),
        ],
      ),
    );
  }
}

/// One true sentence about the month.
///
/// Built from the report's own figures. It is deliberately not a chat message or
/// a guess: it names the thing the user should act on, or confirms there is
/// nothing to act on.
class _InsightLine extends StatelessWidget {
  const _InsightLine({
    required this.insight,
    required this.overdueCount,
    required this.dueSoonCount,
    required this.closedCount,
  });

  final MonthlyInsight insight;
  final int overdueCount;
  final int dueSoonCount;
  final int closedCount;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations localizations = AppLocalizations.of(context);
    final AppPalette palette = context.palette;
    final ThemeData theme = Theme.of(context);

    final (IconData icon, Color color, String text) = switch (insight) {
      MonthlyInsight.overdue => (
          AppIcons.error,
          palette.overdue,
          localizations.reportInsightOverdue(overdueCount),
        ),
      MonthlyInsight.upcomingSoon => (
          AppIcons.schedule,
          palette.dueSoon,
          localizations.reportInsightUpcoming(dueSoonCount),
        ),
      MonthlyInsight.manyClosed => (
          AppIcons.checkCircle,
          palette.settled,
          localizations.reportInsightClosed(closedCount),
        ),
      MonthlyInsight.allClear => (
          AppIcons.verified,
          palette.settled,
          localizations.reportInsightAllClear,
        ),
      MonthlyInsight.quiet => (
          AppIcons.info,
          palette.textSecondary,
          localizations.reportInsightQuiet,
        ),
    };

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: color.withValues(alpha: palette.isDark ? 0.16 : 0.09),
        borderRadius: AppRadius.rMd,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Icon(icon, size: 17, color: color),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Text(
              text,
              style: theme.textTheme.bodyMedium?.copyWith(color: color),
            ),
          ),
        ],
      ),
    );
  }
}
