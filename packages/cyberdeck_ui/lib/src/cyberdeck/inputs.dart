/// Input fields besides [CyberdeckTextField], such as [CyberdeckSearchField],
/// [CyberdeckNumberField] and [CyberdeckSelect].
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
import 'field_inset.dart';
import 'field_label.dart';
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

/// A field for searching, with a button that deletes the text.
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

  /// The text controller; null creates one.
  final TextEditingController? controller;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// The label above it.
  final String? labelText;

  /// Shown while it is empty; null says "Search" in the app's language.
  final String? hintText;

  /// A widget above it, in place of [labelText].
  final Widget? label;

  /// A widget that is shown while it is empty, in place of [hintText].
  final Widget? hint;

  /// Called when the text changes.
  final ValueChanged<String>? onChanged;

  /// Called on Enter.
  final ValueChanged<String>? onSubmitted;

  /// Whether it can be used.
  final bool enabled;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// Its style, over [CyberdeckThemeData.textFieldStyle]. Also uses
  /// `overlayColor`, `iconSize`, `depth`, `shadows`, `motion`,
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
    return RawEscapeClears(
      child: CyberdeckTextField(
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
      ),
    );
  }
}

/// A field for a password, with a button that shows it.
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

  /// The text controller; null creates one.
  final TextEditingController? controller;

  /// Shows and hides the password from outside.
  final RawPasswordController? revealController;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// The label above it.
  final String? labelText;

  /// Shown while it is empty.
  final String? hintText;

  /// The help text under it.
  final String? helperText;

  /// The error text under it, in place of [helperText].
  final String? errorText;

  /// A widget above it, in place of [labelText].
  final Widget? label;

  /// A widget that is shown while it is empty, in place of [hintText].
  final Widget? hint;

  /// A widget under it for help, in place of [helperText].
  final Widget? helper;

  /// A widget under it for an error, in place of [errorText].
  final Widget? error;

  /// Called when the text changes.
  final ValueChanged<String>? onChanged;

  /// Called on Enter.
  final ValueChanged<String>? onSubmitted;

  /// Whether it can be used.
  final bool enabled;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// Its style, over [CyberdeckThemeData.textFieldStyle]. Also uses
  /// `overlayColor`, `iconSize`, `depth`, `shadows`, `motion`,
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

/// A text field with something fixed before or after the text, such as
/// "https://" or "kg".
///
/// ```dart
/// const CyberdeckInputGroup(prefix: Text('https://'), suffix: Text('.io'), hintText: 'domain')
/// ```
class CyberdeckInputGroup extends StatefulWidget {
  /// A text field with [prefix] and [suffix].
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

  /// What is before the text.
  final Widget? prefix;

  /// What is after the text.
  final Widget? suffix;

  /// The text controller; null creates one.
  final TextEditingController? controller;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// The label above it.
  final String? labelText;

  /// Shown while it is empty.
  final String? hintText;

  /// The help text under it.
  final String? helperText;

  /// The error text under it, in place of [helperText].
  final String? errorText;

  /// A widget above it, in place of [labelText].
  final Widget? label;

  /// A widget under it for help, in place of [helperText].
  final Widget? helper;

  /// A widget under it for an error, in place of [errorText].
  final Widget? error;

  /// Called when the text changes.
  final ValueChanged<String>? onChanged;

  /// The kind of keyboard.
  final TextInputType? keyboardType;

  /// Whether it can be used.
  final bool enabled;

