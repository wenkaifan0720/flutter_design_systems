/// Cyberdeck's input controls beyond [CyberdeckTextField]:
/// [CyberdeckSearchField], [CyberdeckPasswordField], [CyberdeckInputGroup],
/// [CyberdeckOtpField], [CyberdeckNumberField], [CyberdeckSelect],
/// [CyberdeckCombobox], [CyberdeckTagInput], [CyberdeckFileUpload], and
/// [CyberdeckFormField].
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'button.dart';
import 'cut.dart';
import 'value_error.dart';
import 'error_field.dart';
import 'error_cap.dart';
import 'field_text.dart';
import 'label.dart';
import 'message_under.dart';
import 'text_field.dart';
import 'text_selection.dart';
import 'theme.dart';
import 'touched.dart';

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
    this.label,
    this.hint,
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

  /// The label above the field, any widget, in place of [labelText].
  final Widget? label;

  /// The placeholder, any widget, in place of [hintText].
  final Widget? hint;

  /// Called as the query changes.
  final ValueChanged<String>? onChanged;

  /// Called when the user submits.
  final ValueChanged<String>? onSubmitted;

  /// Whether input is enabled.
  final bool enabled;

  /// Whether to take focus immediately.
  final bool autofocus;

  /// Overrides, over [CyberdeckThemeData.textFieldStyle].
  ///
  /// Reads only `fill`, `foreground`, `edge`, `overlay`, `side`, `shape`,
  /// `borderRadius`, `corners`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize`, `textStyle`, `iconSize`, `depth`, `shadows`, `motion`,
  /// `backgroundBuilder` and `foregroundBuilder`.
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
      label: widget.label,
      hint: widget.hint,
      hintText: widget.hint == null
          ? widget.hintText ?? words.searchFieldLabel
          : null,
      enabled: widget.enabled,
      autofocus: widget.autofocus,
      textInputAction: TextInputAction.search,
      style: widget.style,
      leading: cyberdeckGlyph(
        context,
        RawGlyph.search,
        size: 18,
        color: c.textMuted,
      ),
      trailing: _controller.text.isNotEmpty && widget.enabled
          ? CyberdeckIconButton(
              icon: cyberdeckGlyph(context, RawGlyph.clear),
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
    this.label,
    this.hint,
    this.helper,
    this.error,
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

  /// The label, any widget, in place of [labelText].
  final Widget? label;

  /// The placeholder, any widget, in place of [hintText].
  final Widget? hint;

  /// Help under the field, any widget, in place of [helperText].
  final Widget? helper;

  /// What is wrong, any widget, in place of [errorText].
  final Widget? error;

  /// Called when text changes.
  final ValueChanged<String>? onChanged;

  /// Called when submitted.
  final ValueChanged<String>? onSubmitted;

  /// Whether input is enabled.
  final bool enabled;

  /// Whether to take focus immediately.
  final bool autofocus;

  /// Overrides, over [CyberdeckThemeData.textFieldStyle].
  ///
  /// Reads only `fill`, `foreground`, `edge`, `overlay`, `side`, `shape`,
  /// `borderRadius`, `corners`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize`, `textStyle`, `iconSize`, `depth`, `shadows`, `motion`,
  /// `backgroundBuilder` and `foregroundBuilder`.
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
      label: label,
      hint: hint,
      helper: helper,
      error: error,
      obscureText: details.obscured,
      enabled: enabled,
      autofocus: autofocus,
      style: style,
      trailing: CyberdeckIconButton(
        icon: cyberdeckGlyph(
          context,
          details.obscured ? RawGlyph.reveal : RawGlyph.conceal,
        ),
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
    this.label,
    this.helper,
    this.error,
    this.onChanged,
    this.keyboardType,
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

  /// The label, any widget, in place of [labelText].
  final Widget? label;

  /// Help under the group, any widget, in place of [helperText].
  final Widget? helper;

  /// What is wrong, any widget, in place of [errorText].
  final Widget? error;

  /// Called as the text changes.
  final ValueChanged<String>? onChanged;

  /// The keyboard a phone shows for it ([TextInputType.number] for a
  /// figure); the text keyboard when null.
  final TextInputType? keyboardType;

  /// Whether input is enabled.
  final bool enabled;

  /// Overrides, over [CyberdeckThemeData.inputGroupStyle] and
  /// [CyberdeckThemeData.textFieldStyle]: the well's `fill`, `edge` or
  /// `side`, `shape`, `corners`; the entry's `foreground`, `textStyle`,
  /// `padding` and `minimumSize` height.
  ///
  /// Reads only `fill`, `foreground`, `edge`, `side`, `shape`, `borderRadius`,
  /// `corners`, `padding`, `minimumSize`, `maximumSize`, `fixedSize`,
  /// `textStyle`, `depth`, `shadows`, `backgroundBuilder` and
  /// `foregroundBuilder`.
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
    final isError =
        widget.errorText != null ||
        widget.error != null ||
        RawInputDecorator.isErrorOf(context);
    final entry = RawStyleOf([
      widget.style,
      theme.inputGroupStyle,
      theme.textFieldStyle,
    ], const {});
    // The label's words, said by the field: the label drawn over it is quiet.
    final name = widget.labelText ?? cyberdeckSemanticLabelOf(widget.label);
    final body = RawInputGroup(
      focusNode: _focus,
      enabled: widget.enabled,
      isError: isError,
      builder: (context, states, child) {
        final focused = states.contains(WidgetState.focused);
        final layered = RawStyleOf([
          widget.style,
          theme.inputGroupStyle,
          theme.textFieldStyle,
        ], states);
        final (:border, :defaultCut) = cyberdeckCut(
          theme,
          RawCorner.medium,
          corners: layered.corners,
          shape: layered.shape,
          borderRadius: layered.borderRadius,
        );
        final edge = !widget.enabled
            ? c.rule
            : isError
            ? c.danger
            : focused
            ? c.line
            : c.edge;
        final rim =
            layered.side?.width ??
            theme.stroke * (focused || isError ? 1.5 : 1);
        return CyberdeckPips(
          shown: focused,
          // The keys' pips keep the focus colour in error, so focus reads
          // against the danger rim.
          color: c.focus,
          border: border,
          spec: CyberdeckPipSpec.cut(defaultCut),
          child: CyberdeckSurface(
            style: layered,
            // Under the pointer: the text field's tint.
            fill:
                layered.backgroundColor ??
                (!widget.enabled
                    ? c.disabled
                    : states.contains(WidgetState.hovered)
                    ? cyberdeckOver(c.well, c.text, 0.05)
                    : c.well),
            edge: cyberdeckStateEdge(layered, edge, errorColor: c.danger),
            width: rim,
            foreground: widget.enabled ? c.text : c.textFaint,
            border: border,
            builder: (context, _) => cyberdeckInside(
              context,
              cyberdeckShaped(layered) ? border : null,
              rim,
              Stack(
                fit: StackFit.passthrough,
                children: [
                  if (isError) cyberdeckErrorCap(context, border),
                  IntrinsicHeight(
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
                                    color: c.textMuted,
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
                                    color: c.textMuted,
                                  ),
                                  child: widget.suffix!,
                                ),
                              ),
                            ),
                          ),
                        if (isError)
                          const SizedBox(width: cyberdeckErrorCapWidth),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
      child: cyberdeckSized(
        entry,
        RawTextEntryBox(
          minHeight: cyberdeckGrownHeight(
            context,
            entry.minimumSize?.height ?? theme.controlHeight,
          ),
          child: Padding(
            padding:
                entry.padding(Directionality.of(context)) ??
                const EdgeInsets.symmetric(horizontal: CyberdeckSpacing.medium),
            // The field is a node of its own wherever it stands, as every
            // control is, named by its label.
            child: Semantics(
              container: true,
              label: name,
              child: RawTextField(
                controller: _controller,
                focusNode: _focus,
                // The textbox itself says it is invalid.
                isError: isError,
                enabled: widget.enabled,
                onChanged: widget.onChanged,
                keyboardType: widget.keyboardType,
                style: cyberdeckFieldBaseStyle(theme).merge(
                  cyberdeckTextOf(
                    theme.textTheme.body,
                    entry.textStyle,
                  ).copyWith(
                    color:
                        entry.foregroundColor ??
                        (widget.enabled ? c.text : c.textFaint),
                  ),
                ),
                selectionColor: c.line.withValues(alpha: 0.32),
                keyboardAppearance: c.brightness,
                contextMenuBuilder: CyberdeckTextSelectionMenu.editable,
                selectionControls: CyberdeckTextSelectionControls.forPlatform(
                  defaultTargetPlatform,
                ),
                magnifierConfiguration: CyberdeckTextMagnifier.configuration,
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
        if (widget.label ??
                (widget.labelText == null ? null : Text(widget.labelText!))
            case final label?)
          ExcludeSemantics(
            excluding: name != null,
            child: CyberdeckFieldLabel(
              label,
              enabled: widget.enabled,
              isError: isError,
            ),
          ),
        body,
        if (widget.errorText != null ||
            widget.helperText != null ||
            widget.error != null ||
            widget.helper != null)
          CyberdeckFieldMessage(
            errorText: widget.errorText,
            helperText: widget.helperText,
            error: widget.error,
            helper: widget.helper,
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

  /// Marks all cells in the danger text colour.
  final bool isError;

  /// Hides entered characters with bullets.
  final bool obscureText;

  /// What a screen reader calls the code's cells.
  ///
  /// Null: the reader's word for it ([RawWidgetsLocalizations.oneTimeCodeLabel]),
  /// in any of ui_core's languages; a string is shown as given.
  final String? semanticLabel;

  /// Overrides, over [CyberdeckThemeData.otpFieldStyle] and
  /// [CyberdeckThemeData.textFieldStyle]: a cell's `fill`, `edge` or
  /// `side`, `shape`, `corners`, `minimumSize` (44 by 48 by default),
  /// `foreground` and `textStyle`.
  ///
  /// Reads only `fill`, `foreground`, `edge`, `side`, `shape`, `borderRadius`,
  /// `corners`, `minimumSize`, `maximumSize`, `fixedSize`, `textStyle`,
  /// `depth`, `shadows`, `backgroundBuilder` and `foregroundBuilder`.
  final CyberdeckStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = CyberdeckTheme.of(context);
    final c = theme.colors;
    // The boxes are one field: they answer a pointer together.
    return _Pointed(
      builder: (context, pointed) => RawOtpField(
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
            [style, theme.otpFieldStyle, theme.textFieldStyle],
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
            borderRadius: layered.borderRadius,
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
            color: c.focus,
            border: border,
            spec: CyberdeckPipSpec.cut(defaultCut),
            child: CyberdeckSurface(
              style: layered,
              // Under the pointer: the text field's tint.
              fill:
                  layered.backgroundColor ??
                  (!slot.enabled
                      ? c.disabled
                      : pointed
                      ? cyberdeckOver(c.well, c.text, 0.05)
                      : c.well),
              edge: cyberdeckStateEdge(layered, edge, errorColor: c.danger),
              width:
                  layered.side?.width ??
                  theme.stroke * (slot.active || slot.isError ? 1.5 : 1),
              foreground: slot.enabled
                  ? layered.foregroundColor ?? c.text
                  : c.textFaint,
              border: border,
              builder: (context, fg) => SizedBox.fromSize(
                size: cyberdeckIndicatorSize(
                  layered,
                  Size(
                    layered.minimumSize?.width ?? 44,
                    layered.minimumSize?.height ?? 48,
                  ),
                ),
                child: Center(
                  child: Text(
                    slot.filled ? (slot.obscured ? '•' : slot.character) : '',
                    style: cyberdeckTextOf(
                      theme.textTheme.mono.copyWith(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: fg,
                      ),
                      layered.textStyle,
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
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
    this.label,
    this.semanticLabel,
    this.errorText,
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

  /// The label above the stepper, any widget, in place of [labelText].
  final Widget? label;

  /// Screen-reader label.
  final String? semanticLabel;

  /// What is wrong, under the field; it draws the field in error and says
  /// it is invalid. A [CyberdeckFormField] in error round it does the same.
  final String? errorText;

  /// Overrides, over [CyberdeckThemeData.numberFieldStyle] and
  /// [CyberdeckThemeData.textFieldStyle]: the entry's `fill`, `edge` or
  /// `side`, `foreground`, `textStyle`, `minimumSize` (its width, 96 by
  /// default); the buttons' and the entry's `shape` and `corners`; the
  /// buttons' `overlay` by state and `iconSize`.
  ///
  /// Reads only `fill`, `foreground`, `edge`, `overlay`, `side`, `shape`,
  /// `borderRadius`, `corners`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize`, `textStyle`, `iconSize`, `depth`, `shadows`,
  /// `backgroundBuilder` and `foregroundBuilder`.
  final CyberdeckStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = CyberdeckTheme.of(context);
    final c = theme.colors;
    final base = RawStyleOf([
      style,
      theme.numberFieldStyle,
      theme.textFieldStyle,
    ], const {});
    final border = cyberdeckBorder(
      theme,
      RawCorner.small,
      corners: base.corners,
      shape: base.shape,
      borderRadius: base.borderRadius,
    );
    final field = RawNumberField(
      value: value,
      onChanged: onChanged,
      min: min,
      max: max,
      step: step,
      fractionDigits: fractionDigits,
      semanticLabel:
          semanticLabel ?? labelText ?? cyberdeckSemanticLabelOf(label),
      layoutBuilder: (context, entry, dec, inc) => Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          dec,
          const SizedBox(width: CyberdeckSpacing.tight),
          SizedBox(
            width: cyberdeckIndicatorSize(
              base,
              Size(base.minimumSize?.width ?? 96, 0),
            ).width,
            child: entry,
          ),
          const SizedBox(width: CyberdeckSpacing.tight),
          inc,
        ],
      ),
      buttonBuilder: (context, btn) {
        final off = btn.states.contains(WidgetState.disabled);
        final pressed = btn.states.contains(WidgetState.pressed);
        final hovered = btn.states.contains(WidgetState.hovered);
        final focused = btn.states.contains(WidgetState.focused);
        final own = RawStyleOf([
          style,
          theme.numberFieldStyle,
          theme.textFieldStyle,
        ], btn.states);
        final overlay = own.overlayColor?.resolve(btn.states);
        return RawTapTargetPadding(
          child: CyberdeckPips(
            shown: focused,
            color: c.focus,
            border: border,
            spec: const CyberdeckPipSpec.cut(6),
            child: CyberdeckSurface(
              fill: off
                  ? c.disabled
                  : overlay != null
                  ? Color.alphaBlend(overlay, c.surface)
                  : pressed
                  ? c.fill
                  // Under the pointer: the outlined button's tint and line.
                  : hovered
                  ? cyberdeckOver(c.surface, c.edge, 0.14)
                  : c.surface,
              edge: cyberdeckStateEdge(
                own,
                off
                    ? c.rule
                    : pressed
                    ? c.fillEdge
                    : hovered
                    ? c.line
                    : c.edge,
              ),
              width: own.side?.width ?? 1,
              foreground: off
                  ? c.textFaint
                  : pressed && overlay == null
                  ? c.onFill
                  : c.text,
              border: border,
              builder: (context, fg) => SizedBox(
                width: theme.controlHeight,
                height: cyberdeckGrownHeight(context, theme.controlHeight),
                child: cyberdeckGlyph(
                  context,
                  btn.isIncrement ? RawGlyph.add : RawGlyph.remove,
                  size: own.iconSize ?? 16,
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
        // Its own error or a field's round it, as the text field reads it.
        final wrong = RawInputDecorator.isErrorOf(context);
        final own = RawStyleOf([
          style,
          theme.numberFieldStyle,
          theme.textFieldStyle,
        ], details.states);
        return CyberdeckPips(
          shown: focused,
          color: c.focus,
          border: border,
          spec: const CyberdeckPipSpec.cut(6),
          child: CyberdeckSurface(
            style: own,
            // Under the pointer: the text field's tint.
            fill: off
                ? c.disabled
                : own.backgroundColor ??
                      (details.states.contains(WidgetState.hovered)
                          ? cyberdeckOver(c.well, c.text, 0.05)
                          : c.well),
            edge: cyberdeckStateEdge(
              own,
              off
                  ? c.rule
                  : wrong
                  ? c.danger
                  : focused
                  ? c.line
                  : c.edge,
              errorColor: c.danger,
            ),
            width:
                own.side?.width ?? theme.stroke * (focused || wrong ? 1.5 : 1),
            foreground: off ? c.textFaint : own.foregroundColor ?? c.text,
            border: border,
            builder: (context, fg) => RawTextEntryBox(
              minHeight: cyberdeckGrownHeight(context, theme.controlHeight),
              child: Stack(
                fit: StackFit.passthrough,
                children: [
                  if (wrong) cyberdeckErrorCap(context, border),
                  Padding(
                    padding:
                        (own.padding(Directionality.of(context)) ??
                                const EdgeInsets.symmetric(
                                  horizontal: CyberdeckSpacing.small,
                                ))
                            .add(
                              EdgeInsetsDirectional.only(
                                end: wrong ? cyberdeckErrorCapWidth : 0,
                              ),
                            ),
                    child: RawTextField(
                      controller: details.controller,
                      focusNode: details.focusNode,
                      enabled: !off,
                      keyboardType: details.keyboardType,
                      inputFormatters: details.inputFormatters,
                      onEditingComplete: details.onEditingComplete,
                      textAlign: TextAlign.center,
                      style: cyberdeckFieldBaseStyle(theme).merge(
                        cyberdeckTextOf(
                          theme.textTheme.mono.copyWith(
                            color: fg,
                            fontWeight: FontWeight.w700,
                          ),
                          own.textStyle,
                        ),
                      ),
                      selectionColor: c.line.withValues(alpha: 0.32),
                      keyboardAppearance: c.brightness,
                      contextMenuBuilder: CyberdeckTextSelectionMenu.editable,
                      selectionControls:
                          CyberdeckTextSelectionControls.forPlatform(
                            defaultTargetPlatform,
                          ),
                      magnifierConfiguration:
                          CyberdeckTextMagnifier.configuration,
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
    final shown = label ?? (labelText == null ? null : Text(labelText!));
    return cyberdeckErrorField(
      errorText: errorText,
      enabled: onChanged != null,
      child: shown == null
          ? field
          : Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // The field says the label; the drawn one is silent.
                ExcludeSemantics(
                  child: CyberdeckFieldLabel(
                    shown,
                    enabled: onChanged != null,
                    isError:
                        errorText != null ||
                        RawInputDecorator.isErrorOf(context),
                  ),
                ),
                field,
              ],
            ),
    );
  }
}

/// One selectable option in a [CyberdeckSelect].
@immutable
class CyberdeckSelectItem<T> {
  /// An option pairing [value] with [label].
  const CyberdeckSelectItem({
    required this.value,
    required this.label,
    this.semanticLabel,
    this.leading,
  });

  /// Underlying value.
  final T value;

  /// Visible label: any widget, set in the body style.
  final Widget label;

  /// What a screen reader calls it: [label]'s words when null.
  final String? semanticLabel;

  /// Before the label, in the menu and the closed select: an icon, a swatch.
  final Widget? leading;

  /// The text a screen reader hears for it.
  String get effectiveSemanticLabel =>
      semanticLabel ?? cyberdeckSemanticLabelOf(label) ?? '';
}

/// A cut dropdown select control on ui_core's [RawPopover], matching the
/// trigger's width with keyboard arrow navigation and inverted fill selection.
/// Reads [CyberdeckThemeData.selectStyle] and [CyberdeckThemeData.menuStyle].
///
/// ```dart
/// CyberdeckSelect<String>(labelText: 'Shelf', value: 'fiction', items: const [CyberdeckSelectItem(value: 'fiction', label: Text('Fiction'))], onChanged: (_) {})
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
    this.label,
    this.hint,
    this.error,
    this.itemBuilder,
    this.style,
    this.menuStyle,
  });

  /// Available options.
  final List<CyberdeckSelectItem<T>> items;

  /// Currently selected value, or null for none.
  final T? value;

  /// Called when an option is picked; null disables the select.
  final ValueChanged<T>? onChanged;

  /// Optional label above the select box.
  final String? labelText;

  /// The text shown while [value] is null; null for none, as Material's
  /// DropdownMenu shows none.
  final String? hintText;

  /// Optional validation error message.
  final String? errorText;

  /// The label above the select, any widget, in place of [labelText].
  final Widget? label;

  /// What shows while [value] is null, any widget, in place of [hintText].
  final Widget? hint;

  /// What is wrong, any widget, in place of [errorText].
  final Widget? error;

  /// Builds an option's row content in the menu, in the row's states (its
  /// fill and text colour stay the look's); null: its [CyberdeckSelectItem.leading]
  /// and label, with a check when chosen.
  final Widget Function(
    BuildContext context,
    CyberdeckSelectItem<T> item,
    Set<WidgetState> states,
  )?
  itemBuilder;

  /// Overrides, over [CyberdeckThemeData.selectStyle]: the closed select's
  /// `fill`, `edge` or `side`, `shape`, `corners`, `padding`,
  /// `minimumSize` height, `foreground`, `textStyle` and `iconSize`.
  ///
  /// Reads only `fill`, `foreground`, `iconColor`, `edge`, `overlay`, `side`,
  /// `shape`, `borderRadius`, `corners`, `padding`, `minimumSize`,
  /// `maximumSize`, `fixedSize`, `textStyle`, `iconSize`, `mouseCursor`,
  /// `depth`, `shadows`, `backgroundBuilder` and `foregroundBuilder`.
  final CyberdeckStyle? style;

  /// Overrides for its menu, over [CyberdeckThemeData.menuStyle], as
  /// [CyberdeckMenu.style].
  final CyberdeckStyle? menuStyle;

  @override
  Widget build(BuildContext context) {
    final theme = CyberdeckTheme.of(context);
    final c = theme.colors;
    final dir = Directionality.of(context);
    final enabled = onChanged != null;
    final isError =
        errorText != null ||
        error != null ||
        RawInputDecorator.isErrorOf(context);
    final chosen = items.where((i) => i.value == value).firstOrNull;
    final hintWords = hintText ?? cyberdeckSemanticLabelOf(hint);
    final named = labelText ?? cyberdeckSemanticLabelOf(label) ?? hintWords;
    final shownHint = hint ?? (hintText == null ? null : Text(hintText!));
    final select = RawPopover(
      arrowKeyNavigation: true,
      semanticLabel: named,
      placement: const RawPopoverPlacement(
        matchAnchorWidth: true,
        maxWidth: 480,
      ),
      anchorBuilder: (context, anchor) => RawButton(
        mouseCursor: cyberdeckCursor([style, theme.selectStyle]),
        onPressed: enabled ? anchor.toggle : null,
        semanticLabel: named,
        semanticValue: chosen?.effectiveSemanticLabel ?? hintWords,
        // The field's words are its value: heard once, from the value.
        excludeSemantics: true,
        isError: isError,
        builder: (context, states, _) {
          final focused = states.contains(WidgetState.focused);
          final layered = RawStyleOf(
            [style, theme.selectStyle],
            {...states, if (isError) WidgetState.error},
          );
          final (:border, :defaultCut) = cyberdeckCut(
            theme,
            RawCorner.medium,
            corners: layered.corners,
            shape: layered.shape,
            borderRadius: layered.borderRadius,
          );
          final edge = !enabled
              ? c.rule
              : isError
              ? c.danger
              : (anchor.isOpen || focused || cyberdeckTouched(states))
              ? c.line
              : c.edge;
          return RawTapTargetPadding(
            child: CyberdeckPips(
              shown: focused,
              // The pips keep the focus colour in error (see the input group).
              color: c.focus,
              border: border,
              spec: CyberdeckPipSpec.cut(defaultCut),
              child: CyberdeckSurface(
                style: layered,
                fill:
                    layered.backgroundColor ??
                    (enabled
                        ? cyberdeckStateFill(
                            layered,
                            states,
                            rest: c.well,
                            stated: cyberdeckTouchedFill(c, states, c.well),
                          )
                        : c.disabled),
                edge: cyberdeckStateEdge(layered, edge, errorColor: c.danger),
                width:
                    layered.side?.width ??
                    theme.stroke * (anchor.isOpen || focused ? 1.5 : 1),
                foreground: !enabled || chosen == null
                    ? c.textFaint
                    : layered.foregroundColor ?? c.text,
                border: border,
                builder: (context, fg) => CustomPaint(
                  foregroundPainter: cyberdeckFieldClamps(
                    theme,
                    states,
                    border: border,
                    direction: Directionality.of(context),
                    isError: isError,
                    enabled: enabled,
                  ),
                  child: cyberdeckSized(
                    layered,
                    RawControlBox(
                      minHeight: cyberdeckGrownHeight(
                        context,
                        layered.minimumSize?.height ?? theme.controlHeight,
                      ),
                      child: Stack(
                        fit: StackFit.passthrough,
                        children: [
                          if (isError) cyberdeckErrorCap(context, border),
                          Padding(
                            padding:
                                layered.padding(dir) ??
                                const EdgeInsets.symmetric(
                                  horizontal: CyberdeckSpacing.medium,
                                ),
                            child: Row(
                              children: [
                                if (chosen?.leading case final lead?) ...[
                                  IconTheme.merge(
                                    data: IconThemeData(
                                      size: layered.iconSize ?? 16,
                                      color: layered.iconColor ?? fg,
                                    ),
                                    child: lead,
                                  ),
                                  const SizedBox(width: CyberdeckSpacing.small),
                                ],
                                Expanded(
                                  child: cyberdeckText(
                                    context,
                                    chosen?.label ??
                                        shownHint ??
                                        const Text(''),
                                    overflow: TextOverflow.ellipsis,
                                    style: cyberdeckTextOf(
                                      theme.textTheme.body.copyWith(color: fg),
                                      layered.textStyle,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: CyberdeckSpacing.small),
                                cyberdeckGlyph(
                                  context,
                                  anchor.isOpen
                                      ? RawGlyph.collapse
                                      : RawGlyph.dropdown,
                                  size: layered.iconSize ?? 16,
                                  color: enabled ? c.textMuted : c.textFaint,
                                ),
                                if (isError)
                                  const SizedBox(width: cyberdeckErrorCapWidth),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
      overlayBuilder: (context, info) {
        final panel = RawStyleOf([menuStyle, theme.menuStyle], const {});
        final border = cyberdeckBorder(
          theme,
          RawCorner.medium,
          corners: panel.corners,
          shape: panel.shape,
          borderRadius: panel.borderRadius,
        );
        final least = math.max(
          info.anchorRect.width,
          panel.minimumSize?.width ?? 0,
        );
        return CyberdeckTheme(
          data: theme,
          child: cyberdeckSized(
            panel,
            ConstrainedBox(
              constraints: BoxConstraints(
                minWidth: least,
                maxWidth: math.max(least, 180),
                maxHeight: info.maxSize.height,
              ),
              child: DecoratedBox(
                decoration: ShapeDecoration(
                  color: panel.backgroundColor ?? c.raised,
                  shape: border.copyWith(
                    side:
                        panel.side ??
                        BorderSide(
                          color: panel.sideColor ?? c.fillEdge,
                          width: theme.stroke * 1.5,
                        ),
                  ),
                ),
                child: ClipPath(
                  clipper: ShapeBorderClipper(
                    shape: border,
                    textDirection: dir,
                  ),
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
                            mouseCursor: cyberdeckCursor([
                              menuStyle,
                              theme.menuStyle,
                            ]),
                            selected: item.value == value,
                            semanticSelected: item.value == value,
                            semanticLabel: item.effectiveSemanticLabel,
                            onPressed: () {
                              info.close();
                              onChanged?.call(item.value);
                            },
                            builder: (context, states, _) {
                              final row = RawStyleOf([
                                menuStyle,
                                theme.menuStyle,
                              ], states);
                              final mark = cyberdeckMarkOf(
                                theme,
                                item.value == value,
                              );
                              final picked = item.value == value;
                              final sel = picked && mark == null;
                              final hi =
                                  states.contains(WidgetState.hovered) ||
                                  states.contains(WidgetState.focused) ||
                                  states.contains(WidgetState.pressed);
                              final ground = cyberdeckMarkedFill(
                                theme,
                                mark != null,
                                row.backgroundColor ?? c.raised,
                              );
                              final overlaid =
                                  row.overlayColor?.resolve(states) != null;
                              final fill = sel
                                  ? c.fill
                                  : cyberdeckStateFill(
                                      row,
                                      states,
                                      rest: ground,
                                      stated: hi ? c.fill : ground,
                                    );
                              final ink = sel || (hi && !overlaid)
                                  ? c.onFill
                                  : row.foregroundColor ?? c.text;
                              return ConstrainedBox(
                                constraints: cyberdeckConstraints(
                                  row,
                                  minHeight: 40,
                                ),
                                child: ColoredBox(
                                  color: fill,
                                  child: CustomPaint(
                                    foregroundPainter: hi ? null : mark,
                                    child: Padding(
                                      padding:
                                          row.padding(dir) ??
                                          const EdgeInsets.symmetric(
                                            horizontal:
                                                CyberdeckSpacing.regular,
                                            vertical: CyberdeckSpacing.small,
                                          ),
                                      child: switch (itemBuilder) {
                                        final build? => DefaultTextStyle(
                                          style: cyberdeckTextOf(
                                            theme.textTheme.body.copyWith(
                                              color: ink,
                                            ),
                                            row.textStyle,
                                          ),
                                          child: IconTheme.merge(
                                            data: IconThemeData(
                                              size: row.iconSize ?? 16,
                                              color: ink,
                                            ),
                                            child: build(context, item, {
                                              ...states,
                                              if (picked) WidgetState.selected,
                                            }),
                                          ),
                                        ),
                                        null => Row(
                                          children: [
                                            if (item.leading
                                                case final lead?) ...[
                                              IconTheme.merge(
                                                data: IconThemeData(
                                                  size: row.iconSize ?? 16,
                                                  color: ink,
                                                ),
                                                child: lead,
                                              ),
                                              const SizedBox(
                                                width: CyberdeckSpacing.small,
                                              ),
                                            ],
                                            Expanded(
                                              child: cyberdeckText(
                                                context,
                                                item.label,
                                                style: cyberdeckTextOf(
                                                  theme.textTheme.body.copyWith(
                                                    color: ink,
                                                    fontWeight: picked
                                                        ? FontWeight.w700
                                                        : FontWeight.w400,
                                                  ),
                                                  row.textStyle,
                                                ),
                                              ),
                                            ),
                                            if (picked)
                                              cyberdeckGlyph(
                                                context,
                                                RawGlyph.check,
                                                size: row.iconSize ?? 16,
                                                color: ink,
                                              ),
                                          ],
                                        ),
                                      },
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
          ),
        );
      },
    );
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (label ?? (labelText == null ? null : Text(labelText!))
            case final shown?)
          // The select's button says the label; the drawn one is silent.
          ExcludeSemantics(
            child: CyberdeckFieldLabel(
              shown,
              enabled: enabled,
              isError: isError,
            ),
          ),
        select,
        if (isError) CyberdeckFieldMessage(errorText: errorText, error: error),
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
    this.errorText,
    this.label,
    this.hint,
    this.itemBuilder,
    this.style,
    this.menuStyle,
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

  /// What is wrong, under the field; it draws the field in error and says
  /// it is invalid. A [CyberdeckFormField] in error round it does the same.
  final String? errorText;

  /// The label above the field, any widget, in place of [labelText].
  final Widget? label;

  /// The placeholder, any widget, in place of [hintText].
  final Widget? hint;

  /// Builds an option's row content, in the row's states (its fill and text colour
  /// stay the look's); null: [displayStringForOption]'s words.
  final Widget Function(
    BuildContext context,
    T option,
    Set<WidgetState> states,
  )?
  itemBuilder;

  /// Overrides for the field, over [CyberdeckThemeData.textFieldStyle], as
  /// [CyberdeckTextField.style].
  ///
  /// Reads only `fill`, `foreground`, `edge`, `overlay`, `side`, `shape`,
  /// `borderRadius`, `corners`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize`, `textStyle`, `iconSize`, `depth`, `shadows`, `motion`,
  /// `backgroundBuilder` and `foregroundBuilder`.
  final CyberdeckStyle? style;

  /// Overrides for its list, over [CyberdeckThemeData.menuStyle], as
  /// [CyberdeckMenu.style].
  final CyberdeckStyle? menuStyle;

  @override
  Widget build(BuildContext context) {
    final theme = CyberdeckTheme.of(context);
    final c = theme.colors;
    final hintWords = hint == null
        ? hintText ?? RawWidgetsLocalizations.of(context).searchFieldLabel
        : null;
    return RawCombobox<T>(
      options: options,
      value: value,
      onSelected: onSelected,
      displayStringForOption: displayStringForOption,
      semanticLabel:
          labelText ??
          cyberdeckSemanticLabelOf(label) ??
          hintWords ??
          cyberdeckSemanticLabelOf(hint),
      fieldBuilder: (context, field) => CyberdeckTextField(
        controller: field.controller,
        focusNode: field.focusNode,
        labelText: labelText,
        label: label,
        hintText: hintWords,
        hint: hint,
        errorText: errorText,
        style: style,
        trailing: cyberdeckGlyph(
          context,
          field.isOpen ? RawGlyph.collapse : RawGlyph.dropdown,
          size: 16,
          color: c.textMuted,
        ),
        onSubmitted: (_) => field.submit(),
      ),
      surfaceBuilder: (context, list) => _listPanel(context, menuStyle, list),
      optionBuilder: (context, option, states) => _listRow(
        context,
        menuStyle,
        states,
        active:
            states.contains(WidgetState.focused) ||
            states.contains(WidgetState.hovered) ||
            states.contains(WidgetState.selected),
        child: switch (itemBuilder) {
          final build? => build(context, option, states),
          null => Text(displayStringForOption(option)),
        },
      ),
    );
  }
}

// A suggestion list's panel, 4 px off its field as a select's list stands
// off its field; the rows stand inside its edge, so its top and bottom edge
// and cut corners show by day too. Reads [CyberdeckThemeData.menuStyle].
Widget _listPanel(BuildContext context, CyberdeckStyle? style, Widget list) {
  final theme = CyberdeckTheme.of(context);
  final c = theme.colors;
  final layered = RawStyleOf([style, theme.menuStyle], const {});
  final border = cyberdeckBorder(
    theme,
    RawCorner.medium,
    corners: layered.corners,
    shape: layered.shape,
    borderRadius: layered.borderRadius,
  );
  return Padding(
    padding: const EdgeInsets.symmetric(vertical: _listGap),
    child: DecoratedBox(
      decoration: ShapeDecoration(
        color: layered.backgroundColor ?? c.raised,
        shape: border.copyWith(
          side:
              layered.side ??
              BorderSide(
                color: layered.sideColor ?? c.fillEdge,
                width: theme.stroke * 1.5,
              ),
        ),
      ),
      child: ClipPath(
        clipper: ShapeBorderClipper(
          shape: border,
          textDirection: Directionality.of(context),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: CyberdeckSpacing.tight),
          child: list,
        ),
      ),
    ),
  );
}

// A suggestion's row: the fill ink while [active], the style's `overlay`
// over the panel's ground where one is given.
Widget _listRow(
  BuildContext context,
  CyberdeckStyle? style,
  Set<WidgetState> states, {
  required bool active,
  required Widget child,
}) {
  final theme = CyberdeckTheme.of(context);
  final c = theme.colors;
  final row = RawStyleOf([style, theme.menuStyle], states);
  final ground = row.backgroundColor ?? c.raised;
  final overlaid = row.overlayColor?.resolve(states) != null;
  final ink = active && !overlaid ? c.onFill : row.foregroundColor ?? c.text;
  return ConstrainedBox(
    constraints: cyberdeckConstraints(row, minHeight: 40),
    child: ColoredBox(
      color: cyberdeckStateFill(
        row,
        states,
        rest: ground,
        stated: active ? c.fill : ground,
      ),
      child: Padding(
        padding:
            row.padding(Directionality.of(context)) ??
            const EdgeInsets.symmetric(
              horizontal: CyberdeckSpacing.regular,
              vertical: CyberdeckSpacing.small,
            ),
        child: Align(
          alignment: AlignmentDirectional.centerStart,
          child: IconTheme.merge(
            data: IconThemeData(size: row.iconSize ?? 16, color: ink),
            child: cyberdeckText(
              context,
              child,
              style: cyberdeckTextOf(
                theme.textTheme.body.copyWith(color: ink),
                row.textStyle,
              ),
            ),
          ),
        ),
      ),
    ),
  );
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
    this.errorText,
    this.label,
    this.hint,
    this.itemBuilder,
    this.style,
    this.menuStyle,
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

  /// What is wrong, under the field; it draws the field in error and says
  /// it is invalid. A [CyberdeckFormField] in error round it does the same.
  final String? errorText;

  /// The label above the field, any widget, in place of [labelText].
  final Widget? label;

  /// The placeholder, any widget, in place of [hintText].
  final Widget? hint;

  /// Builds a suggestion's row content, in the row's states (its fill and
  /// text colour stay the look's); null: [displayStringForOption]'s words.
  final Widget Function(
    BuildContext context,
    T option,
    Set<WidgetState> states,
  )?
  itemBuilder;

  /// Overrides, over [CyberdeckThemeData.tagInputStyle] for the tags (their
  /// `fill`, `edge` or `side`, `shape`, `corners`, `padding`,
  /// `foreground`, `textStyle` and `iconSize`) and
  /// [CyberdeckThemeData.textFieldStyle] for the field.
  ///
  /// Reads only `fill`, `foreground`, `edge`, `overlay`, `side`, `shape`,
  /// `borderRadius`, `corners`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize`, `textStyle`, `iconSize`, `depth`, `shadows`, `motion`,
  /// `backgroundBuilder` and `foregroundBuilder`.
  final CyberdeckStyle? style;

  /// Overrides for its suggestions, over [CyberdeckThemeData.menuStyle], as
  /// [CyberdeckMenu.style].
  final CyberdeckStyle? menuStyle;

  @override
  Widget build(BuildContext context) {
    final theme = CyberdeckTheme.of(context);
    final c = theme.colors;
    final dir = Directionality.of(context);
    final chips = RawStyleOf([style, theme.tagInputStyle], const {});
    final chipBorder = cyberdeckBorder(
      theme,
      RawCorner.extraSmall,
      corners: chips.corners,
      shape: chips.shape,
      borderRadius: chips.borderRadius,
    );
    final named = labelText ?? cyberdeckSemanticLabelOf(label);
    final input = RawTagInput<T>(
      values: values,
      onChanged: onChanged,
      options: options,
      displayStringForOption: displayStringForOption,
      onCreate: onCreate,
      semanticLabel: named ?? hintText ?? cyberdeckSemanticLabelOf(hint),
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
          color: tag.focused ? c.fill : chips.backgroundColor ?? c.surface,
          shape: chipBorder.copyWith(
            side: tag.focused
                ? BorderSide(color: c.fillEdge, width: theme.stroke)
                : chips.side ??
                      BorderSide(
                        color: chips.sideColor ?? c.edge,
                        width: theme.stroke,
                      ),
          ),
        ),
        child: Padding(
          padding:
              chips.padding(dir) ??
              const EdgeInsetsDirectional.fromSTEB(
                CyberdeckSpacing.small,
                CyberdeckSpacing.tight,
                CyberdeckSpacing.tight,
                CyberdeckSpacing.tight,
              ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              DefaultTextStyle(
                style: cyberdeckTextOf(
                  cyberdeckLabelStyle(
                    context,
                    theme.textTheme.caption.copyWith(
                      color: tag.focused
                          ? c.onFill
                          : chips.foregroundColor ?? c.text,
                    ),
                  ),
                  chips.textStyle,
                ),
                child: cyberdeckCaps(
                  context,
                  Text(displayStringForOption(value)),
                ),
              ),
              const SizedBox(width: CyberdeckSpacing.tight),
              MouseRegion(
                cursor: SystemMouseCursors.click,
                child: GestureDetector(
                  onTap: tag.onDeleted,
                  child: cyberdeckGlyph(
                    context,
                    RawGlyph.close,
                    size: chips.iconSize ?? 14,
                    color: tag.focused ? c.onFill : c.textMuted,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
      // The field carries the label: on it, a screen reader hears what it
      // is for, not only its placeholder.
      fieldBuilder: (context, field) => CyberdeckTextField(
        controller: field.controller,
        focusNode: field.focusNode,
        hintText: hintText,
        hint: hint,
        errorText: errorText,
        semanticLabel: named,
        style: style,
        onSubmitted: (_) => field.submit(),
      ),
      surfaceBuilder: (context, list) => _listPanel(context, menuStyle, list),
      optionBuilder: (context, option, states) => _listRow(
        context,
        menuStyle,
        states,
        active:
            states.contains(WidgetState.focused) ||
            states.contains(WidgetState.hovered),
        child: switch (itemBuilder) {
          final build? => build(context, option, states),
          null => Text(displayStringForOption(option)),
        },
      ),
    );
    final shown = label ?? (labelText == null ? null : Text(labelText!));
    if (shown == null) return input;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // The field says the label; the drawn one is silent.
        ExcludeSemantics(
          child: CyberdeckFieldLabel(
            shown,
            isError: errorText != null || RawInputDecorator.isErrorOf(context),
          ),
        ),
        input,
      ],
    );
  }
}

/// A dashed chamfered schematic file-upload / drop zone with an upload button
/// and optional selected file list. The package takes no drops itself: an
/// app that does sets [dragging] while a file is over the zone, and its
/// dashes take the rail colour.
///
/// ```dart
/// CyberdeckFileUpload(title: const Text('Import shelf CSV'), buttonLabel: const Text('Choose file'), onPick: () {})
/// ```
class CyberdeckFileUpload extends StatelessWidget {
  /// A file upload zone titled [title].
  const CyberdeckFileUpload({
    super.key,
    required this.title,
    required this.buttonLabel,
    this.subtitle,
    this.errorText,
    this.files = const [],
    this.onPick,
    this.dragging = false,
    this.style,
  });

  /// Primary prompt inside the zone: a [Text] is set in condensed
  /// capitals; any other widget is laid out as given.
  final Widget title;

  /// A line under [title]: the formats or the size it takes. Null for none.
  final Widget? subtitle;

  /// What is wrong, under the drop zone; it draws the zone in error and its
  /// choose button says it is invalid. A [CyberdeckFormField] in error round
  /// it does the same.
  final String? errorText;

  /// The button's words (`Text('Choose file')`): the app's own, as a
  /// button's child is.
  final Widget buttonLabel;

  /// The files chosen, a line each, in the read-out surface.
  final List<Widget> files;

  /// Callback to open a file picker; null disables the zone.
  final VoidCallback? onPick;

  /// Whether a dragged file is over the zone: its dashes take the rail
  /// colour, as its glyph has, until the file leaves or is let go. A zone
  /// that is off stays as it is.
  final bool dragging;

  /// Overrides, over [CyberdeckThemeData.fileUploadStyle] and
  /// [CyberdeckThemeData.cardStyle]: `fill`, `edge` or `side` for the
  /// dashes, `shape`, `corners`, `padding`, `iconSize` for the glyph,
  /// `textStyle` for the title.
  ///
  /// Reads only `fill`, `edge`, `side`, `shape`, `borderRadius`, `corners`,
  /// `padding`, `minimumSize`, `maximumSize`, `fixedSize`, `textStyle` and
  /// `iconSize`.
  final CyberdeckStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = CyberdeckTheme.of(context);
    final c = theme.colors;
    final dir = Directionality.of(context);
    final layered = RawStyleOf(
      [style, theme.fileUploadStyle, theme.cardStyle],
      {if (onPick == null) WidgetState.disabled},
    );
    final border = cyberdeckBorder(
      theme,
      RawCorner.large,
      corners: layered.corners,
      shape: layered.shape,
      borderRadius: layered.borderRadius,
    );
    // The zone, its error under it. The button says the error, so the
    // zone's title and words are read as they are without one.
    return MessageUnder(
      control: Builder(
        builder: (context) {
          final wrong =
              errorText != null || RawInputDecorator.isErrorOf(context);
          return cyberdeckSized(
            layered,
            DecoratedBox(
              decoration: ShapeDecoration(
                color: layered.backgroundColor ?? c.surface,
                shape: border,
              ),
              child: CustomPaint(
                foregroundPainter: _UploadDashPainter(
                  border: border,
                  color: dragging && onPick != null && !wrong
                      ? cyberdeckRailColor(c)
                      : cyberdeckStateEdge(
                          layered,
                          wrong ? c.danger : c.edge,
                          errorColor: c.danger,
                        ),
                  strokeWidth: layered.side?.width ?? theme.stroke * 1.5,
                  direction: dir,
                ),
                child: Padding(
                  padding:
                      layered.padding(dir) ??
                      const EdgeInsets.all(CyberdeckSpacing.large),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      cyberdeckGlyph(
                        context,
                        RawGlyph.upload,
                        size: layered.iconSize ?? 24,
                        color: cyberdeckRailColor(c),
                      ),
                      const SizedBox(height: CyberdeckSpacing.small),
                      cyberdeckText(
                        context,
                        title,
                        caps: true,
                        inherit: false,
                        textAlign: TextAlign.center,
                        style: cyberdeckTextOf(
                          cyberdeckLabelStyle(context, theme.textTheme.label),
                          layered.textStyle,
                        ),
                      ),
                      if (subtitle case final detail?) ...[
                        const SizedBox(height: CyberdeckSpacing.tight),
                        // Centred under the centred heading and key: a
                        // second line keeps to the middle, not the start.
                        cyberdeckText(
                          context,
                          detail,
                          style: theme.textTheme.secondary,
                          textAlign: TextAlign.center,
                        ),
                      ],
                      const SizedBox(height: CyberdeckSpacing.regular),
                      RawInputDecorator(
                        errorText: errorText,
                        isError: errorText != null,
                        enabled: onPick != null,
                        builder: (context, parts) => parts.control,
                        child: CyberdeckValueError(
                          error: wrong,
                          child: CyberdeckButton(
                            onPressed: onPick,
                            child: buttonLabel,
                          ),
                        ),
                      ),
                      if (files.isNotEmpty) ...[
                        const SizedBox(height: CyberdeckSpacing.medium),
                        for (final f in files)
                          Padding(
                            padding: const EdgeInsets.only(
                              top: CyberdeckSpacing.tight,
                            ),
                            child: cyberdeckText(
                              context,
                              f,
                              style: theme.textTheme.mono.copyWith(
                                color: c.lineText,
                              ),
                            ),
                          ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
      message: errorText == null
          ? null
          : ExcludeSemantics(
              child: CyberdeckFieldMessage(errorText: errorText),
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

  final OutlinedBorder border;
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
    this.label,
    this.helper,
    this.error,
    this.required = false,
    this.enabled = true,
  });

  /// The wrapped input control.
  final Widget child;

  /// Label displayed above [child].
  final String? labelText;

  /// Helper copy displayed below [child].
  final String? helperText;

  /// Validation error displayed below [child] in danger text colour.
  final String? errorText;

  /// The label, any widget, in place of [labelText]; a screen reader hears
  /// its [Text]'s words.
  final Widget? label;

  /// Help below [child], any widget, in place of [helperText].
  final Widget? helper;

  /// What is wrong below [child], any widget, in place of [errorText].
  final Widget? error;

  /// Whether the field is required.
  final bool required;

  /// Whether the field is enabled.
  final bool enabled;

  @override
  Widget build(BuildContext context) => RawInputDecorator(
    labelText: labelText ?? cyberdeckSemanticLabelOf(label),
    helperText: helperText ?? cyberdeckSemanticLabelOf(helper),
    errorText:
        errorText ??
        (error == null ? null : cyberdeckSemanticLabelOf(error) ?? ''),
    required: required,
    enabled: enabled,
    builder: (context, parts) => Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (label case final shown?)
          ExcludeSemantics(
            child: CyberdeckFieldLabel(
              parts.required
                  ? Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Flexible(child: shown),
                        const Text(' *'),
                      ],
                    )
                  : shown,
              enabled: parts.enabled,
              isError: parts.hasError || parts.isError,
            ),
          )
        else if (parts.labelText != null)
          ExcludeSemantics(
            child: CyberdeckFieldLabel(
              Text(parts.required ? '${parts.labelText!} *' : parts.labelText!),
              enabled: parts.enabled,
              isError: parts.hasError || parts.isError,
            ),
          ),
        parts.control,
        if (parts.errorText != null || parts.helperText != null)
          ExcludeSemantics(
            child: CyberdeckFieldMessage(
              errorText: error == null ? parts.errorText : null,
              helperText: helper == null ? parts.helperText : null,
              error: error,
              helper: helper,
            ),
          ),
      ],
    ),
    child: child,
  );
}

/// Tells [builder] whether a pointer rests on what it builds; the parts
/// inside keep their own cursors and pointers.
class _Pointed extends StatefulWidget {
  const _Pointed({required this.builder});

  final Widget Function(BuildContext context, bool pointed) builder;

  @override
  State<_Pointed> createState() => _PointedState();
}

class _PointedState extends State<_Pointed> {
  bool _on = false;

  @override
  Widget build(BuildContext context) => MouseRegion(
    opaque: false,
    onEnter: (_) => setState(() => _on = true),
    onExit: (_) => setState(() => _on = false),
    child: widget.builder(context, _on),
  );
}
