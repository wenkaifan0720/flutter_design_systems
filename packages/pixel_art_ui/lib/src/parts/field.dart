import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../icons/icons.dart';
import '../theme/theme.dart';
import 'common.dart';

/// A control's frame: its [labelText] over it in the caption type, and a
/// [helperText] or an [errorText] under it, the error behind the error
/// glyph in the danger colour. The label names the control to a screen
/// reader, the help or error is read as its hint, and a tap on the label
/// focuses it. [required] adds a star.
///
/// Pixel's fields draw their own frame; this is for a control of an app's
/// own, or one with no label of its own (a slider, a checkbox group).
///
/// ```dart
/// PixelField(labelText: 'Volume', child: PixelSlider(value: volume, onChanged: setVolume))
/// ```
///
/// {@category Forms}
class PixelField extends StatelessWidget {
  /// [child] with its label, help and error.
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

  /// What the control is: over it, and its name to a screen reader.
  final String? labelText;

  /// Help under it.
  final String? helperText;

  /// What is wrong, under it; an empty string marks it wrong without words.
  final String? errorText;

  /// Whether an answer is required: marked with a star and said.
  final bool required;

  /// Whether the control takes input: its label fades when not.
  final bool enabled;

  /// The control's focus node, so a tap on the label focuses it.
  final FocusNode? focusNode;

  /// Whether the control is one node that takes the label as its name.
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
      final error = parts.errorText;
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
          if (error != null) ...[
            const PixelGapY(2),
            ExcludeSemantics(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  pixelFirstLine(
                    context,
                    theme.textTheme.caption,
                    PixelIcon(PixelIcons.error, color: c.danger.face),
                  ),
                  const PixelGapX(2),
                  Expanded(
                    child: pixelLabel(
                      Text(error),
                      style: theme.textTheme.caption,
                      color: c.dangerText,
                      maxLines: null,
                    ),
                  ),
                ],
              ),
            ),
          ] else if (helper != null && !parts.isError) ...[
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
