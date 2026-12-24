import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

import 'change.dart';
import 'dim.dart';
import 'fonts.dart';
import 'group.dart';
import 'laws.dart';
import 'motion.dart';
import 'needs.dart';
import 'page.dart';
import 'presence.dart';
import 'programs.dart';
import 'run.dart';
import 'slab.dart';
import 'style.dart';
import 'tone.dart';
import 'tones.dart';

/// Holds the page that the glass inside it looks through: put one around each screen's content.
///
/// Glass sees what was painted before it within the nearest [GlassScope]. Platform views are not part of that picture.
///
/// ```dart
/// GlassScope(
///   child: Stack(
///     children: [
///       Positioned.fill(child: Image.asset('assets/photo.jpg', fit: BoxFit.cover)),
///       const Center(child: Glass(child: Padding(padding: EdgeInsets.all(20), child: Text('On glass')))),
///     ],
///   ),
/// )
/// ```
class GlassScope extends StatelessWidget {
  /// Creates a page.
  const GlassScope({
    super.key,
    this.reduceTransparency,
    this.accent,
    this.style,
    this.child,
  });

  /// Whether the glass on it lets through only a hint of what is behind it, for people who read it better that way.
  ///
  /// When null it is as the page around this one has it, or as the system's setting is on iOS, macOS and the web. Other systems have none.
  /// In a web build without WebAssembly it is always so, unless the app asks for glass there too ([GlassHost.glassWithoutWasm], [loadGlass]).
  /// Glass with more contrast goes by [MediaQueryData.highContrast], and by the setting on macOS and in the browser.
  final bool? reduceTransparency;

  /// The accent of the parts on it given no colour of their own, and of the ring that shows where the keyboard is. When null it is as the
  /// page around this one has it, or [GlassAccent.blue].
  final GlassAccent? accent;

  /// How the glass on it looks and moves. When null it is as the page around this one has it, or [GlassStyle.standard].
  final GlassStyle? style;

  /// The [style] of the glass at [context].
  static GlassStyle styleOf(BuildContext context) => pageStyle(context);

  /// The [accent]'s colour at [context], for its brightness and contrast. While an alert, a confirmation dialog, a sheet or a popover is
  /// over it, it is grey, as iOS greys the tint under them; what they show keeps its colour.
  static Color accentOf(BuildContext context) =>
      greyedTint(context) ??
      pageAccent(context).resolve(
        MediaQuery.platformBrightnessOf(context),
        highContrast: Needs.of(context).contrast,
      );

  /// Whether glass at [context] lets through only a hint of the page, so that the colours on it can follow.
  static bool reduceTransparencyOf(BuildContext context) =>
      Needs.of(context).dense;

  /// Whether glass at [context] has more contrast, so that the colours on it can follow.
  static bool highContrastOf(BuildContext context) =>
      Needs.of(context).contrast;

  /// What is on it.
  final Widget? child;

  @override
  Widget build(BuildContext context) => NeedsScope(
    dense: reduceTransparency,
    child: _Accent(
      accent:
          accent ??
          context.dependOnInheritedWidgetOfExactType<_Accent>()?.accent,
      child: Fonts(
        child: style == null
            ? _Page(child: child)
            : GlassStyleScope(
                style: style!,
                child: _Page(child: child),
              ),
      ),
    ),
  );
}

class _Accent extends InheritedWidget {
  const _Accent({required this.accent, required super.child});

  final GlassAccent? accent;

  @override
  bool updateShouldNotify(_Accent oldWidget) => accent != oldWidget.accent;
}

/// The page's accent at [context]: an app's own, or the system's blue.
GlassAccent pageAccent(BuildContext context) =>
    context.dependOnInheritedWidgetOfExactType<_Accent>()?.accent ??
    GlassAccent.blue;

/// The page's accent between its tones, [dark] and [strong] each from 0 to 1 as the parts ease between them; grey while an alert, a sheet
/// or a popover is over it.
Color accentTone(BuildContext context, double dark, double strong) =>
    greyedTint(context) ?? pageAccent(context).tones.at(dark, strong);

/// The same as a fill under white words ([AccentTones.underWhite]).
Color accentUnderWhite(BuildContext context, double dark, double strong) =>
    greyedTint(context) ?? pageAccent(context).underWhite.at(dark, strong);

/// Whether the page keeps the system's blue, which some parts draw apart from an app's own accent, as Apple does; not while it is grey.
bool systemBlue(BuildContext context) =>
    greyedTint(context) == null && pageAccent(context) == GlassAccent.blue;

class _Page extends SingleChildRenderObjectWidget {
  const _Page({super.child});

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderGlassScope(MediaQuery.devicePixelRatioOf(context));

