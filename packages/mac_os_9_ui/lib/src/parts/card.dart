import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import '../grid/grid.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'frame.dart';

/// A small window in a page, for something that stands out from the rest, such
/// as a question that waits for an answer.
///
/// It is as high as its [child]. For a window on a desktop use a [MacOs9Window].
///
/// ```dart
/// MacOs9Card(
///   title: const Text('Pin asks'),
///   child: MacOs9Button(onPressed: send, child: const Text('Send Now')),
/// )
/// ```
///
/// {@category Containers}
class MacOs9Card extends StatelessWidget {
  /// A window with [title] round [child].
  const MacOs9Card({
    super.key,
    required this.title,
    this.icon,
    this.style,
    required this.child,
  });

  /// The title, usually a [Text].
  final Widget title;

  /// A picture before the title, 16 pixels large.
  final Widget? icon;

  /// Its style, over [MacOs9ThemeData.windowStyle].
  ///
  /// Uses only `backgroundColor`, `foregroundColor`, `padding` and, for the
  /// title, `textStyle`.
  final MacOs9Style? style;

  /// The content.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final grid = MacOs9Grid.of(context);
    final layers = [style, MacOs9Theme.of(context).windowStyle];
    final side = MacOs9Theme.isTouched(context) ? 12 : 10;
    final room =
        MacOs9StyleOf(
          layers,
          const {},
        ).pixelPadding(grid, Directionality.of(context)) ??
        (left: side, top: side, right: side, bottom: side);
    return Semantics(
      container: true,
      child: MacOs9Frame(
        title: title,
        icon: icon,
        isCard: true,
        layers: layers,
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            grid.size(room.left),
            grid.size(room.top),
            grid.size(room.right),
            grid.size(room.bottom),
          ),
          child: child,
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<MacOs9Style>('style', style, defaultValue: null),
    );
  }
}
