import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../paint/canvas.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';

/// A grey shape in the place of something that is still loading.
///
/// Build the layout of the page from several of them, and give one a
/// [semanticLabel] that says that it is loading.
///
/// ```dart
/// const MacOsXListTile(
///   leading: MacOsXSkeleton(width: 32, height: 32, radius: 16),
///   title: MacOsXSkeleton.text(width: 120, semanticLabel: 'Loading'),
/// )
/// ```
///
/// {@category Status}
class MacOsXSkeleton extends StatelessWidget {
  /// A shape of [width] and [height], for a picture or a card.
  const MacOsXSkeleton({
    super.key,
    this.width,
    double this.height = 96,
    this.radius = 6,
    this.semanticLabel,
    this.style,
  });

  /// A line of text, in the line that the text will have.
  const MacOsXSkeleton.text({
    super.key,
    this.width,
    this.semanticLabel,
    this.style,
  }) : height = null,
       radius = 6;

  /// The width; null fills the width there is.
  final double? width;

  /// The height; null is that of a line of text.
  final double? height;

  /// The radius of its corners.
  final double radius;

  /// The name for a screen reader; null leaves it out.
  final String? semanticLabel;

  /// Its style, over [MacOsXThemeData.skeletonStyle].
  ///
  /// Uses only `backgroundColor` and, for a line, `textStyle`.
  final MacOsXStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = MacOsXTheme.of(context);
    final look = RawStyleOf([style, theme.skeletonStyle], const {});
    final line = macOsXLineOf(
      context,
      DefaultTextStyle.of(context).style.merge(look.textStyle),
    );
    final own = height;
    final high = own ?? (line * .6).roundToDouble();
    return Semantics(
      label: semanticLabel,
      child: MacOsXPaint(
        painter: (canvas) {
          final Size(:width, :height) = canvas.size;
          final box = Rect.fromLTWH(0, (height - high) / 2, width, high);
          canvas.canvas.drawRRect(
            RRect.fromRectAndRadius(
              box,
              Radius.circular(math.min(radius, high / 2)),
            ),
            Paint()
              ..color =
                  look.backgroundColor ??
                  canvas.either(
                    const Color(0x21000000),
                    const Color(0x21FFFFFF),
                  ),
          );
        },
        child: SizedBox(width: width ?? double.infinity, height: own ?? line),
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
        DiagnosticsProperty<MacOsXStyle>('style', style, defaultValue: null),
      );
  }
}
