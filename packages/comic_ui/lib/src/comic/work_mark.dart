import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'component_themes.dart';
import 'layout.dart';
import 'parts/landing.dart';
import 'parts/style_guard.dart';
import 'theme.dart';

export 'package:ui_core/ui_core.dart' show RawWorkState;

/// A small icon for the state of a task: waiting, running, paused, done, failed
/// or waiting for the user.
///
/// ```dart
/// const ComicWorkMark(state: RawWorkState.working)
/// ```
class ComicWorkMark extends StatelessWidget {
  /// A mark for [state].
  const ComicWorkMark({
    super.key,
    required this.state,
    this.size = 20,
    this.semanticLabel,
    this.style,
  });

  /// Whether the work waits, runs, needs the user, is paused, is done or has
  /// failed.
  final RawWorkState state;

  /// The width and height. It grows with the user's text size.
  final double size;

  /// The name for a screen reader; the state in the app's language when null.
  /// Use an empty one when a text beside it says the same.
  final String? semanticLabel;

  /// Its style, over [ComicComponentThemes.workMarkStyle].
  ///
  /// Uses only `backgroundColor`, `foregroundColor`, `sideColor`, `side` and
  /// `motion`.
  final ComicStyle? style;

  @override
  Widget build(BuildContext context) {
    final t = ComicTheme.of(context);
    final c = t.colors;
    final look = comicStyleOf([style, t.components.workMarkStyle], const {});
    final side = MediaQuery.textScalerOf(context).scale(size);
    return RawWorkMark(
      state: state,
      semanticLabel: semanticLabel,
      motion:
          style?.motion ??
          t.components.workMarkStyle.motion ??
          RawMotion.timed(duration: t.motion.state, curve: Curves.linear),
      turnTime: t.motion.spinner,
      builder: (context, details) => comicOwnSize(
        width: side,
        height: side,
        child: CustomPaint(
          painter: _MarkInk(
            details,
            colors: c,
            fill: look.backgroundColor ?? c.card,
            ink: look.foregroundColor,
            line: look.side?.color ?? look.sideColor ?? c.darkModeLine,
            weight: look.side?.width ?? t.borderWidth(1.75),
            sign: t.type.title,
            curve: t.motion.enter,
            still: rawReduceMotionOf(context),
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
        DiagnosticsProperty<ComicStyle>('style', style, defaultValue: null),
      );
  }
}

class _MarkInk extends CustomPainter {
  _MarkInk(
    this.details, {
    required this.colors,
    required this.fill,
    required this.ink,
    required this.line,
    required this.weight,
    required this.sign,
    required this.curve,
    required this.still,
  }) : super(repaint: details.repaint);

  final RawWorkMarkDetails details;
  final ComicColors colors;
  final Color fill;
  final Color? ink;
  final Color line;
  final double weight;
  final TextStyle sign;
  final Curve curve;
  final bool still;

  @override
  void paint(Canvas canvas, Size size) {
    final side = size.shortestSide;
    canvas.translate(size.width / 2, size.height / 2);
    if (still) {
      // The marks change into each other in their place.
      for (final state in RawWorkState.values) {
        final share = details.shareOf(state).clamp(0.0, 1.0);
        if (share <= 0) continue;
        canvas.saveLayer(
          Rect.fromCircle(center: Offset.zero, radius: side),
          Paint()..color = Color.fromRGBO(0, 0, 0, share),
        );
        _mark(canvas, side, state);
        canvas.restore();
      }
      return;
    }
    final there = details.shareOf(details.state).clamp(0.0, 1.0);
    canvas
      ..save()
      ..scale(comicLandingScale(curve.transform(there), Size.square(side)));
    _mark(canvas, side, details.state);
    canvas.restore();
  }

  void _mark(Canvas canvas, double side, RawWorkState state) {
    final r = side / 2 - weight / 2;
    final round = Path()
      ..addOval(Rect.fromCircle(center: Offset.zero, radius: r));
    final tones = colors.tones;
    final (Path shape, Color ground) = switch (state) {
      RawWorkState.waiting || RawWorkState.paused => (round, fill),
      RawWorkState.working => (_burst(r), colors.track),
      RawWorkState.needsYou => (_balloon(r), colors.caption),
      RawWorkState.done => (round, tones.success),
      RawWorkState.failed => (_burst(r), tones.danger),
    };
    canvas.drawPath(shape, Paint()..color = ground);
    if (state == RawWorkState.working) {
      canvas.drawPath(_rays(r), Paint()..color = ink ?? colors.primaryText);
    }
    canvas.drawPath(
      shape,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = weight
        ..strokeJoin = StrokeJoin.round
        ..color = line,
    );
    final mark = Paint()..color = ink ?? colors.text;
    switch (state) {
      case RawWorkState.waiting:
        for (final x in const [-.42, 0.0, .42]) {
          canvas.drawCircle(Offset(r * x, 0), r * .13, mark);
        }
      case RawWorkState.paused:
        for (final x in const [-.28, .28]) {
          canvas.drawRect(
            Rect.fromCenter(
              center: Offset(r * x, 0),
              width: r * .28,
              height: r * .9,
            ),
            mark,
          );
        }
      case RawWorkState.needsYou:
        final text = TextPainter(
          text: TextSpan(
            text: details.questionMark,
            style: sign.copyWith(
              fontSize: side * .62,
              height: 1,
              letterSpacing: 0,
              fontWeight: FontWeight.w800,
              color: colors.onCaption,
            ),
          ),
          textDirection: TextDirection.ltr,
        )..layout();
        text.paint(canvas, Offset(-text.width / 2, -text.height / 2 - r * .14));
        text.dispose();
      case RawWorkState.done:
        _stroke(canvas, r, colors.card, const [
          [Offset(-.42, .04), Offset(-.1, .36), Offset(.44, -.32)],
        ]);
      case RawWorkState.failed:
        _stroke(canvas, r, colors.card, const [
          [Offset(-.26, -.26), Offset(.26, .26)],
          [Offset(.26, -.26), Offset(-.26, .26)],
        ]);
      case RawWorkState.working:
        break;
    }
  }

  static Offset _at(double angle, double radius) =>
      Offset(math.cos(angle), math.sin(angle)) * radius;

  // The star of the circular progress indicator: twelve rays round a head.
  static Path _burst(double r) => Path()
    ..addPolygon([
      for (var i = 0; i < 12; i++) ...[
        _at(i * math.pi / 6 - math.pi / 2, r),
        _at((i + .5) * math.pi / 6 - math.pi / 2, r * .7),
      ],
    ], true);

  // The three rays lit now.
  Path _rays(double r) {
    final first = (details.turn * 12).floor();
    final rays = Path();
    for (var i = first; i < first + 3; i++) {
      final angle = i * math.pi / 6 - math.pi / 2;
      rays.addPolygon([
        Offset.zero,
        _at(angle - math.pi / 12, r * .7),
        _at(angle, r),
        _at(angle + math.pi / 12, r * .7),
      ], true);
    }
    return rays;
  }

  // A speech balloon, its tail at the foot.
  static Path _balloon(double r) => Path()
    ..moveTo(-r, -r * .92)
    ..lineTo(r, -r * .92)
    ..lineTo(r, r * .5)
    ..lineTo(r * .05, r * .5)
    ..lineTo(-r * .5, r)
    ..lineTo(-r * .4, r * .5)
    ..lineTo(-r, r * .5)
    ..close();

  void _stroke(
    Canvas canvas,
    double r,
    Color color,
    List<List<Offset>> strokes,
  ) {
    final path = Path();
    for (final points in strokes) {
      path.addPolygon([for (final p in points) p * r], false);
    }
    canvas.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = r * .26
        ..color = color,
    );
  }

  @override
  bool shouldRepaint(_MarkInk old) => true;
}
