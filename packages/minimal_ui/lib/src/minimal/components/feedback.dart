/// Something that loads, a placeholder and a meter.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import 'package:ui_core/ui_core.dart';

import '../component_themes.dart';
import '../helpers/controls.dart';
import '../helpers/kit_paint.dart';
import '../helpers/slots.dart';
import '../helpers/styled.dart';
import '../localizations.dart';
import '../theme.dart';
import 'segment_bar.dart';
import 'series_charts.dart' show minimalChartPalette;
import 'tag.dart';

export 'package:ui_core/ui_core.dart' show RawMeterPart;

/// A ring that turns while something loads. With a [value] it shows how much is
/// done.
///
/// ```dart
/// MinimalCircularProgressIndicator(semanticLabel: 'Syncing')
/// ```
class MinimalCircularProgressIndicator extends StatefulWidget {
  /// A ring for something that loads.
  const MinimalCircularProgressIndicator({
    super.key,
    this.value,
    this.semanticLabel,
    this.size,
    this.strokeWidth = 2,
    this.tone = MinimalTone.primary,
    this.style,
  }) : assert(size == null || size > 0, 'a ring has a size'),
       assert(strokeWidth > 0, 'a ring has a stroke');

  /// How much is done, from 0 to 1; null when that isn't known.
  final double? value;

  /// The name for a screen reader; [MinimalLocalizations.loading] when null.
  final String? semanticLabel;

  /// Its width and height; null uses the style's size, or 16.
  final double? size;

  /// How thick the ring is.
  final double strokeWidth;

  /// Its colour. [MinimalTone.primary] is the text colour here, not the accent
  /// colour.
  final MinimalTone tone;

  /// Its style, over [MinimalComponentThemes.spinner]. `backgroundColor` is the
  /// whole ring, `foregroundColor` the arc that turns.
  ///
  /// Uses only `backgroundColor`, `foregroundColor`, `minimumSize`,
  /// `maximumSize` and `fixedSize`.
  final MinimalStyle? style;

  @override
  State<MinimalCircularProgressIndicator> createState() =>
      _MinimalCircularProgressIndicatorState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DoubleProperty('value', value, defaultValue: null))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(DoubleProperty('size', size, defaultValue: null))
      ..add(
        DiagnosticsProperty<MinimalStyle>('style', style, defaultValue: null),
      )
      ..add(DoubleProperty('strokeWidth', strokeWidth, defaultValue: 2))
      ..add(
        EnumProperty<MinimalTone>(
          'tone',
          tone,
          defaultValue: MinimalTone.primary,
        ),
      );
  }
}

