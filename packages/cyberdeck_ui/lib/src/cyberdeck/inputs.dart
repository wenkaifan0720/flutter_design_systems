/// Cyberdeck's input controls beyond [CyberdeckTextField]:
/// [CyberdeckSearchField], [CyberdeckPasswordField], [CyberdeckInputGroup],
/// [CyberdeckOtpField], [CyberdeckNumberField], [CyberdeckSelect],
/// [CyberdeckCombobox], [CyberdeckTagInput], [CyberdeckFileUpload], and
/// [CyberdeckFormField].
library;

import 'dart:math' as math;

import 'package:material_ui/material_ui.dart'
    show InputDecoration, Material, MaterialType, TextField;
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import 'button.dart';
import 'cut.dart';
import 'label.dart';
import 'text_field.dart';
import 'theme.dart';

// The room between a field and the list it opens: a select's popover gap
// (RawPopoverPlacement.gap), which a combobox's and a tag input's lists keep
// too, so a list's edge never doubles the field's.
const double _listGap = 4;

/// A cut search input with a leading search glyph and an inline clear button
/// when text is entered. Reads [CyberdeckThemeData.textFieldStyle].
///
/// ```dart
/// CyberdeckSearchField(hintText: 'Search books', onChanged: (_) {})
/// ```
class CyberdeckSearchField extends StatefulWidget {
  /// A search field.
  const CyberdeckSearchField({
    super.key,
    this.controller,
    this.focusNode,
    this.labelText,
    this.hintText,
    this.onChanged,
    this.onSubmitted,
    this.enabled = true,
    this.autofocus = false,
    this.style,
  });

  /// Optional external editing controller.
  final TextEditingController? controller;

  /// Optional external focus node.
  final FocusNode? focusNode;

  /// Optional label above the field.
  final String? labelText;

  /// Placeholder text; defaults to localized search hint.
  final String? hintText;

  /// Called as the query changes.
  final ValueChanged<String>? onChanged;

  /// Called when the user submits.
  final ValueChanged<String>? onSubmitted;

  /// Whether input is enabled.
  final bool enabled;

  /// Whether to take focus immediately.
  final bool autofocus;

  /// Overrides, over [CyberdeckThemeData.textFieldStyle].
  final CyberdeckStyle? style;

  @override
  State<CyberdeckSearchField> createState() => _CyberdeckSearchFieldState();
}

class _CyberdeckSearchFieldState extends State<CyberdeckSearchField> {
  TextEditingController? _own;

  TextEditingController get _controller =>
      widget.controller ?? (_own ??= TextEditingController());

  @override
  void initState() {
    super.initState();
    _controller.addListener(_onText);
  }

  @override
  void didUpdateWidget(CyberdeckSearchField old) {
    super.didUpdateWidget(old);
    if (old.controller != widget.controller) {
      (old.controller ?? _own)?.removeListener(_onText);
      _controller.addListener(_onText);
    }
  }

  void _onText() => setState(() {});

  @override
  void dispose() {
    _controller.removeListener(_onText);
    _own?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = CyberdeckTheme.of(context).colors;
    final words = RawWidgetsLocalizations.of(context);
    return CyberdeckTextField(
      controller: _controller,
      focusNode: widget.focusNode,
      labelText: widget.labelText,
      hintText: widget.hintText ?? words.searchFieldLabel,
      enabled: widget.enabled,
      autofocus: widget.autofocus,
      textInputAction: TextInputAction.search,
      style: widget.style,
      leading: Icon(LucideIcons.search, size: 18, color: c.inkMuted),
      trailing: _controller.text.isNotEmpty && widget.enabled
          ? CyberdeckIconButton(
              icon: const Icon(LucideIcons.x),
              semanticLabel: words.clearButtonTooltip,
              onPressed: () {
                _controller.clear();
                widget.onChanged?.call('');
              },
            )
          : null,
      onChanged: widget.onChanged,
      onSubmitted: widget.onSubmitted,
    );
  }
}

/// A cut password field with a keyboard-accessible visibility toggle built on
/// ui_core's [RawPasswordReveal].
///
/// ```dart
/// CyberdeckPasswordField(labelText: 'Passphrase', onChanged: (_) {})
/// ```
class CyberdeckPasswordField extends StatelessWidget {
  /// A password field.
  const CyberdeckPasswordField({
    super.key,
    this.controller,
    this.revealController,
    this.focusNode,
    this.labelText,
    this.hintText,
    this.helperText,
    this.errorText,
    this.onChanged,
    this.onSubmitted,
    this.enabled = true,
    this.autofocus = false,
    this.style,
  });

  /// Text controller.
  final TextEditingController? controller;

  /// Optional reveal state controller.
  final RawPasswordController? revealController;

  /// Optional focus node.
  final FocusNode? focusNode;

  /// Field label.
  final String? labelText;

  /// Placeholder hint.
  final String? hintText;

  /// Optional helper copy.
  final String? helperText;

