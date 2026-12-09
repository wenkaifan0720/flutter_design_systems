/// A field's label over its control and its help or error under it, on
/// ui_core's [RawInputDecorator]: the label, the help and the error are read
/// on the control's own node, and the drawn words are left out of the tree.
library;

import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../text_field.dart';
import '../theme.dart';
import 'slot.dart';

/// [control] under its label, over its help or its error. The field's
/// name for a screen reader is [semanticLabel], else [labelText]; none when
/// [labelSaid], the control saying those words itself.
///
/// [style] reads only `foreground`, `padding` and `textStyle`.
///
/// With [stretch] false the field is as wide as [control] (or its message)
/// rather than as wide as it is given: for a control of its own size.
Widget applianceFieldFrame({
  required Widget control,
  String? labelText,
  Widget? label,
  String? semanticLabel,
  bool labelSaid = false,
  String? helperText,
  Widget? helper,
  String? errorText,
  Widget? error,
  bool required = false,
  bool enabled = true,
  FocusNode? focusNode,
  bool? mergeSemantics,
  ApplianceStyle? style,
  bool stretch = true,
}) => RawInputDecorator(
  labelText: labelSaid
      ? null
      : semanticLabel ?? labelText ?? applianceTextOf(label),
  // A widget's words, else none: the field still shows it, and is in error.
  helperText:
      helperText ?? applianceTextOf(helper) ?? (helper == null ? null : ''),
  errorText: errorText ?? applianceTextOf(error) ?? (error == null ? null : ''),
  required: required,
  enabled: enabled,
  focusNode: focusNode,
  mergeSemantics: mergeSemantics,
  builder: (context, parts) {
    final words = applianceRequired(
      label ?? (labelText == null ? null : Text(labelText)),
      parts.required,
    );
    final column = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (words != null)
          ExcludeSemantics(
            child: ApplianceFieldLabel(
              words,
              enabled: parts.enabled,
              style: style,
            ),
          ),
        parts.control,
        ApplianceFieldMessage(
          parts,
          style: style,
          helper: helper,
          error: error,
        ),
      ],
    );
    // A control of its own size (a stepper, a time picker) keeps it: the
    // field is as wide as the control, or its message.
    return stretch ? column : IntrinsicWidth(child: column);
  },
  child: control,
);

/// [label] marked as required: a [Text]'s words with " *", any other widget
/// with a " *" after it; as it is when not [required].
Widget? applianceRequired(Widget? label, bool required) => switch (label) {
  _ when !required => label,
  null => null,
  Text(:final String data, :final style) => Text('$data *', style: style),
  _ => Row(mainAxisSize: MainAxisSize.min, children: [label, const Text(' *')]),
};
