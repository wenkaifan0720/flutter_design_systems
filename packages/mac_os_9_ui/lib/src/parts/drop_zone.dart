import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import '../grid/canvas.dart';
import '../grid/grid.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';

/// A place where the user drops a file, or presses a button to choose one.
///
/// ```dart
/// MacOs9DropZone(
///   isDropTarget: isDragged,
///   child: MacOs9StatusView(
///     title: const Text('Drop a picture here'),
///     actions: [
///       MacOs9Button(onPressed: choose, child: const Text('Choose…')),
///     ],
///   ),
/// )
/// ```
///
/// It shows the state that the app gives it. What takes the files is up to the
/// app, such as a package for the platforms it runs on.
///
/// {@category Forms}
class MacOs9DropZone extends StatelessWidget {
  /// A place for files round [child].
  const MacOs9DropZone({
    super.key,
    required this.child,
    this.isDropTarget = false,
    this.semanticLabel,
    this.style,
  });

  /// What stands in it.
  final Widget child;

  /// Whether files are held over it now.
  final bool isDropTarget;

  /// What it is for, for screen readers.
  final String? semanticLabel;

  /// Its style, over [MacOs9ThemeData.dropZoneStyle].
  final MacOs9Style? style;

  @override
  Widget build(BuildContext context) {
    final theme = MacOs9Theme.of(context);
    final c = theme.colors, s = c.shades;
    final grid = MacOs9Grid.of(context);
    final look = MacOs9StyleOf(
      [style, theme.dropZoneStyle],
      {if (isDropTarget) WidgetState.hovered},
    );
    final room =
        look.pixelPadding(grid, Directionality.of(context)) ??
        (left: 12, top: 12, right: 12, bottom: 12);
    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: semanticLabel,
      child: MacOs9Paint(
        minSize: look.pixelMinimumSize(grid),
        painter: (canvas) {
          final w = canvas.width, h = canvas.height;
          canvas
            ..rect(0, 0, w - 1, h - 1, s[8])
            ..rect(1, 1, w - 1, h - 1, s[15])
            ..rect(1, 1, w - 2, h - 2, macOs9BoxLine(c))
            ..rect(2, 2, w - 4, h - 4, look.backgroundColor ?? c.field);
          if (isDropTarget) {
            for (var i = 2; i < 5; i++) {
              canvas.outline(i, i, w - 2 * i, h - 2 * i, c.highlight);
            }
          }
        },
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
    properties
      ..add(
        FlagProperty(
          'isDropTarget',
          value: isDropTarget,
          ifTrue: 'files are held over it',
        ),
      )
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null));
  }
}
