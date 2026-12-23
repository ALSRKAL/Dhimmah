import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../domain/enums/recurrence.dart';
import '../../l10n/enum_labels.dart';
import '../../l10n/generated/app_localizations.dart';
import '../formatting/app_formatting.dart';
import '../money/currency.dart';
import '../theme/app_icons.dart';
import '../theme/app_palette.dart';
import '../theme/app_spacing.dart';
import '../utils/money_input.dart';
import 'currency_picker_sheet.dart';
import 'directional_field.dart';
import 'keyboard_insets.dart';

/// A labelled text field with consistent spacing and error presentation.
class AppTextField extends StatelessWidget {
  const AppTextField({
    required this.label,
    this.controller,
    this.hint,
    this.errorText,
    this.helperText,
    this.prefixIcon,
    this.suffix,
    this.keyboardType,
    this.textInputAction,
    this.maxLines = 1,
    this.maxLength,
    this.obscureText = false,
    this.autofocus = false,
    this.enabled = true,
    this.textCapitalization = TextCapitalization.sentences,
    this.onChanged,
    this.onSubmitted,
    this.validator,
    this.focusNode,
    this.formatters,
    super.key,
  });

  final String label;
  final TextEditingController? controller;
  final String? hint;
  final String? errorText;
  final String? helperText;
  final IconData? prefixIcon;
  final Widget? suffix;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final int maxLines;
  final int? maxLength;
  final bool obscureText;
  final bool autofocus;
  final bool enabled;
  final TextCapitalization textCapitalization;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final String? Function(String?)? validator;
  final FocusNode? focusNode;
  final List<TextInputFormatter>? formatters;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        FieldLabel(label),
        // The text's own direction, and a caret that stays where it is put.
        DirectionalField(
          controller: controller,
          builder: (BuildContext context, FieldLayout field) => TextFormField(
            controller: field.controller,
            textDirection: field.direction,
            textAlign: field.align,
            onTap: field.onTap,
            focusNode: focusNode,
            enabled: enabled,
            autofocus: autofocus,
            keyboardType: keyboardType,
            textInputAction: textInputAction,
            maxLines: obscureText ? 1 : maxLines,
            minLines: maxLines > 1 ? 2 : null,
            obscureText: obscureText,
            maxLength: maxLength,
            textCapitalization: textCapitalization,
            onChanged: onChanged,
            onFieldSubmitted: onSubmitted,
            validator: validator,
            inputFormatters: formatters,
            decoration: InputDecoration(
              hintText: hint,
              errorText: errorText,
              helperText: helperText,
              counterText: '',
              prefixIcon:
                  prefixIcon == null ? null : Icon(prefixIcon, size: 20),
              suffixIcon: suffix,
            ),
          ),
        ),
      ],
    );
  }
}

/// The small label that sits above every field.
class FieldLabel extends StatelessWidget {
  const FieldLabel(this.label, {this.trailing, super.key});

  final String label;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm, top: AppSpacing.xs),
      child: Row(
        children: <Widget>[
          Expanded(
            child: Text(
              label,
              style: theme.textTheme.labelLarge?.copyWith(
                color: context.palette.textSecondary,
              ),
            ),
          ),
          ?trailing,
        ],
      ),
    );
  }
}

/// The amount input.
///
/// Amounts are typed the way people write them — with a decimal separator, in
/// either numbering system — and converted to integer minor units on the way out.
/// Nothing here ever produces a `double` that could round a balance wrong.
class AmountField extends StatefulWidget {
  const AmountField({
    required this.label,
    required this.currency,
    required this.onChanged,
    this.initialMinor,
    this.controller,
    this.autofocus = false,
    this.errorText,
    this.enabled = true,
    this.focusNode,
    this.onRejected,
    this.onCurrencyTap,
    super.key,
  });

  /// When set, the currency code at the end of the field is the control that
  /// changes it. A form used to show the currency twice — a symbol inside
  /// this field and a separate "Currency" field under it.
  final VoidCallback? onCurrencyTap;

