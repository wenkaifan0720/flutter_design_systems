import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import '../grid/grid.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'avatar.dart';

/// The people of a task or a page, side by side.
///
/// ```dart
/// Win95AvatarGroup(
///   max: 2,
///   semanticLabel: 'Ana Lee, Jo Ray, Kim Yu',
///   children: const [
///     Win95Avatar(initials: 'AL'),
///     Win95Avatar(initials: 'JR'),
///     Win95Avatar(initials: 'KY'),
///   ],
/// )
/// ```
///
/// {@category Lists}
class Win95AvatarGroup extends StatelessWidget {
  /// Sets [children] side by side.
  const Win95AvatarGroup({
    super.key,
    required this.children,
    this.max,
    this.semanticLabel,
    this.style,
  }) : assert(max == null || max > 0);

  /// The people, all of one [Win95Avatar.size].
  final List<Win95Avatar> children;

  /// How many of them are shown; a box after them says how many more there
  /// are. Null shows everybody.
  final int? max;

  /// What a screen reader says instead of one person after another.
  final String? semanticLabel;

  /// How the box with the number looks where it differs from
  /// [Win95ThemeData.avatarStyle].
  final Win95Style? style;

  @override
  Widget build(BuildContext context) {
    final c = Win95Theme.of(context).colors;
    final shown = children.take(max ?? children.length).toList();
    final more = children.length - shown.length;
    return Semantics(
      container: true,
      label: semanticLabel,
      excludeSemantics: semanticLabel != null,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final (i, child) in Win95AvatarColor.each(shown).indexed) ...[
            if (i > 0) SizedBox(width: Win95Grid.of(context).size(2)),
            child,
          ],
          if (more > 0) ...[
            SizedBox(width: Win95Grid.of(context).size(2)),
            Win95Avatar(
              initials: '+$more',
              size: children.first.size,
              semanticLabel: '+$more',
              style: (style ?? const Win95Style()).merge(
                Win95Style(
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
        DiagnosticsProperty<Win95Style>('style', style, defaultValue: null),
      );
  }
}
