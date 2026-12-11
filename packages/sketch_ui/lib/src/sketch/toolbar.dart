/// A toolbar in Sketch's hand.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'theme.dart';

/// The controls that act on one thing (a note's formatting, a page's
/// view) on one line, straight on the paper: [SketchIconButton]s (in the
/// accent while `selected`), [SketchButton]s and a [SketchSegmentedButton],
/// a small space between them.
///
/// The line is one tab stop: Tab lands on the control used last (the first
/// at first), the next Tab leaves. Left and Right ([direction]'s arrows,
/// mirrored right to left) move between the controls and wrap, Home and End
/// go to the ends, turned-off controls are passed over and a text field
/// keeps its own arrows; each control draws its own focus, twice-drawn
/// lines after a key. A screen reader hears a group named [semanticLabel] round the
/// controls' own nodes. Built on ui_core's RawToolbar.
///
/// ```dart
/// SketchToolbar(semanticLabel: 'Formatting', children: [SketchIconButton(icon: const Text('B'), semanticLabel: 'Bold', selected: bold, onPressed: toggleBold)])
/// ```
///
/// {@category Forms}
class SketchToolbar extends StatelessWidget {
  /// A toolbar of [children].
  const SketchToolbar({
    super.key,
    required this.children,
    this.semanticLabel,
    this.direction = Axis.horizontal,
    this.overflowBuilder,
  });

  /// The controls, in order.
  final List<Widget> children;

  /// What a screen reader calls the toolbar ("Formatting").
  final String? semanticLabel;

  /// Along the line (the default) or down.
  final Axis direction;

  /// Builds a "More" control for the controls that do not fit (a
  /// [SketchMenu] of them, say), given the indexes of the hidden
  /// [children]; null: the line scrolls along instead.
  final RawToolbarOverflowBuilder? overflowBuilder;

  @override
  Widget build(BuildContext context) {
    final overflow = overflowBuilder;
    return RawToolbar(
      orientation: direction,
      semanticLabel: semanticLabel,
      child: overflow == null
          ? SingleChildScrollView(
              scrollDirection: direction,
              child: Flex(
                direction: direction,
                mainAxisSize: MainAxisSize.min,
                spacing: SketchSpacing.small,
                children: children,
              ),
            )
          : RawToolbarOverflow(
              direction: direction,
              spacing: SketchSpacing.small,
              overflowBuilder: overflow,
              children: children,
            ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(
        EnumProperty<Axis>(
          'direction',
          direction,
          defaultValue: Axis.horizontal,
        ),
      )
      ..add(
        ObjectFlagProperty<RawToolbarOverflowBuilder>.has(
          'overflowBuilder',
          overflowBuilder,
        ),
      );
  }
}
