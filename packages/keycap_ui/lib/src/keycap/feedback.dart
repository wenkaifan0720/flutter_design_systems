/// Keycap's progress bar, spinner, meter, placeholder, banner and status views.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

export 'package:ui_core/ui_core.dart' show RawMeterPart;

import 'button.dart';
import 'cap.dart';
import 'parts/backlight.dart';
import 'parts/series_caps.dart';
import 'theme.dart';

/// Calls [builder] with a value that goes from 0 to 1 in each [period], or with
/// [still] if the user asks for less motion.
class _Turning extends StatefulWidget {
  const _Turning({
    required this.period,
    required this.builder,
    this.still = 0.25,
  });

  final Duration period;
  final double still;
  final Widget Function(BuildContext context, double phase) builder;

  @override
  State<_Turning> createState() => _TurningState();
}

class _TurningState extends State<_Turning>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: widget.period,
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final calm = rawReduceMotionOf(context);
    if (calm) {
      _c.stop();
    } else if (!_c.isAnimating) {
      _c.repeat();
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _c,
    builder: (context, _) => widget.builder(
      context,
      rawReduceMotionOf(context) ? widget.still : _c.value,
    ),
  );
}

/// The track of a progress bar or a meter, with its filled length.
class _Slot extends StatelessWidget {
  const _Slot({
    required this.height,
    required this.fill,
    required this.color,
    this.start = 0,
    this.shape,
    this.side,
  });

  final double height;
  final double start;
  final double fill;
  final Color color;
  // The slot's outline and edge as the part's style gives them; the bar
  // inside runs concentric with it.
  final OutlinedBorder? shape;
  final BorderSide? side;

