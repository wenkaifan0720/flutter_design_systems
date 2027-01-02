/// Fields: search, a password, a field with a prefix and a suffix, a one-time
/// code, a number, a select, a combobox, tags and files.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'button.dart';
import 'icons.dart';
import 'parts/words.dart';
import 'parts/field_box.dart';
import 'parts/list_keys.dart';
import 'parts/menu.dart';
import 'parts/styled.dart';
import 'layer.dart';
import 'text_field.dart';
import 'theme.dart';

/// A search field, with a magnifier at its start and a button that clears it.
///
/// ```dart
/// CarbonSearchField(hintText: 'Search your shelf', onChanged: search)
/// ```
///
/// {@category Forms}
class CarbonSearchField extends StatefulWidget {
  /// A search field.
  const CarbonSearchField({
    super.key,
    this.controller,
    this.focusNode,
    this.hintText,
    this.hint,
    this.labelText,
    this.label,
    this.semanticLabel,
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

  /// Shown while it is empty.
  final String? hintText;

  /// Shown while it is empty, in place of [hintText].
  final Widget? hint;

  /// The label above it.
  final String? labelText;

  /// The label above it, in place of [labelText].
  final Widget? label;

  /// The name for a screen reader; "Search" when this and [labelText] are null.
  final String? semanticLabel;

  /// Called with the new text; an empty one when it is cleared.
  final ValueChanged<String>? onChanged;

  /// Called when the keyboard's action button is pressed.
  final ValueChanged<String>? onSubmitted;

  /// Whether it can be used.
  final bool enabled;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// Its style, over [CarbonThemeData.textFieldStyle], as
  /// [CarbonTextField.style].
  final CarbonStyle? style;

  @override
  State<CarbonSearchField> createState() => _CarbonSearchFieldState();
}

class _CarbonSearchFieldState extends State<CarbonSearchField> {
  TextEditingController? _own;
  TextEditingController get _controller =>
      widget.controller ?? (_own ??= TextEditingController());

  @override
  void initState() {
    super.initState();
    _controller.addListener(_changed);
  }

  @override
  void didUpdateWidget(CarbonSearchField old) {
    super.didUpdateWidget(old);
    if (old.controller != widget.controller) {
      (old.controller ?? _own)?.removeListener(_changed);
      _controller.addListener(_changed);
    }
  }

  void _changed() => setState(() {});

  @override
  void dispose() {
    _controller.removeListener(_changed);
    _own?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final words = RawWidgetsLocalizations.of(context);
    return RawEscapeClears(
      child: CarbonTextField(
        controller: _controller,
        focusNode: widget.focusNode,
        labelText: widget.labelText,
        label: widget.label,
        hintText: widget.hintText,
        hint: widget.hint,
        semanticLabel:
            widget.semanticLabel ??
            (widget.labelText == null ? words.searchFieldLabel : null),
        enabled: widget.enabled,
        autofocus: widget.autofocus,
        textInputAction: TextInputAction.search,
        style: widget.style,
        leading: carbonGlyph(context, RawGlyph.search),
        trailing: _controller.text.isEmpty || !widget.enabled
            ? null
            : CarbonIconButton(
                icon: carbonGlyph(context, RawGlyph.clear),
                semanticLabel: words.clearButtonTooltip,
                onPressed: () {
                  _controller.clear();
                  widget.onChanged?.call('');
                },
              ),
        onChanged: widget.onChanged,
        onSubmitted: widget.onSubmitted,
      ),
    );
  }
}

/// A field for a password: the text is hidden, and a button at the end shows
/// it.
///
/// ```dart
/// CarbonPasswordField(labelText: 'Password', controller: password)
/// ```
///
/// {@category Forms}
class CarbonPasswordField extends StatelessWidget {
  /// A password field.
  const CarbonPasswordField({
    super.key,
    this.controller,
    this.focusNode,
    this.labelText,
    this.label,
    this.hintText,
    this.hint,
    this.helperText,
    this.helper,
    this.errorText,
    this.error,
    this.onChanged,
    this.onSubmitted,
    this.validator,
    this.enabled = true,
    this.autofillHints = const [AutofillHints.password],
    this.style,
  });

  /// The text controller; null creates one.
  final TextEditingController? controller;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// The label above it.
  final String? labelText;

  /// The label above it, in place of [labelText].
  final Widget? label;

  /// Shown while it is empty.
  final String? hintText;

  /// Shown while it is empty, in place of [hintText].
  final Widget? hint;

  /// The help text under it.
  final String? helperText;

  /// The help text under it, in place of [helperText].
  final Widget? helper;

  /// The error text under it.
  final String? errorText;

  /// The error text under it, in place of [errorText].
  final Widget? error;

  /// Called with the new text.
  final ValueChanged<String>? onChanged;

  /// Called when the keyboard's action button is pressed.
  final ValueChanged<String>? onSubmitted;

  /// Checks the text in a `RawForm`: it returns the error text, or null when
  /// all is well.
  final FormFieldValidator<String>? validator;

  /// Whether it can be used.
  final bool enabled;

  /// What autofill can offer.
  final Iterable<String>? autofillHints;

  /// Its style, over [CarbonThemeData.textFieldStyle], as
  /// [CarbonTextField.style].
  final CarbonStyle? style;

  @override
  Widget build(BuildContext context) => RawPasswordReveal(
    focusNode: focusNode,
    builder: (context, password) => CarbonTextField(
      controller: controller,
      focusNode: focusNode,
      labelText: labelText,
      label: label,
      hintText: hintText,
      hint: hint,
      helperText: helperText,
      helper: helper,
      errorText: errorText,
      error: error,
      onChanged: onChanged,
      onSubmitted: onSubmitted,
      validator: validator,
      enabled: enabled,
      obscureText: password.obscured,
      autofillHints: autofillHints,
      keyboardType: TextInputType.visiblePassword,
      style: style,
      // Carbon's toggle: a square as high as the field, flush at its end.
      trailing: CarbonIconButton(
        style: CarbonStyle(
          minimumSize: WidgetStatePropertyAll(
            Size.square(CarbonTheme.of(context).fieldHeight),
          ),
        ),
        icon: carbonGlyph(
          context,
          password.obscured ? RawGlyph.reveal : RawGlyph.conceal,
        ),
        semanticLabel: password.toggleLabel,
        selected: !password.obscured,
        onPressed: enabled ? password.toggle : null,
      ),
    ),
  );
}

/// A text field with a fixed text before or after it, such as "https://" or
/// "kg".
///
/// ```dart
/// CarbonInputGroup(labelText: 'Weight', suffixText: 'kg', keyboardType: TextInputType.number, onChanged: setWeight)
/// ```
///
/// {@category Forms}
class CarbonInputGroup extends StatefulWidget {
  /// A field with [prefixText] and [suffixText].
  const CarbonInputGroup({
    super.key,
    this.controller,
    this.focusNode,
    this.labelText,
    this.label,
    this.hintText,
    this.hint,
    this.helperText,
    this.helper,
    this.errorText,
    this.error,
    this.prefixText,
    this.suffixText,
    this.keyboardType,
    this.inputFormatters,
    this.onChanged,
    this.enabled = true,
    this.style,
  });

  /// The text controller; null creates one.
  final TextEditingController? controller;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// The label above it.
  final String? labelText;

  /// The label above it, in place of [labelText].
  final Widget? label;

  /// Shown while it is empty.
  final String? hintText;

  /// Shown while it is empty, in place of [hintText].
  final Widget? hint;

  /// The help text under it.
  final String? helperText;

  /// The help text under it, in place of [helperText].
  final Widget? helper;

  /// The error text under it.
  final String? errorText;

  /// The error text under it, in place of [errorText].
  final Widget? error;

  /// Its style, over [CarbonThemeData.inputGroupStyle] and
  /// [CarbonThemeData.textFieldStyle], as [CarbonTextField.style].
  ///
  /// Doesn't use `iconColor` and `iconSize`. Also uses `motion`,
  /// `backgroundBuilder` and `foregroundBuilder`.
  final CarbonStyle? style;

  /// The text before the field.
  final String? prefixText;

  /// The text after the field.
  final String? suffixText;

  /// The keyboard to show.
  final TextInputType? keyboardType;

  /// Rules for what can be typed.
  final List<TextInputFormatter>? inputFormatters;

  /// Called with the new text.
  final ValueChanged<String>? onChanged;

  /// Whether it can be used.
  final bool enabled;

  @override
  State<CarbonInputGroup> createState() => _CarbonInputGroupState();
}

/// The width of the prefix or suffix [words] with its padding and its line; 0
/// for null.
double _addOnWidth(BuildContext context, TextStyle style, String? words) {
  if (words == null) return 0;
  final painter = TextPainter(
    text: TextSpan(text: words, style: style),
    textDirection: Directionality.of(context),
    textScaler: MediaQuery.textScalerOf(context),
    maxLines: 1,
  )..layout();
  final width = painter.width;
  painter.dispose();
  return width + 2 * CarbonSpacing.spacing04 + 1;
}

class _CarbonInputGroupState extends State<CarbonInputGroup> {
  TextEditingController? _ownText;
  FocusNode? _ownFocus;
  TextEditingController get _text =>
      widget.controller ?? (_ownText ??= TextEditingController());
  FocusNode get _focus =>
      widget.focusNode ??
      (_ownFocus ??= FocusNode(debugLabel: 'CarbonInputGroup'));

  @override
  void dispose() {
    _ownText?.dispose();
    _ownFocus?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = CarbonTheme.of(context);
    final c = theme.colors;
    // Off, it shows no error (Carbon's).
    final wrong =
        widget.enabled &&
        (widget.errorText != null ||
            widget.error != null ||
            RawInputDecorator.isErrorOf(context));
    final layers = [widget.style, theme.inputGroupStyle, theme.textFieldStyle];
    final rest = RawStyleOf(layers, const {});
    final style = theme.textTheme.body01
        .merge(rest.textStyle)
        .copyWith(color: widget.enabled ? c.textSecondary : c.textDisabled);
    final side = rest.side;
    final ruled = side?.style == BorderStyle.none
        ? const Color(0x00000000)
        : side?.color ?? rest.sideColor ?? c.borderStrong01;
    Widget addOn(String words) => Padding(
      padding: const EdgeInsets.symmetric(horizontal: CarbonSpacing.spacing04),
      child: Center(widthFactor: 1, child: Text(words, style: style)),
    );
    Widget rule() => Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: CarbonRule(
        color: ruled,
        width: side?.width ?? 1,
        side: CarbonSide.start,
        child: const SizedBox(width: 1),
      ),
    );
    return CarbonField(
      labelText: widget.labelText,
      label: widget.label,
      helperText: widget.helperText,
      helper: widget.helper,
      errorText: widget.errorText,
      error: widget.error,
      enabled: widget.enabled,
      focusNode: _focus,
      child: CarbonOwnFocus(
        child: CarbonFocusShown(
          node: _focus,
          builder: (context, focused, shown) => RawInputGroup(
            focusNode: _focus,
            enabled: widget.enabled,
            isError: wrong,
            builder: (context, states, child) => CarbonFieldBox(
              style: RawStyleOf(layers, states),
              enabled: widget.enabled,
              focused: focused,
              focusShown: shown,
              hovered: states.contains(WidgetState.hovered),
              isError: wrong,
              padding: EdgeInsets.zero,
              child: LayoutBuilder(
                builder: (context, box) {
                  final field = Padding(
                    // At the edge of the field, as in a text field.
                    padding: EdgeInsetsDirectional.only(
                      start: widget.prefixText == null
                          ? CarbonSpacing.spacing05
                          : 14,
                      end: widget.suffixText == null
                          ? CarbonSpacing.spacing05
                          : 14,
                    ),
                    child: Center(child: child),
                  );
                  // Add-ons that would leave the words under 120 wide (long
                  // add-ons, twice the text on a phone) stand over and under
                  // the field instead of beside it.
                  if (box.hasBoundedWidth &&
                      _addOnWidth(context, style, widget.prefixText) +
                              _addOnWidth(context, style, widget.suffixText) +
                              120 >
                          box.maxWidth) {
                    Widget line(String words) => Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: CarbonSpacing.spacing04,
                        vertical: CarbonSpacing.spacing03,
                      ),
                      child: Text(words, style: style),
                    );
                    final across = Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                      child: CarbonRule(
                        color: ruled,
                        width: side?.width ?? 1,
                        child: const SizedBox(height: 1),
                      ),
                    );
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        if (widget.prefixText != null) ...[
                          line(widget.prefixText!),
                          across,
                        ],
                        ConstrainedBox(
                          constraints: BoxConstraints(
                            minHeight: carbonGrownHeight(
                              context,
                              theme.controlHeight,
                            ),
                          ),
                          child: field,
                        ),
                        if (widget.suffixText != null) ...[
                          across,
                          line(widget.suffixText!),
                        ],
                      ],
                    );
                  }
                  return IntrinsicHeight(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        if (widget.prefixText != null) ...[
                          addOn(widget.prefixText!),
                          rule(),
                        ],
                        Expanded(child: field),
                        if (widget.suffixText != null) ...[
                          rule(),
                          addOn(widget.suffixText!),
                        ],
                      ],
                    ),
                  );
                },
              ),
            ),
            child: Semantics(
              label: widget.labelText,
              child: CarbonEditable(
                controller: _text,
                focusNode: _focus,
                hintText: widget.hintText,
                hint: widget.hint,
                enabled: widget.enabled,
                keyboardType: widget.keyboardType,
                inputFormatters: widget.inputFormatters,
                onChanged: widget.onChanged,
                textStyle: rest.textStyle,
                color: rest.foregroundColor,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// A field for a one-time code, with a box for each digit. A pasted code fills
/// all of them.
///
/// ```dart
/// CarbonOtpField(length: 6, onCompleted: verify)
/// ```
///
/// {@category Forms}
class CarbonOtpField extends StatelessWidget {
  /// A field for a code of [length] digits.
  const CarbonOtpField({
    super.key,
    this.length = 6,
    this.controller,
    this.focusNode,
    this.onChanged,
    this.onCompleted,
    this.errorText,
    this.error,
    this.obscureText = false,
    this.enabled = true,
    this.autofocus = false,
    this.semanticLabel,
    this.style,
  });

  /// How many digits the code has.
  final int length;

  /// The controller; null creates one.
  final RawOtpController? controller;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// Called with the digits typed so far.
  final ValueChanged<String>? onChanged;

  /// Called with the code once every box is filled.
  final ValueChanged<String>? onCompleted;

  /// The error text under it; the boxes get a red border.
  final String? errorText;

  /// The error text under it, in place of [errorText].
  final Widget? error;

  /// Whether the digits are hidden, as a password is.
  final bool obscureText;

  /// Whether it can be used.
  final bool enabled;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// The name for a screen reader; [RawWidgetsLocalizations.oneTimeCodeLabel]
  /// when null.
  final String? semanticLabel;

  /// The style of a box, over [CarbonThemeData.otpFieldStyle] and
  /// [CarbonThemeData.textFieldStyle]. `foregroundColor` and `textStyle` are
  /// the digit's; without a size a box is 44 by 52.
  ///
  /// Doesn't use `iconColor` and `iconSize`. Also uses `motion`,
  /// `backgroundBuilder` and `foregroundBuilder`.
  final CarbonStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = CarbonTheme.of(context);
    final c = theme.colors;
    final layers = [style, theme.otpFieldStyle, theme.textFieldStyle];
    final rest = RawStyleOf(layers, const {});
    final face = carbonIndicatorSize(rest, const Size(44, 52));
    final field = RawOtpField(
      length: length,
      controller: controller,
      focusNode: focusNode,
      onChanged: onChanged,
      onCompleted: onCompleted,
      // Off, it shows no error (Carbon's).
      isError:
          enabled &&
          (errorText != null ||
              error != null ||
              RawInputDecorator.isErrorOf(context)),
      obscureText: obscureText,
      enabled: enabled,
      autofocus: autofocus,
      semanticLabel: semanticLabel,
      layoutBuilder: (context, slots) => Wrap(
        spacing: CarbonSpacing.spacing03,
        runSpacing: CarbonSpacing.spacing03,
        children: slots,
      ),
      slotBuilder: (context, slot) => SizedBox(
        width: face.width,
        child: CarbonFieldBox(
          style: RawStyleOf(layers, {
            if (!slot.enabled) WidgetState.disabled,
            if (slot.active && slot.focused) WidgetState.focused,
            if (slot.isError) WidgetState.error,
          }),
          minHeight: face.height,
          enabled: slot.enabled,
          focused: slot.active && slot.focused,
          focusShown: slot.active && slot.focused,
          isError: slot.isError,
          padding: EdgeInsets.zero,
          child: SizedBox(
            height: face.height,
            child: Center(
              child: Text(
                slot.character.isEmpty
                    ? ''
                    : slot.obscured
                    ? '•'
                    : slot.character,
                style: theme.textTheme.bodyCompact01.tabular
                    .copyWith(fontSize: 22)
                    .merge(rest.textStyle)
                    .copyWith(
                      color: slot.enabled
                          ? rest.foregroundColor ?? c.textPrimary
                          : c.textDisabled,
                    ),
              ),
            ),
          ),
        ),
      ),
    );
    return CarbonField(
      errorText: errorText,
      error: error,
      enabled: enabled,
      child: field,
    );
  }
}

/// A field for a number, with a button to lower it and one to raise it. The Up
/// and Down keys do that too, and a button that is held repeats.
///
/// ```dart
/// CarbonNumberField(labelText: 'Copies', value: copies, min: 1, max: 9, onChanged: setCopies)
/// ```
///
/// {@category Forms}
class CarbonNumberField extends StatefulWidget {
  /// A field at [value].
  const CarbonNumberField({
    super.key,
    required this.value,
    required this.onChanged,
    this.min,
    this.max,
    this.step = 1,
    this.fractionDigits,
    this.labelText,
    this.label,
    this.helperText,
    this.helper,
    this.errorText,
    this.error,
    this.semanticLabel,
    this.focusNode,
    this.style,
  });

  /// The number; null while the field is empty.
  final double? value;

  /// Called with the new number; null disables it.
  final ValueChanged<double?>? onChanged;

  /// The lowest number; null for no limit.
  final double? min;

  /// The highest number; null for no limit.
  final double? max;

  /// How much a button changes the number.
  final double step;

  /// How many digits it shows after the decimal point.
  final int? fractionDigits;

  /// The label above it.
  final String? labelText;

  /// The label above it, in place of [labelText].
  final Widget? label;

  /// The help text under it.
  final String? helperText;

  /// The help text under it, in place of [helperText].
  final Widget? helper;

  /// The error text under it.
  final String? errorText;

  /// The error text under it, in place of [errorText].
  final Widget? error;

  /// The name for a screen reader, when there is no [labelText].
  final String? semanticLabel;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// Its style, over [CarbonThemeData.numberFieldStyle] and
  /// [CarbonThemeData.textFieldStyle], as [CarbonTextField.style]. `iconColor`,
  /// `iconSize` and `fixedSize` are for the two buttons.
  ///
  /// Also uses `motion`, `backgroundBuilder` and `foregroundBuilder`.
  final CarbonStyle? style;

  @override
  State<CarbonNumberField> createState() => _CarbonNumberFieldState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DoubleProperty('value', value))
      ..add(DoubleProperty('min', min, defaultValue: null))
      ..add(DoubleProperty('max', max, defaultValue: null));
  }
}

