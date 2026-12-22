import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/providers.dart';
import '../../app/router.dart';
import '../../core/formatting/app_formatting.dart';
import '../../core/money/money.dart';
import '../../core/theme/app_icons.dart';
import '../../core/theme/app_palette.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/async_value_view.dart';
import '../../core/widgets/feedback.dart';
import '../../core/widgets/money_text.dart';
import '../../core/widgets/status_chip.dart';
import '../../data/services/ledger_service.dart';
import '../../domain/entities/obligation.dart';
import '../../domain/enums/obligation_enums.dart';
import '../../l10n/enum_labels.dart';
import '../../l10n/generated/app_localizations.dart';
import 'obligation_actions.dart';

/// One obligation: what it costs, when it is next due, and its whole history.
///
/// The history is the point. A recurring commitment is easy to pay and easy to
/// lose track of, so every period it has ever generated is listed with its
/// outcome.
class ObligationDetailScreen extends ConsumerWidget {
  const ObligationDetailScreen({required this.obligationId, super.key});

  final String obligationId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations localizations = AppLocalizations.of(context);
    final AsyncValue<List<ObligationInstance>> instances =
        ref.watch(obligationInstancesProvider);

    return AsyncValueView<List<ObligationInstance>>(
      value: instances,
      onRetry: () => ref.invalidate(obligationInstancesProvider),
      loading: Scaffold(appBar: AppBar(), body: const ListSkeleton()),
      builder: (BuildContext context, List<ObligationInstance> data) {
        final List<ObligationInstance> mine = <ObligationInstance>[
          for (final ObligationInstance instance in data)
            if (instance.obligation.id == obligationId) instance,
        ];
        if (mine.isEmpty) {
          return Scaffold(
            appBar: AppBar(),
            body: Center(child: Text(localizations.recordDeleted)),
          );
        }
        final ObligationGroupData group = ObligationGroupData.from(mine);
        return Scaffold(
          appBar: AppBar(
            title: Text(group.obligation.name),
            actions: <Widget>[
              IconButton(
                tooltip: localizations.actionEdit,
                icon: const Icon(AppIcons.edit, size: 20),
                onPressed: () =>
                    context.push(AppRoutes.obligationEditPath(obligationId)),
              ),
              _ObligationMenu(obligationId: obligationId, obligation: group.obligation),
            ],
          ),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.lg,
              AppSpacing.sm,
              AppSpacing.lg,
              AppSpacing.massive,
            ),
            children: <Widget>[
              _ObligationHeader(group: group),
              if (group.current != null) ...<Widget>[
                const SizedBox(height: AppSpacing.lg),
                ObligationActionButtons(
                  instance: group.current!,
                  compact: false,
                ),
              ],
              const SizedBox(height: AppSpacing.xxl),
              SectionHeader(title: localizations.obligationHistory),
              _HistoryList(instances: group.needsAction),
              if (group.upcoming.isNotEmpty) ...<Widget>[
                const SizedBox(height: AppSpacing.md),
                _UpcomingList(instances: group.upcoming),
              ],
            ],
          ),
        );
      },
    );
  }
}

/// The grouping used by this screen, rebuilt from the shared instance list.
class ObligationGroupData {
  const ObligationGroupData({
    required this.obligation,
    required this.current,
    required this.history,
  });

  final Obligation obligation;
  final ObligationInstance? current;
  final List<ObligationInstance> history;

  static ObligationGroupData from(List<ObligationInstance> instances) {
    final List<ObligationInstance> sorted = List<ObligationInstance>.of(instances)
      ..sort((ObligationInstance a, ObligationInstance b) =>
          b.dueAt.compareTo(a.dueAt));
    ObligationInstance? current;
    for (final ObligationInstance instance in sorted) {
      if (instance.occurrence.isPayable) current = instance;
    }
    return ObligationGroupData(
      obligation: sorted.first.obligation,
      current: current,
      history: sorted,
    );
  }

  /// Periods still to come, soonest first. They are folded away under their
  /// own heading: three future periods stacked above a late one pushed the
  /// period that needed paying below them.
  List<ObligationInstance> get upcoming =>
      <ObligationInstance>[
        for (final ObligationInstance instance in history)
          if (instance.occurrence.status == ObligationStatus.upcoming) instance,
      ]..sort((ObligationInstance a, ObligationInstance b) =>
          a.dueAt.compareTo(b.dueAt));

