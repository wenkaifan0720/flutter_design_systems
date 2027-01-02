import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../paint/canvas.dart';
import '../theme/colors.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'icon.dart';

/// The state of some work, shown by a [MacOsXWorkMark].
///
/// {@category Status}
typedef MacOsXWorkState = RawWorkState;

/// A small sign for the state of some work, such as a step of a plan: a wheel
/// that turns while it runs, a tick when it is done.
///
/// If the state is written beside it, give it an empty [semanticLabel].
///
/// ```dart
/// const MacOsXWorkMark(state: MacOsXWorkState.working)
/// ```
///
/// {@category Status}
class MacOsXWorkMark extends StatelessWidget {
  /// The sign for [state].
  const MacOsXWorkMark({super.key, required this.state, this.semanticLabel});

  /// Whether the work waits, runs, needs the user, is paused, is done or has
  /// failed.
  final MacOsXWorkState state;

  /// The name for a screen reader; null reads the state, and an empty text
  /// reads nothing.
  final String? semanticLabel;

  static const int _spokes = 12;

  @override
  Widget build(BuildContext context) {
    final c = MacOsXTheme.of(context).colors;
    final label =
        semanticLabel ??
        RawWidgetsLocalizations.of(context).workStateLabel(state);
    return Semantics(
      label: label.isEmpty ? null : label,
      child: SizedBox.square(
        // As high as the text beside it.
        dimension: macOsXLineOf(
          context,
          MacOsXTheme.of(context).textTheme.body,
        ).roundToDouble(),
        child: switch (state) {
          RawWorkState.needsYou => const ExcludeSemantics(
            child: FittedBox(child: MacOsXIcon(MacOsXIcons.help)),
          ),
          RawWorkState.working => RepaintBoundary(
            child: RawLoopBuilder(
              time: const Duration(seconds: 1),
              steps: _spokes,
              running: !RawMotionPolicy.of(context).reduceMotion,
              builder: (context, turn, _) =>
                  MacOsXPaint(painter: (canvas) => _wheel(canvas, c, turn)),
            ),
          ),
          _ => MacOsXPaint(
            painter: (canvas) =>
                canvas.upright(0, 0, canvas.size.width, () => _sign(canvas, c)),
          ),
        },
      ),
    );
  }

  static void _wheel(MacOsXCanvas canvas, MacOsXColors c, double turn) {
    final radius = canvas.size.width / 2;
    final first = (turn * _spokes).round();
    final paint = Paint()
      ..strokeWidth = radius * .2
      ..strokeCap = StrokeCap.round;
    for (var i = 0; i < _spokes; i++) {
      final angle = (i / _spokes) * 2 * math.pi;
      final out = Offset(math.sin(angle), -math.cos(angle)) * radius;
      // The darkest spoke goes round, the ones behind it fade.
      final behind = (first - i) % _spokes;
      canvas.canvas.drawLine(
        canvas.size.center(out * .5),
        canvas.size.center(out * .9),
        paint..color = c.text.withValues(alpha: 1 - .85 * behind / _spokes),
      );
    }
  }

  void _sign(MacOsXCanvas canvas, MacOsXColors c) {
    final k = canvas.size.width / 16;
    Offset at(double x, double y) => Offset(x, y) * k;
    switch (state) {
      case RawWorkState.done:
        canvas.fill(
          macOsXStroke([at(2.5, 8.5), at(6, 12), at(13.5, 3.2)], 2.3 * k),
          c.done,
        );
      case RawWorkState.failed:
        canvas
          ..fill(macOsXStroke([at(3.5, 3.5), at(12.5, 12.5)], 2.4 * k), c.error)
          ..fill(
            macOsXStroke([at(12.5, 3.5), at(3.5, 12.5)], 2.4 * k),
            c.error,
          );
      case RawWorkState.paused:
        for (final x in const [4.0, 9.0]) {
          canvas.fill(
            Path()..addRect(at(x, 3) & Size(3 * k, 10 * k)),
            c.secondaryText,
          );
        }
      case _:
        for (final x in const [3.0, 8.0, 13.0]) {
          canvas.fill(
            Path()..addOval(Rect.fromCircle(center: at(x, 8), radius: 1.4 * k)),
            c.secondaryText,
          );
        }
    }
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(EnumProperty<MacOsXWorkState>('state', state))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null));
  }
}
