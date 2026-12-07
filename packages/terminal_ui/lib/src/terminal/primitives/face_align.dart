import 'package:flutter/widgets.dart';

/// Where a tap target's surface stands in its target when its caller leaves
/// it centred: a list row's action stands on the row's first line, its surface
/// at the top of a target taller than a line.
// ignore: deprecated_member_use_from_same_package
typedef TermTapTargetAlign = TermFaceAlign;

/// The same as [TermTapTargetAlign].
@Deprecated('Use TermTapTargetAlign. This was deprecated in terminal_ui 4.1.0.')
class TermFaceAlign extends InheritedWidget {
  /// Surfaces under [child] stand by [alignment].
  const TermFaceAlign({
    super.key,
    required this.alignment,
    required super.child,
  });

  /// Where the surface stands.
  final AlignmentGeometry alignment;

  /// The alignment above [context], or null where none is.
  static AlignmentGeometry? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<TermFaceAlign>()?.alignment;

  @override
  bool updateShouldNotify(TermFaceAlign oldWidget) =>
      oldWidget.alignment != alignment;
}
