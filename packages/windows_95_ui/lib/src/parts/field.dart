import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../grid/grid.dart';
import '../theme/theme.dart';
import 'access_text.dart';
import 'common.dart';
import 'defaults.dart';

/// A label above or before a control.
///
/// Text fields and lists have a label of their own, above them. In a dialog the
/// labels usually stand before the controls, in a column: give each the same
/// [labelWidth].
///
/// ```dart
/// Column(
///   children: [
///     Win95Field(
///       labelText: '&Title:',
///       labelWidth: 70,
///       child: Win95TextField(controller: title),
///     ),
///     Win95Field(
///       labelText: '&Stage:',
///       labelWidth: 70,
///       child: Win95Select(items: stages, value: stage, onChanged: move),
///     ),
///   ],
/// )
/// ```
///
/// {@category Forms}
class Win95Field extends StatefulWidget {
  /// [child] with a label.
  const Win95Field({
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

  /// The label. The letter after an `&` is its access key, as in a
  /// [Win95AccessText].
  final String? labelText;

  /// The width of the label before the control, in pixels as large as those of
  /// the letters (see [Win95Grid]); null puts it above. It grows with the user's
  /// text size.
  final double? labelWidth;

  /// What helps to fill in the control, below it.
  final String? helperText;

  /// What is wrong with the value, in red below the control instead of
  /// [helperText]. A screen reader says it when it appears.
  final String? errorText;

  /// Whether the label looks enabled. Disable the control itself too.
  final bool enabled;

  /// The focus node of the control, which a press on the label gives the focus;
  /// null finds the first one in [child].
  final FocusNode? focusNode;

  @override
  State<Win95Field> createState() => _Win95FieldState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('labelText', labelText, defaultValue: null))
      ..add(DoubleProperty('labelWidth', labelWidth, defaultValue: null))
      ..add(StringProperty('helperText', helperText, defaultValue: null))
      ..add(StringProperty('errorText', errorText, defaultValue: null))
      ..add(FlagProperty('enabled', value: enabled, ifFalse: 'disabled'));
  }
}

class _Win95FieldState extends State<Win95Field> {
  final FocusNode _control = FocusNode(
    debugLabel: 'Win95Field',
    canRequestFocus: false,
    skipTraversal: true,
  );

  // The control keeps its state when an error or a label appears.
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
    final Win95Field(labelText: label, helperText: help, errorText: error) =
        widget;
    final child = KeyedSubtree(key: _child, child: widget.child);
    return RawInputDecorator(
      labelText: Win95AccessWords.plain(label),
      helperText: help,
      errorText: error,
      enabled: widget.enabled,
      builder: (context, parts) {
        final theme = Win95Theme.of(context);
        final c = theme.colors;
        final grid = Win95Grid.of(context);
        final width = widget.labelWidth;
        final style = width == null
            ? theme.textTheme.caption
            : theme.textTheme.body;
        final words = label == null
            ? null
            : Win95AccessTarget(
                node: _control,
                child: ExcludeSemantics(
                  child: GestureDetector(
                    excludeFromSemantics: true,
                    onTap: widget.enabled ? _focus : null,
                    child: win95Label(
                      context,
                      Win95AccessText(label),
                      style: style,
                      color: widget.enabled ? c.text : c.disabledText,
                      maxLines: null,
                    ),
                  ),
                ),
              );
        final note = parts.error ?? parts.helper;
        // As wide as it likes, in a row too.
        if (words == null && note == null && width == null) {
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
              win95Padding(
                context,
                win95Label(
                  context,
                  note,
                  style: theme.textTheme.caption,
                  color: error != null
                      ? c.error
                      : widget.enabled
                      ? c.secondaryText
                      : c.disabledText,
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
              if (words != null) win95Padding(context, words, bottom: 3),
              control,
            ],
          );
        }
        // The first line of the label beside the first one of the control.
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: grid.ceilExtent(
                width *
                    style.fontSize! /
                    (Win95Theme.isTouched(context) ? 15 : 11),
              ),
              child: words == null
                  ? null
                  : win95Padding(
                      context,
                      words,
                      top: win95RoomAbout(
                        context,
                        win95LineOf(context, style),
                        4,
                        4,
                      ).$1,
                      end: 4,
                    ),
            ),
            Expanded(child: control),
          ],
        );
      },
      child: child,
    );
  }
}
