import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../icons/icon_data.dart';
import '../icons/icons.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart' show WePart;
import 'field.dart';
import 'well.dart';

/// A text field for a number, with buttons for less and more.
///
/// The up and down arrow keys change it by [step], Page Up and Page Down by
/// [pageStep].
///
/// ```dart
/// WeNumberField(
///   labelText: 'Copies',
///   value: copies,
///   min: 1,
///   max: 99,
///   onChanged: (next) => setState(() => copies = next),
/// )
/// ```
///
/// {@category Inputs}
class WeNumberField extends StatelessWidget {
  /// A field with [value].
  const WeNumberField({
    super.key,
    required this.value,
    required this.onChanged,
    this.min,
    this.max,
    this.step = 1,
    this.pageStep,
    this.fractionDigits,
    this.suffixText,
    this.controller,
    this.focusNode,
    this.autofocus = false,
    this.labelText,
    this.hintText,
    this.helperText,
    this.errorText,
    this.required = false,
    this.semanticLabel,
    this.semanticFormatterCallback,
    this.style,
  });

  /// The number; null when the field is empty.
  final double? value;

  /// Called with the new number; null disables it.
  final ValueChanged<double?>? onChanged;

  /// The lowest value.
  final double? min;

  /// The highest value.
  final double? max;

  /// How much a button and an arrow key change it.
  final double step;

  /// How much Page Up and Page Down change it; ten times [step] when null.
  final double? pageStep;

  /// The number of digits after the decimal point; those of [step] when null.
  final int? fractionDigits;

  /// The unit after the number, such as "km".
  final String? suffixText;

  /// The controller of the text; null creates one.
  final TextEditingController? controller;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// The label.
  final String? labelText;

  /// Shown while it is empty.
  final String? hintText;

  /// The help text under it.
  final String? helperText;

  /// The error text, shown instead of [helperText]; null when there is no
  /// error.
  final String? errorText;

  /// Whether it must be filled in. The label then has a mark.
  final bool required;

  /// The name for a screen reader; [labelText] when null.
  final String? semanticLabel;

  /// What a screen reader says for a number, such as "3 copies".
  final String Function(double value)? semanticFormatterCallback;

  /// Its style, over [WeThemeData.textFieldStyle].
  final WeStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = WeTheme.of(context);
    final layers = [style, theme.textFieldStyle];
    final enabled = onChanged != null;
    final line = theme.textTheme.body;
    final room = WePart(context, layers, const {}).fieldRoom;
    return weField(
      labelText: labelText,
      helperText: helperText,
      errorText: errorText,
      required: required,
      enabled: enabled,
      focusNode: focusNode,
      inside: true,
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
        semanticLabel: semanticLabel,
        semanticFormatterCallback: semanticFormatterCallback,
        fieldBuilder: (context, field) => WeEntry(
          controller: field.controller,
          focusNode: field.focusNode,
          keyboardType: field.keyboardType,
          inputFormatters: field.inputFormatters,
          onEditingComplete: field.onEditingComplete,
          hintText: hintText,
          enabled: enabled,
          layers: layers,
          named: true,
          // As high as the row, so that a press anywhere in it writes.
          padding: EdgeInsetsDirectional.fromSTEB(
            0,
            weNameIsOver(context) ? 4 : room,
            8,
            room,
          ),
          suffix: suffixText == null
              ? null
              : Text(
                  suffixText!,
                  style: line.copyWith(
                    color: enabled
                        ? theme.colors.inkMuted
                        : theme.colors.inkOff,
                  ),
                ),
        ),
        buttonBuilder: (context, button) => weFieldKey(
          context,
          WeIcon(button.isIncrement ? WeIcons.add : WeIcons.remove),
          button.states,
        ),
        layoutBuilder: (context, field, less, more) => WeWell(
          layers: layers,
          enabled: enabled,
          isError: errorText != null,
          named: false,
          padding: const EdgeInsetsDirectional.only(end: 6),
          child: Row(
            children: [
              Expanded(child: field),
              less,
              more,
            ],
          ),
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
      ..add(DoubleProperty('max', max, defaultValue: null))
      ..add(StringProperty('labelText', labelText, defaultValue: null))
      ..add(DiagnosticsProperty<WeStyle>('style', style, defaultValue: null));
  }
}
