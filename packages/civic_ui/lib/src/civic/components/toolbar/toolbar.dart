import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../../theme.dart';

/// A group of buttons for one thing, such as the text of a document.
///
/// The Tab key reaches the group once, and the arrow keys move inside it. From
/// a search field or a slider in it, Tab goes on to the next control. Buttons
/// that don't fit go to the next line.
///
/// ```dart
/// CivicToolbar(
///   semanticLabel: 'Text formatting',
///   children: [
///     CivicIconButton(icon: const Icon(LucideIcons.bold), semanticLabel: 'Bold', isSelected: bold, onPressed: toggleBold),
///   ],
/// )
/// ```
class CivicToolbar extends StatelessWidget {
  /// A toolbar with [children].
  const CivicToolbar({
    super.key,
    required this.children,
    this.semanticLabel,
    this.direction = Axis.horizontal,
  });

  /// The buttons, in order.
  final List<Widget> children;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// Whether the buttons are in a row or in a column.
  final Axis direction;

  @override
  Widget build(BuildContext context) => RawToolbar(
    orientation: direction,
    semanticLabel: semanticLabel,
    // A row too long for its line wraps, as a public service's button group
    // does; the keys still run in reading order.
    child: direction == Axis.horizontal
        ? Wrap(
            spacing: CivicSpacing.s8,
            runSpacing: CivicSpacing.s8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: children,
          )
        : Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: CivicSpacing.s8,
            children: children,
          ),
  );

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
      );
  }
}
