import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart' show RawPressReachScope;

import 'change.dart';
import 'concentric.dart';
import 'dim.dart';
import 'fonts.dart';
import 'group.dart';
import 'keyboard_gate.dart';
import 'laws.dart';
import 'motion.dart';
import 'needs.dart';
import 'on_glass.dart' show OnGlass;
import 'page.dart';
import 'presence.dart';
import 'press_reach.dart';
import 'programs.dart';
import 'run.dart';
import 'scaled.dart' show MacScaled;
import 'sizes.dart' show macSizesAt;
import 'slab.dart';
import 'soft.dart';
import 'source.dart' show GlassSourceBox;
import 'style.dart';
import 'tone.dart';
import 'tones.dart';
import 'squircle.dart';
import 'ramp.dart';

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
    this.tintAmount,
    this.child,
  }) : assert(tintAmount == null || (tintAmount >= -1 && tintAmount <= 1));

  /// Whether the glass on it lets through only a hint of what is behind it, for people who read it better that way.
  ///
  /// When null it is as the page around this one has it, or as the system's setting is on iOS, macOS, Windows and the web. It isn't
  /// asked for elsewhere.
  /// In a web build without WebAssembly it is always so, unless the app asks for glass there too ([GlassHost.glassWithoutWasm], [loadGlass]).
  /// Glass with more contrast goes by [MediaQueryData.highContrast], and by the setting on macOS and in the browser.
  final bool? reduceTransparency;

  /// The accent of the parts on it given no colour of their own, and of the ring that shows where the keyboard is. When null it is as the
  /// page around this one has it, or [GlassAccent.blue].
  final GlassAccent? accent;

  /// How the glass on it looks and moves. When null it is as the page around this one has it, or [GlassStyle.standard].
  final GlassStyle? style;

  /// How tinted the glass on it is, from -1 to 1, as Apple's Tint Amount in Settings > Appearance > Liquid Glass: -1 is its clear end, where
  /// glass lets more of the page through and frosts it less, 0 its default, and 1 its tinted end, where glass is more opaque and frosted more,
  /// so that what is on it stands out more. When null it is as the page around this one has it, or 0.
  ///
  /// No platform tells an app where its user has set Apple's slider, so an app that wants to follow it offers a setting of its own. It may
  /// change while the app runs: only the glass is drawn again. With Reduce Transparency glass is as Apple draws it then, whatever the amount,
  /// and with Increase Contrast only its frost follows the amount, as on Apple's. The clear lens under a finger, of a [GlassSlider], a
  /// [GlassSwitch] and a [GlassSegmentedControl], is the same at any amount.
  final double? tintAmount;

  /// The [style] of the glass at [context].
  static GlassStyle styleOf(BuildContext context) => pageStyle(context);

  /// The [accent]'s colour at [context], for its brightness and contrast. [GlassAccent.blue] is a Mac's blue there with a Mac's sizes.
  ///
  /// While an alert, a confirmation dialog, a sheet or a popover is over the page, the page's controls in this colour are grey, as iOS has
  /// them: a [GlassButton] or a [GlassSwitch] given it, a [GlassSlider]. Words and pictures in it keep it.
  static Color accentOf(BuildContext context) => pageAccent(context).resolve(
    MediaQuery.platformBrightnessOf(context),
    highContrast: Needs.of(context).contrast,
  );

  /// The [accent] for words at [context], such as a time or a command: [accentOf], except where a Mac's blue would be too dark to read, on dark
  /// glass. There it is the lighter blue of a Mac's links. An accent of your own is given as it is.
  static Color accentWordsOf(BuildContext context) => accentWords(
    context,
    (GlassWords.of(context)?.brightness ??
                MediaQuery.platformBrightnessOf(context)) ==
            Brightness.dark
        ? 1
        : 0,
    Needs.of(context).contrast ? 1 : 0,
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
  Widget build(BuildContext context) => RawPressReachScope(
    reach: buttonReach(context),
    child: NeedsScope(
      dense: reduceTransparency,
      child: _Accent(
        accent:
            accent ??
            context.dependOnInheritedWidgetOfExactType<_Accent>()?.accent,
        child: Fonts(
          child: GlassSettings.page(
            style: style,
            pageAmount: tintAmount != null,
            child: _Page(amount: tintAmount, child: child),
          ),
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

/// [child] with [accent] as its page's, where there is one.
Widget withAccent(GlassAccent? accent, Widget child) =>
    accent == null ? child : _Accent(accent: accent, child: child);

// The accent that the page was given: an app's own, or the system's blue, whatever the sizes are at [context].
GlassAccent _given(BuildContext context) =>
    context.dependOnInheritedWidgetOfExactType<_Accent>()?.accent ??
    GlassAccent.blue;

/// The page's accent at [context]: an app's own, or the system's blue, which with a Mac's sizes is a Mac's.
GlassAccent pageAccent(BuildContext context) =>
    systemBlue(context) && (macSizesAt(context) || MacScaled.isOver(context))
    ? macBlue
    : _given(context);

/// Whether [tint] is the page's accent. An app may have read the system's blue where the sizes were others: that is it as well.
bool isAccent(BuildContext context, Color? tint) {
  if (tint == GlassScope.accentOf(context)) return true;
  if (!systemBlue(context)) return false;
  final brightness = MediaQuery.platformBrightnessOf(context),
      contrast = Needs.of(context).contrast;
  return tint == GlassAccent.blue.resolve(brightness, highContrast: contrast) ||
      tint == macBlue.resolve(brightness, highContrast: contrast);
}

/// The page's accent between its tones, [dark] and [strong] each from 0 to 1 as the parts ease between them: for words, pictures and
/// charts, which keep it under an alert, a sheet or a popover.
Color accentTone(BuildContext context, double dark, double strong) =>
    pageAccent(context).tones.at(dark, strong);

/// The same for a link: a Mac has a blue of its own for them.
Color linkTone(BuildContext context, double dark, double strong) =>
    pageAccent(context) == macBlue
    ? macLink.at(dark, strong)
    : accentTone(context, dark, strong);

/// The same for words in the accent and what stands for words, as a check mark. A Mac's blue is hard to read on dark glass; there they are in the
/// lighter one of its links.
Color accentWords(BuildContext context, double dark, double strong) {
  final tone = accentTone(context, dark, strong);
  return GlassWords.of(context) == null && !OnGlass.of(context)
      ? tone
      : Color.lerp(tone, linkTone(context, dark, strong), dark)!;
}

/// The accent of a control, which is grey while an alert, a sheet or a popover is over its page; [what] is in it.
Color controlTone(
  BuildContext context,
  double dark,
  double strong, [
  Tinted what = Tinted.fill,
]) => greyed(
  context,
  what == Tinted.words
      ? accentWords(context, dark, strong)
      : accentTone(context, dark, strong),
  what,
);

/// The [tint] an app gives a control: grey as [controlTone] is when it is the page's accent, and any other colour as it is.
Color controlTint(
  BuildContext context,
  Color tint, [
  Tinted what = Tinted.fill,
]) => isAccent(context, tint) ? greyed(context, tint, what) : tint;

/// What glass a control dyes in [tint] is on its way to, as [controlTint] says: a grey, on which [words] read well where they are given.
GlassFade? controlFade(BuildContext context, Color tint, [Color? words]) {
  if (!isAccent(context, tint)) return null;
  final fade = greyedGlass(context);
  return fade == null || words == null
      ? fade
      : (to: strongTint(fade.to, words), share: fade.share);
}

/// The accent of a control as a fill under white words ([AccentTones.underWhite]).
Color accentUnderWhite(BuildContext context, double dark, double strong) =>
    greyed(context, pageAccent(context).underWhite.at(dark, strong));

/// The same under a chosen row of a table or a list: with a Mac's sizes deeper ([AccentTones.chosenRow]).
Color accentRow(BuildContext context, double dark, double strong) =>
    macSizesAt(context)
    ? greyed(context, pageAccent(context).chosenRow.at(dark, strong))
    : accentUnderWhite(context, dark, strong);

/// Whether the page keeps the system's blue, which some parts draw apart from an app's own accent, as Apple does.
bool systemBlue(BuildContext context) {
  final given = _given(context);
  // What a part on a Mac opens has been given the Mac's.
  return given == GlassAccent.blue || given == macBlue;
}

class _Page extends SingleChildRenderObjectWidget {
  const _Page({required this.amount, super.child});

  final double? amount;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderGlassScope(MediaQuery.devicePixelRatioOf(context), amount);

  @override
  void updateRenderObject(BuildContext context, RenderObject renderObject) =>
      (renderObject as _RenderGlassScope)
        ..dpr = MediaQuery.devicePixelRatioOf(context)
        ..amount = amount;
}

class _RenderGlassScope extends RenderProxyBox {
  _RenderGlassScope(this._dpr, this._amount);

  double _dpr;
  set dpr(double v) {
    if (v == _dpr) return;
    _dpr = v;
    markNeedsPaint();
  }

  // See GlassScope.tintAmount. The glass reads it as it is drawn: a new amount draws it again, and nothing on the page paints again.
  double? _amount;
  set amount(double? v) {
    if (v == _amount) return;
    _amount = v;
    _page.layer?.ownAmount = v;
    markNeedsCompositedLayerUpdate();
  }

  final _page = LayerHandle<PageLayer>();

  // Its own layer, so that the page's origin is always (0, 0).
  @override
  bool get isRepaintBoundary => true;

  // Running while the app's first frame waits for the shaders it is drawn with: three seconds at most.
  Timer? _waits;

  // Whether it has waited: once is enough.
  var _hasWaited = false;

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    GlassPrograms.news.addListener(markNeedsPaint);
    if (GlassPrograms.plain || GlassPrograms.complete) return;
    GlassPrograms.load();
    _wait();
  }

  void _wait() {
    final binding = WidgetsBinding.instance;
    if (_hasWaited ||
        !GlassPrograms.awaited ||
        GlassPrograms.late ||
        binding.firstFrameRasterized) {
      return;
    }
    _hasWaited = true;
    binding.deferFirstFrame();
    _waits = Timer(GlassPrograms.patience, _show);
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
    _hasWaited = false;
    GlassPrograms.news.removeListener(markNeedsPaint);
    super.detach();
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    final page = _page.layer ??= PageLayer();
    page
      ..size = size
      ..dpr = _dpr
      ..ownAmount = _amount;
    context.pushLayer(page, super.paint, offset);
    // A page may have all its glass and not yet what a shape of glass is drawn with, which is asked for only as one paints.
    if (ShapePrograms.isComing) _wait();
    // Only now is it known which they are. [GlassPrograms.news] brings it back here once they have come: that frame is the first to show.
    if (_waits != null && GlassPrograms.ready && !GlassPrograms.pageWaits) {
      if (GlassPrograms.meet(page.programs.toSet()) &&
          !ShapePrograms.isComing) {
        _show();
      }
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

/// Whether [a] and [b] lie on one page of glass, or both on none.
bool sameGlassPage(BuildContext a, BuildContext b) =>
    a.findAncestorRenderObjectOfType<_RenderGlassScope>() ==
    b.findAncestorRenderObjectOfType<_RenderGlassScope>();

/// [grown] kept inside [room], the page 4 points in from its edges, or no further out than [rest] lies, all three in the same points:
/// glass of a style that moves in its own way stays on the screen however a finger grows or pulls it, slowing over its last 6 points
/// before it stops. Apple's glass moves as measured, past the edge too.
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
  const GlassShape.capsule()
    : radius = null,
      bottom = null,
      concentric = false,
      uniform = false;

  /// A rectangle with corners of [radius] that ease into its sides.
  const GlassShape.rounded(double this.radius, {this.bottom})
    : concentric = false,
      uniform = false;

  /// Corners that follow those of what holds the part, as a button in the corner of a card has them: each is as round as the container's there
  /// less the distance to the container's sides, the larger of the two. In a card of 26 a button 8 points in has corners of 18, and one in
  /// the middle has none.
  ///
  /// The containers are a [GlassCard], a [GlassListSection]'s card, a [GlassSheet], a [GlassPopover], a box of the app's own in a
  /// [GlassContainerShape], and the page where the platform tells how round the screen's corners are. No corner is less round than
  /// [minimum], and with [uniform] all four are as round as the roundest. Where nothing holds the part it has corners of [minimum], or without
  /// one the outline it has by itself.
  ///
  /// Glass in a [GlassGroup] has four alike, as round as the roundest.
  /// What opens over the page, as a sheet, a popover or a menu, lies in nothing. A picture takes such corners with a [GlassConcentricClip].
  ///
  /// ```dart
  /// GlassButton(shape: const GlassShape.concentric(minimum: 8), onPressed: save, child: const Text('Save'))
  /// ```
  const GlassShape.concentric({double? minimum, this.uniform = false})
    : radius = minimum,
      bottom = null,
      concentric = true;

  /// The corner radius, or null for fully rounded ends. The least of one where it is [concentric].
  final double? radius;

  /// The radius of the two lower corners where it is another one, as on a sheet that follows the corners of the screen. Glass in a [GlassGroup]
  /// has only one.
  final double? bottom;

  /// Whether its corners follow those of what holds the part.
  final bool concentric;

  /// Whether all four of its [concentric] corners are as round as the roundest.
  final bool uniform;

  /// The radius on a glass of [size].
  double resolve(Size size) =>
      math.min(radius ?? double.infinity, size.shortestSide / 2);

  /// Its four corners on a box of [size].
  @internal
  BorderRadius cornersOn(Size size) {
    final r = Radius.circular(resolve(size));
    return BorderRadius.vertical(
      top: r,
      bottom: bottom == null
          ? r
          : Radius.circular(math.min(bottom!, size.shortestSide / 2)),
    );
  }

  /// It as a path around [rect], for what is drawn along its edge.
  Path path(Rect rect) =>
      Squircle.path(cornersOn(rect.size).toRSuperellipse(rect));

  @override
  bool operator ==(Object other) =>
      other is GlassShape &&
      other.radius == radius &&
      other.bottom == bottom &&
      other.concentric == concentric &&
      other.uniform == uniform;

  @override
  int get hashCode => Object.hash(radius, bottom, concentric, uniform);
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
    this.from,
    this.union,
    this.tail,
    this.child,
  }) : fade = null,
       name = null,
       face = null;

  /// The same, with what only this package's own parts set.
  @internal
  const Glass.internal({
    super.key,
    this.kind = GlassKind.regular,
    this.shape = const GlassShape.capsule(),
    this.brightness,
    this.tint,
    this.fade,
    this.touch,
    this.shown = true,
    this.from,
    this.union,
    this.name,
    this.face,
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

  /// What the [tint] is on its way to, while something presented greys it.
  @internal
  final GlassFade? fade;

  /// How it answers a finger; not at all when null. It takes no part in gestures: buttons and sliders on it work as usual.
  final GlassTouch? touch;

  /// Whether it is there. It comes and goes by itself when this changes, and keeps its place in the layout meanwhile and afterwards.
  ///
  /// Glass fades in and out. In a [GlassGroup] it comes out of the nearest glass within reach and goes back into it, or out of [from]. While it
  /// isn't there, no finger, key or screen reader finds what lies on it.
  final bool shown;

  /// The glass this one comes out of and goes back into, by its key: a [Glass], a [GlassButton] or a [GlassButtonGroup], looked up in this
  /// one's [GlassGroup], however far away.
  ///
  /// Where that glass goes as this one comes, or comes as this one goes, the one turns into the other, as two views of one glass effect ID
  /// do in Apple's containers: the glass moves from the one's box to the other's in the shape of the one it turns into, and what lies on each
  /// fades where it is. Without it, glass comes out of the nearest glass within reach and fades in where there is none, as Apple's does;
  /// reaching for glass further away is this package's own. Rigid glass ([GlassFeel.stickiness] 0) fades where it is instead, and for people
  /// who ask for less motion nothing crosses the page: glass out of reach fades where it is, as Apple's does.
  ///
  /// While it comes or goes, exactly one piece of its group may have this key; none or two is an error that names it.
  final Key? from;

  /// Glass of one union in its [GlassGroup] is drawn as one glass, as Apple's glassEffectUnion does: in the shape of the first of it, fitted
  /// over the box around all of it as SwiftUI fits a shape to a frame, so that a capsule, round glass too, spans it with round ends and other
  /// corners keep theirs. Only a circle, which [GlassShape] does not offer, would stay a circle in the middle of the box and leave the others
  /// without glass, as Apple's does. What lies on each stays where it is, with its own touch, focus and name. It is the first one's glass
  /// too, tint and all; clear and regular glass, which never share a group, never join.
  ///
  /// Glass that joins gives up its own glass at once and the union's springs over to it; glass that parts grows again where it is while the
  /// union's springs back. Alone, or outside a group, it is drawn as it is without one.
  final Object? union;

  /// The key it goes by in its group where that isn't its own: a [GlassButton]'s.
  @internal
  final Key? name;

  /// Off glass ([GlassSettings.glass]), what it is filled with instead of the colours of glass, with no rim and no shadow: a [GlassButton]'s
  /// own face, or nothing where the button draws its face itself.
  @internal
  final Color? face;

  /// Its tail, if any, which comes out of its box. It is read when the glass is painted, so it can be set where the glass is laid out.
  ///
  /// Glass in a [GlassGroup] has none.
  final ValueListenable<GlassTail?>? tail;

  /// What is on the glass. It grows and stretches with it.
  final Widget? child;

  @override
  State<Glass> createState() => _GlassState();
}

/// Gives the glass in [child] a [presence] that something else moves, as a bar's search does with the bar's other buttons. Glass that is
/// not shown itself keeps its own. Not exported.
@internal
class GlassLed extends InheritedWidget {
  /// Creates it.
  const GlassLed({super.key, required this.presence, required super.child});

  /// How far the glass is there.
  final GlassPresence presence;

  @override
  bool updateShouldNotify(GlassLed old) => old.presence != presence;
}

class _GlassState extends State<Glass> with TickerProviderStateMixin {
  GlassMotion? _motion;
  GlassPresence? _presence;
  GlassChange? _change;
  GlassUnite? _unite;
  GlassLook? _look;
  double _grey = 0;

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
      (_presence ??= GlassPresence(this, shown: old.shown)).go(
        shown: widget.shown,
        still: Moves.of(context) == Moves.none,
        steady: GlassSteady.of(context),
      );
    }
    if (widget.union != old.union) {
      (_unite ??= GlassUnite(this)).go(
        from: old.union,
        to: widget.union,
        calm: Moves.of(context) == Moves.calm,
        still: Moves.of(context) == Moves.none,
      );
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
    _unite?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final look = lookOf(
          context,
          widget.kind,
          widget.brightness,
          widget.tint,
          null,
          widget.fade,
          widget.face,
        ),
        before = _look;
    _look = look;
    _motion?.feel = Moves.of(context) == Moves.all
        ? pageStyle(context).feel
        : GlassFeel.standard;
    // A tint that greys under what is presented, or comes back, has its own time.
    final grey = TintDimScope.maybeOf(context)?.share() ?? 0,
        greying = grey != _grey && before?.tint != null && look.tint != null;
    _grey = grey;
    if (before != null && before != look) {
      (_change ??= GlassChange(
        this,
      )).go(before, look, still: greying || Moves.of(context) == Moves.none);
    }
    final held = switch (widget.child) {
      null => null,
      final child => GlassMotionScope(
        motion: _motion,
        child: KeyboardGate(open: widget.shown, child: _words(look, child)),
      ),
    };
    return placedGlass(
      context,
      widget.shape,
      builder: (shape) => _pane(look, shape, held),
    );
  }

  Widget _pane(GlassLook look, GlassShape shape, Widget? held) {
    final shared = context.dependOnInheritedWidgetOfExactType<GlassShared>();
    return GlassPane(
      look: look,
      shape: shape,
      dpr: MediaQuery.devicePixelRatioOf(context),
      touch: Moves.of(context).touch(widget.touch),
      motion: _motion,
      presence: widget.shown && !(_presence?.changing ?? false)
          ? context.dependOnInheritedWidgetOfExactType<GlassLed>()?.presence ??
                _presence
          : _presence,
      change: _change,
      from: GlassFromBar.of(context, look),
      id: widget.name ?? widget.key,
      source: widget.from,
      union: widget.union,
      unite: _unite,
      tail: widget.tail,
      share: shared?.share,
      shadow: shared?.shadow ?? 1,
      // What lies on a pane is no pane.
      child: held != null && (look.thin > 0 || look.pane > 0)
          ? GlassPanel(thin: 0, child: held)
          : held,
    );
  }

  // Words and icons without a colour of their own are in full ink on glass, also where a Mac's page has them softer. Clear glass turns dark
  // for people who ask for less transparency or more contrast, and they turn white with it.
  Widget _words(GlassLook look, Widget child) {
    final clear = widget.kind == GlassKind.clear, turned = _turned(look);
    const white = Color(0xFFFFFFFF);
    return GlassWords(
      brightness: look.dark || turned ? Brightness.dark : Brightness.light,
      panel: !clear && look.thin > 0,
      child: DefaultTextStyle.merge(
        style: TextStyle(
          color: turned
              ? white
              : inkOnGlass(DefaultTextStyle.of(context).style.color),
        ),
        child: IconTheme.merge(
          data: IconThemeData(
            color: turned ? white : inkOnGlass(IconTheme.of(context).color),
          ),
          child: child,
        ),
      ),
    );
  }
}

/// Whether clear glass of [look] is dark on a light page; see [clearTurnsDark]. In a colour of its own it isn't.
bool _turned(GlassLook look) =>
    look.kind == GlassKind.clear &&
    (look.dense || look.contrast) &&
    !look.dark &&
    (look.tint?.a ?? 0) == 0;

/// Marks [child] as lying on a pane of [look] that a part draws itself; see [GlassWords]. Where clear glass has turned dark, words and icons
/// without a colour of their own are white. Not exported.
class OnPane extends StatelessWidget {
  /// Marks it.
  const OnPane({
    super.key,
    required this.look,
    this.panel = false,
    required this.child,
  });

  /// What the pane is made of.
  final GlassLook look;

  /// See [GlassWords.panel].
  final bool panel;

  /// What lies on it.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final white = _turned(look) ? const Color(0xFFFFFFFF) : null;
    return GlassWords(
      brightness: look.dark || white != null
          ? Brightness.dark
          : Brightness.light,
      panel: panel,
      child: DefaultTextStyle.merge(
        style: TextStyle(color: white),
        child: IconTheme.merge(
          data: IconThemeData(color: white),
          child: child,
        ),
      ),
    );
  }
}

/// How much there is of glass and of what lies on it, 0 to 1 each, where one of them comes or goes before the other.
typedef GlassShare = ({double glass, double words});

/// Says how much there is of the glass in [child] and of what lies on it. Not exported.
class GlassShared extends InheritedWidget {
  /// Creates it.
  const GlassShared({
    super.key,
    required this.share,
    this.shadow = 1,
    required super.child,
  });

  /// How much; all when null.
  final GlassShare? share;

  /// How much of its shadow the glass that there is casts, 0 to 1.
  final double shadow;

  @override
  bool updateShouldNotify(GlassShared old) =>
      old.share != share || old.shadow != shadow;
}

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
    this.id,
    this.source,
    this.union,
    this.unite,
    this.drop,
    this.tail,
    this.share,
    this.shadow = 1,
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

  /// Its key in its group, and the key of the glass it comes out of; see [Glass.from].
  final Key? id, source;

  /// The glass it is drawn as one with; see [Glass.union].
  final Object? union;

  /// How far it is one with the rest of its [union] while it joins or parts.
  final GlassUnite? unite;

  /// What is different about it on its way out of other glass.
  final GlassDrop? drop;

  /// See [Glass.tail].
  final ValueListenable<GlassTail?>? tail;

  /// How much there is of it and of what lies on it; all when null. In a [GlassGroup], pieces that touch have as much glass as the one that has
  /// most.
  final GlassShare? share;

  /// How much of its shadow it casts, 0 to 1.
  final double shadow;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderGlass(look, shape, dpr, touch, motion, presence, change)
        ..from = from
        ..id = id
        ..source = source
        ..union = union
        ..unite = unite
        ..drop = drop
        ..tail = tail
        ..share = share
        ..shadow = shadow;

  @override
  void updateRenderObject(BuildContext context, RenderObject renderObject) =>
      (renderObject as _RenderGlass)
        ..update(look, shape, dpr, touch, motion, presence, change)
        ..from = from
        ..id = id
        ..source = source
        ..union = union
        ..unite = unite
        ..drop = drop
        ..tail = tail
        ..share = share
        ..shadow = shadow;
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

class _RenderGlass extends RenderProxyBox implements GlassSourceBox {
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

  @override
  GlassLook get look => _look;
  @override
  GlassShape get shape => _shape;
  @override
  GlassTouch? get touch => _touch;
  @override
  GlassMotion? get motion => _motion;
  @override
  GlassChange? get change => _change;
  @override
  GlassShare? get share => _share;
  @override
  ContainerLayer? get held => _glass.layer;

  @override
  bool get lent => _lent;
  bool _lent = false;
  @override
  set lent(bool value) {
    if (value == _lent) return;
    _lent = value;
    // It may have left the page while it was lent.
    if (attached) markNeedsPaint();
  }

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
    if (shape != _shape) {
      if (attached) changesOf(_shape)?.removeListener(markNeedsPaint);
      if (attached) changesOf(shape)?.addListener(markNeedsPaint);
    }
    _shape = shape;
    _dpr = dpr;
    markNeedsPaint();
  }

  /// See [GlassPane.id].
  Key? id, source;

  /// See [GlassPane.union].
  Object? get union => _union;
  Object? _union;
  set union(Object? value) {
    if (value == _union) return;
    _union = value;
    markNeedsPaint();
  }

  GlassUnite? _unite;
  set unite(GlassUnite? value) {
    if (value == _unite) return;
    if (attached) _unite?.removeListener(markNeedsPaint);
    _unite = value;
    if (attached) _unite?.addListener(markNeedsPaint);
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
    changesOf(_shape)?.addListener(markNeedsPaint);
    _tail?.addListener(markNeedsPaint);
    _motion?.addListener(_posed);
    _presence?.addListener(_changed);
    _change?.addListener(markNeedsPaint);
    _unite?.addListener(markNeedsPaint);
  }

  @override
  void detach() {
    changesOf(_shape)?.removeListener(markNeedsPaint);
    _tail?.removeListener(markNeedsPaint);
    _change?.removeListener(markNeedsPaint);
    _motion?.removeListener(_posed);
    _presence?.removeListener(_changed);
    _unite?.removeListener(markNeedsPaint);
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
          filmed: (_look.optics?.rimFilm ?? 0) > 0,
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

  double _shadow = 1;
  set shadow(double value) {
    if (value == _shadow) return;
    _shadow = value;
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
    final tail = _tail?.value?.resolve(size),
        corners = switch (_shape.cornersOn(size)) {
          final c => [
            for (final r in [
              c.topLeft,
              c.topRight,
              c.bottomLeft,
              c.bottomRight,
            ])
              r.x,
          ],
        };
    GlassLaws laws(GlassLook look) => GlassLaws(
      size: size,
      radius: math.max(corners[0], corners[1]),
      corners: tail == null ? corners : null,
      tail: tail,
      kind: look.kind,
      dark: look.dark,
      dense: look.dense,
      contrast: look.contrast,
      column: look.column,
      read: look.read,
      rounded: _shape.radius == null,
      tint: look.tint,
      fade: look.fade,
      optics: _shadow == 1
          ? look.optics
          : switch (look.optics ?? GlassOptics.standard) {
              final its => its.copyWith(shadow: its.shadow * _shadow),
            },
      words: words(look).$1,
      wordInk: words(look).$2,
      thin: look.thin,
      pane: look.pane,
      glass: look.glass,
      amount: look.amount,
      face: look.face,
      thickest: _drop?.thick,
    );
    layer
      ..there = _share
      ..lent = _lent
      ..toned = _toned > 0
      ..id = id
      ..source = source
      ..union = _union
      ..unite = _unite;
    layer.set(
      laws(_look),
      offset,
      _dpr,
      pose,
      _presence,
      before: before == null ? null : laws(before),
      share: from?.share ?? _change?.share ?? 1,
    );
    // Lent, what lies on it is moved with the glass that is drawn for it.
    final turn = _lent ? null : _turn;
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

  /// Whether it is drawn elsewhere; see [GlassSourceBox].
  bool lent = false;

  /// Device pixels per point.
  double get dpr => _dpr;
  double _dpr = 1;

  /// The group that draws it, if any.
  GlassGroupLayer? group;

  /// Its key in its group, and the key of the glass it comes out of; see [Glass.from].
  Key? id, source;

  /// The glass it is drawn as one with in its group, and how far it is one with it; see [Glass.union].
  Object? union;

  /// See [union].
  GlassUnite? unite;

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
    return group == null && !lent && there?.glass != 0 ? [_slab] : const [];
  }

  /// Has its glass draw [mark] in this frame, if it can; [turn] is the way from the mark's device pixels to the page's, which must be this
  /// glass's own but for where it begins.
  bool take(PaneMark mark, List<double> turn, PageLayer page) {
    if (group != null || lent || there != null || !_slab.takesMark) {
      return false;
    }
    final own = _slab.placed(page);
    for (var i = 0; i < 4; i++) {
      if ((own[i] - turn[i]).abs() > 1e-6) return false;
    }
    _slab.mark = mark;
    return true;
  }

  @override
  void addToScene(ui.SceneBuilder builder) {
    if (lent) return;
    if (group case final group?) return group.draw(builder, this);
    final fade = 255 * (_presence?.fade ?? 1),
        whole = (fade * (there?.glass ?? 1)).round(),
        content = (fade * (there?.words ?? 1)).round();
    if (whole == 0 && content == 0) return;
    void part(int share, VoidCallback draw) {
      if (share == 0) return;
      if (share < 255) forOneFrame(builder, builder.pushOpacity(share));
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
      if (!toned || content == 0 || content == 255) {
        part(whole, () => _slab.draw(builder));
        return part(content, () => addContent(builder));
      }
      // Toned words are a step from the glass under them, and a layer starts from nothing: where words fade apart from the glass, it lies in
      // their layer. There is as much of it in there as makes it [whole] with that layer's own strength, and the rest of it under that.
      if (whole > content) {
        part(
          (255 * (whole - content) / (255 - content)).round(),
          () => _slab.draw(builder),
        );
      }
      part(content, () {
        // Its shadow is under that layer then.
        final again = whole > content && laws.tail == null;
        if (again) {
          forOneFrame(builder, builder.pushClipPath(_slab.outline));
        }
        part(
          math.min((255 * whole / content).round(), 255),
          () => _slab.draw(builder),
        );
        if (again) builder.pop();
        addContent(builder);
      });
    }

    if (builder is! PageRecorder || there?.glass == 0) return draw();
    _slab.prepare(builder);
    builder.glass(_slab.box(builder.page), draw);
  }

  /// The glass that [layer] lies on, if any.
  static GlassLayer? under(Layer layer) {
    var l = layer.parent;
    while (l != null && l is! GlassLayer) {
      l = l.parent;
    }
    return l as GlassLayer?;
  }

  /// The glass alone, once more, for what lies on it in a layer of its own.
  void addGlass(ui.SceneBuilder builder) => switch (group) {
    _ when lent => null,
    final group? => group.addGlass(builder, this),
    _ => _slab.draw(builder),
  };

  /// What is on the glass. The light of a touch falls on it as it does on the glass. Without [withToned] it leaves out the toned words and
  /// fills ([GlassToned]), which [addToned] adds alone.
  void addContent(ui.SceneBuilder builder, {bool withToned = true}) {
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
      forOneFrame(
        builder,
        builder.pushShaderMask(
          Ramp.radial(
            at,
            3 * pose.spread * pose.scale,
            [for (var i = 0; i <= 12; i++) white(i / 4)],
            [for (var i = 0; i <= 12; i++) i / 12],
          ),
          _rect,
          BlendMode.srcATop,
        ),
      );
    }
    // Toned words are a step from the glass under them, and the light's layer would part them from it: they are left out of it and added
    // after it, where they take the light that is on the glass.
    final apart = lit && toned;
    GlassToneLayer.hidden = apart || !withToned;
    addChildrenToScene(builder);
    GlassToneLayer.hidden = false;
    if (lit) builder.pop();
    if (apart && withToned) _addToned(this, this, builder);
  }

  /// Adds only the toned words and fills on the glass, each in what moves and clips it there; see [addContent].
  void addToned(ui.SceneBuilder builder) => _addToned(this, this, builder);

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

// The toned words in [layer], each in what moves and clips it there, the rest left out.
void _addToned(OneFrame of, ContainerLayer layer, ui.SceneBuilder builder) {
  for (var child = layer.firstChild; child != null; child = child.nextSibling) {
    if (child is GlassToneLayer) {
      child.addToScene(builder);
    } else if (child is ContainerLayer && _holdsToned(child)) {
      final ui.EngineLayer? begun = switch (child) {
        TransformLayer(:final transform?, :final offset) =>
          builder.pushTransform(
            (Matrix4.translationValues(
              offset.dx,
              offset.dy,
              0,
            )..multiply(transform)).storage,
          ),
        // One that is whole is left out, as Flutter does: in a browser it would still part the words from the glass.
        OpacityLayer(:final alpha?, :final offset) when alpha < 255 =>
          builder.pushOpacity(alpha, offset: offset),
        OffsetLayer(:final offset) ||
        LeaderLayer(:final offset) => builder.pushOffset(offset.dx, offset.dy),
        ClipRectLayer(:final clipRect?, :final clipBehavior) =>
          builder.pushClipRect(clipRect, clipBehavior: clipBehavior),
        ClipRRectLayer(:final clipRRect?, :final clipBehavior) =>
          builder.pushClipRRect(clipRRect, clipBehavior: clipBehavior),
        ClipRSuperellipseLayer(
          :final clipRSuperellipse?,
          :final clipBehavior,
        ) =>
          builder.pushClipRSuperellipse(
            clipRSuperellipse,
            clipBehavior: clipBehavior,
          ),
        ClipPathLayer(:final clipPath?, :final clipBehavior) =>
          builder.pushClipPath(clipPath, clipBehavior: clipBehavior),
        FollowerLayer() when child.getLastTransform() != null =>
          builder.pushTransform(child.getLastTransform()!.storage),
        _ => null,
      };
      if (begun != null) of.forOneFrame(builder, begun);
      if (child is BlurredWordsLayer) {
        child._addTonedIn(of, builder);
      } else {
        _addToned(of, child, builder);
      }
      if (begun != null) builder.pop();
    }
  }
}

bool _holdsToned(ContainerLayer layer) {
  if (layer is OwnWordsLayer && layer.draws) return false;
  for (var child = layer.firstChild; child != null; child = child.nextSibling) {
    if (child is GlassToneLayer ||
        child is ContainerLayer && child is! GlassLayer && _holdsToned(child)) {
      return true;
    }
  }
  return false;
}

/// What lies on glass and changes there: blurred and faded in a layer of its own. Toned words and fills in it stay on the glass, which they are
/// a step from, and only fade, as they do where the glass itself changes.
class BlurredWordsLayer extends ContainerLayer with OneFrame {
  /// How clear it is, 0 to 1, and how blurred, in points.
  double clear = 1, blur = 0;

  @override
  bool get alwaysNeedsAddToScene => true;

  @override
  void addToScene(ui.SceneBuilder builder) {
    final hidden = GlassToneLayer.hidden, apart = ColourOnGlass.apart;
    final blurs = blur > .05;
    forOneFrame(builder, builder.pushOpacity((255 * clear).round()));
    if (blurs) forOneFrame(builder, builder.pushImageFilter(Soft.filter(blur)));
    GlassToneLayer.hidden = true;
    // Apart from the glass: coloured words show as on plain glass.
    ColourOnGlass.apart = true;
    addChildrenToScene(builder);
    ColourOnGlass.apart = apart;
    GlassToneLayer.hidden = hidden;
    if (blurs) builder.pop();
    builder.pop();
    // Left out by the glass, it adds them itself.
    if (!hidden && _holdsToned(this)) _addTonedIn(this, builder);
  }

  void _addTonedIn(OneFrame of, ui.SceneBuilder builder) {
    final strength = GlassToneLayer.strength, way = GlassToneLayer.way;
    GlassToneLayer.strength *= clear;
    GlassToneLayer.way *= clear;
    _addToned(of, this, builder);
    GlassToneLayer.strength = strength;
    GlassToneLayer.way = way;
  }
}
