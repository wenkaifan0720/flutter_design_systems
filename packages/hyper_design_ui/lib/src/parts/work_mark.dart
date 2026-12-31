import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'rise.dart';

/// The state of some work, shown by a [HyperWorkMark].
///
/// {@category Feedback}
typedef HyperWorkState = RawWorkState;

/// An icon for the state of some work, such as an upload or a step of a plan.
/// If the state is written beside it, give it an empty [semanticLabel].
///
/// ```dart
/// const HyperWorkMark(state: HyperWorkState.working)
/// ```
///
/// {@category Feedback}
class HyperWorkMark extends StatelessWidget {
  /// The icon for [state].
  const HyperWorkMark({
    super.key,
    required this.state,
    this.size = 20,
    this.semanticLabel,
    this.style,
  });

  /// Whether the work waits, runs, needs the user, is paused, is done or has
  /// failed.
  final HyperWorkState state;

  /// Its size with the normal text size. It grows with the text.
  final double size;

  /// The name for a screen reader; null reads the state, and an empty text
  /// reads nothing.
  final String? semanticLabel;

  /// Its style, over [HyperThemeData.workMarkStyle]: the circle
  /// ([RawStyle.backgroundColor]) and the sign in it
  /// ([RawStyle.foregroundColor]).
  final HyperStyle? style;

  @override
  Widget build(BuildContext context) {
    final part = HyperPart(context, [
      style,
      HyperTheme.of(context).workMarkStyle,
    ], const {});
    final c = part.colors;
    final side = MediaQuery.textScalerOf(context).scale(size);
    return RawWorkMark(
      state: state,
      semanticLabel: semanticLabel,
      motion: part.look.motion ?? hyperChangeMotion,
      builder: (context, details) => CustomPaint(
        size: Size.square(side),
        painter: _SignPainter(
          details,
          accent: part.look.backgroundColor ?? part.accent,
          onAccent: part.look.foregroundColor ?? part.onAccent,
          track: part.ground.fillColor(c),
          ring: c.off,
          quiet: c.inkMuted,
          warning: c.warning,
          danger: c.danger,
          letter: part.theme.textTheme.bodyStrong,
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
        DiagnosticsProperty<HyperStyle>('style', style, defaultValue: null),
      );
  }
}

// The sign of each state, as far as it is there.
class _SignPainter extends CustomPainter {
  _SignPainter(
    this.details, {
    required this.accent,
    required this.onAccent,
    required this.track,
    required this.ring,
    required this.quiet,
    required this.warning,
    required this.danger,
    required this.letter,
  }) : super(repaint: details.repaint);

  final RawWorkMarkDetails details;
  final Color accent, onAccent, track, ring, quiet, warning, danger;
  final TextStyle letter;

  // The new sign begins when the old one has all but gone.
  double _share(RawWorkState state) =>
      ((details.shareOf(state) - 0.35) / 0.65).clamp(0.0, 1.0);

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.shortestSide;
    canvas
      ..save()
      ..translate((size.width - s) / 2, (size.height - s) / 2);
    Offset at(double x, double y) => Offset(s * x, s * y);
    Color seen(Color color, double share) =>
        color.withValues(alpha: color.a * math.min(1, share * 2));
    Paint pen(Color color, double share, [double width = 0.095]) => Paint()
      ..color = seen(color, share)
      ..style = PaintingStyle.stroke
      ..strokeWidth = s * width
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    // A disc grows a little as it comes.
    void disc(Color color, double share) => canvas.drawCircle(
      at(0.5, 0.5),
      s * (0.4 + 0.1 * share),
      Paint()..color = seen(color, share),
    );
    const thick = 0.135;
    final round = Rect.fromCircle(
      center: at(0.5, 0.5),
      radius: s * (0.5 - thick / 2),
    );

    final waiting = _share(RawWorkState.waiting);
    if (waiting > 0) canvas.drawOval(round, pen(ring, waiting, thick));
    final working = _share(RawWorkState.working);
    if (working > 0) {
      canvas
        ..drawOval(round, pen(track, working, thick))
        ..drawArc(
          round,
          (details.turn - 0.25) * 2 * math.pi,
          0.6 * math.pi,
          false,
          pen(accent, working, thick),
        );
    }
    final paused = _share(RawWorkState.paused);
    if (paused > 0) {
      disc(track, paused);
      for (final x in const [0.4, 0.6]) {
        canvas.drawLine(
          at(x, 0.5 - 0.15 * paused),
          at(x, 0.5 + 0.15 * paused),
          pen(quiet, paused),
        );
      }
    }
    final done = _share(RawWorkState.done);
    if (done > 0) {
      disc(accent, done);
      _draw(
        canvas,
        Path()
          ..moveTo(s * 0.29, s * 0.52)
          ..lineTo(s * 0.44, s * 0.66)
          ..lineTo(s * 0.71, s * 0.36),
        done,
        pen(onAccent, done),
      );
    }
    final failed = _share(RawWorkState.failed);
    if (failed > 0) {
      disc(danger, failed);
      _draw(
        canvas,
        Path()
          ..moveTo(s * 0.35, s * 0.35)
          ..lineTo(s * 0.65, s * 0.65)
          ..moveTo(s * 0.65, s * 0.35)
          ..lineTo(s * 0.35, s * 0.65),
        failed,
        pen(hyperOn(danger), failed),
      );
    }
    final needs = _share(RawWorkState.needsYou);
    if (needs > 0) {
      disc(warning, needs);
      final sign = TextPainter(
        text: TextSpan(
          text: details.questionMark,
          style: letter.copyWith(
            fontSize: s * 0.68,
            height: 1,
            fontVariations: const [FontVariation.weight(640)],
            color: seen(hyperOn(warning), needs),
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      sign
        ..paint(canvas, Offset(s - sign.width, s - sign.height) / 2)
        ..dispose();
    }
    canvas.restore();
  }

  static void _draw(Canvas canvas, Path path, double share, Paint pen) {
    for (final line in path.computeMetrics()) {
      canvas.drawPath(line.extractPath(0, line.length * share), pen);
    }
  }

  @override
  bool shouldRepaint(_SignPainter old) =>
      old.details != details ||
      old.accent != accent ||
      old.onAccent != onAccent ||
      old.track != track ||
      old.ring != ring ||
      old.quiet != quiet ||
      old.warning != warning ||
      old.danger != danger ||
      old.letter != letter;
}
