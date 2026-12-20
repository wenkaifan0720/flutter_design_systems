/// Carbon's other fields: search, a password with a reveal key, words with
/// add-ons, a one-time code, a number with steps, a select, a combobox,
/// tags and a file box. Each stands as Carbon's field does: the next plane
/// up on a rule along its foot, the rule 2 px in the accent with focus.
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
import 'parts/menu.dart';
import 'parts/styled.dart';
import 'layer.dart';
import 'text_field.dart';
import 'theme.dart';

/// A search field: a magnifier at its start, a key that clears the text
/// at its end once there are some. Built on [CarbonTextField].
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

  /// The text; the field keeps its own when null.
  final TextEditingController? controller;

  /// Its focus node.
  final FocusNode? focusNode;

  /// The text in an empty field.
  final String? hintText;

  /// Shown while it is empty, in place of [hintText].
  final Widget? hint;

  /// The text over the field.
  final String? labelText;

  /// What the field is, drawn over it in place of [labelText].
  final Widget? label;

  /// Its name for a screen reader when there is no [labelText]; the
  /// localized "Search" when both are null.
  final String? semanticLabel;

  /// Called as the text changes (and with an empty string when cleared).
  final ValueChanged<String>? onChanged;

  /// Called when the reader submits.
  final ValueChanged<String>? onSubmitted;

  /// Whether it takes input.
  final bool enabled;

  /// Whether it takes focus when it first appears.
  final bool autofocus;

  /// Overrides, over [CarbonThemeData.textFieldStyle], as
  /// [CarbonTextField.style] reads them: the magnifier and the clear key
  /// take its glyph slots.
  ///
  /// Reads only `fill`, `foreground`, `iconColor`, `edge`, `overlay`, `side`,
  /// `shape`, `borderRadius`, `corners`, `padding`, `minimumSize`,
  /// `maximumSize`, `fixedSize`, `textStyle`, `iconSize`, `mouseCursor`,
  /// `shadows`, `motion`, `backgroundBuilder` and `foregroundBuilder`.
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
    return CarbonTextField(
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
    );
  }
}

/// A password field: the text hidden as dots, an eye at its end that shows
/// them (and hides them again). Built on [CarbonTextField] and ui_core's
/// `RawPasswordReveal`.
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

  /// The text; the field keeps its own when null.
  final TextEditingController? controller;

  /// Its focus node.
  final FocusNode? focusNode;

  /// The text over the field.
  final String? labelText;

  /// What the field is, drawn over it in place of [labelText].
  final Widget? label;

  /// The text in an empty field.
  final String? hintText;

  /// Shown while it is empty, in place of [hintText].
  final Widget? hint;

  /// Help under it.
  final String? helperText;

  /// Help under it, in place of [helperText].
  final Widget? helper;

  /// What is wrong, under it.
  final String? errorText;

  /// What is wrong, under it, in place of [errorText]; given, the field is
  /// wrong.
  final Widget? error;

  /// Called as the text changes.
  final ValueChanged<String>? onChanged;

  /// Called when the reader submits.
  final ValueChanged<String>? onSubmitted;

  /// Checks the text in a `RawForm`.
  final FormFieldValidator<String>? validator;

  /// Whether it takes input.
  final bool enabled;

  /// What autofill may offer.
  final Iterable<String>? autofillHints;

  /// Overrides, over [CarbonThemeData.textFieldStyle], as
  /// [CarbonTextField.style] reads them: the eye at its end takes its glyph
  /// slots.
  ///
  /// Reads only `fill`, `foreground`, `iconColor`, `edge`, `overlay`, `side`,
  /// `shape`, `borderRadius`, `corners`, `padding`, `minimumSize`,
  /// `maximumSize`, `fixedSize`, `textStyle`, `iconSize`, `mouseCursor`,
  /// `shadows`, `motion`, `backgroundBuilder` and `foregroundBuilder`.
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

