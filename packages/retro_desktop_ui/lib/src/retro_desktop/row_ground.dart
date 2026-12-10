// What a list row stands on, for its held fill by night. Not exported: the
// sunken box sets it, a row reads it.
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

/// The colour the rows under it stand on: a sunken box's paper, where a list
/// box shows its rows. Without one, a row stands on the window's face.
class RetroDesktopRowGround extends InheritedWidget {
  /// Rows under [child] stand on [color].
  const RetroDesktopRowGround({
    super.key,
    required this.color,
    required super.child,
  });

  /// The ground's colour.
  final Color color;

  /// The ground the rows at [context] stand on, or null on the window's face.
  static Color? of(BuildContext context) =>
      context.getInheritedWidgetOfExactType<RetroDesktopRowGround>()?.color;

  @override
  bool updateShouldNotify(RetroDesktopRowGround old) => old.color != color;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(ColorProperty('color', color));
  }
}
