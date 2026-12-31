/// Sketch's other fields: search, password, input group, one-time code, number,
/// select, combobox, tag input and file upload.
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
import 'parts/dashed_box.dart';
import 'parts/field_box.dart';
import 'parts/field_rows.dart';
import 'parts/menu.dart';
import 'parts/state_wash.dart';
import 'parts/styled.dart';
import 'pencil.dart';
import 'text_field.dart';
import 'theme.dart';

/// A search field, with a button to clear the text.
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

  /// The text; null creates a controller.
  final TextEditingController? controller;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// Shown while it is empty.
  final String? hintText;

  /// Shown while it is empty, in place of [hintText].
  final Widget? hint;

  /// The label above it.
  final String? labelText;

  /// A widget in place of [labelText].
  final Widget? label;

  /// The name for a screen reader; null uses [labelText], or else says "Search"
  /// in the user's language.
  final String? semanticLabel;

  /// Called as the text changes, also when it is cleared.
  final ValueChanged<String>? onChanged;

  /// Called when the text is submitted.
  final ValueChanged<String>? onSubmitted;

  /// Whether it can be used.
  final bool enabled;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// The style; it overrides [SketchThemeData.textFieldStyle]. See
  /// [SketchTextField.style].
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
    return RawEscapeClears(
      child: SketchTextField(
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
      ),
    );
  }
}

/// A password field, with a button that shows and hides the text.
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

  /// The text; null creates a controller.
  final TextEditingController? controller;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// The label above it.
  final String? labelText;

  /// A widget in place of [labelText].
  final Widget? label;

  /// Shown while it is empty.
  final String? hintText;

  /// Shown while it is empty, in place of [hintText].
  final Widget? hint;

  /// The help text under it.
  final String? helperText;

  /// A widget in place of [helperText].
  final Widget? helper;

  /// The error text under it.
  final String? errorText;

  /// A widget in place of [errorText].
  final Widget? error;

  /// Called as the text changes.
  final ValueChanged<String>? onChanged;

  /// Called when the text is submitted.
  final ValueChanged<String>? onSubmitted;

  /// Checks the text in a `RawForm`: it returns the error text, or null if
  /// there is no error.
  final FormFieldValidator<String>? validator;

  /// Whether it can be used.
  final bool enabled;

  /// What autofill can put in.
  final Iterable<String>? autofillHints;

  /// The style; it overrides [SketchThemeData.textFieldStyle]. See
  /// [SketchTextField.style].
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

/// A text field with a fixed text before or after it, such as "https://" or
/// "kg".
///
/// ```dart
/// SketchInputGroup(labelText: 'Weight', suffixText: 'kg', keyboardType: TextInputType.number, onChanged: setWeight)
/// ```
///
/// {@category Forms}
class SketchInputGroup extends StatefulWidget {
  /// A text field with [prefixText] and [suffixText].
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

  /// The text; null creates a controller.
  final TextEditingController? controller;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// The label above it.
  final String? labelText;

  /// A widget in place of [labelText].
  final Widget? label;

  /// Shown while it is empty.
  final String? hintText;

  /// Shown while it is empty, in place of [hintText].
  final Widget? hint;

  /// The help text under it.
  final String? helperText;

  /// A widget in place of [helperText].
  final Widget? helper;

  /// The error text under it.
  final String? errorText;

  /// A widget in place of [errorText].
  final Widget? error;

  /// The style; it overrides [SketchThemeData.inputGroupStyle] and
  /// [SketchThemeData.textFieldStyle]. `side` is also for the lines beside
  /// [prefixText] and [suffixText]. See [SketchTextField.style].
  ///
  /// Doesn't use `iconColor`, `iconSize` and `mouseCursor`.
  final SketchStyle? style;

  /// The text before the field.
  final String? prefixText;

  /// The text after the field.
  final String? suffixText;

  /// The keyboard to show.
  final TextInputType? keyboardType;

  /// What can be typed.
  final List<TextInputFormatter>? inputFormatters;

  /// Called as the text changes.
  final ValueChanged<String>? onChanged;

  /// Whether it can be used.
  final bool enabled;

  @override
  State<SketchInputGroup> createState() => _SketchInputGroupState();
}

/// The width of a prefix or suffix with the text [words], its padding and its
/// line; 0 for null.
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

