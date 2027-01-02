import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' as ui show Image;
import 'dart:ui' show ImageFilter;

import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

import 'bar.dart' show glassScreenText;
import 'glass.dart' show GlassScope;
import 'lists.dart' show BadgesOff;
import 'over_all.dart' show maybeOverlayOver, sameLook;
import 'soft.dart' show Soft;
import 'squircle.dart' show GlassClipRSuperellipse;
import 'tones.dart' show Tones, TonesChange;

// What is in a bar doesn't grow with the largest sizes of text. As on an iPhone, a finger on one of its buttons or tabs shows that one large in
// the middle of the screen meanwhile. Nothing here is exported.

/// Whether the text at [context] is so large that a bar shows what a finger is on large: from Apple's first accessibility size on.
bool showsLargeSigns(BuildContext context) =>
    glassScreenText(context).scale(17) / 17 > 1.5;

/// Round the [LargeSign]s of a bar, or round one: shows the one that a finger or a pen is on, and the next one as it goes along. Letting go does what
/// it does without it. A mouse gets none, and a screen reader hears nothing of it.
class LargeSigns extends StatefulWidget {
  /// Creates it.
  const LargeSigns({super.key, required this.child});

  /// Round one alone: a button.
  LargeSigns.one({super.key, Widget? icon, Widget? name, required Widget child})
    : child = LargeSign(icon: icon, name: name, child: child);

  /// What holds them.
  final Widget child;

  /// Puts away the sign that shows for what is at [context]: something else has taken the finger, as a menu that opens under it.
  static void leave(BuildContext context) =>
      context.getInheritedWidgetOfExactType<_SignsIn>()?.signs._leave();

  @override
  State<LargeSigns> createState() => _LargeSignsState();
}

