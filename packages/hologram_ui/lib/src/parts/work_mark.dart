import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../theme/theme.dart';
import 'common.dart';
import 'light_paint.dart';

export 'package:ui_core/ui_core.dart' show RawWorkState;

/// A small mark for the state of some work, such as an upload or a step of a
/// plan.
///
/// It shows waiting, working, paused, a question for the user, done or failed.
/// With Reduce Motion nothing turns. A screen reader says the state, or
/// [semanticLabel]; give an empty one when a text beside it says it already.
///
/// ```dart
/// const HologramWorkMark(state: RawWorkState.working)
/// ```
class HologramWorkMark extends StatelessWidget {
  /// A mark for a [state].
  const HologramWorkMark({
    super.key,
    required this.state,
    this.size = 20,
    this.semanticLabel,
    this.style,
  });

  /// Whether the work waits, runs, needs the user, is paused, is done or has
  /// failed.
  final RawWorkState state;

  /// The width and height with a normal text size. It grows with the text.
  final double size;

  /// What a screen reader says; null says the state in the user's language, and
  /// an empty text nothing.
  final String? semanticLabel;

  /// Its style, over [HologramThemeData.workMarkStyle].
  ///
  /// Uses only `foregroundColor` for waiting, working and paused,
  /// `backgroundColor` for a question, `motion` and effects.
  final RawStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = HologramTheme.of(context);
    final own = hologramOwnEffects(theme, [style, theme.workMarkStyle], build);
    if (own != null) return own;

    final c = theme.colors;
    final layered = RawStyleOf([style, theme.workMarkStyle], const {});
    final ink = layered.foregroundColor ?? c.light;
    final sign = theme.textTheme.label;
    return RawWorkMark(
      state: state,
      semanticLabel: semanticLabel,
      motion: layered.motion ?? theme.motion.travel,
      turnTime: const Duration(milliseconds: 1300),
      builder: (context, details) => SizedBox.square(
        dimension: MediaQuery.textScalerOf(context).scale(size),
        child: AnimatedBuilder(
          animation: details.repaint,
          builder: (context, _) => HologramLightPaint(
            painter: (canvas, rect, pen) => _paintMark(
              canvas,
              rect,
              pen,
              details,
              ink: ink,
              asks: layered.backgroundColor ?? c.light,
              sign: sign,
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
      ..add(EnumProperty<RawWorkState>('state', state))
      ..add(DoubleProperty('size', size, defaultValue: 20.0))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(DiagnosticsProperty<RawStyle>('style', style, defaultValue: null));
  }
}

void _paintMark(
  Canvas canvas,
  Rect rect,
  HologramPen pen,
  RawWorkMarkDetails details, {
  required Color ink,
  required Color asks,
  required TextStyle sign,
}) {
  final s = rect.shortestSide;
  final o = rect.center;
  final r = s * .41;
  final c = pen.theme.colors;
  double share(RawWorkState state) => details.shareOf(state).clamp(0.0, 1.0);
  Offset at(double turn, [double far = 1]) =>
      o + Offset(math.cos(turn), math.sin(turn)) * r * far;
  final ring = Path()..addOval(Rect.fromCircle(center: o, radius: r));
  final waiting = share(RawWorkState.waiting);
  if (waiting > 0) {
    final point = Paint()..color = ink.withValues(alpha: ink.a * waiting);
    for (var i = 0; i < 8; i++) {
      canvas.drawCircle(at(i * math.pi / 4 - math.pi / 2), s * .062, point);
    }
  }
  final working = share(RawWorkState.working);
  if (working > 0) {
    final head = details.turn * 2 * math.pi - math.pi / 4;
    pen.line(canvas, ring, ink, width: s * .05, strength: .3 * working);
    // The trail, fainter the longer ago it was there.
    for (var i = 0; i < 4; i++) {
      final trail = Path()
        ..addArc(
          Rect.fromCircle(center: o, radius: r),
          head - (i + 1) * .42,
          .42,
        );
      pen.line(
        canvas,
        trail,
        ink,
        width: s * (.11 - .015 * i),
        strength: working * (1 - .22 * i),
        cap: StrokeCap.butt,
      );
    }
    canvas.drawCircle(
      at(head),
      s * .13,
      Paint()
        ..color = (pen.theme.isDark ? c.core : ink).withValues(alpha: working),
    );
  }
  final paused = share(RawWorkState.paused);
  if (paused > 0) {
    pen.line(canvas, ring, ink, width: s * .05, strength: .6 * paused);
    for (final x in const [-.11, .11]) {
      canvas.drawLine(
        o + Offset(x, -.15) * s,
        o + Offset(x, .15) * s,
        Paint()
          ..color = ink.withValues(alpha: ink.a * paused)
          ..strokeWidth = s * .1
          ..strokeCap = StrokeCap.round,
      );
    }
  }
  // A lit disc with its sign cut out of the light.
  void disc(RawWorkState state, Color light, void Function(Paint cut) draw) {
    final by = share(state);
    if (by <= 0) return;
    pen.line(canvas, ring, light, width: s * .06, strength: by);
    canvas
      ..saveLayer(rect.inflate(2), Paint()..color = Color.fromRGBO(0, 0, 0, by))
      ..drawCircle(o, s * .47, Paint()..color = light);
    draw(
      Paint()
        ..blendMode = BlendMode.dstOut
        ..style = PaintingStyle.stroke
        ..strokeWidth = s * .12
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
    canvas.restore();
  }

  disc(RawWorkState.needsYou, asks, (_) {
    final words = TextPainter(
      text: TextSpan(
        text: details.questionMark,
        style: sign.copyWith(
          fontSize: s * .72,
          height: 1,
          letterSpacing: 0,
          fontWeight: FontWeight.w700,
          fontVariations: const [FontVariation.weight(700)],
          foreground: Paint()..blendMode = BlendMode.dstOut,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    words
      ..paint(canvas, o - Offset(words.width / 2, words.height / 2))
      ..dispose();
  });
  disc(
    RawWorkState.done,
    c.success,
    (cut) => canvas.drawPath(
      Path()
        ..moveTo(o.dx - s * .2, o.dy + s * .02)
        ..lineTo(o.dx - s * .05, o.dy + s * .17)
        ..lineTo(o.dx + s * .22, o.dy - s * .15),
      cut,
    ),
  );
  disc(
    RawWorkState.failed,
    c.danger,
    (cut) => canvas
      ..drawLine(o + Offset(-s, -s) * .15, o + Offset(s, s) * .15, cut)
      ..drawLine(o + Offset(s, -s) * .15, o + Offset(-s, s) * .15, cut),
  );
}