  @override
  void updateRenderObject(BuildContext context, RenderObject renderObject) =>
      (renderObject as _RenderGlassScope).dpr = MediaQuery.devicePixelRatioOf(
        context,
      );
}

class _RenderGlassScope extends RenderProxyBox {
  _RenderGlassScope(this._dpr);

  double _dpr;
  set dpr(double v) {
    if (v == _dpr) return;
    _dpr = v;
    markNeedsPaint();
  }

  final _page = LayerHandle<PageLayer>();

  // Its own layer, so that the page's origin is always (0, 0).
  @override
  bool get isRepaintBoundary => true;

  // Running while the app's first frame waits for the shaders it is drawn with: three seconds at most.
  Timer? _waits;

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    GlassPrograms.news.addListener(markNeedsPaint);
    if (GlassPrograms.plain || GlassPrograms.complete) return;
    GlassPrograms.load();
    final binding = WidgetsBinding.instance;
    if (!GlassPrograms.awaited || binding.firstFrameRasterized) return;
    binding.deferFirstFrame();
    _waits = Timer(const Duration(seconds: 3), _show);
  }

  void _show() {
    if (_waits == null) return;
    _waits!.cancel();
    _waits = null;
    WidgetsBinding.instance.allowFirstFrame();
  }

  @override
  void detach() {
    _show();
    GlassPrograms.news.removeListener(markNeedsPaint);
    super.detach();
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    final page = _page.layer ??= PageLayer();
    page
      ..size = size
      ..dpr = _dpr;
    context.pushLayer(page, super.paint, offset);
    // Only now is it known which they are. [GlassPrograms.news] brings it back here once they have come: that frame is the first to show.
    if (_waits != null && GlassPrograms.ready) {
      if (GlassPrograms.meet(page.programs.toSet())) _show();
    }
  }

  @override
  void dispose() {
    _page.layer = null;
    super.dispose();
  }
}

/// Throws in debug builds where [glass] lies in no [GlassScope]: it has no page to show there.
bool debugCheckHasGlassPage(RenderObject glass) {
  assert(() {
    for (var o = glass.parent; o != null; o = o.parent) {
      if (o is _RenderGlassScope) return true;
    }
    throw FlutterError.fromParts([
      ErrorSummary('No GlassScope found.'),
      ErrorDescription(
        'Glass shows the page that was painted before it in the nearest GlassScope around it. There is none around this glass, so in a release '
        'build it is only a plain fill.',
      ),
      ErrorHint(
        'Use a GlassApp, or put a GlassHost in the builder of your WidgetsApp, MaterialApp or CupertinoApp. There it is around the Navigator, '
        'and so around what opens over a page, such as an alert. A GlassHost or a GlassScope inside a route is not.',
      ),
      glass.describeForError('The glass without a page is'),
    ]);
  }());
  return true;
}

/// Where glass of a style that moves in its own way may go on a page of [size]: 4 points in from its edges (see [keepInside]).
Rect pageRoom(Size size) => (Offset.zero & size).deflate(4);

/// The page [glass] lies on, if any.
RenderBox? glassPageOf(RenderObject glass) {
  for (var o = glass.parent; o != null; o = o.parent) {
    if (o is _RenderGlassScope) return o;
  }
  return null;
}

/// [grown] kept inside [room], the page 4 points in from its edges, or no further out than [rest] lies, all three in the same points:
/// glass of a style that moves in its own way stays on the screen however a finger grows or pulls it, slowing over its last 6 points
/// before it stops (our own rule). Apple's glass moves as measured.
Rect keepInside(Rect grown, Rect rest, Rect room) {
  const knee = 6.0;
  final edge = room;
  // One side, measured outwards: it goes as far as the edge or its place at rest, whichever is further, and slows over the last of it.
  double side(double at, double rest, double edge) {
    final most = math.max(edge, rest), slow = math.max(rest, most - knee);
    if (at <= slow) return at;
    final room = most - slow;
    if (room <= 0) return slow;
    final e = math.exp(-2 * (at - slow) / room);
    return slow + room * (1 - e) / (1 + e);
  }

  return Rect.fromLTRB(
    -side(-grown.left, -rest.left, -edge.left),
    -side(-grown.top, -rest.top, -edge.top),
    side(grown.right, rest.right, edge.right),
    side(grown.bottom, rest.bottom, edge.bottom),
  );
}

/// The outline of a [Glass].
@immutable
class GlassShape {
  /// Fully rounded ends; a circle when the sides are equal.
  const GlassShape.capsule() : radius = null, bottom = null;

  /// A rectangle with corners of [radius] that ease into its sides.
  const GlassShape.rounded(double this.radius, {this.bottom});

  /// The corner radius, or null for fully rounded ends.
  final double? radius;

