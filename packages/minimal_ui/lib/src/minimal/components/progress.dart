/// A slim progress bar: determinate, or sweeping while the total is unknown.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../component_themes.dart';
import '../helpers/styled.dart';
import '../theme.dart';
import 'tag.dart';

/// A quantity in flight — an upload, a goal, a quota — as a 4 px hairline
/// of fill on a quiet track, clamped to 0..1. A new [value] eases to its
/// width in [MinimalMotion.base], and jumps there when the platform asks for
/// reduced motion. A null [value] is work whose total is unknown: a third
/// of the fill sweeps along the track, and stands still at its start under
/// reduced motion.
///
/// ```dart
/// MinimalLinearProgressIndicator(value: 0.62, semanticLabel: 'Upload')
/// ```
class MinimalLinearProgressIndicator extends StatefulWidget {
  /// A bar showing progress.
  const MinimalLinearProgressIndicator({
    super.key,
    this.value,
    required this.semanticLabel,
    this.tone = MinimalTone.primary,
    this.height,
    this.style,
  }) : assert(height == null || height > 0, 'a bar has a height');

  /// The fraction done, clamped to 0..1; null while the total is unknown.
  final double? value;

  /// What a screen reader announces before the percentage ('Upload').
  final String semanticLabel;

  /// The fill's colour: the accent for a quantity in flight, success for a
  /// goal met, warn or danger for a quota running out.
  final MinimalTone tone;

  /// Its track's height; null takes the style's, else [thickness].
  final double? height;

  /// The bar's style, over `components.progress`: `fill` is the track (the
  /// hairline's grey unless given), `foreground` the fill (the tone's unless
  /// given), `shape`, `borderRadius` and `corners` the capsule both clip
  /// to, `side` (or `edge`) a ring round the track, and `minimumSize`,
  /// `maximumSize` and `fixedSize` the track's height (and its width,
  /// where finite).
  final MinimalStyle? style;

  /// The bar's default thickness.
  static const double thickness = 4;

  /// How long the unknown total's fill takes to sweep across once.
  static const Duration sweep = Duration(milliseconds: 1600);

  @override
  State<MinimalLinearProgressIndicator> createState() =>
      _MinimalLinearProgressIndicatorState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DoubleProperty('value', value, defaultValue: null))
      ..add(StringProperty('semanticLabel', semanticLabel))
      ..add(
        EnumProperty<MinimalTone>(
          'tone',
          tone,
          defaultValue: MinimalTone.primary,
        ),
      )
      ..add(DoubleProperty('height', height, defaultValue: null))
      ..add(
        DiagnosticsProperty<MinimalStyle>('style', style, defaultValue: null),
      );
  }
}

class _MinimalLinearProgressIndicatorState
    extends State<MinimalLinearProgressIndicator>
    with SingleTickerProviderStateMixin {
  late final AnimationController _sweep = AnimationController(
    vsync: this,
    duration: MinimalLinearProgressIndicator.sweep,
  );

  /// Sweeps only while the total is unknown and motion is on. Run from
  /// build: iOS's Reduce Motion arrives as a build, not as a change of
  /// dependencies.
  void _run() {
    if (widget.value != null || context.minimalStill) {
      if (_sweep.isAnimating || _sweep.value != 0) {
        _sweep
          ..stop()
          ..value = 0;
      }
    } else if (!_sweep.isAnimating) {
      _sweep.repeat();
    }
  }

  @override
  void dispose() {
    _sweep.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    _run();
    final t = context.minimalTheme;
    final so = RawStyleOf([widget.style, t.components.progress], const {});
    final size = so.boxSize(
      Size(
        double.infinity,
        widget.height ?? MinimalLinearProgressIndicator.thickness,
      ),
    );
    final height = size.height;
    final fill = so.foregroundColor ?? t.tone(widget.tone).indicator;
    final track = so.backgroundColor ?? t.border;
    final shape = so.outlineOr(t, RawCorner.full, t.shapes.pill);
    final ring = so.borderSide(null, t.hairline);
    Widget ringed(Widget bar) => ring == BorderSide.none
        ? bar
        : DecoratedBox(
            position: DecorationPosition.foreground,
            decoration: ShapeDecoration(shape: shape.copyWith(side: ring)),
            child: bar,
          );
    final value = widget.value;
    if (value == null) {
      final rtl = Directionality.of(context) == TextDirection.rtl;
      return Semantics(
        label: widget.semanticLabel,
        child: ringed(
          SizedBox(
            height: height,
            width: size.width,
            child: AnimatedBuilder(
              animation: _sweep,
              builder: (context, _) {
                final head = _sweep.value * 4 / 3;
                return CustomPaint(
                  painter: _SweepPainter(
                    from: head - 1 / 3,
                    to: head,
                    track: track,
                    fill: fill,
                    rtl: rtl,
                    shape: shape,
                  ),
                );
              },
            ),
          ),
        ),
      );
    }
    final v = value.clamp(0.0, 1.0);
    final duration = MinimalMotion.of(context).base;
    return Semantics(
      label: widget.semanticLabel,
      value: '${(v * 100).round()}%',
      // A capsule by role, in the scale's own family; the fill clips to it.
      child: ringed(
        ClipPath(
          clipper: ShapeBorderClipper(
            shape: shape,
            textDirection: Directionality.of(context),
          ),
          child: Container(
            height: height,
            // The track states its width: under a loose width (a start-aligned
            // column) the fractional fill would otherwise shrink-wrap it.
            width: size.width,
            color: track,
            child: AnimatedFractionallySizedBox(
              duration: duration,
              curve: MinimalMotion.of(context).curve,
              alignment: AlignmentDirectional.centerStart,
              widthFactor: v,
              child: ColoredBox(color: fill),
            ),
          ),
        ),
      ),
    );
  }
}

/// The sweep: the track in [shape], and the fill from [from] to [to]
/// (fractions of the length, from the start edge) in the same shape.
class _SweepPainter extends CustomPainter {
  _SweepPainter({
    required this.from,
    required this.to,
    required this.track,
    required this.fill,
    required this.rtl,
    required this.shape,
  });

  final double from;
  final double to;
  final Color track;
  final Color fill;
  final bool rtl;
  final OutlinedBorder shape;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawPath(
      shape.getOuterPath(Offset.zero & size),
      Paint()..color = track,
    );
    final start = from.clamp(0.0, 1.0) * size.width;
    final end = to.clamp(0.0, 1.0) * size.width;
    if (end <= start) return;
    final left = rtl ? size.width - end : start;
    canvas.drawPath(
      shape.getOuterPath(Rect.fromLTWH(left, 0, end - start, size.height)),
      Paint()..color = fill,
    );
  }

  @override
  bool shouldRepaint(_SweepPainter oldDelegate) =>
      oldDelegate.from != from ||
      oldDelegate.to != to ||
      oldDelegate.track != track ||
      oldDelegate.fill != fill ||
      oldDelegate.rtl != rtl ||
      oldDelegate.shape != shape;
}
