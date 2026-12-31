import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';

import 'change.dart' show GlassLook;
import 'glass.dart'
    show GlassLayer, debugCheckHasGlassPage, glassPageOf, keepInside, pageRoom;
import 'hover.dart';
import 'page.dart';
import 'programs.dart';
import 'slab.dart';
import 'strips.dart' show PageLook;
import 'style.dart'
    show FeelSprings, GlassFeel, GlassOptics, GlassStyle, isGlass;
import 'squircle.dart';

/// How a lens bends, splits and shades what it shows near its rim. Lengths in points.
@immutable
class LensRim {
  /// Creates a rim.
  const LensRim({
    this.far = 5.7,
    this.steep = 2.93,
    required this.reach,
    required this.back,
    this.backSteep = 2.81,
    required this.backReach,
    this.shrink = 1.16,
    this.shrinkReach = 4,
    this.zoom = Size.zero,
    this.zoomDown = 0,
    required this.step,
    required this.fringe,
    required this.side,
    required this.ends,
    this.shade = const LensShade(),
    this.shadow = .052,
    this.veil = 0,
    this.tones = 0,
    this.line = .44,
    this.ink = 1,
  });

  /// How much further out it shows the page right at the rim; further in where it is less than 0.
  final double far;

  /// How steeply that grows towards the rim.
  final double steep;

  /// How far in from the rim the page bends.
  final double reach;

  /// How much the page bends back right at the rim, against how far it bends out, and how steeply that grows.
  final double back, backSteep;

  /// How far in it bends back.
  final double backReach;

  /// How much further out it shows the page everywhere, and how far from the middle half of that is reached.
  final double shrink, shrinkReach;

  /// How much smaller it shows the page while it is flat, along the row and across it: what lies under it opens as it rises. It never shows more than it covers.
  final Size zoom;

  /// How much of [zoom] there is while it sinks.
  final double zoomDown;

  /// How far the colours part: the space between the places one colour is taken from.
  final double step;

  /// How far in they part.
  final double fringe;

  /// How much they part along the two ends, against the upper and lower rim.
  final double side;

  /// How much of [step] is left where the lens rests at either end of the row.
  final double ends;

  /// The shade it casts inwards.
  final LensShade shade;

  /// How dark its shadow is, as a share of the page.
  final double shadow;

  /// How much it lifts a dark page towards white.
  final double veil;

  /// How far the line around it and the light inside that go by the tone under them, 0 to 1: the line takes less from a dark page, and the light
  /// keeps the page's colour. With 0 they are about the same everywhere.
  final double tones;

  /// How wide the dark line around it is in a light interface, and how dark against a tab bar's. In a dark one it is like that.
  final double line, ink;
}

/// The shade the rim of a lens casts inwards: a band that lies lower than the rim. Lengths in points.
@immutable
class LensShade {
  /// Creates a shade.
  const LensShade({
    this.day = .063,
    this.night = .063,
    this.depth = .5,
    this.drop = 8.5,
    this.inner = 5.48,
    this.outer = 8.6,
  });

  /// How dark it is in a light and in a dark interface, as a share of the page.
  final double day, night;

  /// How far in from the rim it is darkest, and how much further down.
  final double depth, drop;

  /// How far it reaches inwards and towards the rim.
  final double inner, outer;
}

/// A damped spring: radians per second, and its share of critical damping.
typedef LensSpring = ({double rate, double damping});

/// How a lens behaves: how it rises, goes and sinks, and what it does to the page. Lengths in points, times in seconds.
@immutable
class LensFeel {
  /// Creates it.
  const LensFeel({
    required this.growth,
    required this.squash,
    this.sway = 1,
    required this.follow,
    required this.go,
    this.call,
    this.wait = 0,
    this.jolt = 0,
    required this.rise,
    required this.fall,
    required this.swing,
    required this.swings,
    required this.lag,
    required this.top,
    required this.stay,
    this.clear,
    this.fade = 0,
    required this.trace,
    this.frost = 0,
    this.square = 0,
    this.rounds = .054,
    this.late = 0,
    this.recoil = double.infinity,
    this.give = 1,
    this.bounce = 1,
    required this.rim,
  }) : flat = false,
       fades = false,
       jumps = false;

  /// How a lens behaves where less is to move: it stays flat and keeps its size. It goes to a place, or goes out and comes up there where it
  /// [fades], or is there at once where it [jumps].
  const LensFeel.flat({
    this.follow,
    this.go = (rate: 50.5, damping: 1.22),
    this.call,
    this.wait = 0,
    this.fades = false,
    this.jumps = false,
  }) : growth = Size.zero,
       squash = 0,
       sway = 0,
       jolt = 0,
       rise = go,
       fall = go,
       swing = 0,
       swings = go,
       lag = 1,
       top = 1,
       stay = 0,
       clear = null,
       fade = 0,
       trace = 1,
       frost = 0,
       square = 0,
       rounds = 1,
       late = 0,
       recoil = double.infinity,
       give = 1,
       bounce = 1,
       rim = const LensRim(
         reach: 1,
         back: 0,
         backReach: 1,
         step: 0,
         fringe: 1,
         side: 0,
         ends: 1,
       ),
       flat = true;

  /// Whether it never rises.
  final bool flat;

  /// Whether it doesn't go to a place but goes out, and comes up there. It doesn't follow a finger.
  final bool fades;

  /// Whether it has no way to a place at all.
  final bool jumps;

  /// How much it grows when it rises: along its room as the width, and across it as the height.
  final Size growth;

  /// How much flatter it gets for each share it gets longer.
  final double squash;

  /// How much it stretches on its own way to a place, against 1 under a finger that pulls it.
  final double sway;

  /// How it keeps up with a finger; null where it lies right under it.
  final LensSpring? follow;

  /// How it goes to a place by itself.
  final LensSpring go;

  /// How it goes to a place it is called to, [wait] so long after the touch; like [go] when null.
  final LensSpring? call;

  /// How long it waits before it answers a call.
  final double wait;

  /// By how much a call stretches it, a tenth of a second after the touch.
  final double jolt;

  /// How it rises under a touch.
  final LensSpring rise;

  /// How it sinks.
  final LensSpring fall;

  /// How much speed stretches it.
  final double swing;

  /// How it swings back from that.
  final LensSpring swings;

  /// How late it feels its speed.
  final double lag;

  /// Two more lags before that: with them it starts to move before it stretches.
  final double late;

  /// The speed past which it hardly stretches further, in points per second.
  final double top;

  /// However short the touch, it stays up this long.
  final double stay;

  /// How late the flat fill clears: two lags of this in a row. Where it is null the fill clears and comes back just as the lens rises and sinks.
  final double? clear;

  /// How slowly the flat fill comes back; with 0 it comes as the lens sinks.
  final double fade;