  /// The radius of the two lower corners where it is another one, as on a sheet that follows the corners of the screen. Glass in a [GlassGroup]
  /// has only one.
  final double? bottom;

  /// The radius on a glass of [size].
  double resolve(Size size) =>
      math.min(radius ?? double.infinity, size.shortestSide / 2);

  /// It as a path around [rect], for what is drawn along its edge.
  Path path(Rect rect) {
    final r = Radius.circular(resolve(rect.size)),
        b = bottom == null
            ? r
            : Radius.circular(math.min(bottom!, rect.shortestSide / 2));
    return Path()..addRSuperellipse(
      RSuperellipse.fromRectAndCorners(
        rect,
        topLeft: r,
        topRight: r,
        bottomLeft: b,
        bottomRight: b,
      ),
    );
  }

  @override
  bool operator ==(Object other) =>
      other is GlassShape && other.radius == radius && other.bottom == bottom;

  @override
  int get hashCode => Object.hash(radius, bottom);
}

/// What comes out of a [Glass] and points at the thing it belongs to, as on a popover.
@immutable
class GlassTail {
  /// Creates a tail on [side], [at] points from the middle of that side.
  const GlassTail(this.side, [this.at = 0]);

  /// The side it comes out of, and the way it points.
  final AxisDirection side;

  /// How far from the middle of its side it is: to the right, or down.
  final double at;

  /// How far it comes out.
  static const double height = GlassLaws.tailed;

