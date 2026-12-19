/// Sketch's status: tags (a small box of handwritten text, a hatched band
/// at its start and a pip in its tone's shape) and a progress bar (a thin
/// box hatched up to its value).
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'parts/spring.dart';
import 'parts/styled.dart';
import 'pencil.dart';
import 'effects.dart';
import 'parts/words.dart';
import 'theme.dart';

/// What a [SketchTag] says about its thing. Each tone has its own pip, so
/// it never rests on colour alone: success a filled dot, info a ring,
/// warning a filled square, danger a hollow square, neutral a dash.
///
/// {@category Feedback}
enum SketchTone {
  /// A plain fact.
  neutral,

  /// Something to know.
  info,

  /// Done, well.
  success,

  /// Needs a look.
  warning,

  /// Wrong, or lost.
  danger,
}

/// A tag: a status in a small box of handwritten text. A tone other than
/// neutral hatches a band at its inline start and draws it in its colour.
///
/// ```dart
/// const SketchTag(label: Text('Reading'), tone: SketchTone.info)
/// ```
///
/// {@category Feedback}
class SketchTag extends StatelessWidget {
  /// A tag.
  const SketchTag({
    super.key,
    required this.label,
    this.tone = SketchTone.neutral,
    this.icon,
    this.semanticLabel,
    this.style,
  });

  /// Its text, in the small hand on one line (a [Text] takes it).
  final Widget label;

  /// A glyph in place of its tone's pip, in the pip's colour and
  /// [RawStyle.iconSize] (12 by default): a hash before an ID, where the
  /// neutral pip's dash would read as a minus.
  final Widget? icon;

  /// Its name to a screen reader; null: [label]'s text.
  final String? semanticLabel;

  /// What it says about its thing.
  final SketchTone tone;

