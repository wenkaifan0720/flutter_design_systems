import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../text_field.dart';
import 'slot.dart';

/// A field with its label above it and a help or error text below it. A screen
/// reader reads them with the field, and an error when it appears
/// ([RawInputDecorator]).
class BrutalFieldFrame extends StatelessWidget {
  /// [child] with its texts.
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

  /// The field.
  final Widget child;

  /// The label above the field.
  final String? labelText;

  /// The help text below the field.
  final String? helperText;

  /// The error text below the field. An empty one marks the field only.
  final String? errorText;

  /// A label of your own, instead of [labelText].
  final Widget? label;

  /// A help text of your own, instead of [helperText].
  final Widget? helper;

  /// An error of your own, instead of [errorText].
  final Widget? error;

  /// Whether the field is enabled. The label of a disabled one is grey.
  final bool enabled;

  /// Builds something around the error text ([BrutalFieldMessage.failureLine]).
  final Widget Function(Widget line)? failureLine;

  /// How the label, the field and the text below line up.
  final CrossAxisAlignment crossAxisAlignment;

  /// Whether a screen reader reads the texts with the field; false when the
  /// field says them itself.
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
            // The field says its words; an error without any is read itself.
            ExcludeSemantics(
              excluding: error == null || errorWords!.isNotEmpty,
              child: message,
            ),
          ],
        );
      },
      child: child,
    );
  }
}

/// [child] with [errorText] below it, for a component that has no
/// [BrutalFieldFrame]. A screen reader reads it with the component.
///
/// The widgets stay the same with and without an error, so that the focus isn't
/// lost. With [ownSize] the component keeps its own width instead of taking all
/// of it.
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
          ExcludeSemantics(child: message),
        ],
      );
    },
    child: child,
  );
  return ownSize ? IntrinsicWidth(child: field) : field;
}
