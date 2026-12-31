/// The loading indicator, and pulling down to refresh.
library;

import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/physics.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart' show RawProgressSemantics;

import '../parts/shape/graphics/graphics.dart';
import '../parts/shape/library.dart';
import '../internal/shape/library_shapes.g.dart';
import '../internal/tokens/behavior.g.dart';
import '../internal/tokens/loading_indicator_tokens.g.dart';
import '../motion.dart';
import '../component_themes.dart';
import '../elevation.dart';
import '../strings.dart';
import '../theme.dart';
import '../parts/style_layers.dart';

// ---------------------------------------------------------------------------
// Geometry, built once
// ---------------------------------------------------------------------------

/// The shapes of the indicator and the size at which they fit.
class _Sequence {
  _Sequence(List<ExpressiveRoundedPolygon> polygons, {required bool circular})
    : morphs = <ExpressivePolygonMorph>[
        for (var i = 0; i < polygons.length; i++)
          if (i + 1 < polygons.length)
            ExpressivePolygonMorph(
              polygons[i].normalized(),
              polygons[i + 1].normalized(),
            )
          else if (circular)
            ExpressivePolygonMorph(
              polygons[i].normalized(),
              polygons[0].normalized(),
            ),
      ],
      scale = _scaleFactor(polygons) * _activeScale;

  final List<ExpressivePolygonMorph> morphs;
  final double scale;

  static double get _activeScale =>
      ExpressiveLoadingIndicatorTokens.activeSize /
      math.min(
        ExpressiveLoadingIndicatorTokens.containerWidth,
        ExpressiveLoadingIndicatorTokens.containerHeight,
      );

  static double _scaleFactor(List<ExpressiveRoundedPolygon> polygons) {
    var factor = 1.0;
    for (final polygon in polygons) {
      final b = polygon.calculateBounds();
      final m = polygon.calculateMaxBounds();
      final x = (b[2] - b[0]) / (m[2] - m[0]);
      final y = (b[3] - b[1]) / (m[3] - m[1]);
      factor = math.min(factor, math.max(x, y));
    }
    return factor;
  }

  /// The shapes while it isn't known how much is done.
  static final _Sequence indeterminate = _Sequence(<ExpressiveRoundedPolygon>[
    for (final name in ExpressiveLoadingIndicatorBehavior.indeterminateShapes)
      expressiveLibraryPolygon(
        ExpressiveMaterialShape.values.byName(
          name[0].toLowerCase() + name.substring(1),
        ),
      ),
  ], circular: true);

  /// The shapes while the user pulls.
  static final _Sequence determinate = _Sequence(<ExpressiveRoundedPolygon>[
    expressiveRotated(
      expressiveLibraryPolygon(ExpressiveMaterialShape.circle),
      _FullTurn.degrees /
          ExpressiveLoadingIndicatorBehavior.determinateStartDivisor,
    ),
    expressiveLibraryPolygon(ExpressiveMaterialShape.softBurst),
  ], circular: false);
}

/// A full turn.
abstract final class _FullTurn {
  static const degrees = 360.0;
  static const radians = 2 * math.pi;
}

/// How long one shape takes to turn into the next.
double _settleSeconds(SpringDescription spring) {
  const threshold = ExpressiveLoadingIndicatorBehavior.morphVisibilityThreshold;
  final w0 = math.sqrt(spring.stiffness / spring.mass);
  final zeta = spring.damping / (2 * math.sqrt(spring.stiffness * spring.mass));
  if (zeta < 1) {
    final wd = w0 * math.sqrt(1 - zeta * zeta);
    final r = -zeta * w0;
    const c1 = -1 / threshold;
    final c2 = -r * c1 / wd;
    final c = math.sqrt(c1 * c1 + c2 * c2);
    return math.log(1 / c) / r;
  }
  final simulation = SpringSimulation(spring, 0, 1, 0);
  var lo = 0.0;
  var hi = 1.0;
  while ((1 - simulation.x(hi)).abs() > threshold) {
    hi *= 2;
  }
  for (var i = 0; i < 32; i++) {
    final mid = (lo + hi) / 2;
    if ((1 - simulation.x(mid)).abs() > threshold) {
      lo = mid;
    } else {
      hi = mid;
    }
  }
  return hi;
}