/// A field for a one-time code, with a box for each digit. The code can be
/// typed or pasted.
///
/// ```dart
/// SketchOtpField(length: 6, onCompleted: verify)
/// ```
///
/// {@category Forms}
class SketchOtpField extends StatelessWidget {
  /// A field for a code of [length] digits.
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

  /// The number of digits.
  final int length;

  /// The code; null creates a controller.
  final RawOtpController? controller;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// Called when the code changes.
  final ValueChanged<String>? onChanged;

  /// Called with the complete code.
  final ValueChanged<String>? onCompleted;

  /// The error text under it.
  final String? errorText;

  /// A widget in place of [errorText].
  final Widget? error;

  /// Whether the digits show as dots.
  final bool obscureText;

  /// Whether it can be used.
  final bool enabled;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// The name for a screen reader; null says "One-time code" in the user's
  /// language.
  final String? semanticLabel;

  /// The style; it overrides [SketchThemeData.otpFieldStyle] and
  /// [SketchThemeData.textFieldStyle]. It is for each box, which is 44 by 52 by
  /// default. See [SketchTextField.style].
  ///
  /// Doesn't use `iconColor`, `iconSize` and `mouseCursor`.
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

/// A field for a number, with two buttons that lower and raise it. The up and
/// down arrow keys change it too. It stays between [min] and [max].
///
/// ```dart
/// SketchNumberField(labelText: 'Copies', value: copies, min: 1, max: 9, onChanged: setCopies)
/// ```
///
/// {@category Forms}
class SketchNumberField extends StatefulWidget {
  /// A number field with [value].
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

  /// The number; null if it is empty.
  final double? value;

  /// Called with the new number, or with null when it is cleared; null disables
  /// the field.
  final ValueChanged<double?>? onChanged;

  /// The smallest number.
  final double? min;

  /// The largest number.
  final double? max;

  /// How much a button or an arrow key changes it.
  final double step;

  /// The number of decimals; null shows as many as [step] needs.
  final int? fractionDigits;

  /// The label above it.
  final String? labelText;

  /// A widget in place of [labelText].
  final Widget? label;

  /// The help text under it.
  final String? helperText;

  /// A widget in place of [helperText].
  final Widget? helper;

  /// The error text under it.
  final String? errorText;

  /// A widget in place of [errorText].
  final Widget? error;

  /// The name for a screen reader; null uses [labelText].
  final String? semanticLabel;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// The style; it overrides [SketchThemeData.numberFieldStyle] and
  /// [SketchThemeData.textFieldStyle]. `overlayColor`, `iconColor` and
  /// `iconSize` are for the two buttons, the sizes for the whole field. See
  /// [SketchTextField.style].
  ///
  /// Doesn't use `mouseCursor`.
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
              return SizedBox.square(
                dimension: 40,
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
                MouseRegion(
                  cursor: enabled ? SystemMouseCursors.text : MouseCursor.defer,
                  // A tap beside, over or under the number is the number's.
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    excludeFromSemantics: true,
                    onTap: enabled ? _focus.requestFocus : null,
                    child: SketchFieldBox(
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
        ),
      ),
    );
  }
}

/// An option of a [SketchSelect].
///
/// {@category Forms}
@immutable
class SketchSelectItem<T> {
  /// An option for [value] with [label].
  const SketchSelectItem({
    required this.value,
    required this.label,
    this.enabled = true,
    this.child,
  });

  /// The value that choosing it gives.
  final T value;

  /// Its label.
  final String label;

  /// What the list shows for it, in place of [label].
  final Widget? child;

  /// Whether it can be chosen.
  final bool enabled;
}

