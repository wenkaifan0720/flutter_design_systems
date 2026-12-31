import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../material/dressed.dart';
import '../material/metal.dart';
import '../material/paint.dart';
import '../theme/effects.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'status.dart';

export 'package:ui_core/ui_core.dart' show RawWorkState;

/// A mark that shows the state of some work, as an upload or a step of a plan:
/// waiting, working, paused, needing an answer, done or failed.
///
/// With Reduce Motion it doesn't turn. A screen reader reads the state. Give an
/// empty [semanticLabel] when a text beside it already says it.
///
/// ```dart
/// const StreamlineWorkMark(state: RawWorkState.working)
/// ```
class StreamlineWorkMark extends StatelessWidget {
  /// A mark for [state].
  const StreamlineWorkMark({
    super.key,
    required this.state,
    this.size = 20,
    this.semanticLabel,
    this.style,
  });

  /// Whether the work waits, runs, needs the user, is paused, is done or has
  /// failed.
  final RawWorkState state;

  /// The width and height at the normal text size; it grows with the text.
  final double size;

  /// The name for a screen reader; null says the state in the user's language,
  /// and an empty one nothing.
  final String? semanticLabel;

  /// Its style, over [StreamlineThemeData.workMarkStyle]. Uses
  /// `foregroundColor` for the lines in it, `backgroundColor` for the light
  /// that asks for an answer, `motion` and its effects
  /// ([StreamlineFinishStyle.asStyle], [StreamlineEffects.asStyle]).
  final StreamlineStyle? style;

  @override
  Widget build(BuildContext context) => dressed(context, [
    style,
    StreamlineTheme.of(context).workMarkStyle,
  ], _build);

  Widget _build(BuildContext context) {
    final m = Metal.of(context);
    final theme = m.theme;
    final layered = RawStyleOf([style, theme.workMarkStyle], const {});
    return RawWorkMark(
      state: state,
      semanticLabel: semanticLabel,
      motion:
          layered.motion ??
          RawMotion.timed(
            duration: theme.motion.release,
            curve: Curves.easeInOut,
          ),
      turnTime: const Duration(milliseconds: 1400),
      builder: (context, details) => StreamlinePaint(
        size: Size.square(MediaQuery.textScalerOf(context).scale(size)),
        painter: _DialPainter(
          details,
          m,
          ink: layered.foregroundColor ?? m.colors.ink,
          asks: layered.backgroundColor,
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
        DiagnosticsProperty<StreamlineStyle>(
          'style',
          style,
          defaultValue: null,
        ),
      );
  }
}

class _DialPainter extends CustomPainter {
  _DialPainter(this.details, this.m, {required this.ink, required this.asks})
    : super(repaint: details.repaint);

  final RawWorkMarkDetails details;
  final Metal m;
  final Color ink;
  final Color? asks;

  @override
  void paint(Canvas c, Size size) {
    final o = size.center(Offset.zero);
    final r = size.shortestSide / 2;
    double share(RawWorkState state) => details.shareOf(state).clamp(0.0, 1.0);
    final amber = toneColors(m.colors, StreamlineTone.warning);
    final lamp = asks ?? amber.glass;
    final lit = share(RawWorkState.needsYou) * m.effects.lampGlow;
    if (lit > 0) {
      c.disc(
        o,
        r * 1.7,
        radial(o, r * 1.7, [withA(lamp, .55 * lit), withA(lamp, 0)]),
      );
    }
    final face = m.bezel(
      c,
      stadium(Rect.fromCircle(center: o, radius: r)),
      math.max(1.4, r * .15),
      shadow: .35,
    );
    final inner = face.width / 2;
    c.rrect(face, Ink(m.colors.dial));
    Offset at(double turn, double far) =>
        o + Offset(math.cos(turn), math.sin(turn)) * inner * far;
    Paint line(double wide, double by) => Paint()
      ..color = withA(ink, by)
      ..strokeWidth = inner * wide
      ..strokeCap = StrokeCap.round;
    final waiting = share(RawWorkState.waiting);
    final working = share(RawWorkState.working);
    final marks = math.max(waiting, working * .55);
    if (marks > 0) {
      for (var i = 0; i < 3; i++) {
        final turn = -math.pi / 2 + i * math.pi * 2 / 3;
        c.drawLine(at(turn, .52), at(turn, .78), line(.2, marks));
      }
    }
    if (working > 0) {
      final turn = -math.pi / 6 + details.turn * 2 * math.pi;
      c
        ..drawLine(at(turn, -.26), at(turn, .7), line(.2, working))
        ..drawCircle(o, inner * .2, Paint()..color = withA(ink, working));
    }
    final paused = share(RawWorkState.paused);
    if (paused > 0) {
      for (final x in const [-.24, .24]) {
        c.drawLine(
          o + Offset(x, -.36) * inner,
          o + Offset(x, .36) * inner,
          line(.24, paused),
        );
      }
    }
    // The dial filled with enamel, or lit, its sign on it.
    void full(RawWorkState state, Color glass, void Function(double by) sign) {
      final by = share(state);
      if (by <= 0) return;
      c.rrect(
        face,
        vgrad(face.outerRect, [
          withA(lighten(glass, .14), by),
          withA(glass, by),
          withA(darken(glass, .08), by),
        ]),
      );
      sign(by);
    }

    Paint stroke(Color color, double by) => Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = inner * .26
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..color = withA(color, by);
    full(
      RawWorkState.needsYou,
      lamp,
      (by) => m.label(
        c,
        details.questionMark,
        o,
        m.theme.textTheme.label.copyWith(
          fontSize: inner * 1.65,
          height: 1,
          letterSpacing: 0,
          fontWeight: FontWeight.w600,
          color: withA(
            asks == null
                ? amber.onGlass
                : RawPalette.mostReadable(
                    [amber.onGlass, m.colors.cream],
                    on: [lamp],
                  ),
            by,
          ),
        ),
      ),
    );
    final green = toneColors(m.colors, StreamlineTone.success);
    full(
      RawWorkState.done,
      green.glass,
      (by) => c.drawPath(
        Path()
          ..moveTo(o.dx - inner * .44, o.dy + inner * .04)
          ..lineTo(o.dx - inner * .12, o.dy + inner * .36)
          ..lineTo(o.dx + inner * .46, o.dy - inner * .32),
        stroke(green.onGlass, by),
      ),
    );
    final red = toneColors(m.colors, StreamlineTone.danger);
    full(RawWorkState.failed, red.glass, (by) {
      final d = inner * .34;
      c
        ..drawLine(
          o + Offset(-d, -d),
          o + Offset(d, d),
          stroke(red.onGlass, by),
        )
        ..drawLine(
          o + Offset(d, -d),
          o + Offset(-d, d),
          stroke(red.onGlass, by),
        );
    });
    innerShadowAll(c, face, 1, const Color(0x55000000), dy: .5);
  }

  @override
  bool shouldRepaint(_DialPainter old) => true;
}
