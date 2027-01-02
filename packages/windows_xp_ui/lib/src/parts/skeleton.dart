import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import '../grid/canvas.dart';
import '../grid/grid.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'panel_looks.dart';

/// A pale area in the place of something that is still loading.
///
/// Build the layout of the page from several of them, and give one a
/// [semanticLabel] that says that it is loading.
///
/// ```dart
/// const WinXpListTile(
///   leading: WinXpSkeleton(width: 32, height: 32),
///   title: WinXpSkeleton.text(width: 120, semanticLabel: 'Loading'),
/// )
/// ```
///
/// {@category Status}
class WinXpSkeleton extends StatelessWidget {
  /// An area of [width] and [height], for a picture or a card.
  const WinXpSkeleton({
    super.key,
    this.width,
    double this.height = 96,
    this.semanticLabel,
    this.style,
  });

  /// A line of text, in the line that the text will have.
  const WinXpSkeleton.text({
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

  /// Its style, over [WinXpThemeData.skeletonStyle].
  ///
  /// Uses only `foregroundColor` for its colour and, for a line, `textStyle`.
  final WinXpStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = WinXpTheme.of(context);
    final c = theme.colors;
    final grid = WinXpGrid.of(context);
    final look = WinXpStyleOf([style, theme.skeletonStyle], const {});
    final line = winXpLineOf(context, look.text(theme.textTheme.body));
    final own = height;
    final (high, above) = own == null
        ? (line * 3 ~/ 5, (line - line * 3 ~/ 5) ~/ 2)
        : (grid.ceil(own), 0);
    final wide = width;
    final area = WinXpPaint(
      painter: (canvas) => canvas.surface(
        winXpSkeletonLook(
          c,
          color: look.foregroundColor,
          radius: own == null ? 2 : 4,
        ),
        area: (x: 0, y: above, w: canvas.width, h: high),
      ),
      child: SizedBox(
        width: wide == null ? double.infinity : grid.size(grid.ceil(wide)),
        height: grid.size(own == null ? line : high),
      ),
    );
    return Semantics(label: semanticLabel, child: area);
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DoubleProperty('width', width, ifNull: 'fills'))
      ..add(DoubleProperty('height', height, ifNull: 'a line'))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(
        DiagnosticsProperty<WinXpStyle>('style', style, defaultValue: null),
      );
  }
}