class _CarbonNumberFieldState extends State<CarbonNumberField> {
  FocusNode? _own;
  FocusNode get _focus =>
      widget.focusNode ?? (_own ??= FocusNode(debugLabel: 'CarbonNumberField'));

  @override
  void dispose() {
    _own?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = CarbonTheme.of(context);
    final c = theme.colors;
    final enabled = widget.onChanged != null;
    // Off, it shows no error (Carbon's).
    final wrong =
        enabled &&
        (widget.errorText != null ||
            widget.error != null ||
            RawInputDecorator.isErrorOf(context));
    final layers = [widget.style, theme.numberFieldStyle, theme.textFieldStyle];
    final rest = RawStyleOf(layers, const {});
    final key = carbonIndicatorSize(
      RawStyleOf([widget.style, theme.numberFieldStyle], const {}),
      const Size.square(40),
    );
    return CarbonField(
      labelText: widget.labelText,
      label: widget.label,
      helperText: widget.helperText,
      helper: widget.helper,
      errorText: widget.errorText,
      error: widget.error,
      enabled: enabled,
      focusNode: _focus,
      child: CarbonOwnFocus(
        child: CarbonFocusShown(
          node: _focus,
          builder: (context, focused, shown) => RawNumberField(
            value: widget.value,
            onChanged: widget.onChanged,
            min: widget.min,
            max: widget.max,
            step: widget.step,
            fractionDigits: widget.fractionDigits,
            focusNode: _focus,
            semanticLabel: widget.semanticLabel ?? widget.labelText,
            fieldBuilder: (context, field) => CarbonEditable(
              controller: field.controller,
              focusNode: field.focusNode,
              keyboardType: field.keyboardType,
              inputFormatters: field.inputFormatters,
              onEditingComplete: field.onEditingComplete,
              enabled: enabled,
              textStyle: rest.textStyle,
              color: rest.foregroundColor,
            ),
            buttonBuilder: (context, button) {
              final off = button.states.contains(WidgetState.disabled);
              final wash =
                  rest.overlayColor?.resolve(button.states) ??
                  (off
                      ? null
                      : button.states.contains(WidgetState.hovered) ||
                            button.states.contains(WidgetState.pressed)
                      ? c.fieldHoverAt(CarbonLayer.levelOf(context))
                      : null);
              // Carbon's `.cds--number__control-btn`: 40 square, the 16
              // add or subtract glyph in `icon-primary`, `field-hover`
              // under a pointer, the 2 px inset `focus` border.
              return SizedBox.fromSize(
                size: key,
                child: CarbonFocusBorder(
                  shown: button.states.contains(WidgetState.focused),
                  child: ColoredBox(
                    color: wash ?? const Color(0x00000000),
                    child: Center(
                      child: carbonGlyph(
                        context,
                        button.isIncrement ? RawGlyph.add : RawGlyph.remove,
                        size: rest.iconSize ?? 16,
                        color: off
                            ? c.iconDisabled
                            : rest.iconColor ?? c.iconPrimary,
                      ),
                    ),
                  ),
                ),
              );
            },
            layoutBuilder: (context, field, decrement, increment) =>
                MouseRegion(
                  cursor: enabled ? SystemMouseCursors.text : MouseCursor.defer,
                  // A tap beside, over or under the number is the number's.
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    excludeFromSemantics: true,
                    onTap: enabled ? _focus.requestFocus : null,
                    child: CarbonFieldBox(
                      style: RawStyleOf(layers, {
                        if (!enabled) WidgetState.disabled,
                        if (focused) WidgetState.focused,
                        if (wrong) WidgetState.error,
                      }),
                      enabled: enabled,
                      focused: focused,
                      focusShown: shown,
                      isError: wrong,
                      padding: EdgeInsets.zero,
                      // Carbon's: the value 16 in, then subtract, a 1 x 16
                      // `border-subtle` rule, add, at the end.
                      child: Row(
                        children: [
                          Expanded(
                            child: Padding(
                              padding: const EdgeInsetsDirectional.only(
                                start: CarbonSpacing.spacing05,
                                end: CarbonSpacing.spacing05,
                              ),
                              child: field,
                            ),
                          ),
                          // Carbon's `.cds--number__invalid`: WarningFilled 16
                          // before the keys.
                          if (wrong) ...[
                            CarbonIcon(
                              CarbonIcons.warningFilled,
                              size: 16,
                              color: c.supportError,
                            ),
                            const SizedBox(width: CarbonSpacing.spacing05),
                          ],
                          decrement,
                          Container(
                            width: 1,
                            height: 16,
                            // Carbon's `.cds--number__rule-divider`:
                            // border-subtle at the field's own layer.
                            color: c.borderSubtleAt(
                              CarbonLayer.levelOf(context),
                            ),
                          ),
                          increment,
                        ],
                      ),
                    ),
                  ),
                ),
          ),
        ),
      ),
    );
  }
}

