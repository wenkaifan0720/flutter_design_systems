/// Claymorphism's progress bar, progress ring and spinner.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'shared/slices.dart';
import 'shared/spring.dart';
import 'shared/volume.dart';
import 'surface.dart';
import 'theme.dart';
import 'shared/corners.dart';

/// A progress bar, filled up to [value]. If you don't know how long something
/// takes, use a [ClaySpinner].
///
/// ```dart
/// const ClayProgressBar(value: 0.6, semanticLabel: 'Weekly goal')
/// ```
class ClayProgressBar extends StatelessWidget {
  /// A progress bar at [value], from 0 to 1.
  const ClayProgressBar({
    super.key,
    required this.value,
    this.semanticLabel,
    this.height = 12,
    this.color,
    this.style,
  });

  /// How much is done, from 0 to 1.
  final double value;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// The height.
  final double height;

  /// The colour of the bar; null uses the accent colour.
  final Color? color;

  /// The style; it overrides [ClayThemeData.progressStyle]. `backgroundColor`
  /// is for the filled length.
  ///
  /// Doesn't use `foregroundColor`, `padding`, `textStyle` and `iconSize`.
  final ClayStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = ClayTheme.of(context);
    final c = theme.colors;
    final layered = RawStyleOf([style, theme.progressStyle], const {});
    final fill = color ?? layered.backgroundColor ?? c.accent;
    final v = value.clamp(0.0, 1.0);
    final size = layered.sizeOf(Size(double.infinity, height));
    // The groove halfway to an off control's: its length reads in light and
    // dark mode.
    final groove = clayStyledDecoration(
      ClaySurfaceDecoration.well(
        c,
        color: Color.lerp(c.well, c.track, 0.45),
        radius: size.height / 2,
      ),
      theme,
      layered,
      RawCorner.full,
      alwaysRound: true,
    );
    return RawProgressSemantics(
      semanticLabel: semanticLabel,
      value: v,
      // It spans its parent's width, as a bar does: never shrink-wrapped.
      child: SizedBox(
        height: size.height,
        width: size.width,
        child: ClaySurface(
          decoration: groove,
          child: ClaySpring(
            target: v,
            damping: ClayTheme.of(context).motion.liftSpring.dampingRatio,
            stiffness: ClayTheme.of(context).motion.liftSpring.stiffness,
            builder: (context, t) => FractionallySizedBox(
              alignment: AlignmentDirectional.centerStart,
              widthFactor: t.clamp(0.0, 1.0),
              child: t <= 0.001
                  ? const SizedBox.shrink()
                  // The fill keeps to the groove's corners (family rule 8).
                  : ClaySurface(
                      decoration: clayNestedIn(
                        ClaySurfaceDecoration.raised(
                          c,
                          color: fill,
                        ).copyWith(shadowOpacity: 0),
                        groove,
                        EdgeInsets.zero,
                      ),
                    ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(DoubleProperty('value', value));
  }
}

/// A progress ring, filled up to [value], with [child] in its middle.
///
/// ```dart
/// const ClayProgressRing(value: 0.6, child: Text('3/5'))
/// ```
class ClayProgressRing extends StatelessWidget {
  /// A ring at [value], from 0 to 1.
  const ClayProgressRing({
    super.key,
    required this.value,
    this.child,
    this.size = 120,
    this.thickness = 14,
    this.color,
    this.semanticLabel,
    this.style,
  });

  /// How much is done, from 0 to 1.
  final double value;

  /// A widget in the middle, such as a number.
  final Widget? child;

  /// The width and height.
  final double size;

  /// The width of the ring's line.
  final double thickness;

  /// The colour of the ring; null uses the accent colour.
  final Color? color;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// The style; it overrides [ClayThemeData.progressStyle]. Uses only
  /// `backgroundColor`, `minimumSize`, `maximumSize` and `fixedSize`.
  final ClayStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = ClayTheme.of(context);
    final c = theme.colors;
    final layered = RawStyleOf([style, theme.progressStyle], const {});
    final fill = color ?? layered.backgroundColor ?? c.accent;
    final v = value.clamp(0.0, 1.0);
    final size = layered.squareOf(this.size);
    return RawProgressSemantics(
      semanticLabel: semanticLabel,
      value: v,
      // A ring stays round where a column would stretch it.
      child: Align(
        alignment: AlignmentDirectional.centerStart,
        widthFactor: 1,
        heightFactor: 1,
        child: SizedBox.square(
          dimension: size,
          child: ClaySpring(
            target: v,
            damping: ClayTheme.of(context).motion.liftSpring.dampingRatio,
            stiffness: ClayTheme.of(context).motion.liftSpring.stiffness,
            builder: (context, t) => CustomPaint(
              painter: _RingPainter(
                colors: c,
                band: fill,
                value: t.clamp(0.0, 1.0),
                thickness: thickness,
                rtl: Directionality.of(context) == TextDirection.rtl,
              ),
              // What stands in the middle keeps inside the hole: it grows
              // with the text until it fills the square the hole holds,
              // then holds there rather than run into the ring.
              child: child == null
                  ? null
                  : Center(
                      child: SizedBox.square(
                        dimension:
                            math.max(0, size / 2 - thickness) * math.sqrt2,
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: ConstrainedBox(
                            constraints: BoxConstraints.loose(
                              Size.square(size),
                            ),
                            child: child,
                          ),
                        ),
                      ),
                    ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DoubleProperty('value', value))
      ..add(DoubleProperty('size', size));
  }
}

// A ring's groove and band. The groove is a stroke on a circle, its soft
// shading a pair of thin offset strokes, no blur; the band is a piece of
// clay with round ends, its light and shade Clay's volume.
class _RingPainter extends CustomPainter {
  _RingPainter({
    required this.colors,
    required this.band,
    required this.value,
    required this.thickness,
    required this.rtl,
  });

  final ClayColors colors;
  final Color band;
  final double value;
  final double thickness;
  final bool rtl;

  @override
  void paint(Canvas canvas, Size size) {
    final c = colors;
    final night = c.brightness == Brightness.dark;
    final center = size.center(Offset.zero);
    final r = (math.min(size.width, size.height) - thickness) / 2;
    Paint stroke(Color color, double width) => Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = width
      ..strokeCap = StrokeCap.round
      ..color = color;
    // The groove, its rim shaded at the top-leading inside and lit at the
    // bottom-trailing, as a well is.
    canvas.drawCircle(center, r, stroke(c.well, thickness));
    canvas
      ..save()
      ..clipPath(
        Path()
          ..fillType = PathFillType.evenOdd
          ..addOval(Rect.fromCircle(center: center, radius: r + thickness / 2))
          ..addOval(Rect.fromCircle(center: center, radius: r - thickness / 2)),
      );
    canvas.drawCircle(
      center.translate(1.5, 1.5),
      r,
      stroke(
        c.backgroundShade.withValues(alpha: night ? 0.5 : 0.12),
        thickness + 1,
      )..maskFilter = null,
    );
    canvas.drawCircle(
      center.translate(-0.5, -0.5),
      r,
      stroke(c.well, thickness - 3),
    );
    canvas.restore();
    if (value <= 0.001) return;
    final width = thickness - 4;
    final outer = r + width / 2;
    final inner = r - width / 2;
    final sweep = 2 * math.pi * value;
    // Round ends whose tips stand at 0 and at the value; they square off
    // as the two ends meet, closing into a whole ring at 1.
    final half = math.sin(math.min(sweep / 2, math.pi / 2));
    final closing = ((1 - value) * 2 * math.pi * r / width).clamp(0.0, 1.0);
    var corner = width / 2 * 0.999 * closing;
    corner = math.min(corner, outer * half / (1 + half));
    if (half < 1) corner = math.min(corner, inner * half / (1 - half));
    var shape = ClaySliceShape(
      start: -math.pi / 2,
      sweep: sweep,
      outerCorner: corner,
      innerCorner: corner,
    );
    if (rtl) shape = shape.mirrored();
    clayPaintVolume(
      canvas,
      shape.path(center, outer, inner),
      colors: c,
      color: band,
      side: width,
      mirrored: rtl,
    );
  }

  @override
  bool shouldRepaint(_RingPainter old) =>
      old.value != value ||
      old.band != band ||
      old.colors != colors ||
      old.thickness != thickness ||
      old.rtl != rtl;
}

/// A circle with a dot that turns while something loads. With Reduce Motion it
/// doesn't turn.
///
/// ```dart
/// const ClaySpinner(semanticLabel: 'Loading habits')
/// ```
class ClaySpinner extends StatefulWidget {
  /// A spinner with a width of [size].
  const ClaySpinner({
    super.key,
    this.size = 32,
    this.semanticLabel,
    this.style,
  });

  /// The width and height.
  final double size;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// The style; it overrides [ClayThemeData.spinnerStyle]. `backgroundColor` is
  /// for the dot, and `sideColor` for the circle.
  ///
  /// Doesn't use `foregroundColor`, `padding`, `textStyle` and `iconSize`. Also
  /// uses `sideColor`.
  final ClayStyle? style;

  @override
  State<ClaySpinner> createState() => _ClaySpinnerState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(DoubleProperty('size', size));
  }
}

class _ClaySpinnerState extends State<ClaySpinner>
    with SingleTickerProviderStateMixin {
  late final AnimationController _turn = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1400),
  )..repeat();

  @override
  void dispose() {
    _turn.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = ClayTheme.of(context);
    final c = theme.colors;
    final layered = RawStyleOf([widget.style, theme.spinnerStyle], const {});
    final still = rawReduceMotionOf(context);
    final s = layered.squareOf(widget.size);
    final ball = s * 0.32;
    return Semantics(
      label: widget.semanticLabel,
      // A ball stays round where a column would stretch it.
      child: Align(
        alignment: AlignmentDirectional.centerStart,
        widthFactor: 1,
        heightFactor: 1,
        child: SizedBox.square(
          dimension: s,
          child: ClaySurface(
            decoration: clayStyledDecoration(
              ClaySurfaceDecoration.well(
                c,
                color: layered.sideColor,
                radius: s / 2,
              ),
              theme,
              layered,
              RawCorner.full,
              alwaysRound: true,
            ),
            child: AnimatedBuilder(
              animation: _turn,
              builder: (context, _) {
                final a = still ? -math.pi / 2 : _turn.value * 2 * math.pi;
                final r = (s - ball) / 2 - 2;
                final o = Offset(math.cos(a) * r, math.sin(a) * r);
                final pulse = still
                    ? 0.6 + 0.4 * math.sin(_turn.value * 2 * math.pi).abs()
                    : 1.0;
                return Transform.translate(
                  offset: o,
                  child: Center(
                    child: Opacity(
                      opacity: pulse,
                      child: SizedBox.square(
                        dimension: ball,
                        child: ClaySurface(
                          decoration: ClaySurfaceDecoration.raised(
                            c,
                            color: layered.backgroundColor ?? c.accent,
                            radius: ball,
                          ).copyWith(shadowOpacity: 0),
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}