  /// Everything else: late and due periods first, then the ones dealt with,
  /// newest first.
  List<ObligationInstance> get needsAction {
    final List<ObligationInstance> open = <ObligationInstance>[
      for (final ObligationInstance instance in history)
        if (instance.occurrence.status == ObligationStatus.overdue ||
            instance.occurrence.status == ObligationStatus.dueToday)
          instance,
    ]..sort((ObligationInstance a, ObligationInstance b) =>
        a.dueAt.compareTo(b.dueAt));
    return <ObligationInstance>[
      ...open,
      for (final ObligationInstance instance in history)
        if (!open.contains(instance) &&
            instance.occurrence.status != ObligationStatus.upcoming)
          instance,
    ];
  }
}

class _HistoryList extends StatelessWidget {
  const _HistoryList({required this.instances});

  final List<ObligationInstance> instances;

  @override
  Widget build(BuildContext context) {
    if (instances.isEmpty) return const SizedBox.shrink();
    return AppCard(
      padding: EdgeInsets.zero,
      child: Column(
        children: <Widget>[
          for (int i = 0; i < instances.length; i++)
            Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                _HistoryRow(instance: instances[i]),
                if (i != instances.length - 1)
                  const AppDivider(indent: AppSpacing.lg),
              ],
            ),
        ],
      ),
    );
  }
}

class _UpcomingList extends StatelessWidget {
  const _UpcomingList({required this.instances});

  final List<ObligationInstance> instances;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations localizations = AppLocalizations.of(context);
    return AppCard(
      padding: EdgeInsets.zero,
      child: Theme(
        // The tile's own dividers would draw a second border inside the card.
        data: Theme.of(context).copyWith(
          dividerColor: context.palette.surface.withValues(alpha: 0),
        ),
        child: ExpansionTile(
          title: Text(
            localizations.obligationUpcomingCount(instances.length),
            style: Theme.of(context).textTheme.titleSmall,
          ),
          childrenPadding: EdgeInsets.zero,
          children: <Widget>[
            for (int i = 0; i < instances.length; i++)
              Column(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  const AppDivider(indent: AppSpacing.lg),
                  _HistoryRow(instance: instances[i]),
                ],
              ),
          ],
        ),
      ),
    );
  }
}

class _ObligationMenu extends ConsumerWidget {
  const _ObligationMenu({required this.obligationId, required this.obligation});

  final String obligationId;
  final Obligation obligation;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations localizations = AppLocalizations.of(context);
    final AppPalette palette = context.palette;

