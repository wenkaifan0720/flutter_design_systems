/// Lacquer's feedback: a spinner of brass ticks lighting in turn round a
/// ring, or a brass arc filling it.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'corners.dart';
import 'theme.dart';

/// A spinner: twelve brass ticks round a ring, lighting in turn while
/// [value] is null, or a brass arc filling the ring to [value].
///
/// Under reduced motion the ticks stand still, half lit.
///
/// ```dart
/// const LacquerSpinner(semanticLabel: 'Loading your shelf')
/// ```
class LacquerSpinner extends StatefulWidget {
  /// A spinner [size] across.
  const LacquerSpinner({
    super.key,
    this.value,
    this.size = 24,
    this.color,
    this.semanticLabel,
    this.style,
  }) : assert(value == null || (value >= 0 && value <= 1));

  /// How far done, 0 to 1; null while it cannot say.
  final double? value;

  /// Its side.
  final double size;

  /// The ticks' or the arc's colour; null: the theme's brass.
  final Color? color;

  /// What a screen reader hears; null: "Loading".
  final String? semanticLabel;

  /// Overrides: `edge` the ticks or the arc (under [color]) and `fill` the ring
  /// a [value] runs round.
  ///
  /// Also `fixedSize`, `minimumSize` or `maximumSize` its size.
  ///
  /// Reads only `fill`, `edge`, `minimumSize`, `maximumSize` and `fixedSize`.
  final LacquerStyle? style;

  @override
  State<LacquerSpinner> createState() => _LacquerSpinnerState();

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

class _LacquerSpinnerState extends State<LacquerSpinner>
    with SingleTickerProviderStateMixin {
  late final AnimationController _turn = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1200),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _sync();
  }

  @override
  void didUpdateWidget(LacquerSpinner old) {
    super.didUpdateWidget(old);
    _sync();
  }

  void _sync() {
    final still =
        widget.value != null ||
        (MediaQuery.maybeDisableAnimationsOf(context) ?? false);
    if (still) {
      _turn.stop();
    } else if (!_turn.isAnimating) {
      _turn.repeat();
    }
  }

  @override
  void dispose() {
    _turn.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = LacquerTheme.of(context);
    final c = theme.colors;
    final look = RawStyleOf([widget.style], const {});
    // [size] across, or the style's size.
    final box = lacquerSizeOf(look, Size.square(widget.size));
    final color = widget.color ?? look.sideColor ?? c.accent;
    final value = widget.value;
    final label =
        widget.semanticLabel ??
        RawWidgetsLocalizations.of(context).loadingLabel;
    return Semantics(
      label: label,
      value: value == null ? null : '${(value * 100).round()}%',
      child: SizedBox.fromSize(
        size: box,
        child: RepaintBoundary(
          child: CustomPaint(
            painter: _SpinnerPainter(
              turn: _turn,
              value: value,
              color: color,
              track: look.backgroundColor ?? c.line,
              stroke: math.max(1.5, box.shortestSide / 12),
            ),
          ),
        ),
      ),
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
  }) : super(repaint: turn);

  final Animation<double> turn;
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
    final lit = turn.isAnimating ? turn.value * _ticks : 0.0;
    final tick = Paint()
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.butt;
    for (var i = 0; i < _ticks; i++) {
      // How far behind the lit tick this one is, 0 (lit) to 1.
      final behind = turn.isAnimating ? ((lit - i) % _ticks) / _ticks : 0.5;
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
      old.value != value ||
      old.color != color ||
      old.track != track ||
      old.stroke != stroke;
}