class _MinimalCircularProgressIndicatorState
    extends State<MinimalCircularProgressIndicator>
    with SingleTickerProviderStateMixin {
  late final AnimationController _turn = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 1),
  );

  // Run from build: iOS's Reduce Motion arrives as a build, not as a
  // change of dependencies.
  void _run() {
    if (widget.value != null || context.minimalStill) {
      if (_turn.isAnimating || _turn.value != 0) {
        _turn
          ..stop()
          ..value = 0;
      }
    } else if (!_turn.isAnimating) {
      _turn.repeat();
    }
  }

  @override
  void dispose() {
    _turn.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    _run();
    final t = context.minimalTheme;
    final so = RawStyleOf([widget.style, t.components.spinner], const {});
    final box = so.boxSize(Size.square(widget.size ?? 16));
    final value = widget.value;
    return Semantics(
      label: widget.semanticLabel ?? MinimalLocalizations.of(context).loading,
      value: value == null
          ? null
          : RawWidgetsLocalizations.of(context)
                .formatPercent(value.clamp(0.0, 1.0)),
      child: SizedBox.square(
        dimension: math.min(box.width, box.height),
        child: AnimatedBuilder(
          animation: _turn,
          builder: (context, _) => CustomPaint(
            painter: _RingPainter(
              // In dark mode the stronger hairline: a ring this thin in the
              // hairline's grey all but sinks into the dark ground.
              track:
                  so.backgroundColor ??
                  (t.isLightAppearance ? t.border : t.borderStrong),
              // A wait is no act to take: the default ring turns in the
              // ink, as a loading page's spinner does, never the accent.
              arc:
                  so.foregroundColor ??
                  (widget.tone == MinimalTone.primary
                      ? t.foreground
                      : t.tone(widget.tone).indicator),
              width: widget.strokeWidth,
              start: value == null ? _turn.value : 0,
              sweep: value?.clamp(0.0, 1.0) ?? 0.25,
            ),
          ),
        ),
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  const _RingPainter({
    required this.track,
    required this.arc,
    required this.width,
    required this.start,
    required this.sweep,
  });

  final Color track;
  final Color arc;
  final double width;

  /// Where the arc starts, in turns from the top.
  final double start;

  /// How long the arc is, in turns.
  final double sweep;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = (Offset.zero & size).deflate(width / 2);
    final line = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = width
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(rect, 0, 2 * math.pi, false, line..color = track);
    if (sweep <= 0) return;
    canvas.drawArc(
      rect,
      -math.pi / 2 + start * 2 * math.pi,
      sweep * 2 * math.pi,
      false,
      line..color = arc,
    );
  }

  @override
  bool shouldRepaint(_RingPainter old) =>
      old.track != track ||
      old.arc != arc ||
      old.width != width ||
      old.start != start ||
      old.sweep != sweep;
}

/// A grey shape in place of something that loads: a block, lines of text or a
/// circle.
///
/// A screen reader skips it, so say once that something is loading, as a
/// `MinimalLoadingState` does.
///
/// ```dart
/// MinimalSkeleton.text(lines: 3)
/// ```
class MinimalSkeleton extends StatefulWidget {
  /// A block of [width] and [height].
  const MinimalSkeleton({
    super.key,
    this.width,
    this.height,
    this.shape,
    this.style,
  }) : lines = 1,
       circle = false;

  /// Lines of text, the last one shorter.
  const MinimalSkeleton.text({super.key, this.lines = 3, this.style})
    : width = null,
      height = 10,
      shape = null,
      circle = false;

  /// A circle as wide as [size], for an avatar.
  const MinimalSkeleton.circle({super.key, double size = 32, this.style})
    : width = size,
      height = size,
      shape = null,
      lines = 1,
      circle = true;

  /// Its width; null uses the style's size, or the whole width.
  final double? width;

  /// Its height; null uses the style's size, or 12.
  final double? height;

  /// Its shape; null uses the style's, or small corners.
  final OutlinedBorder? shape;

  /// How many lines of text it stands for.
  final int lines;

  /// Whether it is a circle.
  final bool circle;

  /// Its style, over [MinimalComponentThemes.skeleton].
  ///
  /// Doesn't use `foregroundColor`, `padding`, `textStyle`, `iconSize`,
  /// `overlayColor` and `tapTargetSize`.
  final MinimalStyle? style;

  @override
  State<MinimalSkeleton> createState() => _MinimalSkeletonState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DoubleProperty('width', width, defaultValue: null))
      ..add(DoubleProperty('height', height, defaultValue: null))
      ..add(
        DiagnosticsProperty<MinimalStyle>('style', style, defaultValue: null),
      )
      ..add(
        DiagnosticsProperty<OutlinedBorder>('shape', shape, defaultValue: null),
      )
      ..add(IntProperty('lines', lines))
      ..add(DiagnosticsProperty<bool>('circle', circle));
  }
}

class _MinimalSkeletonState extends State<MinimalSkeleton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulse = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1400),
  );

  late final CurvedAnimation _eased = CurvedAnimation(
    parent: _pulse,
    curve: Curves.easeInOut,
  );

  late final Animation<double> _opacity = Tween<double>(
    begin: 1,
    end: 0.5,
  ).animate(_eased);

  // Run from build: iOS's Reduce Motion arrives as a build, not as a
  // change of dependencies.
  void _run() {
    if (context.minimalStill) {
      if (_pulse.isAnimating || _pulse.value != 0) {
        _pulse
          ..stop()
          ..value = 0;
      }
    } else if (!_pulse.isAnimating) {
      _pulse.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _eased.dispose();
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    _run();
    final t = context.minimalTheme;
    final so = RawStyleOf([widget.style, t.components.skeleton], const {});
    final shape = widget.circle
        ? const CircleBorder()
        : widget.shape ?? so.outlineOr(t, RawCorner.extraSmall, t.shapes.mark);
    // The hairline's grey, not the quiet fill: pulsed down to half, the
    // quiet fill all but vanishes on a white page. In dark mode the stronger
    // hairline's, for the same reason on the dark ground.
    final fill =
        so.backgroundColor ?? (t.isLightAppearance ? t.border : t.borderStrong);
    final rim = so.borderSide(null, t.hairline);
    final face = so.boxSize(
      Size(widget.width ?? double.infinity, widget.height ?? 12),
    );
    final height = widget.height ?? face.height;
    Widget block(double width) => Container(
      width: width,
      height: height,
      decoration: minimalFrame(
        shape,
        fill: fill,
        side: rim,
        shadows: so.lift(t, null),
      ),
    );
    final Widget body;
    if (widget.lines > 1) {
      body = LayoutBuilder(
        builder: (context, box) => Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (var i = 0; i < widget.lines; i++) ...[
              if (i > 0) const SizedBox.square(dimension: MinimalSpacing.s8),
              block(
                i == widget.lines - 1 ? box.maxWidth * 0.6 : double.infinity,
              ),
            ],
          ],
        ),
      );
    } else {
      body = block(widget.width ?? face.width);
    }
    return ExcludeSemantics(
      child: FadeTransition(
        opacity: _opacity,
        child: LimitedBox(
          maxWidth: widget.width ?? (face.width.isFinite ? face.width : 160),
          child: body,
        ),
      ),
    );
  }
}