/// A field that opens a list to choose one option from. The arrow keys move
/// through the list, Enter chooses and Escape closes it.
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

  /// The options, in order.
  final List<SketchSelectItem<T>> items;

  /// The chosen value; null shows [hintText].
  final T? value;

  /// Called with the value the user chose; null disables it.
  final ValueChanged<T>? onChanged;

  /// The label above it.
  final String? labelText;

  /// A widget in place of [labelText].
  final Widget? label;

  /// Shown while nothing is chosen.
  final String? hintText;

  /// Shown while nothing is chosen, in place of [hintText].
  final Widget? hint;

  /// The help text under it.
  final String? helperText;

  /// A widget in place of [helperText].
  final Widget? helper;

  /// The error text under it.
  final String? errorText;

  /// A widget in place of [errorText].
  final Widget? error;

  /// The name for a screen reader, if there is no [labelText].
  final String? semanticLabel;

  /// The style; it overrides [SketchThemeData.selectStyle] and
  /// [SketchThemeData.textFieldStyle]. It is for the field; the list has
  /// [menuStyle]. See [SketchTextField.style].
  ///
  /// Also uses `tapTargetSize`.
  final SketchStyle? style;

  /// The style of the list; it overrides [SketchThemeData.menuStyle].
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
          anchorBuilder: (context, anchor) => RawSelectKeys(
            isOpen: anchor.isOpen,
            onOpen: change == null ? null : anchor.open,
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
              child: SketchFieldRows(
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

/// A text field that suggests options as the user types. The arrow keys move
/// through the list and Enter chooses one. With [requireSelection] it can hold
/// no other text.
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

  /// The options.
  final Iterable<T> options;

  /// Called with the option the user chose.
  final ValueChanged<T>? onSelected;

  /// The chosen option.
  final T? value;

  /// The text of an option.
  final String Function(T option) displayStringForOption;

  /// Builds the row of an option in the list, in place of its text.
  final Widget Function(BuildContext context, T option)? optionBuilder;

  /// The label above it.
  final String? labelText;

  /// A widget in place of [labelText].
  final Widget? label;

  /// Shown while it is empty.
  final String? hintText;

  /// Shown while it is empty, in place of [hintText].
  final Widget? hint;

  /// The help text under it.
  final String? helperText;

  /// A widget in place of [helperText].
  final Widget? helper;

  /// The error text under it.
  final String? errorText;

  /// A widget in place of [errorText].
  final Widget? error;

  /// Whether it can only hold an option, and not other text.
  final bool requireSelection;

  /// Whether it can be used.
  final bool enabled;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// The style; it overrides [SketchThemeData.comboboxStyle] and
  /// [SketchThemeData.textFieldStyle]. It is for the field; the list has
  /// [menuStyle]. See [SketchTextField.style].
  ///
  /// Doesn't use `mouseCursor`.
  final SketchStyle? style;

  /// The style of the list; it overrides [SketchThemeData.menuStyle].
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
          // One row is marked, the pointer's or the keys'; none as it opens.
          highlightFollowsPointer: true,
          focusedByKeysOnly: true,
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
              // A press on the sign, or beside the words, is the field's.
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                excludeFromSemantics: true,
                onTap: widget.enabled ? field.focusNode.requestFocus : null,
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
          ),
          optionBuilder: (context, option, states) => SketchMenuRow(
            styles: menu,
            label: widget.displayStringForOption(option),
            enabled: !states.contains(WidgetState.disabled),
            selected: option == widget.value,
            content: widget.optionBuilder?.call(context, option),
            highlighted:
                states.contains(WidgetState.focused) ||
                states.contains(WidgetState.hovered),
            focused: states.contains(WidgetState.focused),
          ),
          motion: _listMotion(context),
          surfaceBuilder: (context, list) => _listSheet(context, panel, list),
          emptyBuilder: (context) => Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: 10,
              vertical: SketchSpacing.medium,
            ),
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

// The sheet of a field's options, as far from the field as a select's, over it
// and under it.
Widget _listSheet(BuildContext context, RawStyleOf panel, Widget list) =>
    Padding(
      padding: const EdgeInsets.symmetric(vertical: SketchSpacing.tight),
      child: SketchPanelReveal(
        animation: RawCombobox.animationOf(context),
        below: RawCombobox.sideOf(context) != RawPopoverSide.above,
        child: SketchPanel(
          style: panel,
          child: SketchFieldRows(child: list),
        ),
      ),
    );

/// A field for several values, each a tag with a button to remove it. It
/// suggests [options] as the user types.
///
/// With [onCreate], Enter or a comma makes a new value from the text. Backspace
/// in the empty field goes to the last tag, and once more removes it.
///
/// ```dart
/// SketchTagInput<String>(labelText: 'Shelves', values: shelves, options: const ['Fiction', 'Poetry'], onCreate: (text) => text, onChanged: setShelves)
/// ```
///
/// {@category Forms}
class SketchTagInput<T extends Object> extends StatefulWidget {
  /// A field with [values].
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

  /// The options to suggest.
  final Iterable<T> options;

  /// Makes a new value from the text; null allows only [options].
  final T? Function(String text)? onCreate;

  /// The text of a value.
  final String Function(T value) displayStringForOption;

  /// Builds the row of an option in the list, in place of its text.
  final Widget Function(BuildContext context, T option)? optionBuilder;