  /// Optional validation error message.
  final String? errorText;

  /// Called when text changes.
  final ValueChanged<String>? onChanged;

  /// Called when submitted.
  final ValueChanged<String>? onSubmitted;

  /// Whether input is enabled.
  final bool enabled;

  /// Whether to take focus immediately.
  final bool autofocus;

  /// Overrides, over [CyberdeckThemeData.textFieldStyle].
  final CyberdeckStyle? style;

  @override
  Widget build(BuildContext context) => RawPasswordReveal(
    controller: revealController,
    focusNode: focusNode,
    builder: (context, details) => CyberdeckTextField(
      controller: controller,
      focusNode: focusNode,
      labelText: labelText,
      hintText: hintText,
      helperText: helperText,
      errorText: errorText,
      obscureText: details.obscured,
      enabled: enabled,
      autofocus: autofocus,
      style: style,
      trailing: CyberdeckIconButton(
        icon: Icon(details.obscured ? LucideIcons.eye : LucideIcons.eyeOff),
        semanticLabel: details.toggleLabel,
        onPressed: enabled ? details.toggle : null,
      ),
      onChanged: onChanged,
      onSubmitted: onSubmitted,
    ),
  );
}

/// A cut input container with ruled prefix and suffix add-on bands built on
/// ui_core's [RawInputGroup].
///
/// ```dart
/// const CyberdeckInputGroup(prefix: Text('https://'), suffix: Text('.io'), hintText: 'domain')
/// ```
class CyberdeckInputGroup extends StatefulWidget {
  /// An input group wrapping a text entry between optional [prefix]/[suffix].
  const CyberdeckInputGroup({
    super.key,
    this.prefix,
    this.suffix,
    this.controller,
    this.focusNode,
    this.labelText,
    this.hintText,
    this.helperText,
    this.errorText,
    this.onChanged,
    this.enabled = true,
    this.style,
  });

  /// Optional leading add-on widget.
  final Widget? prefix;

  /// Optional trailing add-on widget.
  final Widget? suffix;

  /// Optional editing controller.
  final TextEditingController? controller;

  /// Optional focus node.
  final FocusNode? focusNode;

  /// Optional label above the group.
  final String? labelText;

  /// Hint text inside the input slot.
  final String? hintText;

  /// Optional helper copy.
  final String? helperText;

  /// Optional error message.
  final String? errorText;

  /// Called as the text changes.
  final ValueChanged<String>? onChanged;

  /// Whether input is enabled.
  final bool enabled;

  /// Overrides, over [CyberdeckThemeData.textFieldStyle].
  final CyberdeckStyle? style;

  @override
  State<CyberdeckInputGroup> createState() => _CyberdeckInputGroupState();
}

class _CyberdeckInputGroupState extends State<CyberdeckInputGroup> {
  FocusNode? _ownFocus;
  TextEditingController? _ownController;

  FocusNode get _focus => widget.focusNode ?? (_ownFocus ??= FocusNode());
  TextEditingController get _controller =>
      widget.controller ?? (_ownController ??= TextEditingController());

  @override
  void dispose() {
    _ownFocus?.dispose();
    _ownController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = CyberdeckTheme.of(context);
    final c = theme.colors;
    final isError = widget.errorText != null;
    final body = RawInputGroup(
      focusNode: _focus,
      enabled: widget.enabled,
      isError: isError,
      builder: (context, states, child) {
        final focused = states.contains(WidgetState.focused);
        final layered = RawStyleOf([
          widget.style,
          theme.textFieldStyle,
        ], states);
        final (:border, :defaultCut) = cyberdeckCut(
          theme,
          RawCorner.medium,
          corners: layered.corners,
          shape: layered.shape,
        );
        final edge = !widget.enabled
            ? c.rule
            : isError
            ? c.danger
            : focused
            ? c.line
            : c.edge;
        return CyberdeckPips(
          shown: focused,
          color: isError ? c.danger : c.focus,
          border: border,
          spec: CyberdeckPipSpec.cut(defaultCut),
          child: CyberdeckFace(
            fill: layered.fill ?? (widget.enabled ? c.well : c.disabled),
            edge: layered.edge ?? edge,
            width: theme.stroke * (focused || isError ? 1.5 : 1),
            foreground: widget.enabled ? c.ink : c.inkFaint,
            border: border,
            builder: (context, _) => IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (widget.prefix != null)
                    DecoratedBox(
                      decoration: BoxDecoration(
                        color: c.surface,
                        border: BorderDirectional(
                          end: BorderSide(color: c.rule),
                        ),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: CyberdeckSpacing.medium,
                        ),
                        child: Center(
                          child: DefaultTextStyle(
                            style: theme.textTheme.mono.copyWith(
                              color: c.inkMuted,
                            ),
                            child: widget.prefix!,
                          ),
                        ),
                      ),
                    ),
                  Expanded(child: child),
                  if (widget.suffix != null)
                    DecoratedBox(
                      decoration: BoxDecoration(
                        color: c.surface,
                        border: BorderDirectional(
                          start: BorderSide(color: c.rule),
                        ),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: CyberdeckSpacing.medium,
                        ),
                        child: Center(
                          child: DefaultTextStyle(
                            style: theme.textTheme.mono.copyWith(
                              color: c.inkMuted,
                            ),
                            child: widget.suffix!,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        );
      },
      child: RawTextEntryBox(
        minHeight: theme.controlHeight,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: CyberdeckSpacing.medium,
          ),
          child: Material(
            type: MaterialType.transparency,
            child: TextField(
              controller: _controller,
              focusNode: _focus,
              enabled: widget.enabled,
              onChanged: widget.onChanged,
              style: theme.textTheme.body.copyWith(
                color: widget.enabled ? c.ink : c.inkFaint,
              ),
              decoration: InputDecoration.collapsed(
                hintText: widget.hintText,
                hintStyle: theme.textTheme.body.copyWith(color: c.inkFaint),
              ),
            ),
          ),
        ),
      ),
    );
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (widget.labelText != null)
          CyberdeckFieldLabel(
            widget.labelText!,
            enabled: widget.enabled,
            isError: isError,
          ),
        body,
        if (widget.errorText != null || widget.helperText != null)
          CyberdeckFieldMessage(
            errorText: widget.errorText,
            helperText: widget.helperText,
          ),
      ],
    );
  }
}