/// An option of a [CarbonSelect].
///
/// {@category Forms}
@immutable
class CarbonSelectItem<T> {
  /// An option labelled [label].
  const CarbonSelectItem({
    required this.value,
    required this.label,
    this.enabled = true,
    this.child,
  });

  /// What it stands for.
  final T value;

  /// Its label, also shown in the closed field when it is chosen.
  final String label;

  /// What the list shows for it, in place of [label].
  final Widget? child;

  /// Whether it can be chosen.
  final bool enabled;
}

/// A field that opens a list to choose one option from. For a list that can be
/// searched use a [CarbonCombobox], for two or three options a
/// [CarbonRadioGroup].
///
/// ```dart
/// CarbonSelect<String>(labelText: 'Shelf', items: const [CarbonSelectItem(value: 'home', label: 'Home'), CarbonSelectItem(value: 'work', label: 'Work')], value: shelf, onChanged: setShelf)
/// ```
///
/// {@category Forms}
class CarbonSelect<T> extends StatelessWidget {
  /// A select at [value].
  const CarbonSelect({
    super.key,
    required this.items,
    required this.value,
    required this.onChanged,
    this.labelText,
    this.label,
    this.hintText,
    this.hint,
    this.helperText,
    this.helper,
    this.errorText,
    this.error,
    this.semanticLabel,
    this.style,
    this.menuStyle,
  });

