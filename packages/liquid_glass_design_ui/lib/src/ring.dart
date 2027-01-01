import 'package:flutter/rendering.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';

import 'concentric.dart';
import 'glass.dart';
import 'run.dart';
import 'scaled.dart';
import 'sizes.dart';

/// The ring that shows where the keyboard is, for a part of an app's own: the one the parts of this package have.
///
/// ```dart
/// GlassFocusRing(shown: _focused, shape: const GlassShape.rounded(12), child: card)
/// ```
class GlassFocusRing extends StatelessWidget {
  /// Draws it on [child] where [shown].
  const GlassFocusRing({
    super.key,
    required this.shown,
    this.shape = const GlassShape.capsule(),
    this.inside = false,
    required this.child,
  });

  /// Whether the keyboard is here.
  final bool shown;

  /// The shape of [child].
  final GlassShape shape;

  /// Whether a desktop's ring lies within the edge rather than round it: for a part with no room round it, such as a row of a list.
  final bool inside;

  /// What it lies on.
  final Widget child;

  @override
  Widget build(BuildContext context) => placed(
    shape,
    without: const GlassShape.capsule(),
    builder: (shape) => Ring(
      shown: shown,
      shape: shape,
      lap: inside ? Ring.wide : 0,
      child: child,
    ),
  );
}

/// Shows where the keyboard is, on every part alike.
///
/// With a Mac's sizes the ring lies round the part and closes in on it from outside, a line of the page's tone between them: the accent stands out
/// from the page, and the line from a photograph and from a part of the accent's own colour. Everywhere else it is a ring of the accent inside the
/// part's edge, and a light one inside that.
class Ring extends StatefulWidget {
  /// Draws it on [child], which has the [shape], where [shown].
  const Ring({
    super.key,
    required this.shown,
    this.shape = const GlassShape.capsule(),
    this.lap = 0,
    this.out = 0,
    required this.child,
  }) : outline = null,
       follows = null;

  /// Draws it along the [outline] of something that isn't [child]'s own shape.
  const Ring.along({
    super.key,
    required this.shown,
    required this.outline,
    this.follows,
    required this.child,
  }) : shape = const GlassShape.capsule(),
       lap = 0,
       out = 0;

  /// Whether the keyboard is here.
  final bool shown;

  /// The outline it follows.
  final GlassShape shape;

  /// How far a ring round the part lies over its edge, in points. With [wide] it is inside: for a part with no room round it, such as a row.
  final double lap;

  /// How far out of the part a ring drawn within its outline begins, in points: [within] for one whose drawing goes to its edge, such as the
  /// lines of a ruler, so that the ring lies on none of it.
  final double out;

  /// What it follows, given the size of [child] and whether the ring lies round it; null for nothing.
  final Path? Function(Size size, {required bool round})? outline;

  /// Tells that [outline] has changed.
  final Listenable? follows;

  /// What it lies on.
  final Widget? child;

  /// How wide a ring round a part is, in points.
  static const wide = 3.5;

  /// How wide one drawn within the outline is.
  static const within = 4.0;

  @override
  State<Ring> createState() => _RingState();
}

