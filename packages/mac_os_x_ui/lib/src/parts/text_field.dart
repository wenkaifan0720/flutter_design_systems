import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../paint/canvas.dart';
import '../paint/gel.dart';
import '../theme/colors.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'field.dart';

/// A text field, with a label above it if you give one.
///
/// With [maxLines] above 1 or null it has several lines.
///
/// ```dart
/// MacOsXTextField(labelText: 'Name:', onChanged: (value) => name = value)
/// ```
///
/// {@category Forms}
class MacOsXTextField extends StatefulWidget {
  /// A text field.
  const MacOsXTextField({
    super.key,
    this.controller,
    this.focusNode,
    this.labelText,
    this.hintText,
    this.semanticLabel,
    this.leading,
    this.trailing,
    this.onChanged,
    this.onSubmitted,
    this.onEditingComplete,
    this.keyboardType,
    this.textInputAction,
    this.textCapitalization = TextCapitalization.none,
    this.textAlign = TextAlign.start,
    this.obscureText = false,
    this.autofillHints,
    this.inputFormatters,
    this.enabled = true,
    this.readOnly = false,
    this.autofocus = false,
    this.maxLines = 1,
    this.minLines,
    this.maxLength,
    this.statesController,
    this.style,
  });

  /// The text; null creates a controller.
  final TextEditingController? controller;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// The label above it. In a dialog the label stands before it: see
  /// [MacOsXField].
  final String? labelText;

  /// Grey text in it while it is empty, such as "Find a task".
  final String? hintText;

  /// The name for a screen reader, when there is no [labelText].
  final String? semanticLabel;

  /// Something before the text, such as an icon.
  final Widget? leading;

  /// Something after the text, such as a small button.
  final Widget? trailing;

  /// Called as the text changes.
  final ValueChanged<String>? onChanged;

  /// Called with the text when the user presses Return, or the button for done
  /// on an on-screen keyboard.
  final ValueChanged<String>? onSubmitted;

  /// Called when the user submits the text, before [onSubmitted].
  final VoidCallback? onEditingComplete;

  /// The kind of keyboard to show, such as one for numbers.
  final TextInputType? keyboardType;

  /// What the button for done on an on-screen keyboard says and does.
  final TextInputAction? textInputAction;

  /// How text is capitalised while typing.
  final TextCapitalization textCapitalization;

  /// How the text is aligned.
  final TextAlign textAlign;

  /// Whether the text is hidden.
  final bool obscureText;

  /// What autofill can fill in.
  final Iterable<String>? autofillHints;

  /// Rules for what can be typed.
  final List<TextInputFormatter>? inputFormatters;

  /// Whether it can be used.
  final bool enabled;

  /// Whether the text can be selected but not changed.
  final bool readOnly;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// The most lines it grows to; null for no limit.
  final int? maxLines;

  /// The least lines it shows.
  final int? minLines;

  /// The most characters; null for no limit.
  final int? maxLength;

  /// The states it shows; null creates a controller.
  final WidgetStatesController? statesController;

  /// Its style, over [MacOsXThemeData.textFieldStyle].
  ///
  /// Uses only `backgroundColor`, `foregroundColor`, `padding`,
  /// `minimumSize` and `textStyle`.
  final MacOsXStyle? style;

  @override
  State<MacOsXTextField> createState() => _MacOsXTextFieldState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('labelText', labelText, defaultValue: null))
      ..add(StringProperty('hintText', hintText, defaultValue: null))
      ..add(FlagProperty('enabled', value: enabled, ifFalse: 'disabled'))
      ..add(IntProperty('maxLines', maxLines, defaultValue: 1));
  }
}

class _MacOsXTextFieldState extends State<MacOsXTextField> {
  TextEditingController? _ownController;
  FocusNode? _ownFocus;

  TextEditingController get _controller =>
      widget.controller ?? (_ownController ??= TextEditingController());

  FocusNode get _focus =>
      widget.focusNode ??
      (_ownFocus ??= FocusNode(debugLabel: 'MacOsXTextField'));