  final String label;
  final AppCurrency currency;
  final ValueChanged<int> onChanged;
  final int? initialMinor;
  final TextEditingController? controller;
  final bool autofocus;
  final String? errorText;
  final bool enabled;

  /// Taken when a save has to send the caret to this field.
  final FocusNode? focusNode;

  /// Called when what is typed cannot be turned into money at all.
  ///
  /// The last accepted figure is *not* kept as the answer: doing so lets a form
  /// save a number that is not the one on screen. A caller uses this to drop the
  /// value it was last given, so its own validation refuses the save.
  final VoidCallback? onRejected;

  @override
  State<AmountField> createState() => _AmountFieldState();
}

class _AmountFieldState extends State<AmountField> {
  late final TextEditingController _controller;
  late final bool _ownsController;
  late final FocusNode _focus;
  late final bool _ownsFocus;

  /// The keyboard's "Done" bar, drawn over the keyboard on iOS.
  ///
  /// iOS's decimal keypad has no return key at all, so the only way out of the
  /// field is to tap elsewhere. Android's has one, which is why the bar is not
  /// drawn there: it would be a second way to do what the keyboard already
  /// offers.
  static const double _doneBarHeight = 44;

  final OverlayPortalController _doneBar = OverlayPortalController();
  KeyboardInsetsState? _insets;

  String? _error;

  /// Whether what is typed is currently past what the parser will accept.
  bool _rejected = false;

  /// Whether what is typed has a fraction the currency has no place for.
  bool _tooPrecise = false;

  @override
  void initState() {
    super.initState();
    _ownsController = widget.controller == null;
    _controller = widget.controller ??
        TextEditingController(
          text: widget.initialMinor == null
              ? ''
              : formatMinorForInput(widget.initialMinor!, widget.currency),
        );
    _controller.addListener(_handleChange);
    _ownsFocus = widget.focusNode == null;
    _focus = widget.focusNode ?? FocusNode();
    _focus.addListener(_handleFocusChange);
  }