/// Words with add-ons: a [prefixText] and a [suffixText] in cells of their
/// own inside the field's box, a rule between ("https://", ".com",
/// "kg"). The box takes the focus of the text inside it.
///
/// ```dart
/// CarbonInputGroup(labelText: 'Weight', suffixText: 'kg', keyboardType: TextInputType.number, onChanged: setWeight)
/// ```
///
/// {@category Forms}
class CarbonInputGroup extends StatefulWidget {
  /// Words with add-ons.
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

  /// The text; the field keeps its own when null.
  final TextEditingController? controller;

  /// Its focus node.
  final FocusNode? focusNode;

  /// The text over the field.
  final String? labelText;

  /// What the field is, drawn over it in place of [labelText].
  final Widget? label;

  /// The text in an empty field.
  final String? hintText;

  /// Shown while it is empty, in place of [hintText].
  final Widget? hint;

  /// Help under it.
  final String? helperText;

  /// Help under it, in place of [helperText].
  final Widget? helper;

  /// What is wrong, under it.
  final String? errorText;

  /// What is wrong, under it, in place of [errorText]; given, the field is
  /// wrong.
  final Widget? error;

  /// Overrides, over [CarbonThemeData.inputGroupStyle] (then
  /// [CarbonThemeData.textFieldStyle]), for its state: the box's fill,
  /// overlay, line (and the rules beside the add-ons: [RawStyle.side], else
  /// [RawStyle.sideColor]), outline, shadows, space and size, as
  /// [CarbonTextField.style] reads them; the text ([RawStyle.foregroundColor],
  /// [RawStyle.textStyle]; the add-ons take the style, in the muted
  /// text colour) and the layers under and over it.
  ///
  /// Reads only `fill`, `foreground`, `edge`, `overlay`, `side`, `shape`,
  /// `borderRadius`, `corners`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize`, `textStyle`, `shadows`, `motion`, `backgroundBuilder` and
  /// `foregroundBuilder`.
  final CarbonStyle? style;

  /// The add-on before the text.
  final String? prefixText;

  /// The add-on after the text.
  final String? suffixText;

  /// The keyboard to show.
  final TextInputType? keyboardType;

  /// Rules for what may be entered.
  final List<TextInputFormatter>? inputFormatters;

  /// Called as the text changes.
  final ValueChanged<String>? onChanged;

  /// Whether it takes input.
  final bool enabled;

  @override
  State<CarbonInputGroup> createState() => _CarbonInputGroupState();
}

/// How wide an add-on of [words] stands beside the field, with its padding
/// and its rule: 0 when there is none.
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
                    padding: const EdgeInsets.symmetric(horizontal: 14),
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

/// A one-time code: one cell per figure, side by side, the cell the next
/// figure goes in on a 2 px accent rule. Typing fills
/// them in turn; a paste fills them all. With [errorText] every box is
/// drawn in the danger text colour and the text stands under them, as under every
/// Carbon field.
///
/// ```dart
/// CarbonOtpField(length: 6, onCompleted: verify)
/// ```
///
/// {@category Forms}
class CarbonOtpField extends StatelessWidget {
  /// A code of [length] figures.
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

  /// How many figures.
  final int length;

  /// Holds the figures; the field keeps its own when null.
  final RawOtpController? controller;

  /// Its focus node.
  final FocusNode? focusNode;

  /// Called as the figures change.
  final ValueChanged<String>? onChanged;

  /// Called once every box holds a figure.
  final ValueChanged<String>? onCompleted;

  /// What is wrong with the code, under the boxes, each drawn in the
  /// danger text colour; null: nothing.
  final String? errorText;

  /// What is wrong, under it, in place of [errorText]; given, the field is
  /// wrong.
  final Widget? error;

  /// Whether the figures show as dots.
  final bool obscureText;

  /// Whether it takes input.
  final bool enabled;

  /// Whether it takes focus when it first appears.
  final bool autofocus;

