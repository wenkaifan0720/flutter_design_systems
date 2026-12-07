/// Status in print: marks, announcements, progress and waiting space.
library;

import 'package:flutter/foundation.dart';
import 'package:ui_core/ui_core.dart';

import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import 'controls.dart';
import 'frames.dart';
import 'localizations.dart';
import 'theme.dart';
import 'component_themes.dart';
import 'styled.dart';
import 'layout.dart';
import 'ink.dart' show ComicScreen;
import 'tones.dart';
import 'parts/cap_label.dart';
import 'parts/style_guard.dart';
import 'knobs.dart' show ComicSpace;
import 'parts/content.dart';
import 'parts/corners.dart';
import 'parts/glyph.dart';

/// A different mark for every meaning, so colour is never the only cue.
///
/// ```dart
/// ComicToneMark(ComicTone.warning)
/// ```
class ComicToneMark extends StatelessWidget {
  /// Creates a status mark.
  const ComicToneMark(this.tone, {super.key, this.size = 28});

  /// The meaning.
  final ComicTone tone;

  /// Mark size.
  final double size;
  @override
  Widget build(BuildContext context) => ComicGlyph(
    switch (tone) {
      ComicTone.info => RawGlyph.info,
      ComicTone.success => RawGlyph.success,
      ComicTone.warning => RawGlyph.warning,
      ComicTone.danger => RawGlyph.error,
    },
    color: ComicTheme.of(context).colors.tones.of(tone),
    size: size,
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(EnumProperty<ComicTone>('tone', tone))
      ..add(DoubleProperty('size', size, defaultValue: 28));
  }
}

/// A status panel with a mark, words and optional action.
///
/// ```dart
/// ComicBanner(Text('Your issue is ready'), tone: ComicTone.success)
/// ```
class ComicBanner extends StatelessWidget {
  /// Creates an in-page announcement.
  const ComicBanner(
    this.message, {
    super.key,
    this.style,
    this.title,
    this.tone = ComicTone.info,
    this.action,
    this.onDismiss,
    this.dismissLabel,
    this.live = false,
    this.leading,
  });

  /// This banner's style, over [ComicComponentThemes.bannerStyle]: the panel (fill, side, shape, padding) and the text (foreground, textStyle).
  ///
  /// Reads only `foreground`, `minimumSize`, `maximumSize`, `fixedSize` and
  /// `textStyle`.
  final ComicStyle? style;

  /// Message text.
  final Widget message;

  /// Optional heading.
  final Widget? title;

  /// The meaning, expressed by colour and mark.
  final ComicTone tone;

  /// Optional action below the text.
  final Widget? action;

  /// Dismiss callback; absent hides the control.
  final VoidCallback? onDismiss;

  /// Overrides the localized dismiss label.
  final String? dismissLabel;

  /// Announces changes as they arrive.
  final bool live;

  /// Optional replacement for the tone's mark.
  final Widget? leading;
  @override
  Widget build(BuildContext context) {
    final t = ComicTheme.of(context);
    final look = comicStyleOf([style, t.components.bannerStyle], const {});
    return comicSized(
      look,
      Semantics(
        container: true,
        liveRegion: live,
        child: ComicPanel(
          style: ComicStyle.layered([style, t.components.bannerStyle]),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ExcludeSemantics(child: leading ?? ComicToneMark(tone)),
              const SizedBox(width: ComicSpace.near),
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (title != null) ...[
                      comicText(title!, comicWordsStyle(t.type.title, look)),
                      const SizedBox(height: ComicSpace.tight),
                    ],
                    comicText(message, comicWordsStyle(t.type.body, look)),
                    if (action != null) ...[
                      const SizedBox(height: ComicSpace.close),
                      action!,
                    ],
                  ],
                ),
              ),
              if (onDismiss != null)
                ComicIconButton(
                  const ComicGlyph(RawGlyph.close),
                  semanticLabel:
                      dismissLabel ?? ComicLocalizations.of(context).dismiss,
                  onPressed: onDismiss,
                ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<ComicStyle>('style', style, defaultValue: null))
      ..add(DiagnosticsProperty<Widget>('message', message))
      ..add(DiagnosticsProperty<Widget>('title', title, defaultValue: null))
      ..add(EnumProperty<ComicTone>('tone', tone, defaultValue: ComicTone.info))
      ..add(ObjectFlagProperty<VoidCallback>.has('onDismiss', onDismiss))
      ..add(StringProperty('dismissLabel', dismissLabel, defaultValue: null))
      ..add(
        FlagProperty('live', value: live, ifTrue: 'live', defaultValue: false),
      );
  }
}

