import 'content.dart';

import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../text_field.dart';
import '../theme.dart';

/// A field's label: 14 on 20 in the text colour, grey when off; a text field's and a
/// control's alike.
TextStyle glossFieldLabelStyle(GlossThemeData theme, {required bool enabled}) =>
    theme.textTheme.label.copyWith(
      fontSize: 14,
      height: 20 / 14,
      color: enabled ? theme.colors.text : theme.colors.textDisabled,
    );

/// The text beside a value (a unit, an add-on): the value's size in
/// secondary text colour, as Material's suffix text takes the input's style.
TextStyle glossAffixStyle(GlossThemeData theme, {required bool enabled}) =>
    theme.textTheme.body.copyWith(
      color: enabled ? theme.colors.textSecondary : theme.colors.textDisabled,
    );

/// A label over [child] and its help or error under it, as Gloss's fields
/// stand, through ui_core's [RawInputDecorator]: the label, the help and the
/// error are read with the control, so the drawn words stay out of the
/// semantics tree. An error is announced as it appears; where the platform
/// takes no announcements its line is a live region.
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

  /// The label over it.
  final String? labelText;

  /// Custom label content.
  final Widget? label;

  /// Help under it.
  final String? helperText;

  /// Custom helper content.
  final Widget? helper;

  /// What is wrong, under it.
  final String? errorText;

  /// Custom error content.
  final Widget? error;

  /// Whether the control is on; off, the label is clouded.
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    if (label == null &&
        helper == null &&
        error == null &&
        labelText == null &&
        helperText == null &&
        errorText == null) {
      // Laid out as a framed one is: as tall as the control.
      return Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [child],
      );
    }
    return RawInputDecorator(
      labelText: label != null ? glossLabelText(label) : labelText,
      helperText: helper != null ? glossLabelText(helper) : helperText,
      errorText: error != null ? glossLabelText(error) : errorText,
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
