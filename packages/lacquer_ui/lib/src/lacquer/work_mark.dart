import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'paint.dart';
import 'theme.dart';

export 'package:ui_core/ui_core.dart' show RawWorkState;

/// A small mark for the state of a task: waiting, running, paused, done, failed
/// or waiting for the user.
///
/// Beside a text that says the same, use an empty [semanticLabel].
///
/// ```dart
/// const LacquerWorkMark(state: RawWorkState.working)
/// ```
class LacquerWorkMark extends StatelessWidget {
  /// A mark for [state].
  const LacquerWorkMark({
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

  /// The name for a screen reader; the state in words when null, nothing when
  /// empty.
  final String? semanticLabel;

  /// Its style, over [LacquerThemeData.workMarkStyle].
  ///
  /// Uses only `backgroundColor`, `sideColor` and `motion`.
  final LacquerStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = LacquerTheme.of(context);
    final c = theme.colors;
    final layered = RawStyleOf([style, theme.workMarkStyle], const {});
    return RawWorkMark(
      state: state,
      semanticLabel: semanticLabel,
      motion:
          style?.motion ?? theme.workMarkStyle?.motion ?? theme.motion.panel,
      turnTime: const Duration(milliseconds: 1200),
      builder: (context, details) => CustomPaint(
        size: Size.square(MediaQuery.textScalerOf(context).scale(size)),
        painter: _SealPainter(
          details,
          theme: theme,
          metal: layered.backgroundColor,
          line: layered.sideColor ?? c.lineStrong,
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
        DiagnosticsProperty<LacquerStyle>('style', style, defaultValue: null),
      );
  }
}

class _SealPainter extends CustomPainter {
  _SealPainter(
    this.details, {
    required this.theme,
    required this.metal,
    required this.line,
  }) : super(repaint: details.repaint);

  final RawWorkMarkDetails details;
  final LacquerThemeData theme;
  final Color? metal;
  final Color line;

  static const int _rays = 12;

  @override
  void paint(Canvas canvas, Size size) {
    final c = theme.colors;
    final s = size.shortestSide;
    final weight = math.max(1.25, s * .07);
    canvas
      ..save()
      ..translate((size.width - s) / 2, (size.height - s) / 2);
    double share(RawWorkState state) => details.shareOf(state).clamp(0.0, 1.0);
    Color at(Color color, double by) => color.withValues(alpha: color.a * by);
    final centre = Offset(s / 2, s / 2);
    final rect = (Offset.zero & Size.square(s)).deflate(s * .04 + weight / 2);
    final plate = lacquerCutPath(
      rect,
      // Under Lacquer's own scale its cuts shrink as a card's do.
      BorderRadius.circular(
        s *
            .24 *
            math.min(
              1,
              theme.shapeScheme.corners.medium /
                  LacquerThemeData.defaultShapeScheme.corners.medium,
            ),
      ),
      // Two corners cut square at a quarter of so small a plate leave a cross:
      // with that ornament the seal keeps the stepped cut.
      step: theme.ornament.step == LacquerStep.notch
          ? LacquerStep.setback
          : theme.ornament.step,
    );
    final pen = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = weight;
    void outline(Color color, double by) {
      if (by > 0) canvas.drawPath(plate, pen..color = at(color, by));
    }

    // A full plate that opens from its middle.
    void full(double by, Color fill, {required bool brass}) {
      if (by <= 0) return;
      canvas
        ..save()
        ..clipRect(Rect.fromCenter(center: centre, width: s * by, height: s));
      final whole = plate.shift(Offset.zero);
      if (brass) {
        lacquerPaintBrass(canvas, whole, c);
      } else {
        canvas.drawPath(whole, Paint()..color = fill);
      }
      canvas
        ..drawPath(plate, pen..color = brass ? c.metalDark : fill)
        ..restore();
    }

    final waiting = share(RawWorkState.waiting);
    final working = share(RawWorkState.working);
    final paused = share(RawWorkState.paused);
    final asking = share(RawWorkState.needsYou);
    final finished = share(RawWorkState.done);
    final broken = share(RawWorkState.failed);

    outline(line, waiting);
    outline(line, paused);
    outline(c.danger, broken);
    if (waiting > 0) {
      canvas.drawPath(
        lacquerLozengePath(centre, Size.square(s * .3)),
        Paint()..color = at(line, waiting),
      );
    }
    if (working > 0) {
      final lit = details.turn * _rays;
      final ray = Paint()..strokeWidth = math.max(1.4, s * .085);
      for (var i = 0; i < _rays; i++) {
        final behind = ((lit - i) % _rays) / _rays;
        final a = 2 * math.pi * i / _rays - math.pi / 2;
        final way = Offset(math.cos(a), math.sin(a));
        canvas.drawLine(
          centre + way * (s * .25),
          centre + way * (s * .47),
          ray
            ..color = at(
              metal ?? c.accent,
              working * (.18 + .82 * (1 - behind)),
            ),
        );
      }
    }
    if (paused > 0) {
      final bar = Paint()..color = at(line, paused);
      for (final x in const [.385, .615]) {
        canvas.drawRect(
          Rect.fromCenter(
            center: Offset(s * x, s / 2),
            width: s * .11,
            height: s * .36,
          ),
          bar,
        );
      }
    }
    full(asking, c.lacquer, brass: false);
    if (asking > .5) {
      final words = TextPainter(
        text: TextSpan(
          text: details.questionMark,
          style: theme.textTheme.label.copyWith(
            fontSize: s * .72,
            height: 1,
            letterSpacing: 0,
            fontWeight: FontWeight.w600,
            color: at(c.onLacquer, 2 * asking - 1),
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      words.paint(canvas, centre - Offset(words.width / 2, words.height / 2));
      words.dispose();
    }
    full(finished, metal ?? c.metal, brass: metal == null);
    final sign = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = s * .115
      ..strokeCap = StrokeCap.butt
      ..strokeJoin = StrokeJoin.miter;
    if (finished > .5) {
      canvas.drawPath(
        Path()
          ..moveTo(s * .25, s * .51)
          ..lineTo(s * .43, s * .68)
          ..lineTo(s * .76, s * .32),
        sign
          ..color = at(
            metal == null
                ? c.onMetal
                : RawPalette.mostReadable([c.onMetal, c.text], on: [metal!]),
            2 * finished - 1,
          ),
      );
    }
    if (broken > 0) {
      sign.color = at(c.danger, broken);
      canvas
        ..drawLine(Offset(s * .32, s * .32), Offset(s * .68, s * .68), sign)
        ..drawLine(Offset(s * .68, s * .32), Offset(s * .32, s * .68), sign);
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_SealPainter old) => true;
}
