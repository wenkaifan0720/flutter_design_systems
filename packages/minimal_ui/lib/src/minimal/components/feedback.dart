/// Work in flight and space left: a spinner, skeletons and a meter.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import 'package:ui_core/ui_core.dart';

import '../component_themes.dart';
import '../helpers/styled.dart';
import '../localizations.dart';
import '../helpers/slots.dart';
import '../theme.dart';
import 'tag.dart';

/// A circular progress indicator in the current [tone].
///
/// With [value], the arc shows the fraction complete. Without a value, a
/// quarter arc turns once a second unless reduced motion is enabled.
///
/// ```dart
/// MinimalCircularProgressIndicator(semanticLabel: 'Syncing')
/// ```
class MinimalCircularProgressIndicator extends StatefulWidget {
  /// A spinning ring.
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

  /// The fraction done, 0..1; null while the total is unknown.
  final double? value;

  /// What a screen reader hears; null says the localized "Loading".
  final String? semanticLabel;

  /// Its diameter; null takes the style's, else 16.
  final double? size;

  /// Its ring's width.
  final double strokeWidth;

  /// Its colour: one of the tones. `primary`, the default, is the full text colour (a
  /// wait never wears the accent); a status tone its own colour.
  final MinimalTone tone;

  /// The ring's style, over `components.spinner`: `fill` is the track (the
  /// hairline's grey, in dark mode the stronger one, unless given),
  /// `foreground` the arc (the tone's unless given), and `minimumSize`,
  /// `maximumSize` and `fixedSize` the diameter (the shorter side of what
  /// they hold).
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
      value: value == null ? null : '${(value.clamp(0.0, 1.0) * 100).round()}%',
      child: SizedBox.square(
        dimension: math.min(box.width, box.height),
        child: AnimatedBuilder(
          animation: _turn,
          builder: (context, _) => CustomPaint(
            painter: _RingPainter(
              // By night the stronger hairline: a ring this thin in the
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

  /// How much of the ring it covers, in turns.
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

/// A placeholder in the shape of what is loading — a line of text, an
/// avatar, a card — so the page keeps its layout while it waits: the
/// hairline's grey (in dark mode the stronger hairline's), pulsing gently
/// (still under reduced motion). [MinimalSkeleton]
/// is a block on the `shapes.mark` step; [MinimalSkeleton.text] a run of
/// lines, the last one shorter; [MinimalSkeleton.circle] an avatar's circle.
/// Skeletons are silent to a screen reader: announce the wait once, around
/// them (a `MinimalLoadingState`, or a Semantics label on their column).
///
/// ```dart
/// MinimalSkeleton.text(lines: 3)
/// ```
class MinimalSkeleton extends StatefulWidget {
  /// A block [width] by [height].
  const MinimalSkeleton({
    super.key,
    this.width,
    this.height,
    this.shape,
    this.style,
  }) : lines = 1,
       circle = false;

  /// [lines] lines of text, a body's line apart, the last at 60%.
  const MinimalSkeleton.text({super.key, this.lines = 3, this.style})
    : width = null,
      height = 10,
      shape = null,
      circle = false;

  /// A circle [size] across: an avatar loading.
  const MinimalSkeleton.circle({super.key, double size = 32, this.style})
    : width = size,
      height = size,
      shape = null,
      lines = 1,
      circle = true;

  /// Null fills the available width.
  final double? width;

  /// Its height; null takes the style's, else 12. A run of text's lines
  /// are 10 tall.
  final double? height;

  /// The block's outline; null takes `shapes.mark`.
  final OutlinedBorder? shape;

  /// How many lines of text it stands for.
  final int lines;

  /// Whether it is a circle.
  final bool circle;

  /// The block's style, over `components.skeleton`: `fill` is the grey
  /// (the hairline's unless given), `shape`, `borderRadius` and `corners`
  /// its outline (a [shape] given, or a circle's, wins), `side` (or
  /// `edge`) a border round it, `shadows` and `depth` a lift, and
  /// `minimumSize`, `maximumSize` and `fixedSize` a block's size where
  /// [width] and [height] leave it.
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
    // quiet fill all but vanishes on a white page. By night the stronger
    // hairline's, for the same reason on the dark ground.
    final fill =
        so.backgroundColor ?? (t.isLightAppearance ? t.border : t.borderStrong);
    final rim = so.borderSide(null, t.hairline);
    final face = so.boxSize(
      Size(widget.width ?? double.infinity, widget.height ?? 12),
    );
    final height = widget.height ?? face.height;
    Widget block(double? width) => Container(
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
                i == widget.lines - 1 && box.maxWidth.isFinite
                    ? box.maxWidth * 0.6
                    : null,
              ),
            ],
          ],
        ),
      );
    } else {
      body = block(widget.width ?? (face.width.isFinite ? face.width : null));
    }
    return ExcludeSemantics(
      child: FadeTransition(opacity: _opacity, child: body),
    );
  }
}

/// How full something is against its limit — storage used, seats taken, a
/// budget spent: [label] and the reading ([valueLabel], else the
/// percentage in mono) over a 6 px bar (`shapes.pill`). The fill is the
/// colour while all is well, turns the warning colour from [warningAt] and the
/// danger colour from [destructiveAt], so the bar says when to act. Unlike a
/// progress bar it is not work in flight: it does not move on its own.
///
/// ```dart
/// MinimalMeter(label: Text('Storage'), value: 7.2, max: 10, valueLabel: '7.2 of 10 GB', warningAt: 0.8)
/// ```
class MinimalMeter extends StatelessWidget {
  /// A meter showing [value] of [max].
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
       );

  /// What it measures.
  final Widget label;

  /// How much.
  final double value;

  /// The most it holds.
  final double max;

  /// The reading as words ("7.2 of 10 GB"); null prints the percentage.
  final String? valueLabel;

  /// The fraction (0..1) from which the fill warns.
  final double? warningAt;

  /// The fraction (0..1) from which the fill is danger.
  final double? destructiveAt;

  /// The meter's style, over `components.meter`: `fill` is the track (the
  /// hairline's grey unless given), `foreground` the fill while all is well
  /// (the warning and danger colours still say when to act), `shape`,
  /// `borderRadius` and `corners` the bar's outline, `side` (or `edge`)
  /// a border round it, `minimumSize`, `maximumSize` and `fixedSize` its
  /// height (and width, where finite), and `textStyle` merges over the
  /// label's and the reading's type.
  final MinimalStyle? style;

  static const double _height = 6;

  @override
  Widget build(BuildContext context) {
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
    final reading = valueLabel ?? '${(f * 100).round()}%';
    final shape = so.outlineOr(t, RawCorner.full, t.shapes.pill);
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
      ..add(
        DiagnosticsProperty<MinimalStyle>('style', style, defaultValue: null),
      );
  }
}