  /// The options.
  final List<CarbonSelectItem<T>> items;

  /// The value of the chosen option; null when there is none.
  final T? value;

  /// Called with the value that is chosen; null disables it.
  final ValueChanged<T>? onChanged;

  /// The label above it.
  final String? labelText;

  /// The label above it, in place of [labelText].
  final Widget? label;

  /// Shown while nothing is chosen.
  final String? hintText;

  /// Shown while nothing is chosen, in place of [hintText].
  final Widget? hint;

  /// The help text under it.
  final String? helperText;

  /// The help text under it, in place of [helperText].
  final Widget? helper;

  /// The error text under it.
  final String? errorText;

  /// The error text under it, in place of [errorText].
  final Widget? error;

  /// The name for a screen reader, when there is no [labelText].
  final String? semanticLabel;

  /// The style of the field, over [CarbonThemeData.selectStyle] and
  /// [CarbonThemeData.textFieldStyle], as [CarbonTextField.style].
  ///
  /// Also uses `mouseCursor`, `motion`, `backgroundBuilder`,
  /// `foregroundBuilder` and `tapTargetSize`.
  final CarbonStyle? style;

  /// The style of the list, over [CarbonThemeData.menuStyle], as
  /// [CarbonMenu.style]. The height of `maximumSize` is that of the open list,
  /// 360 when null.
  final CarbonStyle? menuStyle;