  /// Its tip on a glass of [size], from the middle, and the way it points.
  (Offset, Offset) resolve(Size size) {
    final way = switch (side) {
      AxisDirection.up => const Offset(0, -1),
      AxisDirection.down => const Offset(0, 1),
      AxisDirection.left => const Offset(-1, 0),
      AxisDirection.right => const Offset(1, 0),
    };
    return (
      way.dx == 0
          ? Offset(at, way.dy * (size.height / 2 + height))
          : Offset(way.dx * (size.width / 2 + height), at),
      way,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is GlassTail && other.side == side && other.at == at;

  @override
  int get hashCode => Object.hash(side, at);
}

/// A pane of glass under its [child].
///
/// ```dart
/// Glass(
///   shape: const GlassShape.rounded(24),
///   tint: const Color(0xFF0088FF),
///   touch: const GlassTouch(),
///   child: const Padding(padding: EdgeInsets.all(16), child: Text('Tinted glass')),
/// )
/// ```
class Glass extends StatefulWidget {
  /// Creates a pane of glass.
  const Glass({
    super.key,
    this.kind = GlassKind.regular,
    this.shape = const GlassShape.capsule(),
    this.brightness,
    this.tint,
    this.touch,
    this.shown = true,
    this.tail,
    this.child,
  });

  /// Regular or clear.
  final GlassKind kind;

  /// Its outline.
  final GlassShape shape;

  /// Light or dark glass; the platform's when null.
  final Brightness? brightness;

  /// A colour to dye the glass in, for what matters most on a screen. Its opacity is the strength of the dye.
  final Color? tint;

  /// How it answers a finger; not at all when null. It takes no part in gestures: buttons and sliders on it work as usual.
  final GlassTouch? touch;

  /// Whether it is there. It comes and goes by itself when this changes, and keeps its place in the layout meanwhile and afterwards.
  ///
  /// Glass fades in and out. In a [GlassGroup] it comes out of the nearest glass within reach and goes back into it.
  final bool shown;

  /// Its tail, if any, which comes out of its box. It is read when the glass is painted, so it can be set where the glass is laid out.
  ///
  /// Glass in a [GlassGroup] has none.
  final ValueListenable<GlassTail?>? tail;

  /// What is on the glass. It grows and stretches with it.
  final Widget? child;

  @override
  State<Glass> createState() => _GlassState();
}

class _GlassState extends State<Glass> with TickerProviderStateMixin {
  GlassMotion? _motion;
  GlassPresence? _presence;
  GlassChange? _change;
  GlassLook? _look;

  @override
  void initState() {
    super.initState();
    if (!widget.shown) _presence = GlassPresence(this, shown: false);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _watch();
  }

  @override
  void didUpdateWidget(Glass old) {
    super.didUpdateWidget(old);
    _watch();
    if (widget.shown != old.shown) {
      (_presence ??= GlassPresence(
        this,
        shown: old.shown,
      )).go(shown: widget.shown, still: Moves.of(context) == Moves.none);
    }
  }

  void _watch() {
    if (widget.touch != null) _motion ??= GlassMotion(this);
    _motion?.watch(context);
  }

  @override
  void dispose() {
    _motion?.dispose();
    _presence?.dispose();
    _change?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final look = lookOf(context, widget.kind, widget.brightness, widget.tint),
        before = _look;
    _look = look;
    _motion?.feel = Moves.of(context) == Moves.all
        ? pageStyle(context).feel
        : GlassFeel.standard;
    if (before != null && before != look) {
      (_change ??= GlassChange(
        this,
      )).go(before, look, still: Moves.of(context) == Moves.none);
    }
    final held = switch (widget.child) {
      null => null,
      final child => GlassMotionScope(
        motion: _motion,
        child: widget.kind == GlassKind.clear
            ? _clear(look, child)
            : GlassWords(
                brightness: look.dark ? Brightness.dark : Brightness.light,
                panel: look.thin > 0,
                child: child,
              ),
      ),
    };
    return GlassPane(
      look: look,
      shape: widget.shape,
      dpr: MediaQuery.devicePixelRatioOf(context),
      touch: Moves.of(context).touch(widget.touch),
      motion: _motion,
      presence: _presence,
      change: _change,
      from: GlassFromBar.of(context, look),
      tail: widget.tail,
      // What lies on a pane is no pane.
      child: held != null && look.thin > 0
          ? GlassPanel(thin: 0, child: held)
          : held,
    );
  }

  // Clear glass turns dark for people who ask for less transparency or more contrast, and words and icons without a colour of their own
  // turn white with it.
  Widget _clear(GlassLook look, Widget child) {
    final turned =
        (look.dense || look.contrast) && !look.dark && (look.tint?.a ?? 0) == 0;
    final ink = turned ? const Color(0xFFFFFFFF) : null;
    return GlassWords(
      brightness: look.dark || turned ? Brightness.dark : Brightness.light,
      child: DefaultTextStyle.merge(
        style: TextStyle(color: ink),
        child: IconTheme.merge(
          data: IconThemeData(color: ink),
          child: child,
        ),
      ),
    );
  }
}

/// How much there is of glass and of what lies on it, 0 to 1 each, where one of them comes or goes before the other.
typedef GlassShare = ({double glass, double words});

/// One pane of glass with everything that moves it.
class GlassPane extends SingleChildRenderObjectWidget {
  /// Creates it.
  const GlassPane({
    super.key,
    required this.look,
    required this.shape,
    required this.dpr,
    this.touch,
    this.motion,
    this.presence,
    this.change,
    this.from,
    this.drop,
    this.tail,
    this.share,
    super.child,
  });

  /// What it is made of.
  final GlassLook look;

  /// Its outline.
  final GlassShape shape;

  /// Device pixels per point.
  final double dpr;

  /// How it answers a finger.
  final GlassTouch? touch;

  /// What moves it under a finger.
  final GlassMotion? motion;

  /// How far it is there.
  final GlassPresence? presence;

  /// Its way from one look to another.
  final GlassChange? change;

  /// The look of a bar it comes out of and how much of its own it has (see [GlassFromBar]); while it changes look, this goes first.
  final ({GlassLook look, double share})? from;

  /// What is different about it on its way out of other glass.
  final GlassDrop? drop;

  /// See [Glass.tail].
  final ValueListenable<GlassTail?>? tail;

  /// How much there is of it and of what lies on it; all when null. Not for glass in a [GlassGroup].
  final GlassShare? share;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderGlass(look, shape, dpr, touch, motion, presence, change)
        ..from = from
        ..drop = drop
        ..tail = tail
        ..share = share;

  @override
  void updateRenderObject(BuildContext context, RenderObject renderObject) =>
      (renderObject as _RenderGlass)
        ..update(look, shape, dpr, touch, motion, presence, change)
        ..from = from
        ..drop = drop
        ..tail = tail
        ..share = share;
}

/// Tells the glass under [from] that toned words lie on it, and returns it; see [GlassToned].
RenderObject? markToned(RenderObject from) {
  for (var o = from.parent; o != null; o = o.parent) {
    if (o is _RenderGlass) {
      o._toned++;
      o.markNeedsPaint();
      return o;
    }
  }
  return null;
}

/// Tells [pane], from [markToned], that some toned words are gone.
void unmarkToned(RenderObject? pane) {
  if (pane is! _RenderGlass) return;
  pane._toned--;
  if (pane.attached) pane.markNeedsPaint();
}

class _RenderGlass extends RenderProxyBox {
  _RenderGlass(
    this._look,
    this._shape,
    this._dpr,
    this._touch,
    this._motion,
    this._presence,
    this._change,
  ) : _heard = _presence?.shown ?? true;

  @override
  bool get isRepaintBoundary => true;

  // How many toned words lie on it.
  int _toned = 0;

  GlassLook _look;
  GlassShape _shape;
  double _dpr;
  GlassTouch? _touch;
  GlassMotion? _motion;
  GlassPresence? _presence;
  GlassChange? _change;

  void update(
    GlassLook look,
    GlassShape shape,
    double dpr,
    GlassTouch? touch,
    GlassMotion? motion,
    GlassPresence? presence,
    GlassChange? change,
  ) {
    if (change != _change) {
      if (attached) _change?.removeListener(markNeedsPaint);
      _change = change;
      if (attached) _change?.addListener(markNeedsPaint);
    }
    if (presence != _presence) {
      if (attached) _presence?.removeListener(_changed);
      _presence = presence;
      if (attached) _presence?.addListener(_changed);
      _changed();
    }
    if (touch != _touch || motion != _motion) {
      if (attached) _motion?.removeListener(_posed);
      _touch = touch;
      _motion = motion;
      if (attached) _motion?.addListener(_posed);
      if (hasSize) _motion?.set(touch, size);
    }
    if (look == _look && shape == _shape && dpr == _dpr) return;
    _look = look;
    _shape = shape;
    _dpr = dpr;
    markNeedsPaint();
  }

  ValueListenable<GlassTail?>? _tail;
  set tail(ValueListenable<GlassTail?>? value) {
    if (value == _tail) return;
    if (attached) _tail?.removeListener(markNeedsPaint);
    _tail = value;
    if (attached) _tail?.addListener(markNeedsPaint);
    markNeedsPaint();
  }

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    _tail?.addListener(markNeedsPaint);
    _motion?.addListener(_posed);
    _presence?.addListener(_changed);
    _change?.addListener(markNeedsPaint);
  }

  @override
  void detach() {
    _tail?.removeListener(markNeedsPaint);
    _change?.removeListener(markNeedsPaint);
    _motion?.removeListener(_posed);
    _presence?.removeListener(_changed);
    super.detach();
  }

  bool _heard;

  // The touch pose moves what is on the glass for a screen reader too, as a Transform does.
  void _posed() {
    markNeedsPaint();
    markNeedsSemanticsUpdate();
  }

  // Glass that goes is out of reach at once.
  void _changed() {
    markNeedsPaint();
    final heard = _presence?.shown ?? true;
    if (heard != _heard) {
      _heard = heard;
      markNeedsSemanticsUpdate();
    }
  }

  @override
  bool hitTest(BoxHitTestResult result, {required Offset position}) =>
      (_presence?.shown ?? true) && super.hitTest(result, position: position);

  @override
  void visitChildrenForSemantics(RenderObjectVisitor visitor) {
    if (_presence?.shown ?? true) super.visitChildrenForSemantics(visitor);
  }

  @override
  void performLayout() {
    super.performLayout();
    _motion?.set(_touch, size);
  }

  // Only the pane itself is touched, not the corners around it.
  @override
  bool hitTestSelf(Offset position) {
    if (_touch == null) return false;
    final r = _shape.resolve(size);
    return RRect.fromRectAndRadius(
      Offset.zero & size,
      Radius.circular(r),
    ).contains(position);
  }

  @override
  void handleEvent(PointerEvent event, BoxHitTestEntry entry) {
    final motion = _motion;
    // Taken away under a finger, it still hears of it.
    if (motion == null || !attached) return;
    switch (event) {
      case PointerDownEvent() when event.buttons == kPrimaryButton:
        motion.press(
          event.pointer,
          event.localPosition,
          kind: event.kind,
          dark: _look.dark,
          dyed: _look.tint != null,
        );
      case PointerMoveEvent():
        motion.move(event.pointer, event.localPosition);
      case PointerUpEvent() || PointerCancelEvent():
        motion.release(event.pointer);
      default:
    }
  }

  GlassShare? _share;
  set share(GlassShare? value) {
    if (value == _share) return;
    _share = value;
    markNeedsPaint();
  }

  ({GlassLook look, double share})? _from;
  set from(({GlassLook look, double share})? value) {
    if (value == _from) return;
    _from = value;
    markNeedsPaint();
  }

  GlassDrop? _drop;
  set drop(GlassDrop? value) {
    if (value == _drop) return;
    _drop = value;
    markNeedsPaint();
  }

  GlassPose get _pose => _inside(_motion?.pose ?? GlassPose.rest);

  // The pose kept inside the page (see keepInside).
  GlassPose _inside(GlassPose pose) {
    if (identical(pose, GlassPose.rest) ||
        (_motion?.feel ?? GlassFeel.standard) == GlassFeel.standard ||
        !hasSize ||
        size.isEmpty) {
      return pose;
    }
    final page = glassPageOf(this);
    if (page == null || !page.hasSize) return pose;
    final rest = MatrixUtils.transformRect(
          getTransformTo(page),
          Offset.zero & size,
        ),
        k = Offset(rest.width / size.width, rest.height / size.height),
        grown = Rect.fromCenter(
          center:
              rest.center + Offset(pose.shift.dx * k.dx, pose.shift.dy * k.dy),
          width: rest.width * pose.scaleX,
          height: rest.height * pose.scaleY,
        ),
        kept = keepInside(grown, rest, pageRoom(page.size));
    if (kept == grown) return pose;
    return GlassPose(
      scaleX: kept.width / rest.width,
      scaleY: kept.height / rest.height,
      shift: Offset(
        (kept.center.dx - rest.center.dx) / k.dx,
        (kept.center.dy - rest.center.dy) / k.dy,
      ),
      lift: pose.lift,
      light: pose.light,
      spread: pose.spread,
      finger: pose.finger,
      through: pose.through,
    );
  }

  Matrix4? get _turn {
    final pose = _pose;
    if (identical(pose, GlassPose.rest)) return null;
    final c = size.center(Offset.zero), to = c + pose.shift;
    return Matrix4.identity()
      ..setEntry(0, 0, pose.scaleX)
      ..setEntry(1, 1, pose.scaleY)
      ..setTranslationRaw(
        to.dx - c.dx * pose.scaleX,
        to.dy - c.dy * pose.scaleY,
        0,
      );
  }

  @override
  void applyPaintTransform(RenderBox child, Matrix4 transform) {
    final turn = _turn;
    if (turn != null) transform.multiply(turn);
  }

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) =>
      result.addWithPaintTransform(
        transform: _turn,
        position: position,
        hitTest: (result, at) => super.hitTestChildren(result, position: at),
      );

