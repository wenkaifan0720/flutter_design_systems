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
/// Win95DropZone(
///   isDropTarget: isDragged,
///   child: Win95StatusView(
///     title: const Text('Drop a picture here'),
///     actions: [
///       Win95Button(onPressed: choose, child: const Text('Choose…')),
///     ],
///   ),
/// )
/// ```
///
/// It shows the state that the app gives it. What takes the files is up to the
/// app, such as a package for the platforms it runs on.
///
/// {@category Forms}
class Win95DropZone extends StatelessWidget {
  /// A place for files round [child].
  const Win95DropZone({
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

  /// Its style, over [Win95ThemeData.dropZoneStyle].
  final Win95Style? style;

  @override
  Widget build(BuildContext context) {
    final theme = Win95Theme.of(context);
    final c = theme.colors;
    final grid = Win95Grid.of(context);
    final look = Win95StyleOf(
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
      child: Win95Paint(
        minSize: look.pixelMinimumSize(grid),
        painter: (canvas) {
          final w = canvas.width, h = canvas.height;
          win95ListFrame(canvas, c, ground: look.backgroundColor);
          if (isDropTarget) {
            canvas
              ..outline(2, 2, w - 4, h - 4, c.selection)
              ..outline(3, 3, w - 6, h - 6, c.selection);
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