  /// How long the line around it takes to go once it sinks.
  final double trace;

  /// How far it blurs the page while it is flat; that clears as it rises.
  final double frost;

  /// How much of a capsule's round ends its glass lacks as it starts to rise: 0 keeps them, 1 would start with sharp corners. The flat fill
  /// keeps its shape and fades in it.
  final double square;

  /// How slowly its corners get round.
  final double rounds;

  /// What it does to the page near its rim.
  final LensRim rim;

  /// How much shorter than itself it may get as it springs back from a stretch, as a share of its length; it nears that softly.
  final double recoil;

  /// How much of its way past the ends of its room it goes, against 1 for Apple's: 0 stops it there.
  final double give;

  /// How far it swings past a place against Apple's, as [GlassFeel.bounciness]. Past 1 it goes to the first and the last place as Apple's
  /// does, so that it never goes further past the ends of its room; at 0 what speed it has towards a place carries it no further than there.
  final double bounce;

  // It is at a place when Apple's is, or sooner by its rigidity, however far it then swings past: a springier way sets out more slowly.
  static LensSpring _travel(LensSpring spring, GlassFeel feel) {
    final damping = feel.damping(spring.damping);
    return (
      rate:
          spring.rate *
          math.max(feel.rigidity, 1) *
          _arrives(damping) /
          _arrives(spring.damping),
      damping: damping,
    );
  }

  static final _arrivals = <double, double>{};

  // How long a spring of this damping takes, in turns of its rate, to come from rest within 4% of where it goes.
  static double _arrives(double damping) => _arrivals[damping] ??= () {
    final z = damping;
    double left(double t) {
      if (z < 1) {
        final w = math.sqrt(1 - z * z);
        return math.exp(-z * t) * (math.cos(w * t) + z / w * math.sin(w * t));
      }
      if (z == 1) return math.exp(-t) * (1 + t);
      final w = math.sqrt(z * z - 1), a = w - z, b = -w - z;
      return (b * math.exp(a * t) - a * math.exp(b * t)) / (b - a);
    }

    var early = 0.0, late = z < 1 ? math.pi / math.sqrt(1 - z * z) : 60.0;
    for (var i = 0; i < 48; i++) {
      final t = (early + late) / 2;
      if (left(t) > .04) {
        early = t;
      } else {
        late = t;
      }
    }
    return late;
  }();

  /// This feel in [style]: the springs of its liquid, how far it stretches and grows, and how its rim bends, parts and lights the page. A
  /// flat one stays as it is.
  LensFeel felt(GlassStyle style) {
    final feel = style.feel, optics = style.optics;
    if (flat || feel == GlassFeel.standard && optics == GlassOptics.standard) {
      return this;
    }
    final s = feel.stickiness, soft = math.min(s, 1);
    final follow = this.follow, call = this.call, rim = this.rim;
    return LensFeel(
      growth: growth * feel.growth,
      squash: squash,
      sway: sway * soft,
      // Under a finger it lies where Apple's does, or nearer: what lags is its edge, not its middle.
      follow: follow == null
          ? null
          : (
              rate: follow.rate * math.max(feel.rigidity, 1),
              damping: follow.damping,
            ),
      // It is at a place when Apple's is, or sooner by its rigidity, so that a chosen name colours as soon: a less rigid feel rises and sinks
      // more slowly instead.
      go: _travel(go, feel),
      call: call == null ? null : _travel(call, feel),
      wait: wait,
      jolt: jolt * soft,
      rise: feel.rated(rise),
      fall: feel.rated(fall),
      swing: swing * soft,
      swings: GlassFeel(
        rigidity: feel.rigidity,
        bounciness: math.min(feel.bounciness, 1),
      ).rated(swings),
      lag: lag,
      top: top,
      stay: stay,
      clear: clear,
      fade: fade,
      trace: trace,
      frost: frost,
      square: square,
      rounds: rounds,
      late: late,
      recoil: .06,
      give: give * soft,
      bounce: feel.bounciness,
      rim: LensRim(
        far: rim.far * optics.thickness,
        steep: rim.steep,
        reach: rim.reach * math.sqrt(optics.thickness),
        back: rim.back,
        backSteep: rim.backSteep,
        backReach: rim.backReach,
        shrink: rim.shrink,
        shrinkReach: rim.shrinkReach,
        zoom: rim.zoom,
        zoomDown: rim.zoomDown,
        // A style's lens parts no colours at its rim: it shows its own body there.
        step: 0,
        fringe: rim.fringe,
        side: rim.side,
        ends: rim.ends,
        shade: rim.shade,
        shadow: rim.shadow * optics.shadow,
        veil: rim.veil,
        tones: rim.tones,
        line: rim.line * optics.rimLight,
        ink: rim.ink,
      ),
    );
  }
}

/// The places a lens moves between, side by side or one under another. In points.
@immutable
class LensRoom {
  /// Creates a room of [count] places in [size].
  const LensRoom({
    required this.size,
    required this.rest,
    required this.margin,
    required this.pitch,
    required this.count,
    this.widths,
    this.swell = 1,
    this.grows = 1,
    required this.feel,
    required this.rtl,
    this.axis = Axis.horizontal,
    this.ends,
  }) : assert(
         axis == Axis.horizontal || (widths == null && !rtl),
         'Places one under another are of one height, from the top down.',
       );

  /// All of it.
  final Size size;

  /// The size of the lens at rest; with [widths] it is as much wider than its place as this is than [pitch].
  final Size rest;

  /// From the left or the upper edge to the first place.
  final double margin;

  /// From one place to the next, on average.
  final double pitch;

  /// How many places.
  final int count;

  /// How wide each place is, where that differs.
  final List<double>? widths;

  /// How much larger what is on the chosen place gets under the risen lens. Only where places are equally wide.
  final double swell;

  /// The share of its [feel]'s growth that the lens has here: less on places that are smaller than the feel was made for.
  final double grows;

  /// How the lens behaves here.
  final LensFeel feel;

  /// Whether the first place is on the right.
  final bool rtl;

  /// Which way the places follow each other: side by side, or one under another from the top.
  final Axis axis;

  /// How far past the ends of the room the lens reaches at most: there it presses against the end, shorter along the room and wider across it.
  /// It goes as far as it is taken where null.
  final double? ends;

  /// How far along the room [point] lies.
  double along(Offset point) => axis == Axis.horizontal ? point.dx : point.dy;

  /// How long [size] is along the room.
  double lengthOf(Size size) =>
      axis == Axis.horizontal ? size.width : size.height;

  /// The point on the room's middle line [x] along it.
  Offset centre(double x) => axis == Axis.horizontal
      ? Offset(x, size.height / 2)
      : Offset(size.width / 2, x);