  /// The label above it.
  final String? labelText;

  /// A widget in place of [labelText].
  final Widget? label;

  /// Shown while it is empty.
  final String? hintText;

  /// Shown while it is empty, in place of [hintText].
  final Widget? hint;

  /// The help text under it.
  final String? helperText;

  /// A widget in place of [helperText].
  final Widget? helper;

  /// The error text under it.
  final String? errorText;

  /// A widget in place of [errorText].
  final Widget? error;

  /// How many values it can hold; null sets no limit.
  final int? maxTags;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// The style; it overrides [SketchThemeData.tagInputStyle] and
  /// [SketchThemeData.textFieldStyle]. It is for the field; the list has
  /// [menuStyle], and the tags [SketchThemeData.tagStyle]. See
  /// [SketchTextField.style].
  ///
  /// Doesn't use `mouseCursor`.
  final SketchStyle? style;

  /// The style of the list; it overrides [SketchThemeData.menuStyle].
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
    // A line of tags, each with its cross's target, makes the field no higher
    // than another.
    final tall = math.max(32.0, RawTapTargets.of(context).sizeOn().height);
    final room = ((theme.controlHeight - tall) / 2).clamp(0.0, 7.0);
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
            highlightFollowsPointer: true,
            focusedByKeysOnly: true,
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
                  states.contains(WidgetState.hovered),
              focused: states.contains(WidgetState.focused),
            ),
            motion: _listMotion(context),
            surfaceBuilder: (context, list) => _listSheet(context, panel, list),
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
              padding: EdgeInsets.symmetric(horizontal: 8, vertical: room),
              child: Wrap(
                spacing: SketchSpacing.small,
                runSpacing: SketchSpacing.small,
                runAlignment: WrapAlignment.center,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  ...tags,
                  ConstrainedBox(
                    // The hint of an empty field has the whole line.
                    constraints: tags.isEmpty
                        ? const BoxConstraints(minWidth: double.infinity)
                        : const BoxConstraints(minWidth: 120, maxWidth: 480),
                    child: Padding(
                      // Without tags the text starts where a text field's does.
                      padding: EdgeInsetsDirectional.only(
                        start: tags.isEmpty ? 6 : 0,
                      ),
                      child: IntrinsicWidth(child: field),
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
}

/// A place to add files: a button that calls [onPressed], where the app opens a
/// file picker, and a list of the chosen [files], each with a button to remove
/// it.
///
/// If the app accepts dropped files, set [dragging] while one is over it.
///
/// ```dart
/// SketchFileUpload(buttonLabel: const Text('Choose a file'), files: names, onPressed: chooseFiles, onRemoved: removeFile)
/// ```
///
/// {@category Forms}
class SketchFileUpload extends StatelessWidget {
  /// A place to add files.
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

  /// Called when the button is pressed, to open a file picker; null disables
  /// it.
  final VoidCallback? onPressed;

  /// The names of the chosen files.
  final List<String> files;

  /// Called with the index of the file to remove; null shows no buttons to
  /// remove files.
  final ValueChanged<int>? onRemoved;

  /// The label above it.
  final String? labelText;

  /// A widget in place of [labelText].
  final Widget? label;

  /// A text above the button, such as which files it takes.
  final Widget? message;

  /// The label of the button.
  final Widget buttonLabel;

  /// The help text under it.
  final String? helperText;

  /// A widget in place of [helperText].
  final Widget? helper;

  /// The error text under it.
  final String? errorText;

  /// A widget in place of [errorText].
  final Widget? error;

  /// Whether a dragged file is over it, which makes its outline stronger. No
  /// effect while it is disabled or shows an error.
  final bool dragging;

  /// The style; it overrides [SketchThemeData.fileUploadStyle]. `side` is the
  /// dashed line. `shape`, `borderRadius`, `corners` and `shadows` do nothing.
  ///
  /// Doesn't use `overlayColor`, `mouseCursor`, `motion`, `backgroundBuilder`
  /// and `foregroundBuilder`.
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
                painter: SketchDashedBox(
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
                  radii: theme.radiiFor(
                    const RawCorners.all(RawCorner.medium),
                    const Size(320, 120),
                  ),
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

// As the list of a SketchSelect.
RawMotion _listMotion(BuildContext context) {
  final spring = SketchMotion.of(context).panelSpring;
  return RawMotion.spring(
    dampingRatio: spring.dampingRatio,
    stiffness: spring.stiffness,
  );
}
