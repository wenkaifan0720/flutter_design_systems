import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../light/face.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'rise.dart';

/// The state of some work, shown by an [AuroraWorkMark].
///
/// {@category Feedback}
typedef AuroraWorkState = RawWorkState;

/// An icon for the state of some work, such as an upload or a step of a plan.
/// If the state is written beside it, give it an empty [semanticLabel].
///
/// ```dart
/// const AuroraWorkMark(state: AuroraWorkState.working)
/// ```
///
/// {@category Feedback}
class AuroraWorkMark extends StatelessWidget {
  /// The icon for [state].
  const AuroraWorkMark({
    super.key,
    required this.state,
    this.size = 20,
    this.semanticLabel,
    this.style,
  });

  /// Whether the work waits, runs, needs the user, is paused, is done or has
  /// failed.
  final AuroraWorkState state;

  /// Its size with the normal text size. It grows with the text.
  final double size;

  /// The name for a screen reader; null reads the state, and an empty text
  /// reads nothing.
  final String? semanticLabel;

  /// Its style, over [AuroraThemeData.workMarkStyle]: the circle
  /// ([RawStyle.backgroundColor]), the sign in it ([RawStyle.foregroundColor])
  /// and the light ([RawStyle.slots]).
  final AuroraStyle? style;

  @override
  Widget build(BuildContext context) {
    final part = AuroraPart(context, [
      style,
      AuroraTheme.of(context).workMarkStyle,
    ], const {});
    final c = part.colors;
    final side = MediaQuery.textScalerOf(context).scale(size);
    final face = switch (state) {
      RawWorkState.waiting || RawWorkState.paused => AuroraFace(
        fill: c.well,
        hairline: 0.26,
        radius: side / 2,
      ),
      RawWorkState.working || RawWorkState.done => AuroraFace(
        fill: c.raised,
        hairline: 0.16,
        radius: side / 2,
      ),
      RawWorkState.needsYou => AuroraFace(
        fill: c.ink,
        hairline: 0,
        radius: side / 2,
      ),
      RawWorkState.failed => AuroraFace(
        fill: c.raised,
        radius: side / 2,
        edge: c.danger,
      ),
    };
    return RawWorkMark(
      state: state,
      semanticLabel: semanticLabel,
      motion: part.look.motion ?? auroraChangeMotion,
      builder: (context, details) => part.surface(
        state == RawWorkState.needsYou
            ? face.copyWith(fill: part.look.foregroundColor)
            : face,
        busy: state == RawWorkState.working,
        child: CustomPaint(
          size: Size.square(side),
          painter: _SignPainter(
            details,
            ink: part.ink(c.ink),
            quiet: part.ink(c.inkMuted),
            onDisc: part.look.backgroundColor ?? c.onInk,
            danger: c.danger,
            letter: part.theme.textTheme.bodyStrong,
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
      ..add(
        DiagnosticsProperty<AuroraStyle>('style', style, defaultValue: null),
      );
  }
}

// The sign of each state, as far as it is there.
class _SignPainter extends CustomPainter {
  _SignPainter(
    this.details, {
    required this.ink,
    required this.quiet,
    required this.onDisc,
    required this.danger,
    required this.letter,
  }) : super(repaint: details.repaint);

  final RawWorkMarkDetails details;
  final Color ink;
  final Color quiet;
  final Color onDisc;
  final Color danger;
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
    Paint pen(Color color, double share) => Paint()
      ..color = color.withValues(alpha: color.a * math.min(1, share * 2))
      ..style = PaintingStyle.stroke
      ..strokeWidth = s * 0.1
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final working = _share(RawWorkState.working);
    if (working > 0) {
      canvas.drawCircle(
        at(0.5, 0.5),
        s * 0.15 * working,
        Paint()..color = ink.withValues(alpha: ink.a * working),
      );
    }
    final paused = _share(RawWorkState.paused);
    if (paused > 0) {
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
      _draw(
        canvas,
        Path()
          ..moveTo(s * 0.31, s * 0.52)
          ..lineTo(s * 0.445, s * 0.65)
          ..lineTo(s * 0.69, s * 0.37),
        done,
        pen(ink, done),
      );
    }
    final failed = _share(RawWorkState.failed);
    if (failed > 0) {
      _draw(
        canvas,
        Path()
          ..moveTo(s * 0.36, s * 0.36)
          ..lineTo(s * 0.64, s * 0.64)
          ..moveTo(s * 0.64, s * 0.36)
          ..lineTo(s * 0.36, s * 0.64),
        failed,
        pen(danger, failed),
      );
    }
    final needs = _share(RawWorkState.needsYou);
    if (needs > 0) {
      final sign = TextPainter(
        text: TextSpan(
          text: details.questionMark,
          style: letter.copyWith(
            fontSize: s * 0.66,
            height: 1,
            color: onDisc.withValues(alpha: onDisc.a * needs),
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
      old.ink != ink ||
      old.quiet != quiet ||
      old.onDisc != onDisc ||
      old.danger != danger ||
      old.letter != letter;
}
