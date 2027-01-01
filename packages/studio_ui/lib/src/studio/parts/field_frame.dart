import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../lettering.dart';
import '../text_field.dart';

/// The label, the help text and the error text round a field, which a screen
/// reader reads with the control.
class StudioFieldFrame extends StatelessWidget {
  /// [child] with a label and a text below it.
  const StudioFieldFrame({
    super.key,
    required this.child,
    this.labelText,
    this.helperText,
    this.errorText,
    this.label,
    this.helper,
    this.error,
    this.enabled = true,
    this.focusNode,
    this.crossAxisAlignment = CrossAxisAlignment.stretch,
  });

  /// The control.
  final Widget child;

  /// The label above it.
  final String? labelText;

  /// The help text under it.
  final String? helperText;

  /// The error text under it. An empty one shows the error without a text.
  final String? errorText;

  /// A widget in place of [labelText].
  final Widget? label;

  /// A widget in place of [helperText].
  final Widget? helper;

  /// A widget in place of [errorText].
  final Widget? error;

  /// Whether it can be used.
  final bool enabled;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// How the label, the control and the text line up.
  final CrossAxisAlignment crossAxisAlignment;

  @override
  Widget build(BuildContext context) {
    final wrong = errorText;
    final said = wrong == null || wrong.isEmpty
        ? studioPlainText(error)
        : wrong;
    final shownLabel = studioTextOr(label, labelText);
    final shownError = studioTextOr(error, wrong);
    return RawInputDecorator(
      labelText: labelText ?? studioPlainText(label),
      helperText: helperText ?? studioPlainText(helper),
      errorText: said == null || said.isEmpty ? null : said,
      isError: wrong != null || error != null,
      enabled: enabled,
      focusNode: focusNode,
      builder: (context, parts) => Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: crossAxisAlignment,
        children: [
          if (shownLabel != null)
            ExcludeSemantics(
              child: StudioFieldLabel(shownLabel, enabled: enabled),
            ),
          parts.control,
          // The words are the control's hint.
          ExcludeSemantics(
            child: StudioFieldMessage(
              helper: studioTextOr(helper, helperText),
              error: shownError,
            ),
          ),
        ],
      ),
      child: child,
    );
  }
}