  // The boxes words and symbols lie in on it, at rest, those within 8 points of each other taken as one, at most six: text and icons, and
  // what a painter draws that is less than half as large as the glass. And the luminance of the words' ink, where all of it is light or
  // all of it dark. Where it holds none itself, those a stack of its own size paints over it, as a chip's words.
  (List<Rect>, double?) _words() {
    final child = this.child;
    if (child == null || !hasSize) return (const [], null);
    final found = <Rect>[],
        area = size.width * size.height,
        all = Offset.zero & size;
    double? ink;
    var mixed = false, seen = 0;
    void visit(RenderObject o, Matrix4 Function(RenderObject o) to) {
      if (++seen > 400) return;
      if (o is RenderBox && o.hasSize) {
        Rect? box;
        if (o is RenderParagraph) {
          final text = o.text.toPlainText();
          for (final b in o.getBoxesForSelection(
            TextSelection(baseOffset: 0, extentOffset: text.length),
          )) {
            box = box?.expandToInclude(b.toRect()) ?? b.toRect();
          }
          box ??= Rect.zero;
        } else if (o is RenderCustomPaint &&
            (o.painter != null || o.foregroundPainter != null) &&
            o.size.width * o.size.height < area / 2) {
          box = Offset.zero & o.size;
        }
        if (box != null) {
          final at = MatrixUtils.transformRect(to(o), box);
          if (!box.isEmpty && at.overlaps(all)) {
            found.add(at);
            // Words drawn in no colour at all, as to hide them, say nothing of the ink.
            if (o is RenderParagraph && (o.text.style?.color?.a ?? 0) > .1) {
              final y = o.text.style!.color!.computeLuminance();
              mixed |= ink != null && (ink! > .5) != (y > .5);
              ink ??= y;
            }
          }
          return;
        }
      }
      o.visitChildren((o) => visit(o, to));
    }

    visit(child, (o) => o.getTransformTo(child));
    if (found.isEmpty) {
      RenderObject? held = this;
      for (
        var up = 0;
        up < 4 && held != null && held.parent is! RenderStack;
        up++
      ) {
        held = held.parent;
      }
      final stack = held?.parent;
      if (stack is RenderStack &&
          (stack.size.width - size.width).abs() < 1 &&
          (stack.size.height - size.height).abs() < 1) {
        if (Matrix4.tryInvert(getTransformTo(null)) case final toThis?) {
          var after = false;
          stack.visitChildren((o) {
            if (after) {
              visit(o, (o) => toThis.multiplied(o.getTransformTo(null)));
            }
            after = after || identical(o, held);
          });
        }
      }
    }
    return (fewestBoxes(found), mixed ? null : ink);
  }

