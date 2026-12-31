/// Builds what moves without an end, such as a spinner, and rests out of sight.
library;

import 'package:flutter/foundation.dart' show ObjectFlagProperty;
import 'package:flutter/rendering.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';

import 'backdrop_blur.dart';
import 'loop.dart';

/// Builds something that moves without an end, such as a spinner, a skeleton or
/// a progress bar without a value.
///
/// [builder] gets how far the round has gone, from 0 to 1. With [steps] it gets
/// the start of each step, such as 0, 0.25, 0.5 and 0.75 for four.
///
/// It asks for no frames while it is scrolled away, in a tab that doesn't show
/// or on a page under another. Back in sight it is where it would be. Reduce
/// Motion doesn't stop it; use [running] for that:
///
/// ```dart
/// RawLoopBuilder(
///   time: const Duration(seconds: 1),
///   running: !rawReduceMotionOf(context),
///   builder: (context, turn, child) =>
///       Transform.rotate(angle: turn * 2 * math.pi, child: child),
///   child: const Text('*'),
/// )
/// ```
///
/// Without [steps] it is a layer of its own, and only that is painted again. To
/// repaint without a build, use a [RawLoop].
///
/// {@category Motion & haptics}
class RawLoopBuilder extends StatefulWidget {
  /// Builds with [builder] again and again.
  const RawLoopBuilder({
    super.key,
    required this.time,
    required this.builder,
    this.running = true,
    this.reverse = false,
    this.steps,
    this.across,
    this.together = false,
    this.child,
  }) : assert(!reverse || steps == null, 'Steps go one way only.');

  /// The time of one round. With [Duration.zero] it stands still, as in a theme
  /// without motion.
  final Duration time;

  /// Builds it for how far the round has gone, with [child].
  final ValueWidgetBuilder<double> builder;

  /// Whether it moves. When this becomes false it stays where it is, and at 0
  /// if it hasn't moved.
  final bool running;

  /// Whether each round is followed by one back from 1 to 0, in the same
  /// [time], as for something that breathes.
  final bool reverse;

  /// In how many steps a round goes; null for a smooth motion. See
  /// [RawLoop.steps].
  final int? steps;

  /// How large what turns in it is, in logical pixels; null where nothing
  /// turns. See [RawLoop.across].
  final double? across;

  /// Whether it goes along with others of the same [time], such as the skeletons
  /// on a page. See [RawLoop.together].
  final bool together;

  /// What stays the same in each frame, for [builder].
  final Widget? child;

  @override
  State<RawLoopBuilder> createState() => _RawLoopBuilderState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<Duration>('time', time))
      ..add(
        ObjectFlagProperty<ValueWidgetBuilder<double>>.has('builder', builder),
      )
      ..add(FlagProperty('running', value: running, ifFalse: 'stands still'))
      ..add(FlagProperty('reverse', value: reverse, ifTrue: 'and back'))
      ..add(IntProperty('steps', steps, defaultValue: null))
      ..add(DoubleProperty('across', across, defaultValue: null))
      ..add(FlagProperty('together', value: together, ifTrue: 'together'));
  }
}

class _RawLoopBuilderState extends State<RawLoopBuilder>
    with TickerProviderStateMixin {
  late RawLoop _loop = _made();

  bool get _runs => widget.running && widget.time > Duration.zero;

  // A loop's round, which takes some time also in one that stands still.
  Duration get _round => widget.time > Duration.zero
      ? widget.time * (widget.reverse ? 2 : 1)
      : const Duration(seconds: 1);

  RawLoop _made() => RawLoop(
    vsync: this,
    time: _round,
    steps: widget.steps,
    across: widget.across,
    together: widget.together,
  );

  @override
  void initState() {
    super.initState();
    if (_runs) _loop.start();
  }

  @override
  void didUpdateWidget(RawLoopBuilder old) {
    super.didUpdateWidget(old);
    if (widget.steps != old.steps || widget.together != old.together) {
      _loop.dispose();
      _loop = _made();
    }
    _loop
      ..time = _round
      ..across = widget.across;
    _runs ? _loop.start() : _loop.stop();
  }

  @override
  void dispose() {
    _loop.dispose();
    super.dispose();
  }

  double get _value => switch (widget.steps) {
    final steps? => _loop.step / steps,
    null when widget.reverse => 1 - (2 * _loop.value - 1).abs(),
    null => _loop.value,
  };

  @override
  Widget build(BuildContext context) => _Watched(
    loop: _loop,
    smooth: widget.steps == null,
    onMoved: () => setState(() {}),
    child: widget.builder(context, _value, widget.child),
  );
}