/// The shape and the angle at this time.
({int index, double progress, double degrees}) _loadingCycle(
  Duration elapsed,
  SpringDescription spring,
  int shapes,
) {
  final ms = elapsed.inMicroseconds / Duration.microsecondsPerMillisecond;
  const interval = ExpressiveLoadingIndicatorBehavior.morphInterval;
  final k = ms ~/ interval;
  final into = (ms - k * interval) / Duration.millisecondsPerSecond;
  final finished = into >= _settleSeconds(spring);
  final completed = finished ? k + 1 : k;
  final progress = finished ? 0.0 : SpringSimulation(spring, 0, 1, 0).x(into);
  final quarter = ExpressiveLoadingIndicatorBehavior.morphRotationDegrees;
  final resting = (quarter * (1 + completed)) % _FullTurn.degrees;
  final global =
      (ms % ExpressiveLoadingIndicatorBehavior.globalRotation) /
      ExpressiveLoadingIndicatorBehavior.globalRotation *
      _FullTurn.degrees;
  return (
    index: completed % shapes,
    progress: progress,
    degrees: progress * quarter + resting + global,
  );
}

/// The time since the animation has started.
class _TimelineOrigin {
  Duration? _origin;

  Duration elapsed(Duration ticker) => ticker - (_origin ??= ticker);

  void reset() => _origin = null;
}

// ---------------------------------------------------------------------------
// The indicator
// ---------------------------------------------------------------------------

/// A shape that turns and changes while something loads that takes a few
/// seconds.
///
/// For something that takes longer, use an `ExpressiveLinearProgressIndicator`
/// or an `ExpressiveCircularProgressIndicator`.
///
/// ```dart
/// ExpressiveLoadingIndicator(contained: true, semanticLabel: 'Loading recipes')
/// ```
class ExpressiveLoadingIndicator extends StatefulWidget {
  /// An indicator for something that loads. With [progress] it shows how much
  /// is done.
  const ExpressiveLoadingIndicator({
    this.progress,
    this.contained = false,
    this.color,
    this.containerColor,
    this.style,
    this.semanticLabel,
    super.key,
  });

  /// Its style, over [ExpressiveThemeData.loadingIndicatorTheme].
  final ExpressiveComponentThemeData? style;

  /// How much is done, from 0 to 1; null when that isn't known.
  final double? progress;

  /// Whether it has a round background.
  final bool contained;

  /// The colour; the theme's when null.
  final Color? color;

  /// The colour of the background; the theme's when null.
  final Color? containerColor;

  /// The name for a screen reader.
  final String? semanticLabel;

  @override
  State<ExpressiveLoadingIndicator> createState() =>
      _ExpressiveLoadingIndicatorState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        DiagnosticsProperty<ExpressiveComponentThemeData?>(
          'style',
          style,
          defaultValue: null,
        ),
      )
      ..add(DoubleProperty('progress', progress, defaultValue: null))
      ..add(FlagProperty('contained', value: contained, ifTrue: 'contained'))
      ..add(ColorProperty('color', color, defaultValue: null))
      ..add(ColorProperty('containerColor', containerColor, defaultValue: null))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null));
  }
}