class _RingState extends State<Ring> with SingleTickerProviderStateMixin {
  // How far a ring round the part has closed in. Most parts never have the keyboard, so it is made when it is first needed.
  AnimationController? _near;
  bool _shown = false;
  // Where it was last brought into view.
  Rect? _seen;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _follow();
  }

  @override
  void didUpdateWidget(Ring old) {
    super.didUpdateWidget(old);
    _follow();
    // From one knob or one colour of a grid to the next.
    if (_shown && widget.outline != null) _reveal();
  }

  // Whether the ring lies round the part.
  static bool _roundAt(BuildContext context) =>
      GlassSizes.isDesktopOf(context) || MacScaled.isOver(context);

  void _follow() {
    if (widget.shown == _shown) return;
    _shown = widget.shown;
    _seen = null;
    if (!_shown || !_roundAt(context)) return;
    final near = _near ??= AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 280),
    );
    if (Moves.of(context) == Moves.all) {
      near.forward(from: 0);
    } else {
      near.value = 1;
    }
    _reveal();
  }

  // A page scrolls until the part is seen; its ring needs a little more.
  void _reveal() {
    if (!_roundAt(context)) return;
    SchedulerBinding.instance.addPostFrameCallback((_) {
      final part = mounted && _shown ? context.findRenderObject() : null;
      if (part is! RenderBox || !part.hasSize) return;
      final ring = _outline(part.size, round: true)?.getBounds();
      if (ring == null || ring == _seen) return;
      _seen = ring;
      part.showOnScreen(rect: ring.inflate((Ring.wide + 2) / _drawn()));
    });
  }

  @override
  void dispose() {
    _near?.dispose();
    super.dispose();
  }

  Path? _outline(Size size, {required bool round}) => switch (widget.outline) {
    final outline? => outline(size, round: round),
    null => widget.shape.path(
      (Offset.zero & size).deflate(round ? widget.lap / _drawn() : -widget.out),
    ),
  };

  // How large the part is drawn. In a line of words it is drawn larger with them.
  double _drawn() =>
      switch (context.findAncestorRenderObjectOfType<RenderParagraph>()) {
        final words? =>
          context.findRenderObject()!.getTransformTo(words).getMaxScaleOnAxis(),
        null => Scaled.of(context),
      };

  @override
  Widget build(BuildContext context) => CustomPaint(
    foregroundPainter: !widget.shown
        ? null
        : _RingPainter(
            _outline,
            GlassScope.accentOf(context),
            round: _roundAt(context),
            drawn: _drawn,
            dark: MediaQuery.platformBrightnessOf(context) == Brightness.dark,
            near: _near,
            follows: widget.follows,
          ),
    child: widget.child,
  );
}

class _RingPainter extends CustomPainter {
  _RingPainter(
    this.outline,
    this.accent, {
    required this.round,
    required this.drawn,
    required this.dark,
    required this.near,
    required Listenable? follows,
  }) : super(repaint: Listenable.merge([near, follows]));

  final Path? Function(Size size, {required bool round}) outline;
  final Color accent;
  final bool round, dark;
  // How large the part is drawn: a ring round it is as wide on every part.
  final double Function() drawn;
  final Animation<double>? near;

  @override
  void paint(Canvas canvas, Size size) {
    final path = outline(size, round: round);
    if (path == null) return;
    canvas.save();
    if (round) {
      _round(canvas, path, const Interval(.3, 1).transform(near?.value ?? 1));
    } else {
      _inside(canvas, path);
    }
    canvas.restore();
  }

  // Two rings, each 2 wide. Half of each stroke lies outside and is cut off.
  void _inside(Canvas canvas, Path path) {
    canvas.clipPath(path);
    _line(
      canvas,
      path,
      Ring.within,
      Color.lerp(accent, const Color(0xFFEEE9E4), .6)!,
    );
    _line(canvas, path, 2, accent);
  }

  void _round(Canvas canvas, Path path, double t) {
    // As much colour in it all the way: wide and faint, then narrow and full.
    final by = drawn(),
        wide = Ring.wide + 28 * (1 - t) * (1 - t),
        near = (t * 1.5).clamp(0.0, 1.0);
    final room = path.getBounds().inflate(40 / by);
    canvas.clipPath(
      Path()
        ..fillType = PathFillType.evenOdd
        ..addRect(room)
        ..addPath(path, Offset.zero),
    );
    // Cut along the part's edge once, as a whole: the accent would show under the line there.
    canvas.saveLayer(room, Paint());
    _line(
      canvas,
      path,
      wide / by,
      accent.withValues(alpha: near * Ring.wide / wide),
    );
    _line(
      canvas,
      path,
      1 / by,
      (dark ? const Color(0xFF000000) : const Color(0xFFFFFFFF)).withValues(
        alpha: t * t,
      ),
    );
    canvas.restore();
  }

  void _line(Canvas canvas, Path path, double wide, Color color) =>
      canvas.drawPath(
        path,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeJoin = StrokeJoin.round
          ..strokeWidth = 2 * wide
          ..color = color,
      );

  @override
  bool shouldRepaint(_RingPainter old) => true;
}