  @override
  Widget build(BuildContext context) {
    final theme = CarbonTheme.of(context);
    final chosen = items.where((i) => i.value == value).firstOrNull;
    final change = onChanged;
    final menu = [menuStyle, theme.menuStyle];
    final panel = RawStyleOf(menu, const {});
    return CarbonField(
      labelText: labelText,
      label: label,
      helperText: helperText,
      helper: helper,
      errorText: errorText,
      error: error,
      enabled: change != null,
      child: CarbonOwnFocus(
        child: RawPopover(
          motion: RawMotion.spring(
            dampingRatio: CarbonMotion.of(context).panelSpring.dampingRatio,
            stiffness: CarbonMotion.of(context).panelSpring.stiffness,
          ),
          arrowKeyNavigation: true,
          semanticLabel: labelText ?? semanticLabel,
          placement: const RawPopoverPlacement(
            // Carbon's list hangs from its field.
            gap: 0,
            margin: CarbonSpacing.spacing03,
            maxWidth: 480,
          ),
          anchorBuilder: (context, anchor) => RawSelectKeys(
            isOpen: anchor.isOpen,
            onOpen: change == null ? null : anchor.open,
            child: CarbonPickerBox(
              styles: [style, theme.selectStyle, theme.textFieldStyle],
              onPressed: change == null ? null : anchor.toggle,
              icon: carbonListArrow(
                context,
                open: anchor.isOpen,
                child: carbonGlyph(context, RawGlyph.dropdown),
              ),
              text: chosen?.label,
              hint: hintText,
              hintWidget: hint,
              hintIsLabel: true,
              isError:
                  errorText != null ||
                  error != null ||
                  RawInputDecorator.isErrorOf(context),
              open: anchor.isOpen,
              // The field's own label names it; this only when it has none.
              semanticLabel: labelText == null ? semanticLabel : null,
            ),
          ),
          overlayBuilder: (context, info) => CarbonPanelReveal(
            animation: info.animation,
            below: info.side != RawPopoverSide.above,
            child: CarbonPanel(
              style: panel,
              maxHeight: carbonMenuHeight(panel, info.maxSize.height),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (final item in items)
                    RawButton(
                      onPressed: !item.enabled
                          ? null
                          : () {
                              info.close();
                              change?.call(item.value);
                            },
                      autofocus: item.value == value,
                      selected: item.value == value,
                      semanticSelected: item.value == value,
                      semanticLabel: item.label,
                      excludeSemantics: true,
                      mouseCursor: carbonCursor(menu),
                      builder: (_, states, _) => Builder(
                        builder: (context) => CarbonMenuRow(
                          styles: menu,
                          label: item.label,
                          enabled: item.enabled,
                          content: item.child,
                          selected: item.value == value,
                          // Carbon's outline stands on the value as the list
                          // opens, with a press too, and goes with the keys;
                          // the pointer's row fills by itself.
                          focused: chosen == null
                              ? states.contains(WidgetState.focused)
                              : Focus.of(context).hasPrimaryFocus,
                          isOption: true,
                          highlighted:
                              states.contains(WidgetState.hovered) ||
                              states.contains(WidgetState.pressed),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<T>('value', value))
      ..add(IntProperty('items', items.length));
  }
}

/// A field to type in, with a list of the [options] that fit. For a few options
/// use a [CarbonSelect].
///
/// ```dart
/// CarbonCombobox<String>(labelText: 'Author', options: authors, onSelected: setAuthor)
/// ```
///
/// {@category Forms}
class CarbonCombobox<T extends Object> extends StatefulWidget {
  /// A combobox with [options].
  const CarbonCombobox({
    super.key,
    required this.options,
    this.onSelected,
    this.value,
    this.displayStringForOption = _defaultLabel,
    this.optionBuilder,
    this.labelText,
    this.label,
    this.hintText,
    this.hint,
    this.helperText,
    this.helper,
    this.errorText,
    this.error,
    this.requireSelection = false,
    this.enabled = true,
    this.focusNode,
    this.style,
    this.menuStyle,
  });

  static String _defaultLabel(Object option) => option.toString();

  /// The options.
  final Iterable<T> options;

  /// Called with the option that is chosen.
  final ValueChanged<T>? onSelected;

  /// The chosen option, whose text the field shows.
  final T? value;

  /// The text of an option.
  final String Function(T option) displayStringForOption;

  /// Builds what the list shows for an option, in place of its text. The search
  /// and a screen reader still use the text.
  final Widget Function(BuildContext context, T option)? optionBuilder;

  /// The label above it.
  final String? labelText;

  /// The label above it, in place of [labelText].
  final Widget? label;

  /// Shown while it is empty.
  final String? hintText;

  /// Shown while it is empty, in place of [hintText].
  final Widget? hint;

  /// The help text under it.
  final String? helperText;

  /// The help text under it, in place of [helperText].
  final Widget? helper;

  /// The error text under it.
  final String? errorText;

  /// The error text under it, in place of [errorText].
  final Widget? error;

  /// Whether the text has to be one of the [options] in the end; otherwise any
  /// text is allowed.
  final bool requireSelection;

  /// Whether it can be used.
  final bool enabled;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// The style of the field, over [CarbonThemeData.comboboxStyle] and
  /// [CarbonThemeData.textFieldStyle], as [CarbonTextField.style].
  ///
  /// Also uses `motion`, `backgroundBuilder` and `foregroundBuilder`.
  final CarbonStyle? style;

  /// The style of the list, over [CarbonThemeData.menuStyle], as
  /// [CarbonSelect.menuStyle].
  final CarbonStyle? menuStyle;

  @override
  State<CarbonCombobox<T>> createState() => _CarbonComboboxState<T>();
}

class _CarbonComboboxState<T extends Object> extends State<CarbonCombobox<T>> {
  // Whether a pointer rests on the field.
  bool _hovered = false;
  final _keys = CarbonListKeys();
  FocusNode? _own;
  FocusNode get _focus =>
      widget.focusNode ?? (_own ??= FocusNode(debugLabel: 'CarbonCombobox'));

  @override
  void dispose() {
    _own?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = CarbonTheme.of(context);
    final c = theme.colors;
    final layers = [widget.style, theme.comboboxStyle, theme.textFieldStyle];
    final rest = RawStyleOf(layers, const {});
    final menu = [widget.menuStyle, theme.menuStyle];
    final panel = RawStyleOf(menu, const {});
    // Off, it shows no error (Carbon's).
    final wrong =
        widget.enabled &&
        (widget.errorText != null ||
            widget.error != null ||
            RawInputDecorator.isErrorOf(context));
    return CarbonField(
      labelText: widget.labelText,
      label: widget.label,
      helperText: widget.helperText,
      helper: widget.helper,
      errorText: widget.errorText,
      error: widget.error,
      enabled: widget.enabled,
      focusNode: _focus,
      child: CarbonOwnFocus(
        child: RawCombobox<T>(
          options: widget.options,
          value: widget.value,
          onSelected: widget.onSelected,
          displayStringForOption: widget.displayStringForOption,
          requireSelection: widget.requireSelection,
          focusNode: _focus,
          semanticLabel: widget.labelText,
          fieldBuilder: (context, field) => CarbonFocusShown(
            node: field.focusNode,
            // A list box's field takes `field-hover` under a pointer
            // (`.cds--list-box:hover`).
            builder: (context, focused, shown) => MouseRegion(
              onEnter: (_) => setState(() => _hovered = true),
              onExit: (_) => setState(() => _hovered = false),
              // A press on the chevron, or beside the words, is the field's.
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                excludeFromSemantics: true,
                onTap: widget.enabled ? field.focusNode.requestFocus : null,
                child: CarbonFieldBox(
                  style: RawStyleOf(layers, {
                    if (!widget.enabled) WidgetState.disabled,
                    if (focused) WidgetState.focused,
                    if (_hovered) WidgetState.hovered,
                    if (wrong) WidgetState.error,
                  }),
                  enabled: widget.enabled,
                  focused: focused,
                  focusShown: shown,
                  hovered: _hovered,
                  isError: wrong,
                  // The value 16 in, as a text field's (`.cds--list-box__field`):
                  // in a form the values stand on one line. The chevron's
                  // middle stands 24 from the end, a 16 glyph 16 in
                  // (`.cds--list-box__menu-icon`), on a date field's calendar.
                  padding: EdgeInsetsDirectional.only(
                    start: CarbonSpacing.spacing05,
                    end: math.max(0, 24 - (rest.iconSize ?? 18) / 2),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: _keys.line(
                          field,
                          hasValue: widget.value != null,
                          onMoved: () => setState(() {}),
                          builder: (submit) => CarbonEditable(
                            controller: field.controller,
                            focusNode: field.focusNode,
                            hintText: widget.hintText,
                            hint: widget.hint,
                            enabled: widget.enabled,
                            onEditingComplete: submit,
                            textStyle: rest.textStyle,
                            color: rest.foregroundColor,
                          ),
                        ),
                      ),
                      // Carbon's `.cds--list-box__invalid-icon`: WarningFilled
                      // before the chevron.
                      if (wrong) ...[
                        CarbonIcon(
                          CarbonIcons.warningFilled,
                          size: 16,
                          color: c.supportError,
                        ),
                        const SizedBox(width: CarbonSpacing.spacing03),
                      ],
                      carbonListArrow(
                        context,
                        open: field.isOpen,
                        child: carbonGlyph(
                          context,
                          CarbonGlyph.combobox,
                          size: rest.iconSize ?? 18,
                          color: widget.enabled
                              ? rest.iconColor ?? c.textSecondary
                              : c.textDisabled,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          optionBuilder: (context, option, states) => CarbonMenuRow(
            styles: menu,
            label: widget.displayStringForOption(option),
            enabled: !states.contains(WidgetState.disabled),
            selected: option == widget.value,
            content: widget.optionBuilder?.call(context, option),
            focused:
                states.contains(WidgetState.focused) &&
                _keys.isShown(hasValue: widget.value != null),
            isOption: true,
            highlighted: states.contains(WidgetState.hovered),
          ),
          motion: _listMotion(context),
          surfaceBuilder: (context, list) => CarbonPanelReveal(
            animation: RawCombobox.animationOf(context),
            below: RawCombobox.sideOf(context) != RawPopoverSide.above,
            child: CarbonPanel(style: panel, child: list),
          ),
          emptyBuilder: (context) => Padding(
            padding: const EdgeInsets.all(CarbonSpacing.spacing04),
            child: Text(
              RawWidgetsLocalizations.of(context).noResultsLabel,
              style: theme.textTheme.helperText01,
            ),
          ),
        ),
      ),
    );
  }
}

/// A field for several values, each shown as a tag with a button that removes
/// it. Typing shows the [options] that fit; with [onCreate] a new tag can be
/// typed too.
///
/// Enter or a comma ends a tag, and Backspace in the empty field removes the
/// last one.
///
/// ```dart
/// CarbonTagInput<String>(labelText: 'Shelves', values: shelves, options: const ['Fiction', 'Poetry'], onCreate: (text) => text, onChanged: setShelves)
/// ```
///
/// {@category Forms}
class CarbonTagInput<T extends Object> extends StatefulWidget {
  /// A field with [values] as its tags.
  const CarbonTagInput({
    super.key,
    required this.values,
    required this.onChanged,
    this.options = const [],
    this.onCreate,
    this.displayStringForOption = _defaultLabel,
    this.optionBuilder,
    this.search,
    this.debounceDuration,
    this.labelText,
    this.label,
    this.semanticLabel,
    this.hintText,
    this.hint,
    this.helperText,
    this.helper,
    this.errorText,
    this.error,
    this.maxTags,
    this.focusNode,
    this.style,
    this.menuStyle,
  });

  static String _defaultLabel(Object option) => option.toString();

  /// The values that are chosen.
  final List<T> values;

  /// Called with the new values.
  final ValueChanged<List<T>> onChanged;

  /// The options.
  final Iterable<T> options;

  /// Makes a value from a typed text; null allows only the [options].
  final T? Function(String text)? onCreate;

  /// The text of a value.
  final String Function(T value) displayStringForOption;

  /// Builds what the list shows for an option, in place of its text. The search
  /// and a screen reader still use the text.
  final Widget Function(BuildContext context, T option)? optionBuilder;

  /// Finds the options for what is typed, in place of [options], such as on a
  /// server. The list shows that it loads, and when it fails a button to try
  /// again.
  final RawOptionSearch<T>? search;

  /// How long typing must pause before [search] runs; null runs it at once.
  final Duration? debounceDuration;

  /// The label above it.
  final String? labelText;

  /// The label above it, in place of [labelText].
  final Widget? label;

  /// The name for a screen reader; null uses [labelText].
  final String? semanticLabel;

  /// Shown while it is empty.
  final String? hintText;

  /// Shown while it is empty, in place of [hintText].
  final Widget? hint;

  /// The help text under it.
  final String? helperText;

  /// The help text under it, in place of [helperText].
  final Widget? helper;

  /// The error text under it.
  final String? errorText;

  /// The error text under it, in place of [errorText].
  final Widget? error;

  /// How many tags are allowed; null for no limit.
  final int? maxTags;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// The style of the field, over [CarbonThemeData.tagInputStyle] and
  /// [CarbonThemeData.textFieldStyle], as [CarbonTextField.style]. The tags use
  /// [CarbonThemeData.tagStyle].
  ///
  /// Doesn't use `iconColor` and `iconSize`. Also uses `motion`,
  /// `backgroundBuilder` and `foregroundBuilder`.
  final CarbonStyle? style;

  /// The style of the list, over [CarbonThemeData.menuStyle], as
  /// [CarbonSelect.menuStyle].
  final CarbonStyle? menuStyle;

  @override
  State<CarbonTagInput<T>> createState() => _CarbonTagInputState<T>();
}

class _CarbonTagInputState<T extends Object> extends State<CarbonTagInput<T>> {
  // Whether a pointer rests on the field.
  bool _hovered = false;
  final _keys = CarbonListKeys();
  FocusNode? _own;
  FocusNode get _focus =>
      widget.focusNode ?? (_own ??= FocusNode(debugLabel: 'CarbonTagInput'));

  @override
  void dispose() {
    _own?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = CarbonTheme.of(context);
    final c = theme.colors;
    final words = RawWidgetsLocalizations.of(context);
    final layers = [widget.style, theme.tagInputStyle, theme.textFieldStyle];
    final rest = RawStyleOf(layers, const {});
    // A line of tags is 32, and the field no higher than another with it.
    final room = ((theme.fieldHeight - 32) / 2).clamp(0.0, 7.0);
    final menu = [widget.menuStyle, theme.menuStyle];
    final panel = RawStyleOf(menu, const {});
    final wrong =
        widget.errorText != null ||
        widget.error != null ||
        RawInputDecorator.isErrorOf(context);
    return CarbonField(
      labelText: widget.labelText,
      label: widget.label,
      helperText: widget.helperText,
      helper: widget.helper,
      errorText: widget.errorText,
      error: widget.error,
      focusNode: _focus,
      child: CarbonOwnFocus(
        child: CarbonFocusShown(
          node: _focus,
          builder: (context, focused, shown) => RawTagInput<T>(
            values: widget.values,
            onChanged: widget.onChanged,
            options: widget.options,
            onCreate: widget.onCreate,
            displayStringForOption: widget.displayStringForOption,
            search: widget.search,
            debounceDuration: widget.debounceDuration,
            loadingBuilder: widget.search == null ? null : carbonSearchLoading,
            errorBuilder: widget.search == null
                ? null
                : (context, error) => carbonSearchFailed(context, error, menu),
            maxTags: widget.maxTags,
            focusNode: _focus,
            semanticLabel: widget.semanticLabel ?? widget.labelText,
            fieldBuilder: (context, field) => _keys.line(
              field,
              hasValue: false,
              onMoved: () => setState(() {}),
              builder: (submit) => Semantics(
                // A label above it names the field already.
                label: widget.labelText == null && widget.label == null
                    ? widget.semanticLabel
                    : null,
                child: CarbonEditable(
                  controller: field.controller,
                  focusNode: field.focusNode,
                  hintText: widget.values.isEmpty ? widget.hintText : null,
                  hint: widget.values.isEmpty ? widget.hint : null,
                  onEditingComplete: submit,
                  minHeight: 32,
                  textStyle: rest.textStyle,
                  color: rest.foregroundColor,
                ),
              ),
            ),
            optionBuilder: (context, option, states) => CarbonMenuRow(
              styles: menu,
              label: widget.displayStringForOption(option),
              enabled: !states.contains(WidgetState.disabled),
              content: widget.optionBuilder?.call(context, option),
              focused:
                  states.contains(WidgetState.focused) &&
                  _keys.isShown(hasValue: false),
              isOption: true,
              highlighted: states.contains(WidgetState.hovered),
            ),
            motion: _listMotion(context),
            surfaceBuilder: (context, list) => CarbonPanelReveal(
              animation: RawCombobox.animationOf(context),
              below: RawCombobox.sideOf(context) != RawPopoverSide.above,
              child: CarbonPanel(style: panel, child: list),
            ),
            tagBuilder: (context, value, tag) {
              final label = widget.displayStringForOption(value);
              final chip = RawStyleOf(
                [theme.tagStyle],
                {if (tag.focused) WidgetState.focused},
              );
              return tag.withRemoveTarget(
                CarbonFrame(
                  decoration: carbonStyledDecoration(
                    theme,
                    chip,
                    CarbonDecoration(
                      fill: CarbonColors.mix(c.interactive, 0.1, c.layer01),
                      edge: c.interactive,
                      stroke: 1.2,
                    ),
                    corners: const RawCorners.all(RawCorner.none),
                    size: const Size(80, 30),
                  ),
                  child: Padding(
                    padding: const EdgeInsetsDirectional.only(start: 10),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        CarbonFocusBorder(
                          shown: tag.focused,
                          child: RawCapCenter(
                            capHeightFactor:
                                theme.textTheme.textCapHeightFactor,
                            child: Text(
                              label,
                              style: theme.textTheme.helperText01
                                  .merge(chip.textStyle)
                                  .copyWith(
                                    color:
                                        chip.foregroundColor ?? c.textPrimary,
                                  ),
                            ),
                          ),
                        ),
                        RawButton(
                          onPressed: tag.onDeleted,
                          semanticLabel: '${words.deleteButtonTooltip} $label',
                          excludeSemantics: true,
                          mouseCursor: carbonCursor(const []),
                          // Carbon's `.cds--tag__close-icon`: a wash under a
                          // pointer, deeper while held.
                          builder: (context, states, _) => ColoredBox(
                            color: states.contains(WidgetState.pressed)
                                ? c.backgroundActive
                                : states.contains(WidgetState.hovered)
                                ? c.backgroundHover
                                : const Color(0x00000000),
                            child: SizedBox.square(
                              dimension: 30,
                              child: carbonGlyph(
                                context,
                                RawGlyph.clear,
                                size: chip.iconSize ?? 14,
                                color: chip.iconColor ?? c.textSecondary,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                // For a finger it reaches past the tag, which stays as high.
                minSize: Size.square(
                  math.max(
                    theme.metrics.smallButtonHeight,
                    RawTapTargets.of(context).sizeOn().height,
                  ),
                ),
              );
            },
            // A list box's field takes `field-hover` under a pointer
            // (`.cds--list-box:hover`).
            layoutBuilder: (context, tags, field) => MouseRegion(
              onEnter: (_) => setState(() => _hovered = true),
              onExit: (_) => setState(() => _hovered = false),
              child: CarbonFieldBox(
                style: RawStyleOf(layers, {
                  if (focused) WidgetState.focused,
                  if (_hovered) WidgetState.hovered,
                  if (wrong) WidgetState.error,
                }),
                focused: focused,
                focusShown: shown,
                hovered: _hovered,
                isError: wrong,
                // Its hint and its first tag begin where a text field's words
                // do.
                padding: EdgeInsetsDirectional.fromSTEB(16, room, 8, room),
                child: Row(
                  children: [
                    Expanded(
                      child: Wrap(
                        spacing: CarbonSpacing.spacing03,
                        runSpacing: CarbonSpacing.spacing03,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          ...tags,
                          ConstrainedBox(
                            // The hint of an empty field has the whole line.
                            constraints: tags.isEmpty
                                ? const BoxConstraints(
                                    minWidth: double.infinity,
                                  )
                                : const BoxConstraints(
                                    minWidth: 120,
                                    maxWidth: 480,
                                  ),
                            child: IntrinsicWidth(child: field),
                          ),
                        ],
                      ),
                    ),
                    // Carbon's `.cds--list-box__invalid-icon`: WarningFilled
                    // at the field's end.
                    if (wrong) ...[
                      const SizedBox(width: CarbonSpacing.spacing03),
                      Padding(
                        padding: const EdgeInsetsDirectional.only(end: 8),
                        child: CarbonIcon(
                          CarbonIcons.warningFilled,
                          size: 16,
                          color: c.supportError,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// A place to choose files, with the chosen ones below it.
///
/// It doesn't open or read files itself: [onPressed] opens your app's file
/// chooser. Dropping files is up to your app too; set [dragging] while one is
/// over it.
///
/// ```dart
/// CarbonFileUpload(buttonLabel: const Text('Choose a file'), files: names, onPressed: chooseFiles, onRemoved: removeFile)
/// ```
///
/// {@category Forms}
class CarbonFileUpload extends StatelessWidget {
  /// A place for files, with [files] below it.
  const CarbonFileUpload({
    super.key,
    required this.onPressed,
    required this.buttonLabel,
    this.files = const [],
    this.onRemoved,
    this.labelText,
    this.label,
    this.message,
    this.helperText,
    this.helper,
    this.errorText,
    this.error,
    this.dragging = false,
    this.style,
  });

  /// Called when pressed, to open a file chooser; null disables it.
  final VoidCallback? onPressed;

  /// The names of the chosen files.
  final List<String> files;

  /// Called with the index of the file to remove; null leaves the buttons out.
  final ValueChanged<int>? onRemoved;

  /// The label above it.
  final String? labelText;

  /// The label above it, in place of [labelText].
  final Widget? label;

  /// A text above it, such as which files are allowed.
  final Widget? message;

  /// What it says inside, such as "Choose a file".
  final Widget buttonLabel;

  /// The help text under it.
  final String? helperText;

  /// The help text under it, in place of [helperText].
  final Widget? helper;

  /// The error text under it.
  final String? errorText;

  /// The error text under it, in place of [errorText].
  final Widget? error;

  /// Whether a file is being dragged over it, which gives it a focus border.
  final bool dragging;

  /// Its style, over [CarbonThemeData.fileUploadStyle]. The files below don't
  /// use it.
  ///
  /// Doesn't use `iconColor`, `shape`, `borderRadius`, `corners`, `iconSize`,
  /// `shadows` and `overlayColor`. Also uses `mouseCursor`.
  final CarbonStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = CarbonTheme.of(context);
    final c = theme.colors;
    final words = RawWidgetsLocalizations.of(context);
    final enabled = onPressed != null;
    final wrong =
        errorText != null ||
        error != null ||
        RawInputDecorator.isErrorOf(context);
    final title = label ?? (labelText == null ? null : Text(labelText!));
    return CarbonField(
      // Carbon's file uploader titles it in heading-compact-01.
      label: title == null
          ? null
          : DefaultTextStyle.merge(
              style: theme.textTheme.headingCompact01.copyWith(
                color: enabled ? c.textPrimary : c.textDisabled,
              ),
              child: title,
            ),
      helperText: helperText,
      helper: helper,
      errorText: errorText,
      error: error,
      enabled: enabled,
      mergeSemantics: false,
      child: CarbonOwnFocus(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            if (message case final message?)
              Padding(
                padding: const EdgeInsets.only(bottom: CarbonSpacing.spacing05),
                child: carbonText(
                  message,
                  style: theme.textTheme.bodyCompact01.copyWith(
                    color: enabled ? c.textSecondary : c.textDisabled,
                  ),
                ),
              ),
            RawButton(
              onPressed: onPressed,
              semanticLabel: carbonTextOf(buttonLabel),
              excludeSemantics: true,
              isError: wrong && enabled,
              mouseCursor: carbonCursor([style, theme.fileUploadStyle]),
              builder: (context, states, _) {
                final layered = RawStyleOf(
                  [style, theme.fileUploadStyle],
                  {...states, if (wrong) WidgetState.error},
                );
                final side = layered.side;
                final lit =
                    enabled &&
                    (states.contains(WidgetState.hovered) ||
                        states.contains(WidgetState.focused));
                final ink = !enabled
                    ? c.textDisabled
                    : states.contains(WidgetState.pressed)
                    ? c.textPrimary
                    : layered.foregroundColor ?? c.linkPrimary;
                return ConstrainedBox(
                  // Carbon's box: 96 high, as wide as it may be up to 320.
                  constraints: carbonConstraints(
                    layered,
                    minHeight: 96,
                    maxWidth: carbonRem(context, 320),
                  ),
                  child: SizedBox(
                    width: double.infinity,
                    child: CarbonFocusBorder(
                      shown: lit || (enabled && dragging),
                      child: CustomPaint(
                        painter: _DashedBox(
                          color: side?.style == BorderStyle.none
                              ? const Color(0x00000000)
                              : carbonLineColor(
                                  layered,
                                  wrong
                                      ? c.supportError
                                      : enabled
                                      ? c.borderStrong01
                                      : c.buttonDisabled,
                                )!,
                          stroke: side?.width ?? theme.stroke,
                          fill: layered.backgroundColor,
                        ),
                        child: Padding(
                          padding: carbonPadding(
                            layered,
                            context,
                            const EdgeInsets.all(CarbonSpacing.spacing05),
                          ),
                          child: Align(
                            alignment: AlignmentDirectional.topStart,
                            child: carbonText(
                              buttonLabel,
                              style: theme.textTheme.bodyCompact01
                                  .merge(layered.textStyle)
                                  .copyWith(
                                    color: ink,
                                    decoration: lit
                                        ? TextDecoration.underline
                                        : TextDecoration.none,
                                    decorationColor: ink,
                                  ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
            for (final (i, name) in files.indexed)
              Padding(
                padding: const EdgeInsets.only(top: CarbonSpacing.spacing03),
                // Carbon's selected file: a layer row up to 320, its name
                // 16 in, a 24 key 12 from its end.
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    maxWidth: carbonRem(context, 320),
                    minHeight: theme.fieldHeight,
                  ),
                  child: ColoredBox(
                    color: CarbonLayer.colorOf(context),
                    child: Row(
                      children: [
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsetsDirectional.only(
                              start: CarbonSpacing.spacing05,
                              end: CarbonSpacing.spacing03,
                            ),
                            child: Text(
                              name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.bodyCompact01.copyWith(
                                color: c.textPrimary,
                              ),
                            ),
                          ),
                        ),
                        if (onRemoved != null)
                          Padding(
                            padding: const EdgeInsetsDirectional.only(
                              end: CarbonSpacing.spacing04,
                            ),
                            child: CarbonIconButton(
                              style: const CarbonStyle(
                                minimumSize: WidgetStatePropertyAll(
                                  Size.square(24),
                                ),
                              ),
                              icon: carbonGlyph(context, RawGlyph.clear),
                              semanticLabel:
                                  '${words.deleteButtonTooltip} $name',
                              onPressed: () => onRemoved!(i),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

// A rule drawn in dashes round a box, the box drawn by hand: the
// dashes follow its wander.
class _DashedBox extends CustomPainter {
  const _DashedBox({required this.color, required this.stroke, this.fill});

  final Color color;
  final double stroke;
  final Color? fill;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = (Offset.zero & size).deflate(stroke / 2);
    if (rect.isEmpty) return;
    if (fill case final plane?) {
      canvas.drawRect(Offset.zero & size, Paint()..color = plane);
    }
    final pen = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.butt;
    final dashes = Path();
    for (final metric in (Path()..addRect(rect)).computeMetrics()) {
      // Chrome's dashed border: dashes and gaps three strokes long.
      for (var d = 0.0; d < metric.length; d += 6 * stroke) {
        dashes.addPath(
          metric.extractPath(d, math.min(d + 3 * stroke, metric.length)),
          Offset.zero,
        );
      }
    }
    canvas.drawPath(dashes, pen);
  }

  @override
  bool shouldRepaint(_DashedBox old) =>
      old.color != color || old.stroke != stroke || old.fill != fill;
}

// As the list of a CarbonSelect.
RawMotion _listMotion(BuildContext context) {
  final spring = CarbonMotion.of(context).panelSpring;
  return RawMotion.spring(
    dampingRatio: spring.dampingRatio,
    stiffness: spring.stiffness,
  );
}