  /// The middle of a place, or of a share of the way to the next one.
  double middle(num place) {
    final widths = this.widths;
    if (widths == null) {
      return margin + pitch * ((rtl ? count - 1 - place : place) + .5);
    }
    var x = margin + widths[place.round()] / 2;
    for (var i = 0; i < place.round(); i++) {
      x += widths[i];
    }
    return rtl ? size.width - x : x;
  }

  /// Where a lens at [x] in [old], another layout of the same places, is here: as far on its way between the same two.
  double carried(LensRoom old, double x) {
    final place = old.nearest(x),
        from = old.middle(place),
        next = place + ((x > from) == old.rtl ? -1 : 1);
    if (next < 0 || next >= count) return middle(place) + x - from;
    return ui.lerpDouble(
      middle(place),
      middle(next),
      (x - from) / (old.middle(next) - from),
    )!;
  }

  /// The place nearest to [x].
  int nearest(double x) {
    if (widths case final widths?) {
      var place = 0, left = (rtl ? size.width - x : x) - margin - widths[0];
      while (left > 0 && place < count - 1) {
        left -= widths[++place];
      }
      return place;
    }
    final i = ((x - margin) / pitch).floor().clamp(0, count - 1);
    return rtl ? count - 1 - i : i;
  }

  /// The size of the lens at rest with its middle at [x]: on its way to another place it gets as wide as that.
  Size restAt(double x) {
    final widths = this.widths;
    if (widths == null) return rest;
    final place = nearest(x),
        from = middle(place),
        next = place + ((x > from) == rtl ? -1 : 1);
    // As much wider than its place as it is where places are of one width.
    final more = rest.width - pitch;
    if (next < 0 || next >= count) {
      return Size(widths[place] + more, rest.height);
    }
    return Size(
      ui.lerpDouble(
            widths[place],
            widths[next],
            (x - from) / (middle(next) - from),
          )! +
          more,
      rest.height,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is LensRoom &&
      other.size == size &&
      other.rest == rest &&
      other.margin == margin &&
      other.pitch == pitch &&
      other.count == count &&
      listEquals(other.widths, widths) &&
      other.swell == swell &&
      other.grows == grows &&
      other.feel == feel &&
      other.rtl == rtl &&
      other.axis == axis &&
      other.ends == ends;

  @override
  int get hashCode => Object.hash(
    size,
    rest,
    margin,
    pitch,
    count,
    widths == null ? null : Object.hashAll(widths!),
    swell,
    grows,
    feel,
    rtl,
    axis,
    ends,
  );
}

/// Moves a lens. Its front edge goes like a spring; speed stretches it and makes it flatter, and the tail swings after.
class LensMotion extends ChangeNotifier {
  /// Starts at rest.
  LensMotion(TickerProvider vsync) {
    _ticker = vsync.createTicker(_tick);
  }

  late final Ticker _ticker;
  Duration _last = Duration.zero;

  /// Where it lives; null before the first layout.
  LensRoom? get room => _room;
  LensRoom? _room;

  double _x = 0, _v = 0, _goal = 0, _way = 0;
  double _rise = 0,
      _riseSpeed = 0,
      _stretch = 0,
      _stretchSpeed = 0,
      _speed = 0,
      _soon = 0,
      _sooner = 0,
      _glass = 0,
      _clearing = 0,
      _up = double.infinity;
  double _since = 9, _jolt = 0, _left = 0; // since it was called
  double _line = 0, _lineAt = 0, _down = 0; // the line around it, how much there was when it began to sink, and since when
  double? _next; // where to, once it answers
  double _rises = 1; // 1 while it goes up, 0 while it sinks
  double _pace = 0; // the speed of a finger that it lies right under
  double _gap = 0; // how far it still is from such a finger that has fetched it
  double _appeared = 1,
      _shown =
          1; // how far it has come up at its place: in time, and as it looks
  double _square = 1; // how little its corners have got round
  bool _held = false, _follows = false, _called = false, _glides = false;

  /// 0 at rest to 1 risen.
  double get rise => _rise.clamp(0.0, 1.0);

  /// 0 where it is a flat fill to 1 where it is glass.
  double get glass => _glass;

  /// How much of the line and the light around it there is, 0 to 1: it comes as the lens rises, and stays a little when it sinks.
  double get line => _line;

  /// [rise] with what it swings past.
  double get bend => math.max(_rise, 0);

  /// Whether it is all the way down and flat, at its own size.
  bool get down =>
      _glass == 0 && bend == 0 && _line == 0 && stretch == const Size(1, 1);

  /// How much smaller it shows the page now for not being all the way up, and larger where it has swung past that.
  Size get zoom =>
      const Size(1, 1) +
      Offset(_room!.feel.rim.zoom.width, _room!.feel.rim.zoom.height) *
          ui.lerpDouble(_room!.feel.rim.zoomDown, 1, _rises)! *
          (1 - bend * math.min(bend, 1));

  /// How much of its fill there is, 0 to 1.
  double get shown => _shown;

  /// How far what it shows is blurred now, in points.
  double get frost => _room!.feel.frost * math.pow(1 - rise, .85);

  /// How much of a pointer's tint lies on it, from 0 to 1: on a desktop a pointer tints it at once, as it does a button.
  double get tint => _tint;
  double _tint = 0;
  set tint(double value) {
    if (value == _tint) return;
    _tint = value;
    notifyListeners();
  }

  /// Its size before it is stretched.
  Size get body {
    final room = _room!,
        growth = room.axis == Axis.horizontal
            ? room.feel.growth
            : room.feel.growth.flipped;
    return (room.restAt(_x) +
            Offset(growth.width, growth.height) * room.grows * _rise) *
        (.873 + .127 * _shown);
  }

  double get _pull {
    final pull = _stretch + _jolt,
        recoil = _room?.feel.recoil ?? double.infinity;
    return pull >= 0 || recoil == double.infinity
        ? pull
        : -recoil * _tanh(-pull / recoil);
  }

  /// How it is stretched across the screen and down it: longer along its room and flatter across it, and shorter and wider where it presses
  /// against an end.
  Size get stretch {
    final room = _room!;
    final (_, pressed) = _along(body);
    final along = math.max(1 + _pull, .25) * pressed,
        across =
            math.max(1 - room.feel.squash * _pull, .25) *
            (1 + .5 * (1 - pressed));
    return room.axis == Axis.horizontal
        ? Size(along, across)
        : Size(across, along);
  }

  // Where its middle is along the room, and how much of its length is left where it presses against an end of the room.
  (double, double) _along(Size body) {
    final room = _room!,
        length = room.lengthOf(body),
        middle = _x - _way * .52 * length * _pull,
        ends = room.ends;
    if (ends == null) return (middle, 1);
    final half = length * (1 + _pull) / 2,
        from = math.max(middle - half, -ends),
        to = math.min(middle + half, room.lengthOf(room.size) + ends);
    return ((from + to) / 2, math.max(to - from, 0) / (2 * half));
  }

  /// How far an end of the room pushes what is on the place there back along it, so that it stays in the middle of the lens that presses
  /// against that end.
  double get back {
    final room = _room!;
    if (room.ends == null) return 0;
    final size = body,
        free = _x - _way * .52 * room.lengthOf(size) * _pull,
        a = room.middle(0),
        b = room.middle(room.count - 1),
        past = _x - _x.clamp(math.min(a, b), math.max(a, b)),
        pushed = _along(size).$1 - free;
    return pushed < 0 ? math.min(pushed + past, 0) : math.max(pushed + past, 0);
  }

  /// How far the colours part at its rim: less near the ends of the row, and all of it six tenths of a place away from them.
  double get parts {
    final room = _room!,
        first = room.middle(0),
        last = room.middle(room.count - 1),
        off =
            math.min((_x - first).abs(), (_x - last).abs()) / (.6 * room.pitch);
    return room.feel.rim.step *
        (room.feel.rim.ends + (1 - room.feel.rim.ends) * math.min(off, 1));
  }

  /// Where its middle would be if speed didn't stretch it.
  double get middle => _x;

  /// Gives where it may go on the page ([pageRoom]) in points of its room, which it stays inside as [keepInside] keeps glass; it goes
  /// anywhere when this or what it gives is null.
  Rect? Function()? pageOf;

  /// Where it is, in points of its room.
  Rect get rect {
    final size = body, scale = stretch, room = _room!.size;
    final (middle, _) = _along(size);
    final rect = Rect.fromCenter(
      center: _room!.centre(middle),
      width: size.width * scale.width,
      height: size.height * scale.height,
    );
    final page = pageOf?.call();
    return page == null ? rect : keepInside(rect, Offset.zero & room, page);
  }

  /// How round its corners are before it is stretched; null where its ends are round all over.
  double? get corner {
    final square = _room!.feel.square * _square;
    return _glass > 0 && square > .001 ? body.height / 2 * (1 - square) : null;
  }

  /// Its outline there: a capsule, or what will be one, stretched as a whole.
  RSuperellipse get outline {
    final r = corner ?? body.height / 2, scale = stretch;
    return RSuperellipse.fromRectAndRadius(
      rect,
      Radius.elliptical(r * scale.width, r * scale.height),
    );
  }

  /// Its room as it is laid out now, with the lens at [place]: what was going on goes on there, also in a room of another size, such as when
  /// a count beside a segment's name goes as that one is chosen.
  void settle(LensRoom room, num place) {
    if (room == _room) return;
    final from = _room;
    _room = room;
    _goal = room.middle(place);
    _next = null;
    final resized = from?.size != room.size;
    if (from == null ||
        !_ticker.isActive ||
        resized && (from.count != room.count || room.feel.fades)) {
      _x = _goal;
      _v = 0;
    } else if (resized) {
      _x = room.carried(from, _x);
    }
    if (from != null) notifyListeners();
  }

  /// It rises under a finger, until [drop].
  void lift() {
    GlassPrograms.want(.lens);
    _held = true;
    _glides = false;
    _up = 0;
    _start();
  }

  /// The finger has left.
  void drop() {
    _held = _follows = false;
    _start();
  }

  /// It is called to [x] from another place.
  void call(double x) {
    _glides = false;
    final feel = _room!.feel;
    if (feel.jumps) return jump(x);
    GlassPrograms.want(.lens);
    if ((x - (_next ?? _goal)).abs() < .5) return feel.fades ? null : go(x);
    _next = x;
    _left = _jolt;
    _since = 0;
    _called = true;
    _follows = false;
    _start();
  }

  /// It goes to [x] by itself, at [speed] to begin with; called there before, it goes on as it does.
  void go(double x, {double? speed}) {
    _glides = false;
    final feel = _room!.feel;
    if (feel.jumps) return jump(x);
    if (feel.fades) return call(x);
    if (!_called || x != (_next ?? _goal)) {
      _goal = x;
      _next = null;
      _called = false;
    }
    _follows = false;
    _v = speed ?? _v;
    _start();
  }

  /// The app has it at [x] now: it is there at once, as fast as the app moves it, or where something moves it already goes there from that.
  void put(double x) => _ticker.isActive ? go(x) : jump(x);

  /// It glides to [x] flat, neither stretched nor swaying: where a pointer's click chose a place, which lifts nothing.
  void glide(double x) {
    go(x, speed: 0);
    _glides = !_room!.feel.fades && !_room!.feel.jumps;
  }

  // Ours, until a pointer's click on an iPad is measured: a glide just past critically damped, most of the way in a quarter of a second.
  static const LensSpring _glide = (rate: 20, damping: 1.02);

  /// It keeps up with a finger that wants it at [x].
  void follow(double x) {
    _glides = false;
    if (_room!.feel.fades) return;
    _goal = x;
    _next = null;
    _called = false;
    _follows = true;
    _start();
  }

  /// It keeps up as with [follow], but comes to [x] from where it is first.
  void fetch(double x) {
    follow(x);
    _gap = _x - x;
  }

  /// It is at [x], with no way there.
  void jump(double x) {
    _goal = _x = x;
    _next = null;
    _v = 0;
    notifyListeners();
  }

  void _start() {
    if (_ticker.isActive) return;
    _last = Duration.zero;
    _ticker.start();
  }

  void _tick(Duration now) {
    var dt = (now - _last).inMicroseconds / 1e6;
    _last = now;
    dt = math.min(dt, .25); // after a pause
    final steps = math.max((dt * 120).ceil(), 1);
    _gap = _follows && _gap.abs() > .05 ? _gap * math.exp(-16 * dt) : 0;
    _pace = dt > 0 ? (_goal + _gap - _x) / dt : 0;
    for (var i = 0; i < steps; i++) {
      _step(dt / steps);
    }
    // Ours: once less than a third of a pixel is left of its way and its swinging, that goes within four frames. By itself it would take
    // another second, which nobody sees and the battery pays.
    if (!_held &&
        _next == null &&
        _up >= _room!.feel.stay &&
        _rise.abs() < .004 &&
        _glass < .004 &&
        _line < .004 &&
        _shown == 1 &&
        _apart < .1) {
      final left = math.exp(-dt / .015);
      _x = _goal + (_x - _goal) * left;
      _v *= left;
      _rise *= left;
      _riseSpeed *= left;
      _stretch *= left;
      _stretchSpeed *= left;
      _speed *= left;
      _soon *= left;
      _sooner *= left;
      if (_apart < .002) {
        _ticker.stop();
        _x = _goal;
        _v = _rise = _riseSpeed = _stretch = _stretchSpeed = _speed = _soon =
            _sooner = _glass = _clearing = _jolt = _line = 0;
        _square = 1;
      }
    }
    notifyListeners();
  }

  // How far an edge of it will still get from where it comes to rest, in points: on its way there, as it sinks, and as it swings, now and
  // from the speed it has yet to feel.
  double get _apart {
    final room = _room!, feel = room.feel, swings = feel.swings.rate;
    double left(double d, double v, double rate) =>
        math.sqrt(d * d + v * v / (rate * rate));
    final felt = _glides
        ? 0
        : feel.swing *
              math.max(_speed, math.max(_soon, _sooner)) /
              (swings * math.max(1, feel.lag * swings));
    return left(_x - _goal, _v, feel.go.rate) +
        left(_rise, _riseSpeed, feel.fall.rate) *
            feel.growth.longestSide *
            room.grows +
        (left(_stretch, _stretchSpeed, swings) + _jolt.abs() + felt) *
            room.lengthOf(room.restAt(_goal));
  }

  void _step(double dt) {
    if (dt <= 0) return;
    final feel = _room!.feel, up = !feel.flat && (_held || _up < feel.stay);
    _up += dt;
    if (rise > 0 || up) _square *= math.exp(-dt / feel.rounds);
    _appeared = math.min(_appeared + dt / .16, 1);
    final next = _next;
    _since += dt;
    if (next != null && _since > feel.wait) {
      _goal = next;
      _next = null;
      if (feel.fades) {
        _x = next;
        _v = _appeared = 0;
      }
    }
    _shown = Curves.easeOut.transform(_appeared);
    final z = _since / .1;
    _jolt = _glides
        ? 0
        : feel.jolt * math.pow(z * math.exp(1 - z), 7) +
              _left * math.exp(-_since / .03);
    var way = _glides
        ? _glide
        : _follows
        ? feel.follow
        : (_called ? feel.call : null) ?? feel.go;
    if (way != null && !_follows && !_glides) {
      if (feel.bounce > 1 && _atEnd) {
        final damping = way.damping * feel.bounce;
        way = (
          rate:
              way.rate *
              LensFeel._arrives(damping) /
              LensFeel._arrives(way.damping),
          damping: damping,
        );
      } else if (feel.bounce == 0) {
        final d = _x - _goal;
        if (d * _v > 0 || _v.abs() > way.rate * d.abs()) _v = -way.rate * d;
      }
    }
    final (x, v) = way == null
        ? (_x - _goal + _pace * dt, _pace)
        : _spring(_x - _goal, _v, way, dt);
    _x = _goal + x;
    _v = v;
    final (r, rs) = _spring(
      _rise - (up ? 1 : 0),
      _riseSpeed,
      up ? feel.rise : feel.fall,
      dt,
    );
    _rise = r + (up ? 1 : 0);
    _riseSpeed = rs;
    _rises += ((up ? 1 : 0) - _rises) * (1 - math.exp(-dt / .03));
    final fast = v.abs(), before = _speed;
    var felt = feel.top * _tanh(fast / feel.top);
    if (feel.late > 0) {
      final k = 1 - math.exp(-dt / feel.late);
      _sooner += (felt - _sooner) * k;
      felt = _soon += (_sooner - _soon) * k;
    }
    _speed += (felt - _speed) * (1 - math.exp(-dt / feel.lag));
    final (s, ss) = _spring(
      _stretch,
      _stretchSpeed +
          (_glides
              ? 0
              : feel.swing * (_follows ? 1 : feel.sway) * (_speed - before)),
      feel.swings,
      dt,
    );
    _stretch = s;
    _stretchSpeed = ss;
    if (fast > 0) _way += (v.sign - _way) * (1 - math.exp(-fast * dt / 12));
    if (up) {
      _lineAt = _line = math.max(_line, 1 - math.pow(1 - rise, 1.6).toDouble());
      _down = 0;
    } else {
      final z = math.min((_down += dt) / feel.trace, 1);
      _line = _lineAt * (1 - z * z * (3 - 2 * z));
    }
    // The flat fill is slow to clear, and comes back as the lens sinks or a little slower.
    final clear = feel.clear;
    if (clear == null) {
      _glass = _clearing = math.max(
        1 - math.pow(1 - rise, 1.3 - .3 * _rises).toDouble(),
        up || feel.fade == 0 ? 0 : _glass * math.exp(-dt / feel.fade),
      );
      // No edge before there is glass.
      _line = math.min(_line, math.pow(_glass, 1.5).toDouble());
    } else if (up || rise > _glass) {
      final k = 1 - math.exp(-dt / clear);
      _clearing += (rise - _clearing) * k;
      _glass += (_clearing - _glass) * k;
    } else if (rise < .9) {
      _glass = _clearing = feel.fade == 0
          ? rise
          : math.max(rise, _glass * math.exp(-dt / feel.fade));
    }
  }

  // Whether it goes to the first or the last place.
  bool get _atEnd {
    final room = _room!;
    return (_goal - room.middle(0)).abs() < .5 ||
        (_goal - room.middle(room.count - 1)).abs() < .5;
  }

  static double _tanh(double x) =>
      x > 20 ? 1 : (math.exp(2 * x) - 1) / (math.exp(2 * x) + 1);

  // One exact step of a damped spring that ends at 0: place and speed.
  static (double, double) _spring(
    double d,
    double v,
    LensSpring spring,
    double dt,
  ) {
    final (:rate, :damping) = spring;
    if (damping > 1) {
      final w = rate * math.sqrt(damping * damping - 1),
          a = -damping * rate + w,
          b = -damping * rate - w,
          p = (v - b * d) / (a - b),
          q = d - p,
          x = p * math.exp(a * dt),
          y = q * math.exp(b * dt);
      return (x + y, a * x + b * y);
    }
    final w = rate * math.sqrt(1 - damping * damping),
        e = math.exp(-damping * rate * dt),
        c = math.cos(w * dt),
        s = math.sin(w * dt),
        b = (v + damping * rate * d) / w;
    return (
      e * (d * c + b * s),
      e * (v * c - s * (damping * rate * b + w * d)),
    );
  }

  @override
  void dispose() {
    _ticker.dispose();
    super.dispose();
  }
}

/// Tells the motion how large everything is, and where the lens belongs.
class LensPlaces extends SingleChildRenderObjectWidget {
  /// Creates it.
  const LensPlaces({
    super.key,
    required this.motion,
    required this.place,
    required this.make,
    super.child,
  });

  /// What it tells.
  final LensMotion motion;

  /// Where the lens belongs.
  final num Function() place;

  /// The places in a size.
  final LensRoom Function(Size size) make;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      RenderLensPlaces(this);

  @override
  void updateRenderObject(BuildContext context, RenderObject renderObject) =>
      (renderObject as RenderLensPlaces)
        .._widget = this
        ..markNeedsLayout();
}

/// What a lens is told its places by: its outline is one in here.
class RenderLensPlaces extends RenderProxyBox {
  /// Tells the lens of [_widget].
  RenderLensPlaces(this._widget);
  LensPlaces _widget;

  @override
  void performLayout() {
    super.performLayout();
    _widget.motion.settle(_widget.make(size), _widget.place());
  }
}

/// Draws the chosen words where the lens is: on its flat fill at rest, and under the lens, which bends them, while it is up.
class LensPane extends SingleChildRenderObjectWidget {
  /// Creates it. It is as large as [LensMotion.room].
  const LensPane({
    super.key,
    required this.motion,
    required this.fill,
    this.tinted = false,
    this.contrast = 0,
    required this.dark,
    required this.dpr,
    this.look,
    this.keep = false,
    this.only = false,
    super.child,
  });

  /// What moves it.
  final LensMotion motion;

  /// Its colour at rest; null for glass that blurs and deepens what is under it.
  final Color? fill;

  /// Whether it lies on glass of a colour of its own: its rim, its shadow and the light inside it are stronger there.
  final bool tinted;

  /// For someone who asks for more contrast: what the chosen words keep of it at the least against the place under them. Where they would have
  /// less, they are drawn as much darker, or lighter in a dark interface, as that takes. 0 leaves them and the place as they are.
  final double contrast;

  /// How dark the interface is: 0 light, 1 dark.
  final double dark;

  /// Device pixels per point.
  final double dpr;

  /// The look of the page's glass, whose dye and optics the lens takes as it rises; none for the measured lens.
  final GlassLook? look;

  /// Whether it stays inside the page as [keepInside] keeps glass: on a style that moves in its own way.
  final bool keep;

  /// Whether it draws its words alone, held at [contrast] against the page under them, and nothing of a lens: for a sign on glass of its
  /// own, as the chosen tab's in the circle of a tab bar that has shrunk.
  final bool only;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderLens(this).._glass = isGlass(context);

  @override
  void updateRenderObject(BuildContext context, RenderObject renderObject) =>
      (renderObject as _RenderLens)
        ..widget = this
        ..glass = isGlass(context);
}

class _RenderLens extends RenderProxyBox {
  _RenderLens(this._widget);

  // Whether its part is glass (GlassSettings.glass): one that isn't has a flat fill under its words, as before the shaders have come.
  bool _glass = true;
  set glass(bool value) {
    if (value == _glass) return;
    _glass = value;
    markNeedsPaint();
  }

  LensPane get widget => _widget;
  LensPane _widget;
  set widget(LensPane value) {
    final old = _widget;
    _widget = value;
    if (value.motion != old.motion && attached) {
      old.motion.removeListener(markNeedsPaint);
      value.motion.addListener(markNeedsPaint);
    }
    if (value.motion != old.motion ||
        value.fill != old.fill ||
        value.tinted != old.tinted ||
        value.contrast != old.contrast ||
        value.dark != old.dark ||
        value.dpr != old.dpr ||
        value.look != old.look ||
        value.only != old.only) {
      markNeedsPaint();
    }
  }

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    _widget.motion.addListener(markNeedsPaint);
    GlassPrograms.news.addListener(markNeedsPaint);
  }

  @override
  void detach() {
    if (_widget.motion.pageOf == _page) _widget.motion.pageOf = null;
    _widget.motion.removeListener(markNeedsPaint);
    GlassPrograms.news.removeListener(markNeedsPaint);
    super.detach();
  }

  final _lens = LayerHandle<_LensLayer>();
  final _clip = LayerHandle<ContainerLayer>();
  final _fade = LayerHandle<OpacityLayer>();

  @override
  bool get alwaysNeedsCompositing => true;

  @override
  void paint(PaintingContext context, Offset offset) {
    assert(debugCheckHasGlassPage(this));
    final motion = _widget.motion;
    if (motion.room == null) return;
    // Words alone show as they are until the shaders are there.
    final shaders = GlassPrograms.ready && _glass;
    if (_widget.only && (!shaders || GlassPrograms.of(.lens) == null)) {
      _lens.layer = null;
      return super.paint(context, offset);
    }
    motion.pageOf = _widget.keep ? _page : null;
    // A mark that is down is drawn by the glass under it where it can be, and looks so for the frame or two until a lens's shader has come.
    if (shaders &&
        (_widget.fill == null && motion.down ||
            (motion.glass > 0 || _widget.fill == null) &&
                GlassPrograms.of(.lens) != null)) {
      _clip.layer = null;
      _fade.layer = null;
      final layer = _lens.layer ??= _LensLayer();
      layer.set(_widget, offset & size, motion);
      context.pushLayer(layer, super.paint, offset);
    } else {
      _lens.layer = null;
      _fade.layer = motion.shown == 1
          ? null
          : context.pushOpacity(
              offset,
              (255 * motion.shown).round(),
              _paintFlat,
              oldLayer: _fade.layer,
            );
      if (motion.shown == 1) _paintFlat(context, offset);
    }
  }

  // Where it may go on the page, in points of its room.
  Rect? _page() {
    if (!attached || !hasSize) return null;
    final page = glassPageOf(this);
    if (page == null || !page.hasSize) return null;
    final to = Matrix4.tryInvert(getTransformTo(page));
    return to == null
        ? null
        : MatrixUtils.transformRect(to, pageRoom(page.size));
  }

  void _paintFlat(PaintingContext context, Offset offset) {
    final outline = _widget.motion.outline;
    Squircle.draw(
      context.canvas,
      outline.shift(offset),
      Paint()
        ..color =
            _widget.fill ??
            (_glass
                ? Color.from(
                    alpha: .14 + .24 * _widget.dark,
                    red: 0,
                    green: 0,
                    blue: 0,
                  )
                // Off glass, the mark of glass with Reduce Transparency (237 in the light, black in the dark).
                : Color.lerp(
                    const Color(0xFFEDEDED),
                    const Color(0xFF000000),
                    _widget.dark,
                  )!),
    );
    // The pointer's tint is in the colour of words on the fill: black on a light knob, white on a dark one, whatever the page.
    final tint = _widget.motion.tint,
        light = _widget.fill == null
            ? _widget.dark < .5
            : _widget.fill!.computeLuminance() > .4;
    if (tint > 0) {
      Squircle.draw(
        context.canvas,
        outline.shift(offset),
        Paint()..color = pointed(light ? 0 : 1, tint),
      );
    }
    _clip.layer = Squircle.round
        ? context.pushClipRRect(
            needsCompositing,
            offset,
            _widget.motion.rect,
            Squircle.edge(Squircle.rounded(outline)),
            super.paint,
            oldLayer: switch (_clip.layer) {
              final ClipRRectLayer old => old,
              _ => null,
            },
          )
        : context.pushClipPath(
            needsCompositing,
            offset,
            _widget.motion.rect,
            Squircle.path(outline),
            super.paint,
            oldLayer: switch (_clip.layer) {
              final ClipPathLayer old => old,
              _ => null,
            },
          );
  }

  @override
  void dispose() {
    _lens.layer = null;
    _clip.layer = null;
    _fade.layer = null;
    super.dispose();
  }
}

class _LensLayer extends PaneLayer implements Pane, PaneMark {
  Rect _row = Rect.zero, _rect = Rect.zero;
  List<double> _look = const [], _rim = const [];
  double _dpr = 1, _fine = 1;