/// How much of something is used, such as storage: a label, the value and a
/// bar. The bar gets the warning colour from [warningAt] and is red from
/// [destructiveAt].
///
/// For several parts in one bar use [MinimalMeter.parts]; for work that is
/// running, a `MinimalLinearProgressIndicator`.
///
/// ```dart
/// MinimalMeter(label: Text('Storage'), value: 7.2, max: 10, valueLabel: '7.2 of 10 GB', warningAt: 0.8)
/// ```
class MinimalMeter extends StatelessWidget {
  /// A meter that shows [value] of [max].
  const MinimalMeter({
    super.key,
    required this.label,
    required this.value,
    this.max = 1,
    this.valueLabel,
    this.warningAt,
    this.destructiveAt,
    this.style,
  }) : assert(max > 0, 'a meter holds something'),
       assert(
         warningAt == null || (warningAt >= 0 && warningAt <= 1),
         'warningAt is a fraction, 0..1',
       ),
       assert(
         destructiveAt == null || (destructiveAt >= 0 && destructiveAt <= 1),
         'destructiveAt is a fraction, 0..1',
       ),
       parts = null,
       total = null,
       freeLabel = null,
       formatValue = null,
       legend = false,
       onActivePartChanged = null;

  /// A meter with several [parts] in one bar, and a row for each of them below.
  /// A part can be picked with the mouse, a tap or the arrow keys.
  ///
  /// ```dart
  /// MinimalMeter.parts(const [RawMeterPart('Photos', 84.2), RawMeterPart('Videos', 61)], label: const Text('Storage'), total: 256, freeLabel: 'Free', formatValue: (value) => '$value GB')
  /// ```
  const MinimalMeter.parts(
    List<RawMeterPart> this.parts, {
    super.key,
    required this.label,
    this.total,
    this.freeLabel,
    this.formatValue,
    this.legend = true,
    this.onActivePartChanged,
    this.valueLabel,
    this.style,
  }) : value = 0,
       max = 1,
       warningAt = null,
       destructiveAt = null;

  /// The parts; null for a meter with one [value].
  final List<RawMeterPart>? parts;

  /// How much the [parts] are a share of. When null, or less than their sum, it
  /// is their sum.
  final double? total;

  /// The label of what is left of [total], such as "Free"; null doesn't list
  /// it.
  final String? freeLabel;

  /// Makes the text for the value of one of [parts], such as "84.2 GB"; null
  /// shows only the number.
  final String Function(double value)? formatValue;

  /// Whether each of [parts] has a row under the bar, with its name and value.
  final bool legend;

  /// Called with the index of the part that is picked, with the length of
  /// [parts] for what is free, and with null for none.
  final ValueChanged<int?>? onActivePartChanged;

  /// The label, which says what it measures.
  final Widget label;

  /// How much is used.
  final double value;

  /// The most that can be used.
  final double max;

  /// The value as text, such as "7.2 of 10 GB". When null, the percentage; with
  /// [parts], nothing.
  final String? valueLabel;

  /// The share, from 0 to 1, from which the bar has the warning colour; null
  /// for never.
  final double? warningAt;

  /// The share, from 0 to 1, from which the bar is red; null for never.
  final double? destructiveAt;

