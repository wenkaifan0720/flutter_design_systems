import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../surface/sight.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';

enum _Kind { block, text, circle }

/// A grey shape in the place of something that is loading.
///
/// ```dart
/// const Row(
///   spacing: 12,
///   children: [
///     SpectrumSkeleton.circle(size: 32),
///     Expanded(child: SpectrumSkeleton.text()),
///   ],
/// )
/// ```
///
/// {@category Feedback}
class SpectrumSkeleton extends StatelessWidget {
  /// A box, for a picture or a card.
  const SpectrumSkeleton({
    super.key,
    this.width,
    this.height = 96,
    this.semanticLabel,
    this.style,
  }) : _kind = _Kind.block,
       textStyle = null;

  /// A line of text.
  const SpectrumSkeleton.text({
    super.key,
    this.width,
    this.textStyle,
    this.semanticLabel,
    this.style,
  }) : height = 0,
       _kind = _Kind.text;

  /// A circle, for an avatar.
  const SpectrumSkeleton.circle({
    super.key,
    double size = 24,
    this.semanticLabel,
    this.style,
  }) : width = size,
       height = size,
       textStyle = null,
       _kind = _Kind.circle;

  /// The width; all the available space when null.
  final double? width;

  /// The height.
  final double height;

  /// The text style, which sets the height of a line; the [DefaultTextStyle]
  /// when null.
  final TextStyle? textStyle;

  /// The name for a screen reader, such as "Loading"; null says nothing. Set it
  /// on only one of several.
  final String? semanticLabel;

  /// Its style, over [SpectrumThemeData.skeletonStyle].
  ///
  /// Uses only `backgroundColor` and `borderRadius`.
  final SpectrumStyle? style;

  final _Kind _kind;

  @override
  Widget build(BuildContext context) {
    final part = SpectrumPart(context, [
      style,
      SpectrumTheme.of(context).skeletonStyle,
    ], const {});
    final c = part.colors;
    final kind = _kind;
    final runs = !rawReduceMotionOf(context) && SpectrumSight.of(context);
    final words = textStyle ?? DefaultTextStyle.of(context).style;
    final line = MediaQuery.textScalerOf(context).scale(words.fontSize ?? 14);
    final height = kind == _Kind.text ? line * 1.2 : this.height;
    final grey = part.look.backgroundColor ?? c.gray[100];
    final block = LimitedBox(
      maxWidth: 160,
      child: SizedBox(
        width: width ?? double.infinity,
        height: height,
        // Every skeleton is at the same moment.
        child: RawLoopBuilder(
          time: const Duration(seconds: 2),
          together: true,
          running: runs,
          builder: (context, turn, _) => CustomPaint(
            painter: _Light(
              at: runs ? Curves.easeInOut.transform(turn) : 0,
              low: grey,
              high: runs ? c.gray[c.isDark ? 300 : 25] : grey,
              corners:
                  part.look.borderRadius?.resolve(part.direction) ??
                  BorderRadius.circular(switch (kind) {
                    _Kind.block => part.corners.control,
                    _Kind.text => part.corners.box,
                    _Kind.circle => height / 2,
                  }),
            ),
          ),
        ),
      ),
    );
    // As high as the line it stands for, so that nothing jumps.
    final whole = kind == _Kind.text
        ? Padding(
            padding: EdgeInsets.symmetric(
              vertical: math.max(0, line * ((words.height ?? 1.2) - 1.2) / 2),
            ),
            child: block,
          )
        : block;
    final label = semanticLabel;
    return label == null
        ? ExcludeSemantics(child: whole)
        : Semantics(container: true, label: label, child: whole);
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DoubleProperty('width', width, defaultValue: null))
      ..add(DoubleProperty('height', height))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(
        DiagnosticsProperty<SpectrumStyle>('style', style, defaultValue: null),
      );
  }
}

// A grey three times as wide as the box, with the light in its middle third,
// that goes over it from one side to the other.
class _Light extends CustomPainter {
  _Light({
    required this.at,
    required this.low,
    required this.high,
    required this.corners,
  });

  final double at;
  final Color low, high;
  final BorderRadius corners;

  @override
  void paint(Canvas canvas, Size size) {
    final box = Offset.zero & size;
    final paint = Paint()..color = low;
    if (low != high) {
      paint.shader =
          LinearGradient(
            colors: [low, high, low],
            stops: const [0.33, 0.495, 0.66],
          ).createShader(
            Rect.fromLTWH(
              -2 * size.width * (1 - at),
              0,
              size.width * 3,
              size.height,
            ),
          );
    }
    canvas.drawRRect(corners.toRRect(box).scaleRadii(), paint);
  }

  @override
  bool shouldRepaint(_Light old) =>
      old.at != at ||
      old.low != low ||
      old.high != high ||
      old.corners != corners;
}