  ui.FragmentShader? _shader;
  ui.Picture? _picture;
  PageShot? _shot;
  ui.Image? _words;
  List<double>? _toPage;
  final _photo = Photo();

  // The shadow below it, and the hairline.
  static const _reach = 20.0;

  // The blur of a place that is glass.
  static const _place = 1.75;

  // Down and flat it is no lens but a mark, which the glass under it draws as part of itself where it can. This is what makes it one: whether
  // the interface is dark, how it changes a tone, the contrast words keep on it, and the radius of its corners, 0 for a capsule's.
  ({double dark, List<double> tone, double contrast, double corner})? _mark;
  bool _drawn = false;

  // How far the page is blurred now, in points, and how much of that is seen. The least blur there is fades away.
  double _blur = 0, _soft = 0;

  // On glass of a colour of its own: how much the lens lifts what it shows towards white, and how much stronger its shadow and its rim's line are.
  static const _tintVeil = .12, _tintShadow = 1.6, _tintLine = 1.3;

  // How glass changes the tone under a place: by its own share, by its brightness and by a constant.
  static List<double> _deep(double dark) => [
    1.2,
    -.068 - .263 * dark,
    -.2004 + .1302 * dark,
    0,
  ];

  void set(LensPane pane, Rect row, LensMotion motion) {
    final room = motion.room!,
        feel = room.feel,
        rim = feel.rim,
        dpr = _dpr = pane.dpr,
        fill = pane.fill,
        tinted = pane.tinted,
        upright = room.axis == Axis.vertical,
        size = motion.body.height / 44,
        stretch = motion.stretch,
        grow = 1 + (room.swell - 1) * motion.rise;
    _row = row;
    _rect = motion.rect.shift(row.topLeft);
    // Words alone are never handed to the glass under them.
    _mark = fill != null || !motion.down || pane.only
        ? null
        : (
            dark: pane.dark,
            tone: _deep(pane.dark),
            contrast: pane.contrast,
            corner: (motion.corner ?? 0) * dpr,
          );
    // Where the words grow, the bar does too. An upright bar's names are small, so they are drawn at their own size while the lens is down.
    _fine = room.swell == 1 || (upright && motion.rise == 0)
        ? 1
        : room.swell * 1.04;
    // The lens blurs what it shows by taking it from many places. Where those lie further apart, the page is blurred by a part of that.
    final frost = motion.frost, zoom = motion.zoom;
    _blur = fill == null
        ? _place
        : (frost * zoom.width < 1.5
              ? 0
              : math.max((frost * zoom.width * 1.4).round() / 4, 1.5));
    double spread(double zoom) => fill == null
        ? 0
        : math.sqrt(math.max(frost * frost - _blur * _blur / zoom / zoom, 0));
    final shade = rim.shade;
    _rim = [
      rim.far,
      rim.steep,
      rim.backSteep,
      rim.shrink,
      rim.shrinkReach,
      tinted ? math.max(rim.veil, _tintVeil) : rim.veil,
      rim.shadow * (tinted ? _tintShadow : 1), //
      ui.lerpDouble(shade.day, shade.night, pane.dark)!,
      shade.depth,
      shade.drop,
      shade.inner,
      shade.outer,
      zoom.width,
      zoom.height,
      spread(zoom.width),
      spread(zoom.height),
      _blur > 0 ? 0 : 1,
      rim.tones,
      (motion.corner ?? 0) * dpr,
      ui.lerpDouble(rim.line, .44, pane.dark)! * (tinted ? _tintLine : 1),
      ui.lerpDouble(rim.ink, 1, pane.dark)! * (tinted ? _tintLine : 1),
      pane.contrast,
      upright ? 1 : 0, //
      ..._material(pane.look, only: pane.only),
    ];
    _soft = fill == null
        ? 1 - math.pow(motion.rise, 1.5).toDouble()
        : (frost > .02 ? 1 : 0);
    _look = [
      pane.dark, motion.glass, grow, _fine, //
      (motion.rect.left - (upright ? 0 : motion.back)) * dpr,
      (motion.rect.top - (upright ? motion.back : 0)) * dpr,
      0, 0, //
      room.margin * dpr,
      room.pitch * dpr,
      room.count.toDouble(),
      (upright ? row.width : row.height) / 2 * dpr, //
      ...fill == null ? _deep(pane.dark) : [fill.r, fill.g, fill.b, fill.a], //
      8.45 * math.pow(size, .37),
      10.85 * math.pow(size, .106),
      motion.parts,
      rim.fringe, //
      stretch.width, stretch.height, rim.side, fill == null ? 1 : 0, //
      rim.back, rim.backReach, rim.reach, motion.line, //
    ];
    _rise = motion.bend;
    _drop();
  }

