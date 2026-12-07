/// A multi-line text field: notes, a description, a message.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../component_themes.dart';
import 'input.dart';

/// A field for more than a line — a note, a description, a message: the
/// [MinimalTextField] box, label, helper and error, resting at [minLines]
/// and growing with what is typed up to [maxLines], then scrolling. Enter
/// starts a new line rather than submitting.
///
/// It reads `components.textField` and its [style] exactly as the one-
/// line field does, so a form's boxes match: fill, edge or side, shape
/// (else `shapes.small`) and padding, focused and in error.
///
/// ```dart
/// MinimalTextArea(labelText: 'Notes', hintText: 'Anything the team should know', controller: notes)
/// ```
class MinimalTextArea extends StatelessWidget {
  /// A text field of several lines.
  const MinimalTextArea({
    super.key,
    this.labelText,
    this.label,
    this.hintText,
    this.hint,
    this.helperText,
    this.helper,
    this.errorText,
    this.error,
    this.controller,
    this.onChanged,
    this.minLines = 3,
    this.maxLines = 8,
    this.enabled = true,
    this.readOnly = false,
    this.focusNode,
    this.style,
    this.autofocus = false,
  }) : assert(minLines > 0 && maxLines >= minLines);

  /// What it holds, over the box.
  final String? labelText;

  /// The label as a widget, in [labelText]'s place (as
  /// [MinimalTextField.label]).
  final Widget? label;

  /// What an empty field says.
  final String? hintText;

  /// The hint as a widget, in [hintText]'s place (as
  /// [MinimalTextField.hint]).
  final Widget? hint;

  /// A quiet line under the box, when there is no [errorText].
  final String? helperText;

  /// The help as a widget, in [helperText]'s place (as
  /// [MinimalTextField.helper]).
  final Widget? helper;

  /// The message under the box; also turns its rule to the destructive colour.
  final String? errorText;

  /// The error as a widget, in [errorText]'s place (as
  /// [MinimalTextField.error]).
  final Widget? error;

  /// The text; null keeps its own.
  final TextEditingController? controller;

  /// Reports each edit.
  final ValueChanged<String>? onChanged;

  /// The lines the box stands at when empty.
  final int minLines;

  /// The lines it grows to before it scrolls.
  final int maxLines;

  /// Whether it takes input.
  final bool enabled;

  /// {@macro minimal.readOnly}
  final bool readOnly;

  /// Its focus; null keeps its own.
  final FocusNode? focusNode;

  /// This box's style, over `components.textField`.
  /// It reads `fill`, `edge`, `side`, `shape`, `borderRadius`, `corners`,
  /// `padding`, `minimumSize`, `maximumSize`, `fixedSize`, `textStyle`,
  /// `iconSize`, `depth` and `shadows`.
  final MinimalStyle? style;

  /// {@macro minimal.autofocus}
  final bool autofocus;

  @override
  Widget build(BuildContext context) => MinimalTextField(
    labelText: labelText,
    label: label,
    hintText: hintText,
    hint: hint,
    helperText: helperText,
    helper: helper,
    errorText: errorText,
    error: error,
    controller: controller,
    onChanged: onChanged,
    minLines: minLines,
    maxLines: maxLines,
    enabled: enabled,
    readOnly: readOnly,
    focusNode: focusNode,
    autofocus: autofocus,
    keyboardType: TextInputType.multiline,
    textInputAction: TextInputAction.newline,
    textCapitalization: TextCapitalization.sentences,
    style: style,
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('labelText', labelText, defaultValue: null))
      ..add(DiagnosticsProperty<Widget>('label', label, defaultValue: null))
      ..add(StringProperty('hintText', hintText, defaultValue: null))
      ..add(DiagnosticsProperty<Widget>('hint', hint, defaultValue: null))
      ..add(StringProperty('helperText', helperText, defaultValue: null))
      ..add(DiagnosticsProperty<Widget>('helper', helper, defaultValue: null))
      ..add(StringProperty('errorText', errorText, defaultValue: null))
      ..add(DiagnosticsProperty<Widget>('error', error, defaultValue: null))
      ..add(
        DiagnosticsProperty<TextEditingController>(
          'controller',
          controller,
          defaultValue: null,
        ),
      )
      ..add(
        ObjectFlagProperty<ValueChanged<String>>.has('onChanged', onChanged),
      )
      ..add(IntProperty('minLines', minLines, defaultValue: 3))
      ..add(IntProperty('maxLines', maxLines, defaultValue: 8))
      ..add(FlagProperty('enabled', value: enabled, ifFalse: 'enabled: false'))
      ..add(FlagProperty('readOnly', value: readOnly, ifTrue: 'readOnly'))
      ..add(
        DiagnosticsProperty<FocusNode>(
          'focusNode',
          focusNode,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<MinimalStyle>('style', style, defaultValue: null),
      )
      ..add(FlagProperty('autofocus', value: autofocus, ifTrue: 'autofocus'));
  }
}