  /// Overrides, over [SketchThemeData.tagStyle]: its paper
  /// ([RawStyle.backgroundColor]), its line ([RawStyle.side], else [RawStyle.sideColor]),
  /// its outline ([RawStyle.shape], [RawStyle.borderRadius] or
  /// [RawStyle.corners]), [RawStyle.shadows], its text
  /// ([RawStyle.foregroundColor], [RawStyle.textStyle]), its pip
  /// ([RawStyle.iconColor], [RawStyle.iconSize]), the space inside
  /// ([RawStyle.padding]), its size ([RawStyle.minimumSize],
  /// [RawStyle.maximumSize], [RawStyle.fixedSize]) and what stands under
  /// and over it ([RawStyle.backgroundBuilder],
  /// [RawStyle.foregroundBuilder]). `overlay` doesn't apply: a tag is not
  /// a key.
  ///
  /// Reads only `fill`, `foreground`, `iconColor`, `edge`, `side`, `shape`,
  /// `borderRadius`, `corners`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize`, `textStyle`, `iconSize`, `shadows`, `backgroundBuilder` and
  /// `foregroundBuilder`.
  final SketchStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = SketchTheme.of(context);
    final c = theme.colors;
    final layered = RawStyleOf([style, theme.tagStyle], const {});
    final neutral = tone == SketchTone.neutral;
    final hue = switch (tone) {
      SketchTone.neutral => c.textMuted,
      SketchTone.info => c.info,
      SketchTone.success => c.success,
      SketchTone.warning => c.warning,
      SketchTone.danger => c.danger,
    };
    // Its words in its tone.
    final words = layered.foregroundColor ?? hue;
    const band = 8.0;
    final said = sketchStringOf(label);
    final own = SketchDecoration(
      fill: neutral ? c.surface : SketchColors.mix(hue, 0.13, c.surface),
      edge: neutral ? c.pencil : hue,
      stroke: 1.2,
      hatch: neutral ? null : hue,
      hatchBand: neutral ? null : band,
    );
    return Semantics(
      container: true,
      label: semanticLabel ?? said,
      child: ExcludeSemantics(
        child: ConstrainedBox(
          constraints: sketchConstraints(
            layered,
            minHeight: theme.metrics.tagHeight,
          ),
          child: sketchLayers(
            layered,
            const {},
            SketchFrame(
              seed: sketchSeed('tag$said'),
              decoration: sketchDecoration(
                theme,
                layered,
                own,
                corners: const RawCorners.all(RawCorner.none),
                size: Size(64, theme.metrics.tagHeight),
              ),
              child: Padding(
                padding: sketchPadding(
                  layered,
                  context,
                  EdgeInsetsDirectional.only(
                    start: neutral ? 9 : band + 6,
                    end: 9,
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (icon case final glyph?)
                      IconTheme.merge(
                        data: IconThemeData(
                          color:
                              layered.iconColor ??
                              (neutral ? c.textMuted : hue),
                          size: layered.iconSize ?? 12,
                        ),
                        child: glyph,
                      )
                    else
                      CustomPaint(
                        size: Size.square(layered.iconSize ?? 8),
                        painter: _PipPainter(
                          tone: tone,
                          color:
                              layered.iconColor ??
                              (neutral ? c.textMuted : hue),
                          seed: sketchSeed('pip$said'),
                          roughness: theme.effects.line,
                        ),
                      ),
                    const SizedBox(width: 5),
                    Flexible(
                      child: RawCapCenter(
                        capHeightFactor: theme.textTheme.handCapHeightFactor,
                        child: sketchSlotText(
                          label,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.labelSmall
                              .merge(layered.textStyle)
                              .copyWith(color: words),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('label', sketchStringOf(label)))
      ..add(EnumProperty<SketchTone>('tone', tone));
  }
}

class _PipPainter extends CustomPainter {
  const _PipPainter({
    required this.tone,
    required this.color,
    required this.seed,
    required this.roughness,
  });

  final SketchTone tone;
  final Color color;
  final int seed;
  final double roughness;

  @override
  void paint(Canvas canvas, Size size) {
    final r = Offset.zero & size;
    final solid = Paint()..color = color;
    final line = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4;
    // Small marks: a wobble a tenth of their side.
    final wobble = 0.1 * r.shortestSide * roughness;
    switch (tone) {
      case SketchTone.success:
        canvas.drawPath(
          SketchPencil.disc(seed, r.deflate(0.5), wobble: wobble),
          solid,
        );
      case SketchTone.info:
        canvas.drawPath(
          SketchPencil.circle(seed, r.deflate(1.2), wobble: wobble),
          line..strokeCap = StrokeCap.round,
        );
      case SketchTone.warning:
        final box = Path();
        SketchPencil.box(
          seed,
          r.deflate(0.8),
          wobble: wobble,
          overshoot: 0,
          fill: box,
        );
        canvas.drawPath(box, solid);
      case SketchTone.danger:
        canvas.drawPath(
          SketchPencil.box(seed, r.deflate(1.2), wobble: wobble, overshoot: 0),
          line..strokeCap = StrokeCap.round,
        );
      case SketchTone.neutral:
        final dash = Path();
        SketchPencil.stroke(
          dash,
          SketchRandom(seed),
          Offset(0.5, r.center.dy),
          Offset(r.width - 0.5, r.center.dy),
          wobble,
          0,
        );
        canvas.drawPath(dash, line..strokeCap = StrokeCap.round);
    }
  }

  @override
  bool shouldRepaint(_PipPainter old) =>
      old.tone != tone ||
      old.color != color ||
      old.seed != seed ||
      old.roughness != roughness;
}

/// A progress bar: a thin box drawn on paper pressed in, hatched in the accent
/// from its start up to [value], 0 to 1; the hatching grows on a calm
/// spring.
///
/// ```dart
/// SketchProgressBar(value: 0.62, semanticLabel: 'Pages read')
/// ```
///
/// {@category Feedback}
class SketchProgressBar extends StatelessWidget {
  /// A progress bar at [value].
  const SketchProgressBar({
    super.key,
    required this.value,
    this.semanticLabel,
    this.color,
    this.style,
  });

  /// How far, 0 to 1.
  final double value;

  /// What it measures, for a screen reader.
  final String? semanticLabel;

  /// The hatching's colour; the style's [RawStyle.foregroundColor], else the
  /// accent, when null.
  final Color? color;

  /// Overrides, over [SketchThemeData.progressStyle]: the paper pressed in
  /// ([RawStyle.backgroundColor]), the box's line ([RawStyle.side] colour, else
  /// [RawStyle.sideColor]), the hatching's colour ([RawStyle.foregroundColor]), its
  /// height and width ([RawStyle.fixedSize], [RawStyle.minimumSize],
  /// [RawStyle.maximumSize]; 9 tall of its own) and the spring the hatching
  /// grows on ([RawStyle.motion]). `overlay`, `shape`, `borderRadius`,
  /// `corners`, `shadows`, `padding` and `textStyle` don't apply: the bar
  /// is a box drawn by hand, hatched.
  ///
  /// Reads only `fill`, `foreground`, `edge`, `side`, `minimumSize`,
  /// `maximumSize`, `fixedSize` and `motion`.
  final SketchStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = SketchTheme.of(context);
    final c = theme.colors;
    final v = value.clamp(0.0, 1.0);
    final layered = RawStyleOf([style, theme.progressStyle], const {});
    final side = layered.side;
    return Semantics(
      label: semanticLabel,
      value: '${(v * 100).round()}%',
      child: sketchSized(
        layered,
        SizedBox(
          height: layered.fixedSize?.height ?? 9,
          width: double.infinity,
          child: SketchSpringValue(
            value: v,
            spring:
                sketchSpring(layered) ?? SketchMotion.of(context).panelSpring,
            builder: (context, t, _) => CustomPaint(
              painter: _BarPainter(
                t: t.clamp(0.0, 1.0),
                paper: layered.backgroundColor ?? c.sunk,
                line: side?.style == BorderStyle.none
                    ? const Color(0x00000000)
                    : side?.color ?? layered.sideColor ?? c.pencil,
                ink: color ?? layered.foregroundColor ?? c.accent,
                rtl: Directionality.of(context) == TextDirection.rtl,
                seed: sketchSeed(semanticLabel),
                effects: theme.effects,
              ),
            ),
          ),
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

class _BarPainter extends CustomPainter {
  const _BarPainter({
    required this.t,
    required this.paper,
    required this.line,
    required this.ink,
    required this.rtl,
    required this.seed,
    required this.effects,
  });

  final double t;
  final Color paper;
  final Color line;
  final Color ink;
  final bool rtl;
  final int seed;
  final SketchEffects effects;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final wobble = SketchMetrics.wobbleShare * size.shortestSide * effects.line;
    // The paper and the mark stay inside the frame's line, which leans into
    // the box: none of either shows past it.
    final inside = Path();
    final frame = SketchPencil.box(
      seed,
      rect,
      wobble: wobble,
      overshoot: SketchMetrics.overshootFor(size, effects.past),
      fill: inside,
    );
    canvas
      ..save()
      ..clipPath(inside)
      ..drawRect(rect, Paint()..color = paper);
    if (t > 0) {
      final w = size.width * t;
      // The value's end is a hand line too: the mark is clipped to a box
      // drawn by the pencil (whose other sides stand under the frame).
      final edge = Path();
      SketchPencil.box(
        seed ^ 0x7661,
        rtl
            ? Rect.fromLTWH(size.width - w, -2, w + 2, size.height + 4)
            : Rect.fromLTWH(-2, -2, w + 2, size.height + 4),
        wobble: SketchMetrics.wobbleShare * size.shortestSide * effects.line,
        overshoot: 0,
        fill: edge,
      );
      canvas
        ..save()
        ..clipRect(rect)
        ..clipPath(edge);
      // Flat (SketchEffects.hatch): the ink itself, as the value's mark.
      final hatch = effects.hatch;
      if (hatch.pattern == SketchHatchPattern.solid) {
        canvas.drawRect(rect, Paint()..color = ink);
      } else {
        // A sparser hatch draws heavier strokes (a third of its spread), so
        // the value keeps its weight.
        hatch.paint(
          canvas,
          rect,
          seed: seed ^ 0x6a09,
          gap: 3,
          width: 1.2 * (1 + (hatch.spacing - 1) / 3),
          color: ink,
          wobble: 0.3,
        );
      }
      canvas.restore();
    }
    canvas
      ..restore()
      ..drawPath(
        frame,
        Paint()
          ..color = line
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.1
          ..strokeCap = StrokeCap.round,
      );
  }

  @override
  bool shouldRepaint(_BarPainter old) =>
      old.t != t ||
      old.paper != paper ||
      old.line != line ||
      old.ink != ink ||
      old.rtl != rtl ||
      old.seed != seed ||
      old.effects != effects;
}
