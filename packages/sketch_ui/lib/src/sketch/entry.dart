/// Sketch's other fields: search, a password with a reveal key, text with
/// add-ons, a one-time code, a number with steps, a select, a combobox,
/// tags and a file box. Each draws Sketch's field box: paper pressed in, a
/// pencil line round it, in the accent with focus and twice after a key.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'button.dart';
import 'icons.dart';
import 'parts/words.dart';
import 'parts/choice_faces.dart' show sketchChoiceOverlay;
import 'parts/field_box.dart';
import 'parts/menu.dart';
import 'parts/state_wash.dart';
import 'parts/styled.dart';
import 'pencil.dart';
import 'text_field.dart';
import 'theme.dart';

/// A search field: a magnifier at its start, a key that clears the text
/// at its end once there are some. Built on [SketchTextField].
///
/// ```dart
/// SketchSearchField(hintText: 'Search your shelf', onChanged: search)
/// ```
///
/// {@category Forms}
class SketchSearchField extends StatefulWidget {
  /// A search field.
  const SketchSearchField({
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

  /// Overrides, over [SketchThemeData.textFieldStyle], as
  /// [SketchTextField.style] reads them: the magnifier and the clear key
  /// take its glyph slots.
  ///
  /// Reads only `fill`, `foreground`, `iconColor`, `edge`, `overlay`, `side`,
  /// `shape`, `borderRadius`, `corners`, `padding`, `minimumSize`,
  /// `maximumSize`, `fixedSize`, `textStyle`, `iconSize`, `mouseCursor`,
  /// `shadows`, `motion`, `backgroundBuilder` and `foregroundBuilder`.
  final SketchStyle? style;

  @override
  State<SketchSearchField> createState() => _SketchSearchFieldState();
}

class _SketchSearchFieldState extends State<SketchSearchField> {
  TextEditingController? _own;
  TextEditingController get _controller =>
      widget.controller ?? (_own ??= TextEditingController());

  @override
  void initState() {
    super.initState();
    _controller.addListener(_changed);
  }

  @override
  void didUpdateWidget(SketchSearchField old) {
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
    return SketchTextField(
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
      leading: sketchGlyph(context, RawGlyph.search),
      trailing: _controller.text.isEmpty || !widget.enabled
          ? null
          : SketchIconButton(
              icon: sketchGlyph(context, RawGlyph.clear),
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
/// them (and hides them again). Built on [SketchTextField] and ui_core's
/// `RawPasswordReveal`.
///
/// ```dart
/// SketchPasswordField(labelText: 'Password', controller: password)
/// ```
///
/// {@category Forms}
class SketchPasswordField extends StatelessWidget {
  /// A password field.
  const SketchPasswordField({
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

  /// Overrides, over [SketchThemeData.textFieldStyle], as
  /// [SketchTextField.style] reads them: the eye at its end takes its glyph
  /// slots.
  ///
  /// Reads only `fill`, `foreground`, `iconColor`, `edge`, `overlay`, `side`,
  /// `shape`, `borderRadius`, `corners`, `padding`, `minimumSize`,
  /// `maximumSize`, `fixedSize`, `textStyle`, `iconSize`, `mouseCursor`,
  /// `shadows`, `motion`, `backgroundBuilder` and `foregroundBuilder`.
  final SketchStyle? style;

  @override
  Widget build(BuildContext context) => RawPasswordReveal(
    focusNode: focusNode,
    builder: (context, password) => SketchTextField(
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
      trailing: SketchIconButton(
        icon: sketchGlyph(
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
/// own inside the field's box, a pencil rule between ("https://", ".com",
/// "kg"). The box takes the focus of the text inside it.
///
/// ```dart
/// SketchInputGroup(labelText: 'Weight', suffixText: 'kg', keyboardType: TextInputType.number, onChanged: setWeight)
/// ```
///
/// {@category Forms}
class SketchInputGroup extends StatefulWidget {
  /// Words with add-ons.
  const SketchInputGroup({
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

  /// Overrides, over [SketchThemeData.inputGroupStyle] (then
  /// [SketchThemeData.textFieldStyle]), for its state: the box's paper,
  /// overlay, line (and the rules beside the add-ons: [RawStyle.side], else
  /// [RawStyle.sideColor]), outline, shadows, space and size, as
  /// [SketchTextField.style] reads them; the text ([RawStyle.foregroundColor],
  /// [RawStyle.textStyle]; the add-ons take the style, in the pencil's
  /// grey) and the layers under and over it.
  ///
  /// Reads only `fill`, `foreground`, `edge`, `overlay`, `side`, `shape`,
  /// `borderRadius`, `corners`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize`, `textStyle`, `shadows`, `motion`, `backgroundBuilder` and
  /// `foregroundBuilder`.
  final SketchStyle? style;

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
  State<SketchInputGroup> createState() => _SketchInputGroupState();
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
  return width + 2 * SketchSpacing.medium + 1;
}

class _SketchInputGroupState extends State<SketchInputGroup> {
  TextEditingController? _ownText;
  FocusNode? _ownFocus;
  TextEditingController get _text =>
      widget.controller ?? (_ownText ??= TextEditingController());
  FocusNode get _focus =>
      widget.focusNode ??
      (_ownFocus ??= FocusNode(debugLabel: 'SketchInputGroup'));

  @override
  void dispose() {
    _ownText?.dispose();
    _ownFocus?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = SketchTheme.of(context);
    final c = theme.colors;
    // Its own error, or the field's round it (a form field's).
    final wrong =
        widget.errorText != null ||
        widget.error != null ||
        RawInputDecorator.isErrorOf(context);
    final layers = [widget.style, theme.inputGroupStyle, theme.textFieldStyle];
    final rest = RawStyleOf(layers, const {});
    final style = theme.textTheme.body
        .merge(rest.textStyle)
        .copyWith(color: widget.enabled ? c.textMuted : c.disabledText);
    final side = rest.side;
    final ruled = side?.style == BorderStyle.none
        ? const Color(0x00000000)
        : side?.color ?? rest.sideColor ?? c.pencil;
    Widget addOn(String words) => Padding(
      padding: const EdgeInsets.symmetric(horizontal: SketchSpacing.medium),
      child: Center(widthFactor: 1, child: Text(words, style: style)),
    );
    Widget rule() => Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: SketchRule(
        color: ruled,
        width: side?.width ?? 1,
        side: AxisDirection.left,
        seed: 0x6164,
        child: const SizedBox(width: 1),
      ),
    );
    return SketchField(
      labelText: widget.labelText,
      label: widget.label,
      helperText: widget.helperText,
      helper: widget.helper,
      errorText: widget.errorText,
      error: widget.error,
      enabled: widget.enabled,
      focusNode: _focus,
      child: SketchOwnFocus(
        child: SketchFocusShown(
          node: _focus,
          builder: (context, focused, shown) => RawInputGroup(
            focusNode: _focus,
            enabled: widget.enabled,
            isError: wrong,
            builder: (context, states, child) => SketchFieldBox(
              style: RawStyleOf(layers, states),
              enabled: widget.enabled,
              focused: focused,
              focusShown: shown,
              hovered: states.contains(WidgetState.hovered),
              isError: wrong,
              seed: sketchSeed('group${widget.labelText}'),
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
                        horizontal: SketchSpacing.medium,
                        vertical: SketchSpacing.small,
                      ),
                      child: Text(words, style: style),
                    );
                    final across = Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                      child: SketchRule(
                        color: ruled,
                        width: side?.width ?? 1,
                        seed: 0x6163,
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
                            minHeight: sketchGrownHeight(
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
              child: SketchEditable(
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

/// A one-time code: one pencil box per figure, side by side, the box the
/// next figure goes in drawn in the accent (twice after a key). Typing fills
/// them in turn; a paste fills them all. With [errorText] every box is
/// drawn in the danger colour and the text stands under them, as under every
/// Sketch field.
///
/// ```dart
/// SketchOtpField(length: 6, onCompleted: verify)
/// ```
///
/// {@category Forms}
class SketchOtpField extends StatelessWidget {
  /// A code of [length] figures.
  const SketchOtpField({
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
  /// danger colour; null: nothing.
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

  /// Overrides, over [SketchThemeData.otpFieldStyle] (then
  /// [SketchThemeData.textFieldStyle]), for each box's state (the one the
  /// next figure goes in focused): its paper, overlay, line, outline, shadows,
  /// space and size (44 by 52 of its own), as [SketchTextField.style] reads
  /// them, and the figure's text ([RawStyle.foregroundColor],
  /// [RawStyle.textStyle]).
  ///
  /// Reads only `fill`, `foreground`, `edge`, `overlay`, `side`, `shape`,
  /// `borderRadius`, `corners`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize`, `textStyle`, `shadows`, `motion`, `backgroundBuilder` and
  /// `foregroundBuilder`.
  final SketchStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = SketchTheme.of(context);
    final c = theme.colors;
    final layers = [style, theme.otpFieldStyle, theme.textFieldStyle];
    final rest = RawStyleOf(layers, const {});
    final face = sketchControlSize(rest, const Size(44, 52));
    final field = RawOtpField(
      length: length,
      controller: controller,
      focusNode: focusNode,
      onChanged: onChanged,
      onCompleted: onCompleted,
      isError: errorText != null || error != null,
      obscureText: obscureText,
      enabled: enabled,
      autofocus: autofocus,
      semanticLabel: semanticLabel,
      layoutBuilder: (context, slots) => Wrap(
        spacing: SketchSpacing.small,
        runSpacing: SketchSpacing.small,
        children: slots,
      ),
      slotBuilder: (context, slot) => SizedBox(
        width: face.width,
        child: SketchFieldBox(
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
          seed: sketchSeed('otp${slot.index}'),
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
                style: theme.textTheme.figure
                    .copyWith(fontSize: 22)
                    .merge(rest.textStyle)
                    .copyWith(
                      color: slot.enabled
                          ? rest.foregroundColor ?? c.text
                          : c.disabledText,
                    ),
              ),
            ),
          ),
        ),
      ),
    );
    return SketchField(
      errorText: errorText,
      error: error,
      enabled: enabled,
      child: field,
    );
  }
}

/// A number with steps: the figure typed in a pencil box, a minus key at
/// its start and a plus at its end. Up and Down step it; holding a key
/// repeats; it stays within [min] and [max].
///
/// ```dart
/// SketchNumberField(labelText: 'Copies', value: copies, min: 1, max: 9, onChanged: setCopies)
/// ```
///
/// {@category Forms}
class SketchNumberField extends StatefulWidget {
  /// A number field at [value].
  const SketchNumberField({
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

  /// Overrides, over [SketchThemeData.numberFieldStyle] (then
  /// [SketchThemeData.textFieldStyle]), for its state: the box's paper,
  /// overlay, line, outline, shadows, space and size, as
  /// [SketchTextField.style] reads them; the figure's text
  /// ([RawStyle.foregroundColor], [RawStyle.textStyle]); the minus and plus keys'
  /// glyphs ([RawStyle.iconColor], [RawStyle.iconSize]), their overlay
  /// ([RawStyle.overlayColor], for each key's state) and their size (40 by 40 of
  /// their own, [RawStyle.fixedSize]).
  ///
  /// Reads only `fill`, `foreground`, `iconColor`, `edge`, `overlay`, `side`,
  /// `shape`, `borderRadius`, `corners`, `padding`, `minimumSize`,
  /// `maximumSize`, `fixedSize`, `textStyle`, `iconSize`, `shadows`, `motion`,
  /// `backgroundBuilder` and `foregroundBuilder`.
  final SketchStyle? style;

  @override
  State<SketchNumberField> createState() => _SketchNumberFieldState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DoubleProperty('value', value))
      ..add(DoubleProperty('min', min, defaultValue: null))
      ..add(DoubleProperty('max', max, defaultValue: null));
  }
}

class _SketchNumberFieldState extends State<SketchNumberField> {
  FocusNode? _own;
  FocusNode get _focus =>
      widget.focusNode ?? (_own ??= FocusNode(debugLabel: 'SketchNumberField'));

  @override
  void dispose() {
    _own?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = SketchTheme.of(context);
    final c = theme.colors;
    final enabled = widget.onChanged != null;
    // Its own error, or the field's round it (a form field's).
    final wrong =
        widget.errorText != null ||
        widget.error != null ||
        RawInputDecorator.isErrorOf(context);
    final layers = [widget.style, theme.numberFieldStyle, theme.textFieldStyle];
    final rest = RawStyleOf(layers, const {});
    final key = sketchControlSize(
      RawStyleOf([widget.style, theme.numberFieldStyle], const {}),
      const Size.square(40),
    );
    return SketchField(
      labelText: widget.labelText,
      label: widget.label,
      helperText: widget.helperText,
      helper: widget.helper,
      errorText: widget.errorText,
      error: widget.error,
      enabled: enabled,
      focusNode: _focus,
      child: SketchOwnFocus(
        child: SketchFocusShown(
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
            fieldBuilder: (context, field) => SketchEditable(
              controller: field.controller,
              focusNode: field.focusNode,
              keyboardType: field.keyboardType,
              inputFormatters: field.inputFormatters,
              onEditingComplete: field.onEditingComplete,
              textAlign: TextAlign.center,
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
                      : button.states.contains(WidgetState.pressed)
                      ? c.pressOverlay
                      : button.states.contains(WidgetState.hovered)
                      ? c.hoverOverlay
                      : null);
              return SizedBox.fromSize(
                size: key,
                child: ColoredBox(
                  color: wash ?? const Color(0x00000000),
                  child: Center(
                    child: SketchScribble(
                      shown: button.states.contains(WidgetState.focused),
                      seed: button.isIncrement ? 0x2b : 0x2d,
                      child: sketchGlyph(
                        context,
                        button.isIncrement ? RawGlyph.add : RawGlyph.remove,
                        size: rest.iconSize ?? 18,
                        color: off ? c.disabledText : rest.iconColor ?? c.text,
                      ),
                    ),
                  ),
                ),
              );
            },
            layoutBuilder: (context, field, decrement, increment) =>
                SketchFieldBox(
                  style: RawStyleOf(layers, {
                    if (!enabled) WidgetState.disabled,
                    if (focused) WidgetState.focused,
                    if (wrong) WidgetState.error,
                  }),
                  enabled: enabled,
                  focused: focused,
                  focusShown: shown,
                  isError: wrong,
                  seed: sketchSeed('number${widget.labelText}'),
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: Row(
                    children: [
                      decrement,
                      Expanded(child: field),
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

/// One choice of a [SketchSelect].
///
/// {@category Forms}
@immutable
class SketchSelectItem<T> {
  /// A choice standing for [value], reading [label].
  const SketchSelectItem({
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

  /// What its row in the open list shows, in place of [label]'s text.
  final Widget? child;

  /// Whether it may be chosen.
  final bool enabled;
}

/// A select: a field showing the chosen item, a chevron at its end; a press
/// (or Down) opens its items on a sheet of paper under it, the chosen one
/// ticked. The arrows walk them; Enter chooses; Escape closes.
///
/// ```dart
/// SketchSelect<String>(labelText: 'Shelf', items: const [SketchSelectItem(value: 'home', label: 'Home'), SketchSelectItem(value: 'work', label: 'Work')], value: shelf, onChanged: setShelf)
/// ```
///
/// {@category Forms}
class SketchSelect<T> extends StatelessWidget {
  /// A select at [value].
  const SketchSelect({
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
  final List<SketchSelectItem<T>> items;

  /// The chosen value; null shows [hintText].
  final T? value;

  /// Called with the value chosen; null turns it off.
  final ValueChanged<T>? onChanged;

  /// The text over it.
  final String? labelText;

  /// What the field is, drawn over it in place of [labelText].
  final Widget? label;

  /// Text shown while nothing is chosen.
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

  /// Overrides for the field, over [SketchThemeData.selectStyle] (then
  /// [SketchThemeData.textFieldStyle]), for its state: its paper, overlay,
  /// line, outline, shadows, space and size, as [SketchTextField.style] reads
  /// them; its text ([RawStyle.foregroundColor], [RawStyle.textStyle]), its
  /// chevron ([RawStyle.iconColor], [RawStyle.iconSize]), its cursor and its
  /// target ([RawStyle.tapTargetSize]).
  ///
  /// Reads only `fill`, `foreground`, `iconColor`, `edge`, `overlay`, `side`,
  /// `shape`, `borderRadius`, `corners`, `padding`, `minimumSize`,
  /// `maximumSize`, `fixedSize`, `textStyle`, `iconSize`, `mouseCursor`,
  /// `shadows`, `tapTargetSize`, `motion`, `backgroundBuilder` and
  /// `foregroundBuilder`.
  final SketchStyle? style;

  /// Overrides for the list it opens, over [SketchThemeData.menuStyle]: the
  /// panel's paper, line, outline, shadows and size (a
  /// [RawStyle.maximumSize] height its tallest, 360 of its own); each row's
  /// overlay, text, glyphs, space and height, for the row's state.
  final SketchStyle? menuStyle;

  @override
  Widget build(BuildContext context) {
    final theme = SketchTheme.of(context);
    final chosen = items.where((i) => i.value == value).firstOrNull;
    final change = onChanged;
    final menu = [menuStyle, theme.menuStyle];
    final panel = RawStyleOf(menu, const {});
    return SketchField(
      labelText: labelText,
      label: label,
      helperText: helperText,
      helper: helper,
      errorText: errorText,
      error: error,
      enabled: change != null,
      child: SketchOwnFocus(
        child: RawPopover(
          motion: RawMotion.spring(
            dampingRatio: SketchMotion.of(context).panelSpring.dampingRatio,
            stiffness: SketchMotion.of(context).panelSpring.stiffness,
          ),
          arrowKeyNavigation: true,
          semanticLabel: labelText ?? semanticLabel,
          placement: const RawPopoverPlacement(
            gap: SketchSpacing.tight,
            margin: SketchSpacing.small,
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
            child: SketchPickerBox(
              styles: [style, theme.selectStyle, theme.textFieldStyle],
              onPressed: change == null ? null : anchor.toggle,
              icon: sketchGlyph(context, RawGlyph.dropdown),
              text: chosen?.label,
              hint: hintText,
              hintWidget: hint,
              isError: errorText != null || error != null,
              open: anchor.isOpen,
              // The field's own label names it; this only when it has none.
              semanticLabel: labelText == null ? semanticLabel : null,
            ),
          ),
          overlayBuilder: (context, info) => SketchPanelReveal(
            animation: info.animation,
            below: info.side != RawPopoverSide.above,
            child: SketchPanel(
              style: panel,
              maxHeight: sketchMenuHeight(panel, info.maxSize.height),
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
                      mouseCursor: sketchCursor(menu),
                      builder: (context, states, _) => SketchMenuRow(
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

/// A combobox: text typed in a pencil box narrow its [options] on a sheet
/// of paper under it; the arrows walk them, Enter takes one. With
/// [requireSelection] the text must end as one of them.
///
/// ```dart
/// SketchCombobox<String>(labelText: 'Author', options: authors, onSelected: setAuthor)
/// ```
///
/// {@category Forms}
class SketchCombobox<T extends Object> extends StatefulWidget {
  /// A combobox over [options].
  const SketchCombobox({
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

  /// The option taken; its text fills the box.
  final T? value;

  /// An option's text.
  final String Function(T option) displayStringForOption;

  /// What an option's row shows, in place of its text; the text still
  /// narrow the list and name the option to a screen reader.
  final Widget Function(BuildContext context, T option)? optionBuilder;

  /// The text over it.
  final String? labelText;

  /// What the field is, drawn over it in place of [labelText].
  final Widget? label;

  /// Text shown while it is empty.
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

  /// Overrides for the field, over [SketchThemeData.comboboxStyle] (then
  /// [SketchThemeData.textFieldStyle]), for its state: its paper, overlay,
  /// line, outline, shadows, space and size, as [SketchTextField.style] reads
  /// them; the typed text ([RawStyle.foregroundColor], [RawStyle.textStyle]) and
  /// the glyph at its end ([RawStyle.iconColor], [RawStyle.iconSize]).
  ///
  /// Reads only `fill`, `foreground`, `iconColor`, `edge`, `overlay`, `side`,
  /// `shape`, `borderRadius`, `corners`, `padding`, `minimumSize`,
  /// `maximumSize`, `fixedSize`, `textStyle`, `iconSize`, `shadows`, `motion`,
  /// `backgroundBuilder` and `foregroundBuilder`.
  final SketchStyle? style;

  /// Overrides for the list it opens, over [SketchThemeData.menuStyle], as
  /// [SketchSelect.menuStyle] reads them.
  final SketchStyle? menuStyle;

  @override
  State<SketchCombobox<T>> createState() => _SketchComboboxState<T>();
}

class _SketchComboboxState<T extends Object> extends State<SketchCombobox<T>> {
  FocusNode? _own;
  FocusNode get _focus =>
      widget.focusNode ?? (_own ??= FocusNode(debugLabel: 'SketchCombobox'));

  @override
  void dispose() {
    _own?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = SketchTheme.of(context);
    final c = theme.colors;
    final layers = [widget.style, theme.comboboxStyle, theme.textFieldStyle];
    final rest = RawStyleOf(layers, const {});
    final menu = [widget.menuStyle, theme.menuStyle];
    final panel = RawStyleOf(menu, const {});
    // Its own error, or the field's round it (a form field's).
    final wrong =
        widget.errorText != null ||
        widget.error != null ||
        RawInputDecorator.isErrorOf(context);
    return SketchField(
      labelText: widget.labelText,
      label: widget.label,
      helperText: widget.helperText,
      helper: widget.helper,
      errorText: widget.errorText,
      error: widget.error,
      enabled: widget.enabled,
      focusNode: _focus,
      child: SketchOwnFocus(
        child: RawCombobox<T>(
          options: widget.options,
          value: widget.value,
          onSelected: widget.onSelected,
          displayStringForOption: widget.displayStringForOption,
          requireSelection: widget.requireSelection,
          focusNode: _focus,
          semanticLabel: widget.labelText,
          fieldBuilder: (context, field) => SketchFocusShown(
            node: field.focusNode,
            builder: (context, focused, shown) => SketchFieldBox(
              style: RawStyleOf(layers, {
                if (!widget.enabled) WidgetState.disabled,
                if (focused) WidgetState.focused,
                if (wrong) WidgetState.error,
              }),
              enabled: widget.enabled,
              focused: focused,
              focusShown: shown,
              isError: wrong,
              seed: sketchSeed('combo${widget.labelText}'),
              padding: const EdgeInsetsDirectional.only(start: 14, end: 10),
              child: Row(
                children: [
                  Expanded(
                    child: SketchEditable(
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
                  sketchGlyph(
                    context,
                    SketchGlyph.combobox,
                    size: rest.iconSize ?? 18,
                    color: widget.enabled
                        ? rest.iconColor ?? c.textMuted
                        : c.disabledText,
                  ),
                ],
              ),
            ),
          ),
          optionBuilder: (context, option, states) => SketchMenuRow(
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
              SketchPanel(style: panel, child: list),
          emptyBuilder: (context) => Padding(
            padding: const EdgeInsets.all(SketchSpacing.medium),
            child: Text(
              RawWidgetsLocalizations.of(context).noResultsLabel,
              style: theme.textTheme.bodySmall,
            ),
          ),
        ),
      ),
    );
  }
}

/// Tags typed in one pencil box: each value a small drawn tag with a key
/// that removes it, the text after them narrowing [options] on a sheet of
/// paper (or, with [onCreate], making a tag of their own on Enter or a
/// comma). Backspace in an empty box takes the last tag.
///
/// ```dart
/// SketchTagInput<String>(labelText: 'Shelves', values: shelves, options: const ['Fiction', 'Poetry'], onCreate: (text) => text, onChanged: setShelves)
/// ```
///
/// {@category Forms}
class SketchTagInput<T extends Object> extends StatefulWidget {
  /// Tags at [values].
  const SketchTagInput({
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

  /// Makes a tag of typed text; null takes options only.
  final T? Function(String text)? onCreate;

  /// A tag's text.
  final String Function(T value) displayStringForOption;

  /// What an option's row shows, in place of its text; the text still
  /// narrow the list and name the option to a screen reader.
  final Widget Function(BuildContext context, T option)? optionBuilder;

  /// The text over it.
  final String? labelText;

  /// What the field is, drawn over it in place of [labelText].
  final Widget? label;

  /// Text shown while no text is typed.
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

  /// Overrides for the field, over [SketchThemeData.tagInputStyle] (then
  /// [SketchThemeData.textFieldStyle]), for its state: its paper, overlay,
  /// line, outline, shadows, space and size, as [SketchTextField.style] reads
  /// them, and the typed text ([RawStyle.foregroundColor], [RawStyle.textStyle]).
  /// Its tags take [SketchThemeData.tagStyle]: their paper, line, outline,
  /// text and the glyph of the key that removes one.
  ///
  /// Reads only `fill`, `foreground`, `iconColor`, `edge`, `overlay`, `side`,
  /// `shape`, `borderRadius`, `corners`, `padding`, `minimumSize`,
  /// `maximumSize`, `fixedSize`, `textStyle`, `iconSize`, `shadows`, `motion`,
  /// `backgroundBuilder` and `foregroundBuilder`.
  final SketchStyle? style;

  /// Overrides for the list it opens, over [SketchThemeData.menuStyle], as
  /// [SketchSelect.menuStyle] reads them.
  final SketchStyle? menuStyle;

  @override
  State<SketchTagInput<T>> createState() => _SketchTagInputState<T>();
}

class _SketchTagInputState<T extends Object> extends State<SketchTagInput<T>> {
  FocusNode? _own;
  FocusNode get _focus =>
      widget.focusNode ?? (_own ??= FocusNode(debugLabel: 'SketchTagInput'));

  @override
  void dispose() {
    _own?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = SketchTheme.of(context);
    final c = theme.colors;
    final words = RawWidgetsLocalizations.of(context);
    final layers = [widget.style, theme.tagInputStyle, theme.textFieldStyle];
    final rest = RawStyleOf(layers, const {});
    final menu = [widget.menuStyle, theme.menuStyle];
    final panel = RawStyleOf(menu, const {});
    // Its own error, or the field's round it (a form field's).
    final wrong =
        widget.errorText != null ||
        widget.error != null ||
        RawInputDecorator.isErrorOf(context);
    return SketchField(
      labelText: widget.labelText,
      label: widget.label,
      helperText: widget.helperText,
      helper: widget.helper,
      errorText: widget.errorText,
      error: widget.error,
      focusNode: _focus,
      child: SketchOwnFocus(
        child: SketchFocusShown(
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
            fieldBuilder: (context, field) => SketchEditable(
              controller: field.controller,
              focusNode: field.focusNode,
              hintText: widget.values.isEmpty ? widget.hintText : null,
              hint: widget.values.isEmpty ? widget.hint : null,
              onEditingComplete: field.submit,
              minHeight: 32,
              textStyle: rest.textStyle,
              color: rest.foregroundColor,
            ),
            optionBuilder: (context, option, states) => SketchMenuRow(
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
                SketchPanel(style: panel, child: list),
            tagBuilder: (context, value, tag) {
              final label = widget.displayStringForOption(value);
              final chip = RawStyleOf(
                [theme.tagStyle],
                {if (tag.focused) WidgetState.focused},
              );
              return SketchFrame(
                seed: sketchSeed('tag$label'),
                decoration: sketchDecoration(
                  theme,
                  chip,
                  SketchDecoration(
                    fill: SketchColors.mix(c.accent, 0.1, c.surface),
                    edge: c.accent,
                    stroke: 1.2,
                    emphasis: tag.focused ? 1 : 0,
                  ),
                  corners: const RawCorners.all(RawCorner.none),
                  size: const Size(80, 30),
                ),
                child: Padding(
                  padding: const EdgeInsetsDirectional.only(start: 10),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      SketchScribble(
                        shown: tag.focused,
                        seed: sketchSeed('tagz$label'),
                        child: Text(
                          label,
                          style: theme.textTheme.bodySmall
                              .merge(chip.textStyle)
                              .copyWith(color: chip.foregroundColor ?? c.text),
                        ),
                      ),
                      RawButton(
                        onPressed: tag.onDeleted,
                        semanticLabel: '${words.deleteButtonTooltip} $label',
                        excludeSemantics: true,
                        // A pointer shades the cross's own cell, a press
                        // darker, as it shades any small control: inside
                        // the tag's box.
                        builder: (context, states, _) => RawTapTargetPadding(
                          child: SizedBox.square(
                            dimension: 30,
                            child: SketchStateLayer(
                              color: sketchChoiceOverlay(c, states),
                              diameter: 24,
                              child: sketchGlyph(
                                context,
                                RawGlyph.clear,
                                size: chip.iconSize ?? 14,
                                color: chip.iconColor ?? c.textMuted,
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
            layoutBuilder: (context, tags, field) => SketchFieldBox(
              style: RawStyleOf(layers, {
                if (focused) WidgetState.focused,
                if (wrong) WidgetState.error,
              }),
              focused: focused,
              focusShown: shown,
              isError: wrong,
              seed: sketchSeed('tags${widget.labelText}'),
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 7),
              child: Wrap(
                spacing: SketchSpacing.small,
                runSpacing: SketchSpacing.small,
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
          ),
        ),
      ),
    );
  }
}

/// A box to attach files: a dashed pencil line round a glyph, a line of
/// text and a key that opens the app's own file chooser ([onPressed]: the
/// picking is the app's, through `file_selector` or the like). The chosen
/// [files] stand under it by name, each with a key that takes it away. An
/// app that takes drops sets [dragging] while a file is over the box, and
/// its dashed line goes over in the accent pencil, heavier.
///
/// ```dart
/// SketchFileUpload(buttonLabel: const Text('Choose a file'), files: names, onPressed: chooseFiles, onRemoved: removeFile)
/// ```
///
/// {@category Forms}
class SketchFileUpload extends StatelessWidget {
  /// A file box holding [files].
  const SketchFileUpload({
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

  /// The text in the box over its key (what to attach); null for none.
  final Widget? message;

  /// The key's text (`Choose a file`): what the app's chooser does, the
  /// app's own, as a button's are.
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

  /// Whether a dragged file is over the box: its dashed line goes over in
  /// the accent pencil, half again as heavy, until the file leaves or is let
  /// go. A box that is off, or wrong, keeps its line.
  final bool dragging;

  /// Overrides, over [SketchThemeData.fileUploadStyle], for the box: its
  /// paper ([RawStyle.backgroundColor]), its dashed line ([RawStyle.side], else
  /// [RawStyle.sideColor]; the danger colour stays when it is wrong, and the faint
  /// line when off, unless the style gives that state a colour), its space
  /// ([RawStyle.padding]) and size, its text ([RawStyle.foregroundColor],
  /// [RawStyle.textStyle]) and its glyph ([RawStyle.iconColor],
  /// [RawStyle.iconSize]). `shape`, `borderRadius`, `corners`, `depth` and
  /// `shadows` don't apply: its dashes follow a box drawn by hand.
  ///
  /// Reads only `fill`, `foreground`, `iconColor`, `edge`, `side`, `padding`,
  /// `minimumSize`, `maximumSize`, `fixedSize`, `textStyle` and `iconSize`.
  final SketchStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = SketchTheme.of(context);
    final c = theme.colors;
    final words = RawWidgetsLocalizations.of(context);
    final enabled = onPressed != null;
    final layered = RawStyleOf(
      [style, theme.fileUploadStyle],
      {
        if (!enabled) WidgetState.disabled,
        if (errorText != null || error != null) WidgetState.error,
      },
    );
    final side = layered.side;
    final paper = layered.backgroundColor;
    final lit = dragging && enabled && errorText == null && error == null;
    return SketchField(
      labelText: labelText,
      label: label,
      helperText: helperText,
      helper: helper,
      errorText: errorText,
      error: error,
      enabled: enabled,
      mergeSemantics: false,
      child: SketchOwnFocus(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            sketchSized(
              layered,
              CustomPaint(
                painter: _DashedBox(
                  color: side?.style == BorderStyle.none
                      ? const Color(0x00000000)
                      : sketchLineColor(
                          layered,
                          errorText != null || error != null
                              ? c.danger
                              : lit
                              ? c.accent
                              : enabled
                              ? c.pencil
                              : c.disabledLine,
                        )!,
                  stroke: (side?.width ?? theme.stroke) * (lit ? 1.5 : 1),
                  roughness: theme.effects.line,
                  fill: paper,
                ),
                child: Padding(
                  padding: sketchPadding(
                    layered,
                    context,
                    const EdgeInsets.all(SketchSpacing.large),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      sketchGlyph(
                        context,
                        RawGlyph.upload,
                        size: layered.iconSize ?? 24,
                        color: enabled
                            ? layered.iconColor ?? c.textMuted
                            : c.disabledText,
                      ),
                      if (message case final message?) ...[
                        const SizedBox(height: SketchSpacing.small),
                        sketchSlotText(
                          message,
                          textAlign: TextAlign.center,
                          style: theme.textTheme.bodySmall
                              .merge(layered.textStyle)
                              .copyWith(
                                color: enabled
                                    ? layered.foregroundColor ?? c.textMuted
                                    : c.disabledText,
                              ),
                        ),
                      ],
                      const SizedBox(height: SketchSpacing.medium),
                      SketchButton(
                        small: true,
                        onPressed: onPressed,
                        icon: sketchGlyph(context, SketchGlyph.attach),
                        child: buttonLabel,
                      ),
                    ],
                  ),
                ),
              ),
            ),
            for (final (i, name) in files.indexed)
              Padding(
                padding: const EdgeInsets.only(top: SketchSpacing.small),
                child: Row(
                  children: [
                    sketchGlyph(
                      context,
                      SketchGlyph.file,
                      size: 18,
                      color: c.textMuted,
                    ),
                    const SizedBox(width: SketchSpacing.small),
                    Expanded(
                      child: Text(
                        name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.body,
                      ),
                    ),
                    if (onRemoved != null)
                      SketchIconButton(
                        icon: sketchGlyph(context, RawGlyph.clear),
                        semanticLabel: '${words.deleteButtonTooltip} $name',
                        onPressed: () => onRemoved!(i),
                      ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

// A pencil line drawn in dashes round a box, the box drawn by hand: the
// dashes follow its wander.
class _DashedBox extends CustomPainter {
  const _DashedBox({
    required this.color,
    required this.stroke,
    required this.roughness,
    this.fill,
  });

  final Color color;
  final double stroke;
  final double roughness;
  final Color? fill;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = (Offset.zero & size).deflate(stroke);
    if (rect.isEmpty) return;
    final wobble =
        math.min(
          SketchMetrics.maxWobble,
          SketchMetrics.wobbleShare * rect.shortestSide,
        ) *
        roughness;
    final outline = Path();
    SketchPencil.box(0x6473, rect, wobble: wobble, overshoot: 0, fill: outline);
    if (fill case final paper?) {
      canvas.drawPath(outline, Paint()..color = paper);
    }
    final pen = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round;
    final dashes = Path();
    for (final metric in outline.computeMetrics()) {
      for (var d = 0.0; d < metric.length; d += 12) {
        dashes.addPath(
          metric.extractPath(d, math.min(d + 7, metric.length)),
          Offset.zero,
        );
      }
    }
    canvas.drawPath(dashes, pen);
  }

  @override
  bool shouldRepaint(_DashedBox old) =>
      old.color != color ||
      old.stroke != stroke ||
      old.roughness != roughness ||
      old.fill != fill;
}
