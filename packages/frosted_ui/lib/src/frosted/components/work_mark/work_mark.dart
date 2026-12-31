import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../../parts/ink_on.dart';
import '../../theme.dart';

export 'package:ui_core/ui_core.dart' show RawWorkState;

/// The status of a piece of work, such as an upload: a ring while it waits, one
/// that turns while it runs, and one with two bars while it is paused. A check
/// mark means done, a cross failed, and a question mark that somebody has to
/// answer.
///
/// Under Reduce Motion nothing turns. A screen reader reads the status, or
/// [semanticLabel]. Beside a text that already says it, give an empty one.
///
/// ```dart
/// const FrostedWorkMark(state: RawWorkState.working)
/// ```
class FrostedWorkMark extends StatelessWidget {
  /// A mark for [state].
  const FrostedWorkMark({
    super.key,
    required this.state,
    this.size = 20,
    this.semanticLabel,
    this.style,
  });

  /// Whether the work waits, runs, needs the user, is paused, is done or has
  /// failed.
  final RawWorkState state;

  /// The size at the normal text size; it grows with the text.
  final double size;

  /// What a screen reader reads; null reads the status, and an empty text
  /// nothing.
  final String? semanticLabel;

  /// Its style, over [FrostedComponentThemes.workMark].
  ///
  /// Uses only `foregroundColor`, for the ring while it waits or is paused, and
  /// `motion`.
  final FrostedStyle? style;

  @override
  Widget build(BuildContext context) {
    final t = context.frostedTheme;
    final colors = t.colorScheme;
    final own = RawStyleOf([
      style,
      context.frostedTheme.components.workMark,
    ], const {});
    return RawWorkMark(
      state: state,
      semanticLabel: semanticLabel,
      turnTime: const Duration(milliseconds: 1100),
      motion:
          style?.motion ??
          context.frostedTheme.components.workMark.motion ??
          RawMotion.timed(duration: t.motion.slow, curve: t.motion.curve),
      builder: (context, details) => CustomPaint(
        size: Size.square(MediaQuery.textScalerOf(context).scale(size)),
        painter: _WorkMarkPainter(
          details,
          ring: own.foregroundColor ?? colors.textTertiary,
          arc: [t.hues.iris.a, t.hues.iris.foreground],
          sign: t.textTheme.titleMedium.semibold,
          discs: [
            for (final (state, fill, preferred) in [
              (RawWorkState.needsYou, colors.accent, colors.onAccent),
              (RawWorkState.done, colors.success, colors.onSuccess),
              (RawWorkState.failed, colors.danger, colors.onDanger),
            ])
              (state, fill, frostedForegroundOn(t, fill, preferred: preferred)),
          ],
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(EnumProperty<RawWorkState>('state', state))
      ..add(DoubleProperty('size', size, defaultValue: 20.0))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(
        DiagnosticsProperty<FrostedStyle>('style', style, defaultValue: null),
      );
  }
}

class _WorkMarkPainter extends CustomPainter {
  _WorkMarkPainter(
    this.details, {
    required this.ring,
    required this.arc,
    required this.sign,
    required this.discs,
  }) : super(repaint: details.repaint);

  final RawWorkMarkDetails details;
  final Color ring;
  final List<Color> arc;

  /// The text style of the question mark.
  final TextStyle sign;

  /// The states with a full circle, each with its colour and that of its sign.
  final List<(RawWorkState, Color, Color)> discs;

  double _share(RawWorkState state) => details.shareOf(state).clamp(0.0, 1.0);

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.shortestSide;
    canvas
      ..save()
      ..translate((size.width - s) / 2, (size.height - s) / 2);
    final centre = Offset(s / 2, s / 2);
    final width = s * .1;
    final round = Rect.fromCircle(center: centre, radius: (s - width) / 2);
    final working = _share(RawWorkState.working);
    final paused = _share(RawWorkState.paused);
    final full = [for (final (state, _, _) in discs) _share(state)]
        .reduce(math.max);
    final line = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = width;

    // The empty ring; under the arc it is only the groove the light runs in.
    if (full < 1) {
      canvas.drawOval(
        round,
        line
          ..color = ring.withValues(
            alpha: ring.a * (1 - full) * (1 - .65 * working),
          ),
      );
    }
    // The arc: a quarter turn at work, running round to the whole ring as the
    // work ends.
    if (working > 0) {
      final sweep = .28 + .72 * full;
      final turned = details.turn * 2 * math.pi - math.pi / 2;
      // The canvas turns and not the gradient, which a browser would keep once for
      // every angle.
      canvas
        ..save()
        ..translate(centre.dx, centre.dy)
        ..rotate(turned)
        ..translate(-centre.dx, -centre.dy)
        ..drawArc(
          round,
          0,
          2 * math.pi * sweep,
          false,
          Paint()
            ..shader = RawSweepGradient(
              colors: [for (final c in arc) c.withValues(alpha: c.a * working)],
              endAngle: 2 * math.pi * sweep,
            ).createShader(round)
            ..style = PaintingStyle.stroke
            ..strokeWidth = width
            ..strokeCap = StrokeCap.round,
        )
        ..restore();
    }
    if (paused > 0) {
      for (final x in const [.4, .6]) {
        canvas.drawLine(
          Offset(s * x, s * (.5 - .15 * paused)),
          Offset(s * x, s * (.5 + .15 * paused)),
          Paint()
            ..color = ring.withValues(alpha: ring.a * paused)
            ..strokeWidth = width
            ..strokeCap = StrokeCap.round,
        );
      }
    }
    for (final (state, fill, mark) in discs) {
      final share = _share(state);
      if (share <= 0) continue;
      canvas.drawCircle(
        centre,
        s / 2,
        Paint()..color = fill.withValues(alpha: fill.a * share),
      );
      // The sign follows the disc.
      _sign(canvas, s, state, mark, ((share - .4) / .6).clamp(0.0, 1.0));
    }
    canvas.restore();
  }

  void _sign(
    Canvas canvas,
    double s,
    RawWorkState state,
    Color color,
    double drawn,
  ) {
    if (drawn <= 0) return;
    if (state == RawWorkState.needsYou) {
      final text = TextPainter(
        text: TextSpan(
          text: details.questionMark,
          style: sign.copyWith(
            fontSize: s * .68,
            height: 1,
            color: color.withValues(alpha: color.a * drawn),
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      text.paint(canvas, Offset(s - text.width, s - text.height) / 2);
      text.dispose();
      return;
    }
    final path = Path();
    if (state == RawWorkState.done) {
      path
        ..moveTo(s * .29, s * .52)
        ..lineTo(s * .44, s * .66)
        ..lineTo(s * .71, s * .36);
    } else {
      path
        ..moveTo(s * .35, s * .35)
        ..lineTo(s * .65, s * .65)
        ..moveTo(s * .65, s * .35)
        ..lineTo(s * .35, s * .65);
    }
    final pen = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = s * .1
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    for (final stroke in path.computeMetrics()) {
      canvas.drawPath(stroke.extractPath(0, stroke.length * drawn), pen);
    }
  }

  @override
  bool shouldRepaint(_WorkMarkPainter old) => true;
}