/// A segmented one-time-passcode field built on ui_core's [RawOtpField] with
/// 45° cut mono slots and keyboard corner focus pips.
///
/// ```dart
/// CyberdeckOtpField(length: 6, onCompleted: (_) {})
/// ```
class CyberdeckOtpField extends StatelessWidget {
  /// An OTP code field with [length] cut cells.
  const CyberdeckOtpField({
    super.key,
    this.length = 6,
    this.controller,
    this.focusNode,
    this.onChanged,
    this.onCompleted,
    this.enabled = true,
    this.isError = false,
    this.obscureText = false,
    this.semanticLabel,
    this.style,
  });

  /// Number of character cells.
  final int length;

  /// Optional OTP controller.
  final RawOtpController? controller;

  /// Optional focus node.
  final FocusNode? focusNode;

  /// Called as digits are entered.
  final ValueChanged<String>? onChanged;

  /// Called when all cells are filled.
  final ValueChanged<String>? onCompleted;

  /// Whether input is enabled.
  final bool enabled;

  /// Marks all cells in the danger ink.
  final bool isError;

  /// Hides entered characters with bullets.
  final bool obscureText;

  /// What a screen reader calls the code's cells.
  ///
  /// Null: the reader's word for it ([RawWidgetsLocalizations.oneTimeCodeLabel]),
  /// in any of ui_core's languages; a string is shown as given.
  final String? semanticLabel;