  /// What a screen reader calls it; null reads
  /// [RawWidgetsLocalizations.oneTimeCodeLabel], "One-time code" in English,
  /// in the app's language.
  final String? semanticLabel;

  /// Overrides, over [CarbonThemeData.otpFieldStyle] (then
  /// [CarbonThemeData.textFieldStyle]), for each box's state (the one the
  /// next figure goes in focused): its fill, overlay, line, outline, shadows,
  /// space and size (44 by 52 of its own), as [CarbonTextField.style] reads
  /// them, and the figure's words ([RawStyle.foregroundColor],
  /// [RawStyle.textStyle]).
  ///
  /// Reads only `fill`, `foreground`, `edge`, `overlay`, `side`, `shape`,
  /// `borderRadius`, `corners`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize`, `textStyle`, `shadows`, `motion`, `backgroundBuilder` and
  /// `foregroundBuilder`.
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

/// A number with steps: the figure typed in a field, a minus key at
/// its start and a plus at its end. Up and Down step it; holding a key
/// repeats; it stays within [min] and [max].
///
/// ```dart
/// CarbonNumberField(labelText: 'Copies', value: copies, min: 1, max: 9, onChanged: setCopies)
/// ```
///
/// {@category Forms}
class CarbonNumberField extends StatefulWidget {
  /// A number field at [value].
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

  /// The number; null is empty.
  final double? value;

  /// Called with the new number; null turns it off.
  final ValueChanged<double?>? onChanged;

  /// The least it may be.
  final double? min;

  /// The most it may be.
  final double? max;

  /// How far a key steps it.
  final double step;

  /// How many figures after the point it shows.
  final int? fractionDigits;

  /// The text over it.
  final String? labelText;

  /// What the field is, drawn over it in place of [labelText].
  final Widget? label;

  /// Help under it.
  final String? helperText;

  /// Help under it, in place of [helperText].
  final Widget? helper;

  /// What is wrong, under it.
  final String? errorText;

  /// What is wrong, under it, in place of [errorText]; given, the field is
  /// wrong.
  final Widget? error;

  /// What a screen reader calls it when there is no [labelText].
  final String? semanticLabel;

  /// Its focus node.
  final FocusNode? focusNode;

  /// Overrides, over [CarbonThemeData.numberFieldStyle] (then
  /// [CarbonThemeData.textFieldStyle]), for its state: the box's fill,
  /// overlay, line, outline, shadows, space and size, as
  /// [CarbonTextField.style] reads them; the figure's words
  /// ([RawStyle.foregroundColor], [RawStyle.textStyle]); the minus and plus keys'
  /// glyphs ([RawStyle.iconColor], [RawStyle.iconSize]), their overlay
  /// ([RawStyle.overlayColor], for each key's state) and their size (40 by 40 of
  /// their own, [RawStyle.fixedSize]).
  ///
  /// Reads only `fill`, `foreground`, `iconColor`, `edge`, `overlay`, `side`,
  /// `shape`, `borderRadius`, `corners`, `padding`, `minimumSize`,
  /// `maximumSize`, `fixedSize`, `textStyle`, `iconSize`, `shadows`, `motion`,
  /// `backgroundBuilder` and `foregroundBuilder`.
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
                CarbonFieldBox(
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
                        color: c.borderSubtleAt(CarbonLayer.levelOf(context)),
                      ),
                      increment,
                    ],
                  ),
                ),
          ),
        ),
      ),
    );
  }
}

/// One choice of a [CarbonSelect].
///
/// {@category Forms}
@immutable
class CarbonSelectItem<T> {
  /// A choice standing for [value], reading [label].
  const CarbonSelectItem({
    required this.value,
    required this.label,
    this.enabled = true,
    this.child,
  });

  /// What choosing it means.
  final T value;

  /// Its text: its name to a screen reader, and what the closed field
  /// shows when it is chosen.
  final String label;

  /// What its row in the open list shows, in place of [label]'s words.
  final Widget? child;