  /// Its style, over [CyberdeckThemeData.inputGroupStyle] and
  /// [CyberdeckThemeData.textFieldStyle]. Also uses `depth`, `shadows`,
  /// `backgroundBuilder` and `foregroundBuilder`.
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
    // What stands beside the words is no higher than the group, a button with its
    // target too.
    final tall = cyberdeckGrownHeight(
      context,
      entry.minimumSize?.height ?? theme.controlHeight,
    );
    // The label's words, said by the field: the label drawn over it is quiet.
    final name = widget.labelText ?? cyberdeckSemanticLabelOf(widget.label);
    final errorWords =
        widget.errorText ?? cyberdeckSemanticLabelOf(widget.error);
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
          isField: true,
          isError: isError,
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
                                child: ConstrainedBox(
                                  constraints: BoxConstraints(maxHeight: tall),
                                  child: DefaultTextStyle(
                                    style: theme.textTheme.mono.copyWith(
                                      color: c.textMuted,
                                    ),
                                    child: widget.prefix!,
                                  ),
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
                                child: ConstrainedBox(
                                  constraints: BoxConstraints(maxHeight: tall),
                                  child: DefaultTextStyle(
                                    style: theme.textTheme.mono.copyWith(
                                      color: c.textMuted,
                                    ),
                                    child: widget.suffix!,
                                  ),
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
        // The field is a node of its own wherever it stands, as every control is,
        // named by its label and as high as the group.
        Semantics(
          container: true,
          label: name,
          hint: errorWords,
          child: RawTextEntryBox(
            minHeight: tall,
            child: Padding(
              padding:
                  entry.padding(Directionality.of(context)) ??
                  // At the edge of the field, as in a text field.
                  EdgeInsetsDirectional.only(
                    start: widget.prefix == null
                        ? cyberdeckFieldInset(theme)
                        : CyberdeckSpacing.medium,
                    end: widget.suffix == null
                        ? cyberdeckFieldInset(theme)
                        : CyberdeckSpacing.medium,
                  ),
              child: RawTextField(
                controller: _controller,
                focusNode: _focus,
                hintText: widget.hintText,
                builder: (context, field) => switch (widget.hintText) {
                  final hint? => RawTextFieldHint(
                    field: field,
                    hint: Text(hint, style: TextStyle(color: c.textFaint)),
                  ),
                  null => field.editableText,
                },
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
    return RawErrorAnnouncer(
      errorText: errorWords,
      child: Column(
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
            // The field says its error; the drawn line is silent.
            ExcludeSemantics(
              excluding: errorWords != null,
              child: cyberdeckMessageLine(
                context,
                errorText: widget.errorText,
                helperText: widget.helperText,
                error: widget.error,
                helper: widget.helper,
              ),
            ),
        ],
      ),
    );
  }
}

/// A field for a code that was sent to somebody, with a box for each digit.
///
/// ```dart
/// CyberdeckOtpField(length: 6, onCompleted: (_) {})
/// ```
class CyberdeckOtpField extends StatelessWidget {
  /// A field for a code of [length] digits.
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

  /// How many digits the code has.
  final int length;

  /// Reads and sets the code from outside.
  final RawOtpController? controller;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// Called when the code changes.
  final ValueChanged<String>? onChanged;

  /// Called when all digits are there.
  final ValueChanged<String>? onCompleted;

  /// Whether it can be used.
  final bool enabled;

  /// Whether the code is wrong.
  final bool isError;

  /// Whether the digits are hidden.
  final bool obscureText;

  /// The name for a screen reader; null takes
  /// [RawWidgetsLocalizations.oneTimeCodeLabel], in the app's language.
  final String? semanticLabel;

  /// Its style, over [CyberdeckThemeData.otpFieldStyle] and
  /// [CyberdeckThemeData.textFieldStyle]. `minimumSize` is the size of a box,
  /// 44 by 48 by default. Doesn't use `padding`. Also uses `depth`, `shadows`,
  /// `backgroundBuilder` and `foregroundBuilder`.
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
            isField: true,
            isError: slot.isError,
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

/// A number with a button at each side that makes it smaller or larger. It can
/// also be typed.
///
/// ```dart
/// CyberdeckNumberField(value: 24, min: 1, max: 100, onChanged: (_) {})
/// ```
class CyberdeckNumberField extends StatelessWidget {
  /// A field with the number [value].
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

  /// The number; null for none.
  final double? value;

  /// Called with the new number; null disables it.
  final ValueChanged<double?>? onChanged;

  /// The lowest number.
  final double? min;

  /// The highest number.
  final double? max;

  /// The step of the buttons and the arrow keys.
  final double step;

  /// How many digits there are after the decimal point.
  final int? fractionDigits;

  /// The label above it.
  final String? labelText;

  /// A widget above it, in place of [labelText].
  final Widget? label;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// The error text under it.
  final String? errorText;

  /// Its style, over [CyberdeckThemeData.numberFieldStyle] and
  /// [CyberdeckThemeData.textFieldStyle]. `minimumSize` is for the number,
  /// which is 96 wide by default; `overlayColor` and `iconSize` are for the
  /// buttons. Also uses `overlayColor`, `iconSize`, `depth`, `shadows`,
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
          isField: true,
          isError: wrong,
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

/// An option of a [CyberdeckSelect].
@immutable
class CyberdeckSelectItem<T> {
  /// The option [value], called [label].
  const CyberdeckSelectItem({
    required this.value,
    required this.label,
    this.semanticLabel,
    this.leading,
  });

  /// The value it stands for.
  final T value;

  /// Its label.
  final Widget label;

  /// The name for a screen reader; null reads the [label].
  final String? semanticLabel;

  /// What is before the label, such as an icon.
  final Widget? leading;

  /// The name a screen reader reads.
  String get effectiveSemanticLabel =>
      semanticLabel ?? cyberdeckSemanticLabelOf(label) ?? '';
}

/// A field that opens a list of options, of which one is chosen. To type in it,
/// use a [CyberdeckCombobox].
///
/// ```dart
/// CyberdeckSelect<String>(labelText: 'Shelf', value: 'fiction', items: const [CyberdeckSelectItem(value: 'fiction', label: Text('Fiction'))], onChanged: (_) {})
/// ```
class CyberdeckSelect<T> extends StatelessWidget {
  /// A select with [items].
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

  /// The options in their order.
  final List<CyberdeckSelectItem<T>> items;

  /// The chosen option; null for none.
  final T? value;

  /// Called with the new option; null disables it.
  final ValueChanged<T>? onChanged;

  /// The label above it.
  final String? labelText;

  /// Shown while there is no [value].
  final String? hintText;

  /// The error text under it.
  final String? errorText;

  /// A widget above it, in place of [labelText].
  final Widget? label;

  /// A widget that is shown while there is no [value], in place of [hintText].
  final Widget? hint;

  /// A widget under it for an error, in place of [errorText].
  final Widget? error;

  /// Builds what is in a row of the list. Null shows
  /// [CyberdeckSelectItem.leading], the label, and a check for the chosen one.
  final Widget Function(
    BuildContext context,
    CyberdeckSelectItem<T> item,
    Set<WidgetState> states,
  )?
  itemBuilder;

  /// Its style while it is closed, over [CyberdeckThemeData.selectStyle]. Also
  /// uses `iconColor`, `overlayColor`, `iconSize`, `mouseCursor`, `depth`,
  /// `shadows`, `backgroundBuilder` and `foregroundBuilder`.
  final CyberdeckStyle? style;

  /// The style of its list, over [CyberdeckThemeData.menuStyle], as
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
      motion: RawMotion.none,
      arrowKeyNavigation: true,
      semanticLabel: named,
      placement: const RawPopoverPlacement(
        matchAnchorWidth: true,
        maxWidth: 480,
      ),
      anchorBuilder: (context, anchor) => RawSelectKeys(
        isOpen: anchor.isOpen,
        onOpen: enabled ? anchor.open : null,
        child: RawButton(
          mouseCursor: cyberdeckCursor([style, theme.selectStyle]),
          onPressed: enabled ? anchor.toggle : null,
          semanticLabel: named,
          semanticValue: chosen?.effectiveSemanticLabel ?? hintWords,
          expanded: enabled ? anchor.isOpen : null,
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
                isField: true,
                isError: isError,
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
                                  EdgeInsets.symmetric(
                                    horizontal: cyberdeckFieldInset(theme),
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
                                    const SizedBox(
                                      width: CyberdeckSpacing.small,
                                    ),
                                  ],
                                  Expanded(
                                    child: cyberdeckText(
                                      context,
                                      chosen?.label ??
                                          shownHint ??
                                          const Text(''),
                                      overflow: TextOverflow.ellipsis,
                                      style: cyberdeckTextOf(
                                        theme.textTheme.body.copyWith(
                                          color: fg,
                                        ),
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
                                    const SizedBox(
                                      width: cyberdeckErrorCapWidth,
                                    ),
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
      ),
      overlayBuilder: (context, info) {
        final panel = RawStyleOf([menuStyle, theme.menuStyle], const {});
        final border = cyberdeckWholeEdge(
          theme,
          cyberdeckBorder(
            theme,
            RawCorner.medium,
            corners: panel.corners,
            shape: panel.shape,
            borderRadius: panel.borderRadius,
          ),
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
              child: cyberdeckRowsPanel(
                context,
                color: panel.backgroundColor ?? c.raised,
                shape: border.copyWith(
                  side:
                      panel.side ??
                      BorderSide(
                        color: panel.sideColor ?? c.fillEdge,
                        width: theme.stroke * 1.5,
                      ),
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
                          // The keys go on from the value, which the popover
                          // brings into view.
                          autofocus: item.value == value,
                          selected: item.value == value,
                          semanticSelected: item.value == value,
                          semanticLabel: item.effectiveSemanticLabel,
                          onPressed: () {
                            info.close();
                            onChanged?.call(item.value);
                          },
                          builder: (context, states, _) => _listRow(
                            context,
                            menuStyle,
                            states,
                            leading: item.leading,
                            label: item.label,
                            content: itemBuilder?.call(context, item, states),
                          ),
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
        cyberdeckErrorField(
          errorText: errorText,
          error: error,
          enabled: enabled,
          child: select,
        ),
      ],
    );
  }
}

/// A field that finds options while somebody types.
///
/// ```dart
/// CyberdeckCombobox<String>(labelText: 'Author', options: const ['Ursula K. Le Guin', 'Susanna Clarke'], onSelected: (_) {})
/// ```
class CyberdeckCombobox<T extends Object> extends StatelessWidget {
  /// A field that searches [options].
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

  /// The options.
  final Iterable<T> options;

  /// Called with the option that is chosen.
  final ValueChanged<T>? onSelected;

  /// The chosen option.
  final T? value;

  /// The text of an option.
  final String Function(T option) displayStringForOption;

  /// The label above it.
  final String? labelText;

  /// Shown while it is empty; null takes
  /// [RawWidgetsLocalizations.searchFieldLabel], in the app's language.
  final String? hintText;

  /// The error text under it.
  final String? errorText;

  /// A widget above it, in place of [labelText].
  final Widget? label;

  /// A widget that is shown while it is empty, in place of [hintText].
  final Widget? hint;

  /// Builds what is in a row of the list; null shows the
  /// [displayStringForOption] text.
  final Widget Function(
    BuildContext context,
    T option,
    Set<WidgetState> states,
  )?
  itemBuilder;

  /// The style of the field, over [CyberdeckThemeData.textFieldStyle]. Also
  /// uses `overlayColor`, `iconSize`, `depth`, `shadows`, `motion`,
  /// `backgroundBuilder` and `foregroundBuilder`.
  final CyberdeckStyle? style;

  /// The style of its list, over [CyberdeckThemeData.menuStyle], as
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
        onEditingComplete: field.submit,
      ),
      surfaceBuilder: (context, list) => _listPanel(context, menuStyle, list),
      highlightFollowsPointer: true,
      focusedByKeysOnly: true,
      optionBuilder: (context, option, states) => _listRow(
        context,
        menuStyle,
        states,
        label: Text(displayStringForOption(option)),
        content: itemBuilder?.call(context, option, states),
      ),
    );
  }
}

// A suggestion list's panel, 4 px off its field as a select's list stands
// off its field; the rows stand inside its edge, so its top and bottom edge
// and cut corners show in light mode too. Reads [CyberdeckThemeData.menuStyle].
Widget _listPanel(BuildContext context, CyberdeckStyle? style, Widget list) {
  final theme = CyberdeckTheme.of(context);
  final c = theme.colors;
  final layered = RawStyleOf([style, theme.menuStyle], const {});
  final border = cyberdeckWholeEdge(
    theme,
    cyberdeckBorder(
      theme,
      RawCorner.medium,
      corners: layered.corners,
      shape: layered.shape,
      borderRadius: layered.borderRadius,
    ),
  );
  return Padding(
    padding: const EdgeInsets.symmetric(vertical: _listGap),
    child: cyberdeckRowsPanel(
      context,
      color: layered.backgroundColor ?? c.raised,
      shape: border.copyWith(
        side:
            layered.side ??
            BorderSide(
              color: layered.sideColor ?? c.fillEdge,
              width: theme.stroke * 1.5,
            ),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: CyberdeckSpacing.tight),
        child: list,
      ),
    ),
  );
}

// A row of an open list, a select's or a suggestion's, its words on the field's
// line: the fill under the pointer and the keys, the style's `overlay` over the
// panel's ground where one is given. The fill says where one is and nothing
// else, as in a menu: the value's row has bold words and a tick at its end, in
// the theme's own mark too. [content] stands in place of them, and its row has
// a little of the fill then.
Widget _listRow(
  BuildContext context,
  CyberdeckStyle? style,
  Set<WidgetState> states, {
  Widget? leading,
  required Widget label,
  Widget? content,
}) {
  final theme = CyberdeckTheme.of(context);
  final c = theme.colors;
  final row = RawStyleOf([style, theme.menuStyle], states);
  final picked = states.contains(WidgetState.selected);
  final mark = cyberdeckMarkOf(theme, picked);
  final here =
      states.contains(WidgetState.hovered) ||
      states.contains(WidgetState.focused) ||
      states.contains(WidgetState.pressed);
  final ground = cyberdeckMarkedFill(
    theme,
    mark != null || (picked && content != null),
    row.backgroundColor ?? c.raised,
  );
  final overlaid = row.overlayColor?.resolve(states) != null;
  final ink = here && !overlaid ? c.onFill : row.foregroundColor ?? c.text;
  final icons = IconThemeData(size: row.iconSize ?? 16, color: ink);
  TextStyle words({FontWeight? weight}) => cyberdeckTextOf(
    theme.textTheme.body.copyWith(color: ink, fontWeight: weight),
    row.textStyle,
  );
  return ConstrainedBox(
    constraints: cyberdeckConstraints(row, minHeight: 40),
    child: ColoredBox(
      color: cyberdeckStateFill(
        row,
        states,
        rest: ground,
        stated: here ? c.fill : ground,
      ),
      child: CustomPaint(
        foregroundPainter: here ? null : mark,
        child: Padding(
          padding:
              row.padding(Directionality.of(context)) ??
              EdgeInsets.symmetric(
                horizontal: cyberdeckFieldInset(theme),
                vertical: CyberdeckSpacing.small,
              ),
          child: content != null
              ? DefaultTextStyle(
                  style: words(),
                  child: IconTheme.merge(data: icons, child: content),
                )
              : Row(
                  children: [
                    if (leading != null) ...[
                      IconTheme.merge(data: icons, child: leading),
                      const SizedBox(width: CyberdeckSpacing.small),
                    ],
                    Expanded(
                      child: cyberdeckText(
                        context,
                        label,
                        style: words(
                          weight: picked ? FontWeight.w700 : FontWeight.w400,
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
        ),
      ),
    ),
  );
}

/// A field for several values, such as the people of an email. They are found
/// while somebody types, and can be removed.
///
/// ```dart
/// CyberdeckTagInput<String>(values: const ['Sci-fi'], options: const ['Sci-fi', 'Classic', 'Essay'], onChanged: (_) {})
/// ```
class CyberdeckTagInput<T extends Object> extends StatelessWidget {
  /// A field with [values].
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

  /// The chosen values.
  final List<T> values;

  /// Called with the values when one is added or removed.
  final ValueChanged<List<T>> onChanged;

  /// The options it suggests.
  final Iterable<T> options;

  /// The text of a value.
  final String Function(T value) displayStringForOption;

  /// Makes a new value from a typed text; null: only [options] can be chosen.
  final T? Function(String text)? onCreate;

  /// The label above it.
  final String? labelText;

  /// Shown while it is empty.
  final String? hintText;

  /// The error text under it.
  final String? errorText;

  /// A widget above it, in place of [labelText].
  final Widget? label;

  /// A widget that is shown while it is empty, in place of [hintText].
  final Widget? hint;

  /// Builds what is in a row of the list; null shows the
  /// [displayStringForOption] text.
  final Widget Function(
    BuildContext context,
    T option,
    Set<WidgetState> states,
  )?
  itemBuilder;

  /// The style of the values, over [CyberdeckThemeData.tagInputStyle], and of
  /// the field, over [CyberdeckThemeData.textFieldStyle]. Also uses
  /// `overlayColor`, `iconSize`, `depth`, `shadows`, `motion`,
  /// `backgroundBuilder` and `foregroundBuilder`.
  final CyberdeckStyle? style;

  /// The style of its list, over [CyberdeckThemeData.menuStyle], as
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
    final tagPadding =
        chips.padding(dir) ??
        const EdgeInsetsDirectional.fromSTEB(
          CyberdeckSpacing.small,
          CyberdeckSpacing.tight,
          CyberdeckSpacing.tight,
          CyberdeckSpacing.tight,
        );
    TextStyle tagType(Color? color) => cyberdeckTextOf(
      cyberdeckLabelStyle(
        context,
        theme.textTheme.caption.copyWith(color: color),
      ),
      chips.textStyle,
    );
    final line = tagType(null);
    final crossSize = chips.iconSize ?? 14;
    // A press beside the cross removes the tag too. For a finger the area is
    // higher than the tag, by the space between two lines of tags at most.
    final tagHeight =
        tagPadding.vertical +
        math.max(
          crossSize,
          MediaQuery.textScalerOf(context).scale(line.fontSize ?? 12) *
              (line.height ?? 1.25),
        );
    final least = RawTapTargets.of(context).sizeOn();
    final target = Size(
      least.width,
      math.min(least.height, tagHeight + CyberdeckSpacing.small),
    );
    final past = math.max(0.0, (target.height - tagHeight) / 2);
    final gap = CyberdeckSpacing.small - past;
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
              runSpacing: CyberdeckSpacing.small - 2 * past,
              children: tags,
            ),
            SizedBox(height: gap),
          ],
          field,
        ],
      ),
      tagBuilder: (context, value, tag) {
        final name = displayStringForOption(value);
        return ConstrainedBox(
          constraints: BoxConstraints(
            minWidth: target.width,
            minHeight: target.height,
          ),
          child: Stack(
            alignment: AlignmentDirectional.centerStart,
            children: [
              DecoratedBox(
                decoration: ShapeDecoration(
                  color: tag.focused
                      ? c.fill
                      : chips.backgroundColor ?? c.surface,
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
                  padding: tagPadding,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      DefaultTextStyle(
                        style: tagType(
                          tag.focused
                              ? c.onFill
                              : chips.foregroundColor ?? c.text,
                        ),
                        child: cyberdeckCaps(context, Text(name)),
                      ),
                      const SizedBox(width: CyberdeckSpacing.tight),
                      cyberdeckGlyph(
                        context,
                        RawGlyph.close,
                        size: crossSize,
                        color: tag.focused ? c.onFill : c.textMuted,
                      ),
                    ],
                  ),
                ),
              ),
              PositionedDirectional(
                end: 0,
                top: 0,
                bottom: 0,
                width: target.width,
                // The keyboard removes the tag itself, with Backspace.
                child: ExcludeFocus(
                  child: RawButton(
                    onPressed: tag.onDeleted,
                    semanticLabel: RawWidgetsLocalizations.of(context)
                        .removeForLabel(name),
                    excludeSemantics: true,
                    mouseCursor: SystemMouseCursors.click,
                    builder: (context, states, _) => const SizedBox.expand(),
                  ),
                ),
              ),
            ],
          ),
        );
      },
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
        onEditingComplete: field.submit,
      ),
      surfaceBuilder: (context, list) => _listPanel(context, menuStyle, list),
      highlightFollowsPointer: true,
      focusedByKeysOnly: true,
      optionBuilder: (context, option, states) => _listRow(
        context,
        menuStyle,
        states,
        label: Text(displayStringForOption(option)),
        content: itemBuilder?.call(context, option, states),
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
          child: Padding(
            padding: EdgeInsets.only(
              bottom: values.isEmpty ? CyberdeckSpacing.small : gap,
            ),
            child: cyberdeckFieldLabelLine(
              context,
              shown,
              isError:
                  errorText != null || RawInputDecorator.isErrorOf(context),
            ),
          ),
        ),
        input,
      ],
    );
  }
}

/// An area for choosing files, with a list of those that are chosen.
///
/// It opens no file picker and takes no dropped files itself: use [onPick] and
/// [dragging] for that.
///
/// ```dart
/// CyberdeckFileUpload(title: const Text('Import shelf CSV'), buttonLabel: const Text('Choose file'), onPick: () {})
/// ```
class CyberdeckFileUpload extends StatelessWidget {
  /// An area with [title].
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

  /// What to choose. A [Text] is written in capitals.
  final Widget title;

  /// More text below the title, such as which files are allowed.
  final Widget? subtitle;

  /// The error text under it.
  final String? errorText;

  /// The label of its button.
  final Widget buttonLabel;

  /// The chosen files, one below the other.
  final List<Widget> files;

  /// Called to open a file picker; null disables it.
  final VoidCallback? onPick;

  /// Whether a file is being dragged over it.
  final bool dragging;

  /// Its style, over [CyberdeckThemeData.fileUploadStyle] and
  /// [CyberdeckThemeData.cardStyle]. `textStyle` is for the title. Doesn't use
  /// `foregroundColor`. Also uses `iconSize`.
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

/// A label, a help text and an error for a control that has none of its own.
///
/// ```dart
/// const CyberdeckFormField(labelText: 'Shelf name', helperText: 'Shown in the sidebar.', child: CyberdeckTextField(hintText: 'Reading list'))
/// ```
class CyberdeckFormField extends StatelessWidget {
  /// A form field for [child].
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

  /// The control.
  final Widget child;

  /// The label above it.
  final String? labelText;

  /// The help text under it.
  final String? helperText;

  /// The error text under it, in place of [helperText].
  final String? errorText;

  /// A widget above it, in place of [labelText].
  final Widget? label;

  /// A widget under it for help, in place of [helperText].
  final Widget? helper;

  /// A widget under it for an error, in place of [errorText].
  final Widget? error;

  /// Whether it has to be filled in.
  final bool required;

  /// Whether it can be used.
  final bool enabled;

  @override
  Widget build(BuildContext context) => RawInputDecorator(
    labelText: labelText ?? cyberdeckSemanticLabelOf(label),
    helperText: helperText ?? cyberdeckSemanticLabelOf(helper),
    errorText: errorText ?? cyberdeckSemanticLabelOf(error),
    isError: error != null,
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
        if (error != null ||
            parts.errorText != null ||
            parts.helperText != null)
          // The field says its words; an error without any is read itself.
          ExcludeSemantics(
            excluding: error == null || parts.errorText != null,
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

/// Tells [builder] whether the pointer is on it.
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
    // Hit where its child is, so a press goes no further than the field.
    hitTestBehavior: HitTestBehavior.deferToChild,
    onEnter: (_) => setState(() => _on = true),
    onExit: (_) => setState(() => _on = false),
    child: widget.builder(context, _on),
  );
}