// Has it built again only while it is in sight: a clock that nobody reads
// stops.
class _Watched extends SingleChildRenderObjectWidget {
  const _Watched({
    required this.loop,
    required this.smooth,
    required this.onMoved,
    required super.child,
  });

  final RawLoop loop;
  final bool smooth;
  final VoidCallback onMoved;

  @override
  _RenderWatched createRenderObject(BuildContext context) =>
      _RenderWatched(loop, smooth, onMoved);

  @override
  void updateRenderObject(BuildContext context, _RenderWatched renderObject) {
    renderObject
      ..loop = loop
      ..smooth = smooth
      ..onMoved = onMoved;
  }
}

class _RenderWatched extends RenderProxyBox implements RawPaintsNothing {
  _RenderWatched(this._loop, this._smooth, this.onMoved);

  VoidCallback onMoved;

  RawLoop _loop;
  set loop(RawLoop value) {
    if (value == _loop) return;
    if (attached) {
      _loop.removeListener(_moved);
      value.addListener(_moved);
    }
    _loop = value;
    markNeedsPaint();
  }

  // Whether it has a layer of its own, so that a frame of it doesn't paint what
  // is round it again. One with steps has few frames, and may paint on the
  // pixels of the page.
  bool _smooth;
  set smooth(bool value) {
    if (value == _smooth) return;
    _smooth = value;
    markNeedsCompositingBitsUpdate();
    markNeedsPaint();
  }

  @override
  bool get isRepaintBoundary => _smooth;

  // Whether it was painted since it moved last.
  bool _painted = true;

  // When it looks next for where it is.
  Duration _looks = Duration.zero;
  static const Duration _pause = Duration(milliseconds: 200);

  // Those that were painted though a scroll view cuts them off. They look after
  // each frame whether they are back.
  static final Set<_RenderWatched> _away = {};
  static bool _hears = false;

  static void _look(Duration _) {
    for (final one in _away.toList(growable: false)) {
      if (!one._isInView) continue;
      _away.remove(one);
      // Read in a frame, it goes on.
      one._loop.value;
    }
  }

  void _moved() {
    if (!_painted || _away.contains(this)) return;
    final now = SchedulerBinding.instance.currentFrameTimeStamp;
    if (now >= _looks || now < _looks - _pause) {
      _looks = now + _pause;
      if (!_isInView) {
        _away.add(this);
        if (!_hears) {
          _hears = true;
          SchedulerBinding.instance.addPersistentFrameCallback(_look);
        }
        return;
      }
    }
    _painted = false;
    markNeedsPaint();
    onMoved();
  }

  // Whether nothing round it cuts it off whole.
  bool get _isInView {
    if (!attached || !hasSize) return true;
    var box = paintBounds;
    RenderObject child = this;
    for (var up = parent; up != null; child = up, up = up.parent) {
      if (up is RenderView) return box.overlaps(Offset.zero & up.size);
      final toParent = Matrix4.identity();
      up.applyPaintTransform(child, toParent);
      box = MatrixUtils.transformRect(toParent, box);
      final clip = up.describeApproximatePaintClip(child);
      if (clip == null) continue;
      if (!clip.overlaps(box)) return false;
      box = box.intersect(clip);
    }
    return true;
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    _painted = true;
    if (!_away.contains(this)) _loop.value;
    super.paint(context, offset);
  }

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    _loop.addListener(_moved);
  }

  @override
  void detach() {
    _loop.removeListener(_moved);
    _away.remove(this);
    super.detach();
  }
}
