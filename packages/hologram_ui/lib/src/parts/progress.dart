import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../material/light.dart';
import '../material/surface.dart';
import '../theme/colors.dart';
import '../theme/theme.dart';

/// A progress bar: a thin track, lit up to [value]. With a null [value] a
/// short segment of light sweeps along it (still, half lit, under Reduce
/// Motion).
///
/// ```dart
/// HologramProgress(value: 0.78, semanticLabel: 'Week goal')
/// ```
///
/// {@category Parts}
class HologramProgress extends StatelessWidget {
  /// A bar of [value], 0 to 1, or null while the amount is not known.
  const HologramProgress({
    super.key,
    this.value,
    this.tone,
    this.semanticLabel,
    this.height = 6,
    this.style,
  });

  /// The amount done, 0 to 1; null while it is not known.
  final double? value;

  /// A status its light speaks in.
  final HologramTone? tone;

  /// What a screen reader calls it.
  final String? semanticLabel;

  /// The bar's thickness.
  final double height;

  /// Its style over the theme's: `sideColor`.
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
        return SizedBox(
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

class _Sweep extends StatefulWidget {
  const _Sweep({required this.width, required this.builder});

  final double width;
  final Widget Function(double start, double width) builder;

  @override
  State<_Sweep> createState() => _SweepState();
}

class _SweepState extends State<_Sweep> with SingleTickerProviderStateMixin {
  late final AnimationController _t = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1600),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (RawMotionScope.of(context) == RawMotionMode.full) {
      if (!_t.isAnimating) _t.repeat();
    } else {
      _t.stop();
    }
  }

  @override
  void dispose() {
    _t.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final w = widget.width;
    if (!_t.isAnimating) return Stack(children: [widget.builder(0, w * 0.5)]);
    return AnimatedBuilder(
      animation: _t,
      builder: (context, _) {
        final seg = w * 0.32;
        final x = Curves.easeInOutCubic.transform(_t.value) * (w + seg) - seg;
        final start = math.max(0.0, x);
        final end = math.min(w, x + seg);
        return Stack(
          children: [if (end - start > 1) widget.builder(start, end - start)],
        );
      },
    );
  }
}
