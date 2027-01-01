import 'content.dart';

import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../text_field.dart';
import '../theme.dart';

/// The label of a field.
TextStyle glossFieldLabelStyle(GlossThemeData theme, {required bool enabled}) =>
    theme.textTheme.label.copyWith(
      fontSize: 14,
      height: 20 / 14,
      color: enabled ? theme.colors.text : theme.colors.textDisabled,
    );

/// The text beside a value: a unit or a prefix.
TextStyle glossAffixStyle(GlossThemeData theme, {required bool enabled}) =>
    theme.textTheme.body.copyWith(
      color: enabled ? theme.colors.textSecondary : theme.colors.textDisabled,
    );

/// A label above [child] and a help or error text below, which a screen reader
/// reads with the control. An error is announced when it appears.
class GlossFieldFrame extends StatelessWidget {
  /// [child] with its text.
  const GlossFieldFrame({
    super.key,
    required this.child,
    this.label,
    this.labelText,
    this.helper,
    this.helperText,
    this.error,
    this.errorText,
    this.enabled = true,
  });

  /// The control.
  final Widget child;

  /// The label above it.
  final String? labelText;

  /// Custom label content.
  final Widget? label;

  /// The help text under it.
  final String? helperText;

  /// Custom helper content.
  final Widget? helper;

  /// The error text under it.
  final String? errorText;

  /// Custom error content.
  final Widget? error;

  /// Whether it can be used.
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final errorWords = glossErrorWords(error, errorText);
    // One tree with words or without: an error that comes or goes keeps the
    // control's element, and the focus in it.
    return RawInputDecorator(
      labelText: label != null ? glossLabelText(label) : labelText,
      helperText: helper != null ? glossLabelText(helper) : helperText,
      errorText: errorWords,
      isError: error != null,
      enabled: enabled,
      builder: (context, parts) {
        final message = GlossFieldMessage(
          helper: helper,
          error: error,
          helperText: helperText,
          errorText: errorText,
        );
        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (label != null || labelText != null)
              ExcludeSemantics(
                child: label == null
                    ? GlossFieldLabel(labelText!, enabled: enabled)
                    : Padding(
                        padding: const EdgeInsets.only(
                          bottom: GlossSpacing.small,
                        ),
                        child: glossContent(
                          label!,
                          style: glossFieldLabelStyle(
                            GlossTheme.of(context),
                            enabled: enabled,
                          ),
                        ),
                      ),
              ),
            parts.control,
            // The field says its words; an error without any is read itself.
            ExcludeSemantics(
              excluding: error == null || errorWords != null,
              child: message,
            ),
          ],
        );
      },
      child: child,
    );
  }
}
