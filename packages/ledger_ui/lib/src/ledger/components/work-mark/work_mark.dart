import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../../style.dart';
import '../../theme.dart';

export 'package:ui_core/ui_core.dart' show RawWorkState;

/// A small mark that says how far some work is, such as an upload: waiting,
/// going on, paused, done, failed or in need of an answer.
///
/// ```dart
/// const LedgerWorkMark(state: RawWorkState.working)
/// ```
class LedgerWorkMark extends StatelessWidget {
  /// A mark for [state].
  const LedgerWorkMark({
    super.key,
    required this.state,
    this.size = 20,
    this.semanticLabel,
    this.style,
  });

  /// Whether the work waits, runs, needs the user, is paused, is done or has
  /// failed.
  final RawWorkState state;

  /// Its size; it grows with the device's text size.
  final double size;

  /// The name for a screen reader; null reads the [state], and an empty text
  /// makes it skip the mark.
  final String? semanticLabel;

  /// Its style, over [LedgerComponentThemes.workMark]. `foregroundColor` is the
  /// mark's and `sideColor` the ring's behind it.
  ///
  /// Uses only `foregroundColor`, `sideColor` and `motion`.
  final LedgerStyle? style;

  @override
  Widget build(BuildContext context) {
    final t = context.ledgerTheme;
    final own = RawStyleOf([
      style,
      context.ledgerTheme.components.workMark,
    ], const {});
    return RawWorkMark(
      state: state,
      semanticLabel: semanticLabel,
      motion:
          style?.motion ??
          context.ledgerTheme.components.workMark?.motion ??
          context.ledgerTheme.motion.base,
      builder: (context, details) => CustomPaint(
        size: Size.square(MediaQuery.textScalerOf(context).scale(size)),
        painter: _WorkMarkPainter(
          details,
          colorOf: (state) =>
              own.foregroundColor ??
              switch (state) {
                RawWorkState.waiting || RawWorkState.paused => t.textSecondary,
                RawWorkState.working || RawWorkState.needsYou => t.textPrimary,
                RawWorkState.done => t.success,
                RawWorkState.failed => t.danger,
              },
          track: own.sideColor ?? t.border,
          sign: t.label,
          rtl: Directionality.of(context) == TextDirection.rtl,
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
        DiagnosticsProperty<LedgerStyle>('style', style, defaultValue: null),
      );
  }
}

class _WorkMarkPainter extends CustomPainter {
  _WorkMarkPainter(
    this.details, {
    required this.colorOf,
    required this.track,
    required this.sign,
    required this.rtl,
  }) : super(repaint: details.repaint);

  final RawWorkMarkDetails details;
  final Color Function(RawWorkState state) colorOf;
  final Color track;

  /// The text style of the question mark.
  final TextStyle sign;
  final bool rtl;

  @override
  void paint(Canvas canvas, Size size) {
    final r = size.shortestSide / 2;
    canvas
      ..save()
      ..translate(size.width / 2, size.height / 2);
    for (final state in RawWorkState.values) {
      final there = details.shareOf(state).clamp(0.0, 1.0);
      if (there == 0) continue;
      canvas.saveLayer(
        Rect.fromCircle(center: Offset.zero, radius: r + 1),
        Paint()..color = Color.fromRGBO(0, 0, 0, there),
      );
      _paintState(canvas, state, r);
      canvas.restore();
    }
    canvas.restore();
  }

  void _paintState(Canvas canvas, RawWorkState state, double r) {
    final stroke = math.max(1.25, r / 7);
    final color = colorOf(state);
    final ring = Rect.fromCircle(center: Offset.zero, radius: r - stroke / 2);
    final line = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..color = color;
    if (state
        case RawWorkState.waiting ||
            RawWorkState.working ||
            RawWorkState.paused) {
      switch (state) {
        case RawWorkState.waiting:
          // Dots, as down a leader.
          for (var i = 0; i < 12; i++) {
            canvas.drawCircle(
              Offset.fromDirection(i * math.pi / 6, r - stroke * 0.75),
              stroke * 0.75,
              Paint()..color = color,
            );
          }
        case RawWorkState.working:
          final along = rtl ? -1.0 : 1.0;
          canvas
            ..drawOval(
              ring,
              Paint()
                ..style = PaintingStyle.stroke
                ..strokeWidth = stroke
                ..color = track,
            )
            ..drawArc(
              ring,
              (along * details.turn * 2 - 0.5) * math.pi,
              along * 0.5 * math.pi,
              false,
              line,
            );
        default:
          canvas.drawOval(ring, line);
          final bar = Paint()
            ..strokeWidth = r * 0.18
            ..color = color;
          for (final x in const [-0.24, 0.24]) {
            canvas.drawLine(Offset(x, -0.4) * r, Offset(x, 0.4) * r, bar);
          }
      }
      return;
    }
    canvas.drawCircle(Offset.zero, r, Paint()..color = color);
    // The sign is cut out, so it has the colour of what the mark stands on.
    final cut = Paint()
      ..blendMode = BlendMode.clear
      ..style = PaintingStyle.stroke
      ..strokeWidth = r * 0.2;
    switch (state) {
      case RawWorkState.done:
        canvas.drawPath(
          Path()
            ..moveTo(-0.46 * r, 0.02 * r)
            ..lineTo(-0.12 * r, 0.36 * r)
            ..lineTo(0.48 * r, -0.32 * r),
          cut,
        );
      case RawWorkState.failed:
        const reach = 0.36;
        canvas
          ..drawLine(
            const Offset(-reach, -reach) * r,
            const Offset(reach, reach) * r,
            cut,
          )
          ..drawLine(
            const Offset(reach, -reach) * r,
            const Offset(-reach, reach) * r,
            cut,
          );
      default:
        final text = TextPainter(
          text: TextSpan(
            text: details.questionMark,
            style: TextStyle(
              fontFamily: sign.fontFamily,
              fontFamilyFallback: sign.fontFamilyFallback,
              fontWeight: sign.fontWeight,
              fontSize: r * 1.5,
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