class _ExpressiveLoadingIndicatorState extends State<ExpressiveLoadingIndicator>
    with SingleTickerProviderStateMixin {
  final ValueNotifier<Duration> _elapsed = ValueNotifier<Duration>(
    Duration.zero,
  );
  final _TimelineOrigin _origin = _TimelineOrigin();
  Ticker? _ticker;

  /// Whether it stands still because the device reduces motion.
  bool _still = false;

  /// Whether it has checked that already.
  bool _followed = false;

  /// Stops the animation when the device reduces motion.
  void _followReduceMotion() {
    final still = ExpressiveMotion.of(context).reduceMotion;
    if (_followed && still == _still) return;
    _followed = true;
    _still = still;
    _sync();
  }

  void _sync() {
    final moving = widget.progress == null && !_still;
    if (moving && _ticker == null) {
      _origin.reset();
      _ticker = createTicker(
        (elapsed) => _elapsed.value = _origin.elapsed(elapsed),
      )..start();
    } else if (!moving && _ticker != null) {
      _ticker!.dispose();
      _ticker = null;
      _elapsed.value = Duration.zero;
    }
  }

  @override
  void didUpdateWidget(ExpressiveLoadingIndicator oldWidget) {
    super.didUpdateWidget(oldWidget);
    _sync();
  }

  @override
  void dispose() {
    _ticker?.dispose();
    _elapsed.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    _followReduceMotion();
    final t = context.expressiveTheme;
    final visual = t.loadingIndicatorTheme.layeredUnder(widget.style);
    const states = <WidgetState>{};
    final color =
        visual.foregroundColor?.resolve(states) ??
        widget.color ??
        t.colors.role(
          widget.contained
              ? ExpressiveLoadingIndicatorTokens.containedActiveColor
              : ExpressiveLoadingIndicatorTokens.activeIndicatorColor,
        );
    final spring = ExpressiveMotion.of(context).policy.spatial(
      dampingRatio: ExpressiveLoadingIndicatorBehavior.morphDampingRatio,
      stiffness: ExpressiveLoadingIndicatorBehavior.morphStiffness,
    );
    final progress = widget.progress;
    // Its own layer: the morphing shape repaints every frame, its container
    // never.
    Widget indicator = RepaintBoundary(
      child: CustomPaint(
        size: Size(
          visual.iconSize?.resolve(states) ??
              t.density.width(ExpressiveLoadingIndicatorTokens.containerWidth),
          visual.iconSize?.resolve(states) ??
              t.density.height(
                ExpressiveLoadingIndicatorTokens.containerHeight,
              ),
        ),
        painter: _LoadingPainter(
          elapsed: _elapsed,
          progress: progress?.clamp(0.0, 1.0),
          color: color,
          spring: spring,
        ),
      ),
    );
    // Native loading has no content clip: the morph is the painted shape.
    // Keep ShapeDecoration's original circle rasterization at the defaults.
    if (visual.isEmpty) {
      if (widget.contained) {
        indicator = DecoratedBox(
          decoration: ShapeDecoration(
            color:
                widget.containerColor ??
                t.colors.role(
                  ExpressiveLoadingIndicatorTokens.containedContainerColor,
                ),
            shape: t.shapes.of(ExpressiveLoadingIndicatorTokens.containerShape),
          ),
          child: indicator,
        );
      }
    } else {
      indicator = ExpressiveSurface(
        componentStyle: visual,
        shape: widget.contained
            ? t.shapes.of(ExpressiveLoadingIndicatorTokens.containerShape)
            : t.shapes.none,
        color: widget.contained
            ? widget.containerColor ??
                  t.colors.role(
                    ExpressiveLoadingIndicatorTokens.containedContainerColor,
                  )
            : expressiveTransparent,
        child: indicator,
      );
    }
    return RawProgressSemantics(
      semanticLabel: widget.semanticLabel,
      value: progress,
      child: indicator,
    );
  }
}

class _LoadingPainter extends CustomPainter {
  _LoadingPainter({
    required this.elapsed,
    required this.progress,
    required this.color,
    required this.spring,
  }) : super(repaint: elapsed);

  final ValueListenable<Duration> elapsed;
  final double? progress;
  final Color color;
  final SpringDescription spring;

  // The painter's own path, rewritten every frame (never allocated per
  // frame).
  final Path _path = Path();

