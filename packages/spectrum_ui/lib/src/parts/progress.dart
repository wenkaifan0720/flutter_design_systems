import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../surface/sight.dart';
import '../surface/surface.dart';
import '../theme/scale.dart';
import '../theme/static_color.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';

/// A ring that shows how much of something is done, or only that it is running
/// when [value] is null.
///
/// ```dart
/// const SpectrumProgressCircle(semanticLabel: 'Loading files')
/// ```
///
/// {@category Feedback}
class SpectrumProgressCircle extends StatelessWidget {
  /// A ring for [value].
  const SpectrumProgressCircle({
    super.key,
    this.value,
    this.size = SpectrumSize.m,
    this.dimension,
    this.staticColor,
    this.semanticLabel,
    this.style,
  });

  /// How much is done, from 0 to 1; null when that isn't known.
  final double? value;

  /// The size: small is 16 wide, medium 32 and large 64; a quarter more for
  /// touch.
  final SpectrumSize size;

  /// The width, instead of that of [size].
  final double? dimension;

  /// White or black, for one on a picture or a coloured background.
  final SpectrumStaticColor? staticColor;

  /// The name for a screen reader; "Loading" in the app's language when null.
  final String? semanticLabel;

  /// Its style, over [SpectrumThemeData.progressStyle].
  ///
  /// Uses only `foregroundColor`, the colour of the done part, and
  /// `backgroundColor`, that of the rest.
  final SpectrumStyle? style;

  @override
  Widget build(BuildContext context) => RawProgress(
    value: value,
    semanticLabel:
        semanticLabel ?? RawWidgetsLocalizations.of(context).loadingLabel,
    builder: (context, details) {
      final part = SpectrumPart(context, [
        style,
        SpectrumTheme.of(context).progressStyle,
      ], const {});
      final own = staticColor;
      final (wide, line) = switch (size) {
        SpectrumSize.xs || SpectrumSize.s => (16.0, 2.0),
        SpectrumSize.m => (32.0, 3.0),
        SpectrumSize.l || SpectrumSize.xl => (64.0, 4.0),
      };
      final fraction = details.fraction;
      Widget ring(double from, double turn) => CustomPaint(
        size: Size.square(dimension ?? part.px(wide)),
        painter: _Ring(
          from: from,
          turn: turn,
          line: line,
          track:
              part.look.backgroundColor ?? own?[300] ?? part.colors.gray[300],
          arc:
              part.look.foregroundColor ?? own?[900] ?? part.colors.accent[900],
        ),
      );
      if (fraction != null) return ring(0, fraction);
      if (rawReduceMotionOf(context)) return ring(0, 0.7);
      return RawLoopBuilder(
        time: const Duration(seconds: 1),
        across: dimension ?? part.px(wide),
        running: SpectrumSight.of(context),
        builder: (context, t, _) {
          // The arc is 25 % of the ring, 80 % after 0.3 s, and 25 % again.
          final (a, b, share) = t < 0.3
              ? (0.25, 0.8, t / 0.3)
              : (0.8, 0.25, (t - 0.3) / 0.7);
          return ring(
            const Cubic(0.6, 0.1, 0.3, 0.9).transform(t),
            a + (b - a) * const Cubic(0.25, 0.1, 0.25, 1.3).transform(share),
          );
        },
      );
    },
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DoubleProperty('value', value, ifNull: 'unknown'))
      ..add(EnumProperty<SpectrumSize>('size', size))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null));
  }
}

class _Ring extends CustomPainter {
  const _Ring({
    required this.from,
    required this.turn,
    required this.line,
    required this.track,
    required this.arc,
  });

  // Both as shares of a whole turn, from the top.
  final double from, turn;
  final double line;
  final Color track, arc;

  @override
  void paint(Canvas canvas, Size size) {
    final box = (Offset.zero & size).deflate(line / 2);
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = line
      ..strokeCap = StrokeCap.round;
    canvas.drawOval(box, paint..color = track);
    if (turn <= 0) return;
    if (turn >= 1) {
      canvas.drawOval(box, paint..color = arc);
    } else {
      canvas.drawArc(
        box,
        (from - 0.25) * 2 * math.pi,
        turn * 2 * math.pi,
        false,
        paint..color = arc,
      );
    }
  }

  @override
  bool shouldRepaint(_Ring old) =>
      old.from != from ||
      old.turn != turn ||
      old.line != line ||
      old.track != track ||
      old.arc != arc;
}

/// A bar that shows how much of something is done, or only that it is running
/// when [value] is null.
///
/// ```dart
/// SpectrumProgressBar(labelText: 'Uploading', value: 0.4)
/// ```
///
/// {@category Feedback}
class SpectrumProgressBar extends StatelessWidget {
  /// A bar for [value].
  const SpectrumProgressBar({
    super.key,
    required this.value,
    this.labelText,
    this.valueText,
    this.size = SpectrumSize.m,
    this.staticColor,
    this.semanticLabel,
    this.style,
  });

  /// How much is done, from 0 to 1; null when that isn't known.
  final double? value;

  /// The label.
  final String? labelText;

