import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import '../grid/canvas.dart';
import '../grid/grid.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';

/// A grey area in the place of something that is still loading.
///
/// Build the layout of the page from several of them, under a
/// [MacOs9ProgressBar] that says what is loading.
///
/// ```dart
/// const MacOs9ListTile(
///   leading: MacOs9Skeleton(width: 32, height: 32),
///   title: MacOs9Skeleton.text(width: 120),
///   description: MacOs9Skeleton.text(width: 200),
/// )
/// ```
///
/// {@category Status}
class MacOs9Skeleton extends StatelessWidget {
  /// An area of [width] and [height], for a picture.
  const MacOs9Skeleton({
    super.key,
    this.width,
    double this.height = 96,
    this.semanticLabel,
    this.style,
  });

  /// A line of text, as high as the text around it.
  const MacOs9Skeleton.text({
    super.key,
    this.width,
    this.semanticLabel,
    this.style,
  }) : height = null;

  /// The width; null fills the width there is.
  final double? width;

  /// The height; null is that of a line of text.
  final double? height;

  /// The name for a screen reader; null leaves it out.
  final String? semanticLabel;

  /// Its style, over [MacOs9ThemeData.skeletonStyle].
  ///
  /// Uses only `foregroundColor` and, for a line, `textStyle`.
  final MacOs9Style? style;

  @override
  Widget build(BuildContext context) {
    final theme = MacOs9Theme.of(context);
    final c = theme.colors;
    final grid = MacOs9Grid.of(context);
    final look = MacOs9StyleOf([style, theme.skeletonStyle], const {});
    final own = height, wide = width;
    final line = macOs9LineOf(
      context,
      look.text(DefaultTextStyle.of(context).style),
    );
    final high = own == null ? line * 3 ~/ 5 : grid.ceil(own);
    final above = own == null ? (line - high) ~/ 2 : 0;
    final color = look.foregroundColor ?? c.shades[c.isDark ? 11 : 12];
    return Semantics(
      label: semanticLabel,
      child: MacOs9Paint(
        painter: (canvas) => canvas
          ..rect(1, above, canvas.width - 2, high, color)
          ..rect(0, above + 1, canvas.width, high - 2, color),
        child: SizedBox(
          width: wide == null ? double.infinity : grid.size(grid.ceil(wide)),
          height: grid.size(own == null ? line : high),
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DoubleProperty('width', width, ifNull: 'fills'))
      ..add(DoubleProperty('height', height, ifNull: 'a line'))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(
        DiagnosticsProperty<MacOs9Style>('style', style, defaultValue: null),
      );
  }
}
