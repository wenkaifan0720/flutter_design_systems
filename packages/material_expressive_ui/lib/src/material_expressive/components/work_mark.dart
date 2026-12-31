import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../color.dart';
import '../component_themes.dart';
import '../internal/tokens/behavior.g.dart';
import '../motion.dart';
import '../parts/change.dart';
import '../parts/part_style.dart';
import '../parts/shape/library.dart';
import '../shape.dart' show ExpressiveMaterialShape;
import '../theme.dart';

export 'package:ui_core/ui_core.dart' show RawWorkState;

/// A small icon for the state of a task: waiting, running, paused, done, failed
/// or waiting for the user.
///
/// When a text beside it says the state, give it an empty [semanticLabel]. For
/// something that loads use an `ExpressiveLoadingIndicator`.
///
/// ```dart
/// const ExpressiveWorkMark(state: RawWorkState.working)
/// ```
class ExpressiveWorkMark extends StatelessWidget {
  /// A mark for [state].
  const ExpressiveWorkMark({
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

  /// Its style, over [ExpressiveThemeData.workMarkTheme].
  ///
  /// Uses only `foregroundColor` and `motion`.
  final ExpressiveComponentThemeData? style;

  @override
  Widget build(BuildContext context) {
    final t = context.expressiveTheme;
    final own = ExpressivePartStyle(t.workMarkTheme, style);
    return RawWorkMark(
      state: state,
      semanticLabel: semanticLabel,
      motion:
          own.layered.motion ??
          expressiveMotionOf(context, ExpressiveMotionKey.defaultSpatial),
      turnTime: _WorkMarkPainter.turnTime,
      builder: (context, details) => CustomPaint(
        size: Size.square(MediaQuery.textScalerOf(context).scale(size)),
        painter: _WorkMarkPainter(
          details,
          colorOf: (state) => own.foreground ?? _colorOf(t.colors, state),
          sign: t.type.titleMediumEmphasized,
        ),
      ),
    );
  }

  static Color _colorOf(ExpressiveColorScheme c, RawWorkState state) =>
      switch (state) {
        RawWorkState.waiting => c.outline,
        RawWorkState.working || RawWorkState.done => c.primary,
        RawWorkState.needsYou => c.tertiary,
        RawWorkState.paused => c.onSurfaceVariant,
        RawWorkState.failed => c.error,
      };

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(EnumProperty<RawWorkState>('state', state))
      ..add(DoubleProperty('size', size, defaultValue: 20.0))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(
        DiagnosticsProperty<ExpressiveComponentThemeData?>(
          'style',
          style,
          defaultValue: null,
        ),
      );
  }
}

// The mark's outline is how far it reaches from its middle in [_steps]
// directions, so any number of shapes can be on their way into each other.
class _WorkMarkPainter extends CustomPainter {
  _WorkMarkPainter(this.details, {required this.colorOf, required this.sign})
    : super(repaint: details.repaint);

  final RawWorkMarkDetails details;
  final Color Function(RawWorkState state) colorOf;

  /// The text style of the question mark.
  final TextStyle sign;

  static const int _steps = 180;

  // The loading indicator's shapes, each held as long as it holds them. It
  // turns a quarter with each, and once and a quarter over them all, which
  // ends where it began.
  static final List<ExpressiveMaterialShape> _atWork = [
    for (final name in ExpressiveLoadingIndicatorBehavior.indeterminateShapes)
      ExpressiveMaterialShape.values.byName(
        name[0].toLowerCase() + name.substring(1),
      ),
  ];
  static final Duration turnTime = Duration(
    milliseconds:
        ExpressiveLoadingIndicatorBehavior.morphInterval.round() *
        _atWork.length,
  );
  static const double _turnsOver = 1.25;

  static ExpressiveMaterialShape _shapeOf(RawWorkState state) =>
      switch (state) {
        RawWorkState.waiting ||
        RawWorkState.working => ExpressiveMaterialShape.circle,
        RawWorkState.needsYou => ExpressiveMaterialShape.flower,
        RawWorkState.paused => ExpressiveMaterialShape.square,
        RawWorkState.done => ExpressiveMaterialShape.cookie9Sided,
        RawWorkState.failed => ExpressiveMaterialShape.burst,
      };

  static final Map<ExpressiveMaterialShape, List<double>> _reaches = {};

  // How far [shape] reaches from its middle, 1 being its box's half side.
  static List<double> _reachOf(ExpressiveMaterialShape shape) =>
      _reaches[shape] ??= _measure(shape);

  static List<double> _measure(ExpressiveMaterialShape shape) {
    final points = <({double angle, double reach})>[];
    for (final c in expressiveLibraryPolygon(shape).cubics) {
      for (var i = 0; i < 16; i++) {
        final t = i / 16, u = 1 - t;
        double at(double a, double b, double d, double e) =>
            u * u * u * a +
            3 * u * u * t * b +
            3 * u * t * t * d +
            t * t * t * e;
        final p =
            Offset(
              at(c.anchor0X, c.control0X, c.control1X, c.anchor1X),
              at(c.anchor0Y, c.control0Y, c.control1Y, c.anchor1Y),
            ) -
            const Offset(0.5, 0.5);
        points.add((angle: p.direction % (2 * math.pi), reach: p.distance * 2));
      }
    }
    points.sort((a, b) => a.angle.compareTo(b.angle));
    var next = 0;
    return [
      for (var k = 0; k < _steps; k++)
        () {
          final angle = k * 2 * math.pi / _steps;
          while (next < points.length && points[next].angle < angle) {
            next++;
          }
          final after = points[next % points.length];
          final before = points[(next - 1) % points.length];
          final span = (after.angle - before.angle) % (2 * math.pi);
          final into = (angle - before.angle) % (2 * math.pi);
          return span == 0
              ? after.reach
              : before.reach + (after.reach - before.reach) * into / span;
        }(),
    ];
  }

