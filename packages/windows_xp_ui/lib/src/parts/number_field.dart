import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../theme/style.dart';
import '../theme/theme.dart';
import 'access_text.dart';
import 'common.dart';
import 'field.dart';
import 'spin.dart';
import 'text_field.dart';

/// A text field for a number, with two small buttons to change it. Holding one
/// keeps changing it.
///
/// The up and down arrow keys change it by [step], Page Up and Page Down by
/// [pageStep].
///
/// ```dart
/// WinXpNumberField(
///   labelText: 'Copies:',
///   value: copies,
///   min: 1,
///   onChanged: (value) => setState(() => copies = value),
/// )
/// ```
///
/// {@category Forms}
class WinXpNumberField extends StatelessWidget {
  /// A number field with [value].
  const WinXpNumberField({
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
  /// [WinXpAccessText].
  final String? labelText;

  /// The name for a screen reader, when there is no [labelText].
  final String? semanticLabel;

  /// Writes the number for a screen reader, such as "3 copies"; null reads only
  /// the number.
  final String Function(double value)? semanticFormatterCallback;

  /// The style of its two buttons, over [WinXpThemeData.numberFieldStyle]. The
  /// field itself has [WinXpThemeData.textFieldStyle].
  ///
  /// Uses only `mouseCursor`.
  final WinXpStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = WinXpTheme.of(context);
    final enabled = onChanged != null;
    FocusNode? node;
    return WinXpField(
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
        semanticLabel: semanticLabel ?? WinXpAccessWords.plain(labelText),
        semanticFormatterCallback: semanticFormatterCallback,
        mouseCursor: winXpCursor([style, theme.numberFieldStyle]),
        // The second step comes after 550 milliseconds.
        repeatDelay: const Duration(milliseconds: 440),
        repeatInterval: const Duration(milliseconds: 110),
        repeatSteps: (held) => held < const Duration(seconds: 2) ? 1 : 5,
        fieldBuilder: (context, field) => WinXpTextField(
          controller: field.controller,
          focusNode: node = field.focusNode,
          keyboardType: field.keyboardType,
          inputFormatters: field.inputFormatters,
          onEditingComplete: field.onEditingComplete,
          enabled: enabled,
          trailing: SizedBox(width: WinXpSpin.widthOf(context)),
        ),
        buttonBuilder: (context, button) => WinXpSpinFace(
          isIncrement: button.isIncrement,
          states: button.states,
        ),
        layoutBuilder: (context, field, decrement, increment) => WinXpSpin(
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