  @override
  void dispose() {
    _ownController?.dispose();
    _ownFocus?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = MacOsXTheme.of(context);
    final c = theme.colors;
    final layers = [widget.style, theme.textFieldStyle];
    final disabled = !widget.enabled;
    final steady = RawStyleOf(layers, {if (disabled) WidgetState.disabled});
    final style = theme.textTheme.body.merge(steady.textStyle);
    final ink = macOsXInk(steady.foregroundColor ?? c.text, disabled: disabled);
    final line = macOsXLineOf(context, style);
    final tall =
        defaultTargetPlatform == TargetPlatform.iOS ||
        defaultTargetPlatform == TargetPlatform.macOS;
    final field = RawTextField(
      controller: _controller,
      focusNode: _focus,
      statesController: widget.statesController,
      keyboardType: widget.keyboardType,
      textInputAction: widget.textInputAction,
      textCapitalization: widget.textCapitalization,
      textAlign: widget.textAlign,
      obscureText: widget.obscureText,
      autofillHints: widget.autofillHints,
      inputFormatters: widget.inputFormatters,
      enabled: widget.enabled,
      readOnly: widget.readOnly,
      autofocus: widget.autofocus,
      hintText: widget.hintText,
      maxLines: widget.maxLines,
      minLines: widget.minLines,
      maxLength: widget.maxLength,
      onChanged: widget.onChanged,
      onSubmitted: widget.onSubmitted,
      onEditingComplete: widget.onEditingComplete,
      style: style.copyWith(color: ink),
      cursorWidth: 1,
      // As high as a line: on iOS and macOS Flutter draws the caret two pixels
      // taller than asked, and centres it.
      cursorHeight: line - (tall ? 2 : 0),
      cursorRadius: Radius.zero,
      cursorOpacityAnimates: false,
      cursorOffset: Offset.zero,
      cursorColor: ink,
      selectionColor: c.selection,
      builder: (context, details) {
        final states = details.states;
        final look = RawStyleOf(layers, states);
        final scale = macOsXScaleOf(context, style);
        final MacOsXTextField(:leading, :trailing) = widget;
        final round = MacOsXRoundField.isIn(context);
        final touched = MacOsXTheme.isTouched(context);
        // A finger's is as high as the round one.
        final least = (round || touched ? 24 : 21) * scale;
        final side =
            (round
                ? 8
                : touched
                ? 6
                : 4) *
            scale;
        final edge = math.max(0.0, least - line);
        final above = (edge / 2 - .01).roundToDouble();
        final room =
            look.padding(Directionality.of(context)) ??
            EdgeInsetsDirectional.fromSTEB(
              side,
              round && trailing != null ? 0 : above,
              round && trailing != null
                  ? 0
                  : round
                  ? 10 * scale
                  : side,
              round && trailing != null ? 0 : edge - above,
            ).resolve(Directionality.of(context));
        final hint = details.hintText;
        final words = hint == null
            ? details.editableText
            : RawTextFieldHint(
                field: details,
                fadeDuration: Duration.zero,
                hint: Text(
                  hint,
                  maxLines: widget.maxLines,
                  overflow: TextOverflow.ellipsis,
                  textAlign: widget.textAlign,
                  style: style.copyWith(color: c.secondaryText),
                ),
              );
        return RawTapTargetPadding(
          mergeSemantics: !MacOsXFieldWithArrows.isIn(context),
          child: MacOsXPaint(
            minSize: look.minimumSize ?? Size(24 * scale, least),
            painter: (canvas) => (round ? _roundFace : macOsXFieldFace)(
              canvas,
              c,
              color: look.backgroundColor ?? c.field,
              scale: scale,
              isFocused: states.contains(WidgetState.focused),
              isDisabled: states.contains(WidgetState.disabled),
            ),
            child: Padding(
              padding: room,
              child: leading == null && trailing == null
                  ? words
                  : Row(
                      spacing: 4 * scale,
                      children: [
                        ?leading,
                        Expanded(child: words),
                        ?trailing,
                      ],
                    ),
            ),
          ),
        );
      },
    );
    final name = widget.semanticLabel;
    return MacOsXField(
      labelText: widget.labelText,
      enabled: widget.enabled,
      focusNode: _focus,
      child: widget.labelText == null && name != null
          ? Semantics(label: name, child: field)
          : field,
    );
  }
}

