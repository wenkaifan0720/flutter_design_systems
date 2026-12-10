import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../text_field.dart';
import 'slot.dart';

/// A label over [child] and its help or error under it, as Brutal's fields
/// stand, through ui_core's [RawInputDecorator]: the label, the help and the
/// error are read with the control, so the drawn words stay out of the
/// semantics tree. An error is announced as it appears; where the platform
/// takes no announcements its line is a live region.
class BrutalFieldFrame extends StatelessWidget {
  /// [child] with its text.
  const BrutalFieldFrame({
    super.key,
    required this.child,
    this.labelText,
    this.helperText,
    this.errorText,
    this.label,
    this.helper,
    this.error,
    this.enabled = true,
    this.failureLine,
    this.crossAxisAlignment = CrossAxisAlignment.stretch,
    this.semantics = true,
  });

  /// The control.
  final Widget child;

  /// The label over it.
  final String? labelText;

  /// Help under it.
  final String? helperText;

  /// What is wrong, under it; empty, the box alone is marked (its text
  /// stand elsewhere).
  final String? errorText;

  /// The label as a widget, over [labelText]; a [Text] reads as its text.
  final Widget? label;

  /// The help as a widget, over [helperText].
  final Widget? helper;

  /// The error as a widget, over [errorText]; it marks the box as an error
  /// does.
  final Widget? error;

  /// Whether the control is on; off, the label is grey.
  final bool enabled;

  /// Wraps the error line ([BrutalFieldMessage.failureLine]).
  final Widget Function(Widget line)? failureLine;

  /// How the label, the control and the message line up across.
  final CrossAxisAlignment crossAxisAlignment;

  /// Whether the text is read with the control, through ui_core's
  /// [RawInputDecorator]; false where the caller names the control itself
  /// (a field's `decorate`), the text only drawn.
  final bool semantics;

  @override
  Widget build(BuildContext context) {
    final labelWords = labelText ?? brutalTextOf(label);
    final helperWords = helperText ?? brutalTextOf(helper);
    final hasLabel = labelText != null || label != null;
    final errorWords =
        errorText ?? (error == null ? null : brutalTextOf(error) ?? '');
    if (!hasLabel &&
        helperText == null &&
        helper == null &&
        errorWords == null) {
      // Laid out as a framed one is: as tall as the control.
      return Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: crossAxisAlignment,
        children: [child],
      );
    }
    final labelLine = hasLabel
        ? BrutalFieldLabel(label ?? Text(labelText!), enabled: enabled)
        : null;
    if (!semantics) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: crossAxisAlignment,
        children: [
          if (labelLine != null) ExcludeSemantics(child: labelLine),
          child,
          BrutalFieldMessage(
            helperText: helperText,
            errorText: errorText,
            helper: helper,
            error: error,
            failureLine: failureLine,
          ),
        ],
      );
    }
    return RawInputDecorator(
      labelText: labelWords,
      helperText: helperWords,
      errorText: errorWords == null || errorWords.isEmpty ? null : errorWords,
      isError: errorWords != null,
      enabled: enabled,
      builder: (context, parts) {
        final message = BrutalFieldMessage(
          helperText: helperText,
          errorText: errorText,
          helper: helper,
          error: error,
          failureLine: failureLine,
        );
        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: crossAxisAlignment,
          children: [
            if (labelLine != null) ExcludeSemantics(child: labelLine),
            parts.control,
            if (parts.errorText != null &&
                !MediaQuery.supportsAnnounceOf(context))
              message
            else
              ExcludeSemantics(child: message),
          ],
        );
      },
      child: child,
    );
  }
}

/// [child] with [errorText] under it as a text field has it, through
/// ui_core's [RawInputDecorator] (so the control says it is invalid and the
/// error is announced): for a part that shows its own error without a label
/// of the frame's. The same widgets stand with an error and without, so a
/// control keeps its focus as its error comes and goes.
///
/// [ownSize]: a control of its own size (a stepper, a time picker), the
/// field as wide as it or its message, so it stands in a row too; else the
/// control takes the field's width.
Widget brutalErrorField({
  required Widget child,
  required String? errorText,
  bool enabled = true,
  bool ownSize = false,
}) {
  final field = RawInputDecorator(
    errorText: errorText == null || errorText.isEmpty ? null : errorText,
    isError: errorText != null,
    enabled: enabled,
    builder: (context, parts) {
      final message = BrutalFieldMessage(errorText: errorText);
      return Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: ownSize
            ? CrossAxisAlignment.start
            : CrossAxisAlignment.stretch,
        children: [
          parts.control,
          if (parts.errorText != null &&
              !MediaQuery.supportsAnnounceOf(context))
            message
          else
            ExcludeSemantics(child: message),
        ],
      );
    },
    child: child,
  );
  return ownSize ? IntrinsicWidth(child: field) : field;
}
