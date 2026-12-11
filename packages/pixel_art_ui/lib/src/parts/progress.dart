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

/// A progress bar: a sunken track filling with the fill colour, its leading
/// edge falling off in a dither. With no [value] a block runs along it in
/// eight steps (held still under Reduce Motion).
///
/// ```dart
/// PixelProgressBar(value: 0.6, semanticLabel: 'Reading goal')
/// ```
///
/// {@category Feedback}
class PixelProgressBar extends StatefulWidget {
  /// A bar at [value] (0 to 1); null runs.
  const PixelProgressBar({
    super.key,
    required this.value,
    this.semanticLabel,
    this.color,
    this.style,
  });

  /// How far, 0 to 1; null when unknown.
  final double? value;

  /// What a screen reader calls it.
  final String? semanticLabel;

  /// The fill; the theme's fill colour when null.
  final Color? color;

  /// Overrides, over [PixelThemeData.progressStyle]: the filled run
  /// (`backgroundColor`, or a whole `PixelStyleSlots.ramp`; [color] wins)
  /// and the least size (`minimumSize`, 30 by 7 art pixels of its own).
  ///
  /// Reads only `backgroundColor`, `minimumSize` and `slots`.
  final PixelStyle? style;

  @override
  State<PixelProgressBar> createState() => _PixelProgressBarState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(DoubleProperty('value', value));
  }
}

class _PixelProgressBarState extends State<PixelProgressBar>
    with SingleTickerProviderStateMixin {
  late final AnimationController _run = AnimationController(
    vsync: this,
    duration: PixelMotion.standard.frames(8),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _sync();
  }

  @override
  void didUpdateWidget(PixelProgressBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    _sync();
  }

  void _sync() {
    final running = widget.value == null && !PixelMotion.reducedIn(context);
    if (running && !_run.isAnimating) {
      _run.repeat();
    } else if (!running && _run.isAnimating) {
      _run.stop();
    }
  }

  @override
  void dispose() {
    _run.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = PixelTheme.of(context);
    final c = theme.colors;
    final look = PixelStyleOf([widget.style, theme.progressStyle], const {});
    final ramp = look.ramp(c.fill);
    final plain = widget.color == null;
    return RawProgress(
      value: widget.value,
      semanticLabel: widget.semanticLabel,
      builder: (context, details) => PixelPaint(
        minSize: look.artMinimumSize(PixelGrid.of(context)) ?? (30, 7),
        repaint: _run,
        painter: (canvas) {
          canvas.well(
            colors: c,
            effects: theme.effects,
            corner: PixelCorners.small,
          );
          final inner = canvas.width - 2;
          final ink = widget.color ?? ramp.face;
          final fraction = details.fraction;
          if (fraction != null) {
            final fill = (inner * fraction).round();
            final x0 = canvas.rtl ? 1 + inner - fill : 1;
            canvas.rect(x0, 1, fill, canvas.height - 2, ink);
            if (theme.effects.bevels && fill > 0 && plain) {
              canvas
                ..rect(x0, 1, fill, 1, ramp.light)
                ..rect(x0, canvas.height - 2, fill, 1, ramp.shade);
            }
            if (theme.effects.light && fill > 4 && fill < inner - 3) {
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
            final frame = (_run.value * 8).floor() % 8;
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
    );
  }
}

/// A spinner: eight blocks round a ring, the lit one stepping on with two
/// trailing a shade darker, eight steps a turn. Still under Reduce Motion.
///
/// {@category Feedback}
class PixelSpinner extends StatefulWidget {
  /// A spinner.
  const PixelSpinner({super.key, this.semanticLabel, this.style});

  /// What a screen reader says; the localized "loading" when null.
  final String? semanticLabel;

  /// Overrides, over [PixelThemeData.spinnerStyle]: the lit blocks and their
  /// trail (`backgroundColor`, or a whole `PixelStyleSlots.ramp`) and the
  /// unlit ones (`foregroundColor`).
  ///
  /// Reads only `backgroundColor`, `foregroundColor` and `slots`.
  final PixelStyle? style;

  @override
  State<PixelSpinner> createState() => _PixelSpinnerState();
}

class _PixelSpinnerState extends State<PixelSpinner>
    with SingleTickerProviderStateMixin {
  late final AnimationController _turn = AnimationController(
    vsync: this,
    duration: PixelMotion.standard.frames(8),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (PixelMotion.reducedIn(context)) {
      _turn.stop();
    } else if (!_turn.isAnimating) {
      _turn.repeat();
    }
  }

  @override
  void dispose() {
    _turn.dispose();
    super.dispose();
  }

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
    final look = PixelStyleOf([widget.style, theme.spinnerStyle], const {});
    final ramp = look.ramp(c.fill);
    final unlit = look.words(c.textFaint);
    return RawProgress(
      value: null,
      semanticLabel: widget.semanticLabel,
      builder: (context, details) => PixelPaint(
        size: (12, 12),
        repaint: _turn,
        painter: (canvas) {
          final frame = (_turn.value * 8).floor() % 8;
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
    );
  }
}