  // What a page's style adds to the lens as it rises, after the contrast its words hold and whether it is upright: 1, for a style's; how
  // strongly a thin film's colours show along its rim; 1 where it draws its words alone; and a place to fill out the four. All 0 for the
  // measured lens.
  static List<double> _material(GlassLook? look, {bool only = false}) => [
    ...switch (look?.optics) {
      final o? => [1, o.rimFilm],
      null => const [0, 0],
    },
    only ? 1 : 0,
    0,
  ];

  double _rise = 0;

  void _drop() {
    _picture?.dispose();
    _picture = null;
  }

  // The page can change under a lens that doesn't.
  @override
  bool get alwaysNeedsAddToScene => true;

  @override
  Iterable<Pane> panes(PageLayer page) {
    _drawn =
        _mark != null && (_under?.take(this, _placed(page), page) ?? false);
    return _drawn ? const [] : [this];
  }

  // The glass it lies on, with nothing between the two that would change how it looks. The words of the other tabs lie there too, but they are
  // cut out where the mark is.
  GlassLayer? get _under {
    var l = parent;
    while (l != null && (l.runtimeType == OffsetLayer || l is TransformLayer)) {
      l = l.parent;
    }
    return l is GlassLayer ? l : null;
  }

  // Its device pixels on the page: two axes and an origin.
  List<double> _placed(PageLayer page) {
    final m = _turn(page), k = 1 / _dpr;
    final o = MatrixUtils.transformPoint(m, _rect.topLeft),
        x = MatrixUtils.transformPoint(m, _rect.topLeft + Offset(k, 0)) - o,
        y = MatrixUtils.transformPoint(m, _rect.topLeft + Offset(0, k)) - o;
    return [x.dx, x.dy, y.dx, y.dy, o.dx, o.dy];
  }

