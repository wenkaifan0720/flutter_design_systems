import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'glass.dart';
import 'sizes.dart';
import 'tones.dart';

// The empty ring: a check circle's.
const _ring = Tones(
  Color(0x4D3C3C43),
  Color(0x4DEBEBF5),
  Color(0xB33C3C43),
  Color(0x8CEBEBF5),
);
// A pause: the page's second ink.
const _second = Tones(
  Color(0x993C3C43),
  Color(0x99EBEBF5),
  Color(0xCC3C3C43),
  Color(0xB3EBEBF5),
);
// The system's green and red.
const _green = Tones(
  Color(0xFF34C759),
  Color(0xFF30D158),
  Color(0xFF008932),
  Color(0xFF4AD968),
);
const _red = Tones(
  Color(0xFFFF383C),
  Color(0xFFFF4245),
  Color(0xFFE9152D),
  Color(0xFFE9152D),
);

/// A round mark that says where a piece of work stands: an upload, a build, a step of a plan.
///
/// ```dart
/// GlassListRow(leading: const GlassWorkMark(state: RawWorkState.working), title: const Text('Reading the trail notes'))
/// ```
///
/// An empty ring waits; an arc of the accent going round in it is at work; two bars in it are a pause. A full disc has a sign on it: a
/// question mark in the accent where it needs its reader, a check on green when it is done, an exclamation mark on red when it failed. Each has a
/// shape of its own, so none goes by its colour alone.
///
/// When [state] changes the arc runs round into the whole ring, the disc fills it and its sign is drawn. With Reduce Motion nothing turns and one
/// state fades into the next. It has no glass, being content. A screen reader hears the state in the app's language, or [semanticLabel].
class GlassWorkMark extends StatelessWidget {
  /// A mark for work in [state].
  const GlassWorkMark({
    super.key,
    required this.state,
    this.size,
    this.semanticLabel,
    this.brightness,
  });

  /// Where the work stands.
  final RawWorkState state;

  /// How wide it is at the usual size of text, with which it grows; when null 20, or 16 with a Mac's sizes ([GlassSizes]).
  final double? size;

  /// What a screen reader hears; the state in words when null, and nothing when empty, for a mark beside words that say it.
  final String? semanticLabel;

  /// Light or dark; null follows the platform.
  final Brightness? brightness;