  @override
  void paint(Canvas canvas, Size size) {
    final p = progress;
    final _Sequence sequence;
    final ExpressivePolygonMorph morph;
    final double at;
    final double degrees;
    if (p == null) {
      sequence = _Sequence.indeterminate;
      final cycle = _loadingCycle(
        elapsed.value,
        spring,
        sequence.morphs.length,
      );
      morph = sequence.morphs[cycle.index];
      at = cycle.progress;
      degrees = cycle.degrees;
    } else {
      // One morph: its index is 0, its progress the value.
      sequence = _Sequence.determinate;
      morph = sequence.morphs.first;
      at = p;
      degrees = -p * ExpressiveLoadingIndicatorBehavior.determinateRotation;
    }
    // The Spacer: a square as tall as the container.
    final side = math.min(size.width, size.height);
    final scale = side * sequence.scale;
    morph.writePath(_path, at, scaleX: scale, scaleY: scale);
    final centre = _path.getBounds().center;
    canvas
      ..save()
      ..translate(size.width / 2, size.height / 2)
      ..rotate(degrees / _FullTurn.degrees * _FullTurn.radians)
      ..translate(-centre.dx, -centre.dy)
      ..drawPath(
        _path,
        Paint()
          ..color = color
          ..isAntiAlias = true,
      )
      ..restore();
  }

  @override
  bool shouldRepaint(_LoadingPainter old) =>
      old.progress != progress ||
      old.color != color ||
      old.spring != spring ||
      old.elapsed != elapsed;
}

// ---------------------------------------------------------------------------
// Pull to refresh
// ---------------------------------------------------------------------------

/// A list that is loaded again when the user pulls it down at its top.
///
/// ```dart
/// ExpressiveRefreshIndicator(onRefresh: reload, child: ListView(children: tasks))
/// ```
class ExpressiveRefreshIndicator extends StatefulWidget {
  /// A list that calls [onRefresh].
  const ExpressiveRefreshIndicator({
    required this.onRefresh,
    required this.child,
    this.semanticLabel,
    this.style,
    super.key,
  });

  /// The style of the indicator, over
  /// [ExpressiveThemeData.loadingIndicatorTheme].
  final ExpressiveComponentThemeData? style;

  /// Loads the list again. The indicator is shown until the `Future` completes.
  /// When null, pulling does nothing.
  final Future<void> Function()? onRefresh;

  /// The list.
  final Widget child;

  /// Whether it can be pulled.
  bool get enabled => onRefresh != null;

  /// Read while it loads; "Refreshing" in the app's language when null.
  final String? semanticLabel;

  @override
  State<ExpressiveRefreshIndicator> createState() =>
      ExpressivePullToRefreshState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        DiagnosticsProperty<ExpressiveComponentThemeData?>(
          'style',
          style,
          defaultValue: null,
        ),
      )
      ..add(
        ObjectFlagProperty<Future<void> Function()?>.has(
          'onRefresh',
          onRefresh,
        ),
      )
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null));
  }
}

