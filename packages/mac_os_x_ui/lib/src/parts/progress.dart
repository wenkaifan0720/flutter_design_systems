import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../paint/gels.dart';
import '../paint/canvas.dart';
import '../theme/theme.dart';

/// Shows how far some work is, or only that it goes on.
///
/// Without a [value] it is a barber's pole that turns. It is as wide as the space
/// it gets. Leave 1 pixel free at its sides, for their shadow.
///
/// ```dart
/// MacOsXProgressBar(value: done / files.length, semanticLabel: 'Copying')
/// ```
///
/// {@category Status}
class MacOsXProgressBar extends StatelessWidget {
  /// A bar at [value], from 0 to 1.
  const MacOsXProgressBar({super.key, this.value, this.semanticLabel})
    : assert(value == null || value >= 0 && value <= 1);

  /// How far the work is, from 0 to 1; null when nobody knows.
  final double? value;

  /// The name for a screen reader, such as "Copying".
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final scale = MacOsXTheme.isTouched(context) ? 1.5 : 1.0;
    final moves = !RawMotionPolicy.of(context).reduceMotion;
    return RawProgress(
      value: value,
      semanticLabel: semanticLabel,
      builder: (context, details) {
        final done = details.fraction;
        // The waves of the blue run slowly back along it, and the pole turns
        // forward, a pixel at a time.
        final look = done == null ? MacOsXGels.pole : MacOsXGels.progress;
        final steps = look.every.toInt();
        return RepaintBoundary(
          child: RawLoopBuilder(
            time: Duration(microseconds: 33333 * steps),
            steps: steps,
            running: moves && (done == null || done > 0),
            builder: (context, turn, _) => MacOsXPaint(
              minSize: Size(0, 12 * scale),
              painter: (canvas) => _draw(
                canvas,
                done,
                (done == null ? turn : -turn) * look.every * scale,
                scale,
              ),
              child: const SizedBox(width: double.infinity),
            ),
          ),
        );
      },
    );
  }

  static void _draw(
    MacOsXCanvas canvas,
    double? done,
    double shift,
    double scale,
  ) {
    final width = canvas.size.width, height = 10 * scale;
    final end = canvas.snap(done == null ? width : width * done);
    canvas
      ..shade(end, 0, width - end, height, MacOsXGels.progressLeft)
      ..shade(
        0,
        0,
        end,
        height,
        done == null ? MacOsXGels.pole : MacOsXGels.progress,
        shift: shift,
        scale: scale,
      )
      // Its shadow.
      ..rect(0, height, width, scale, const Color(0x47000000))
      ..rect(0, height + scale, width, scale, const Color(0x17000000))
      ..rect(-1, scale, 1, height, const Color(0x1A000000))
      ..rect(width, scale, 1, height, const Color(0x1A000000));
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(PercentProperty('value', value, ifNull: 'goes on'))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null));
  }
}