  final _glass = LayerHandle<GlassLayer>();

  @override
  bool get alwaysNeedsCompositing => true;

  @override
  void paint(PaintingContext context, Offset offset) {
    assert(debugCheckHasGlassPage(this));
    if (_presence?.gone ?? false) return;
    final layer = _glass.layer ??= GlassLayer(),
        from = _from,
        before = from?.look ?? _change?.before;
    var size = this.size, pose = _pose;
    if (_drop case final drop?) {
      // What lies on it doesn't stretch with it.
      final k = drop.stretch;
      size = Size(size.width / k, size.height * k);
      // The light it has come with, until that of the finger on it is stronger.
      final own =
          drop.light + drop.lift > pose.light + pose.lift || drop.through > .01;
      pose = GlassPose(
        scaleX: k * pose.scaleX,
        scaleY: pose.scaleY / k,
        shift: this.size.center(-size.center(Offset.zero)) + pose.shift,
        lift: own ? drop.lift : pose.lift,
        light: own ? drop.light : pose.light,
        spread: own ? 20 : pose.spread,
        finger: (own ? drop.finger : pose.finger).scale(1 / k, k),
        through: drop.through,
      );
    }
    (List<Rect>, double?)? found;
    (List<Rect>, double?) words(GlassLook look) =>
        look.optics == null || _drop != null
        ? (const [], null)
        : found ??= _words();
    GlassLaws laws(GlassLook look) => GlassLaws(
      size: size,
      radius: _shape.resolve(size),
      foot: _shape.bottom == null
          ? null
          : math.min(_shape.bottom!, size.shortestSide / 2),
      tail: _tail?.value?.resolve(size),
      kind: look.kind,
      dark: look.dark,
      dense: look.dense,
      contrast: look.contrast,
      column: look.column,
      read: look.read,
      rounded: _shape.radius == null,
      tint: look.tint,
      optics: look.optics,
      words: words(look).$1,
      wordInk: words(look).$2,
      thin: look.thin,
      thickest: _drop?.thick,
    );
    layer
      ..there = _share
      ..toned = _toned > 0;
    layer.set(
      laws(_look),
      offset,
      _dpr,
      pose,
      _presence,
      before: before == null ? null : laws(before),
      share: from?.share ?? _change?.share ?? 1,
    );
    final turn = _turn;
    context.pushLayer(
      layer,
      turn == null
          ? super.paint
          : (context, offset) =>
                context.pushTransform(true, offset, turn, super.paint),
      offset,
    );
  }

