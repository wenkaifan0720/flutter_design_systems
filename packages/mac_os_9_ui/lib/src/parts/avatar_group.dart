import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../grid/grid.dart';
import '../grid/row.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'avatar.dart';

/// The people of a task or a page, side by side.
///
/// ```dart
/// MacOs9AvatarGroup(
///   max: 2,
///   semanticLabel: 'Ana Lee, Jo Ray, Kim Yu',
///   children: const [
///     MacOs9Avatar(initials: 'AL'),
///     MacOs9Avatar(initials: 'JR'),
///     MacOs9Avatar(initials: 'KY'),
///   ],
/// )
/// ```
///
/// {@category Lists}
class MacOs9AvatarGroup extends StatelessWidget {
  /// Sets [children] side by side.
  const MacOs9AvatarGroup({
    super.key,
    required this.children,
    this.max,
    this.semanticLabel,
    this.style,
  }) : assert(max == null || max > 0);

  /// The people, all of one [MacOs9Avatar.size].
  final List<MacOs9Avatar> children;

  /// How many of them are shown; a box after them says how many more there
  /// are. Null shows everybody.
  final int? max;

  /// What a screen reader says instead of one person after another.
  final String? semanticLabel;

  /// How the box with the number looks where it differs from
  /// [MacOs9ThemeData.avatarStyle].
  final MacOs9Style? style;

  @override
  Widget build(BuildContext context) {
    final c = MacOs9Theme.of(context).colors;
    final shown = children.take(max ?? children.length).toList();
    final more = children.length - shown.length;
    final count = '+${RawWidgetsLocalizations.of(context).formatDecimal(more)}';
    return Semantics(
      container: true,
      label: semanticLabel,
      excludeSemantics: semanticLabel != null,
      child: MacOs9Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final (i, child) in shown.indexed) ...[
            if (i > 0) SizedBox(width: MacOs9Grid.of(context).size(2)),
            child,
          ],
          if (more > 0) ...[
            SizedBox(width: MacOs9Grid.of(context).size(2)),
            MacOs9Avatar(
              initials: count,
              size: children.first.size,
              semanticLabel: count,
              style: (style ?? const MacOs9Style()).merge(
                MacOs9Style(
                  backgroundColor: WidgetStatePropertyAll(c.face),
                  foregroundColor: WidgetStatePropertyAll(c.text),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('children', children.length))
      ..add(IntProperty('max', max, defaultValue: null))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(
        DiagnosticsProperty<MacOs9Style>('style', style, defaultValue: null),
      );
  }
}
