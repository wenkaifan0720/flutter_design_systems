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
///     WinXpField(
///       labelText: '&Title:',
///       labelWidth: 70,
///       child: WinXpTextField(controller: title),
///     ),
///     WinXpField(
///       labelText: '&Stage:',
///       labelWidth: 70,
///       child: WinXpSelect(items: stages, value: stage, onChanged: move),
///     ),
///   ],
/// )
/// ```
///
/// {@category Forms}
class WinXpField extends StatefulWidget {
  /// [child] with a label.
  const WinXpField({
    super.key,
    required this.child,
    this.labelText,
    this.labelWidth,
    this.enabled = true,
    this.focusNode,
  });

  /// The control.
  final Widget child;

  /// The label. The letter after an `&` is its access key, as in a
  /// [WinXpAccessText].
  final String? labelText;

  /// The width of the label before the control, in pixels as large as those of
  /// the letters (see [WinXpGrid]); null puts it above. It grows with the user's
  /// text size.
  final double? labelWidth;

  /// Whether the label looks enabled. Disable the control itself too.
  final bool enabled;

  /// The focus node of the control, which a press on the label gives the focus;
  /// null finds the first one in [child].
  final FocusNode? focusNode;

  @override
  State<WinXpField> createState() => _WinXpFieldState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('labelText', labelText, defaultValue: null))
      ..add(DoubleProperty('labelWidth', labelWidth, defaultValue: null))
      ..add(FlagProperty('enabled', value: enabled, ifFalse: 'disabled'));
  }
}

class _WinXpFieldState extends State<WinXpField> {
  final FocusNode _control = FocusNode(
    debugLabel: 'WinXpField',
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
      labelText: WinXpAccessWords.plain(label),
      enabled: widget.enabled,
      builder: (context, parts) {
        final theme = WinXpTheme.of(context);
        final c = theme.colors;
        final grid = WinXpGrid.of(context);
        final width = widget.labelWidth;
        final style = width == null
            ? theme.textTheme.caption
            : theme.textTheme.body;
        final words = WinXpAccessTarget(
          node: _control,
          child: ExcludeSemantics(
            child: GestureDetector(
              excludeFromSemantics: true,
              onTap: widget.enabled ? _focus : null,
              child: winXpLabel(
                context,
                WinXpAccessText(label),
                style: style,
                color: widget.enabled ? c.text : c.disabledText,
                maxLines: null,
              ),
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
            children: [winXpPadding(context, words, bottom: 3), control],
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
                    (WinXpTheme.isTouched(context) ? 15 : 11),
              ),
              child: winXpPadding(
                context,
                words,
                top: winXpRoomAbout(
                  context,
                  winXpLineOf(context, style),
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
      child: widget.child,
    );
  }
}
