import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../grid/canvas.dart';
import '../grid/grid.dart';
import '../grid/motion.dart';
import '../grid/shape.dart';
import '../theme/materials.dart';
import '../theme/style.dart';
import '../theme/theme.dart';

/// A progress bar. Without a [value] it shows that something is under way.
///
/// ```dart
/// PixelProgressBar(value: 0.6, semanticLabel: 'Reading goal')
/// ```
///
/// {@category Feedback}
class PixelProgressBar extends StatelessWidget {
  /// A bar at [value].
  const PixelProgressBar({
    super.key,
    required this.value,
    this.semanticLabel,
    this.color,
    this.style,
  });

  /// How far it is, from 0 to 1; null when that isn't known.
  final double? value;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// The colour; the theme's main colour when null.
  final Color? color;

  /// Its style, over [PixelThemeData.progressStyle].
  ///
  /// Uses only `backgroundColor`, `minimumSize` and `slots`.
  final PixelStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = PixelTheme.of(context);
    final c = theme.colors;
    final look = PixelStyleOf([style, theme.progressStyle], const {});
    final ramp = look.ramp(c.fill);
    final plain = color == null;
    return RawProgress(
      value: value,
      semanticLabel: semanticLabel,
      builder: (context, details) => RawLoopBuilder(
        time: PixelMotion.standard.frames(8),
        steps: 8,
        running: value == null && !PixelMotion.reducedIn(context),
        builder: (context, run, _) => PixelPaint(
          minSize: look.artMinimumSize(PixelGrid.of(context)) ?? (30, 7),
          painter: (canvas) {
            canvas.well(
              colors: c,
              effects: look.relief(theme.relief),
              corner: PixelCorners.small,
            );
            final inner = canvas.width - 2;
            final ink = color ?? ramp.face;
            final fraction = details.fraction;
            if (fraction != null) {
              final fill = (inner * fraction).round();
              final x0 = canvas.rtl ? 1 + inner - fill : 1;
              canvas.rect(x0, 1, fill, canvas.height - 2, ink);
              if (look.relief(theme.relief).bevels && fill > 0 && plain) {
                canvas
                  ..rect(x0, 1, fill, 1, ramp.light)
                  ..rect(x0, canvas.height - 2, fill, 1, ramp.shade);
              }
              if (look.relief(theme.relief).light &&
                  fill > 4 &&
                  fill < inner - 3) {
                canvas.dither(
                  canvas.rtl ? x0 - 3 : x0 + fill,
                  1,
                  3,
                  canvas.height - 2,
                  ink,
                  6,
                );
              }
            } else {
              final seg = (inner / 4).round();
              final frame = (run * 8).round();
              final at = frame * (inner - seg) ~/ 7;
              canvas.rect(
                canvas.rtl ? 1 + inner - at - seg : 1 + at,
                1,
                seg,
                canvas.height - 2,
                ink,
              );
            }
          },
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(DoubleProperty('value', value));
  }
}

/// A spinner. With Reduce Motion on, it stands still.
///
/// {@category Feedback}
class PixelSpinner extends StatelessWidget {
  /// A spinner.
  const PixelSpinner({super.key, this.semanticLabel, this.style});

  /// The name for a screen reader; "Loading" in the app's language when null.
  final String? semanticLabel;

  /// Its style, over [PixelThemeData.spinnerStyle].
  ///
  /// Uses only `backgroundColor`, `foregroundColor` and `slots`.
  final PixelStyle? style;

  static const _at = [
    (5, 0),
    (8, 2),
    (10, 5),
    (8, 8),
    (5, 10),
    (2, 8),
    (0, 5),
    (2, 2),
  ];

  @override
  Widget build(BuildContext context) {
    final theme = PixelTheme.of(context);
    final c = theme.colors;
    final look = PixelStyleOf([style, theme.spinnerStyle], const {});
    final ramp = look.ramp(c.fill);
    final unlit = look.words(c.textFaint);
    return RawProgress(
      value: null,
      semanticLabel: semanticLabel,
      builder: (context, details) => RawLoopBuilder(
        time: PixelMotion.standard.frames(8),
        steps: 8,
        running: !PixelMotion.reducedIn(context),
        builder: (context, turn, _) => PixelPaint(
          size: (12, 12),
          painter: (canvas) {
            final frame = (turn * 8).round();
            for (var i = 0; i < 8; i++) {
              final d = (frame - i) % 8;
              final (x, y) = _at[i];
              final ink = switch (d) {
                0 => ramp.face,
                1 => ramp.shade,
                2 => ramp.band,
                _ => unlit,
              };
              canvas.rect(canvas.rtl ? 10 - x : x, y, 2, 2, ink);
            }
          },
        ),
      ),
    );
  }
}