    return PopupMenuButton<String>(
      tooltip: localizations.obligationMoreActions,
      icon: const Icon(AppIcons.moreVert, size: 20),
      onSelected: (String action) async {
        final LedgerService service = ref.read(ledgerServiceProvider);
        if (action == 'archive') {
          await service.setObligationArchived(
            obligationId,
            !obligation.isArchived,
          );
          if (!context.mounted) return;
          AppFeedback.info(
            context,
            obligation.isArchived
                ? localizations.debtRestored
                : localizations.debtArchived,
          );
          return;
        }
        final bool confirmed = await AppFeedback.confirmDestructive(
          context,
          title: localizations.deleteConfirmTitle,
          body: localizations.deleteConfirmBody,
          confirmLabel: localizations.actionDelete,
        );
        if (!confirmed || !context.mounted) return;
        // See the debt delete: the write unmounts this menu, so the finale
        // takes its handles before the await.
        final ScaffoldMessengerState messenger =
            ScaffoldMessenger.of(context);
        final Color iconColor = context.palette.owedToMe;
        // The router object itself, not its Navigator: go_router keeps its
        // own page list, and a raw Navigator pop leaves the two disagreeing.
        final GoRouter router = GoRouter.of(context);
        await service.deleteObligation(obligationId);
        AppFeedback.infoDetached(
          messenger: messenger,
          message: localizations.recordDeleted,
          iconColor: iconColor,
        );
        router.pop();
      },
      itemBuilder: (BuildContext context) => <PopupMenuEntry<String>>[
        PopupMenuItem<String>(
          value: 'archive',
          child: Row(
            children: <Widget>[
              Icon(
                obligation.isArchived
                    ? AppIcons.unarchive
                    : AppIcons.archive,
                size: 18,
              ),
              const SizedBox(width: AppSpacing.md),
              Text(
                obligation.isArchived
                    ? localizations.actionUnarchive
                    : localizations.actionArchive,
              ),
            ],
          ),
        ),
        PopupMenuItem<String>(
          value: 'delete',
          child: Row(
            children: <Widget>[
              Icon(AppIcons.delete, size: 18, color: palette.overdue),
              const SizedBox(width: AppSpacing.md),
              Text(
                localizations.actionDelete,
                style: TextStyle(color: palette.overdue),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _ObligationHeader extends StatelessWidget {
  const _ObligationHeader({required this.group});

  final ObligationGroupData group;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations localizations = AppLocalizations.of(context);
    final AppPalette palette = context.palette;
    final ThemeData theme = Theme.of(context);
    final Obligation obligation = group.obligation;
    final ObligationInstance? current = group.current;

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  color: palette.brandContainer,
                  borderRadius: AppRadius.rMd,
                ),
                child: Icon(
                  obligation.category.icon,
                  size: 22,
                  color: palette.onBrandContainer,
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Text(obligation.name, style: theme.textTheme.titleMedium),
                    const SizedBox(height: 2),
                    Text(
                      obligation.category.label(localizations),
                      style: theme.textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
              if (current != null)
                obligationPeriodChip(
                  context,
                  localizations,
                  status: current.occurrence.status,
                  overdueBy: context.formatting.overdueBy(
                    current.dueAt,
                    DateTime.now(),
                  ),
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          Text(
            localizations.obligationMonthlyAmount,
            style: theme.textTheme.labelSmall,
          ),
          const SizedBox(height: 2),
          // The period sits against the amount it qualifies — "₹ 800 / monthly"
          // — rather than at the far edge of the card, where it read as a
          // separate fact.
          Wrap(
            crossAxisAlignment: WrapCrossAlignment.end,
            spacing: AppSpacing.sm,
            children: <Widget>[
              MoneyText(
                Money(obligation.amountMinor, obligation.currency),
                style: theme.textTheme.headlineSmall,
              ),
              Padding(
                padding: const EdgeInsets.only(bottom: 3),
                child: Text(
                  '/ ${obligation.frequency.label(localizations, interval: obligation.intervalCount)}',
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: palette.textSecondary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          const AppDivider(),
          const SizedBox(height: AppSpacing.xs),
          if (current != null &&
              current.occurrence.status == ObligationStatus.overdue)
            // A late period is described by when it was due; "next due" over a
            // date in the past contradicted the chip beside it.
            DetailRow(
              icon: AppIcons.event,
              label: localizations.obligationWasDue(
                context.formatting.date(current.dueAt),
              ),
              value: context.formatting.relativeDue(
                current.dueAt,
                DateTime.now(),
              ),
            )
          else
            DetailRow(
              icon: AppIcons.event,
              label: localizations.obligationNextDue(
                context.formatting.date(obligation.nextDueAt),
              ),
              // The date is in the label, so this says how soon.
              value: context.formatting.dates.attentionLabel(
                obligation.nextDueAt,
                DateTime.now(),
              ),
            ),
          DetailRow(
            icon: AppIcons.playCircle,
            label: localizations.fieldStartDate,
            value: context.formatting.date(obligation.startAt),
          ),
          if (obligation.dayOfMonth != null)
            DetailRow(
              icon: AppIcons.today,
              label: localizations.fieldDayOfMonth,
              value: context.formatting.count(obligation.dayOfMonth!),
            ),
          if (obligation.endAt != null)
            DetailRow(
              icon: AppIcons.eventBusy,
              label: localizations.fieldEndDate,
              value: context.formatting.date(obligation.endAt!),
            ),
          if (obligation.note != null && obligation.note!.trim().isNotEmpty)
            DetailRow(
              icon: AppIcons.notesFilled,
              label: localizations.fieldNote,
              value: obligation.note!.trim(),
            ),
        ],
      ),
    );
  }
}

class _HistoryRow extends StatelessWidget {
  const _HistoryRow({required this.instance});

  final ObligationInstance instance;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations localizations = AppLocalizations.of(context);
    final AppPalette palette = context.palette;
    final ThemeData theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.lg,
        vertical: AppSpacing.md,
      ),
      child: Row(
        children: <Widget>[
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Text(
                  context.formatting.dates.monthYear(instance.dueAt),
                  style: theme.textTheme.bodyMedium,
                ),
                const SizedBox(height: 2),
                Text(
                  instance.occurrence.paidAt != null
                      ? localizations.detailClosedOn(
                          context.formatting.date(instance.occurrence.paidAt!),
                        )
                      : context.formatting.relativeDue(
                          instance.dueAt,
                          DateTime.now(),
                        ),
                  style: theme.textTheme.bodySmall,
                ),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              MoneyText(
                instance.money,
                style: theme.textTheme.labelLarge,
                color: instance.occurrence.status == ObligationStatus.paid
                    ? palette.settled
                    : palette.textPrimary,
              ),
              const SizedBox(height: 4),
              instance.occurrence.status.chip(
                context,
                localizations,
                dense: true,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