/// Refreshes a list from elsewhere, through a `GlobalKey`: call [show].
class ExpressivePullToRefreshState extends State<ExpressiveRefreshIndicator>
    with SingleTickerProviderStateMixin {
  // distanceFraction: the indicator's travel as a fraction of the threshold.
  late final AnimationController _fraction = AnimationController.unbounded(
    vsync: this,
  );
  double _pulled = 0;
  bool _dragging = false;
  bool _refreshing = false;

  double get _threshold => ExpressivePullToRefreshBehavior.positionalThreshold;

  /// Whether it is loading now.
  bool get refreshing => _refreshing;

  @override
  void dispose() {
    _fraction.dispose();
    super.dispose();
  }

  SpringDescription get _spring =>
      ExpressiveMotion.of(context).spring(ExpressiveMotionKey.fastSpatial);

  /// How far the indicator is from the top.
  double _offset() {
    final adjusted = _pulled * ExpressivePullToRefreshBehavior.dragMultiplier;
    if (adjusted <= _threshold) return adjusted;
    final overshoot = adjusted / _threshold - 1;
    final linear = overshoot.clamp(0.0, 2.0);
    final tension = linear - linear * linear / 4;
    return _threshold + _threshold * tension;
  }

  void _pull(double delta) {
    if (_refreshing || !widget.enabled) return;
    _pulled = math.max(0, _pulled + delta);
    _fraction.value = _offset() / _threshold;
  }

  void _release() {
    if (!_dragging) return;
    _dragging = false;
    if (_refreshing) return;
    final adjusted = _pulled * ExpressivePullToRefreshBehavior.dragMultiplier;
    _pulled = 0;
    if (adjusted > _threshold) {
      show();
    } else {
      _fraction.springTo(0, _spring);
    }
  }

  /// Loads the list again, as if the user had pulled it.
  Future<void> show() async {
    if (_refreshing) return;
    setState(() => _refreshing = true);
    unawaited(_fraction.springTo(1, _spring));
    try {
      await widget.onRefresh?.call();
    } finally {
      if (mounted) {
        setState(() => _refreshing = false);
        unawaited(_fraction.springTo(0, _spring));
      }
    }
  }

  bool _onScroll(ScrollNotification n) {
    if (n.depth != 0 || n.metrics.axis != Axis.vertical) return false;
    final atTop = n.metrics.pixels <= n.metrics.minScrollExtent;
    switch (n) {
      case ScrollStartNotification(:final dragDetails):
        if (dragDetails != null && atTop) _dragging = true;
      case OverscrollNotification(:final overscroll, :final dragDetails):
        if (dragDetails != null && overscroll < 0) {
          _dragging = true;
          _pull(-overscroll);
        }
      case ScrollUpdateNotification(:final scrollDelta, :final dragDetails):
        if (dragDetails == null) {
          if (_dragging) _release();
        } else if (scrollDelta != null && (_pulled > 0 || atTop)) {
          // The iOS bounce reports the pull as scrolling past the top; a
          // push back up takes the pull back first (Compose's pre-scroll).
          if (atTop || scrollDelta > 0) {
            _dragging = true;
            _pull(-scrollDelta);
          }
        }
      case ScrollEndNotification():
        _release();
      default:
        break;
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final t = context.expressiveTheme;
    final containerColor = t.colors.role(
      ExpressiveLoadingIndicatorTokens.containedContainerColor,
    );
    final indicatorColor = t.colors.role(
      ExpressiveLoadingIndicatorTokens.containedActiveColor,
    );
    return NotificationListener<OverscrollIndicatorNotification>(
      onNotification: (n) {
        if (_pulled > 0 || _refreshing) n.disallowIndicator();
        return false;
      },
      child: NotificationListener<ScrollNotification>(
        onNotification: _onScroll,
        child: Stack(
          children: <Widget>[
            widget.child,
            Positioned.fill(
              child: IgnorePointer(
                child: ClipRect(
                  child: AnimatedBuilder(
                    animation: _fraction,
                    builder: (context, _) {
                      final fraction = math.max(0.0, _fraction.value);
                      if (fraction == 0 && !_refreshing) {
                        return const SizedBox.shrink();
                      }
                      return Align(
                        alignment: Alignment.topCenter,
                        child: Transform.translate(
                          offset: Offset(
                            0,
                            fraction * _threshold -
                                ExpressiveLoadingIndicatorTokens
                                    .containerHeight,
                          ),
                          child: Semantics(
                            liveRegion: _refreshing,
                            label: _refreshing
                                ? widget.semanticLabel ??
                                      ExpressiveLocalizations.of(context)
                                          .refreshing
                                : null,
                            child: ExpressiveSpringValue(
                              value: _refreshing ? 1 : 0,
                              motion: ExpressivePullToRefreshBehavior
                                  .crossfadeMotion,
                              builder: (context, crossfade, _) => Stack(
                                children: <Widget>[
                                  if (crossfade < 1)
                                    Opacity(
                                      opacity: (1 - crossfade).clamp(0.0, 1.0),
                                      child: Transform.rotate(
                                        angle: fraction > 1
                                            ? -(fraction - 1) *
                                                  ExpressivePullToRefreshBehavior
                                                      .overshootRotation /
                                                  _FullTurn.degrees *
                                                  _FullTurn.radians
                                            : 0,
                                        child: ExpressiveLoadingIndicator(
                                          style: widget.style,
                                          progress: fraction,
                                          contained: true,
                                          color: indicatorColor,
                                          containerColor: containerColor,
                                        ),
                                      ),
                                    ),
                                  if (crossfade > 0)
                                    Opacity(
                                      opacity: crossfade.clamp(0.0, 1.0),
                                      child: ExpressiveLoadingIndicator(
                                        style: widget.style,
                                        contained: true,
                                        color: indicatorColor,
                                        containerColor: containerColor,
                                      ),
                                    ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
