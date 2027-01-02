import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../theme/style.dart';
import '../theme/theme.dart';
import 'access_text.dart';
import 'common.dart';
import 'field.dart';
import 'field_button.dart';
import 'spin.dart';
import 'text_field.dart';

/// A text field for a number, with two small buttons to change it. Holding one
/// keeps changing it.
///
/// The up and down arrow keys change it by [step], Page Up and Page Down by
/// [pageStep].
///
/// ```dart
/// Win95NumberField(
///   labelText: 'Copies:',
///   value: copies,
///   min: 1,
///   onChanged: (value) => setState(() => copies = value),
/// )
/// ```
///
/// {@category Forms}
class Win95NumberField extends StatelessWidget {
  /// A number field with [value].
  const Win95NumberField({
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
    this.helperText,
    this.errorText,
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

  /// How much a button or an arrow key changes the number.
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

  /// The label above it. The letter after an `&` is its access key, as in a
  /// [Win95AccessText].
  final String? labelText;

  /// What helps to fill in the field, below it.
  final String? helperText;

  /// What is wrong with the value, in red below the field instead of
  /// [helperText].
  final String? errorText;

  /// The name for a screen reader, when there is no [labelText].
  final String? semanticLabel;

  /// Writes the number for a screen reader, such as "3 copies"; null reads only
  /// the number.
  final String Function(double value)? semanticFormatterCallback;

  /// The style of its two buttons, over [Win95ThemeData.numberFieldStyle]. The
  /// field itself has [Win95ThemeData.textFieldStyle].
  ///
  /// Uses only `mouseCursor`.
  final Win95Style? style;

  @override
  Widget build(BuildContext context) {
    final theme = Win95Theme.of(context);
    final enabled = onChanged != null;
    FocusNode? node;
    return Win95Field(
      labelText: labelText,
      helperText: helperText,
      errorText: errorText,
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
        semanticLabel: semanticLabel ?? Win95AccessWords.plain(labelText),
        semanticFormatterCallback: semanticFormatterCallback,
        mouseCursor: win95Cursor([style, theme.numberFieldStyle]),
        // The second step comes after 550 milliseconds.
        repeatDelay: const Duration(milliseconds: 440),
        repeatInterval: const Duration(milliseconds: 110),
        repeatSteps: (held) => held < const Duration(seconds: 2) ? 1 : 5,
        fieldBuilder: (context, field) => Win95FieldWithArrows(
          child: Win95TextField(
            controller: field.controller,
            focusNode: node = field.focusNode,
            keyboardType: field.keyboardType,
            inputFormatters: field.inputFormatters,
            onEditingComplete: field.onEditingComplete,
            enabled: enabled,
            trailing: Win95AtFieldEdge(
              child: SizedBox(width: Win95Spin.widthOf(context)),
            ),
          ),
        ),
        buttonBuilder: (context, button) => Win95SpinFace(
          isIncrement: button.isIncrement,
          states: button.states,
        ),
        layoutBuilder: (context, field, decrement, increment) => Win95Spin(
          field: field,
          decrement: decrement,
          increment: increment,
          onPressed: enabled ? () => node?.requestFocus() : null,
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
