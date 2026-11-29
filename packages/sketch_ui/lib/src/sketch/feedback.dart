/// Sketch's status: tags (a small box of handwritten words, a hatched band
/// at its start and a pip in its tone's shape) and a progress bar (a thin
/// box hatched up to its value).
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'internal/spring.dart';
import 'pencil.dart';
import 'effects.dart';
import 'theme.dart';

/// What a [SketchTag] says about its thing. Each tone has its own pip, so
/// it never rests on colour alone: success a filled dot, info a ring,
/// warning a filled square, danger a hollow square, neutral a dash.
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

/// A tag: a status in a small box of handwritten words. A tone other than
/// neutral hatches a band at its inline start and draws it in its colour.
///
/// ```dart
/// const SketchTag(label: 'Reading', tone: SketchTone.info)
/// ```
class SketchTag extends StatelessWidget {
  /// A tag.
  const SketchTag({
    super.key,
    required this.label,
    this.tone = SketchTone.neutral,
    this.style,
  });

  /// Its words.
  final String label;

  /// What it says about its thing.
  final SketchTone tone;

  /// Overrides, over [SketchThemeData.tagStyle]: [RawStyle.fill],
  /// [RawStyle.edge], [RawStyle.foreground].
  final SketchStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = SketchTheme.of(context);
    final c = theme.colors;
    final layered = RawStyleOf([style, theme.tagStyle], const {});
    final neutral = tone == SketchTone.neutral;
    final hue = switch (tone) {
      SketchTone.neutral => c.inkMuted,
      SketchTone.info => c.info,
      SketchTone.success => c.success,
      SketchTone.warning => c.warning,
      SketchTone.danger => c.danger,
    };
    final fill =
        layered.fill ??
        (neutral ? c.surface : SketchColors.mix(hue, 0.13, c.surface));
    // Its words in its tone where they read (4.5:1), else in the ink.
    final words =
        layered.foreground ?? (sketchContrast(hue, fill) >= 4.5 ? hue : c.ink);
    const band = 8.0;
    return Semantics(
      container: true,
      label: label,
      child: ExcludeSemantics(
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: SketchMetrics.tagHeight),
          child: SketchFrame(
            seed: sketchSeed('tag$label'),
            ink: SketchInk(
              fill: fill,
              edge: layered.edge ?? (neutral ? c.pencil : hue),
              stroke: 1.2,
              hatch: neutral ? null : hue,
              hatchBand: neutral ? null : band,
            ),
            child: Padding(
              padding: EdgeInsetsDirectional.only(
                start: neutral ? 9 : band + 6,
                end: 9,
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CustomPaint(
                    size: const Size.square(8),
                    painter: _PipPainter(
                      tone: tone,
                      color: neutral ? c.inkMuted : hue,
                    ),
                  ),
                  const SizedBox(width: 5),
                  RawCapCenter(
                    capHeightFactor: theme.textTheme.handCapHeightFactor,
                    child: Text(
                      label,
                      maxLines: 1,
                      style: theme.textTheme.labelSmall.copyWith(color: words),
                    ),
                  ),
                ],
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
      ..add(StringProperty('label', label))
      ..add(EnumProperty<SketchTone>('tone', tone));
  }
}

class _PipPainter extends CustomPainter {
  const _PipPainter({required this.tone, required this.color});

  final SketchTone tone;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final r = Offset.zero & size;
    final solid = Paint()..color = color;
    final line = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4;
    switch (tone) {
      case SketchTone.success:
        canvas.drawOval(r.deflate(0.5), solid);
      case SketchTone.info:
        canvas.drawOval(r.deflate(1.2), line);
      case SketchTone.warning:
        canvas.drawRect(r.deflate(0.8), solid);
      case SketchTone.danger:
        canvas.drawRect(r.deflate(1.2), line);
      case SketchTone.neutral:
        canvas.drawLine(
          Offset(0.5, r.center.dy),
          Offset(r.width - 0.5, r.center.dy),
          line..strokeCap = StrokeCap.round,
        );
    }
  }

  @override
  bool shouldRepaint(_PipPainter old) => old.tone != tone || old.color != color;
}

/// A progress bar: a thin box drawn on paper pressed in, hatched in the ink
/// from its start up to [value], 0 to 1; the hatching grows on a calm
/// spring.
///
/// ```dart
/// SketchProgressBar(value: 0.62, semanticLabel: 'Pages read')
/// ```
class SketchProgressBar extends StatelessWidget {
  /// A progress bar at [value].
  const SketchProgressBar({
    super.key,
    required this.value,
    this.semanticLabel,
    this.color,
  });

  /// How far, 0 to 1.
  final double value;

  /// What it measures, for a screen reader.
  final String? semanticLabel;

  /// The hatching's colour; the accent when null.
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final theme = SketchTheme.of(context);
    final c = theme.colors;
    final v = value.clamp(0.0, 1.0);
    return Semantics(
      label: semanticLabel,
      value: '${(v * 100).round()}%',
      child: SizedBox(
        height: 9,
        width: double.infinity,
        child: SketchSpringValue(
          value: v,
          spring: SketchMotion.panel,
          builder: (context, t, _) => CustomPaint(
            painter: _BarPainter(
              t: t.clamp(0.0, 1.0),
              paper: c.sunk,
              line: c.pencil,
              ink: color ?? c.accent,
              rtl: Directionality.of(context) == TextDirection.rtl,
              seed: sketchSeed(semanticLabel),
              effects: theme.effects,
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
    canvas.drawRect(rect, Paint()..color = paper);
    if (t > 0) {
      final w = size.width * t;
      canvas.save();
      canvas.clipRect(
        rtl
            ? Rect.fromLTWH(size.width - w, 0, w, size.height)
            : Rect.fromLTWH(0, 0, w, size.height),
      );
      // Flat (SketchEffects.hatch): the ink itself, as the value's mark.
      if (effects.hatch == SketchHatch.flat) {
        canvas.drawRect(rect, Paint()..color = ink);
      } else {
        canvas.drawPath(
          SketchPencil.hatch(
            seed ^ 0x6a09,
            rect,
            gap: effects.hatch == SketchHatch.sparse ? 6 : 3,
            wobble: 0.3,
          ),
          Paint()
            ..color = ink
            ..style = PaintingStyle.stroke
            ..strokeWidth = effects.hatch == SketchHatch.sparse ? 1.6 : 1.2
            ..strokeCap = StrokeCap.round,
        );
      }
      canvas.restore();
    }
    canvas.drawPath(
      SketchPencil.box(
        seed,
        rect,
        wobble: SketchMetrics.wobbleShare * size.shortestSide * effects.line,
        overshoot: SketchMetrics.overshootFor(size, effects.past),
      ),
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
