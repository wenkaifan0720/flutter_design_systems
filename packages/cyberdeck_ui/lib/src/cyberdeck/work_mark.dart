import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'cut.dart';
import 'scan.dart';
import 'theme.dart';

export 'package:ui_core/ui_core.dart' show RawWorkState;

/// Shows how a piece of work is going, such as an upload or a build: waiting,
/// running, paused, done, failed, or in need of an answer.
///
/// A screen reader reads the state. Beside a text that says the same, give an
/// empty [semanticLabel].
///
/// ```dart
/// const CyberdeckWorkMark(state: RawWorkState.working)
/// ```
class CyberdeckWorkMark extends StatelessWidget {
  /// A mark for [state].
  const CyberdeckWorkMark({
    super.key,
    required this.state,
    this.size = 20,
    this.semanticLabel,
    this.style,
  });

  /// Whether the work waits, runs, needs the user, is paused, is done or has
  /// failed.
  final RawWorkState state;

  /// Its width with the normal text size.
  final double size;

  /// The name for a screen reader; null reads the state, and an empty one
  /// nothing.
  final String? semanticLabel;

  /// Its style, over [CyberdeckThemeData.workMarkStyle]: `backgroundColor` is
  /// for work that needs an answer, `foregroundColor` for the other marks, and
  /// `sideColor` for the frame. Uses only `backgroundColor`, `foregroundColor`,
  /// `sideColor`, `side` and `motion`.
  final CyberdeckStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = CyberdeckTheme.of(context);
    final c = theme.colors;
    final layered = RawStyleOf([style, theme.workMarkStyle], const {});
    final lit = c.brightness == Brightness.dark ? c.fill : c.fillEdge;
    return RawWorkMark(
      state: state,
      semanticLabel: semanticLabel,
      motion:
          style?.motion ?? theme.workMarkStyle?.motion ?? theme.motion.travel,
      turnTime: const Duration(milliseconds: 960),
      builder: (context, details) => CustomPaint(
        size: Size.square(MediaQuery.textScalerOf(context).scale(size)),
        painter: _WorkMarkPainter(
          details,
          theme: theme,
          block: layered.backgroundColor ?? c.fill,
          ink: layered.foregroundColor ?? c.textMuted,
          lit: layered.foregroundColor ?? lit,
          edge: layered.side?.color ?? layered.sideColor ?? c.edge,
          track: layered.side?.color ?? layered.sideColor ?? c.rule,
          width: layered.side?.width ?? theme.stroke,
          still: rawReduceMotionOf(context),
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
        DiagnosticsProperty<CyberdeckStyle>('style', style, defaultValue: null),
      );
  }
}

class _WorkMarkPainter extends CustomPainter {
  _WorkMarkPainter(
    this.details, {
    required this.theme,
    required this.block,
    required this.ink,
    required this.lit,
    required this.edge,
    required this.track,
    required this.width,
    required this.still,
  }) : super(repaint: details.repaint);

  final RawWorkMarkDetails details;
  final CyberdeckThemeData theme;
  final Color block;
  final Color ink;
  final Color lit;
  final Color edge;
  final Color track;
  final double width;
  final bool still;

  @override
  void paint(Canvas canvas, Size size) {
    final side = size.shortestSide;
    final box = Rect.fromCenter(
      center: size.center(Offset.zero),
      width: side,
      height: side,
    );
    for (final state in RawWorkState.values) {
      final share = details.shareOf(state).clamp(0.0, 1.0);
      if (share <= 0) continue;
      if (still) {
        canvas.saveLayer(box, Paint()..color = Color.fromRGBO(0, 0, 0, share));
      } else {
        canvas
          ..save()
          ..clipPath(cyberdeckScanLines(box, share * 2 - 1, pitch: side / 6));
      }
      _mark(canvas, box, state);
      canvas.restore();
    }
  }

  void _mark(Canvas canvas, Rect box, RawWorkState state) {
    if (state == RawWorkState.working) return _ticks(canvas, box);
    final c = theme.colors;
    final side = box.width;
    final Color? fill = switch (state) {
      RawWorkState.needsYou => block,
      RawWorkState.done => c.success,
      RawWorkState.failed => c.danger,
      _ => null,
    };
    final stroke = math.max(width, side / 14);
    final frame = CyberdeckCutBorder(
      borderRadius: BorderRadius.circular(
        cyberdeckScaledCut(theme, RawCorner.small, side * .27),
      ),
    ).getOuterPath(box.deflate(stroke / 2));
    if (fill != null) canvas.drawPath(frame, Paint()..color = fill);
    canvas.drawPath(
      frame,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke
        ..color = switch (state) {
          RawWorkState.needsYou => c.fillEdge,
          _ => fill ?? edge,
        },
    );
    final Color sign = switch (state) {
      RawWorkState.needsYou => c.onFill,
      RawWorkState.done => c.background,
      RawWorkState.failed => c.onDanger,
      _ => ink,
    };
    canvas
      ..save()
      ..translate(box.left, box.top);
    if (state == RawWorkState.needsYou) {
      final text = TextPainter(
        text: TextSpan(
          text: details.questionMark,
          style: theme.textTheme.label.copyWith(
            fontSize: side * .72,
            height: 1,
            letterSpacing: 0,
            color: sign,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      text.paint(
        canvas,
        Offset((side - text.width) / 2, (side - text.height) / 2),
      );
      text.dispose();
    } else {
      final strokes = switch (state) {
        RawWorkState.waiting => const [
          [Offset(.32, .5), Offset(.68, .5)],
        ],
        RawWorkState.paused => const [
          [Offset(.39, .3), Offset(.39, .7)],
          [Offset(.61, .3), Offset(.61, .7)],
        ],
        RawWorkState.done => const [
          [Offset(.28, .52), Offset(.44, .67), Offset(.73, .35)],
        ],
        _ => const [
          [Offset(.33, .33), Offset(.67, .67)],
          [Offset(.67, .33), Offset(.33, .67)],
        ],
      };
      final path = Path();
      for (final points in strokes) {
        path.addPolygon([for (final p in points) p * side], false);
      }
      canvas.drawPath(
        path,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = side * .12
          ..color = sign,
      );
    }
    canvas.restore();
  }

  // The spinner's ticks, the lit one stepping round with two behind it.
  void _ticks(Canvas canvas, Rect box) {
    final outer = box.width / 2;
    final step = (details.turn * 8).floor() % 8;
    for (var i = 0; i < 8; i++) {
      final behind = (step - i) % 8;
      final way = Offset.fromDirection(i * math.pi / 4 - math.pi / 2);
      canvas.drawLine(
        box.center + way * outer * .5,
        box.center + way * outer,
        Paint()
          ..strokeWidth = math.max(2, box.width * .12)
          ..color = switch (behind) {
            0 => lit,
            1 => Color.lerp(track, lit, .72)!,
            2 => Color.lerp(track, lit, .44)!,
            _ => track,
          },
      );
    }
  }

  @override
  bool shouldRepaint(_WorkMarkPainter old) => true;
}