  // The working shape now: one on its way into the next, turning.
  double _reachAtWork(int step) {
    final along = details.turn * _atWork.length;
    final index = along.floor() % _atWork.length;
    final into = Curves.easeInOutCubicEmphasized.transform(along - index);
    final turned =
        (index + into) / 4 + details.turn * _turnsOver; // in whole turns
    final at = (step - turned * _steps) % _steps;
    final low = at.floor() % _steps, high = (low + 1) % _steps;
    final here = _reachOf(_atWork[index]);
    final there = _reachOf(_atWork[(index + 1) % _atWork.length]);
    double mixed(int k) => here[k] + (there[k] - here[k]) * into;
    return mixed(low) + (mixed(high) - mixed(low)) * (at - at.floor());
  }

  @override
  void paint(Canvas canvas, Size size) {
    final half = size.shortestSide / 2;
    final shares = {
      for (final state in RawWorkState.values)
        if (details.shareOf(state) case final share when share > 0)
          state: share,
    };
    final whole = shares.values.fold(0.0, (sum, share) => sum + share);
    if (whole == 0) return;

    Color? color;
    var mixed = 0.0;
    for (final MapEntry(key: state, value: share) in shares.entries) {
      mixed += share;
      final own = colorOf(state);
      color = color == null ? own : Color.lerp(color, own, share / mixed);
    }
    final outline = <Offset>[
      for (var k = 0; k < _steps; k++)
        Offset.fromDirection(
          k * 2 * math.pi / _steps,
          half *
              shares.entries.fold(
                0.0,
                (sum, e) =>
                    sum +
                    e.value /
                        whole *
                        (e.key == RawWorkState.working
                            ? _reachAtWork(k)
                            : _reachOf(_shapeOf(e.key))[k]),
              ),
        ),
    ];

    canvas
      ..save()
      ..translate(size.width / 2, size.height / 2)
      ..saveLayer(
        Rect.fromCircle(center: Offset.zero, radius: half * 1.3),
        Paint(),
      )
      ..drawPath(Path()..addPolygon(outline, true), Paint()..color = color!);
    final cut = Paint()..blendMode = BlendMode.clear;
    // Waiting, it is a ring: its middle is open, and fills as work begins.
    final open = (shares[RawWorkState.waiting] ?? 0) / whole;
    if (open > 0) canvas.drawCircle(Offset.zero, half * 0.8 * open, cut);
    for (final MapEntry(key: state, value: share) in shares.entries) {
      if (share <= 0.5) continue;
      canvas
        ..save()
        ..scale(share * 2 - 1);
      _cutSign(canvas, state, half, cut);
      canvas.restore();
    }
    canvas
      ..restore()
      ..restore();
  }

  void _cutSign(Canvas canvas, RawWorkState state, double r, Paint cut) {
    final line = Paint()
      ..blendMode = BlendMode.clear
      ..style = PaintingStyle.stroke
      ..strokeWidth = r * 0.22
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    switch (state) {
      case RawWorkState.waiting || RawWorkState.working:
        break;
      case RawWorkState.paused:
        for (final x in const [-0.24, 0.24]) {
          canvas.drawLine(Offset(x, -0.32) * r, Offset(x, 0.32) * r, line);
        }
      case RawWorkState.done:
        canvas.drawPath(
          Path()
            ..moveTo(-0.38 * r, 0.02 * r)
            ..lineTo(-0.1 * r, 0.29 * r)
            ..lineTo(0.38 * r, -0.26 * r),
          line,
        );
      case RawWorkState.failed:
        const reach = 0.26;
        canvas
          ..drawLine(
            const Offset(-reach, -reach) * r,
            const Offset(reach, reach) * r,
            line,
          )
          ..drawLine(
            const Offset(reach, -reach) * r,
            const Offset(-reach, reach) * r,
            line,
          );
      case RawWorkState.needsYou:
        final text = TextPainter(
          text: TextSpan(
            text: details.questionMark,
            style: TextStyle(
              fontFamily: sign.fontFamily,
              fontFamilyFallback: sign.fontFamilyFallback,
              fontWeight: sign.fontWeight,
              fontVariations: sign.fontVariations,
              fontSize: r * 1.3,
              height: 1,
              leadingDistribution: TextLeadingDistribution.even,
              foreground: Paint()..blendMode = BlendMode.dstOut,
            ),
          ),
          textDirection: TextDirection.ltr,
        )..layout();
        text
          ..paint(canvas, Offset(-text.width / 2, -text.height / 2))
          ..dispose();
    }
  }

  @override
  bool shouldRepaint(_WorkMarkPainter old) => true;
}
