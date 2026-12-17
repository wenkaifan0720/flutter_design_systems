// What a list row stands on, for its held fill by night: the sunken box sets
// it, a row reads it.
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

/// The colour the rows under it stand on: a sunken box's paper, where a list
/// box shows its rows. Without one, a row stands on the window's face.
///
/// A row's held fill by night steps away from it, so the press reads on either
/// ground. Read it with [maybeOf]. An app's own sunken box publishes its paper
/// with one, and the rows inside read their ground from it:
///
/// ```dart
/// RetroDesktopRowGround(
///   color: RetroDesktopTheme.of(context).colors.paper,
///   child: RetroDesktopListTile(title: const Text('Inbox')),
/// )
/// ```
///
/// {@category Theme}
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

  /// The nearest [RetroDesktopRowGround] above [context], or null on the
  /// window's face.
  ///
  /// [context] depends on it, so it builds again when the ground changes.
  static RetroDesktopRowGround? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<RetroDesktopRowGround>();

  @override
  bool updateShouldNotify(RetroDesktopRowGround old) => old.color != color;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(ColorProperty('color', color));
  }
}