  /// Its style, over [MinimalComponentThemes.meter]. `backgroundColor` is the
  /// empty bar, `foregroundColor` the used part; [parts] have colours of their
  /// own.
  ///
  /// Doesn't use `padding`, `iconSize`, `depth`, `shadows`, `overlayColor` and
  /// `tapTargetSize`.
  final MinimalStyle? style;

  static const double _height = 6;

  @override
  Widget build(BuildContext context) {
    if (parts != null) return _PartsMeter(this);
    final t = context.minimalTheme;
    final so = RawStyleOf([style, t.components.meter], const {});
    final f = (value / max).clamp(0.0, 1.0);
    final danger = destructiveAt;
    final warn = warningAt;
    final fill = danger != null && f >= danger
        ? t.destructive
        : warn != null && f >= warn
        ? t.warning
        : so.foregroundColor ?? t.foreground;
    final reading =
        valueLabel ?? RawWidgetsLocalizations.of(context).formatPercent(f);
    final shape = minimalTrackOutline(t, so);
    final rim = so.borderSide(null, t.hairline);
    final bar = so.boxSize(const Size(double.infinity, _height));
    final duration = MinimalMotion.of(context).base;
    return Semantics(
      container: true,
      label: minimalSlotText(label),
      value: reading,
      child: ExcludeSemantics(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // The reading stands at the end of the label's line, or under
            // it where the two don't fit beside each other.
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.end,
              spacing: MinimalSpacing.s8,
              children: [
                minimalText(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: so.text(t.bodySmall, t.mutedForeground),
                ),
                Text(reading, style: so.text(t.mono, t.foreground)),
              ],
            ),
            const SizedBox.square(dimension: MinimalSpacing.s8),
            Container(
              height: bar.height,
              width: bar.width.isFinite ? bar.width : null,
              decoration: minimalFrame(
                shape,
                fill: so.backgroundColor ?? t.border,
                side: rim,
              ),
              child: minimalClip(
                shape,
                child: AnimatedFractionallySizedBox(
                  duration: duration,
                  curve: MinimalMotion.of(context).curve,
                  alignment: AlignmentDirectional.centerStart,
                  widthFactor: f,
                  child: ColoredBox(color: fill),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<Widget>('label', label))
      ..add(DoubleProperty('value', value))
      ..add(DoubleProperty('max', max, defaultValue: 1))
      ..add(StringProperty('valueLabel', valueLabel, defaultValue: null))
      ..add(DoubleProperty('warningAt', warningAt, defaultValue: null))
      ..add(DoubleProperty('destructiveAt', destructiveAt, defaultValue: null))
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
      )
      ..add(
        DiagnosticsProperty<MinimalStyle>('style', style, defaultValue: null),
      );
  }
}

// A meter of several parts: its label and reading, the parts in their track, and
// a ruled row for each.
class _PartsMeter extends StatelessWidget {
  const _PartsMeter(this.meter);

  final MinimalMeter meter;

  // The track's height, the gap between two parts, and the least a part is
  // drawn at.
  static const double _height = 8, _gap = 2, _least = 3;

  @override
  Widget build(BuildContext context) {
    final t = context.minimalTheme;
    final so = RawStyleOf([meter.style, t.components.meter], const {});
    final bar = so.boxSize(const Size(double.infinity, _height));
    final said = meter.valueLabel;
    return RawPartsMeter(
      parts: meter.parts!,
      total: meter.total,
      freeLabel: meter.freeLabel,
      formatValue: meter.formatValue,
      onActivePartChanged: meter.onActivePartChanged,
      semanticLabel: minimalSlotText(meter.label) ?? '',
      motion: RawMotion.timed(duration: t.motion.slow, curve: t.motion.curve),
      builder: (context, details) => Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.end,
            spacing: MinimalSpacing.s8,
            children: [
              minimalText(
                meter.label,
                style: so.text(t.bodySmall, t.mutedForeground),
              ),
              if (said != null)
                Text(said, style: so.text(t.mono, t.foreground)),
            ],
          ),
          RawPartsMeterBar(
            child: Padding(
              // More to point at than the track itself.
              padding: const EdgeInsets.symmetric(vertical: MinimalSpacing.s8),
              child: SizedBox(
                height: bar.height,
                width: bar.width,
                child: LayoutBuilder(
                  builder: (context, box) =>
                      _track(context, details, so, box.maxWidth),
                ),
              ),
            ),
          ),
          if (meter.legend) _legend(context, details, so),
        ],
      ),
    );
  }

  Color _colorOf(MinimalThemeData t, RawPartsMeterDetails details, int i) =>
      details.parts[i].color ?? minimalChartPalette(t, count: i + 1).last;

  Widget _track(
    BuildContext context,
    RawPartsMeterDetails details,
    RawStyleOf so,
    double width,
  ) {
    final t = context.minimalTheme;
    final motion = MinimalMotion.of(context);
    final piece = so.outlineOr(
      t,
      RawCorner.extraSmall,
      RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(MinimalSegmentBar.cornerOf(t)),
      ),
    );
    final active = details.active;
    Widget at(int? index, double start, double end, Color color) =>
        PositionedDirectional(
          start: start,
          width: math.max(0, end - start),
          top: 0,
          bottom: 0,
          child: AnimatedOpacity(
            opacity: active == null || active == index ? 1 : .28,
            duration: motion.base,
            curve: motion.curve,
            child: DecoratedBox(
              decoration: minimalFrame(
                piece,
                fill: color,
                side: index == null || index == details.parts.length
                    ? so.borderSide(null, t.hairline)
                    : BorderSide.none,
              ),
            ),
          ),
        );
    final pieces = <Widget>[];
    var from = 0.0;
    for (final (i, part) in details.parts.indexed) {
      if (part.share <= 0) continue;
      final start = math.max(from, part.start * width);
      final end = math.max(
        start + _least,
        math.min((part.start + part.share) * width - _gap, width),
      );
      from = end + _gap;
      pieces.add(at(i, start, end, _colorOf(t, details, i)));
    }
    // What is free, or only empty, is the track after them.
    if (from < width) {
      pieces.add(
        at(
          details.free == null ? null : details.parts.length,
          from,
          width,
          so.backgroundColor ?? t.border,
        ),
      );
    }
    return Stack(children: pieces);
  }

  Widget _legend(
    BuildContext context,
    RawPartsMeterDetails details,
    RawStyleOf so,
  ) {
    final t = context.minimalTheme;
    final scaler = MediaQuery.textScalerOf(context);
    final motion = MinimalMotion.of(context);
    final all = [...details.parts, ?details.free];
    final swatch = scaler.scale(8);
    Widget row(int i) {
      final free = i == details.parts.length;
      final picked = details.active == i;
      return RawPartsMeterItem(
        index: i,
        child: AnimatedContainer(
          duration: motion.base,
          constraints: BoxConstraints(
            minHeight: math.max(32, minimalTapTargetHeight(context)),
          ),
          padding: const EdgeInsets.symmetric(vertical: MinimalSpacing.s4),
          decoration: BoxDecoration(
            color: t.muted.withValues(alpha: picked ? t.muted.a : 0),
            border: Border(bottom: t.rule),
          ),
          foregroundDecoration: minimalStateLayer(
            t,
            const RoundedRectangleBorder(),
            {
              if (picked && details.states.contains(WidgetState.focused))
                WidgetState.focused,
            },
            inside: true,
          ),
          child: Row(
            children: [
              const SizedBox.square(dimension: MinimalSpacing.s4),
              Container(
                width: swatch,
                height: swatch,
                decoration: BoxDecoration(
                  color: free ? null : _colorOf(t, details, i),
                  // What is free is an empty place, as in the bar.
                  border: free
                      ? Border.fromBorderSide(
                          minimalLineSide(t.input, t.borderWidth),
                        )
                      : null,
                  borderRadius: BorderRadius.circular(
                    MinimalSegmentBar.cornerOf(t),
                  ),
                ),
              ),
              const SizedBox.square(dimension: MinimalSpacing.s8),
              // The value goes under its name where both have no room.
              Expanded(
                child: Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: MinimalSpacing.s8,
                  children: [
                    Text(
                      all[i].label,
                      style: so.text(t.bodySmall, t.foreground),
                    ),
                    Text(
                      all[i].valueText,
                      style: so.text(
                        t.mono,
                        picked ? t.foreground : t.mutedForeground,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox.square(dimension: MinimalSpacing.s4),
            ],
          ),
        ),
      );
    }

    return LayoutBuilder(
      builder: (context, box) {
        const gap = MinimalSpacing.s24;
        final two = box.maxWidth >= scaler.scale(184) * 2 + gap;
        return Wrap(
          spacing: gap,
          children: [
            for (var i = 0; i < all.length; i++)
              SizedBox(
                width: two ? (box.maxWidth - gap) / 2 : box.maxWidth,
                child: row(i),
              ),
          ],
        );
      },
    );
  }
}
