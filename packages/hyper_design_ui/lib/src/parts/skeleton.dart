import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';

/// A grey shape for something that is still loading.
///
/// Build the layout of the page from several of them, and give one a
/// [semanticLabel] that says it is loading.
///
/// ```dart
/// const Row(
///   spacing: 12,
///   children: [
///     HyperSkeleton.circle(),
///     Expanded(child: HyperSkeleton.text(semanticLabel: 'Loading')),
///   ],
/// )
/// ```
///
/// {@category Feedback}
class HyperSkeleton extends StatelessWidget {
  /// A rectangle of [width] and [height], for a picture or a card.
  const HyperSkeleton({
    super.key,
    this.width,
    this.height = 96,
    this.semanticLabel,
    this.style,
  }) : _kind = _Kind.block;

  /// A line of text, as high as the text would be.
  const HyperSkeleton.text({
    super.key,
    this.width,
    this.semanticLabel,
    this.style,
  }) : height = 11,
       _kind = _Kind.text;

  /// A circle, for an avatar or a round button.
  const HyperSkeleton.circle({
    super.key,
    double size = 36,
    this.semanticLabel,
    this.style,
  }) : width = size,
       height = size,
       _kind = _Kind.circle;

  /// The width; null fills the width there is.
  final double? width;

  /// The height.
  final double height;

  /// The name for a screen reader; null leaves it out.
  final String? semanticLabel;

  /// Its style, over [HyperThemeData.skeletonStyle]: the colour
  /// ([HyperStyle.backgroundColor]) and the corners.
  final HyperStyle? style;

  final _Kind _kind;

  @override
  Widget build(BuildContext context) {
    final part = HyperPart(context, [
      style,
      HyperTheme.of(context).skeletonStyle,
    ], const {});
    final c = part.colors;
    final still = rawReduceMotionOf(context);
    final mirrored = part.direction == TextDirection.rtl;
    final words = _kind == _Kind.text;
    final height = words
        ? MediaQuery.textScalerOf(context).scale(this.height)
        : this.height;
    final base = part.look.backgroundColor ?? part.ground.fillColor(c);
    final block = SizedBox(
      width: width ?? double.infinity,
      height: height,
      // One wave goes through all of them.
      child: RawLoopBuilder(
        time: const Duration(milliseconds: 1600),
        together: true,
        running: !still,
        builder: (context, turn, _) => CustomPaint(
          painter: _BlockPainter(
            wave: still ? 0 : turn + (mirrored ? 1 : -1) * _startOf(context),
            low: Color.lerp(part.ground.cardColor(c), base, 0.5)!,
            high: base,
            radius:
                part.look.borderRadius?.resolve(part.direction).topLeft.x ??
                switch (_kind) {
                  _Kind.block => 16,
                  _Kind.text => height / 2,
                  _Kind.circle => height / 2,
                },
            mirrored: mirrored,
          ),
        ),
      ),
    );
    final label = semanticLabel;
    return label == null
        ? ExcludeSemantics(child: block)
        : Semantics(label: label, child: block);
  }

  // How far across the screen its left edge is, in waves.
  static double _startOf(BuildContext context) =>
      switch (context.findRenderObject()) {
        final RenderBox box when box.hasSize =>
          box.localToGlobal(Offset.zero).dx / _length,
        _ => 0,
      };

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DoubleProperty('width', width, ifNull: 'fills'))
      ..add(DoubleProperty('height', height))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(
        DiagnosticsProperty<HyperStyle>('style', style, defaultValue: null),
      );
  }
}

enum _Kind { block, text, circle }

// How far apart two crests of the wave are.
const double _length = 900;

class _BlockPainter extends CustomPainter {
  _BlockPainter({
    required this.wave,
    required this.low,
    required this.high,
    required this.radius,
    required this.mirrored,
  });

  final double wave;
  final Color low, high;
  final double radius;
  final bool mirrored;

  Color _tone(double x) {
    // One of 240 moments: a browser keeps each different gradient.
    final now = (wave * 240).round() / 240;
    final at = now + (mirrored ? x : -x) / _length;
    return Color.lerp(low, high, 0.5 + 0.5 * math.cos(2 * math.pi * at))!;
  }

  @override
  void paint(Canvas canvas, Size size) {
    final box = Offset.zero & size;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        box,
        Radius.circular(math.min(radius, size.shortestSide / 2)),
      ),
      Paint()
        ..shader = RawLinearGradient(
          colors: [for (var i = 0; i <= 4; i++) _tone(size.width * i / 4)],
        ).createShader(box),
    );
  }

  @override
  bool shouldRepaint(_BlockPainter old) =>
      old.wave != wave ||
      old.low != low ||
      old.high != high ||
      old.radius != radius ||
      old.mirrored != mirrored;
}