  @override
  void dispose() {
    _glass.layer = null;
    super.dispose();
  }
}

/// Draws one glass when the scene is built: only then is it known what lies behind it.
class GlassLayer extends PaneLayer {
  late final _slab = GlassSlab(this);

  /// The glass at rest.
  GlassLaws get laws => _laws!;
  GlassLaws? _laws;

  /// What it looked like before, while it changes, and how much of the new look there is.
  GlassLaws? before;

  /// See [before].
  double share = 1;

  /// How it is touched.
  GlassPose get pose => _pose;
  GlassPose _pose = GlassPose.rest;

  /// Where it lies in the parent layer, as it is touched.
  Rect get rect => _rect;
  Rect _rect = Rect.zero;

  /// How far it is there; fully when null.
  GlassPresence? get presence => _presence;
  GlassPresence? _presence;

  /// See [GlassPane.share].
  GlassShare? there;

  /// Whether toned words lie on it; see [GlassToned].
  bool toned = false;

  /// Device pixels per point.
  double get dpr => _dpr;
  double _dpr = 1;

  /// The group that draws it, if any.
  GlassGroupLayer? group;

  /// What to draw, and where in the parent layer.
  void set(
    GlassLaws laws,
    Offset offset,
    double dpr,
    GlassPose pose,
    GlassPresence? presence, {
    GlassLaws? before,
    double share = 1,
  }) {
    _laws = laws;
    this.before = before;
    this.share = share;
    _pose = pose;
    _presence = presence;
    _dpr = dpr;
    final size = Size(
      laws.size.width * pose.scaleX,
      laws.size.height * pose.scaleY,
    );
    _rect =
        (offset +
            laws.size.center(Offset.zero) +
            pose.shift -
            size.center(Offset.zero)) &
        size;
    _slab.set(laws, _rect, dpr, pose: pose);
    if (before != null) {
      _slab.mix(share, (slab) => slab.set(before, _rect, dpr, pose: pose));
    }
  }

  // The page can change under a glass that doesn't.
  @override
  bool get alwaysNeedsAddToScene => true;

  @override
  Iterable<Pane> panes(PageLayer page) {
    _slab.mark = null;
    return group == null ? [_slab] : const [];
  }

  /// Has its glass draw [mark] in this frame, if it can; [turn] is the way from the mark's device pixels to the page's, which must be this
  /// glass's own but for where it begins.
  bool take(PaneMark mark, List<double> turn, PageLayer page) {
    if (group != null || there != null || !_slab.takesMark) return false;
    final own = _slab.placed(page);
    for (var i = 0; i < 4; i++) {
      if ((own[i] - turn[i]).abs() > 1e-6) return false;
    }
    _slab.mark = mark;
    return true;
  }

