import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/scheduler.dart' show SchedulerBinding;
import 'package:flutter/widgets.dart';

import '../../chrome_metrics.dart';
import '../../parts/face.dart';
import '../../parts/styled.dart';
import '../../theme.dart';

import 'package:ui_core/ui_core.dart';

/// A progress bar, filled up to [value]. Without a value a part of it moves
/// along the bar, or stays at the start under Reduce Motion. A screen reader
/// reads the [label] with the percentage.
///
/// ```dart
/// FrostedLinearProgressIndicator(value: 0.6, label: 'Uploading')
/// ```
class FrostedLinearProgressIndicator extends StatefulWidget {
  /// A progress bar filled up to [value].
  const FrostedLinearProgressIndicator({
    required this.label,
    this.value,
    this.valueLabel,
    this.minHeight = FrostedChromeMetrics.sliderTrack,
    this.style,
    super.key,
  }) : assert(value == null || (value >= 0 && value <= 1));

  /// How much is done, from 0 to 1; null when it isn't known.
  final double? value;

  /// Its name for a screen reader.
  final String label;

  /// What a screen reader reads as the value; null reads the percentage.
  final String? valueLabel;

  /// The height.
  final double minHeight;

  /// Its style, over [FrostedComponentThemes.progress], for its surface, its
  /// size, its text and its icons.
  ///
  /// Also uses `overlayColor`.
  final FrostedStyle? style;

  @override
  State<FrostedLinearProgressIndicator> createState() =>
      _FrostedLinearProgressIndicatorState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<FrostedStyle>('style', style, defaultValue: null),
    );
    properties
      ..add(DoubleProperty('value', value, defaultValue: null))
      ..add(StringProperty('label', label))
      ..add(StringProperty('valueLabel', valueLabel, defaultValue: null))
      ..add(
        DoubleProperty(
          'minHeight',
          minHeight,
          defaultValue: FrostedChromeMetrics.sliderTrack,
        ),
      );
  }
}

class _FrostedLinearProgressIndicatorState
    extends State<FrostedLinearProgressIndicator>
    with SingleTickerProviderStateMixin {
  late final AnimationController _run = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1600),
  );

  // Run while the value is unknown and anything moves. Called from build:
  // iOS's Reduce Motion builds this again but calls no
  // didChangeDependencies.
  void _sync() {
    final moves = FrostedMotion.of(context).moves;
    if (widget.value == null && moves) {
      if (!_run.isAnimating) _run.repeat();
    } else {
      _run.stop();
    }
  }

  @override
  void dispose() {
    _run.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => FrostedStyled.surface(
    layers: [widget.style, FrostedTheme.of(context).components.progress],
    child: _buildPart(context),
  );

  Widget _buildPart(BuildContext context) {
    _sync();
    final t = context.frostedTheme;
    final motion = FrostedMotion.of(context);
    final h = widget.minHeight;
    final end = Radius.circular(h / 2);
    final value = widget.value;
    // An app's outline for the track: the fill runs concentric inside it,
    // the track's side less (it pushes the fill in); nothing given, the
    // look's round ends.
    final track = FrostedStyleLayers(
      widget.style,
      t.components.progress,
      const <WidgetState>{},
      t,
    );
    final fillCut = track.within(
      FrostedCorners.full,
      alwaysRound: true,
      own: h / 2,
      by: frostedSideWidth(track.side),
      height: h,
    );
    final band = FrostedGlass(
      material: FrostedMaterial.paint,
      radius: BorderRadius.all(end),
      shape: fillCut,
      gradients: [t.hues.iris.band],
    );
    final Widget fill = value == null
        ? AnimatedBuilder(
            animation: _run,
            builder: (context, _) =>
                _Running(phase: motion.moves ? _run.value : 0, child: band),
          )
        : TweenAnimationBuilder<double>(
            tween: Tween(end: value),
            duration: motion.base,
            curve: motion.curve,
            builder: (context, v, _) => FractionallySizedBox(
              alignment: AlignmentDirectional.centerStart,
              widthFactor: v,
              child: band,
            ),
          );
    return RawProgressSemantics(
      semanticLabel: widget.label,
      value: value,
      semanticValue: widget.valueLabel,
      child: SizedBox(
        height: h,
        child: FrostedGlass(
          material: FrostedMaterial.paint,
          radius: BorderRadius.all(end),
          color: t.glass.track,
          ring: t.glass.trackEdge,
          clipChild: true,
          child: SizedBox(height: h, width: double.infinity, child: fill),
        ),
      ),
    );
  }
}