class _LargeSignsState extends State<LargeSigns>
    with SingleTickerProviderStateMixin {
  final _all = <_LargeSignState>{};
  final _now = ValueNotifier<LargeSign?>(null);
  late final _seen = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 100),
    reverseDuration: const Duration(milliseconds: 80),
  )..addStatusListener((status) => status.isDismissed ? _remove() : null);
  OverlayEntry? _entry;
  int? _pointer;

  void _down(PointerDownEvent event) {
    if (_pointer != null ||
        event.kind == PointerDeviceKind.mouse ||
        event.kind == PointerDeviceKind.trackpad ||
        !showsLargeSigns(context)) {
      return;
    }
    _pointer = event.pointer;
    _to(event.position);
  }

  void _move(PointerMoveEvent event) {
    if (mounted && event.pointer == _pointer) _to(event.position);
  }

  void _up(PointerEvent event) {
    if (event.pointer == _pointer) _leave();
  }

  void _leave() {
    _pointer = null;
    if (_entry != null) _seen.reverse();
  }

  // Shows what is at [at] on the screen.
  void _to(Offset at) {
    final sign = _under(at);
    if (sign == null) {
      if (_entry != null) _seen.reverse();
      return;
    }
    final over = maybeOverlayOver(context);
    if (over == null) return;
    _now.value = sign;
    if (_entry == null) {
      final look = sameLook(context, over.context),
          text = glassScreenText(context);
      over.insert(
        _entry = OverlayEntry(
          builder: (context) => IgnorePointer(
            child: ExcludeSemantics(
              child: look(
                DisplayFeatureSubScreen(
                  anchorPoint: at,
                  child: Center(
                    child: ValueListenableBuilder(
                      valueListenable: _now,
                      builder: (context, sign, _) => _Plate(
                        sign: sign!,
                        seen: _seen,
                        body: text.scale(17),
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
    _seen.forward();
  }

  // The one that is nearest along the bar.
  LargeSign? _under(Offset at) {
    Rect? place(State state) {
      final box = state.context.findRenderObject();
      return box is RenderBox && box.attached && box.hasSize
          ? MatrixUtils.transformRect(
              box.getTransformTo(null),
              Offset.zero & box.size,
            )
          : null;
    }

    // As on Apple's, off them by a few points it is gone.
    if (!(place(this)?.contains(at) ?? false)) return null;
    LargeSign? nearest;
    var least = double.infinity;
    for (final state in _all) {
      final rect = place(state);
      if (rect == null) continue;
      final away = (rect.center.dx - at.dx).abs();
      if (away < least) (nearest, least) = (state.widget, away);
    }
    return nearest;
  }

  void _remove() {
    _entry
      ?..remove()
      ..dispose();
    _entry = null;
  }

  @override
  void dispose() {
    // The finger may still move after its bar has gone.
    _pointer = null;
    // The overlay can't change while the tree is being taken down.
    final entry = _entry;
    _entry = null;
    if (entry != null) {
      scheduleMicrotask(() {
        entry
          ..remove()
          ..dispose();
      });
    }
    _seen.dispose();
    _now.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => _SignsIn(
    signs: this,
    child: Listener(
      onPointerDown: _down,
      onPointerMove: _move,
      onPointerUp: _up,
      onPointerCancel: _up,
      child: widget.child,
    ),
  );
}

class _SignsIn extends InheritedWidget {
  const _SignsIn({required this.signs, required super.child});

  final _LargeSignsState signs;

  @override
  bool updateShouldNotify(_SignsIn old) => signs != old.signs;
}

/// Something in [LargeSigns] that shows large while a finger is on it: its [icon], its [name] under that, or either alone.
class LargeSign extends StatefulWidget {
  /// Creates it.
  const LargeSign({super.key, this.icon, this.name, required this.child});

  /// Its picture, without the badge on it.
  final Widget? icon;

  /// Its words.
  final Widget? name;

  /// It, as it is in the bar.
  final Widget child;

  @override
  State<LargeSign> createState() => _LargeSignState();
}

class _LargeSignState extends State<LargeSign> {
  _LargeSignsState? _in;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final signs = context.dependOnInheritedWidgetOfExactType<_SignsIn>()?.signs;
    if (signs == _in) return;
    _in?._all.remove(this);
    _in = signs?.._all.add(this);
  }

  @override
  void dispose() {
    _in?._all.remove(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

// Measured on an iPhone 17 Pro (iOS 27.2), light, dark and with Reduce Transparency: the page, blurred, under a grey that all but covers it.
const _face = Tones(
      Color(0xE0F2F2F2),
      Color(0xE0262628),
      Color(0xE0F2F2F2),
      Color(0xE0262628),
    ),
    _dense = Tones(
      Color(0xFFF4F4F4),
      Color(0xFF28282A),
      Color(0xFFF4F4F4),
      Color(0xFF28282A),
    ),
    _ink = Tones(
      Color(0xFF686868),
      Color(0xFF949496),
      Color(0xFF000000),
      Color(0xFFFFFFFF),
    );

// Apple's title 1 at a body of so many points: its accessibility sizes.
double _title(double body) {
  const sizes = [
    (25.5, 35.0),
    (28.0, 38.0),
    (33.0, 43.0),
    (40.0, 48.0),
    (47.0, 53.0),
    (53.0, 58.0),
  ];
  for (final (i, (at, size)) in sizes.indexed.skip(1)) {
    if (body > at && i < sizes.length - 1) continue;
    final (before, was) = sizes[i - 1];
    return was + (size - was) * (body - before) / (at - before);
  }
  return sizes.last.$2;
}

class _Plate extends StatelessWidget {
  const _Plate({required this.sign, required this.seen, required this.body});

  final LargeSign sign;
  final Animation<double> seen;
  final double body;

  @override
  Widget build(BuildContext context) {
    final dense = GlassScope.reduceTransparencyOf(context), icon = sign.icon;
    return MediaQuery.withNoTextScaling(
      child: TonesChange(
        brightness: null,
        builder: (context, dark, strong) {
          final ink = _ink.at(dark, strong);
          final what = _PlateRoom(
            children: [
              if (icon != null)
                IconTheme.merge(
                  data: IconThemeData(size: 24, color: ink),
                  child: _Picture(key: ObjectKey(icon), icon: icon),
                ),
              if (sign.name case final name?)
                DefaultTextStyle(
                  style: DefaultTextStyle.of(context).style.merge(
                    TextStyle(
                      fontSize: _title(body),
                      fontWeight: FontWeight.w400,
                      height: 1.19,
                      leadingDistribution: TextLeadingDistribution.even,
                      color: ink,
                      decoration: TextDecoration.none,
                    ),
                  ),
                  textAlign: TextAlign.center,
                  textWidthBasis: TextWidthBasis.longestLine,
                  child: name,
                ),
            ],
          );
          return AnimatedBuilder(
            animation: seen,
            builder: (context, what) {
              final there = seen.value,
                  color = (dense ? _dense : _face).at(dark, strong),
                  blur = Soft.points(30 * there);
              // What is behind it is seen by the blur alone, so the plate comes in with that and not as one picture.
              final plate = ColoredBox(
                color: color.withValues(alpha: color.a * there),
                // Never none: what isn't painted can't be measured.
                child: Opacity(opacity: math.max(there, .01), child: what),
              );
              return GlassClipRSuperellipse(
                borderRadius: const BorderRadius.all(Radius.circular(20)),
                child: dense
                    ? plate
                    : BackdropFilter(
                        enabled: there > 0,
                        filter: ImageFilter.blur(
                          sigmaX: blur,
                          sigmaY: blur,
                          tileMode: TileMode.mirror,
                        ),
                        child: plate,
                      ),
              );
            },
            child: what,
          );
        },
      ),
    );
  }
}

// A sign as it is on its button, but so large that what is drawn of it fills the room that Apple's does: its box may have much air in it, and
// another's none.
class _Picture extends StatefulWidget {
  const _Picture({super.key, required this.icon});

  final Widget icon;

  @override
  State<_Picture> createState() => _PictureState();
}

class _PictureState extends State<_Picture> {
  // The room, and the sheet that it is drawn on at 24 points, with air for one that reaches over.
  static const _room = Size(64, 60),
      _sheet = 48.0,
      _ratio = 2.0,
      _box = Rect.fromLTWH(12, 12, 24, 24);

  // Where on the sheet each has been found to be drawn.
  static final _known = Expando<Rect>();

  final _drawn = GlobalKey();

  // Where this one is. Until that is known, a frame or two later, it doesn't show.
  Rect? _ink;

  @override
  void initState() {
    super.initState();
    _ink = _known[widget.icon];
    if (_ink != null) return;
    WidgetsBinding.instance.addPostFrameCallback((_) => unawaited(_measure()));
  }

  Future<void> _measure() async {
    final sheet = _drawn.currentContext?.findRenderObject();
    if (sheet is! RenderRepaintBoundary) return;
    Rect? ink;
    try {
      ink = await _inkOf(await sheet.toImage(pixelRatio: _ratio));
    } on Object {
      // A browser doesn't let a picture of another site be read: its box it is.
    }
    if (ink != null) _known[widget.icon] = ink;
    if (mounted) setState(() => _ink = ink ?? _box);
  }

  static Future<Rect?> _inkOf(ui.Image image) async {
    final wide = image.width, data = await image.toByteData();
    image.dispose();
    if (data == null) return null;
    Rect? ink;
    for (var i = 3; i < data.lengthInBytes; i += 4) {
      if (data.getUint8(i) < 64) continue;
      final at = i ~/ 4,
          dot = Rect.fromLTWH(
            (at % wide).toDouble(),
            (at ~/ wide).toDouble(),
            1,
            1,
          );
      ink = ink?.expandToInclude(dot) ?? dot;
    }
    return ink == null
        ? null
        : Rect.fromPoints(ink.topLeft / _ratio, ink.bottomRight / _ratio);
  }

  @override
  Widget build(BuildContext context) {
    final ink = _ink ?? _box,
        larger = math.min(_room.width / ink.width, _room.height / ink.height),
        off = const Offset(_sheet / 2, _sheet / 2) - ink.center;
    return SizedBox.fromSize(
      size: _room,
      child: Opacity(
        opacity: _ink == null ? .01 : 1,
        child: OverflowBox(
          minWidth: _sheet,
          maxWidth: _sheet,
          minHeight: _sheet,
          maxHeight: _sheet,
          child: Transform(
            alignment: Alignment.center,
            transform: Matrix4.diagonal3Values(larger, larger, 1)
              ..translateByDouble(off.dx, off.dy, 0, 1),
            child: RepaintBoundary(
              key: _drawn,
              child: Center(
                child: SizedBox.square(
                  dimension: 24,
                  child: Center(child: BadgesOff(child: widget.icon)),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// The plate round a sign and a name, either of which may be missing: a square of 220 points, wider for a longer name until it is 48 from each
// side of the screen, and from there on only higher.
class _PlateRoom extends MultiChildRenderObjectWidget {
  const _PlateRoom({required super.children});

  @override
  RenderObject createRenderObject(BuildContext context) => _RenderPlateRoom();
}

class _PlaceIn extends ContainerBoxParentData<RenderBox> {}

class _RenderPlateRoom extends RenderBox
    with
        ContainerRenderObjectMixin<RenderBox, _PlaceIn>,
        RenderBoxContainerDefaultsMixin<RenderBox, _PlaceIn> {
  static const _least = 220.0,
      _beside = 48.0,
      _pad = 20.0,
      _over = 25.0,
      _between = 17.0;

  @override
  void setupParentData(RenderBox child) {
    if (child.parentData is! _PlaceIn) child.parentData = _PlaceIn();
  }

  @override
  void performLayout() {
    final most = math.max(constraints.maxWidth - 2 * _beside, _least),
        room = BoxConstraints(maxWidth: most - 2 * _pad);
    var wide = 0.0, high = 2 * _over + (childCount - 1) * _between;
    for (var it = firstChild; it != null; it = childAfter(it)) {
      it.layout(room, parentUsesSize: true);
      wide = math.max(wide, it.size.width);
      high += it.size.height;
    }
    final width = math.max(wide + 2 * _pad, _least);
    size = constraints.constrain(Size(width, math.max(width, high)));
    void put(RenderBox it, double middle) =>
        (it.parentData! as _PlaceIn).offset = Offset(
          (size.width - it.size.width) / 2,
          middle - it.size.height / 2,
        );
    final first = firstChild, last = lastChild;
    if (first == null || last == null) return;
    if (first == last) return put(first, size.height / 2);
    final foot = size.height - _over - last.size.height;
    put(last, foot + last.size.height / 2);
    put(first, (_over + foot) / 2);
  }

  @override
  void paint(PaintingContext context, Offset offset) =>
      defaultPaint(context, offset);
}