  /// Reads the same text again when the currency under it changes.
  ///
  /// The caller holds minor units, and the same text is a different number of
  /// them in a currency with other decimals: `10.00` is 1000 cents and 10000
  /// fils. Without this the form would save a tenth of what is on screen.
  @override
  void didUpdateWidget(AmountField oldWidget) {
    super.didUpdateWidget(oldWidget);
    final AppCurrency from = oldWidget.currency;
    final AppCurrency to = widget.currency;
    if (from.decimals == to.decimals && from.maxMajor == to.maxMajor) return;
    // After the frame: the answer goes to the form through a callback that
    // rebuilds it, which it may not do while it is being built.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || widget.currency != to) return;
      final String? text =
          amountTextForCurrency(_controller.text, from: from, to: to);
      if (text != null && text != _controller.text) {
        _controller.text = text; // Its listener reads it.
      } else {
        _handleChange(cannotHold: text == null);
      }
    });
  }

  /// Shows the bar while the field has the keyboard, and takes it away after.
  void _handleFocusChange() {
    if (!mounted) return;
    final bool ios = Theme.of(context).platform == TargetPlatform.iOS;
    if (ios && _focus.hasFocus) {
      if (!_doneBar.isShowing) _doneBar.show();
      _insets?.raise(this, _doneBarHeight);
    } else {
      _hideDoneBar();
    }
    setState(() {});
  }

  void _hideDoneBar() {
    if (_doneBar.isShowing) _doneBar.hide();
    _insets?.lower(this);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _insets = KeyboardInsets.maybeOf(context);
  }

  /// [cannotHold]: the text came from a currency with more decimals and has a
  /// fraction this one would drop, so it is refused rather than cut.
  void _handleChange({bool cannotHold = false}) {
    final String typed = _controller.text.trim();
    final int? minor = typed.isEmpty || cannotHold
        ? null
        : parseAmountToMinor(typed, widget.currency);
    final bool usable = minor != null && minor > 0;
    // Something is on screen the parser will not accept — past the ceiling, or
    // malformed. Silently keeping the last good value would store a different
    // number from the one on screen, so the field says so and tells the caller to
    // stop trusting the value it was last handed.
    final bool rejected = typed.isNotEmpty && !usable;
    final bool tooPrecise = rejected &&
        (cannotHold ||
            (widget.currency.decimals == 0 && fractionDigitsIn(typed) > 0));
    if (rejected != _rejected || tooPrecise != _tooPrecise) {
      setState(() {
        _rejected = rejected;
        _tooPrecise = tooPrecise;
        _error = rejected
            ? AppLocalizations.of(context).validationAmountTooLarge
            : null;
      });
    }
    if (usable) {
      if (_error != null) setState(() => _error = null);
      widget.onChanged(minor);
    } else if (rejected) {
      widget.onRejected?.call();
    }
  }

  @override
  void dispose() {
    _controller.removeListener(_handleChange);
    if (_ownsController) _controller.dispose();
    _focus.removeListener(_handleFocusChange);
    if (_ownsFocus) _focus.dispose();
    _hideDoneBar();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final AppPalette palette = context.palette;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        FieldLabel(widget.label),
        // An amount is written left to right in both languages. It used to
        // take the app's direction, so in Arabic tapping the field beside the
        // digits put the caret before the first one.
        // The portal draws nothing until the field is focused on iOS; on
        // Android the keyboard already has a return key.
        OverlayPortal(
          controller: _doneBar,
          overlayChildBuilder: _doneBarOverlay,
          child: DirectionalField(
            controller: _controller,
            direction: TextDirection.ltr,
            builder: (BuildContext context, FieldLayout field) => TextFormField(
              controller: field.controller,
              textDirection: field.direction,
              textAlign: field.align,
              onTap: field.onTap,
              focusNode: _focus,
            enabled: widget.enabled,
            autofocus: widget.autofocus,
            keyboardType:
                const TextInputType.numberWithOptions(decimal: true),
            textInputAction: TextInputAction.next,
            style: theme.textTheme.headlineSmall,
            inputFormatters: <TextInputFormatter>[
              // Includes Arabic-Indic (٠-٩) and extended Arabic-Indic (۰-۹)
              // digits: the parser normalises them, and an Arabic keyboard
              // types them by default, so filtering them out here meant the
              // field silently deleted every character a user on that keyboard
              // typed.
              FilteringTextInputFormatter.allow(
                RegExp(r'[0-9\u0660-\u0669\u06F0-\u06F9.,\u066B\u066C\s]'),
              ),
              LengthLimitingTextInputFormatter(20),
              if (_commaIsPoint(context)) const DecimalCommaFormatter(),
            ],
            decoration: InputDecoration(
              hintText: '0',
              // A hint, drawn as one: a dark "0" read as a value already
              // entered.
              hintStyle: theme.textTheme.headlineSmall?.copyWith(
                color: palette.textTertiary,
              ),
              errorText: _tooPrecise
                  ? AppLocalizations.of(context)
                      .validationAmountDecimals(widget.currency.decimals)
                  : widget.errorText ?? _error,
              // The symbol sits inline before the digits rather than in the
              // icon slot, so the amount reads as one phrase: "₹ 12,000".
              prefix: Padding(
                padding: const EdgeInsetsDirectional.only(end: AppSpacing.sm),
                child: Text(
                  widget.currency.symbolFor(isDefaultCurrency: true),
                  style: theme.textTheme.titleLarge?.copyWith(
                    color: palette.textSecondary,
                  ),
                ),
              ),
              suffixIcon: widget.onCurrencyTap != null
                  ? Padding(
                      padding: const EdgeInsetsDirectional.only(
                        end: AppSpacing.xs,
                      ),
                      child: TextButton.icon(
                        onPressed: widget.enabled ? widget.onCurrencyTap : null,
                        iconAlignment: IconAlignment.end,
                        icon: const Icon(AppIcons.expandMore, size: 18),
                        label: Text(
                          widget.currency.code,
                          semanticsLabel:
                              '${AppLocalizations.of(context).fieldCurrency}: '
                              '${widget.currency.code}',
                        ),
                      ),
                    )
                  // A plain label, not a button, where the currency is chosen
                  // somewhere else: a control that only explains itself is a
                  // false affordance.
                  : Padding(
                padding: const EdgeInsetsDirectional.only(end: AppSpacing.lg),
                child: Align(
                  widthFactor: 1,
                  child: Text(
                    widget.currency.code,
                    style: theme.textTheme.labelLarge?.copyWith(
                      color: palette.textTertiary,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
        ),
      ],
    );
  }

  /// Whether the keyboard's comma key is its decimal point.
  ///
  /// An iPhone's keypad has a single separator key, the region's decimal
  /// point, so a comma typed there is never a thousands mark. Elsewhere the
  /// phone's region says.
  bool _commaIsPoint(BuildContext context) {
    final bool iPhone = Theme.of(context).platform == TargetPlatform.iOS &&
        MediaQuery.sizeOf(context).shortestSide < 600;
    return iPhone ||
        View.of(context).platformDispatcher.locales.take(1).any(
              (Locale locale) =>
                  writesDecimalComma(locale.languageCode, locale.countryCode),
            );
  }

  /// The bar that sits above iOS's decimal keypad.
  ///
  /// iOS draws a number pad with no return key, so a field whose only input is
  /// digits had no way to dismiss the keyboard except tapping somewhere else.
  /// The bar is the keyboard's own missing key: one button, at the trailing
  /// edge, that leaves the field. It is positioned against the keyboard's top
  /// inset, so it stays above the keys as they animate in.
  Widget _doneBarOverlay(BuildContext context) {
    final AppPalette palette = context.palette;
    return Positioned(
      left: 0,
      right: 0,
      // The bar is itself counted in the keyboard's height, so what is under it
      // makes room for it too.
      bottom: math.max(
        0,
        MediaQuery.viewInsetsOf(context).bottom -
            (_insets == null ? 0 : _doneBarHeight),
      ),
      child: Material(
        color: palette.surface,
        child: Container(
          height: _doneBarHeight,
          padding: const EdgeInsetsDirectional.only(end: AppSpacing.sm),
          decoration: BoxDecoration(
            border: Border(top: BorderSide(color: palette.border)),
          ),
          alignment: AlignmentDirectional.centerEnd,
          child: TextButton(
            onPressed: () {
              _focus.unfocus();
              _hideDoneBar();
            },
            child: Text(AppLocalizations.of(context).actionDone),
          ),
        ),
      ),
    );
  }
}

/// A read-only field that opens a date picker.
class DateField extends StatelessWidget {
  const DateField({
    required this.label,
    required this.value,
    required this.onChanged,
    this.firstDate,
    this.lastDate,
    this.placeholder,
    this.clearable = false,
    this.errorText,
    this.icon = AppIcons.calendarToday,
    this.enabled = true,
    super.key,
  });

  final String label;
  final DateTime? value;
  final ValueChanged<DateTime?> onChanged;
  final DateTime? firstDate;
  final DateTime? lastDate;
  final String? placeholder;
  final bool clearable;
  final String? errorText;
  final IconData icon;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final AppPalette palette = context.palette;
    final ThemeData theme = Theme.of(context);
    final AppLocalizations localizations = AppLocalizations.of(context);
    final bool hasValue = value != null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        FieldLabel(label),
        InkWell(
          borderRadius: AppRadius.rMd,
          onTap: enabled ? () => _pick(context) : null,
          child: InputDecorator(
            decoration: InputDecoration(
              errorText: errorText,
              prefixIcon: Icon(icon, size: 20),
              suffixIcon: clearable && hasValue
                  ? IconButton(
                      tooltip: localizations.actionClear,
                      icon: const Icon(AppIcons.close, size: 18),
                      onPressed: () => onChanged(null),
                    )
                  : null,
            ),
            child: Text(
              hasValue
                  ? context.formatting.date(value!)
                  : (placeholder ?? localizations.chooseOption),
              style: theme.textTheme.bodyLarge?.copyWith(
                color: hasValue ? palette.textPrimary : palette.textTertiary,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Future<void> _pick(BuildContext context) async {
    final DateTime now = DateTime.now();
    final DateTime first = firstDate ?? DateTime(now.year - 30);
    final DateTime last = lastDate ?? DateTime(now.year + 30);
    final DateTime initial = value ?? now;
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: initial.isBefore(first)
          ? first
          : (initial.isAfter(last) ? last : initial),
      firstDate: first,
      lastDate: last,
    );
    if (picked != null && context.mounted) onChanged(picked);
  }
}

class OptionField<T> extends StatelessWidget {
  const OptionField({
    required this.label,
    required this.value,
    required this.options,
    required this.labelOf,
    required this.onChanged,
    this.iconOf,
    this.subtitleOf,
    this.title,
    this.icon = AppIcons.tune,
    this.errorText,
    this.picker,
    super.key,
  });

  final String label;
  final T value;
  final List<T> options;

  /// Opens a list of its own instead of the plain one, for options that need
  /// more than a label.
  final Future<T?> Function(BuildContext context)? picker;
  final String Function(T option) labelOf;
  final IconData Function(T option)? iconOf;

  /// A second line for an option in the sheet, or null for one that needs none.
  final String? Function(T option)? subtitleOf;
  final ValueChanged<T> onChanged;
  final String? title;
  final IconData icon;
  final String? errorText;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        FieldLabel(label),
        InkWell(
          borderRadius: AppRadius.rMd,
          onTap: () => _pick(context),
          child: InputDecorator(
            decoration: InputDecoration(
              errorText: errorText,
              prefixIcon: Icon(icon, size: 20),
              suffixIcon: const Icon(AppIcons.expandMore, size: 20),
            ),
            child: Text(labelOf(value), style: theme.textTheme.bodyLarge),
          ),
        ),
      ],
    );
  }

  Future<void> _pick(BuildContext context) async {
    final T? picked = picker != null
        ? await picker!(context)
        : await showModalBottomSheet<T>(
            context: context,
            isScrollControlled: true,
            builder: (BuildContext sheetContext) => OptionSheet<T>(
              title: title ?? label,
              value: value,
              options: options,
              labelOf: labelOf,
              iconOf: iconOf,
              subtitleOf: subtitleOf,
            ),
          );
    if (picked != null && picked != value && context.mounted) onChanged(picked);
  }
}

/// Opens the currency list. Returns the pick, or null when the sheet is
/// dismissed or the same currency is chosen.
///
/// [suggested] is the currency of the place the phone is in, and [inUse] the
/// ones the ledger already holds: both are offered before the rest.
Future<AppCurrency?> pickCurrency(
  BuildContext context, {
  required AppCurrency value,
  AppCurrency? suggested,
  List<AppCurrency> inUse = const <AppCurrency>[],
  String? title,
}) async {
  final AppLocalizations localizations = AppLocalizations.of(context);
  // The keyboard is put away first: the sheet's route gives focus back to the
  // amount when it closes, and the keyboard came back up over the form.
  FocusScope.of(context).unfocus();
  final AppCurrency? picked = await showModalBottomSheet<AppCurrency>(
    context: context,
    isScrollControlled: true,
    builder: (BuildContext sheetContext) => CurrencyPickerSheet(
      title: title ?? localizations.fieldCurrency,
      value: value,
      suggested: suggested,
      inUse: inUse,
    ),
  );
  if (context.mounted) await dropFocusAfterSheet(context);
  return picked == value ? null : picked;
}

/// Puts the keyboard away once a sheet opened from a form has closed.
///
/// Unfocusing before the sheet is not enough: when the sheet's route goes, the
/// page under it becomes current again and, on its next frame, gives focus
/// back to the field that last had it — so the number pad came straight back
/// up over the form. This waits out that frame and then lets go.
Future<void> dropFocusAfterSheet(BuildContext context) async {
  await WidgetsBinding.instance.endOfFrame;
  await WidgetsBinding.instance.endOfFrame;
  if (context.mounted) FocusScope.of(context).unfocus();
}

/// The currency of a record.
///
/// [suggested] — the currency of the place the phone is in, when there is one
/// — comes first in the list and says so, as it does wherever a currency is
/// picked. It is only offered: [value] is what the record has.
class CurrencyField extends StatelessWidget {
  const CurrencyField({
    required this.value,
    required this.onChanged,
    this.suggested,
    this.inUse = const <AppCurrency>[],
    super.key,
  });

  final AppCurrency value;
  final AppCurrency? suggested;
  final List<AppCurrency> inUse;
  final ValueChanged<AppCurrency> onChanged;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations localizations = AppLocalizations.of(context);
    return OptionField<AppCurrency>(
      label: localizations.fieldCurrency,
      value: value,
      options: AppCurrency.values,
      labelOf: (AppCurrency currency) => currency.codeAndSymbol,
      icon: AppIcons.payments,
      picker: (BuildContext context) => pickCurrency(
        context,
        value: value,
        suggested: suggested,
        inUse: inUse,
      ),
      onChanged: onChanged,
    );
  }
}

/// The list inside an [OptionField]'s sheet. Also used directly by pickers that
/// need to show more than a label.
class OptionSheet<T> extends StatelessWidget {
  const OptionSheet({
    required this.title,
    required this.value,
    required this.options,
    required this.labelOf,
    this.iconOf,
    this.subtitleOf,
    super.key,
  });

  final String title;
  final T value;
  final List<T> options;
  final String Function(T option) labelOf;
  final IconData Function(T option)? iconOf;
  /// A second line for an option, or null for an option that needs none.
  final String? Function(T option)? subtitleOf;

  @override
  Widget build(BuildContext context) {
    final AppPalette palette = context.palette;
    final ThemeData theme = Theme.of(context);
    final double maxHeight = MediaQuery.sizeOf(context).height * 0.7;

    return SafeArea(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: maxHeight),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.xl,
                AppSpacing.sm,
                AppSpacing.xl,
                AppSpacing.md,
              ),
              child: Text(title, style: theme.textTheme.titleMedium),
            ),
            Flexible(
              child: ListView.builder(
                shrinkWrap: true,
                padding: const EdgeInsets.only(bottom: AppSpacing.lg),
                itemCount: options.length,
                itemBuilder: (BuildContext context, int index) {
                  final T option = options[index];
                  final bool selected = option == value;
                  final String? subtitle = subtitleOf?.call(option);
                  return ListTile(
                    leading: iconOf == null
                        ? null
                        : Icon(
                            iconOf!(option),
                            color: selected ? palette.brand : palette.textSecondary,
                          ),
                    title: Text(
                      labelOf(option),
                      style: theme.textTheme.bodyLarge?.copyWith(
                        color: selected ? palette.brand : palette.textPrimary,
                        fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
                      ),
                    ),
                    subtitle: subtitle == null ? null : Text(subtitle),
                    trailing: selected
                        ? Icon(AppIcons.check, color: palette.brand, size: 20)
                        : null,
                    onTap: () => Navigator.of(context).pop(option),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// A two-or-more option toggle that stays readable at small widths.
class SegmentedField<T> extends StatelessWidget {
  const SegmentedField({
    required this.label,
    required this.value,
    required this.options,
    required this.labelOf,
    required this.onChanged,
    this.iconOf,
    super.key,
  });

  final String? label;
  final T value;
  final List<T> options;
  final String Function(T option) labelOf;
  final IconData Function(T option)? iconOf;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) {
    final bool tall = MediaQuery.textScalerOf(context).scale(1) > 1.3;
    final AppPalette palette = context.palette;
    // A segmented button fixes its own height, so at 2.0 a two-line option is
    // drawn past its edge. Stacked full-width choices let the label decide the
    // height, and there are at most a handful of options.
    final Widget control = tall
        ? Column(
            children: <Widget>[
              for (int index = 0; index < options.length; index++) ...<Widget>[
                if (index > 0) const SizedBox(height: AppSpacing.sm),
                _TallSegment(
                  selected: options[index] == value,
                  label: labelOf(options[index]),
                  icon: iconOf?.call(options[index]),
                  onTap: () => onChanged(options[index]),
                  palette: palette,
                ),
              ],
            ],
          )
        : SizedBox(
            width: double.infinity,
            child: SegmentedButton<T>(
              segments: <ButtonSegment<T>>[
                for (final T option in options)
                  ButtonSegment<T>(
                    value: option,
                    label: Text(labelOf(option)),
                    icon:
                        iconOf == null ? null : Icon(iconOf!(option), size: 18),
                  ),
              ],
              selected: <T>{value},
              showSelectedIcon: false,
              onSelectionChanged: (Set<T> selection) {
                if (selection.isNotEmpty) onChanged(selection.first);
              },
            ),
          );
    if (label == null) return control;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        FieldLabel(label!),
        control,
      ],
    );
  }
}

/// One option of a [SegmentedField] when the text is too large for a joined
/// segmented control. Full width, so its label can take the height it needs.
class _TallSegment extends StatelessWidget {
  const _TallSegment({
    required this.selected,
    required this.label,
    required this.icon,
    required this.onTap,
    required this.palette,
  });

  final bool selected;
  final String label;
  final IconData? icon;
  final VoidCallback onTap;
  final AppPalette palette;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: OutlinedButton(
        onPressed: onTap,
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(0, 52),
          alignment: AlignmentDirectional.centerStart,
          backgroundColor:
              selected ? palette.brandContainer : palette.surface,
          foregroundColor:
              selected ? palette.onBrandContainer : palette.textPrimary,
          side: BorderSide(
            color: selected ? palette.brand : palette.borderStrong,
          ),
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: AppSpacing.sm,
          ),
        ),
        child: Row(
          children: <Widget>[
            if (icon != null) ...<Widget>[
              Icon(icon, size: 20),
              const SizedBox(width: AppSpacing.sm),
            ],
            Flexible(child: Text(label, textAlign: TextAlign.start)),
          ],
        ),
      ),
    );
  }
}