/// What moves along the bar when the progress isn't known. It is a
/// third of the length.
class _Running extends StatelessWidget {
  const _Running({required this.phase, required this.child});

  final double phase;
  final Widget child;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final w = box.maxWidth;
      final len = w / 3;
      final start = -len + (w + len) * Curves.easeInOut.transform(phase);
      return Stack(
        clipBehavior: Clip.hardEdge,
        children: [
          PositionedDirectional(
            start: start,
            top: 0,
            bottom: 0,
            width: len,
            child: child,
          ),
        ],
      );
    },
  );
}

/// A progress ring, filled up to [value]. Without a value a part of it turns,
/// or stays still under Reduce Motion. A screen reader reads the [label], or
/// "Loading", with the percentage.
///
/// ```dart
/// FrostedCircularProgressIndicator(value: 0.25, label: 'Syncing')
/// ```
class FrostedCircularProgressIndicator extends StatefulWidget {
  /// A progress ring filled up to [value].
  const FrostedCircularProgressIndicator({
    this.value,
    this.label,
    this.valueLabel,
    this.size = FrostedChromeMetrics.loadingRing,
    this.strokeWidth = FrostedChromeMetrics.loadingStroke,
    this.style,
    super.key,
  }) : assert(value == null || (value >= 0 && value <= 1));

  /// How much is done, from 0 to 1; null when it isn't known.
  final double? value;

  /// Its name for a screen reader; null reads "Loading".
  final String? label;

  /// What a screen reader reads as the value; null reads the percentage.
  final String? valueLabel;

  /// The width of the ring.
  final double size;

  /// The width of its line.
  final double strokeWidth;

  /// Its style, over [FrostedComponentThemes.progress], for the surface round
  /// it, its text and its icons.
  final FrostedStyle? style;

  @override
  State<FrostedCircularProgressIndicator> createState() =>
      _FrostedCircularProgressIndicatorState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<FrostedStyle>('style', style, defaultValue: null),
    );
    properties
      ..add(DoubleProperty('value', value, defaultValue: null))
      ..add(StringProperty('label', label, defaultValue: null))
      ..add(StringProperty('valueLabel', valueLabel, defaultValue: null))
      ..add(
        DoubleProperty(
          'size',
          size,
          defaultValue: FrostedChromeMetrics.loadingRing,
        ),
      )
      ..add(
        DoubleProperty(
          'strokeWidth',
          strokeWidth,
          defaultValue: FrostedChromeMetrics.loadingStroke,
        ),
      );
  }
}

class _FrostedCircularProgressIndicatorState
    extends State<FrostedCircularProgressIndicator>
    with SingleTickerProviderStateMixin {
  late final AnimationController _turn = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 1),
  );

  // Turn while the value is unknown and anything moves; from build, as the
  // linear indicator's.
  void _sync() {
    if (widget.value == null && FrostedMotion.of(context).moves) {
      if (!_turn.isAnimating) _turn.repeat();
    } else {
      _turn.stop();
    }
  }

  @override
  void dispose() {
    _turn.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => FrostedStyled(
    layers: [widget.style, FrostedTheme.of(context).components.progress],
    child: _buildPart(context),
  );

  Widget _buildPart(BuildContext context) {
    _sync();
    final t = context.frostedTheme;
    final motion = FrostedMotion.of(context);
    final value = widget.value;
    Widget ring(double sweep) => CustomPaint(
      size: Size.square(widget.size),
      painter: _ArcPainter(
        // The groove: lit glass, white light in light mode, the dark glass's
        // own in dark mode.
        track: t.isDark ? const Color(0x24FFFFFF) : const Color(0xCCFFFFFF),
        arc: t.hues.iris.band.colors,
        sweep: sweep,
        width: widget.strokeWidth,
      ),
    );
    final Widget face = value == null
        ? RotationTransition(turns: _turn, child: ring(0.25))
        : TweenAnimationBuilder<double>(
            tween: Tween(end: value),
            duration: motion.base,
            curve: motion.curve,
            builder: (context, v, _) => ring(v),
          );
    return RawProgressSemantics(
      semanticLabel:
          widget.label ?? RawWidgetsLocalizations.of(context).loadingLabel,
      value: value,
      semanticValue: widget.valueLabel,
      child: SizedBox.square(dimension: widget.size, child: face),
    );
  }
}

