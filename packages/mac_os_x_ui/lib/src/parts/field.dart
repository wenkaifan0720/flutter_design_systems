import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../theme/theme.dart';
import 'common.dart';

/// A label above or before a control.
///
/// In a dialog the labels stand before the controls, in a column of their own,
/// and end beside them: give each the same [labelWidth].
///
/// ```dart
/// Column(
///   spacing: 10,
///   children: [
///     MacOsXField(
///       labelText: 'Title:',
///       labelWidth: 80,
///       child: MacOsXTextField(controller: title),
///     ),
///     MacOsXField(
///       labelText: 'Copies:',
///       labelWidth: 80,
///       child: MacOsXNumberField(value: copies, onChanged: change),
///     ),
///   ],
/// )
/// ```
///
/// {@category Forms}
class MacOsXField extends StatefulWidget {
  /// [child] with a label.
  const MacOsXField({
    super.key,
    required this.child,
    this.labelText,
    this.labelWidth,
    this.enabled = true,
    this.focusNode,
  });

  /// The control.
  final Widget child;

  /// The label.
  final String? labelText;

  /// The width of the label before the control; null puts it above. It grows with
  /// the text.
  final double? labelWidth;

  /// Whether the label looks enabled. Disable the control itself too.
  final bool enabled;

  /// The focus node of the control, which a press on the label gives the focus;
  /// null finds the first one in [child].
  final FocusNode? focusNode;

  @override
  State<MacOsXField> createState() => _MacOsXFieldState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('labelText', labelText, defaultValue: null))
      ..add(DoubleProperty('labelWidth', labelWidth, defaultValue: null))
      ..add(FlagProperty('enabled', value: enabled, ifFalse: 'disabled'));
  }
}

class _MacOsXFieldState extends State<MacOsXField> {
  final FocusNode _control = FocusNode(
    debugLabel: 'MacOsXField',
    canRequestFocus: false,
    skipTraversal: true,
  );

  @override
  void dispose() {
    _control.dispose();
    super.dispose();
  }

  void _focus() =>
      (widget.focusNode ?? _control.traversalDescendants.firstOrNull)
          ?.requestFocus();

  @override
  Widget build(BuildContext context) {
    final label = widget.labelText;
    if (label == null) return widget.child;
    return RawInputDecorator(
      labelText: label,
      enabled: widget.enabled,
      builder: (context, parts) {
        final theme = MacOsXTheme.of(context);
        final width = widget.labelWidth;
        final style = theme.textTheme.body;
        final words = ExcludeSemantics(
          child: GestureDetector(
            excludeFromSemantics: true,
            onTap: widget.enabled ? _focus : null,
            child: macOsXLabel(
              Text(label),
              style: style,
              color: macOsXInk(theme.colors.text, disabled: !widget.enabled),
              maxLines: null,
              textAlign: width == null ? null : TextAlign.end,
            ),
          ),
        );
        final control = Focus(
          focusNode: _control,
          includeSemantics: false,
          child: parts.control,
        );
        if (width == null) {
          return Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 4,
            children: [words, control],
          );
        }
        // The first line of the label stands on that of the control.
        return Row(
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          spacing: 8,
          children: [
            SizedBox(
              width: width * macOsXLineOf(context, style) / 16,
              child: words,
            ),
            Expanded(child: control),
          ],
        );
      },
      child: widget.child,
    );
  }
}
