import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import '../grid/canvas.dart';
import '../grid/grid.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';

/// A dotted grey area in the place of something that is still loading.
///
/// Build the layout of the page from several of them, and give one a
/// [semanticLabel] that says that it is loading.
///
/// ```dart
/// const Win95ListTile(
///   leading: Win95Skeleton(width: 32, height: 32),
///   title: Win95Skeleton.text(width: 120, semanticLabel: 'Loading'),
/// )
/// ```
///
/// {@category Status}
class Win95Skeleton extends StatelessWidget {
  /// An area of [width] and [height], for a picture or a card.
  const Win95Skeleton({
    super.key,
    this.width,
    double this.height = 96,
    this.semanticLabel,
    this.style,
  });

  /// A line of text, in the line that the text will have.
  const Win95Skeleton.text({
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

  /// Its style, over [Win95ThemeData.skeletonStyle].
  ///
  /// Uses only `foregroundColor` for the dots and, for a line, `textStyle`.
  final Win95Style? style;

  @override
  Widget build(BuildContext context) {
    final theme = Win95Theme.of(context);
    final c = theme.colors;
    final grid = Win95Grid.of(context);
    final look = Win95StyleOf([style, theme.skeletonStyle], const {});
    final line = win95LineOf(context, look.text(theme.textTheme.body));
    final own = height;
    final (high, above) = own == null
        ? (line * 3 ~/ 5, (line - line * 3 ~/ 5) ~/ 2)
        : (grid.ceil(own), 0);
    final wide = width;
    final area = Win95Paint(
      painter: (canvas) => canvas.chequer(
        0,
        above,
        canvas.width,
        high,
        look.foregroundColor ?? c.placeholder,
        const Color(0x00000000),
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
        DiagnosticsProperty<Win95Style>('style', style, defaultValue: null),
      );
  }
}