  // What is on it, as a picture that goes 2 px further than the row on each side.
  ui.Image _wordsNow(PageLayer page) {
    final scale = _dpr * _fine;
    return _photo.take(
      page,
      _row.inflate(2 / scale),
      scale,
      addChildrenToScene,
    );
  }

  @override
  (List<double>, ui.Image) onGlass(PageLayer page, List<double> to) {
    final m = _turn(page), turn = to[0] * to[3] - to[1] * to[2];
    Offset place(Offset at) {
      final p = MatrixUtils.transformPoint(m, at) - Offset(to[4], to[5]);
      return Offset(p.dx * to[3] - p.dy * to[2], p.dy * to[0] - p.dx * to[1]) /
          turn;
    }

    final (:dark, :tone, :contrast, :corner) = _mark!;
    final words = _wordsNow(page),
        middle = place(_rect.center),
        row = place(_row.topLeft),
        half = _rect.size * _dpr / 2,
        r = corner > 0 ? corner : half.shortestSide;
    double eased(double side) => ((side - r) / (.6 * r)).clamp(0, 1);
    return (
      [
        middle.dx, middle.dy, half.width, half.height, //
        r, eased(half.width), eased(half.height), dark, //
        ...tone, //
        2 - row.dx * _fine, 2 - row.dy * _fine, //
        words.width.toDouble(), words.height.toDouble(), //
        _fine, contrast, //
      ],
      words,
    );
  }

