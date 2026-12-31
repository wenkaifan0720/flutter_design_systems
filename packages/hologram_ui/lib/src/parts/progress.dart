import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../material/light.dart';
import '../material/surface.dart';
import '../theme/colors.dart';
import '../theme/effects.dart';
import '../theme/theme.dart';

/// A progress bar.
///
/// Without a [value] a short light moves along it; with Reduce Motion it stays
/// still, half full.
///
/// ```dart
/// HologramProgress(value: 0.78, semanticLabel: 'Week goal')
/// ```
///
/// {@category Parts}
class HologramProgress extends StatelessWidget {
  /// A bar for [value], or for a time that isn't known.
  const HologramProgress({
    super.key,
    this.value,
    this.tone,
    this.semanticLabel,
    this.height = 6,
    this.style,
  });

  /// How much is done, 0 to 1; null while it isn't known.
  final double? value;

  /// The status whose colour it has.
  final HologramTone? tone;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// The height of the bar.
  final double height;

  /// Its style, over [HologramThemeData.progressStyle].
  ///
  /// Uses `sideColor` for the bar and its track.
  final RawStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = HologramTheme.of(context);
    final look = RawStyleOf([style, theme.progressStyle], const {});
    return RawProgress(
      value: value,
      semanticLabel: semanticLabel,
      builder: (context, details) {
        final fraction = details.fraction;
        return LimitedBox(
          maxWidth: 160,
          child: SizedBox(
            height: height,
            child: LayoutBuilder(
              builder: (context, box) {
                final w = box.maxWidth;
                Widget lit(double start, double width) {
                  final rtl = Directionality.of(context) == TextDirection.rtl;
                  return Positioned(
                    left: rtl ? null : start,
                    right: rtl ? start : null,
                    top: 0,
                    bottom: 0,
                    width: math.max(width, height),
                    child: HologramSurface(
                      kind: HologramSurfaceKind.track,
                      states: const {WidgetState.selected},
                      tone: tone,
                      color: look.sideColor,
                      effects: look.effects,
                      radius: height / 2,
                    ),
                  );
                }

                return Stack(
                  children: [
                    Positioned.fill(
                      child: HologramSurface(
                        kind: HologramSurfaceKind.track,
                        tone: tone,
                        color: look.sideColor,
                        effects: look.effects,
                        radius: height / 2,
                      ),
                    ),
                    if (fraction != null && fraction > 0)
                      lit(0, w * fraction)
                    else if (fraction == null)
                      _Sweep(width: w, builder: lit),
                  ],
                );
              },
            ),
          ),
        );
      },
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(DoubleProperty('value', value, defaultValue: null));
  }
}

class _Sweep extends StatelessWidget {
  const _Sweep({required this.width, required this.builder});

  final double width;
  final Widget Function(double start, double width) builder;

  @override
  Widget build(BuildContext context) {
    final w = width;
    if (RawMotionScope.of(context) != RawMotionMode.full) {
      return Stack(children: [builder(0, w * 0.5)]);
    }
    return RawLoopBuilder(
      time: const Duration(milliseconds: 1600),
      builder: (context, sweep, _) {
        final seg = w * 0.32;
        final x = Curves.easeInOutCubic.transform(sweep) * (w + seg) - seg;
        final start = math.max(0.0, x);
        final end = math.min(w, x + seg);
        return Stack(
          children: [if (end - start > 1) builder(start, end - start)],
        );
      },
    );
  }
}