/// A twelve-point burst whose colour advances with progress, or turns while waiting.
///
/// ```dart
/// ComicCircularProgressIndicator(value: .6, semanticLabel: 'Uploading')
/// ```
class ComicCircularProgressIndicator extends StatefulWidget {
  /// Creates a progress burst. Null value means indeterminate.
  const ComicCircularProgressIndicator({
    super.key,
    this.style,
    this.value,
    this.size = 32,
    this.semanticLabel,
    this.color,
  }) : assert(value == null || value >= 0 && value <= 1),
       assert(size > 0);

  /// This circular progress indicator's style, over [ComicComponentThemes.progressStyle]: foreground (the colour), fill (the track), side or edge (the contour).
  ///
  /// Reads only `fill`, `foreground`, `edge` and `side`.
  final ComicStyle? style;

  /// Completed fraction, or null while the end is unknown.
  final double? value;

  /// Width and height of the burst.
  final double size;

  /// Overrides the localized loading label.
  final String? semanticLabel;

  /// Overrides the colour.
  final Color? color;
  @override
  State<ComicCircularProgressIndicator> createState() =>
      _ComicCircularProgressState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<ComicStyle>('style', style, defaultValue: null))
      ..add(DoubleProperty('value', value, defaultValue: null))
      ..add(DoubleProperty('size', size, defaultValue: 32))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(ColorProperty('color', color, defaultValue: null));
  }
}