  @override
  Widget build(BuildContext context) {
    final c = KeycapTheme.of(context).colors;
    final r = height / 2;
    final outline = shape;
    return SizedBox(
      height: height,
      child: KeycapWell(
        radius: BorderRadius.circular(r),
        style: outline == null && side == null
            ? null
            : KeycapStyle(
                shape: outline == null ? null : WidgetStatePropertyAll(outline),
                side: side == null ? null : WidgetStatePropertyAll(side),
              ),
        child: LayoutBuilder(
          builder: (context, box) {
            final w = box.maxWidth;
            final from = (start.clamp(0.0, 1.0)) * w;
            final to = ((start + fill).clamp(0.0, 1.0)) * w;
            if (to - from <= 0) return const SizedBox.expand();
            return Stack(
              children: [
                PositionedDirectional(
                  start: from,
                  width: math.max(to - from, height),
                  top: 0,
                  bottom: 0,
                  child: DecoratedBox(
                    decoration: outline == null
                        ? BoxDecoration(
                            borderRadius: BorderRadius.circular(r),
                            gradient: RawLinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [
                                Color.lerp(
                                  color,
                                  const Color(0xFFFFFFFF),
                                  0.12,
                                )!,
                                color,
                              ],
                            ),
                            border: Border(
                              bottom: BorderSide(
                                color: Color.lerp(color, c.shadow, 0.3)!,
                                width: 1,
                              ),
                            ),
                          )
                        : ShapeDecoration(
                            shape: outline.copyWith(side: BorderSide.none),
                            gradient: RawLinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [
                                Color.lerp(
                                  color,
                                  const Color(0xFFFFFFFF),
                                  0.12,
                                )!,
                                color,
                              ],
                            ),
                          ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

/// A progress bar, filled up to [value]. Without a [value] a short bar moves
/// along it, for a task whose length isn't known.
///
/// ```dart
/// KeycapProgressBar(value: 0.4, semanticLabel: 'Exporting')
/// ```
class KeycapProgressBar extends StatelessWidget {
  /// A progress bar at [value].
  const KeycapProgressBar({
    super.key,
    this.value,
    this.semanticLabel,
    this.style,
  });

  /// How much is done, from 0 to 1; null if that isn't known.
  final double? value;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// The style; it overrides [KeycapThemeData.progressStyle]. `backgroundColor`
  /// is for the filled length, and `minimumSize` sets the height.
  ///
  /// Doesn't use `foregroundColor`, `sideColor`, `overlayColor`, `padding`,
  /// `textStyle`, `depth` and `shadows`.
  final KeycapStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = KeycapTheme.of(context);
    final layered = RawStyleOf([style, theme.progressStyle], const {});
    final h = keycapControlSize(
      layered,
      Size(0, layered.minimumSize?.height ?? 8),
    ).height;
    final color = layered.backgroundColor ?? theme.colors.accent.top;
    final shape = keycapStyledOutline(theme, layered, RawCorner.full);
    final edge = layered.side;
    final v = value;
    final words = RawWidgetsLocalizations.of(context);
    return RawProgressSemantics(
      semanticLabel: semanticLabel,
      value: v,
      semanticValue: v == null ? words.loadingLabel : null,
      child: keycapSized(
        layered,
        v == null
            ? _Turning(
                period: const Duration(milliseconds: 1600),
                still: 0.35,
                builder: (context, t) {
                  // The bar eases across the slot and back in, a third long.
                  final eased = Curves.easeInOut.transform(t);
                  return _Slot(
                    height: h,
                    start: -0.33 + eased * 1.33,
                    fill: 0.33,
                    color: color,
                    shape: shape,
                    side: edge,
                  );
                },
              )
            : TweenAnimationBuilder<double>(
                tween: Tween(end: v.clamp(0.0, 1.0)),
                duration: rawReduceMotionOf(context)
                    ? Duration.zero
                    : const Duration(milliseconds: 240),
                curve: Curves.easeOutCubic,
                builder: (context, f, _) => _Slot(
                  height: h,
                  fill: f,
                  color: color,
                  shape: shape,
                  side: edge,
                ),
              ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(DoubleProperty('value', value, defaultValue: null));
  }
}

/// A ring that turns while something loads, or with a [value] shows how much is
/// done. With Reduce Motion it doesn't turn.
///
/// ```dart
/// const KeycapSpinner()
/// ```
class KeycapSpinner extends StatelessWidget {
  /// A spinner with a width of [size].
  const KeycapSpinner({
    super.key,
    this.size = 20,
    this.value,
    this.semanticLabel,
    this.color,
    this.style,
  });

  /// The width and height.
  final double size;

  /// How much is done, from 0 to 1; null if that isn't known.
  final double? value;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// The colour; null uses that of the style, or else the accent colour.
  final Color? color;

  /// The style; it overrides [KeycapThemeData.spinnerStyle] and
  /// [KeycapThemeData.progressStyle]. `backgroundColor` is for the line that
  /// turns, `sideColor` for the ring behind it, and `side` for the width of
  /// both. Uses only `backgroundColor`, `sideColor`, `side`, `minimumSize`,
  /// `maximumSize` and `fixedSize`.
  final KeycapStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = KeycapTheme.of(context);
    final c = theme.colors;
    final layered = RawStyleOf([
      style,
      theme.spinnerStyle,
      theme.progressStyle,
    ], const {});
    final arc = color ?? layered.backgroundColor ?? c.accent.top;
    final track = layered.sideColor ?? c.well;
    final face = keycapControlSize(layered, Size.square(size));
    final stroke = layered.side?.width ?? math.max(2.0, face.shortestSide / 8);
    final v = value;
    return RawProgressSemantics(
      semanticLabel:
          semanticLabel ?? RawWidgetsLocalizations.of(context).loadingLabel,
      value: v,
      child: SizedBox.fromSize(
        size: face,
        child: v != null
            ? CustomPaint(
                painter: _Ring(
                  start: 0,
                  sweep: v.clamp(0.0, 1.0),
                  track: track,
                  arc: arc,
                  stroke: stroke,
                ),
              )
            : _Turning(
                period: const Duration(milliseconds: 1100),
                builder: (context, t) => CustomPaint(
                  painter: _Ring(
                    start: t,
                    sweep: 0.28,
                    track: track,
                    arc: arc,
                    stroke: stroke,
                  ),
                ),
              ),
      ),
    );
  }
}

class _Ring extends CustomPainter {
  _Ring({
    required this.start,
    required this.sweep,
    required this.track,
    required this.arc,
    required this.stroke,
  });

  final double start;
  final double sweep;
  final Color track;
  final Color arc;
  final double stroke;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = (Offset.zero & size).deflate(stroke / 2);
    canvas.drawOval(
      rect,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke
        ..color = track,
    );
    if (sweep <= 0) return;
    canvas.drawArc(
      rect,
      -math.pi / 2 + start * 2 * math.pi,
      sweep * 2 * math.pi,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke
        ..strokeCap = StrokeCap.round
        ..color = arc,
    );
  }

  @override
  bool shouldRepaint(_Ring old) =>
      old.start != start ||
      old.sweep != sweep ||
      old.track != track ||
      old.arc != arc ||
      old.stroke != stroke;
}

/// A meter: a bar that shows how much of a whole there is, such as the storage
/// of a phone. For several values in one bar, use [KeycapMeter.parts]. For the
/// progress of a task, use a [KeycapProgressBar].
///
/// ```dart
/// KeycapMeter(label: const Text('Storage'), value: 0.72, valueLabel: const Text('7.2 of 10 GB'))
/// ```
class KeycapMeter extends StatelessWidget {
  /// A meter at [value].
  const KeycapMeter({
    super.key,
    required this.label,
    required this.value,
    this.valueLabel,
    this.high,
    this.semanticLabel,
    this.style,
  }) : parts = null,
       total = null,
       freeLabel = null,
       formatValue = null,
       legend = false,
       onActivePartChanged = null;

  /// A meter with several [parts] of a whole, each in its own colour, with the
  /// name and the value of each below. The pointer, a tap or the arrow keys
  /// pick one.
  ///
  /// ```dart
  /// KeycapMeter.parts(const [RawMeterPart('Photos', 84.2), RawMeterPart('Videos', 61)], label: const Text('Storage'), total: 256)
  /// ```
  const KeycapMeter.parts(
    List<RawMeterPart> this.parts, {
    super.key,
    required this.label,
    this.total,
    this.freeLabel,
    this.formatValue,
    this.legend = true,
    this.onActivePartChanged,
    this.valueLabel,
    this.semanticLabel,
    this.style,
  }) : value = 0,
       high = null;

  /// What the whole consists of, with [KeycapMeter.parts]; null for a single
  /// value.
  final List<RawMeterPart>? parts;

  /// The whole that the [parts] belong to. If it is null or less than their
  /// sum, the sum is used.
  final double? total;

  /// The name of what is left of [total], such as "Free", which can then be
  /// picked too; null leaves it empty.
  final String? freeLabel;

  /// Writes the value of one of the [parts], such as "84.2 GB"; null writes the
  /// number in the user's language.
  final String Function(double value)? formatValue;

  /// Whether the rows with the names and values show below.
  final bool legend;

  /// Called with the index in [parts] of the one that is picked, with the
  /// length of [parts] for what is free, or with null for none.
  final ValueChanged<int?>? onActivePartChanged;

  /// What it measures, above the bar; usually a [Text].
  final Widget label;

  /// The name for a screen reader; null uses the text of [label].
  final String? semanticLabel;

  /// How full it is, from 0 to 1.
  final double value;

  /// The text for the value; null shows a percentage, or nothing with [parts].
  final Widget? valueLabel;

  /// Above this the bar is red; null never makes it red.
  final double? high;

  /// The style; it overrides [KeycapThemeData.progressStyle].
  ///
  /// Doesn't use `foregroundColor`, `sideColor`, `overlayColor`, `padding`,
  /// `depth` and `shadows`.
  final KeycapStyle? style;

  @override
  Widget build(BuildContext context) =>
      parts == null ? _whole(context) : _several(context, parts!);

  // The name at the start and the figure at the end; the figure goes under the name
  // when large text leaves no room beside it.
  Widget _head(
    BuildContext context,
    RawStyleOf layered,
    Widget? figure, {
    bool over = false,
  }) {
    final theme = KeycapTheme.of(context);
    final c = theme.colors;
    return Wrap(
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: KeycapSpacing.medium,
      runSpacing: KeycapSpacing.tight,
      children: [
        keycapText(
          label,
          style: theme.textTheme.secondary
              .merge(layered.textStyle)
              .copyWith(
                color: layered.textStyle?.color ?? c.text,
                fontWeight: layered.textStyle?.fontWeight ?? FontWeight.w500,
              ),
        ),
        if (figure != null)
          keycapText(
            figure,
            style: theme.textTheme.figure.copyWith(
              color: over ? c.dangerText : c.textMuted,
            ),
          ),
      ],
    );
  }

  Widget _several(BuildContext context, List<RawMeterPart> parts) {
    final theme = KeycapTheme.of(context);
    final layered = RawStyleOf([style, theme.progressStyle], const {});
    return RawPartsMeter(
      parts: parts,
      total: total,
      freeLabel: freeLabel,
      formatValue: formatValue,
      onActivePartChanged: onActivePartChanged,
      semanticLabel: semanticLabel ?? keycapTextOf(label) ?? '',
      motion: theme.motion.colour,
      builder: (context, details) => Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _head(context, layered, valueLabel),
          const SizedBox(height: KeycapSpacing.small),
          RawPartsMeterBar(
            child: SizedBox(
              height: keycapControlSize(
                layered,
                Size(0, layered.minimumSize?.height ?? 44),
              ).height,
              child: KeycapWell(
                radius: BorderRadius.circular(theme.radius(RawCorner.small)),
                padding: const EdgeInsets.all(KeycapSpacing.tight),
                child: _PartKeys(details: details),
              ),
            ),
          ),
          if (legend) ...[
            const SizedBox(height: KeycapSpacing.small),
            _PartsLegend(details: details),
          ],
        ],
      ),
    );
  }

  Widget _whole(BuildContext context) {
    final theme = KeycapTheme.of(context);
    final c = theme.colors;
    final layered = RawStyleOf([style, theme.progressStyle], const {});
    final v = value.clamp(0.0, 1.0);
    final over = high != null && v > high!;
    final percent = RawWidgetsLocalizations.of(context).formatPercent(v);
    final figure = valueLabel ?? Text(percent);
    return Semantics(
      label: semanticLabel ?? keycapTextOf(label),
      value: valueLabel == null ? percent : keycapTextOf(valueLabel),
      excludeSemantics: true,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _head(context, layered, figure, over: over),
          const SizedBox(height: KeycapSpacing.small),
          keycapSized(
            layered,
            _Slot(
              height: keycapControlSize(
                layered,
                Size(0, layered.minimumSize?.height ?? 10),
              ).height,
              fill: v,
              color: over
                  ? c.danger.top
                  : layered.backgroundColor ?? c.accent.top,
              shape: keycapStyledOutline(theme, layered, RawCorner.full),
              side: layered.side,
            ),
          ),
        ],
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<Widget>('label', label))
      ..add(DoubleProperty('value', value))
      ..add(IterableProperty<RawMeterPart>('parts', parts, defaultValue: null))
      ..add(DoubleProperty('total', total, defaultValue: null))
      ..add(StringProperty('freeLabel', freeLabel, defaultValue: null))
      ..add(
        ObjectFlagProperty<String Function(double value)>.has(
          'formatValue',
          formatValue,
        ),
      )
      ..add(FlagProperty('legend', value: legend, ifTrue: 'legend'))
      ..add(
        ObjectFlagProperty<ValueChanged<int?>>.has(
          'onActivePartChanged',
          onActivePartChanged,
        ),
      );
  }
}

/// A placeholder in the shape of content that is still loading. It moves
/// slowly, but not with Reduce Motion.
///
/// ```dart
/// const KeycapSkeleton(height: 16, width: 180)
/// ```
class KeycapSkeleton extends StatelessWidget {
  /// A placeholder that is [width] by [height]. Without a [width] it is as wide
  /// as its place.
  const KeycapSkeleton({
    super.key,
    this.width,
    this.height = 16,
    this.radius,
    this.style,
  });

  /// A placeholder for [lines] lines of text, with a shorter last one.
  static Widget lines(int lines, {double lineHeight = 16}) => LimitedBox(
    maxWidth: 160,
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (var i = 0; i < lines; i++) ...[
          if (i > 0) const SizedBox(height: KeycapSpacing.small),
          FractionallySizedBox(
            widthFactor: i == lines - 1 && lines > 1 ? 0.6 : 1,
            child: KeycapSkeleton(height: lineHeight),
          ),
        ],
      ],
    ),
  );

  /// The width; null fills the width, or is 160 in a [Row], which sets no
  /// limit.
  final double? width;

  /// The height.
  final double height;

  /// The corner radius; null uses one that fits the [height].
  final double? radius;

  /// The style; it overrides [KeycapThemeData.skeletonStyle].
  ///
  /// Doesn't use `foregroundColor`, `overlayColor`, `padding`, `textStyle`,
  /// `depth` and `shadows`.
  final KeycapStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = KeycapTheme.of(context);
    final c = theme.colors;
    final layered = RawStyleOf([style, theme.skeletonStyle], const {});
    final floor = layered.backgroundColor ?? c.well;
    final rim = layered.sideColor ?? c.edge;
    final r =
        radius ??
        math.min(height / 3, KeycapTheme.of(context).radius(RawCorner.medium));
    final outline = keycapStyledOutline(theme, layered, RawCorner.small);
    final edge = layered.side;
    return ExcludeSemantics(
      child: keycapSized(
        layered,
        LimitedBox(
          maxWidth: width ?? 160,
          child: SizedBox(
            width: width ?? double.infinity,
            height: height,
            child: _Turning(
              period: const Duration(milliseconds: 2400),
              still: 0,
              builder: (context, t) {
                final breath = (1 - math.cos(t * 2 * math.pi)) / 2;
                // The floor deepens and comes back, never past the case's
                // colour (in dark mode a pressed well is lighter than the case),
                // and the well's edge holds its shape while it does.
                final deep = Color.alphaBlend(c.wellShade, floor);
                final shade = Color.lerp(floor, deep, breath * 0.8);
                return DecoratedBox(
                  decoration: outline == null && edge == null
                      ? BoxDecoration(
                          color: shade,
                          borderRadius: BorderRadius.circular(r),
                          border: Border.all(color: rim),
                        )
                      : ShapeDecoration(
                          color: shade,
                          shape:
                              (outline ??
                                      RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(r),
                                      ))
                                  .copyWith(
                                    side: edge ?? BorderSide(color: rim),
                                  ),
                        ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

/// What a message or a label means, which decides its colour and its icon.
enum KeycapTone {
  /// Something to know.
  info,

  /// Done or in order.
  success,

  /// Something to watch.
  warning,

  /// Something went wrong.
  danger;

  /// The colour for this meaning in [colors], for a text or an icon.
  ///
  /// ```dart
  /// KeycapTone.success.colorIn(KeycapTheme.of(context).colors)
  /// ```
  Color colorIn(KeycapColors colors) => switch (this) {
    KeycapTone.info => colors.info,
    KeycapTone.success => colors.success,
    KeycapTone.warning => colors.text,
    KeycapTone.danger => colors.dangerText,
  };
}

(RawGlyph, Color) _toneOf(KeycapTone tone, KeycapColors c) => (
  switch (tone) {
    KeycapTone.info => RawGlyph.info,
    KeycapTone.success => RawGlyph.success,
    KeycapTone.warning => RawGlyph.warning,
    KeycapTone.danger => RawGlyph.error,
  },
  tone.colorIn(c),
);

/// A message in the page, with an icon for its [tone], a [title], a [message]
/// and buttons, [actions]. A screen reader reads it when it appears.
///
/// ```dart
/// KeycapBanner(tone: KeycapTone.danger, title: const Text('Sync failed'), message: const Text('Your last 3 notes are only on this device.'), actions: [KeycapButton.text(onPressed: retry, child: const Text('Try again'))])
/// ```
class KeycapBanner extends StatelessWidget {
  /// A banner with [title].
  const KeycapBanner({
    super.key,
    required this.title,
    this.message,
    this.tone = KeycapTone.info,
    this.actions = const [],
    this.onDismissed,
    this.style,
  });

  /// The title, usually a [Text].
  final Widget title;

  /// A text below the title.
  final Widget? message;

  /// What the message means, which decides its icon and its colour.
  final KeycapTone tone;

  /// Buttons below the text, or beside it in a window of 600 or wider, usually
  /// [KeycapButton.text].
  final List<Widget> actions;

  /// Called when the close button is pressed; null shows no such button.
  final VoidCallback? onDismissed;

  /// The style; it overrides [KeycapThemeData.bannerStyle]. Uses only
  /// `backgroundColor`, `padding`, `minimumSize`, `maximumSize`, `fixedSize`
  /// and `textStyle`.
  final KeycapStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = KeycapTheme.of(context);
    final c = theme.colors;
    final layered = RawStyleOf([style, theme.bannerStyle], const {});
    final (icon, ink) = _toneOf(tone, c);
    final wide = MediaQuery.widthOf(context) >= 600;
    final words = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        keycapText(
          title,
          style: theme.textTheme.body
              .merge(layered.textStyle)
              .copyWith(
                color: layered.textStyle?.color ?? c.text,
                fontWeight: layered.textStyle?.fontWeight ?? FontWeight.w500,
              ),
        ),
        if (message != null)
          Padding(
            padding: const EdgeInsets.only(top: KeycapSpacing.tight / 2),
            child: keycapText(message!, style: theme.textTheme.secondary),
          ),
      ],
    );
    final acts = actions.isEmpty
        ? null
        : KeycapKeyLine(
            keys: actions,
            child: Wrap(
              spacing: KeycapSpacing.small,
              runSpacing: KeycapSpacing.small,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: actions,
            ),
          );
    return Semantics(
      container: true,
      liveRegion: true,
      child: keycapSized(
        layered,
        KeycapWell(
          backgroundColor: layered.backgroundColor,
          padding:
              layered.padding(Directionality.of(context)) ??
              const EdgeInsetsDirectional.fromSTEB(
                KeycapSpacing.regular,
                KeycapSpacing.medium,
                KeycapSpacing.small,
                KeycapSpacing.medium,
              ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.only(top: KeycapSpacing.hairline),
                child: keycapGlyph(context, icon, size: 20, color: ink),
              ),
              const SizedBox(width: KeycapSpacing.medium),
              Expanded(
                child: wide && acts != null
                    ? Row(
                        children: [
                          Expanded(child: words),
                          const SizedBox(width: KeycapSpacing.medium),
                          acts,
                        ],
                      )
                    : Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          words,
                          if (acts != null) ...[
                            const SizedBox(height: KeycapSpacing.small),
                            acts,
                          ],
                        ],
                      ),
              ),
              if (onDismissed != null)
                KeycapIconButton(
                  icon: keycapGlyph(context, RawGlyph.close),
                  semanticLabel: RawWidgetsLocalizations.of(context)
                      .closeButtonLabel,
                  onPressed: onDismissed,
                  style: const KeycapStyle(
                    minimumSize: WidgetStatePropertyAll(Size.square(36)),
                    iconSize: WidgetStatePropertyAll(16),
                  ),
                )
              else
                const SizedBox(width: KeycapSpacing.small),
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
      ..add(DiagnosticsProperty<Widget>('title', title))
      ..add(EnumProperty<KeycapTone>('tone', tone));
  }
}

/// What a [KeycapStatusView] shows.
enum KeycapStatus {
  /// Something is loading.
  loading,

  /// Nothing here yet.
  empty,

  /// Something went wrong.
  error,

  /// It is done.
  success,
}

/// What a page shows in place of its content: that it is loading or empty, that
/// something failed, or that something is done.
///
/// ```dart
/// KeycapStatusView(status: KeycapStatus.error, title: const Text('Sync failed'), message: const Text('Check your connection.'), action: KeycapButton(onPressed: retry, child: const Text('Try again')))
/// ```
class KeycapStatusView extends StatelessWidget {
  /// A status view that shows [status].
  const KeycapStatusView({
    super.key,
    required this.status,
    required this.title,
    this.message,
    this.icon,
    this.action,
    this.secondaryAction,
    this.style,
  }) : _under = null;

  const KeycapStatusView._under(
    this._under, {
    required this.status,
    required this.title,
    this.message,
    this.icon,
    this.action,
    this.style,
  }) : secondaryAction = null;

  /// What it shows.
  final KeycapStatus status;

  /// The title, usually a [Text].
  final Widget title;

  /// A text below the title, such as the reason or what to do.
  final Widget? message;

  /// The icon; null uses the one of [status].
  final Widget? icon;

  /// A button below the text.
  final Widget? action;

  /// A second button, for something less important.
  final Widget? secondaryAction;

  /// The style; it overrides [KeycapThemeData.statusViewStyle].
  /// `backgroundColor` and `foregroundColor` are for the icon, and `textStyle`
  /// is for the title. Uses only `backgroundColor`, `foregroundColor`,
  /// `padding`, `minimumSize`, `maximumSize`, `fixedSize`, `textStyle` and
  /// `iconSize`.
  final KeycapStyle? style;

  // An empty state's layer, between [style] and the theme's status view.
  final KeycapStyle? _under;

  @override
  Widget build(BuildContext context) {
    final theme = KeycapTheme.of(context);
    final c = theme.colors;
    final layered = RawStyleOf([
      style,
      _under,
      theme.statusViewStyle,
    ], const {});
    final (glyph, tone) = switch (status) {
      KeycapStatus.loading => (null, c.textMuted),
      KeycapStatus.empty => (KeycapGlyph.empty, c.textMuted),
      KeycapStatus.error => (KeycapGlyph.offline, c.dangerText),
      KeycapStatus.success => (RawGlyph.success, c.success),
    };
    final ink = layered.foregroundColor ?? tone;
    final mark = SizedBox.square(
      dimension: 64,
      child: KeycapWell(
        radius: BorderRadius.circular(theme.radius(RawCorner.medium)),
        backgroundColor: layered.backgroundColor,
        child: Center(
          child: status == KeycapStatus.loading && icon == null
              ? KeycapSpinner(size: layered.iconSize ?? 28)
              : IconTheme.merge(
                  data: IconThemeData(size: layered.iconSize ?? 28, color: ink),
                  child: icon ?? keycapGlyph(context, glyph!),
                ),
        ),
      ),
    );
    final body = Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        ExcludeSemantics(child: mark),
        const SizedBox(height: KeycapSpacing.regular),
        keycapText(
          title,
          textAlign: TextAlign.center,
          style: theme.textTheme.heading
              .merge(layered.textStyle)
              .copyWith(color: layered.textStyle?.color ?? c.text),
        ),
        if (message != null)
          Padding(
            padding: const EdgeInsets.only(top: KeycapSpacing.small),
            child: keycapText(
              message!,
              textAlign: TextAlign.center,
              style: theme.textTheme.body.copyWith(color: c.textMuted),
            ),
          ),
        if (action != null || secondaryAction != null) ...[
          const SizedBox(height: KeycapSpacing.large),
          KeycapKeyLine(
            keys: [action, secondaryAction],
            child: Wrap(
              alignment: WrapAlignment.center,
              spacing: KeycapSpacing.small,
              runSpacing: KeycapSpacing.small,
              children: [?action, ?secondaryAction],
            ),
          ),
        ],
      ],
    );
    return Center(
      child: ConstrainedBox(
        constraints: keycapConstraints(layered, maxWidth: 420),
        child: Padding(
          padding:
              layered.padding(Directionality.of(context)) ??
              const EdgeInsets.all(KeycapSpacing.large),
          child: Semantics(
            container: true,
            liveRegion: status == KeycapStatus.error,
            child: body,
          ),
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(EnumProperty<KeycapStatus>('status', status))
      ..add(DiagnosticsProperty<Widget>('title', title));
  }
}

/// What is shown where there is nothing yet, such as in an empty list.
///
/// ```dart
/// KeycapEmptyState(icon: const Icon(LucideIcons.notebookPen), title: const Text('No notes yet'), message: const Text('Notes you write show here.'), action: KeycapButton.accent(onPressed: write, child: const Text('New note')))
/// ```
class KeycapEmptyState extends StatelessWidget {
  /// An empty state with [title].
  const KeycapEmptyState({
    super.key,
    required this.title,
    this.message,
    this.icon,
    this.action,
    this.style,
  });

  /// The title.
  final Widget title;

  /// The text below the title.
  final Widget? message;

  /// The icon; null shows an empty tray.
  final Widget? icon;

  /// A button below the text.
  final Widget? action;

  /// The style; it overrides [KeycapThemeData.emptyStateStyle] and
  /// [KeycapThemeData.statusViewStyle]. See [KeycapStatusView.style]. Uses only
  /// `backgroundColor`, `foregroundColor`, `padding`, `minimumSize`,
  /// `maximumSize`, `fixedSize`, `textStyle` and `iconSize`.
  final KeycapStyle? style;

  @override
  Widget build(BuildContext context) => KeycapStatusView._under(
    KeycapTheme.of(context).emptyStateStyle,
    status: KeycapStatus.empty,
    title: title,
    message: message,
    icon: icon,
    action: action,
    style: style,
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(DiagnosticsProperty<Widget>('title', title));
  }
}

// The key of a meter's part: a dot printed on it from the sixth on, where the colours
// come round again, so that no two parts look alike.
class _PartKey extends StatelessWidget {
  const _PartKey({
    required this.index,
    required this.part,
    required this.walls,
    this.picked = false,
  });

  final int index;
  final RawMeterPartDetails part;
  final KeycapWalls walls;
  final bool picked;

  @override
  Widget build(BuildContext context) {
    final theme = KeycapTheme.of(context);
    final cap = keycapSeriesCap(theme.colors, index, part.color);
    final face = keycapSeriesFace(theme, cap, picked: picked);
    return AnimatedKeycapCap(
      decoration: face.copyWith(travel: picked ? 1 : 0),
      walls: walls,
      seated: false,
      child: index < 5
          ? null
          : Center(
              child: SizedBox.square(
                dimension: 4,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: face.legend,
                    shape: BoxShape.circle,
                  ),
                ),
              ),
            ),
    );
  }
}

// A meter's parts as keys side by side, each as wide as its share.
class _PartKeys extends StatelessWidget {
  const _PartKeys({required this.details});

  final RawPartsMeterDetails details;

  @override
  Widget build(BuildContext context) {
    final theme = KeycapTheme.of(context);
    return LayoutBuilder(
      builder: (context, box) {
        final walls = keycapWalls(theme, box.maxHeight);
        final keys = <Widget>[];
        var from = 0.0;
        for (final (i, part) in details.parts.indexed) {
          if (part.share <= 0) continue;
          // The gap after a key is taken from it; the smallest stays a key.
          final to = math.min(
            math.max(from + 6, (part.start + part.share) * box.maxWidth - 2),
            box.maxWidth,
          );
          final wide = to - from;
          if (wide <= 0) break;
          keys.add(
            PositionedDirectional(
              start: from,
              width: wide,
              top: 0,
              bottom: 0,
              child: _PartKey(
                index: i,
                part: part,
                picked: details.active == i,
                walls: (
                  side: math.min(walls.side, wide / 4),
                  back: walls.back,
                  front: walls.front,
                ),
              ),
            ),
          );
          from = to + 2;
        }
        return Stack(
          children: [
            // What is free is the empty well, lit when it is the one picked.
            if (from < box.maxWidth)
              PositionedDirectional(
                start: from,
                end: 0,
                top: 0,
                bottom: 0,
                child: KeycapLit(
                  lit: details.active == details.parts.length,
                  light: KeycapLight.floor,
                  radius: BorderRadius.circular(
                    keycapSmallCorner(theme, box.maxHeight),
                  ),
                  child: const SizedBox.expand(),
                ),
              ),
            ...keys,
          ],
        );
      },
    );
  }
}

// A meter's parts in words: a small key of each, its name and its amount.
class _PartsLegend extends StatelessWidget {
  const _PartsLegend({required this.details});

  final RawPartsMeterDetails details;

  @override
  Widget build(BuildContext context) {
    final all = [...details.parts, ?details.free];
    return LayoutBuilder(
      builder: (context, box) {
        // Two to a line where a name and its amount have the room.
        final two = box.maxWidth >= MediaQuery.textScalerOf(context).scale(380);
        final width = two
            ? (box.maxWidth - KeycapSpacing.regular) / 2
            : box.maxWidth;
        return Wrap(
          spacing: KeycapSpacing.regular,
          children: [
            for (final (i, part) in all.indexed)
              SizedBox(width: width, child: _row(context, i, part)),
          ],
        );
      },
    );
  }

  Widget _row(BuildContext context, int i, RawMeterPartDetails part) {
    final theme = KeycapTheme.of(context);
    final c = theme.colors;
    final active = details.active == i;
    return RawPartsMeterItem(
      index: i,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: c.pageSelected.withValues(alpha: active ? 1 : 0),
          borderRadius: BorderRadius.circular(
            theme.radius(RawCorner.extraSmall),
          ),
        ),
        child: ConstrainedBox(
          constraints: BoxConstraints(
            minHeight: math.max(36, RawTapTargets.of(context).sizeOn().height),
          ),
          child: Padding(
            padding: const EdgeInsets.all(KeycapSpacing.small),
            child: Row(
              spacing: KeycapSpacing.small,
              children: [
                SizedBox.square(
                  dimension: MediaQuery.textScalerOf(context).scale(16),
                  child: i == details.parts.length
                      ? KeycapWell(
                          radius: BorderRadius.circular(
                            keycapSmallCorner(theme, 16),
                          ),
                          backgroundColor: c.well,
                        )
                      : _PartKey(
                          index: i,
                          part: part,
                          walls: const (side: 1, back: .5, front: 2),
                        ),
                ),
                // The amount goes under its name where both have no room.
                Expanded(
                  child: Wrap(
                    alignment: WrapAlignment.spaceBetween,
                    spacing: KeycapSpacing.small,
                    children: [
                      Text(
                        part.label,
                        style: theme.textTheme.secondary.copyWith(
                          color: c.text,
                        ),
                      ),
                      Text(
                        part.valueText,
                        style: theme.textTheme.figure.copyWith(
                          color: active ? c.text : c.textMuted,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