  @override
  double get blur => _place;

  @override
  Iterable<GlassProgram> get programs => const [.lens];

  Rect _around(double margin, PageLayer page) =>
      MatrixUtils.transformRect(_turn(page), _rect.inflate(margin));

  Matrix4 _turn(PageLayer page) =>
      Matrix4.diagonal3Values(page.dpr, page.dpr, 1)
        ..multiply(wayUp(this, page));

  @override
  Rect box(PageLayer page) => _around(0, page);

  // How far past the lens the page is looked at.
  double get _margin => _soft > 0 ? math.max(2 * _blur, 8) : 3;

  @override
  Rect sight(PageLayer page) => _around(_margin, page);

  @override
  Rect focus(PageLayer page) => _around(_margin, page);

  bool get _softly => _soft > 0 && _blur > 0;

  @override
  List<PageLook> looks(PageLayer page, Rect area) => [
    (part: area, sigma: 0, within: null, mirrored: false),
    if (_softly) (part: area, sigma: _blur, within: null, mirrored: false),
  ];

  @override
  double shrink(PageLayer page) => 1;

  @override
  void addToScene(ui.SceneBuilder builder) {
    if (_drawn) return _drop(); // the glass has drawn it
    // In a picture an app takes of a part of its page, a lens is as it was last on the page.
    if (builder is! PageRecorder) {
      if (_mark != null) return _flat(builder);
      if (_picture case final p?) return builder.addPicture(_rect.topLeft, p);
      return addChildrenToScene(builder);
    }
    // Wholly off its page, as in a list taller than the screen, a lens sees nothing to bend and shows nothing.
    if (!builder.sees(this)) return _drop();
    final program = GlassPrograms.of(.lens);
    if (program == null) return _drop();
    final page = builder.page,
        shot = builder.shot(this),
        words = _wordsNow(page),
        to = _placed(page);
    if (_picture == null ||
        !identical(shot, _shot) ||
        !identical(words, _words) ||
        !listEquals(to, _toPage)) {
      _drop();
      _shot = shot;
      _words = words;
      _toPage = to;
      final s = _shader ??= program.fragmentShader();
      final values = <double>[
        _rect.width * _dpr,
        _rect.height * _dpr,
        _dpr,
        _rise,
        to[4],
        to[5],
        0,
        0,
        ...to.take(4),
        ..._look, //
      ];
      final whole = shot.map(0), soft = _softly ? 1 : 0;
      values.addAll([
        ...whole.take(4),
        _soft,
        ..._rim,
        ...whole.skip(4),
        ...shot.map(soft),
      ]);
      values[18] = words.width.toDouble();
      values[19] = words.height.toDouble();
      for (final (i, v) in values.indexed) {
        s.setFloat(i, v);
      }
      for (final (i, image) in [
        shot.look(0).image,
        words,
        shot.look(soft).image,
      ].indexed) {
        s.setImageSampler(i, image, filterQuality: ui.FilterQuality.low);
      }
      final rec = ui.PictureRecorder(), c = ui.Canvas(rec)..scale(1 / _dpr);
      c.drawRect(
        (Offset.zero & _rect.size * _dpr).inflate(
          (_reach * _dpr).ceilToDouble(),
        ),
        GlassPrograms.paint(s),
      );
      _picture = rec.endRecording();
    }
    builder.glass(
      box(page),
      () => builder.addPicture(_rect.topLeft, _picture!),
    );
  }