class _ComicCircularProgressState extends State<ComicCircularProgressIndicator>
    with SingleTickerProviderStateMixin {
  late final AnimationController _motion = AnimationController(vsync: this);
  // Run from build: iOS's Reduce Motion comes as a build, never as didChangeDependencies
  // (rawReduceMotionOf).
  void _sync() {
    final duration = ComicMotion.of(context).spinner;
    final changed = _motion.duration != duration;
    _motion.duration = duration;
    if (widget.value == null &&
        duration > Duration.zero &&
        !rawReduceMotionOf(context) &&
        TickerMode.valuesOf(context).enabled) {
      if (!_motion.isAnimating || changed) _motion.repeat();
    } else if (_motion.isAnimating || _motion.value != 0) {
      _motion.stop();
      _motion.value = 0;
    }
  }

  @override
  void dispose() {
    _motion.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    _sync();
    final t = ComicTheme.of(context);
    final look = comicStyleOf([
      widget.style,
      t.components.progressStyle,
    ], const {});
    final c = t.colors;
    return Semantics(
      label:
          widget.semanticLabel ??
          RawWidgetsLocalizations.of(context).loadingLabel,
      value: widget.value == null
          ? null
          : RawWidgetsLocalizations.of(context).formatPercent(widget.value!),
      child: RepaintBoundary(
        child: AnimatedBuilder(
          animation: _motion,
          builder: (context, _) => comicOwnSize(
            width: widget.size,
            height: widget.size,
            child: CustomPaint(
              painter: _BurstProgress(
                widget.value,
                _motion.value,
                widget.color ?? look.foregroundColor ?? c.primaryText,
                look.backgroundColor ?? c.track,
                // The line's colour, cream at night: the hero burst keeps black because its fill is lit, but this star's
                // inactive track is navy, and a black contour would sink it into the night ground.
                look.side?.color ?? look.sideColor ?? c.nightLine,
                t.borderWidth(1.5),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _BurstProgress extends CustomPainter {
  _BurstProgress(
    this.value,
    this.turn,
    this.ink,
    this.track,
    this.line,
    this.lineWidth,
  );
  final double? value;
  final double turn;
  final Color ink, track, line;
  final double lineWidth;
  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero),
            // The contour stands inside the box: half its line in from the tips.
            radius =
            math.min(size.width, size.height) / 2 - lineWidth / 2;
    // The star's one contour, round every ray's tip and the notches between them: a burst is printed with its
    // outline, so the inactive rays read as paper inside it rather than a pale smudge on the ground.
    final outline = Path();
    var first = true;
    for (var i = 0; i < 12; i++) {
      final angle = i * math.pi / 6 - math.pi / 2;
      for (final (a, r) in [
        (angle - .25, .68),
        (angle, 1.0),
        (angle + .25, .68),
      ]) {
        final p = center + Offset(math.cos(a), math.sin(a)) * radius * r;
        if (first) {
          outline.moveTo(p.dx, p.dy);
          first = false;
        } else {
          outline.lineTo(p.dx, p.dy);
        }
      }
    }
    outline.close();
    // The star in its track's ink, then the lit rays as one shape over it: twelve rays filled one by one leave a pale
    // antialiased seam between neighbours.
    canvas.drawPath(outline, Paint()..color = track);
    final lit = Path();
    for (var i = 0; i < 12; i++) {
      final on = value == null
          ? (i - (turn * 12).floor()) % 12 < 3
          : i < (value! * 12).ceil();
      if (!on) continue;
      final angle = i * math.pi / 6 - math.pi / 2;
      Offset point(double a, double r) =>
          center + Offset(math.cos(a), math.sin(a)) * radius * r;
      lit
        ..moveTo(center.dx, center.dy)
        ..lineTo(point(angle - .25, .68).dx, point(angle - .25, .68).dy)
        ..lineTo(point(angle, 1).dx, point(angle, 1).dy)
        ..lineTo(point(angle + .25, .68).dx, point(angle + .25, .68).dy)
        ..close();
    }
    canvas.drawPath(lit, Paint()..color = ink);
    canvas.drawPath(
      outline,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = lineWidth
        ..strokeJoin = StrokeJoin.round
        ..color = line,
    );
  }

  @override
  bool shouldRepaint(_BurstProgress old) =>
      old.value != value ||
      old.turn != turn ||
      old.ink != ink ||
      old.track != track ||
      old.line != line ||
      old.lineWidth != lineWidth;
}

/// A ruled progress strip. Unknown progress advances a small drawn segment.
///
/// ```dart
/// ComicLinearProgressIndicator(value: .4, semanticLabel: 'Reading progress')
/// ```
class ComicLinearProgressIndicator extends StatefulWidget {
  /// Creates a progress strip.
  const ComicLinearProgressIndicator({
    super.key,
    this.style,
    this.value,
    this.semanticLabel,
    this.height = 12,
  }) : assert(value == null || value >= 0 && value <= 1);

  /// This linear progress indicator's style, over [ComicComponentThemes.progressStyle]: foreground (the bar), fill (the track), side or edge (its border), shape.
  ///
  /// Reads only `fill`, `foreground`, `edge`, `side`, `shape`, `borderRadius`
  /// and `corners`.
  final ComicStyle? style;

  /// Completed fraction, or null while unknown.
  final double? value;

  /// Overrides the localized loading label.
  final String? semanticLabel;

  /// Strip height.
  final double height;
  @override
  State<ComicLinearProgressIndicator> createState() =>
      _ComicLinearProgressIndicatorState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<ComicStyle>('style', style, defaultValue: null))
      ..add(DoubleProperty('value', value, defaultValue: null))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(DoubleProperty('height', height, defaultValue: 12));
  }
}

class _ComicLinearProgressIndicatorState
    extends State<ComicLinearProgressIndicator>
    with SingleTickerProviderStateMixin {
  late final AnimationController _motion = AnimationController(vsync: this);
  // Run from build: iOS's Reduce Motion comes as a build, never as didChangeDependencies
  // (rawReduceMotionOf).
  void _sync() {
    final duration = ComicMotion.of(context).progress;
    final changed = _motion.duration != duration;
    _motion.duration = duration;
    if (widget.value == null &&
        duration > Duration.zero &&
        !rawReduceMotionOf(context) &&
        TickerMode.valuesOf(context).enabled) {
      if (!_motion.isAnimating || changed) _motion.repeat(reverse: true);
    } else if (_motion.isAnimating || _motion.value != 0) {
      _motion.stop();
      _motion.value = 0;
    }
  }

  @override
  void dispose() {
    _motion.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    _sync();
    final t = ComicTheme.of(context);
    final look = comicStyleOf([
      widget.style,
      t.components.progressStyle,
    ], const {});
    final c = t.colors;
    return Semantics(
      label:
          widget.semanticLabel ??
          RawWidgetsLocalizations.of(context).loadingLabel,
      value: widget.value == null
          ? null
          : RawWidgetsLocalizations.of(context).formatPercent(widget.value!),
      child: RepaintBoundary(
        child: AnimatedBuilder(
          animation: _motion,
          builder: (context, _) => Container(
            height: widget.height,
            decoration: ShapeDecoration(
              color: look.backgroundColor ?? c.track,
              shape:
                  (comicShapeOr(
                    look,
                    t.shapes.capsule,
                    t,
                    RawCorner.extraSmall,
                  )).copyWith(
                    side:
                        look.side ??
                        BorderSide(
                          color: look.sideColor ?? c.nightLine,
                          width: t.borderWidth(2),
                        ),
                  ),
            ),
            child: ClipPath(
              clipper: ShapeBorderClipper(
                shape: comicInsetShape(
                  comicShapeOr(look, t.shapes.capsule, t, RawCorner.extraSmall),
                  look.side?.width ?? t.borderWidth(2),
                ),
              ),
              child: Align(
                alignment: AlignmentDirectional(
                  widget.value == null ? -1 + _motion.value * 2 : -1,
                  0,
                ),
                child: FractionallySizedBox(
                  widthFactor: widget.value ?? .25,
                  heightFactor: 1,
                  child: DecoratedBox(
                    decoration: ShapeDecoration(
                      color: look.foregroundColor ?? c.primaryText,
                      shape: comicInsetShape(
                        comicShapeOr(
                          look,
                          t.shapes.capsule,
                          t,
                          RawCorner.extraSmall,
                        ),
                        look.side?.width ?? t.borderWidth(2),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// A placeholder with slowly pulsing dots. The dots stay still with reduced motion.
///
/// ```dart
/// ComicSkeleton(width: 160, height: 20)
/// ```
class ComicSkeleton extends StatefulWidget {
  /// Creates a placeholder.
  const ComicSkeleton({
    super.key,
    this.style,
    this.width,
    this.height = 20,
    this.semanticLabel,
  });

  /// This skeleton's style, over [ComicComponentThemes.progressStyle]: fill (the blocks), foreground (their dots), shape.
  ///
  /// `side` doesn't apply: a placeholder is a flat block, with no border.
  ///
  /// Reads only `fill`, `foreground`, `shape`, `borderRadius`, `corners`,
  /// `minimumSize`, `maximumSize` and `fixedSize`.
  final ComicStyle? style;

  /// Width, or the available width.
  final double? width;

  /// Height.
  final double height;

  /// Optional accessible loading label; null is decorative.
  final String? semanticLabel;
  @override
  State<ComicSkeleton> createState() => _ComicSkeletonState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<ComicStyle>('style', style, defaultValue: null))
      ..add(DoubleProperty('width', width, defaultValue: null))
      ..add(DoubleProperty('height', height, defaultValue: 20))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null));
  }
}

class _ComicSkeletonState extends State<ComicSkeleton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _motion = AnimationController(vsync: this);
  // Run from build: iOS's Reduce Motion comes as a build, never as didChangeDependencies
  // (rawReduceMotionOf).
  void _sync() {
    final duration = ComicMotion.of(context).pulse;
    final changed = _motion.duration != duration;
    _motion.duration = duration;
    if (duration > Duration.zero &&
        !rawReduceMotionOf(context) &&
        TickerMode.valuesOf(context).enabled) {
      if (!_motion.isAnimating || changed) _motion.repeat(reverse: true);
    } else if (_motion.isAnimating || _motion.value != 0) {
      _motion.stop();
      _motion.value = 0;
    }
  }

  @override
  void dispose() {
    _motion.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final look = comicStyleOf([
      widget.style,
      ComicTheme.of(context).components.progressStyle,
    ], const {});
    _sync();
    return comicSized(
      look,
      Semantics(
        label: widget.semanticLabel,
        child: ExcludeSemantics(
          child: RepaintBoundary(
            child: SizedBox(
              width: widget.width,
              height: widget.height,
              child: DecoratedBox(
                decoration: ShapeDecoration(
                  color:
                      look.backgroundColor ??
                      ComicTheme.of(context).colors.track,
                  shape: comicShapeOr(
                    look,
                    ComicTheme.of(context).shapes.small,
                    ComicTheme.of(context),
                    RawCorner.small,
                  ),
                ),
                child: ClipPath(
                  clipper: ShapeBorderClipper(
                    shape: comicShapeOr(
                      look,
                      ComicTheme.of(context).shapes.small,
                      ComicTheme.of(context),
                      RawCorner.small,
                    ),
                    textDirection: Directionality.of(context),
                  ),
                  child: CustomPaint(
                    painter: _PulsePainter(
                      _motion,
                      look.foregroundColor ??
                          ComicTheme.of(context).colors.text,
                      MediaQuery.devicePixelRatioOf(context),
                      ComicTheme.of(context).screen,
                    ),
                    child: const SizedBox.expand(),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// A count in a small square caption, with space for large text.
///
/// ```dart
/// ComicBadge(12, semanticLabel: 'Unread issues')
/// ```
class ComicBadge extends StatelessWidget {
  /// Creates a count badge.
  const ComicBadge(this.count, {super.key, this.semanticLabel, this.style})
    : assert(count >= 0, 'a badge\'s count is never below nothing');

  /// Appearance above the badge component theme.
  ///
  /// Reads only `fill`, `foreground`, `edge`, `side`, `shape`, `borderRadius`,
  /// `corners`, `padding`, `minimumSize`, `maximumSize`, `fixedSize` and
  /// `textStyle`.
  final ComicStyle? style;

  /// Count displayed without clipping.
  final int count;

  /// What is being counted.
  final String? semanticLabel;
  @override
  Widget build(BuildContext context) {
    final t = ComicTheme.of(context);
    final look = comicStyleOf([style, t.components.badgeStyle], const {}),
        rim = comicBorderSide(
          t,
          comicStyleOf([style, t.components.badgeStyle], const {}),
          t.colors.nightLine,
          2,
        );
    return Semantics(
      label: semanticLabel,
      value: RawWidgetsLocalizations.of(context).formatDecimal(count),
      child: ExcludeSemantics(
        child: AnimatedComicShape(
          shape: comicPartShape(t, look, RawCorner.extraSmall),
          builder: (context, shape) => Container(
            constraints: comicSizeBox(
              look,
              Size(look.minimumSize?.width ?? 0, look.minimumSize?.height ?? 0),
            ),
            padding:
                (look.padding(Directionality.of(context)) ??
                        const EdgeInsets.symmetric(
                          horizontal: ComicSpace.close,
                          vertical: ComicSpace.fine,
                        ))
                    .add(
                      shape == null
                          ? EdgeInsets.zero
                          : const EdgeInsets.all(ComicSpace.close),
                    ),
            decoration: ShapeDecoration(
              color: look.backgroundColor ?? t.colors.caption,
              shape: (shape ?? const RoundedRectangleBorder()).copyWith(
                side: rim,
              ),
            ),
            child: Center(
              widthFactor: 1,
              heightFactor: 1,
              child: ComicCapLabel(
                child: Text(
                  RawWidgetsLocalizations.of(context).formatDecimal(count),
                  style: t.type.small
                      .merge(look.textStyle)
                      .copyWith(
                        color: look.foregroundColor ?? t.colors.onCaption,
                      ),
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
      ..add(DiagnosticsProperty<ComicStyle>('style', style, defaultValue: null))
      ..add(IntProperty('count', count))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null));
  }
}

/// A successful result with optional follow-up action.
///
/// ```dart
/// ComicSuccessState(title: Text('All set'), message: Text('Your issue is saved'))
/// ```
class ComicSuccessState extends StatelessWidget {
  /// Creates a success panel.
  const ComicSuccessState({
    super.key,
    this.style,
    required this.title,
    required this.message,
    this.action,
  });

  /// This success state's style, over [ComicComponentThemes.emptyStateStyle]: as [ComicBanner] reads it, over the banner style.
  ///
  /// Reads only `fill`, `foreground`, `edge`, `overlay`, `side`, `shape`,
  /// `borderRadius`, `corners`, `padding` and `textStyle`.
  final ComicStyle? style;

  /// Result heading.
  final Widget title;

  /// Supporting words.
  final Widget message;

  /// Optional next action.
  final Widget? action;
  @override
  Widget build(BuildContext context) => ComicBanner(
    message,
    style: ComicStyle.layered([
      style,
      ComicTheme.of(context).components.emptyStateStyle,
    ]),
    title: title,
    tone: ComicTone.success,
    action: action,
    live: true,
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<ComicStyle>('style', style, defaultValue: null))
      ..add(DiagnosticsProperty<Widget>('title', title))
      ..add(DiagnosticsProperty<Widget>('message', message));
  }
}

/// A skeleton's dots, one every [_pulsePitch], from [_pulseLow] to [_pulseHigh] round as the pulse runs.
const double _pulsePitch = 5, _pulseLow = .35, _pulseHigh = .9;

class _PulsePainter extends CustomPainter {
  _PulsePainter(this.pulse, this.ink, this.dpr, this.screen)
    : super(repaint: pulse);
  final Animation<double> pulse;
  final Color ink;
  final double dpr;
  final ComicScreen screen;

  @override
  void paint(Canvas canvas, Size size) => screen.paint(
    canvas,
    Offset.zero & size,
    ink,
    dpr: dpr,
    pitch: _pulsePitch,
    radius: _pulseLow + (_pulseHigh - _pulseLow) * pulse.value,
  );

  @override
  bool shouldRepaint(_PulsePainter old) =>
      old.pulse != pulse ||
      old.ink != ink ||
      old.dpr != dpr ||
      old.screen != screen;
}
