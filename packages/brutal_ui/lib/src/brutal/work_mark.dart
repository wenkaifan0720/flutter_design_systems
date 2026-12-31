import 'dart:math' as math;
import 'dart:ui' show PathMetric;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'feedback.dart';
import 'theme.dart';

export 'package:ui_core/ui_core.dart' show RawWorkState;

/// A small mark for the state of some work, such as an upload: an empty square
/// while it waits, a bar that runs round it while it works, two bars for a
/// pause, a tick, a cross, or a question mark when it needs the user.
///
/// When [state] changes, the new mark moves up from the bottom of the square.
/// With Reduce Motion it is there at once. A screen reader reads the state,
/// unless [semanticLabel] is empty.
///
/// ```dart
/// const BrutalWorkMark(state: RawWorkState.working)
/// ```
class BrutalWorkMark extends StatelessWidget {
  /// A mark for this [state].
  const BrutalWorkMark({
    super.key,
    required this.state,
    this.size = 20,
    this.semanticLabel,
    this.style,
  });

  /// Whether the work waits, runs, needs the user, is paused, is done or has
  /// failed.
  final RawWorkState state;

  /// The size at the normal text size. It grows with the user's text size.
  final double size;

  /// What a screen reader reads; null reads the state in the user's language,
  /// and an empty one nothing.
  final String? semanticLabel;

  /// Its style, over [BrutalThemeData.workMarkStyle].
  ///
  /// Uses only `foregroundColor` for the square and what is in it,
  /// `backgroundColor` for the square when the work is done, and `motion`.
  final BrutalStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = BrutalTheme.of(context);
    final c = theme.colors;
    final own = RawStyleOf([style, theme.workMarkStyle], const {});
    final done =
        own.backgroundColor ?? BrutalNotice.fillOf(c, BrutalNoticeTone.success);
    return RawWorkMark(
      state: state,
      semanticLabel: semanticLabel,
      motion:
          style?.motion ?? theme.workMarkStyle?.motion ?? theme.motion.overlay,
      // The spinner's pace.
      turnTime: const Duration(milliseconds: 1100),
      builder: (context, details) => CustomPaint(
        size: Size.square(MediaQuery.textScalerOf(context).scale(size)),
        painter: _WorkMarkPainter(
          details,
          ink: own.foregroundColor ?? theme.ruleColor,
          rule: theme.borderWidth,
          still: rawReduceMotionOf(context),
          blocks: [
            (RawWorkState.needsYou, c.signal, c.onSignal),
            (RawWorkState.done, done, c.onColor(done)),
            (RawWorkState.failed, c.danger, c.onDanger),
          ],
          sign: theme.textTheme.title,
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
        DiagnosticsProperty<BrutalStyle>('style', style, defaultValue: null),
      );
  }
}

class _WorkMarkPainter extends CustomPainter {
  _WorkMarkPainter(
    this.details, {
    required this.ink,
    required this.rule,
    required this.still,
    required this.blocks,
    required this.sign,
  }) : super(repaint: details.repaint);

  final RawWorkMarkDetails details;
  final Color ink;
  final double rule;

  /// Whether the states change without movement.
  final bool still;

  /// The states with a filled square, each with its colour and that of its
  /// mark.
  final List<(RawWorkState, Color, Color)> blocks;

  /// The text style of the question mark.
  final TextStyle sign;

  double _share(RawWorkState state) => details.shareOf(state).clamp(0.0, 1.0);

  @override
  void paint(Canvas canvas, Size size) {
    final side = size.shortestSide;
    canvas
      ..save()
      ..translate((size.width - side) / 2, (size.height - side) / 2);
    final box = Offset.zero & Size.square(side);
    for (final (state, fill, mark) in blocks) {
      final share = _share(state);
      if (share <= 0) continue;
      // The new one pushes up from the foot, the old one out at the top.
      final shown = state == details.state
          ? Rect.fromLTRB(0, side * (1 - share), side, side)
          : Rect.fromLTRB(0, 0, side, side * share);
      if (still) {
        canvas.saveLayer(box, Paint()..color = ink.withValues(alpha: share));
      } else {
        canvas
          ..save()
          ..clipRect(shown);
      }
      canvas.drawRect(box, Paint()..color = fill);
      _sign(canvas, side, state, mark);
      canvas.restore();
    }
    final heavy = side * .15;
    final paused = _share(RawWorkState.paused);
    if (paused > 0) {
      for (final x in const [.37, .63]) {
        canvas.drawRect(
          Rect.fromCenter(
            center: Offset(side * x, side / 2),
            width: heavy,
            height: side * .46 * (still ? 1 : paused),
          ),
          Paint()..color = still ? ink.withValues(alpha: paused) : ink,
        );
      }
    }
    canvas.drawRect(
      box.deflate(rule / 2),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = rule
        ..color = ink,
    );
    final working = _share(RawWorkState.working);
    if (working > 0) _run(canvas, box, working);
    canvas.restore();
  }

  // The spinner's heavy bar, a quarter of the way round long.
  void _run(Canvas canvas, Rect box, double share) {
    final heavy = math.max(rule * 2, box.width / 5);
    final way = (Path()..addRect(box.deflate(heavy / 2)))
        .computeMetrics()
        .first;
    final from = details.turn * way.length;
    final to = from + way.length / 4 * (still ? 1 : share);
    final bar = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = heavy
      ..strokeCap = StrokeCap.square
      ..color = still ? ink.withValues(alpha: share) : ink;
    void run(PathMetric way, double from, double to) =>
        canvas.drawPath(way.extractPath(from, to), bar);
    run(way, from, math.min(to, way.length));
    if (to > way.length) run(way, 0, to - way.length);
  }

  void _sign(Canvas canvas, double s, RawWorkState state, Color color) {
    if (state == RawWorkState.needsYou) {
      final text = TextPainter(
        text: TextSpan(
          text: details.questionMark,
          style: sign.copyWith(
            fontSize: s * .72,
            height: 1,
            letterSpacing: 0,
            color: color,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      text.paint(canvas, Offset((s - text.width) / 2, (s - text.height) / 2));
      text.dispose();
      return;
    }
    final path = Path();
    if (state == RawWorkState.done) {
      path
        ..moveTo(s * .28, s * .52)
        ..lineTo(s * .44, s * .67)
        ..lineTo(s * .73, s * .35);
    } else {
      path
        ..moveTo(s * .32, s * .32)
        ..lineTo(s * .68, s * .68)
        ..moveTo(s * .68, s * .32)
        ..lineTo(s * .32, s * .68);
    }
    canvas.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = s * .13
        ..color = color,
    );
  }

  @override
  bool shouldRepaint(_WorkMarkPainter old) => true;
}