  @override
  Widget build(BuildContext context) {
    final across = MediaQuery.textScalerOf(context)
        .scale(size ?? (GlassSizes.isDesktopOf(context) ? 16 : 20));
    return RawWorkMark(
      state: state,
      semanticLabel: semanticLabel,
      motion: const RawMotion.spring(dampingRatio: 1, stiffness: 158),
      builder: (context, details) => TonesChange(
        brightness: brightness,
        builder: (context, dark, strong) => RepaintBoundary(
          child: CustomPaint(
            size: Size.square(across),
            painter: _MarkPainter(
              details,
              ring: _ring.at(dark, strong),
              bars: _second.at(dark, strong),
              accent: accentTone(context, dark, strong),
              discs: {
                RawWorkState.needsYou: accentUnderWhite(context, dark, strong),
                RawWorkState.done: _green.at(dark, strong),
                RawWorkState.failed: _red.at(dark, strong),
              },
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
      ..add(EnumProperty('state', state))
      ..add(DoubleProperty('size', size, defaultValue: null))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(EnumProperty('brightness', brightness, defaultValue: null));
  }
}

class _MarkPainter extends CustomPainter {
  _MarkPainter(
    this.details, {
    required this.ring,
    required this.bars,
    required this.accent,
    required this.discs,
  }) : super(repaint: details.repaint);

  final RawWorkMarkDetails details;
  final Color ring, bars, accent;
  final Map<RawWorkState, Color> discs;

  static const _white = Color(0xFFFFFFFF);

  double _share(RawWorkState state) => details.shareOf(state).clamp(0.0, 1.0);

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.shortestSide,
        middle = size.center(Offset.zero),
        line = .08 * s,
        way = Rect.fromCircle(center: middle, radius: (s - line) / 2);
    final working = _share(RawWorkState.working),
        paused = _share(RawWorkState.paused),
        full = discs.keys.map(_share).reduce(math.max);
    final pen = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = line
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    if (full < 1) {
      final color = Color.lerp(ring, bars, paused)!;
      canvas.drawOval(
        way,
        pen..color = color.withValues(alpha: color.a * (1 - full)),
      );
    }
    if (working > 0) {
      // A quarter at work, the whole ring by the time the disc is there; thicker than the ring, so that it is told from it without its colour.
      final wide = .12 * s;
      canvas.drawArc(
        Rect.fromCircle(center: middle, radius: (s - wide) / 2),
        (details.turn - .25) * 2 * math.pi,
        (.25 + .75 * full) * 2 * math.pi,
        false,
        pen
          ..strokeWidth = wide
          ..color = accent.withValues(alpha: accent.a * working),
      );
    }
    if (paused > 0) {
      for (final x in const [-.117, .117]) {
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromCenter(
              center: middle + Offset(x * s, 0),
              width: .12 * s,
              height: .4 * s,
            ),
            Radius.circular(.025 * s),
          ),
          Paint()..color = bars.withValues(alpha: bars.a * paused),
        );
      }
    }
    for (final MapEntry(key: state, value: fill) in discs.entries) {
      final share = _share(state);
      if (share <= 0) continue;
      canvas.drawCircle(
        middle,
        s / 2,
        Paint()..color = fill.withValues(alpha: fill.a * share),
      );
      _sign(canvas, s, middle, state, ((share - .35) / .65).clamp(0.0, 1.0));
    }
  }

  // The disc's sign, [drawn] as far as it is there.
  void _sign(
    Canvas canvas,
    double s,
    Offset middle,
    RawWorkState state,
    double drawn,
  ) {
    if (drawn <= 0) return;
    final white = _white.withValues(alpha: drawn);
    final pen = Paint()
      ..color = white
      ..style = PaintingStyle.stroke
      ..strokeWidth = .08 * s
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    if (state == RawWorkState.needsYou) {
      // Arabic's is the other way round.
      final way = details.questionMark == '?' ? s : -s;
      final hook = Path()
        ..moveTo(-.122, -.145)
        ..cubicTo(-.114, -.181, -.074, -.217, -.001, -.217)
        ..cubicTo(.04, -.217, .119, -.202, .119, -.12)
        ..cubicTo(.119, -.056, .029, -.022, .014, .002)
        ..cubicTo(-.003, .028, -.013, .006, -.013, .068);
      final there = Matrix4.translationValues(middle.dx, middle.dy, 0)
        ..scaleByDouble(way, s, 1, 1);
      _draw(canvas, hook.transform(there.storage), drawn, pen);
      canvas.drawCircle(
        middle + Offset(-.016 * way, .205 * s),
        .055 * s,
        Paint()..color = white,
      );
      return;
    }
    if (state == RawWorkState.failed) {
      canvas
        ..drawLine(
          middle + Offset(0, -.226 * s),
          middle + Offset(0, (-.226 + .284 * drawn) * s),
          pen,
        )
        ..drawCircle(
          middle + Offset(0, .2 * s),
          .055 * s,
          Paint()..color = white,
        );
      return;
    }
    // The check of a check circle, drawn the same way round in either reading direction.
    final check = Path()
      ..moveTo(middle.dx - .197 * s, middle.dy + .04 * s)
      ..lineTo(middle.dx - .052 * s, middle.dy + .2 * s)
      ..lineTo(middle.dx + .186 * s, middle.dy - .187 * s);
    _draw(canvas, check, drawn, pen..color = _white);
  }

  // The first part of [sign], [drawn] of its length.
  static void _draw(Canvas canvas, Path sign, double drawn, Paint pen) {
    for (final stroke in sign.computeMetrics()) {
      canvas.drawPath(stroke.extractPath(0, stroke.length * drawn), pen);
    }
  }

  @override
  bool shouldRepaint(_MarkPainter old) => true;
}