  /// Overrides, over [CyberdeckThemeData.textFieldStyle].
  final CyberdeckStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = CyberdeckTheme.of(context);
    final c = theme.colors;
    return RawOtpField(
      length: length,
      controller: controller,
      focusNode: focusNode,
      onChanged: onChanged,
      onCompleted: onCompleted,
      enabled: enabled,
      isError: isError,
      obscureText: obscureText,
      semanticLabel: semanticLabel,
      layoutBuilder: (context, slots) => Wrap(
        spacing: CyberdeckSpacing.small,
        runSpacing: CyberdeckSpacing.small,
        children: slots,
      ),
      slotBuilder: (context, slot) {
        final layered = RawStyleOf(
          [style, theme.textFieldStyle],
          {
            if (slot.focused) WidgetState.focused,
            if (!slot.enabled) WidgetState.disabled,
            if (slot.isError) WidgetState.error,
          },
        );
        final (:border, :defaultCut) = cyberdeckCut(
          theme,
          RawCorner.small,
          corners: layered.corners,
          shape: layered.shape,
        );
        final edge = !slot.enabled
            ? c.rule
            : slot.isError
            ? c.danger
            : slot.active
            ? c.line
            : slot.filled
            ? c.fillEdge
            : c.edge;
        return CyberdeckPips(
          shown: slot.active && slot.focused,
          color: slot.isError ? c.danger : c.focus,
          border: border,
          spec: CyberdeckPipSpec.cut(defaultCut),
          child: CyberdeckFace(
            fill: layered.fill ?? (slot.enabled ? c.well : c.disabled),
            edge: layered.edge ?? edge,
            width: theme.stroke * (slot.active || slot.isError ? 1.5 : 1),
            foreground: slot.enabled ? c.ink : c.inkFaint,
            border: border,
            builder: (context, fg) => SizedBox(
              width: 44,
              height: 48,
              child: Center(
                child: Text(
                  slot.filled ? (slot.obscured ? '•' : slot.character) : '',
                  style: theme.textTheme.mono.copyWith(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: fg,
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

/// A numeric stepper input built on ui_core's [RawNumberField] with cut
/// decrement and increment buttons.
///
/// ```dart
/// CyberdeckNumberField(value: 24, min: 1, max: 100, onChanged: (_) {})
/// ```
class CyberdeckNumberField extends StatelessWidget {
  /// A number field with current [value] and [onChanged].
  const CyberdeckNumberField({
    super.key,
    required this.value,
    required this.onChanged,
    this.min,
    this.max,
    this.step = 1,
    this.fractionDigits,
    this.labelText,
    this.semanticLabel,
    this.style,
  });

  /// Current numeric value.
  final double? value;

  /// Called with the updated number; null disables the field.
  final ValueChanged<double?>? onChanged;

  /// Optional lower bound.
  final double? min;

  /// Optional upper bound.
  final double? max;

  /// Step delta per button press or arrow key.
  final double step;

  /// Decimal digits to display.
  final int? fractionDigits;

  /// Optional label above the stepper.
  final String? labelText;

  /// Screen-reader label.
  final String? semanticLabel;

  /// Overrides, over [CyberdeckThemeData.textFieldStyle].
  final CyberdeckStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = CyberdeckTheme.of(context);
    final c = theme.colors;
    final field = RawNumberField(
      value: value,
      onChanged: onChanged,
      min: min,
      max: max,
      step: step,
      fractionDigits: fractionDigits,
      semanticLabel: semanticLabel ?? labelText,
      layoutBuilder: (context, entry, dec, inc) => Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          dec,
          const SizedBox(width: CyberdeckSpacing.tight),
          SizedBox(width: 96, child: entry),
          const SizedBox(width: CyberdeckSpacing.tight),
          inc,
        ],
      ),
      buttonBuilder: (context, btn) {
        final off = btn.states.contains(WidgetState.disabled);
        final pressed = btn.states.contains(WidgetState.pressed);
        final focused = btn.states.contains(WidgetState.focused);
        final border = cyberdeckBorder(theme, RawCorner.small);
        return RawTapTargetPadding(
          child: CyberdeckPips(
            shown: focused,
            color: c.focus,
            border: border,
            spec: const CyberdeckPipSpec.cut(6),
            child: CyberdeckFace(
              fill: off
                  ? c.disabled
                  : pressed
                  ? c.fill
                  : c.surface,
              edge: off
                  ? c.rule
                  : pressed
                  ? c.fillEdge
                  : c.edge,
              foreground: off
                  ? c.inkFaint
                  : pressed
                  ? c.onFill
                  : c.ink,
              border: border,
              builder: (context, fg) => SizedBox(
                width: theme.controlHeight,
                height: theme.controlHeight,
                child: Icon(
                  btn.isIncrement ? LucideIcons.plus : LucideIcons.minus,
                  size: 16,
                  color: fg,
                ),
              ),
            ),
          ),
        );
      },
      fieldBuilder: (context, details) {
        final focused = details.states.contains(WidgetState.focused);
        final off = details.states.contains(WidgetState.disabled);
        final border = cyberdeckBorder(theme, RawCorner.small);
        return CyberdeckPips(
          shown: focused,
          color: c.focus,
          border: border,
          spec: const CyberdeckPipSpec.cut(6),
          child: CyberdeckFace(
            fill: off ? c.disabled : c.well,
            edge: off
                ? c.rule
                : focused
                ? c.line
                : c.edge,
            width: theme.stroke * (focused ? 1.5 : 1),
            foreground: off ? c.inkFaint : c.ink,
            border: border,
            builder: (context, fg) => RawTextEntryBox(
              minHeight: theme.controlHeight,
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: CyberdeckSpacing.small,
                ),
                child: Material(
                  type: MaterialType.transparency,
                  child: TextField(
                    controller: details.controller,
                    focusNode: details.focusNode,
                    enabled: !off,
                    keyboardType: details.keyboardType,
                    inputFormatters: details.inputFormatters,
                    onEditingComplete: details.onEditingComplete,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.mono.copyWith(
                      color: fg,
                      fontWeight: FontWeight.w700,
                    ),
                    decoration: const InputDecoration.collapsed(hintText: ''),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
    if (labelText == null) return field;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // The field says the label; the drawn one is silent.
        ExcludeSemantics(
          child: CyberdeckFieldLabel(labelText!, enabled: onChanged != null),
        ),
        field,
      ],
    );
  }
}

/// One selectable option in a [CyberdeckSelect].
@immutable
class CyberdeckSelectItem<T> {
  /// An option pairing [value] with [label].
  const CyberdeckSelectItem({required this.value, required this.label});

  /// Underlying value.
  final T value;

  /// Visible label.
  final String label;
}

/// A cut dropdown select control on ui_core's [RawPopover], matching the
/// trigger's width with keyboard arrow navigation and inverted fill selection.
/// Reads [CyberdeckThemeData.selectStyle] and [CyberdeckThemeData.menuStyle].
///
/// ```dart
/// CyberdeckSelect<String>(labelText: 'Shelf', value: 'fiction', items: const [CyberdeckSelectItem(value: 'fiction', label: 'Fiction')], onChanged: (_) {})
/// ```
class CyberdeckSelect<T> extends StatelessWidget {
  /// A select control showing [value] from [items].
  const CyberdeckSelect({
    super.key,
    required this.items,
    required this.value,
    required this.onChanged,
    this.labelText,
    this.hintText,
    this.errorText,
    this.style,
  });

  /// Available options.
  final List<CyberdeckSelectItem<T>> items;

  /// Currently selected value, or null for none.
  final T? value;

  /// Called when an option is picked; null disables the select.
  final ValueChanged<T>? onChanged;

  /// Optional label above the select box.
  final String? labelText;

  /// The words shown while [value] is null; null for none, as Material's
  /// DropdownMenu shows none.
  final String? hintText;

  /// Optional validation error message.
  final String? errorText;

  /// Overrides, over [CyberdeckThemeData.selectStyle].
  final CyberdeckStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = CyberdeckTheme.of(context);
    final c = theme.colors;
    final dir = Directionality.of(context);
    final enabled = onChanged != null;
    final isError = errorText != null;
    final chosen = items.where((i) => i.value == value).firstOrNull;
    final select = RawPopover(
      arrowKeyNavigation: true,
      semanticLabel: labelText ?? hintText,
      placement: const RawPopoverPlacement(
        matchAnchorWidth: true,
        maxWidth: 480,
      ),
      anchorBuilder: (context, anchor) => RawButton(
        onPressed: enabled ? anchor.toggle : null,
        semanticLabel: labelText ?? hintText,
        semanticValue: chosen?.label ?? hintText,
        // The field's words are its value: heard once, from the value.
        excludeSemantics: true,
        builder: (context, states, _) {
          final focused = states.contains(WidgetState.focused);
          final layered = RawStyleOf([style, theme.selectStyle], states);
          final (:border, :defaultCut) = cyberdeckCut(
            theme,
            RawCorner.medium,
            corners: layered.corners,
            shape: layered.shape,
          );
          final edge = !enabled
              ? c.rule
              : isError
              ? c.danger
              : (anchor.isOpen || focused)
              ? c.line
              : c.edge;
          return RawTapTargetPadding(
            child: CyberdeckPips(
              shown: focused,
              color: isError ? c.danger : c.focus,
              border: border,
              spec: CyberdeckPipSpec.cut(defaultCut),
              child: CyberdeckFace(
                fill: layered.fill ?? (enabled ? c.well : c.disabled),
                edge: layered.edge ?? edge,
                width: theme.stroke * (anchor.isOpen || focused ? 1.5 : 1),
                foreground: !enabled || chosen == null ? c.inkFaint : c.ink,
                border: border,
                builder: (context, fg) => RawControlBox(
                  minHeight: theme.controlHeight,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: CyberdeckSpacing.medium,
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            chosen?.label ?? hintText ?? '',
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.body.copyWith(color: fg),
                          ),
                        ),
                        const SizedBox(width: CyberdeckSpacing.small),
                        Icon(
                          anchor.isOpen
                              ? LucideIcons.chevronUp
                              : LucideIcons.chevronDown,
                          size: 16,
                          color: enabled ? c.inkMuted : c.inkFaint,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
      overlayBuilder: (context, info) {
        final border = cyberdeckBorder(theme, RawCorner.medium);
        return CyberdeckTheme(
          data: theme,
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minWidth: info.anchorRect.width,
              maxWidth: math.max(info.anchorRect.width, 180),
              maxHeight: info.maxSize.height,
            ),
            child: DecoratedBox(
              decoration: ShapeDecoration(
                color: c.raised,
                shape: border.copyWith(
                  side: BorderSide(
                    color: c.fillEdge,
                    width: theme.stroke * 1.5,
                  ),
                ),
              ),
              child: ClipPath(
                clipper: ShapeBorderClipper(shape: border, textDirection: dir),
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(
                    vertical: CyberdeckSpacing.tight,
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      for (final item in items)
                        RawButton(
                          selected: item.value == value,
                          semanticSelected: item.value == value,
                          semanticLabel: item.label,
                          onPressed: () {
                            info.close();
                            onChanged?.call(item.value);
                          },
                          builder: (context, states, _) {
                            final sel = item.value == value;
                            final hi =
                                states.contains(WidgetState.hovered) ||
                                states.contains(WidgetState.focused) ||
                                states.contains(WidgetState.pressed);
                            final fill = sel || hi ? c.fill : c.raised;
                            final ink = sel || hi ? c.onFill : c.ink;
                            return ConstrainedBox(
                              constraints: const BoxConstraints(minHeight: 40),
                              child: ColoredBox(
                                color: fill,
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: CyberdeckSpacing.regular,
                                    vertical: CyberdeckSpacing.small,
                                  ),
                                  child: Row(
                                    children: [
                                      Expanded(
                                        child: Text(
                                          item.label,
                                          style: theme.textTheme.body.copyWith(
                                            color: ink,
                                            fontWeight: sel
                                                ? FontWeight.w700
                                                : FontWeight.w400,
                                          ),
                                        ),
                                      ),
                                      if (sel)
                                        Icon(
                                          LucideIcons.check,
                                          size: 16,
                                          color: ink,
                                        ),
                                    ],
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (labelText != null)
          // The select's button says the label; the drawn one is silent.
          ExcludeSemantics(
            child: CyberdeckFieldLabel(
              labelText!,
              enabled: enabled,
              isError: isError,
            ),
          ),
        select,
        if (errorText != null) CyberdeckFieldMessage(errorText: errorText),
      ],
    );
  }
}

/// A filterable cut autocomplete combobox built on ui_core's [RawCombobox].
///
/// ```dart
/// CyberdeckCombobox<String>(labelText: 'Author', options: const ['Ursula K. Le Guin', 'Susanna Clarke'], onSelected: (_) {})
/// ```
class CyberdeckCombobox<T extends Object> extends StatelessWidget {
  /// A combobox searching [options].
  const CyberdeckCombobox({
    super.key,
    required this.options,
    this.onSelected,
    this.value,
    this.displayStringForOption = RawAutocomplete.defaultStringForOption,
    this.labelText,
    this.hintText,
    this.style,
  });

  /// Candidate options.
  final Iterable<T> options;

  /// Called when an option is chosen.
  final ValueChanged<T>? onSelected;

  /// Current selected value.
  final T? value;

  /// Formats an option as display text.
  final String Function(T option) displayStringForOption;

  /// Optional label above the field.
  final String? labelText;

  /// The field's placeholder.
  ///
  /// Null: the reader's word for it ([RawWidgetsLocalizations.searchFieldLabel]),
  /// in any of ui_core's languages; a string is shown as given.
  final String? hintText;

  /// Overrides, over [CyberdeckThemeData.textFieldStyle].
  final CyberdeckStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = CyberdeckTheme.of(context);
    final c = theme.colors;
    final dir = Directionality.of(context);
    final border = cyberdeckBorder(theme, RawCorner.medium);
    final hint =
        hintText ?? RawWidgetsLocalizations.of(context).searchFieldLabel;
    return RawCombobox<T>(
      options: options,
      value: value,
      onSelected: onSelected,
      displayStringForOption: displayStringForOption,
      semanticLabel: labelText ?? hint,
      fieldBuilder: (context, field) => CyberdeckTextField(
        controller: field.controller,
        focusNode: field.focusNode,
        labelText: labelText,
        hintText: hint,
        style: style,
        trailing: Icon(
          field.isOpen ? LucideIcons.chevronUp : LucideIcons.chevronDown,
          size: 16,
          color: c.inkMuted,
        ),
        onSubmitted: (_) => field.submit(),
      ),
      // 4 px off the field, as a select's list stands off its field.
      surfaceBuilder: (context, list) => Padding(
        padding: const EdgeInsets.symmetric(vertical: _listGap),
        child: DecoratedBox(
          decoration: ShapeDecoration(
            color: c.raised,
            shape: border.copyWith(
              side: BorderSide(color: c.fillEdge, width: theme.stroke * 1.5),
            ),
          ),
          child: ClipPath(
            clipper: ShapeBorderClipper(shape: border, textDirection: dir),
            // The rows stand inside the panel's edge, as a select's open list's
            // do, so its top and bottom edge and cut corners show by day too.
            child: Padding(
              padding: const EdgeInsets.symmetric(
                vertical: CyberdeckSpacing.tight,
              ),
              child: list,
            ),
          ),
        ),
      ),
      optionBuilder: (context, option, states) {
        final active =
            states.contains(WidgetState.focused) ||
            states.contains(WidgetState.hovered) ||
            states.contains(WidgetState.selected);
        return ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 40),
          child: ColoredBox(
            color: active ? c.fill : c.raised,
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: CyberdeckSpacing.regular,
                vertical: CyberdeckSpacing.small,
              ),
              child: Align(
                alignment: AlignmentDirectional.centerStart,
                child: Text(
                  displayStringForOption(option),
                  style: theme.textTheme.body.copyWith(
                    color: active ? c.onFill : c.ink,
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

/// A multi-select tag input built on ui_core's [RawTagInput] with removable
/// cut chips and dropdown suggestions.
///
/// ```dart
/// CyberdeckTagInput<String>(values: const ['Sci-fi'], options: const ['Sci-fi', 'Classic', 'Essay'], onChanged: (_) {})
/// ```
class CyberdeckTagInput<T extends Object> extends StatelessWidget {
  /// A tag input holding [values] chosen from [options].
  const CyberdeckTagInput({
    super.key,
    required this.values,
    required this.onChanged,
    this.options = const [],
    this.displayStringForOption = RawAutocomplete.defaultStringForOption,
    this.onCreate,
    this.labelText,
    this.hintText,
    this.style,
  });

  /// Selected tag values.
  final List<T> values;

  /// Called when tags are added or removed.
  final ValueChanged<List<T>> onChanged;

  /// Available autocomplete suggestions.
  final Iterable<T> options;

  /// Formats a tag as text.
  final String Function(T value) displayStringForOption;

  /// Optional factory for creating new tags from typed text.
  final T? Function(String text)? onCreate;

  /// Optional field label.
  final String? labelText;

  /// The field's placeholder; null for none.
  final String? hintText;

  /// Overrides, over [CyberdeckThemeData.textFieldStyle].
  final CyberdeckStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = CyberdeckTheme.of(context);
    final c = theme.colors;
    final dir = Directionality.of(context);
    final chipBorder = cyberdeckBorder(theme, RawCorner.extraSmall);
    final panelBorder = cyberdeckBorder(theme, RawCorner.medium);
    final input = RawTagInput<T>(
      values: values,
      onChanged: onChanged,
      options: options,
      displayStringForOption: displayStringForOption,
      onCreate: onCreate,
      semanticLabel: labelText ?? hintText,
      layoutBuilder: (context, tags, field) => Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (tags.isNotEmpty) ...[
            Wrap(
              spacing: CyberdeckSpacing.small,
              runSpacing: CyberdeckSpacing.small,
              children: tags,
            ),
            const SizedBox(height: CyberdeckSpacing.small),
          ],
          field,
        ],
      ),
      tagBuilder: (context, value, tag) => DecoratedBox(
        decoration: ShapeDecoration(
          color: tag.focused ? c.fill : c.surface,
          shape: chipBorder.copyWith(
            side: BorderSide(
              color: tag.focused ? c.fillEdge : c.edge,
              width: theme.stroke,
            ),
          ),
        ),
        child: Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(
            CyberdeckSpacing.small,
            CyberdeckSpacing.tight,
            CyberdeckSpacing.tight,
            CyberdeckSpacing.tight,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              DefaultTextStyle(
                style: cyberdeckLabelStyle(
                  context,
                  theme.textTheme.caption.copyWith(
                    color: tag.focused ? c.onFill : c.ink,
                  ),
                ),
                child: cyberdeckCaps(
                  context,
                  Text(displayStringForOption(value)),
                ),
              ),
              const SizedBox(width: CyberdeckSpacing.tight),
              GestureDetector(
                onTap: tag.onDeleted,
                child: Icon(
                  LucideIcons.x,
                  size: 14,
                  color: tag.focused ? c.onFill : c.inkMuted,
                ),
              ),
            ],
          ),
        ),
      ),
      fieldBuilder: (context, field) => CyberdeckTextField(
        controller: field.controller,
        focusNode: field.focusNode,
        hintText: hintText,
        style: style,
        onSubmitted: (_) => field.submit(),
      ),
      // 4 px off the field, as a select's list stands off its field.
      surfaceBuilder: (context, list) => Padding(
        padding: const EdgeInsets.symmetric(vertical: _listGap),
        child: DecoratedBox(
          decoration: ShapeDecoration(
            color: c.raised,
            shape: panelBorder.copyWith(
              side: BorderSide(color: c.fillEdge, width: theme.stroke * 1.5),
            ),
          ),
          child: ClipPath(
            clipper: ShapeBorderClipper(shape: panelBorder, textDirection: dir),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                vertical: CyberdeckSpacing.tight,
              ),
              child: list,
            ),
          ),
        ),
      ),
      optionBuilder: (context, option, states) {
        final active =
            states.contains(WidgetState.focused) ||
            states.contains(WidgetState.hovered);
        return ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 40),
          child: ColoredBox(
            color: active ? c.fill : c.raised,
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: CyberdeckSpacing.regular,
                vertical: CyberdeckSpacing.small,
              ),
              child: Align(
                alignment: AlignmentDirectional.centerStart,
                child: Text(
                  displayStringForOption(option),
                  style: theme.textTheme.body.copyWith(
                    color: active ? c.onFill : c.ink,
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
    if (labelText == null) return input;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [CyberdeckFieldLabel(labelText!), input],
    );
  }
}

/// A dashed chamfered schematic file-upload / drop zone with an upload button
/// and optional selected file list.
///
/// ```dart
/// CyberdeckFileUpload(title: 'Import shelf CSV', buttonLabel: 'Choose file', onPick: () {})
/// ```
class CyberdeckFileUpload extends StatelessWidget {
  /// A file upload zone titled [title].
  const CyberdeckFileUpload({
    super.key,
    required this.title,
    required this.buttonLabel,
    this.subtitle,
    this.files = const [],
    this.onPick,
    this.style,
  });

  /// Primary prompt inside the zone.
  final String title;

  /// A line under [title]: the formats or the size it takes. Null for none.
  final String? subtitle;

  /// The button's words (`Choose file`): the app's own, as a button's child
  /// is.
  final String buttonLabel;

  /// Currently selected file names.
  final List<String> files;

  /// Callback to open a file picker; null disables the zone.
  final VoidCallback? onPick;

  /// Overrides, over [CyberdeckThemeData.cardStyle].
  final CyberdeckStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = CyberdeckTheme.of(context);
    final c = theme.colors;
    final dir = Directionality.of(context);
    final layered = RawStyleOf([style, theme.cardStyle], const {});
    final border = cyberdeckBorder(
      theme,
      RawCorner.large,
      corners: layered.corners,
      shape: layered.shape,
    );
    return DecoratedBox(
      decoration: ShapeDecoration(
        color: layered.fill ?? c.surface,
        shape: border,
      ),
      child: CustomPaint(
        foregroundPainter: _UploadDashPainter(
          border: border,
          color: layered.edge ?? c.edge,
          strokeWidth: theme.stroke * 1.5,
          direction: dir,
        ),
        child: Padding(
          padding: const EdgeInsets.all(CyberdeckSpacing.large),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Icon(LucideIcons.upload, size: 24, color: cyberdeckRailColor(c)),
              const SizedBox(height: CyberdeckSpacing.small),
              DefaultTextStyle(
                style: cyberdeckLabelStyle(context, theme.textTheme.label),
                child: cyberdeckCaps(context, Text(title)),
              ),
              if (subtitle != null) ...[
                const SizedBox(height: CyberdeckSpacing.tight),
                Text(subtitle!, style: theme.textTheme.secondary),
              ],
              const SizedBox(height: CyberdeckSpacing.regular),
              CyberdeckButton(onPressed: onPick, child: Text(buttonLabel)),
              if (files.isNotEmpty) ...[
                const SizedBox(height: CyberdeckSpacing.medium),
                for (final f in files)
                  Padding(
                    padding: const EdgeInsets.only(top: CyberdeckSpacing.tight),
                    child: Text(
                      f,
                      style: theme.textTheme.mono.copyWith(color: c.lineInk),
                    ),
                  ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _UploadDashPainter extends CustomPainter {
  const _UploadDashPainter({
    required this.border,
    required this.color,
    required this.strokeWidth,
    required this.direction,
  });

  final RawCornerBorder border;
  final Color color;
  final double strokeWidth;
  final TextDirection direction;

  @override
  void paint(Canvas canvas, Size size) {
    final path = border.getOuterPath(
      Offset.zero & size,
      textDirection: direction,
    );
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth;
    for (final metric in path.computeMetrics()) {
      var dist = 0.0;
      while (dist < metric.length) {
        final end = math.min(dist + 8.0, metric.length);
        canvas.drawPath(metric.extractPath(dist, end), paint);
        dist += 13.0;
      }
    }
  }

  @override
  bool shouldRepaint(_UploadDashPainter old) =>
      old.border != border || old.color != color || old.direction != direction;
}

/// A labelled form-field wrapper built on ui_core's [RawInputDecorator],
/// pairing any input control with [CyberdeckFieldLabel] and
/// [CyberdeckFieldMessage]. The drawn words are silent: the control's node
/// says the label, and the help or error as its hint, once.
///
/// ```dart
/// const CyberdeckFormField(labelText: 'Shelf name', helperText: 'Shown in the sidebar.', child: CyberdeckTextField(hintText: 'Reading list'))
/// ```
class CyberdeckFormField extends StatelessWidget {
  /// A form field wrapping [child] with [labelText], [helperText], and
  /// [errorText].
  const CyberdeckFormField({
    super.key,
    required this.child,
    this.labelText,
    this.helperText,
    this.errorText,
    this.required = false,
    this.enabled = true,
  });

  /// The wrapped input control.
  final Widget child;

  /// Label displayed above [child].
  final String? labelText;

  /// Helper copy displayed below [child].
  final String? helperText;

  /// Validation error displayed below [child] in danger ink.
  final String? errorText;

  /// Whether the field is required.
  final bool required;

  /// Whether the field is enabled.
  final bool enabled;

  @override
  Widget build(BuildContext context) => RawInputDecorator(
    labelText: labelText,
    helperText: helperText,
    errorText: errorText,
    required: required,
    enabled: enabled,
    builder: (context, parts) => Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (parts.labelText != null)
          ExcludeSemantics(
            child: CyberdeckFieldLabel(
              parts.required ? '${parts.labelText!} *' : parts.labelText!,
              enabled: parts.enabled,
              isError: parts.hasError || parts.invalid,
            ),
          ),
        parts.control,
        if (parts.errorText != null || parts.helperText != null)
          ExcludeSemantics(
            child: CyberdeckFieldMessage(
              errorText: parts.errorText,
              helperText: parts.helperText,
            ),
          ),
      ],
    ),
    child: child,
  );
}