/// Draws the sunk surface of a field in [color] over the whole [canvas]. With the
/// focus three blue lines run round it, and its own lines are blue too.
void macOsXFieldFace(
  MacOsXCanvas canvas,
  MacOsXColors c, {
  required Color color,
  double scale = 1,
  bool isFocused = false,
  bool isDisabled = false,
}) {
  final MacOsXCanvas(size: Size(:width, :height)) = canvas;
  Color ink(int value) => macOsXInk(Color(value), disabled: isDisabled);
  // The outer and the inner line of each side.
  final (top, side, foot) = canvas.isDark
      ? isFocused
            ? (
                (ink(0xFF5F8FC4), ink(0xFF2B3A50)),
                (ink(0xFF5F8FC4), ink(0xFF2B3A50)),
                (ink(0xFF5F8FC4), ink(0xFF2B3A50)),
              )
            : (
                (ink(0xFF000000), ink(0xFF0D0E10)),
                (ink(0xFF0C0C0E), macOsXInk(color, disabled: isDisabled)),
                (ink(0xFF4A4C52), macOsXInk(color, disabled: isDisabled)),
              )
      : isFocused
      ? (
          (ink(0xFF7B94AD), ink(0xFFADBDC6)),
          (ink(0xFF9CB5CE), ink(0xFFCED6DE)),
          (ink(0xFFADC6DE), ink(0xFFD6E7EF)),
        )
      : (
          (ink(0xFF7C7C7C), ink(0xFFC3C3C3)),
          (ink(0xFFC6C6C6), ink(0xFFEFEFEF)),
          (ink(0xFFDEDEDE), macOsXInk(color, disabled: isDisabled)),
        );
  canvas
    ..rect(2, 2, width - 4, height - 4, macOsXInk(color, disabled: isDisabled))
    ..rect(0, 0, width, 1, top.$1)
    ..rect(0, 1, width, 1, top.$2)
    ..rect(0, 2, 1, height - 3, side.$1)
    ..rect(width - 1, 2, 1, height - 3, side.$1)
    ..rect(1, 2, 1, height - 4, side.$2)
    ..rect(width - 2, 2, 1, height - 4, side.$2)
    ..rect(1, height - 2, width - 2, 1, foot.$2)
    ..rect(0, height - 1, width, 1, foot.$1);
  if (isFocused) {
    canvas.ring(
      0,
      0,
      width,
      height,
      MacOsXRing(c.focus, radius: 1, scale: scale),
    );
  }
}

// The same with round ends, as a field to search with has.
void _roundFace(
  MacOsXCanvas canvas,
  MacOsXColors c, {
  required Color color,
  double scale = 1,
  bool isFocused = false,
  bool isDisabled = false,
}) {
  final Size(:width, :height) = canvas.size;
  final round = Radius.circular(height / 2);
  final box = RRect.fromRectAndRadius(Offset.zero & canvas.size, round);
  final alpha = isDisabled ? .5 : 1.0;
  canvas.canvas
    ..drawRRect(box, Paint()..color = macOsXInk(color, disabled: isDisabled))
    ..save()
    ..clipRRect(box);
  // The shadow of the upper edge.
  for (final (down, width, dark) in const [
    (1.0, 1.0, .2),
    (1.0, 2.5, .14),
    (1.0, 5.0, .07),
  ]) {
    canvas.canvas.drawRRect(
      box.shift(Offset(0, down)),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = width
        ..color = Color.from(alpha: dark * alpha, red: 0, green: 0, blue: 0),
    );
  }
  canvas.canvas.restore();
  canvas.canvas.drawRRect(
    box.deflate(.5),
    Paint()
      ..style = PaintingStyle.stroke
      ..color = macOsXInk(
        isFocused
            ? canvas.either(const Color(0xFF7B94AD), const Color(0xFF5F8FC4))
            : canvas.either(const Color(0xFF858585), const Color(0xFF0C0C0E)),
        disabled: isDisabled,
      ),
  );
  if (isFocused) {
    canvas.ring(
      0,
      0,
      width,
      height,
      MacOsXRing(c.focus, radius: height / 2, scale: scale),
    );
  }
}

/// Gives the field in [child] round ends, as one to search with has.
class MacOsXRoundField extends InheritedWidget {
  /// The field in [child] is round.
  const MacOsXRoundField({super.key, required super.child});

  /// Whether the field at [context] is one.
  static bool isIn(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<MacOsXRoundField>() != null;

  @override
  bool updateShouldNotify(MacOsXRoundField oldWidget) => false;
}

/// Says that the field in [child] has little arrows beside it, and is one control
/// with them for a screen reader.
class MacOsXFieldWithArrows extends InheritedWidget {
  /// The field in [child] is a part of another control.
  const MacOsXFieldWithArrows({super.key, required super.child});

  /// Whether the field at [context] is one.
  static bool isIn(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<MacOsXFieldWithArrows>() !=
      null;

  @override
  bool updateShouldNotify(MacOsXFieldWithArrows oldWidget) => false;
}