class _ArcPainter extends CustomPainter {
  const _ArcPainter({
    required this.track,
    required this.arc,
    required this.sweep,
    required this.width,
  });

  final Color track;

  /// The colours of the ring, from the top.
  final List<Color> arc;

  /// How much of the ring is filled.
  final double sweep;
  final double width;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Rect.fromLTWH(
      width / 2,
      width / 2,
      size.width - width,
      size.height - width,
    );
    canvas.drawArc(
      rect,
      0,
      math.pi * 2,
      false,
      Paint()
        ..color = track
        ..style = PaintingStyle.stroke
        ..strokeWidth = width,
    );
    if (sweep <= 0) return;
    // The band runs the arc's length, from its start at the top to its end.
    final band = RawSweepGradient(
      colors: arc,
      endAngle: math.pi * 2 * sweep.clamp(.01, 1),
      transform: const GradientRotation(-math.pi / 2),
    ).createShader(rect);
    // The arc's glow, then the arc: light shining in the groove.
    for (final glow in [true, false]) {
      canvas.drawArc(
        rect,
        -math.pi / 2,
        math.pi * 2 * sweep,
        false,
        Paint()
          ..shader = band
          ..style = PaintingStyle.stroke
          ..strokeWidth = glow ? width * 2 : width
          ..strokeCap = StrokeCap.round
          ..maskFilter = glow
              ? const MaskFilter.blur(BlurStyle.normal, 3)
              : null,
      );
    }
  }

  @override
  bool shouldRepaint(_ArcPainter old) =>
      old.track != track ||
      !listEquals(old.arc, arc) ||
      old.sweep != sweep ||
      old.width != width;
}

/// A placeholder in the shape of content that still loads, with a light that
/// moves over it, or none under Reduce Motion. All of them on a page move
/// together.
///
/// [FrostedSkeleton.text] is for lines of text, and [FrostedSkeleton.circle]
/// for an avatar. A screen reader doesn't read it, so tell it elsewhere that
/// the page loads.
///
/// ```dart
/// FrostedSkeleton(width: 120, height: 16)
/// ```
///
/// ```dart
/// FrostedSkeleton.text(lines: 3)
/// ```
///
/// ```dart
/// FrostedSkeleton.circle(size: 40)
/// ```
class FrostedSkeleton extends StatelessWidget {
  /// A block with a [width] and a [height]. Without a [shape] it has the small
  /// corners of the theme.
  const FrostedSkeleton({
    this.width,
    this.height = 16,
    this.shape,
    this.style,
    super.key,
  }) : lines = 0;

  /// Several [lines] of text, of which the last is shorter.
  const FrostedSkeleton.text({this.lines = 3, this.style, super.key})
    : width = null,
      height = 12,
      shape = null,
      assert(lines > 0, 'A text skeleton has at least one line.');

  /// A circle for an avatar.
  const FrostedSkeleton.circle({double size = 40, this.style, super.key})
    : width = size,
      height = size,
      shape = const CircleBorder(),
      lines = 0;

  /// The width; null uses the whole width, or 160 in a [Row].
  final double? width;

  /// The height.
  final double height;

  /// The shape; null uses the small corners of the theme, and round ends for
  /// text.
  final OutlinedBorder? shape;

  /// How many lines of text it is for.
  final int lines;

  /// Its style, over [FrostedComponentThemes.skeleton], for the surface round
  /// it, its text and its icons.
  final FrostedStyle? style;

  @override
  Widget build(BuildContext context) => FrostedStyled(
    layers: [style, FrostedTheme.of(context).components.skeleton],
    child: _buildPart(context),
  );

