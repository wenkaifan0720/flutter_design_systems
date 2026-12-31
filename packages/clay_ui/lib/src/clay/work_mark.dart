import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'shared/volume.dart';
import 'theme.dart';

export 'package:ui_core/ui_core.dart' show RawWorkState;

/// A small mark for the state of some work, such as an upload or a step of a
/// plan: waiting, working, paused, done, failed or with a question for the
/// user.
///
/// A screen reader reads the state. If a text beside the mark says it already,
/// set [semanticLabel] to an empty text.
///
/// ```dart
/// const ClayWorkMark(state: RawWorkState.working)
/// ```
class ClayWorkMark extends StatelessWidget {
  /// A mark for work in [state].
  const ClayWorkMark({
    super.key,
    required this.state,
    this.size = 20,
    this.semanticLabel,
    this.style,
  });

  /// Whether the work waits, runs, needs the user, is paused, is done or has
  /// failed.
  final RawWorkState state;

  /// The width and height at the normal text size. It grows with the user's
  /// text size.
  final double size;

  /// The name for a screen reader; null says the state in the user's language,
  /// and an empty text says nothing.
  final String? semanticLabel;

  /// The style; it overrides [ClayThemeData.workMarkStyle]. `backgroundColor`
  /// is for the moving dot and the bars, and `sideColor` for the recessed
  /// circle round them. Uses only `backgroundColor`, `sideColor` and `motion`.
  final ClayStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = ClayTheme.of(context);
    final c = theme.colors;
    final own = RawStyleOf([
      style,
      ClayTheme.of(context).workMarkStyle,
    ], const {});
    return RawWorkMark(
      state: state,
      semanticLabel: semanticLabel,
      motion:
          style?.motion ??
          ClayTheme.of(context).workMarkStyle?.motion ??
          theme.motion.panel,
      turnTime: const Duration(milliseconds: 1400),
      builder: (context, details) => CustomPaint(
        size: Size.square(MediaQuery.textScalerOf(context).scale(size)),
        painter: _WorkMarkPainter(
          details,
          colors: c,
          ball: own.backgroundColor ?? c.knob,
          cup: own.sideColor ?? c.track,
          sign: theme.textTheme.label,
          mirrored: Directionality.of(context) == TextDirection.rtl,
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
      ..add(DiagnosticsProperty<ClayStyle>('style', style, defaultValue: null));
  }
}

class _WorkMarkPainter extends CustomPainter {
  _WorkMarkPainter(
    this.details, {
    required this.colors,
    required this.ball,
    required this.cup,
    required this.sign,
    required this.mirrored,
  }) : super(repaint: details.repaint);

  final RawWorkMarkDetails details;
  final ClayColors colors;
  final Color ball;
  final Color cup;

  /// The style of the question mark.
  final TextStyle sign;
  final bool mirrored;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.shortestSide;
    canvas
      ..save()
      ..translate((size.width - s) / 2, (size.height - s) / 2);
    final centre = Offset(s / 2, s / 2);
    final working = details.shareOf(RawWorkState.working);
    final paused = details.shareOf(RawWorkState.paused);
    final ends = [
      (RawWorkState.needsYou, colors.accent),
      (RawWorkState.done, colors.success),
      (RawWorkState.failed, colors.danger),
    ];
    final full = [for (final (state, _) in ends) details.shareOf(state)]
        .reduce(math.max);

    // Dark mode's shade is deep: on pieces this small it would sink them in
    // the cup.
    final depth = colors.brightness == Brightness.dark ? 0.3 : 1.0;

    final well = Path()
      ..addOval(Rect.fromCircle(center: centre, radius: s / 2));
    clayPaintWell(
      canvas,
      well,
      colors: colors,
      side: s,
      color: cup,
      mirrored: mirrored,
    );

    if (paused > 0) {
      for (final x in const [0.38, 0.62]) {
        final peg = Path()
          ..addRRect(
            RRect.fromRectAndRadius(
              Rect.fromCenter(
                center: Offset(s * x, s / 2),
                width: s * 0.15,
                height: s * 0.42 * math.min(paused, 1.1),
              ),
              Radius.circular(s * 0.075),
            ),
          );
        clayPaintVolume(
          canvas,
          peg,
          colors: colors,
          color: ball.withValues(alpha: ball.a * paused.clamp(0.0, 1.0)),
          side: s * 0.15,
          mirrored: mirrored,
          depth: depth,
        );
      }
    }

    final there = working + full;
    if (there > 0) {
      // From the rim to the middle, and from a small ball to the whole cup.
      final angle = details.turn * 2 * math.pi - math.pi / 2;
      final out = s * 0.27 * (working / there).clamp(0.0, 1.0);
      final radius = math.min(s * 0.53, s * (0.2 * working + 0.5 * full));
      var color = ball;
      for (final (state, fill) in ends) {
        final share = details.shareOf(state);
        color = Color.lerp(color, fill, (share / there).clamp(0.0, 1.0))!;
      }
      final body = Path()
        ..addOval(
          Rect.fromCircle(
            center: centre + Offset(math.cos(angle), math.sin(angle)) * out,
            radius: radius,
          ),
        );
      if (full > 0) {
        clayPaintDrop(
          canvas,
          body,
          colors: colors,
          color: color,
          side: radius * 2,
          depth: 0.6 * full.clamp(0.0, 1.0),
        );
      }
      clayPaintVolume(
        canvas,
        body,
        colors: colors,
        color: color,
        side: radius * 2,
        mirrored: mirrored,
        depth: depth + (1 - depth) * full.clamp(0.0, 1.0),
      );
    }
    for (final (state, fill) in ends) {
      _sign(canvas, s, state, colors.onColor(fill), details.shareOf(state));
    }
    canvas.restore();
  }

  // The sign swells with its ball, in the second half of the way.
  void _sign(
    Canvas canvas,
    double s,
    RawWorkState state,
    Color color,
    double share,
  ) {
    final risen = 2 * share - 1;
    if (risen <= 0) return;
    canvas
      ..save()
      ..translate(s / 2, s / 2)
      ..scale(risen);
    if (state == RawWorkState.needsYou) {
      final text = TextPainter(
        text: TextSpan(
          text: details.questionMark,
          style: sign.copyWith(fontSize: s * 0.68, height: 1, color: color),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      text.paint(canvas, Offset(-text.width / 2, -text.height / 2));
      text.dispose();
    } else {
      final path = Path();
      if (state == RawWorkState.done) {
        path
          ..moveTo(s * -0.19, s * 0.02)
          ..lineTo(s * -0.05, s * 0.15)
          ..lineTo(s * 0.2, s * -0.13);
      } else {
        path
          ..moveTo(s * -0.14, s * -0.14)
          ..lineTo(s * 0.14, s * 0.14)
          ..moveTo(s * 0.14, s * -0.14)
          ..lineTo(s * -0.14, s * 0.14);
      }
      canvas.drawPath(
        path,
        Paint()
          ..color = color
          ..style = PaintingStyle.stroke
          ..strokeWidth = s * 0.13
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round,
      );
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_WorkMarkPainter old) => true;
}