/// Multi-select for reminder lead times.
///
/// Rendered as a wrap of filter chips so the whole set is visible at once — the
/// spec allows more than one reminder on a record, and a multi-select menu would
/// hide that.
class ReminderLeadsField extends StatelessWidget {
  const ReminderLeadsField({
    required this.label,
    required this.selected,
    required this.onChanged,
    this.unavailableReason,
    super.key,
  });

  final String label;
  final List<ReminderLead> selected;
  final ValueChanged<List<ReminderLead>> onChanged;

  /// Why a chosen reminder will not reach the phone, when that is the case.
  ///
  /// "A reminder is set" and "a reminder will arrive" are different statements,
  /// and a form that offers the first while the second is impossible misleads by
  /// omission. The reason is stated here, where the choice is made.
  final String? unavailableReason;

  static const List<ReminderLead> _choices = <ReminderLead>[
    ReminderLead.onDueDate,
    ReminderLead.oneDayBefore,
    ReminderLead.twoDaysBefore,
    ReminderLead.threeDaysBefore,
    ReminderLead.oneWeekBefore,
    ReminderLead.twoWeeksBefore,
  ];

  @override
  Widget build(BuildContext context) {
    final AppLocalizations localizations = AppLocalizations.of(context);
    final AppPalette palette = context.palette;
    final ThemeData theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        FieldLabel(label),
        Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.sm,
          children: <Widget>[
            for (final ReminderLead lead in _choices)
              FilterChip(
                label: Text(lead.label(localizations)),
                selected: selected.contains(lead),
                onSelected: (bool isSelected) {
                  final List<ReminderLead> next =
                      List<ReminderLead>.of(selected);
                  if (isSelected) {
                    next.add(lead);
                  } else {
                    next.remove(lead);
                  }
                  onChanged(ReminderLead.sorted(next));
                },
              ),
          ],
        ),
        if (unavailableReason != null && selected.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(top: AppSpacing.sm),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Icon(
                  AppIcons.notificationsOff,
                  size: 16,
                  color: palette.dueSoon,
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Text(
                    unavailableReason!,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: palette.dueSoon,
                    ),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
