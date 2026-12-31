/// Sketch's toolbar.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'theme.dart';

/// A toolbar for controls that belong together, such as those for the format of
/// a text. Put [SketchIconButton]s, [SketchButton]s and a
/// [SketchSegmentedButton] in it.
///
/// Tab goes to the control used last, and the next Tab leaves the toolbar. The
/// arrow keys move between the controls. From a search field or a slider in it,
/// Tab goes on to the next control.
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

  /// The name for a screen reader, such as "Text formatting".
  final String? semanticLabel;

  /// Whether the controls are side by side or one above the other.
  final Axis direction;

  /// Builds a control for those that don't fit, such as a [SketchMenu], from
  /// the indexes of the hidden [children]. Null lets the toolbar scroll.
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
