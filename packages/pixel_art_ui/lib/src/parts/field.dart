import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../theme/theme.dart';
import 'common.dart';
import 'error_line.dart';

/// A label, a help text and an error text for a control that has none, such as
/// a slider or your own.
///
/// Text fields and pickers have their own. With an [errorText], a field, a
/// checkbox or a radio button in it is red too.
///
/// ```dart
/// PixelField(labelText: 'Volume', child: PixelSlider(value: volume, onChanged: setVolume))
/// ```
///
/// {@category Forms}
class PixelField extends StatelessWidget {
  /// [child] with a label, a help text and an error text.
  const PixelField({
    super.key,
    required this.child,
    this.labelText,
    this.helperText,
    this.errorText,
    this.required = false,
    this.enabled = true,
    this.focusNode,
    this.mergeSemantics,
  });

  /// The control.
  final Widget child;

  /// The label.
  final String? labelText;

  /// The help text under it.
  final String? helperText;

  /// The error text under it. An empty one marks the control as wrong without a
  /// text.
  final String? errorText;

  /// Whether it must be filled in. The label then has a mark.
  final bool required;

  /// Whether the label and texts look enabled. Disable the control itself too.
  /// When false, no error shows.
  final bool enabled;

  /// The focus node of the control, so that a press on the label gives it the
  /// focus.
  final FocusNode? focusNode;

  /// Whether a screen reader reads the label and the control as one. Set it to
  /// false for a control with several elements, such as a date field.
  final bool? mergeSemantics;

  @override
  Widget build(BuildContext context) => RawInputDecorator(
    labelText: labelText,
    helperText: helperText,
    errorText: errorText == '' ? null : errorText,
    isError: errorText == '',
    required: required,
    enabled: enabled,
    focusNode: focusNode,
    mergeSemantics: mergeSemantics,
    builder: (context, parts) {
      final theme = PixelTheme.of(context);
      final c = theme.colors;
      final label = parts.label;
      final error = parts.error;
      final helper = parts.helperText;
      return Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (label != null) ...[
            // The decorator's label: a tap on it focuses the control.
            pixelLabel(
              parts.required
                  ? Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Flexible(child: label),
                        const ExcludeSemantics(child: Text(' *')),
                      ],
                    )
                  : label,
              style: theme.textTheme.caption,
              color: parts.enabled ? c.textMuted : c.textFaint,
            ),
            const PixelGapY(2),
          ],
          parts.control,
          if (error != null)
            pixelErrorLine(context, error)
          else if (helper != null && !parts.isError) ...[
            const PixelGapY(2),
            ExcludeSemantics(
              child: pixelLabel(
                Text(helper),
                style: theme.textTheme.caption,
                color: parts.enabled ? c.textMuted : c.textFaint,
                maxLines: null,
              ),
            ),
          ],
        ],
      );
    },
    child: child,
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('labelText', labelText, defaultValue: null))
      ..add(StringProperty('errorText', errorText, defaultValue: null))
      ..add(FlagProperty('required', value: required, ifTrue: 'required'))
      ..add(FlagProperty('enabled', value: enabled, ifFalse: 'disabled'));
  }
}