  @override
  void addToScene(ui.SceneBuilder builder) {
    if (group case final group?) return group.draw(builder, this);
    final fade = 255 * (_presence?.fade ?? 1),
        whole = (fade * (there?.glass ?? 1)).round(),
        content = (fade * (there?.words ?? 1)).round();
    if (whole == 0 && content == 0) return;
    void part(int share, VoidCallback draw) {
      if (share == 0) return;
      if (share < 255) builder.pushOpacity(share);
      draw();
      if (share < 255) builder.pop();
    }

    void draw() {
      if (whole == content) {
        return part(whole, () {
          _slab.draw(builder);
          addContent(builder);
        });
      }
      part(whole, () => _slab.draw(builder));
      part(content, () {
        // Toned words are a step from the glass under them: where they fade apart from it, their layer starts from the glass, not from
        // nothing. Elsewhere in it the glass lies on itself and shows as it is.
        if (toned) part(whole, () => _slab.draw(builder));
        addContent(builder);
      });
    }

    if (builder is! PageRecorder) return draw();
    _slab.prepare(builder);
    builder.glass(_slab.box(builder.page), draw);
  }

  /// What is on the glass. The light of a touch falls on it as it does on the glass.
  void addContent(ui.SceneBuilder builder) {
    final pose = _pose,
        lit =
            pose.light + pose.lift > 0 &&
            pose.through < .01 &&
            !BesideLayer.carriesGlass(this);
    if (lit) {
      final at =
          _rect.size.center(Offset.zero) +
          Offset(pose.finger.dx * pose.scaleX, pose.finger.dy * pose.scaleY);
      Color white(double r) => Color.fromRGBO(
        255,
        255,
        255,
        1 - (1 - pose.lift) * (1 - pose.light * math.exp(-r * r / 2)),
      );
      builder.pushShaderMask(
        ui.Gradient.radial(
          at,
          3 * pose.spread * pose.scale,
          [for (var i = 0; i <= 12; i++) white(i / 4)],
          [for (var i = 0; i <= 12; i++) i / 12],
        ),
        _rect,
        BlendMode.srcATop,
      );
    }
    // Toned words are a step from the glass under them, and the light's layer would part them from it: they are left out of it and added
    // after it, where they take the light that is on the glass.
    final apart = lit && toned;
    GlassToneLayer.hidden = apart;
    addChildrenToScene(builder);
    GlassToneLayer.hidden = false;
    if (lit) builder.pop();
    if (apart) _addToned(this, builder);
  }

  // The toned words in [layer], each in what moves and clips it there, the rest left out.
  static void _addToned(ContainerLayer layer, ui.SceneBuilder builder) {
    for (
      var child = layer.firstChild;
      child != null;
      child = child.nextSibling
    ) {
      if (child is GlassToneLayer) {
        child.addToScene(builder);
      } else if (child is ContainerLayer && _holdsToned(child)) {
        var pushed = true;
        switch (child) {
          case TransformLayer(:final transform?, :final offset):
            builder.pushTransform(
              (Matrix4.translationValues(
                offset.dx,
                offset.dy,
                0,
              )..multiply(transform)).storage,
            );
          // One that is whole is left out, as Flutter does: in a browser it would still part the words from the glass.
          case OpacityLayer(:final alpha?, :final offset) when alpha < 255:
            builder.pushOpacity(alpha, offset: offset);
          case OffsetLayer(:final offset) || LeaderLayer(:final offset):
            builder.pushOffset(offset.dx, offset.dy);
          case ClipRectLayer(:final clipRect?, :final clipBehavior):
            builder.pushClipRect(clipRect, clipBehavior: clipBehavior);
          case ClipRRectLayer(:final clipRRect?, :final clipBehavior):
            builder.pushClipRRect(clipRRect, clipBehavior: clipBehavior);
          case ClipPathLayer(:final clipPath?, :final clipBehavior):
            builder.pushClipPath(clipPath, clipBehavior: clipBehavior);
          case FollowerLayer() when child.getLastTransform() != null:
            builder.pushTransform(child.getLastTransform()!.storage);
          default:
            pushed = false;
        }
        _addToned(child, builder);
        if (pushed) builder.pop();
      }
    }
  }

  static bool _holdsToned(ContainerLayer layer) {
    for (
      var child = layer.firstChild;
      child != null;
      child = child.nextSibling
    ) {
      if (child is GlassToneLayer ||
          child is ContainerLayer &&
              child is! GlassLayer &&
              _holdsToned(child)) {
        return true;
      }
    }
    return false;
  }

  // The group looks for its glass anew for every frame.
  @override
  void detach() {
    group = null;
    super.detach();
  }

  @override
  void dispose() {
    _slab.dispose();
    super.dispose();
  }
}
