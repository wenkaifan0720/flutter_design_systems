import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../theme/colors.dart';
import '../theme/motion.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'button.dart' show OneTurning;
import 'common.dart';
import 'slider.dart';

/// A progress bar. Without a [value] it shows only that something is going on.
///
/// {@category Feedback}
class OneProgressBar extends StatelessWidget {
  /// A bar with [value], from 0 to 1.
  const OneProgressBar({
    super.key,
    required this.value,
    this.semanticLabel,
    this.style,
  });

  /// How much is done, from 0 to 1; null if it isn't known.
  final double? value;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// Its style, over [OneThemeData.progressStyle]: the bar
  /// ([OneStyle.backgroundColor]), and the height of the bar as the smallest
  /// size.
  final OneStyle? style;

  @override
  Widget build(BuildContext context) => RawProgress(
    value: value,
    semanticLabel: semanticLabel,
    builder: (context, details) {
      final part = OnePart(context, [
        style,
        OneTheme.of(context).progressStyle,
      ], const {});
      final height =
          part.look.minimumSize?.height ?? (value == null ? 2.2 : 3.9);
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
    OnePart part,
    double height,
    double? fraction,
  ) {
    Widget from(double start, double end) => OneValueTrack(
      part: part,
      start: start,
      fraction: end,
      thickness: height,
      roundEnd: true,
    );
    final still = rawReduceMotionOf(context);
    if (fraction != null) {
      return OneSprung(
        value: fraction,
        motion: OneMotion.fold,
        builder: (context, value, _) => from(0, value.clamp(0.0, 1.0)),
      );
    }
    if (still) return from(0.3, 0.7);
    return Stack(
      fit: StackFit.expand,
      children: [
        from(0, 0),
        RawLoopBuilder(
          time: const Duration(milliseconds: 1980),
          builder: (context, run, _) => CustomPaint(
            painter: _RunsPainter(
              run,
              part.look.backgroundColor ?? part.accent,
              part.direction,
              isRound: part.feel.corners != 0,
            ),
          ),
        ),
      ],
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DoubleProperty('value', value, ifNull: 'unknown'))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(DiagnosticsProperty<OneStyle>('style', style, defaultValue: null));
  }
}

// Four pieces that run along the bar, each shorter than the one before it: its
// two ends go the same way, one after the other.
class _RunsPainter extends CustomPainter {
  const _RunsPainter(
    this.run,
    this.color,
    this.direction, {
    required this.isRound,
  });

  final double run;
  final Color color;
  final TextDirection direction;
  final bool isRound;

  static const Curve _way = Cubic(0.33, 0, 0.17, 1);

  // When the front and the back of each piece set off, and how long they take,
  // in milliseconds of a round of 1980.
  static const List<((double, double), (double, double))> _pieces = [
    ((0, 1100), (320, 950)),
    ((380, 945), (490, 975)),
    ((500, 1070), (570, 1030)),
    ((655, 1085), (680, 1110)),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final now = run * 1980;
    double at((double, double) end) =>
        _way.transform(((now - end.$1) / end.$2).clamp(0.0, 1.0)) * size.width;
    final radius = Radius.circular(isRound ? size.height / 2 : 0);
    final paint = Paint()..color = color;
    canvas
      ..save()
      ..clipRRect(RRect.fromRectAndRadius(Offset.zero & size, radius));
    for (final (front, back) in _pieces) {
      final to = at(front), from = at(back);
      if (to - from < 0.1) continue;
      final piece = direction == TextDirection.ltr
          ? Rect.fromLTRB(from, 0, to, size.height)
          : Rect.fromLTRB(size.width - to, 0, size.width - from, size.height);
      canvas.drawRRect(RRect.fromRectAndRadius(piece, radius), paint);
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_RunsPainter old) =>
      old.run != run ||
      color != old.color ||
      direction != old.direction ||
      isRound != old.isRound;
}

/// Dots that show that something is loading.
///
/// {@category Feedback}
class OneSpinner extends StatelessWidget {
  /// Dots on a circle that is [size] wide.
  const OneSpinner({super.key, this.size = 20, this.semanticLabel, this.style});

  /// The width of the circle on which they turn.
  final double size;

  /// The name for a screen reader; null is "Loading" in the app's language.
  final String? semanticLabel;

  /// Its style, over [OneThemeData.progressStyle]: the colour of the dots
  /// ([OneStyle.foregroundColor]).
  final OneStyle? style;

  @override
  Widget build(BuildContext context) => RawProgress(
    value: null,
    semanticLabel:
        semanticLabel ?? RawWidgetsLocalizations.of(context).loadingLabel,
    builder: (context, _) {
      final part = OnePart(context, [
        style,
        OneTheme.of(context).progressStyle,
      ], const {});
      final own = part.look.foregroundColor;
      final color = own ?? part.accent;
      return OneTurning(
        size: size,
        color: color,
        lead: own == null && color == OneColors.light.accent
            ? const Color(0xFF23C391)
            : null,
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

/// A progress bar as a ring, for the place of a [OneSpinner] once the end is
/// known.
///
/// ```dart
/// OneProgressRing(value: 0.4, semanticLabel: 'Upload')
/// ```
///
/// {@category Feedback}
class OneProgressRing extends StatelessWidget {
  /// A ring at [value], from 0 to 1.
  const OneProgressRing({
    super.key,
    required this.value,
    this.size = 23,
    this.semanticLabel,
    this.style,
  });

  /// The progress, from 0 to 1.
  final double value;

  /// Its width; its line is about a sixth of that.
  final double size;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// Its style, over [OneThemeData.progressStyle]: the colour of the ring
  /// ([OneStyle.foregroundColor]).
  final OneStyle? style;

  @override
  Widget build(BuildContext context) => RawProgress(
    value: value,
    semanticLabel: semanticLabel,
    builder: (context, details) {
      final part = OnePart(context, [
        style,
        OneTheme.of(context).progressStyle,
      ], const {});
      return OneSprung(
        value: details.fraction ?? 0,
        motion: OneMotion.fold,
        builder: (context, value, _) => CustomPaint(
          size: Size.square(size),
          painter: _RingPainter(
            value.clamp(0.0, 1.0),
            part.look.foregroundColor ?? part.accent,
            part.colors.track,
            part.direction,
            isRound: part.feel.corners != 0,
          ),
        ),
      );
    },
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(PercentProperty('value', value))
      ..add(DoubleProperty('size', size, defaultValue: 23.0))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(DiagnosticsProperty<OneStyle>('style', style, defaultValue: null));
  }
}

class _RingPainter extends CustomPainter {
  const _RingPainter(
    this.value,
    this.color,
    this.track,
    this.direction, {
    required this.isRound,
  });

  final double value;
  final Color color, track;
  final TextDirection direction;
  final bool isRound;

  @override
  void paint(Canvas canvas, Size size) {
    final line = size.shortestSide * 0.16;
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = line
      ..color = track;
    final ring = (Offset.zero & size).deflate(line / 2);
    canvas.drawOval(ring, paint);
    if (value <= 0) return;
    paint
      ..color = color
      ..strokeCap = isRound ? StrokeCap.round : StrokeCap.butt;
    final way = direction == TextDirection.ltr ? 1 : -1;
    canvas.drawArc(ring, -math.pi / 2, way * value * 2 * math.pi, false, paint);
  }

  @override
  bool shouldRepaint(_RingPainter old) =>
      value != old.value ||
      color != old.color ||
      track != old.track ||
      direction != old.direction ||
      isRound != old.isRound;
}