  // A mark in such a picture, which may lie on another page as the bars' do while pages change: as much darker as it is on glass over a plain
  // page, white or a dark interface's, and clear.
  void _flat(ui.SceneBuilder builder) {
    final (:dark, :tone, contrast: _, :corner) = _mark!;
    final glass = ui.lerpDouble(.99, .15, dark)!,
        shape = RSuperellipse.fromRectAndRadius(
          _rect,
          Radius.circular(corner > 0 ? corner / _dpr : _rect.shortestSide / 2),
        ),
        rec = ui.PictureRecorder();
    Squircle.draw(
      ui.Canvas(rec),
      shape,
      Paint()
        ..color = Color.fromRGBO(
          0,
          0,
          0,
          1 - (glass * (tone[0] + tone[1]) + tone[2]) / glass,
        ),
    );
    _dropFlat();
    _wash = rec.endRecording();
    builder.addPicture(Offset.zero, _wash!);
    _clip = Squircle.round
        ? builder.pushClipRRect(
            Squircle.edge(Squircle.rounded(shape)),
            clipBehavior: Clip.antiAlias,
          )
        : builder.pushClipRSuperellipse(shape, clipBehavior: Clip.antiAlias);
    addChildrenToScene(builder);
    builder.pop();
  }

  ui.Picture? _wash;
  ui.EngineLayer? _clip;

  void _dropFlat() {
    _wash?.dispose();
    _clip?.dispose();
    _wash = _clip = null;
  }

  @override
  void dispose() {
    _drop();
    _dropFlat();
    _photo.dispose();
    _shader?.dispose();
    super.dispose();
  }
}