  Widget _buildPart(BuildContext context) {
    final t = context.frostedTheme;
    Widget bone(double? w, OutlinedBorder outline) => _Bone(
      width: w,
      height: height,
      shape: outline,
      color: t.isDark ? const Color(0x12FFFFFF) : t.glass.fill,
      edge: t.isDark ? t.glass.edge : FrostedChromeMetrics.litEdge,
      light: t.isDark ? const Color(0x29FFFFFF) : const Color(0xF2FFFFFF),
    );
    if (lines > 0) {
      return ExcludeSemantics(
        child: LimitedBox(
          maxWidth: 160,
          child: LayoutBuilder(
            builder: (context, box) => Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              spacing: FrostedSpacing.s8,
              children: [
                for (var i = 0; i < lines; i++)
                  bone(
                    i == lines - 1 && lines > 1 ? box.maxWidth * .6 : null,
                    const StadiumBorder(),
                  ),
              ],
            ),
          ),
        ),
      );
    }
    return ExcludeSemantics(
      child: bone(
        width,
        shape ?? FrostedStyleLayers.moved(t, FrostedCorners.small),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<FrostedStyle>('style', style, defaultValue: null),
    );
    properties
      ..add(DoubleProperty('width', width))
      ..add(DoubleProperty('height', height))
      ..add(DiagnosticsProperty<OutlinedBorder>('shape', shape))
      ..add(IntProperty('lines', lines));
  }
}

/// One placeholder with its light.
class _Bone extends StatefulWidget {
  const _Bone({
    required this.width,
    required this.height,
    required this.shape,
    required this.color,
    required this.edge,
    required this.light,
  });

  final double? width;
  final double height;
  final OutlinedBorder shape;
  final Color color;

  /// The colour of its border.
  final Color edge;
  final Color light;

  @override
  State<_Bone> createState() => _BoneState();
}

class _BoneState extends State<_Bone> with SingleTickerProviderStateMixin {
  static const _period = Duration(milliseconds: 1600);

  /// When the first placeholder on the page appeared, so that all have their
  /// light at the same place. It starts anew when none is left.
  static Duration? _epoch;
  static int _shown = 0;

  late final AnimationController _light = AnimationController(
    vsync: this,
    duration: _period,
  );

  @override
  void initState() {
    super.initState();
    _shown++;
  }

  // The light runs while anything moves, in phase with the page's other
  // bones, and rests at its start when nothing does. Called from build:
  // iOS's Reduce Motion builds this again but calls no
  // didChangeDependencies.
  void _sync() {
    if (FrostedMotion.of(context).moves) {
      if (!_light.isAnimating) {
        final now = SchedulerBinding.instance.currentSystemFrameTimeStamp;
        final since = now - (_epoch ??= now);
        _light.value =
            (since.inMicroseconds % _period.inMicroseconds) /
            _period.inMicroseconds;
        _light.repeat();
      }
    } else if (_light.isAnimating || _light.value != 0) {
      _light.stop();
      _light.value = 0;
    }
  }

  @override
  void dispose() {
    if (--_shown == 0) _epoch = null;
    _light.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    _sync();
    final block = DecoratedBox(
      decoration: ShapeDecoration(
        shape: widget.shape.copyWith(side: BorderSide(color: widget.edge)),
        color: widget.color,
      ),
      child: LimitedBox(
        maxWidth: widget.width ?? 160,
        child: SizedBox(
          width: widget.width ?? double.infinity,
          height: widget.height,
        ),
      ),
    );
    return RepaintBoundary(
      child: AnimatedBuilder(
        animation: _light,
        child: block,
        builder: (context, block) {
          final moving = _light.isAnimating;
          if (!moving) return block!;
          final x = -1.5 + 3 * _light.value;
          return ClipPath(
            clipper: ShapeBorderClipper(shape: widget.shape),
            child: CustomPaint(
              foregroundPainter: _MovingLight(widget.light, x),
              child: block,
            ),
          );
        },
      ),
    );
  }
}

/// A band of light across a skeleton, its middle at [x]: -1 is the left edge, 1 the right.
class _MovingLight extends CustomPainter {
  const _MovingLight(this.color, this.x);

  final Color color;
  final double x;

  @override
  void paint(Canvas canvas, Size size) {
    final box = Offset.zero & size, moved = Offset(x * size.width / 2, 0);
    // The canvas moves and not the gradient, which a browser would keep once for
    // every place.
    canvas
      ..save()
      ..translate(moved.dx, 0)
      ..drawRect(
        box.shift(-moved),
        Paint()
          ..shader = RawLinearGradient(
            begin: const Alignment(-.6, 0),
            end: const Alignment(.6, 0),
            colors: [
              color.withValues(alpha: 0),
              color.withValues(alpha: .55),
              color.withValues(alpha: 0),
            ],
          ).createShader(box),
      )
      ..restore();
  }

  @override
  bool shouldRepaint(_MovingLight old) => old.color != color || old.x != x;
}
