import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../surface/sight.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'dots.dart';

/// A progress bar, as a row of dots. Without a [value] it shows only that
/// something is going on.
///
/// {@category Feedback}
class NothingProgressBar extends StatelessWidget {
  /// A bar with [value], from 0 to 1.
  const NothingProgressBar({
    super.key,
    required this.value,
    this.semanticLabel,
    this.style,
  });

  /// How much is done, from 0 to 1; null if it isn't known.
  final double? value;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// Its style, over [NothingThemeData.progressStyle]: the bar
  /// ([NothingStyle.backgroundColor]), and the height of the dots as the
  /// smallest size.
  final NothingStyle? style;

  @override
  Widget build(BuildContext context) => RawProgress(
    value: value,
    semanticLabel: semanticLabel,
    builder: (context, details) {
      final part = NothingPart(context, [
        style,
        NothingTheme.of(context).progressStyle,
      ], const {});
      final height = part.look.minimumSize?.height ?? 8;
      return ConstrainedBox(
        constraints: BoxConstraints(
          minWidth: part.look.minimumSize?.width ?? 40,
          minHeight: height,
          maxHeight: height,
        ),
        child: _bar(context, part, height, details.fraction),
      );
    },
  );

  Widget _bar(
    BuildContext context,
    NothingPart part,
    double height,
    double? fraction,
  ) {
    Widget from(double start, double end) => CustomPaint(
      size: Size(double.infinity, height),
      painter: _RowOfDots(
        start,
        end,
        on: part.look.backgroundColor ?? part.colors.ink,
        off: part.colors.dotOff,
        fromRight: part.direction == TextDirection.rtl,
      ),
    );
    final still = rawReduceMotionOf(context);
    if (fraction != null) {
      return TweenAnimationBuilder<double>(
        tween: Tween(end: fraction),
        duration: still ? Duration.zero : const Duration(milliseconds: 260),
        curve: Curves.easeOutCubic,
        builder: (context, value, _) => from(0, value),
      );
    }
    if (still) return from(0.3, 0.7);
    return RawLoopBuilder(
      time: const Duration(milliseconds: 1500),
      running: NothingSight.of(context),
      builder: (context, run, _) {
        final head = Curves.easeInOut.transform(run) * 1.4;
        return from((head - 0.4).clamp(0.0, 1.0), head.clamp(0.0, 1.0));
      },
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DoubleProperty('value', value, ifNull: 'unknown'))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(
        DiagnosticsProperty<NothingStyle>('style', style, defaultValue: null),
      );
  }
}

// Dots as wide as the row is high, those between [start] and [end] filled; the
// last is as strong as its share.
class _RowOfDots extends CustomPainter {
  const _RowOfDots(
    this.start,
    this.end, {
    required this.on,
    required this.off,
    required this.fromRight,
  });

  final double start, end;
  final Color on, off;
  final bool fromRight;

  @override
  void paint(Canvas canvas, Size size) {
    final dot = size.height;
    final count = math.max(
      2,
      ((size.width + dot * 0.75) / (dot * 1.75)).floor(),
    );
    final step = (size.width - dot) / (count - 1);
    final paint = Paint();
    for (var i = 0; i < count; i++) {
      final share =
          (math.min(end * count, i + 1.0) - math.max(start * count, i * 1.0))
              .clamp(0.0, 1.0);
      final x = dot / 2 + i * step;
      canvas.drawCircle(
        Offset(fromRight ? size.width - x : x, dot / 2),
        dot / 2,
        paint..color = Color.lerp(off, on, share)!,
      );
    }
  }

  @override
  bool shouldRepaint(_RowOfDots old) =>
      old.start != start ||
      old.end != end ||
      old.on != on ||
      old.off != off ||
      old.fromRight != fromRight;
}

/// Dots that show that something is loading.
///
/// {@category Feedback}
class NothingSpinner extends StatelessWidget {
  /// Dots in a square that is [size] wide.
  const NothingSpinner({
    super.key,
    this.size = 20,
    this.semanticLabel,
    this.style,
  });

  /// Its width.
  final double size;

  /// The name for a screen reader; null is "Loading" in the app's language.
  final String? semanticLabel;

  /// Its style, over [NothingThemeData.progressStyle]: the colour of the dots.
  final NothingStyle? style;

  @override
  Widget build(BuildContext context) => RawProgress(
    value: null,
    semanticLabel:
        semanticLabel ?? RawWidgetsLocalizations.of(context).loadingLabel,
    builder: (context, _) {
      final part = NothingPart(context, [
        style,
        NothingTheme.of(context).progressStyle,
      ], const {});
      return SizedBox.square(
        dimension: size,
        child: Center(
          child: NothingDotsAtWork(
            dot: size * 0.2,
            gap: size * 0.15,
            color: part.iconInk(part.colors.ink),
          ),
        ),
      );
    },
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DoubleProperty('size', size, defaultValue: 20.0))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null));
  }
}
