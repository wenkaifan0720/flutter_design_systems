import 'package:flutter/widgets.dart';

/// Where a tap target's surface stands in its target when its caller leaves
/// it centred: a list row's action stands on the row's first line, its surface
/// at the top of a target taller than a line.
class TermTapTargetAlign extends InheritedWidget {
  /// Surfaces under [child] stand by [alignment].
  const TermTapTargetAlign({
    super.key,
    required this.alignment,
    required super.child,
  });

  /// Where the surface stands.
  final AlignmentGeometry alignment;

  /// The alignment above [context], or null where none is.
  static AlignmentGeometry? maybeOf(BuildContext context) => context
      .dependOnInheritedWidgetOfExactType<TermTapTargetAlign>()
      ?.alignment;

  @override
  bool updateShouldNotify(TermTapTargetAlign oldWidget) =>
      oldWidget.alignment != alignment;
}
