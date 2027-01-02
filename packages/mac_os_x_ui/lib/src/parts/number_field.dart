import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../paint/canvas.dart';
import '../paint/gel.dart';
import '../paint/gels.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'field.dart';
import 'text_field.dart';

/// A text field for a number, with two little arrows beside it to change it.
/// Holding one keeps changing it.
///
/// The up and down arrow keys change it by [step], Page Up and Page Down by
/// [pageStep].
///
/// ```dart
/// MacOsXNumberField(
///   labelText: 'Copies:',
///   value: copies,
///   min: 1,
///   onChanged: (value) => setState(() => copies = value),
/// )
/// ```
///
/// {@category Forms}
class MacOsXNumberField extends StatelessWidget {
  /// A number field with [value].
  const MacOsXNumberField({
    super.key,
    required this.value,
    required this.onChanged,
    this.min,
    this.max,
    this.step = 1,
    this.pageStep,
    this.fractionDigits,
    this.controller,
    this.focusNode,
    this.autofocus = false,
    this.labelText,
    this.semanticLabel,
    this.semanticFormatterCallback,
    this.style,
  });

  /// The number; null for none.
  final double? value;

  /// Called with the new number, or with null when the field is cleared; null
  /// disables it.
  final ValueChanged<double?>? onChanged;

  /// The lowest number; no limit when null.
  final double? min;

  /// The highest number; no limit when null.
  final double? max;

  /// How much an arrow or an arrow key changes the number.
  final double step;

  /// How much Page Up and Page Down change it; ten times [step] when null.
  final double? pageStep;

  /// How many decimals a typed number keeps; as many as [step] has when null.
  final int? fractionDigits;

  /// The controller of the text; null creates one.
  final TextEditingController? controller;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// The label above it.
  final String? labelText;

  /// The name for a screen reader, when there is no [labelText].
  final String? semanticLabel;

  /// Writes the number for a screen reader, such as "3 copies"; null reads only
  /// the number.
  final String Function(double value)? semanticFormatterCallback;

  /// Its style, over [MacOsXThemeData.textFieldStyle].
  ///
  /// Uses only `backgroundColor`, `foregroundColor`, `padding`,
  /// `minimumSize` and `textStyle`.
  final MacOsXStyle? style;

  @override
  Widget build(BuildContext context) {
    final enabled = onChanged != null;
    return MacOsXField(
      labelText: labelText,
      enabled: enabled,
      focusNode: focusNode,
      child: RawNumberField(
        value: value,
        onChanged: onChanged,
        min: min,
        max: max,
        step: step,
        pageStep: pageStep,
        fractionDigits: fractionDigits,
        controller: controller,
        focusNode: focusNode,
        autofocus: autofocus,
        semanticLabel: semanticLabel ?? labelText,
        semanticFormatterCallback: semanticFormatterCallback,
        mouseCursor: SystemMouseCursors.basic,
        // The second step comes after 400 milliseconds.
        repeatDelay: const Duration(milliseconds: 300),
        repeatInterval: const Duration(milliseconds: 100),
        fieldBuilder: (context, field) => MacOsXTextField(
          controller: field.controller,
          focusNode: field.focusNode,
          keyboardType: field.keyboardType,
          inputFormatters: field.inputFormatters,
          onEditingComplete: field.onEditingComplete,
          enabled: enabled,
          style: style,
        ),
        buttonBuilder: (context, button) =>
            _ArrowFace(isUp: button.isIncrement, states: button.states),
        layoutBuilder: (context, field, decrement, increment) => _WithArrows(
          field: field,
          decrement: decrement,
          increment: increment,
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DoubleProperty('value', value))
      ..add(DoubleProperty('min', min, defaultValue: null))
      ..add(DoubleProperty('max', max, defaultValue: null));
  }
}

// A field with two little arrows beside it, one over the other. With a finger
// they stand side by side, large enough each.
class _WithArrows extends StatelessWidget {
  const _WithArrows({
    required this.field,
    required this.decrement,
    required this.increment,
  });

  final Widget field, decrement, increment;

  @override
  Widget build(BuildContext context) {
    final scale = macOsXScaleOf(
      context,
      MacOsXTheme.of(context).textTheme.body,
    );
    final target = RawTapTargets.of(context).sizeOn();
    final arrows = MacOsXTheme.isTouched(context)
        ? Row(
            mainAxisSize: MainAxisSize.min,
            spacing: 4,
            children: [
              for (final arrow in [decrement, increment])
                SizedBox.fromSize(size: target, child: arrow),
            ],
          )
        : SizedBox(
            width: 13 * scale,
            height: 22 * scale,
            child: Column(
              children: [
                Expanded(child: increment),
                Expanded(child: decrement),
              ],
            ),
          );
    return Row(
      spacing: 4 * scale,
      children: [
        Expanded(child: MacOsXFieldWithArrows(child: field)),
        // A press of them leaves the keyboard in the field, or where else it is.
        TextFieldTapRegion(child: arrows),
      ],
    );
  }
}

// One of the two arrows: half of a gel that both share, or with a finger one of
// its own.
class _ArrowFace extends StatelessWidget {
  const _ArrowFace({required this.isUp, required this.states});

  final bool isUp;
  final Set<WidgetState> states;

  @override
  Widget build(BuildContext context) {
    final theme = MacOsXTheme.of(context);
    final touched = MacOsXTheme.isTouched(context);
    final scale = macOsXScaleOf(context, theme.textTheme.body);
    final pressed = states.contains(WidgetState.pressed);
    final opacity = states.contains(WidgetState.disabled) ? .5 : 1.0;
    final ink = theme.colors.text;
    return MacOsXPaint(
      painter: (canvas) {
        final MacOsXCanvas(size: Size(:width, :height)) = canvas;
        // A triangle on [foot], [high] pixels high.
        void arrow(double foot, double wide, double high) => canvas.fill(
          macOsXTriangle(
            width / 2,
            foot + (isUp ? -high : high),
            wide,
            isUp ? high : -high,
          ),
          ink.withValues(alpha: ink.a * opacity),
        );
        if (touched) {
          final high = 24 * scale, top = (height - high) / 2;
          canvas.gel(
            0,
            top,
            width,
            high,
            MacOsXGelLook(
              pressed ? MacOsXGels.popupEnd : MacOsXGels.popup,
              opacity: opacity,
              scale: scale,
            ),
          );
          return arrow(
            height / 2 + (isUp ? 2 : -3) * scale,
            6 * scale,
            5 * scale,
          );
        }
        final top = isUp ? 0.0 : -height;
        canvas.canvas
          ..save()
          ..clipRect(
            Rect.fromLTRB(
              -4 * scale,
              isUp ? -4 * scale : 0,
              width + 4 * scale,
              isUp ? height : height + 6 * scale,
            ),
            doAntiAlias: false,
          );
        canvas.gel(
          0,
          top,
          width,
          2 * height,
          MacOsXGelLook(
            !pressed
                ? MacOsXGels.steps
                : isUp
                ? MacOsXGels.stepsUpPressed
                : MacOsXGels.stepsDownPressed,
            opacity: opacity,
            scale: scale,
          ),
        );
        canvas.canvas.restore();
        arrow((isUp ? 8 : 3) * scale, 4.2 * scale, 3.9 * scale);
      },
      child: const SizedBox.expand(),
    );
  }
}
