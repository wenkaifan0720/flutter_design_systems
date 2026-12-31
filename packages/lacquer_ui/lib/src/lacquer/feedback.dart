/// The spinner.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'corners.dart';
import 'theme.dart';

/// A spinner.
///
/// With a [value] it shows how far something is. With Reduce Motion on, it
/// stands still.
///
/// ```dart
/// const LacquerSpinner(semanticLabel: 'Loading your shelf')
/// ```
class LacquerSpinner extends StatelessWidget {
  /// A spinner [size] across.
  const LacquerSpinner({
    super.key,
    this.value,
    this.size = 24,
    this.color,
    this.semanticLabel,
    this.style,
  }) : assert(value == null || (value >= 0 && value <= 1));

  /// How far it is, from 0 to 1; null lets it turn.
  final double? value;

  /// The width and height.
  final double size;

  /// Its colour; when null, the style's `sideColor`, or else
  /// [LacquerColors.accent].
  final Color? color;

  /// The name for a screen reader; "Loading" in the app's language when null.
  final String? semanticLabel;

  /// Its style. The theme has none for it.
  ///
  /// Uses only `backgroundColor`, `sideColor`, `minimumSize`, `maximumSize` and
  /// `fixedSize`.
  final LacquerStyle? style;

  @override
  Widget build(BuildContext context) {
    final still = this.value != null || rawReduceMotionOf(context);
    final theme = LacquerTheme.of(context);
    final c = theme.colors;
    final look = RawStyleOf([style], const {});
    // [size] across, or the style's size.
    final box = lacquerSizeOf(look, Size.square(size));
    final color = this.color ?? look.sideColor ?? c.accent;
    final value = this.value;
    final label =
        semanticLabel ?? RawWidgetsLocalizations.of(context).loadingLabel;
    return RawProgressSemantics(
      semanticLabel: label,
      value: value,
      child: SizedBox.fromSize(
        size: box,
        child: RepaintBoundary(
          child: RawLoopBuilder(
            time: const Duration(milliseconds: 1200),
            running: !still,
            across: box.shortestSide,
            builder: (context, turn, _) => CustomPaint(
              painter: _SpinnerPainter(
                turn: still ? null : turn,
                value: value,
                color: color,
                track: look.backgroundColor ?? c.line,
                stroke: math.max(1.5, box.shortestSide / 12),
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
      ..add(DoubleProperty('value', value, defaultValue: null))
      ..add(DoubleProperty('size', size, defaultValue: 24))
      ..add(
        DiagnosticsProperty<LacquerStyle>('style', style, defaultValue: null),
      );
  }
}

class _SpinnerPainter extends CustomPainter {
  _SpinnerPainter({
    required this.turn,
    required this.value,
    required this.color,
    required this.track,
    required this.stroke,
  });

  // How far round it is; null while it stands still.
  final double? turn;
  final double? value;
  final Color color;
  final Color track;
  final double stroke;

  static const int _ticks = 12;

  @override
  void paint(Canvas canvas, Size size) {
    final centre = size.center(Offset.zero);
    final radius = size.shortestSide / 2 - stroke / 2;
    final value = this.value;
    if (value != null) {
      final ring = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke
        ..color = track;
      canvas.drawCircle(centre, radius, ring);
      if (value > 0) {
        canvas.drawArc(
          Rect.fromCircle(center: centre, radius: radius),
          -math.pi / 2,
          2 * math.pi * value,
          false,
          ring
            ..color = color
            ..strokeCap = StrokeCap.butt,
        );
      }
      return;
    }
    final turn = this.turn;
    final tick = Paint()
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.butt;
    for (var i = 0; i < _ticks; i++) {
      // How far behind the lit tick this one is, 0 (lit) to 1.
      final behind = turn == null
          ? 0.5
          : ((turn * _ticks - i) % _ticks) / _ticks;
      tick.color = color.withValues(alpha: 0.18 + 0.82 * (1 - behind));
      final a = 2 * math.pi * i / _ticks - math.pi / 2;
      final dir = Offset(math.cos(a), math.sin(a));
      canvas.drawLine(
        centre + dir * (radius * 0.55),
        centre + dir * radius,
        tick,
      );
    }
  }

  @override
  bool shouldRepaint(_SpinnerPainter old) =>
      old.turn != turn ||
      old.value != value ||
      old.color != color ||
      old.track != track ||
      old.stroke != stroke;
}
