import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'pencil.dart';
import 'theme.dart';

export 'package:ui_core/ui_core.dart' show RawWorkState;

/// A small mark for the state of some work, such as an upload or a step of a plan: waiting, working, paused, done,
/// failed or with a question for the user.
///
/// A screen reader reads the state. If a text beside the mark says it already, set [semanticLabel] to an empty text.
///
/// ```dart
/// const SketchWorkMark(state: RawWorkState.working)
/// ```
///
/// {@category Feedback}
class SketchWorkMark extends StatelessWidget {
  /// A mark for work in [state].
  const SketchWorkMark({
    super.key,
    required this.state,
    this.size = 20,
    this.semanticLabel,
    this.style,
  });

  /// Whether the work waits, runs, needs the user, is paused, is done or has failed.
  final RawWorkState state;

  /// The width and height at the normal text size. It grows with the user's text size.
  final double size;

  /// The name for a screen reader; null says the state in the user's language, and an empty text says nothing.
  final String? semanticLabel;

  /// The style; it overrides [SketchThemeData.workMarkStyle]. `foregroundColor` is for the ring while it works and for
  /// the question mark, and `sideColor` for the ring while it waits.
  ///
  /// Uses only `foregroundColor`, `sideColor` and `motion`.
  final SketchStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = SketchTheme.of(context);
    final c = theme.colors;
    final own = RawStyleOf([style, theme.workMarkStyle], const {});
    return RawWorkMark(
      state: state,
      semanticLabel: semanticLabel,
      motion:
          style?.motion ?? theme.workMarkStyle?.motion ?? theme.motion.panel,
      turnTime: const Duration(milliseconds: 1400),
      builder: (context, details) => CustomPaint(
        size: Size.square(MediaQuery.textScalerOf(context).scale(size)),
        painter: _WorkMarkPainter(
          details,
          ink: own.foregroundColor ?? c.accent,
          onInk: c.onAccent,
          ring: own.sideColor ?? c.textMuted,
          track: c.hairline,
          done: c.success,
          failed: c.danger,
          sign: theme.textTheme.label,
          roughness: theme.effects.line,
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
        DiagnosticsProperty<SketchStyle>('style', style, defaultValue: null),
      );
  }
}

class _WorkMarkPainter extends CustomPainter {
  _WorkMarkPainter(
    this.details, {
    required this.ink,
    required this.onInk,
    required this.ring,
    required this.track,
    required this.done,
    required this.failed,
    required this.sign,
    required this.roughness,
  }) : super(repaint: details.repaint);

  final RawWorkMarkDetails details;
  final Color ink;
  final Color onInk;
  final Color ring;
  final Color track;
  final Color done;
  final Color failed;

  /// The style of the question mark.
  final TextStyle sign;
  final double roughness;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.shortestSide;
    canvas
      ..save()
      ..translate((size.width - s) / 2, (size.height - s) / 2);
    double share(RawWorkState state) => details.shareOf(state).clamp(0.0, 1.0);
    final waiting = share(RawWorkState.waiting);
    final working = share(RawWorkState.working);
    final paused = share(RawWorkState.paused);
    final asking = share(RawWorkState.needsYou);
    final finished = share(RawWorkState.done);
    final broken = share(RawWorkState.failed);

    final width = math.max(1.5, s * 0.085);
    final rect = Rect.fromLTWH(0, 0, s, s).deflate(width / 2 + s * 0.05);
    final loop = SketchPencil.circle(
      0x7370,
      rect,
      wobble: math.min(1.4, 0.06 * rect.width) * roughness,
      overlap: 0,
      start: -math.pi / 2,
    );
    final pen = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..strokeWidth = width;
    Color faded(Color color, double by) =>
        color.withValues(alpha: color.a * by);

    // One ring for four of the states, in each one's colour.
    void round(Color color, double by) {
      if (by > 0) canvas.drawPath(loop, pen..color = faded(color, by));
    }

    round(track, working);
    round(ring, waiting);
    round(ring, paused);
    round(done, finished);

    if (waiting > 0) {
      final dot = Paint()..color = faded(ring, waiting);
      for (final x in const [0.31, 0.5, 0.69]) {
        canvas.drawCircle(Offset(s * x, s / 2), s * 0.062, dot);
      }
    }
    if (working > 0) {
      final metric = loop.computeMetrics().first;
      final from = details.turn * metric.length;
      final to = from + 0.68 * metric.length * working;
      final inked = metric.extractPath(from, math.min(to, metric.length));
      if (to > metric.length) {
        inked.addPath(metric.extractPath(0, to - metric.length), Offset.zero);
      }
      canvas.drawPath(
        inked,
        pen
          ..color = faded(ink, working)
          ..strokeWidth = width * 1.25,
      );
      pen.strokeWidth = width;
    }
    // [strokes] drawn one after another as far as [by].
    void drawn(
      List<(Offset, Offset)> strokes,
      Color color,
      double by,
      double wide,
    ) {
      if (by <= 0) return;
      pen
        ..color = color
        ..strokeWidth = wide;
      final each = 1 / strokes.length;
      for (final (i, (a, b)) in strokes.indexed) {
        final far = ((by - i * each) / each).clamp(0.0, 1.0);
        if (far <= 0) break;
        final path = Path();
        SketchPencil.stroke(
          path,
          SketchRandom(0x776b + 31 * i),
          a * s,
          b * s,
          0.05 * s * roughness,
          0,
        );
        canvas.drawPath(far < 1 ? SketchPencil.drawn(path, far) : path, pen);
      }
      pen.strokeWidth = width;
    }

    drawn(
      const [
        (Offset(.39, .33), Offset(.385, .67)),
        (Offset(.61, .33), Offset(.615, .67)),
      ],
      ring,
      paused,
      s * 0.11,
    );
    if (asking > 0) {
      final disc = Rect.fromCenter(
        center: Offset(s / 2, s / 2),
        width: s * 0.96 * asking,
        height: s * 0.96 * asking,
      );
      canvas.drawPath(
        SketchPencil.disc(
          0x7370,
          disc,
          wobble: math.min(1.2, 0.05 * disc.width) * roughness,
        ),
        Paint()..color = ink,
      );
      final risen = 2 * asking - 1;
      if (risen > 0) {
        final text = TextPainter(
          text: TextSpan(
            text: details.questionMark,
            style: sign.copyWith(fontSize: s * 0.92, height: 1, color: onInk),
          ),
          textDirection: TextDirection.ltr,
        )..layout();
        canvas
          ..save()
          ..translate(s / 2, s / 2)
          ..scale(risen);
        text.paint(canvas, Offset(-text.width / 2, -text.height / 2));
        text.dispose();
        canvas.restore();
      }
    }
    drawn(
      const [
        (Offset(.27, .50), Offset(.46, .70)),
        (Offset(.46, .70), Offset(.98, .08)),
      ],
      done,
      finished,
      s * 0.125,
    );
    drawn(
      const [
        (Offset(.17, .19), Offset(.82, .84)),
        (Offset(.85, .16), Offset(.18, .82)),
        (Offset(.23, .13), Offset(.87, .77)),
        (Offset(.79, .13), Offset(.13, .77)),
      ],
      failed,
      broken,
      s * 0.095,
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(_WorkMarkPainter old) => true;
}
