import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'cap.dart';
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
/// const KeycapWorkMark(state: RawWorkState.working)
/// ```
class KeycapWorkMark extends StatelessWidget {
  /// A mark for work in [state].
  const KeycapWorkMark({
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

  /// The style; it overrides [KeycapThemeData.workMarkStyle]. `backgroundColor`
  /// is for the light surface, `foregroundColor` for the signs on it, and
  /// `iconColor` for the light while it is working. Uses only
  /// `backgroundColor`, `foregroundColor`, `iconColor` and `motion`.
  final KeycapStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = KeycapTheme.of(context);
    final c = theme.colors;
    final layered = RawStyleOf([style, theme.workMarkStyle], const {});
    final still = rawReduceMotionOf(context);
    final side = MediaQuery.textScalerOf(context).scale(size);
    final face = layered.backgroundColor;
    // The key of each state.
    final keys = {
      for (final state in RawWorkState.values)
        state: keycapKeyDecoration(
          theme,
          switch (state) {
            RawWorkState.needsYou => KeycapKind.accent,
            RawWorkState.failed => KeycapKind.danger,
            _ => KeycapKind.alpha,
          },
          const {},
          latched: state == RawWorkState.paused,
          backlit: false,
          radius: side * .24,
        ),
    };
    // Among quieter keys what is done is a check without one.
    if (keycapStrengthOf(theme, layered) != KeycapStrength.full) {
      keys[RawWorkState.done] = keys[RawWorkState.done]!.printed();
    }
    if (face != null) {
      for (final state in const [RawWorkState.waiting, RawWorkState.done]) {
        keys[state] = keys[state]!.copyWith(
          top: face,
          wall: Color.lerp(face, c.shadow, .15),
          front: Color.lerp(face, c.shadow, .3),
        );
      }
    }
    final legend = layered.foregroundColor;
    final signs = {
      for (final MapEntry(key: state, value: key) in keys.entries)
        state: switch (state) {
          RawWorkState.done => c.success,
          RawWorkState.waiting => legend ?? key.legend,
          _ => key.legend,
        },
    };
    return RawWorkMark(
      state: state,
      semanticLabel: semanticLabel,
      motion:
          style?.motion ?? theme.workMarkStyle?.motion ?? theme.motion.panel,
      turnTime: const Duration(milliseconds: 1100),
      builder: (context, details) => Center(
        // As an icon, in the middle of a wider place.
        widthFactor: 1,
        heightFactor: 1,
        child: SizedBox.square(
          dimension: side,
          child: ListenableBuilder(
            listenable: details.repaint,
            builder: (context, _) {
              double share(RawWorkState state) =>
                  details.shareOf(state).clamp(0.0, 1.0);
              KeycapCapDecoration? key;
              var there = 0.0, most = 0.0;
              for (final state in RawWorkState.values) {
                final part = share(state);
                most = math.max(most, part);
                if (part <= 0 || state == RawWorkState.working) continue;
                there += part;
                key = key == null
                    ? keys[state]
                    : KeycapCapDecoration.lerp(key, keys[state]!, part / there);
              }
              // It is down when the one legend goes and the next comes.
              final down = still ? 0.0 : 1 - (2 * most - 1).clamp(0.0, 1.0);
              return CustomPaint(
                painter: _TrackPainter(
                  turn: details.turn,
                  share: share(RawWorkState.working),
                  track: c.well,
                  light: layered.iconColor ?? c.accent.top,
                ),
                child: key == null
                    ? null
                    : Opacity(
                        opacity: there.clamp(0, 1),
                        child: KeycapCap(
                          seated: false,
                          decoration: key.copyWith(
                            travel: math.max(key.travel, down),
                          ),
                          walls: keycapWalls(theme, side),
                          child: CustomPaint(
                            painter: _SignPainter(
                              details,
                              signs,
                              theme.textTheme.label,
                            ),
                            child: const SizedBox.expand(),
                          ),
                        ),
                      ),
              );
            },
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
        DiagnosticsProperty<KeycapStyle>('style', style, defaultValue: null),
      );
  }
}

// The spinner's light on its track.
class _TrackPainter extends CustomPainter {
  const _TrackPainter({
    required this.turn,
    required this.share,
    required this.track,
    required this.light,
  });

  final double turn;
  final double share;
  final Color track;
  final Color light;

  @override
  void paint(Canvas canvas, Size size) {
    if (share <= 0) return;
    final stroke = math.max(2.0, size.shortestSide / 8);
    final ring = (Offset.zero & size).deflate(stroke / 2 + size.width * .04);
    Paint seen(Color color) => Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round
      ..color = color.withValues(alpha: color.a * share);
    canvas
      ..drawOval(ring, seen(track))
      ..drawArc(
        ring,
        (turn - .25) * 2 * math.pi,
        .28 * 2 * math.pi,
        false,
        seen(light),
      );
  }

  @override
  bool shouldRepaint(_TrackPainter old) =>
      old.turn != turn ||
      old.share != share ||
      old.track != track ||
      old.light != light;
}

// What stands on the key's face.
class _SignPainter extends CustomPainter {
  _SignPainter(this.details, this.signs, this.letter)
    : super(repaint: details.repaint);

  final RawWorkMarkDetails details;
  final Map<RawWorkState, Color> signs;
  final TextStyle letter;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.shortestSide;
    canvas.translate((size.width - s) / 2, (size.height - s) / 2);
    for (final MapEntry(key: state, value: ink) in signs.entries) {
      if (state == RawWorkState.working) continue;
      // One legend is gone before the next comes.
      final share = details.shareOf(state).clamp(0.0, 1.0) * 2 - 1;
      if (share <= 0) continue;
      _sign(canvas, s, state, ink.withValues(alpha: ink.a * share));
    }
  }

  void _sign(Canvas canvas, double s, RawWorkState state, Color color) {
    if (state == RawWorkState.needsYou) {
      final text = TextPainter(
        text: TextSpan(
          text: details.questionMark,
          style: letter.copyWith(
            fontSize: s * .94,
            height: 1,
            fontWeight: FontWeight.w700,
            color: color,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      text.paint(canvas, Offset((s - text.width) / 2, (s - text.height) / 2));
      text.dispose();
      return;
    }
    if (state == RawWorkState.waiting) {
      for (final x in const [.22, .5, .78]) {
        canvas.drawCircle(
          Offset(s * x, s / 2),
          s * .09,
          Paint()..color = color,
        );
      }
      return;
    }
    final path = Path();
    for (final points in switch (state) {
      RawWorkState.paused => const [
        [Offset(.36, .27), Offset(.36, .73)],
        [Offset(.64, .27), Offset(.64, .73)],
      ],
      RawWorkState.done => const [
        [Offset(.22, .52), Offset(.42, .72), Offset(.79, .3)],
      ],
      _ => const [
        [Offset(.28, .28), Offset(.72, .72)],
        [Offset(.72, .28), Offset(.28, .72)],
      ],
    }) {
      path.addPolygon([for (final p in points) p * s], false);
    }
    canvas.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = s * .15
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..color = color,
    );
  }

  @override
  bool shouldRepaint(_SignPainter old) => true;
}
