import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../l10n/enum_labels.dart';
import '../../l10n/generated/app_localizations.dart';
import '../money/currency.dart';
import '../money/currency_search.dart';
import '../theme/app_icons.dart';
import '../theme/app_palette.dart';
import '../theme/app_spacing.dart';
import 'directional_field.dart';

/// Every currency's name in both languages: a person with the app in Arabic may
/// still type "kuwait", and the other way round.
final List<AppLocalizations> _searchLanguages = <AppLocalizations>[
  lookupAppLocalizations(const Locale('ar')),
  lookupAppLocalizations(const Locale('en')),
];

/// The list of currencies, with search. The one place a currency is chosen from.
///
/// The ones the person is likely to want come first — where the phone is, what
/// is chosen now, what the ledger already holds — then the Arab world, then the
/// rest. Pops with the currency tapped.
class CurrencyPickerSheet extends StatefulWidget {
  const CurrencyPickerSheet({
    required this.title,
    required this.value,
    this.suggested,
    this.inUse = const <AppCurrency>[],
    super.key,
  });

  final String title;
  final AppCurrency value;

  /// The currency of the place the phone is in, when there is one.
  final AppCurrency? suggested;

  /// The currencies the ledger already has records in.
  final List<AppCurrency> inUse;

  @override
  State<CurrencyPickerSheet> createState() => _CurrencyPickerSheetState();
}

class _CurrencyPickerSheetState extends State<CurrencyPickerSheet> {
  final TextEditingController _search = TextEditingController();

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  /// Headings (a [String]) and currencies, in the order they are drawn.
  List<Object> _rows(AppLocalizations localizations) {
    final List<AppCurrency> near = <AppCurrency>{
      if (widget.suggested != null) widget.suggested!,
      widget.value,
      ...widget.inUse,
    }.toList();
    final List<AppCurrency> arab = <AppCurrency>[
      for (final AppCurrency c in arabCurrencies)
        if (!near.contains(c)) c,
    ];
    final List<AppCurrency> others = <AppCurrency>[
      for (final AppCurrency c in AppCurrency.values)
        if (!near.contains(c) && !arabCurrencies.contains(c)) c,
    ];
    if (_search.text.trim().isNotEmpty) {
      return searchCurrencies(
        _search.text,
        among: <AppCurrency>[...near, ...arab, ...others],
        namesOf: (AppCurrency currency) => <String>[
          for (final AppLocalizations l in _searchLanguages) currency.label(l),
        ],
      );
    }
    return <Object>[
      localizations.currencySectionNear,
      ...near,
      if (arab.isNotEmpty) ...<Object>[
        localizations.currencySectionArab,
        ...arab,
      ],
      if (others.isNotEmpty) ...<Object>[
        localizations.currencySectionOther,
        ...others,
      ],
    ];
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations localizations = AppLocalizations.of(context);
    final AppPalette palette = context.palette;
    final ThemeData theme = Theme.of(context);
    final MediaQueryData media = MediaQuery.of(context);
    final double keyboard = media.viewInsets.bottom;
    final List<Object> rows = _rows(localizations);

    return Padding(
      padding: EdgeInsets.only(bottom: keyboard),
      child: SafeArea(
        top: false,
        child: SizedBox(
          // A fixed height, so the sheet does not jump as a search narrows it;
          // less when the keyboard is up, so the field stays on screen and the
          // drag handle above it stays clear of the status bar.
          height: math.min(
            media.size.height * 0.85,
            media.size.height -
                keyboard -
                View.of(context).viewPadding.top /
                    View.of(context).devicePixelRatio -
                kMinInteractiveDimension -
                AppSpacing.sm,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.xl,
                  AppSpacing.sm,
                  AppSpacing.xl,
                  AppSpacing.md,
                ),
                child: Text(widget.title, style: theme.textTheme.titleMedium),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl),
                child: DirectionalField(
                  controller: _search,
                  builder: (BuildContext context, FieldLayout field) =>
                      TextField(
                    controller: field.controller,
                    textDirection: field.direction,
                    textAlign: field.align,
                    onTap: field.onTap,
                    onChanged: (_) => setState(() {}),
                    textInputAction: TextInputAction.search,
                    autocorrect: false,
                    decoration: InputDecoration(
                      hintText: localizations.currencySearchHint,
                      prefixIcon: const Icon(AppIcons.searchFilled, size: 20),
                      suffixIcon: _search.text.isEmpty
                          ? null
                          : IconButton(
                              tooltip: localizations.actionClear,
                              icon: const Icon(AppIcons.close, size: 18),
                              onPressed: () => setState(_search.clear),
                            ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              Expanded(
                child: rows.isEmpty
                    ? _nothingFound(localizations, theme, palette)
                    : ListView.builder(
                        padding: const EdgeInsets.only(bottom: AppSpacing.lg),
                        itemCount: rows.length,
                        itemBuilder: (BuildContext context, int index) {
                          final Object row = rows[index];
                          return row is AppCurrency
                              ? _option(row, localizations, theme, palette)
                              : _heading(row as String, theme, palette);
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _heading(String text, ThemeData theme, AppPalette palette) => Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.xl,
          AppSpacing.md,
          AppSpacing.xl,
          AppSpacing.xs,
        ),
        child: Semantics(
          header: true,
          child: Text(
            text,
            style: theme.textTheme.labelMedium?.copyWith(
              color: palette.textSecondary,
            ),
          ),
        ),
      );

  Widget _option(
    AppCurrency currency,
    AppLocalizations localizations,
    ThemeData theme,
    AppPalette palette,
  ) {
    final bool selected = currency == widget.value;
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl),
      selected: selected,
      title: Text(
        currency.label(localizations),
        style: theme.textTheme.bodyLarge?.copyWith(
          color: selected ? palette.brand : palette.textPrimary,
          fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
        ),
      ),
      subtitle: Text(
        currency == widget.suggested
            ? '${currency.codeAndSymbol} · '
                '${localizations.currencySuggestedForRegion}'
            : currency.codeAndSymbol,
        style: theme.textTheme.bodySmall?.copyWith(
          color: palette.textSecondary,
        ),
      ),
      trailing: selected
          ? Icon(AppIcons.check, color: palette.brand, size: 20)
          : null,
      onTap: () => Navigator.of(context).pop(currency),
    );
  }

  Widget _nothingFound(
    AppLocalizations localizations,
    ThemeData theme,
    AppPalette palette,
  ) =>
      // Scrolls: with the keyboard up and large text there is little room left.
      SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Column(
          children: <Widget>[
            Icon(AppIcons.searchOff, size: 32, color: palette.textTertiary),
            const SizedBox(height: AppSpacing.md),
            Text(
              localizations.currencySearchEmpty,
              textAlign: TextAlign.center,
              style: theme.textTheme.titleSmall,
            ),
            const SizedBox(height: AppSpacing.sm),
            TextButton(
              onPressed: () => setState(_search.clear),
              child: Text(localizations.actionClear),
            ),
          ],
        ),
      );
}