  /// Whether it may be chosen.
  final bool enabled;
}

/// A select: a field showing the chosen item, a chevron at its end; a press
/// (or Down) opens its items on a floating plane under it, the chosen one
/// ticked. The arrows walk them; Enter chooses; Escape closes.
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

  /// Its choices.
  final List<CarbonSelectItem<T>> items;

  /// The chosen value; null shows [hintText].
  final T? value;

  /// Called with the value chosen; null turns it off.
  final ValueChanged<T>? onChanged;

  /// The text over it.
  final String? labelText;

  /// What the field is, drawn over it in place of [labelText].
  final Widget? label;

  /// Words shown while nothing is chosen.
  final String? hintText;

  /// Shown while it is empty, in place of [hintText].
  final Widget? hint;

  /// Help under it.
  final String? helperText;

  /// Help under it, in place of [helperText].
  final Widget? helper;

  /// What is wrong, under it.
  final String? errorText;

  /// What is wrong, under it, in place of [errorText]; given, the field is
  /// wrong.
  final Widget? error;

  /// Its name for a screen reader when there is no [labelText].
  final String? semanticLabel;

  /// Overrides for the field, over [CarbonThemeData.selectStyle] (then
  /// [CarbonThemeData.textFieldStyle]), for its state: its fill, overlay,
  /// line, outline, shadows, space and size, as [CarbonTextField.style] reads
  /// them; its text ([RawStyle.foregroundColor], [RawStyle.textStyle]), its
  /// chevron ([RawStyle.iconColor], [RawStyle.iconSize]), its cursor and its
  /// target ([RawStyle.tapTargetSize]).
  ///
  /// Reads only `fill`, `foreground`, `iconColor`, `edge`, `overlay`, `side`,
  /// `shape`, `borderRadius`, `corners`, `padding`, `minimumSize`,
  /// `maximumSize`, `fixedSize`, `textStyle`, `iconSize`, `mouseCursor`,
  /// `shadows`, `tapTargetSize`, `motion`, `backgroundBuilder` and
  /// `foregroundBuilder`.
  final CarbonStyle? style;

  /// Overrides for the list it opens, over [CarbonThemeData.menuStyle]: the
  /// panel's fill, line, outline, shadows and size (a
  /// [RawStyle.maximumSize] height its tallest, 360 of its own); each row's
  /// overlay, words, glyphs, space and height, for the row's state.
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
            gap: CarbonSpacing.spacing02,
            margin: CarbonSpacing.spacing03,
            maxWidth: 480,
          ),
          anchorBuilder: (context, anchor) => Focus(
            canRequestFocus: false,
            skipTraversal: true,
            includeSemantics: false,
            onKeyEvent: (node, event) {
              if (event is! KeyDownEvent ||
                  event.logicalKey != LogicalKeyboardKey.arrowDown ||
                  anchor.isOpen ||
                  change == null) {
                return KeyEventResult.ignored;
              }
              anchor.open();
              return KeyEventResult.handled;
            },
            child: CarbonPickerBox(
              styles: [style, theme.selectStyle, theme.textFieldStyle],
              onPressed: change == null ? null : anchor.toggle,
              icon: carbonGlyph(context, RawGlyph.dropdown),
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
                      autofocus: chosen == null
                          ? identical(
                              item,
                              items.firstWhere(
                                (i) => i.enabled,
                                orElse: () => item,
                              ),
                            )
                          : item.value == value,
                      selected: item.value == value,
                      semanticSelected: item.value == value,
                      semanticLabel: item.label,
                      excludeSemantics: true,
                      mouseCursor: carbonCursor(menu),
                      builder: (context, states, _) => CarbonMenuRow(
                        styles: menu,
                        label: item.label,
                        enabled: item.enabled,
                        content: item.child,
                        selected: item.value == value,
                        focused: states.contains(WidgetState.focused),
                        highlighted:
                            states.contains(WidgetState.focused) ||
                            states.contains(WidgetState.hovered) ||
                            states.contains(WidgetState.pressed),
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

/// A combobox: words typed in a field narrow its [options] on a floating
/// plane under it; the arrows walk them, Enter takes one. With
/// [requireSelection] the text must end as one of them.
///
/// ```dart
/// CarbonCombobox<String>(labelText: 'Author', options: authors, onSelected: setAuthor)
/// ```
///
/// {@category Forms}
class CarbonCombobox<T extends Object> extends StatefulWidget {
  /// A combobox over [options].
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

  /// What it offers.
  final Iterable<T> options;

  /// Called with the option taken.
  final ValueChanged<T>? onSelected;

  /// The option taken; its text fill the box.
  final T? value;

  /// An option's words.
  final String Function(T option) displayStringForOption;

  /// What an option's row shows, in place of its text; the text still
  /// narrow the list and name the option to a screen reader.
  final Widget Function(BuildContext context, T option)? optionBuilder;

  /// The text over it.
  final String? labelText;

  /// What the field is, drawn over it in place of [labelText].
  final Widget? label;

  /// Words shown while it is empty.
  final String? hintText;

  /// Shown while it is empty, in place of [hintText].
  final Widget? hint;

  /// Help under it.
  final String? helperText;

  /// Help under it, in place of [helperText].
  final Widget? helper;

  /// What is wrong, under it.
  final String? errorText;

  /// What is wrong, under it, in place of [errorText]; given, the field is
  /// wrong.
  final Widget? error;

  /// Whether the text must end as one of [options].
  final bool requireSelection;

  /// Whether it takes input.
  final bool enabled;

  /// Its focus node.
  final FocusNode? focusNode;

  /// Overrides for the field, over [CarbonThemeData.comboboxStyle] (then
  /// [CarbonThemeData.textFieldStyle]), for its state: its fill, overlay,
  /// line, outline, shadows, space and size, as [CarbonTextField.style] reads
  /// them; the typed words ([RawStyle.foregroundColor], [RawStyle.textStyle]) and
  /// the glyph at its end ([RawStyle.iconColor], [RawStyle.iconSize]).
  ///
  /// Reads only `fill`, `foreground`, `iconColor`, `edge`, `overlay`, `side`,
  /// `shape`, `borderRadius`, `corners`, `padding`, `minimumSize`,
  /// `maximumSize`, `fixedSize`, `textStyle`, `iconSize`, `shadows`, `motion`,
  /// `backgroundBuilder` and `foregroundBuilder`.
  final CarbonStyle? style;

  /// Overrides for the list it opens, over [CarbonThemeData.menuStyle], as
  /// [CarbonSelect.menuStyle] reads them.
  final CarbonStyle? menuStyle;

  @override
  State<CarbonCombobox<T>> createState() => _CarbonComboboxState<T>();
}

class _CarbonComboboxState<T extends Object> extends State<CarbonCombobox<T>> {
  // Whether a pointer rests on the field.
  bool _hovered = false;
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
                      child: CarbonEditable(
                        controller: field.controller,
                        focusNode: field.focusNode,
                        hintText: widget.hintText,
                        hint: widget.hint,
                        enabled: widget.enabled,
                        onEditingComplete: field.submit,
                        textStyle: rest.textStyle,
                        color: rest.foregroundColor,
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
                    carbonGlyph(
                      context,
                      CarbonGlyph.combobox,
                      size: rest.iconSize ?? 18,
                      color: widget.enabled
                          ? rest.iconColor ?? c.textSecondary
                          : c.textDisabled,
                    ),
                  ],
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
            highlighted:
                states.contains(WidgetState.focused) ||
                states.contains(WidgetState.hovered) ||
                states.contains(WidgetState.selected),
          ),
          surfaceBuilder: (context, list) =>
              CarbonPanel(style: panel, child: list),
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

/// Tags typed in one field: each value a small tag with a key that
/// removes it, the text after them narrowing [options] on a floating plane
/// (or, with [onCreate], making a tag of their own on Enter or a
/// comma). Backspace in an empty box takes the last tag.
///
/// ```dart
/// CarbonTagInput<String>(labelText: 'Shelves', values: shelves, options: const ['Fiction', 'Poetry'], onCreate: (text) => text, onChanged: setShelves)
/// ```
///
/// {@category Forms}
class CarbonTagInput<T extends Object> extends StatefulWidget {
  /// Tags at [values].
  const CarbonTagInput({
    super.key,
    required this.values,
    required this.onChanged,
    this.options = const [],
    this.onCreate,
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
    this.maxTags,
    this.focusNode,
    this.style,
    this.menuStyle,
  });

  static String _defaultLabel(Object option) => option.toString();

  /// The tags.
  final List<T> values;

  /// Called with the new tags.
  final ValueChanged<List<T>> onChanged;

  /// What it offers.
  final Iterable<T> options;

  /// Makes a tag of typed words; null takes options only.
  final T? Function(String text)? onCreate;

  /// A tag's words.
  final String Function(T value) displayStringForOption;

  /// What an option's row shows, in place of its text; the text still
  /// narrow the list and name the option to a screen reader.
  final Widget Function(BuildContext context, T option)? optionBuilder;

  /// The text over it.
  final String? labelText;

  /// What the field is, drawn over it in place of [labelText].
  final Widget? label;

  /// Words shown while no words are typed.
  final String? hintText;

  /// Shown while it is empty, in place of [hintText].
  final Widget? hint;

  /// Help under it.
  final String? helperText;

  /// Help under it, in place of [helperText].
  final Widget? helper;

  /// What is wrong, under it.
  final String? errorText;

  /// What is wrong, under it, in place of [errorText]; given, the field is
  /// wrong.
  final Widget? error;

  /// The most tags it takes.
  final int? maxTags;

  /// Its focus node.
  final FocusNode? focusNode;

  /// Overrides for the field, over [CarbonThemeData.tagInputStyle] (then
  /// [CarbonThemeData.textFieldStyle]), for its state: its fill, overlay,
  /// line, outline, shadows, space and size, as [CarbonTextField.style] reads
  /// them, and the typed words ([RawStyle.foregroundColor], [RawStyle.textStyle]).
  /// Its tags take [CarbonThemeData.tagStyle]: their fill, line, outline,
  /// words and the glyph of the key that removes one.
  ///
  /// Reads only `fill`, `foreground`, `iconColor`, `edge`, `overlay`, `side`,
  /// `shape`, `borderRadius`, `corners`, `padding`, `minimumSize`,
  /// `maximumSize`, `fixedSize`, `textStyle`, `iconSize`, `shadows`, `motion`,
  /// `backgroundBuilder` and `foregroundBuilder`.
  final CarbonStyle? style;

  /// Overrides for the list it opens, over [CarbonThemeData.menuStyle], as
  /// [CarbonSelect.menuStyle] reads them.
  final CarbonStyle? menuStyle;

  @override
  State<CarbonTagInput<T>> createState() => _CarbonTagInputState<T>();
}

class _CarbonTagInputState<T extends Object> extends State<CarbonTagInput<T>> {
  // Whether a pointer rests on the field.
  bool _hovered = false;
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
            maxTags: widget.maxTags,
            focusNode: _focus,
            semanticLabel: widget.labelText,
            fieldBuilder: (context, field) => CarbonEditable(
              controller: field.controller,
              focusNode: field.focusNode,
              hintText: widget.values.isEmpty ? widget.hintText : null,
              hint: widget.values.isEmpty ? widget.hint : null,
              onEditingComplete: field.submit,
              minHeight: 32,
              textStyle: rest.textStyle,
              color: rest.foregroundColor,
            ),
            optionBuilder: (context, option, states) => CarbonMenuRow(
              styles: menu,
              label: widget.displayStringForOption(option),
              enabled: !states.contains(WidgetState.disabled),
              content: widget.optionBuilder?.call(context, option),
              highlighted:
                  states.contains(WidgetState.focused) ||
                  states.contains(WidgetState.hovered) ||
                  states.contains(WidgetState.selected),
            ),
            surfaceBuilder: (context, list) =>
                CarbonPanel(style: panel, child: list),
            tagBuilder: (context, value, tag) {
              final label = widget.displayStringForOption(value);
              final chip = RawStyleOf(
                [theme.tagStyle],
                {if (tag.focused) WidgetState.focused},
              );
              return CarbonFrame(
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
                        child: Text(
                          label,
                          style: theme.textTheme.helperText01
                              .merge(chip.textStyle)
                              .copyWith(
                                color: chip.foregroundColor ?? c.textPrimary,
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
                        builder: (context, states, _) => RawTapTargetPadding(
                          child: ColoredBox(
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
                      ),
                    ],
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
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 7),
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
                            constraints: const BoxConstraints(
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

/// Carbon's file uploader with its drop container: the box's words, in
/// the link colour, inside a 96 high dashed box that is itself the key
/// opening the app's own file chooser ([onPressed]: the picking is the
/// app's, through `file_selector` or the like); a pointer over it or the
/// keys' focus draws Carbon's focus border and underlines the text. The
/// package takes no drops itself: an app that does sets [dragging] while a
/// file is over the box, and it draws the focus border, as Carbon's drop
/// container does on a drag.
/// [message] stands over it as Carbon's description, and the chosen [files]
/// under it by name, each on a layer row with a key that takes it away.
///
/// ```dart
/// CarbonFileUpload(buttonLabel: const Text('Choose a file'), files: names, onPressed: chooseFiles, onRemoved: removeFile)
/// ```
///
/// {@category Forms}
class CarbonFileUpload extends StatelessWidget {
  /// A file box holding [files].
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

  /// Opens the app's file chooser; null turns the box off.
  final VoidCallback? onPressed;

  /// The files chosen, by name.
  final List<String> files;

  /// Called with the index of a file to take away; null shows no keys.
  final ValueChanged<int>? onRemoved;

  /// The text over it.
  final String? labelText;

  /// What the field is, drawn over it in place of [labelText].
  final Widget? label;

  /// Carbon's description over the box (what to attach, how big); null for
  /// none.
  final Widget? message;

  /// The box's words (`Choose a file`, `Drag and drop files here or click
  /// to upload`): what the app's chooser does, the app's own, as a
  /// button's are.
  final Widget buttonLabel;

  /// Help under it.
  final String? helperText;

  /// Help under it, in place of [helperText].
  final Widget? helper;

  /// What is wrong, under it.
  final String? errorText;

  /// What is wrong, under it, in place of [errorText]; given, the field is
  /// wrong.
  final Widget? error;

  /// Whether a dragged file is over the box: it draws Carbon's 2 px focus
  /// border inside its edge until the file leaves or is let go. An off box
  /// stays as it is.
  final bool dragging;

  /// Overrides, over [CarbonThemeData.fileUploadStyle], for the box: its
  /// fill ([RawStyle.backgroundColor]), its dashed line ([RawStyle.side], else
  /// [RawStyle.sideColor]; the danger text colour stays when it is wrong, and the faint
  /// line when off, unless the style gives that state a colour), its space
  /// ([RawStyle.padding]) and size, its text ([RawStyle.foregroundColor],
  /// [RawStyle.textStyle]) and its pointer ([RawStyle.mouseCursor]).
  /// `shape`, `borderRadius`, `corners`, `depth` and `shadows` don't
  /// apply: its dashes follow a box drawn by hand.
  ///
  /// Reads only `fill`, `foreground`, `edge`, `side`, `padding`,
  /// `minimumSize`, `maximumSize`, `fixedSize`, `textStyle` and
  /// `mouseCursor`.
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
                    maxWidth: 320,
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
                    maxWidth: 320,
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