  /// How much is done as a text beside the label, such as "3 of 8"; a
  /// percentage when null. It needs a [labelText].
  final String? valueText;

  /// How thick the bar and how large the text is.
  final SpectrumSize size;

  /// White or black, for one on a picture or a coloured background.
  final SpectrumStaticColor? staticColor;

  /// The name for a screen reader, when there is no [labelText].
  final String? semanticLabel;

  /// Its style, over [SpectrumThemeData.progressStyle].
  ///
  /// Uses only `foregroundColor`, the colour of the done part,
  /// `backgroundColor`, that of the rest, `textStyle`, and the height of
  /// `minimumSize`.
  final SpectrumStyle? style;

  @override
  Widget build(BuildContext context) => RawProgress(
    value: value,
    semanticLabel: labelText ?? semanticLabel,
    builder: (context, details) {
      final part = SpectrumPart(
        context,
        [style, SpectrumTheme.of(context).progressStyle],
        const {},
        size: size,
      );
      final fraction = details.fraction;
      return SpectrumBar(
        part: part,
        labelText: labelText,
        valueText: fraction == null
            ? null
            : valueText ??
                  RawWidgetsLocalizations.of(context).formatPercent(fraction),
        staticColor: staticColor,
        fill:
            part.look.foregroundColor ??
            staticColor?[900] ??
            part.colors.fill(part.colors.accent),
        fraction: fraction,
      );
    },
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DoubleProperty('value', value, ifNull: 'unknown'))
      ..add(StringProperty('labelText', labelText, defaultValue: null))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null));
  }
}

/// The bar and the texts of a progress bar and a meter.
class SpectrumBar extends StatelessWidget {
  /// A bar that is filled to [fraction].
  const SpectrumBar({
    super.key,
    required this.part,
    required this.labelText,
    required this.valueText,
    required this.staticColor,
    required this.fill,
    required this.fraction,
  });

  /// The size and the style.
  final SpectrumPart part;

  /// The label.
  final String? labelText;

  /// The value as text.
  final String? valueText;

  /// White or black, for a bar on a picture.
  final SpectrumStaticColor? staticColor;

  /// The colour of the bar.
  final Color fill;

  /// How much is filled, from 0 to 1; null while that isn't known.
  final double? fraction;

  @override
  Widget build(BuildContext context) {
    final words = part.text(
      part.words,
      staticColor?[1000] ?? part.colors.subdued,
    );
    final name = labelText;
    final value = valueText;
    final thick =
        part.look.minimumSize?.height ??
        part.px(switch (part.size) {
          SpectrumSize.xs || SpectrumSize.s => 4,
          SpectrumSize.m => 6,
          SpectrumSize.l => 8,
          SpectrumSize.xl => 10,
        });
    final track = DecoratedBox(
      decoration: ShapeDecoration(
        shape: const StadiumBorder(),
        color:
            part.look.backgroundColor ??
            staticColor?[300] ??
            part.colors.gray[300],
      ),
      child: SizedBox(
        height: thick,
        width: double.infinity,
        child: ClipPath(
          clipper: const ShapeBorderClipper(shape: StadiumBorder()),
          child: _filled(context),
        ),
      ),
    );
    return ConstrainedBox(
      constraints: BoxConstraints(
        minWidth: part.px(48),
        maxWidth: part.px(768),
      ),
      child: name == null
          ? track
          : Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ExcludeSemantics(
                  // The value goes under the name where both have no room.
                  child: RawWrap(
                    alignment: WrapAlignment.spaceBetween,
                    spacing: 12,
                    children: [
                      Text(name, style: words),
                      if (value != null) Text(value, style: words),
                    ],
                  ),
                ),
                SizedBox(
                  height:
                      (part.height + part.px(4) - part.line) / 2 +
                      (part.scale == SpectrumScale.medium ? 1 : 2.5),
                ),
                track,
              ],
            ),
    );
  }

  Widget _filled(BuildContext context) {
    final box = DecoratedBox(
      decoration: ShapeDecoration(shape: const StadiumBorder(), color: fill),
    );
    final share = fraction;
    if (share != null) {
      return TweenAnimationBuilder<double>(
        tween: Tween(end: share),
        duration: rawReduceMotionOf(context)
            ? Duration.zero
            : const Duration(milliseconds: 150),
        curve: spectrumEase,
        builder: (context, value, child) => FractionallySizedBox(
          alignment: AlignmentDirectional.centerStart,
          widthFactor: value,
          child: child,
        ),
        child: box,
      );
    }
    Widget at(double from) => LayoutBuilder(
      builder: (context, room) => Stack(
        children: [
          PositionedDirectional(
            start: from * room.maxWidth,
            top: 0,
            bottom: 0,
            width: 0.7 * room.maxWidth,
            child: box,
          ),
        ],
      ),
    );
    if (rawReduceMotionOf(context)) return at(0.15);
    return RawLoopBuilder(
      time: const Duration(seconds: 1),
      running: SpectrumSight.of(context),
      builder: (context, turn, _) =>
          at(-0.7 + 1.7 * spectrumEase.transform(turn)),
    );
  }
}
