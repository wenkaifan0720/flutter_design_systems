import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../grid/grid.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'window_scope.dart';

/// A label above or before a control.
///
/// In a dialog the labels stand before the controls, in a column of their own,
/// and end beside them: give each the same [labelWidth].
///
/// ```dart
/// Column(
///   children: [
///     MacOs9Field(
///       labelText: 'Title:',
///       labelWidth: 70,
///       child: MacOs9TextField(controller: title),
///     ),
///     MacOs9Field(
///       labelText: 'Copies:',
///       labelWidth: 70,
///       child: MacOs9NumberField(value: copies, onChanged: change),
///     ),
///   ],
/// )
/// ```
///
/// {@category Forms}
class MacOs9Field extends StatefulWidget {
  /// [child] with a label.
  const MacOs9Field({
    super.key,
    required this.child,
    this.labelText,
    this.labelWidth,
    this.helperText,
    this.errorText,
    this.enabled = true,
    this.focusNode,
  });

  /// The control.
  final Widget child;

  /// The label.
  final String? labelText;

  /// The width of the label before the control, in pixels as large as those of the
  /// letters (see [MacOs9Grid]); null puts it above. It grows with the user's text
  /// size.
  final int? labelWidth;

  /// What helps to fill in the control, in small letters under it.
  final String? helperText;

  /// What is wrong with the value, in red under the control instead of
  /// [helperText]. Screen readers say it when it appears.
  final String? errorText;

  /// Whether the label looks enabled. Disable the control itself too.
  final bool enabled;

  /// The focus node of the control, which a press on the label gives the focus;
  /// null finds the first one in [child].
  final FocusNode? focusNode;

  @override
  State<MacOs9Field> createState() => _MacOs9FieldState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('labelText', labelText, defaultValue: null))
      ..add(IntProperty('labelWidth', labelWidth, defaultValue: null))
      ..add(StringProperty('helperText', helperText, defaultValue: null))
      ..add(StringProperty('errorText', errorText, defaultValue: null))
      ..add(FlagProperty('enabled', value: enabled, ifFalse: 'disabled'));
  }
}

class _MacOs9FieldState extends State<MacOs9Field> {
  final FocusNode _control = FocusNode(
    debugLabel: 'MacOs9Field',
    canRequestFocus: false,
    skipTraversal: true,
  );

  // The control keeps its state when a label or an error appears.
  final GlobalKey _child = GlobalKey();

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
    final MacOs9Field(labelText: label, helperText: help, errorText: error) =
        widget;
    final child = KeyedSubtree(key: _child, child: widget.child);
    return RawInputDecorator(
      labelText: label,
      helperText: help,
      errorText: error,
      // One in another that is in error, such as the text of a number field.
      isError: RawInputDecorator.isErrorOf(context),
      enabled: widget.enabled,
      builder: (context, parts) {
        final theme = MacOs9Theme.of(context);
        final c = theme.colors;
        final grid = MacOs9Grid.of(context);
        final width = widget.labelWidth;
        final touched = MacOs9Theme.isTouched(context);
        // Above a control on a phone it is small.
        final style = touched && width == null
            ? theme.textTheme.caption
            : theme.textTheme.body;
        final ink = widget.enabled && MacOs9WindowScope.isActiveOf(context)
            ? c.text
            : c.disabledText;
        final words = label == null
            ? null
            : ExcludeSemantics(
                child: GestureDetector(
                  excludeFromSemantics: true,
                  onTap: widget.enabled ? _focus : null,
                  child: macOs9Label(
                    Text(label),
                    style: style,
                    color: ink,
                    maxLines: null,
                    textAlign: width == null || touched ? null : TextAlign.end,
                    alignment: width == null || touched
                        ? AlignmentDirectional.topStart
                        : AlignmentDirectional.topEnd,
                  ),
                ),
              );
        final note = parts.error ?? parts.helper;
        if (label == null && note == null && width == null) {
          return parts.control;
        }
        final Widget control = Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Focus(
              focusNode: _control,
              includeSemantics: false,
              child: parts.control,
            ),
            if (note != null)
              macOs9Padding(
                context,
                macOs9Label(
                  note,
                  style: theme.textTheme.caption,
                  color: error != null
                      ? c.error
                      : widget.enabled
                      ? c.secondaryText
                      : ink,
                  maxLines: null,
                ),
                top: 3,
              ),
          ],
        );
        if (width == null) {
          return Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (words != null) macOs9Padding(context, words, bottom: 2),
              control,
            ],
          );
        }
        // The first line of the label stands on that of the control.
        final times = macOs9TimesOf(context, style);
        return Row(
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          children: [
            SizedBox(
              width: grid.size(width * times),
              child: words == null
                  ? null
                  : macOs9Padding(context, words, end: 5),
            ),
            Expanded(child: control),
          ],
        );
      },
      child: child,
    );
  }
}

/// Gives [field] the [name] for a screen reader, when it has no label that is
/// seen.
///
/// The field's own node has the name and the text, and stays as a button comes
/// beside the text.
Widget macOs9Named(String? name, Widget field) => name == null
    ? field
    : RawInputDecorator(
        labelText: name,
        builder: (context, parts) => parts.control,
        child: field,
      );
