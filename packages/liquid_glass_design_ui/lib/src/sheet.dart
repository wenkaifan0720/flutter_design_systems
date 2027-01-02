import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' show ImageFilter;

import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, internal, kIsWeb, listEquals;
import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart'
    show
        RawButton,
        RawFocusShown,
        RawMotion,
        RawOpenChangeReason,
        RawPopover,
        RawPopoverPadding,
        RawPopoverPlacement,
        RawPopoverTrigger,
        RawWidgetsLocalizations,
        rawFocusInView;

import 'bar.dart' show GlassNavigationBar;
import 'beside_open.dart' show LeaveTold;
import 'built_in_words.dart';
import 'change.dart';
import 'concentric.dart';
import 'dim.dart';
import 'enter.dart';
import 'fold.dart';
import 'glass.dart';
import 'ground.dart';
import 'hand.dart';
import 'laws.dart';
import 'motion.dart';
import 'on_glass.dart';
import 'over_all.dart';
import 'passage.dart';
import 'reader.dart';
import 'resize.dart';
import 'return_presses.dart';
import 'ring.dart';
import 'run.dart';
import 'sizes.dart';
import 'source.dart';
import 'squircle.dart';
import 'status_bar.dart';
import 'stays_under.dart';
import 'tone.dart';
import 'traversal.dart';
import 'under_keyboard.dart';
import 'unfold.dart' show UnfoldMotion, UnfoldPool;
import 'stay_route.dart' show StayRoute;
import 'web_focus.dart';
import 'zoom.dart';

/// Where a sheet is. Points and seconds; `doc/provenance.md` says where the numbers come from.
class SheetMotion extends ChangeNotifier {
  /// Runs on [vsync].
  SheetMotion(TickerProvider vsync) {
    _ticker = vsync.createTicker(_tick);
  }

  late final Ticker _ticker;
  Duration _last = Duration.zero;

  // How far it is below its place, or with less than 0 how much higher it has become.
  final _y = Run(points: true);

  /// Speaks up when it sets off to open.
  final opened = OpenSignal();
  double _height = 0, _below = 0, _beyond = 0, _due = 0, _push = 0;
  bool _open = false, _fresh = true, _placed = false, _held = false;
  bool _asked = false; // a finger has pulled it away, and who opened it is still to answer
  double _waited = 0; // set off before it knew how high it is
  // Where it can rest, as how far below its highest place, the highest first; and where it rests now.
  List<double> _rests = const [0];
  List<double> _heights = const [];
  double _rest = 0;
  bool _rested = false;
  double?
  _before; // where it rested before a keyboard took it to its highest place

  // At the full height of the room it is opaque, as Apple's sheet is at its large height: whether it can rest there, whether it is there
  // or on its way, and how opaque it is. A finger that takes it across the middle between there and the place below turns it on its own
  // spring; on its way to rest it is as opaque as it has come of the way, also up from below the screen and down again. One that has no
  // other height is opaque all the way.
  bool _full = false, _large = false, _follow = false;
  // A card of one height that fills its room, as a keyboard can make it, is opaque as at the full height: whether it does, and
  // whether it has been told since it opened.
  bool _fills = false, _filled = false;
  final _fade = Run();

  // Along the foot of a screen one that all but reaches the full height is as at that: opaque, and out at the sides and the foot, how far of
  // the way in [_spread]. Apple's on an iPhone Air, with a keyboard or without: 10 points short of it, and 13 short it is glass.
  static const _near = 12.0;
  final _spread = Run();

  // The keyboard that raises it: how high it is, how high it will probably be, for how long it has been coming, and how long it had been
  // under way when it was first seen.
  double _keysNow = 0, _keysLikely = 0, _raisedFor = 0, _raisedAfter = 0;
  static const _settles = .5;
  bool get _rising => _keysNow > 0 && _raisedFor < _settles;

  /// A keyboard [keys] high raises it, or none any more with 0. As it comes it is told how high it is [likely] to be, for the sheet to turn
  /// from the start, and which [share] of that it has come.
  void raise(double keys, {double? likely, double share = 0}) {
    if (likely != null) {
      _keysLikely = likely;
      _raisedAfter = _keysAfter(share);
      // There at once, as in a browser, it is as high as it will be.
      _raisedFor = share > .6 ? _settles : 0;
    }
    _keysNow = keys;
    if (_rising && _placed) _start();
  }

  /// Whether it is as at the full height, [whole], where it is [high] without a keyboard, both as laid out as wide as the screen.
  bool nears(double high, double whole) =>
      aside > 0 &&
      _rest == 0 &&
      high + (_rising ? math.max(_keysNow, _keysLikely) : _keysNow) >=
          whole - _near;
  double _fadeFrom = 0, _fadeTo = 0, _fadeY = 0, _fadeEnd = 0;

  // Under a grouped list, as a Form is on Apple's sheet, the grouped page colour shows at the full height too, on its own time: at once as it
  // turns there, and fading out linearly as it turns away by itself (a tap takes it up with the colour from the first frame it moves and
  // down with it gone over 340 ms; let go of on its way down, over 180). A finger that takes it across the middle turns it at once both
  // ways: down, the sheet's own white is there in the next picture and goes on its spring. Plain content shows that white all the way.
  final _ground = Fade(shown: false);

  /// Whether it is opaque at every height, or glass at every one; when null, opaque at the full height alone. Told as it is built.
  bool? get solid => _solid;
  bool? _solid;
  set solid(bool? value) {
    if (value == _solid) return;
    _solid = value;
    _noteGround(inLayout: true);
  }

  static const _groundOut = .34, _groundThrown = .18;

  /// How much of the grouped page colour shows, 0 to 1.
  double get grounded => switch (_solid) {
    true => 1,
    false => 0,
    null => _ground.x,
  };

  /// The grouped page colour, for what lies on the sheet: its cards and the values in them turn with it.
  // Measured on Apple's.
  final groundNote = SheetGround();
  bool _groundShown = false;
  void _noteGround({bool inLayout = false}) =>
      groundNote.set(grounded, _solid ?? _groundShown, inLayout: inLayout);

  void _groundTo(
    bool large, {
    bool still = false,
    bool thrown = false,
    bool inLayout = false,
  }) {
    _groundShown = large;
    if (large || still) {
      _ground.put(shown: large);
    } else {
      final time = thrown ? _groundThrown : _groundOut;
      _ground.go(shown: false, time: time, curve: Curves.linear);
    }
    _noteGround(inLayout: inLayout);
  }

  // A finger takes it there once it is nearer than the middle by this much, and back once it is further away (253 and 265 points from the
  // top of the screen, the middle 256).
  static const _band = 6.0;

  static final _spring = spring(344, 0), _flung = spring(344, .2);

  // On a desktop a card doesn't rise from the foot: it fades in where it stands, coming down from a little above its place, and goes the
  // same way back. How much there is of its way, of the card itself and of the shade beside it, each on its own time.
  double? _above;
  final _way = Fade(shown: false),
      _there = Fade(shown: false),
      _shaded = Fade(shown: false);
  static const _wayTime = .28,
      _thereIn = .14,
      _thereOut = .27,
      _shadedTime = .25;

  /// How far above its place it comes from where it fades in where it stands, or null where it rises from the foot of the screen. Told
  /// before it is laid out.
  set above(double? value) => _above = value;

  /// Whether it fades in where it stands.
  bool get stands => _above != null;

  /// How far above its place it is as it comes or goes.
  double get higher => (_above ?? 0) * (1 - _way.x);

  /// How much there is of it, 0 to 1.
  double get there => _there.x;

  void _show({required bool shown}) {
    _way.put(shown: shown);
    _there.put(shown: shown);
    _shaded.put(shown: shown);
  }

  void _comeOrGo() {
    _way.go(shown: _open, time: _wayTime, curve: Curves.easeInOut);
    _there.go(
      shown: _open,
      time: _open ? _thereIn : _thereOut,
      curve: Curves.linear,
    );
    _shaded.go(shown: _open, time: _shadedTime, curve: Curves.linear);
  }

  // Goes on for [dt] seconds. Whether any of it isn't done.
  bool _fades(double dt) {
    final way = _way.step(dt),
        there = _there.step(dt),
        shaded = _shaded.step(dt);
    return way || there || shaded;
  }

  // A keyboard's own curve, which a sheet keeps to as it changes place for one: critically damped at [_keysRate] a second (seven moves, 23
  // to 25 a second each).
  static final _keys = spring(262, 0);
  static const _keysRate = 24.0;

  // How long a keyboard has been under way that has come this [share] of it. One that is there or gone at once, as in a browser, hasn't.
  static double _keysAfter(double share) {
    if (share > .6) return 0;
    var time = 0.0;
    while (1 - (1 + _keysRate * time) * math.exp(-_keysRate * time) < share) {
      time += .001;
    }
    return time;
  }

  // It sets off a little after it is asked to, and after a finger has let go.
  static const _lagOut = .01, _lagBack = .02, _lagHeld = .003;

  // Out of a button or a card, the shade beside it sets off with that, on the same spring.
  static const _lagCarriedOut = .045, _lagCarriedBack = .04;

  /// Whether a [Passage] carries it out of what asked for it, or back: then it is at its place as far as it is told here, and only the shade
  /// and the greys go by its own way there.
  bool get carried => _carried;
  bool _carried = false;
  set carried(bool value) {
    if (value == _carried) return;
    // On its way back the shade goes with it from where it is, or from where a finger let go of it. One that turns round half-way hasn't all
    // of its shade yet, and goes on from there.
    if (value && _open && shrinks) _shadeFrom = _fromHere;
    _carried = value;
    if (!value && _open) {
      _y.put(_rest + _tug.x);
      // A finger that has hold of it, or has just let go, goes on with it.
      if (_tugged) {
        final from = _from;
        grab();
        _from = from + _rest;
      } else if (_tug.x > 0) {
        _y.go(_rest, _spring, null, push: _tug.v);
        _start();
      }
    }
    _letTugGo();
  }

  // How much further down a finger has pulled it while it is still [carried] out, and whether it has hold of it.
  // Apple's loses a pull that begins in its first half second, and closes at once for a tap beside it.
  final _tug = Run(points: true);
  bool _tugged = false;
  void _letTugGo() {
    _tug.put(0);
    _tugged = false;
  }

  // A finger pulls it up less and less: at first by this share, and never further than that.
  static const _give = .505, _most = 106.0;

  // One that can't be pulled away gives this share at first, and never further than that.
  static const _keeps = .49, _keptMost = 98.0;

  static double _kept(double way) {
    final k = math.exp(2 * _keeps * way / _keptMost);
    return _keptMost * (k - 1) / (k + 1);
  }

  static double _unkept(double given) {
    final k = math.min(given / _keptMost, .999);
    return _keptMost / (2 * _keeps) * math.log((1 + k) / (1 - k));
  }

  /// Whether a finger can pull it away.
  bool goes = true;

  // Let go, it closes where it would be below half its height after this long at the finger's speed.
  static const _ahead = .19;

  double get _away => _height + _below;

  /// How high it is at its highest place.
  double get most => _height;

  /// How high it is where it rests without a keyboard.
  double get low => _height - (_before ?? _rest);

  /// How far it is below its place.
  double get down => math.max(_carried ? _rest : _y.x, 0);

  /// Whether it gets smaller as a finger pulls it away, to go back into what it came out of; else it goes down as it is, and the shade with
  /// it.
  bool shrinks = false;

  /// How far below its highest place it is with what a finger has pulled it, also on its way out.
  double get below => math.max(_carried ? _rest + _tug.x : _y.x, 0);

  /// How far a finger has pulled it down from its lowest place where it [shrinks].
  double get pulled => shrinks ? math.max(below - _rests.last, 0) : 0;

  // From how far below its place the shade goes with it, as it closes: from where a finger let go of it.
  double? _shadeFrom;
  double get _fromHere => math.max(_y.x, _rests.last);

  /// How far it has been pulled up.
  double get grown => _carried ? 0 : math.max(-_y.x, 0);

  /// Whether it goes down behind a lower sheet over it.
  bool sinks = false;

  // How much lower it is than its place, behind a sheet over it, and how high that one rests and how far above the lower end of the room.
  final _sunk = Run(points: true);
  ({double high, double foot})? _over;

  /// How much lower it is than its place, behind a lower sheet over it. What lies on it keeps the room it had.
  double get sunk => _sunk.x;

  /// How high it is at its place.
  double get stood => _height - _rest;

  // At the full height of the room it stays, as Apple's does, and beside one that stands elsewhere.
  double get _sinksTo => switch (_over) {
    (:final high, :final foot)
        when sinks && !_large && (foot - _below).abs() < .5 =>
      math.max(stood - high, 0),
    _ => 0,
  };

  /// Where it rests, for a sheet under it to go behind: none while it isn't open.
  ({double high, double foot})? get rests =>
      _open && _placed ? (high: stood - _sinksTo, foot: _below) : null;

  /// For how long it has been under way.
  double get since => _due > 0 ? 0 : _since;
  double _since = 0;

  /// Goes down behind [over], a sheet that lies over it and has been under way for so long, or back up with null. Under a finger that one
  /// takes it nowhere (iOS 27.2: the lower sheet waits until the other closes).
  void sink(
    ({double high, double foot})? over, {
    required double after,
    required bool still,
  }) {
    // On its way out it goes as it is.
    if (!_alive || !_open || over == _over) return;
    final was = _sinksTo;
    _over = over;
    if (_sinksTo == was) return;
    if (still) {
      _sunk.put(_sinksTo);
    } else {
      _sunk.go(_sinksTo, _spring, null);
      _sunk.step(after);
      _start();
    }
    notifyListeners();
  }

  /// Hears within a layout that it is as high as it was no more.
  VoidCallback? resized;

  /// Where its glass is now.
  Rect box = Rect.zero;

  /// The outline of that.
  GlassShape shape = const GlassShape.rounded(0);

  /// What a sheet under it is shaded with, or null where its own shade lies on that.
  Color? veil;

  /// A sheet over it that hides what of it lies under that one, which glass would show through.
  final cover = SheetCover();

  /// How far it has gone on its way out: what was opened from it goes with it.
  double get leaves => _open ? 0 : math.max(_y.x - _leftAt, 0);
  double _leftAt = 0;

  /// How much of it is there, 0 to 1: all of it at any place it can rest.
  double get share {
    if (!_placed) return 0;
    if (shrinks && _open && !_carried) return _shaded.x;
    final from = _shadeFrom ?? _rests.last,
        gone = math.max(_y.x - from, 0) / math.max(_away - from, 1);
    return _shaded.x * (1 - gone).clamp(0.0, 1.0);
  }

  /// Up to which of its heights it leaves the page as it is, or null. Set before [rest].
  double? clearUpTo;

  int? get _clearAt {
    final at = _rested ? _heights.indexOf(clearUpTo ?? 0) : -1;
    return at < 0 ? null : at;
  }

  /// Whether it leaves the page as it is where it rests now.
  bool get clear =>
      _clearAt != null && _rests.isNotEmpty && resting >= _clearAt!;

  /// Whether it leaves the page as it is at [height].
  bool clearFor(double? height) {
    final at = _clearAt;
    return at != null && height != null && _heights.indexOf(height) >= at;
  }

  /// How much of the shade over the page is there, 0 to 1: as much as there is of the sheet, but none where it leaves the page as it is, and
  /// from there on as far as it has come to the next height.
  double get shaded {
    final at = _clearAt;
    if (at == null) return share;
    if (at == 0) return 0;
    final from = _rests[at], way = from - _rests[at - 1];
    return way <= 0
        ? share
        : share * ((from - (_carried ? _rest : _y.x)) / way).clamp(0.0, 1.0);
  }

  /// Whether the highest of its places is the full height of the room. Set before [rest].
  bool get full => _full;
  set full(bool value) => _full = value;

  /// Whether a card of a single height fills its room: then it is opaque, as at the full height. Turning so, it fades on its own spring;
  /// as it opens, or when nothing may move, at once. Told within the layout that finds it out, or before the first one by [fillsAtOnce].
  /// One along the foot of the screen that [nears] that comes out to the [sides] with it, in step with the keyboard. On its way out it stays
  /// as it is.
  void fill(bool fills, {required bool still, bool sides = false}) {
    if (_filled && (fills == _fills || sides && !_open)) return;
    final first = !_filled, wide = fills && sides ? 1.0 : 0.0;
    _filled = true;
    _fills = fills;
    if (first || still) {
      _spread.put(wide);
    } else if (sides) {
      _spread
        ..go(wide, _keys, null)
        ..step(fills ? _raisedAfter : 0);
    }
    if (fills == _large) return;
    _large = fills;
    _follow = false;
    _groundTo(fills, still: first || still, thrown: sides, inLayout: true);
    if (first || still) return _fade.put(fills ? 1 : 0);
    _fade.go(fills ? 1 : 0, sides ? _keys : _spring, null);
    if (sides && fills) _fade.step(_raisedAfter);
    _start();
  }

  /// Before a card of the full height is first laid out: what lies on it is then built on the page's colour from the first frame.
  void fillsAtOnce() {
    if (!_filled) fill(true, still: true);
  }

  /// Whether it rests at the full height of the room.
  bool get large => _large;

  /// How opaque it is, 0 to 1: all of it at the full height of the room.
  double get opaque {
    if (_solid case final solid?) return solid ? 1 : 0;
    if (!_follow) return _fade.x;
    final way = _fadeY - _fadeEnd,
        k = way == 0 ? 1.0 : ((_fadeY - _y.x) / way).clamp(0.0, 1.0);
    return _fadeFrom + (_fadeTo - _fadeFrom) * k;
  }

  /// How far it has come from the place below the full height of the room to that, 0 to 1: always all of it when that is its only place.
  /// One without that height is as far out where it all but reaches it (see [nears]).
  double get wide => !_full
      ? _spread.x.clamp(0.0, 1.0)
      : (_rests.length < 2
            ? 1
            : (1 - (_carried ? _rest : _y.x) / _rests[1]).clamp(0.0, 1.0));

  /// How wide the screen is it lies along the foot of, and how far in from its sides it stands: 0 for a card, and where it covers the screen.
  double across = 0, aside = 0;

  /// How large what lies on it is drawn, where it has come [share] of the way out to the sides.
  // Apple's: laid out as wide as the screen, and drawn smaller by as much as its glass is less wide than that. 8 points in from the sides of a
  // screen of 420 that is .962, and it grows with the sheet, line by line where it was.
  double drawnAt(double share) =>
      across == 0 ? 1 : 1 - 2 * math.min(aside, 8) * (1 - share) / across;

  /// How large what lies on it is drawn now.
  double get drawn => drawnAt(wide);

  /// The room it has, which a height in points is a share of.
  double room = 0;

  /// The height it opens at, the lowest when null. Set before [rest].
  double? start;

  /// The heights it can rest at, the highest first, how high that is ([most]), and how far below it each is. Told within the layout that
  /// finds that out.
  void rest(List<double> heights, List<double> rests, double most) {
    final was = _rests, had = height, further = most - _height;
    _rests = rests;
    _heights = heights;
    if (_full || !listEquals(rests, was)) _filled = _fills = false;
    if (_rested) return _resized(was, had, further);
    _rested = true;
    final at = heights.indexOf(start ?? 0);
    _rest = rests[at < 0 ? rests.length - 1 : at];
    _large = _full && _rest == 0;
    _follow = false;
    _fade.put(_large ? 1 : 0);
    _ground.put(shown: _large);
    _groundShown = _large;
    _noteGround(inLayout: true);
    // Put in its place at once (Reduce Motion) before it knew its places: at the one it opens at now, in the layout that reads it, and what
    // listens hears of it after that.
    if (_open && !_ticker.isActive && !_held) {
      _y.put(_rest);
      scheduleMicrotask(() => _alive ? notifyListeners() : null);
    }
  }

  // Which of how many places it rested at before only one was left, as on a phone turned on its side.
  (int, int)? _turned;

  // Its room has changed, as when a phone is turned, or the heights it can have: it stays at the one of its places where it was, wherever that
  // is now. If that is none of them any more, it goes to the nearest. [had]: its height until now; [further]: how much higher the highest is.
  void _resized(List<double> was, double? had, double further) {
    if (_held) return;
    if (_rests.length == 1 && was.length > 1) {
      _turned = (_nearest(was, _rest), was.length);
    }
    final back = switch (_turned) {
      (final at, final places) when places == _rests.length => at,
      _ => null,
    };
    if (_rests.length > 1) _turned = null;
    // A keyboard holds it at the highest, and [_before] is the one it goes back to.
    final own = _before ?? _rest,
        same = had == null ? -1 : _heights.indexOf(had);
    double now(double rest) => back != null
        ? _rests[back]
        : rest != own
        ? _rests.first
        : _rests[same < 0 ? _nearest(_rests, rest + further) : same];
    if (_before case final before?) _before = now(before);
    final rest = now(_rest);
    if (rest != _rest) {
      _rest = rest;
      if (_open && _ticker.isActive && _due <= 0) {
        _y.go(rest, _spring, null);
      } else if (_open && !_ticker.isActive) {
        _y.put(rest);
        scheduleMicrotask(() => _alive ? notifyListeners() : null);
      }
    }
    // Its grabber goes by how many there are.
    if (was.length != _rests.length) {
      scheduleMicrotask(() => _alive ? notifyListeners() : null);
    }
    if (_open) _aim(still: true, inLayout: true);
  }

  static int _nearest(List<double> places, double to) {
    var at = 0;
    for (var i = 1; i < places.length; i++) {
      if ((places[i] - to).abs() < (places[at] - to).abs()) at = i;
    }
    return at;
  }

  /// Whether nothing of it can be seen.
  bool get out => !_placed || down >= _away || _there.x == 0;

  /// Whether nothing of it is left.
  bool get gone => !_open && !_ticker.isActive;

  /// Whether it is open and has come to rest at its place: within half a point of it and all but still, though what fades on it may not
  /// have done.
  bool get settled =>
      _open &&
      !_held &&
      (!_ticker.isActive ||
          _placed &&
              _due <= 0 &&
              (_y.x - _rest).abs() < .5 &&
              _y.v.abs() < 30 &&
              _way.x == 1);

  /// Comes or goes; [still], at once, also what is on its way.
  void go({required bool open, required bool still}) {
    if (open == _open && (!still || !_ticker.isActive)) return;
    final fresh = gone;
    _open = open;
    _letTugGo();
    if (fresh) {
      _shadeFrom = null;
      _fresh = true;
      _placed = false;
      _rested = false;
      _filled = false;
      _before = _turned = null;
    }
    if (open) {
      _over = null;
      fresh || still ? _sunk.put(0) : _sunk.go(0, _spring, null);
    } else {
      _leftAt = _y.x;
    }
    if (!open && shrinks && !_carried) _shadeFrom = _fromHere;
    if (_placed && !_carried) _aim(still: still);
    if (still) {
      _ticker.stop();
      _fresh = false;
      _y.put(open ? _rest : _away + _beyond);
      _show(shown: open);
      return notifyListeners();
    }
    _due = _held && !_carried
        ? _lagHeld
        : _carried
        ? (open ? _lagCarriedOut : _lagCarriedBack)
        : (open ? _lagOut : _lagBack);
    _held = false;
    _start();
  }

  /// How high it is at rest, how far above the lower end of what it lies on, and how far past that it goes when it goes away.
  void place(double height, double below, double beyond) {
    final same = height == _height && below == _below;
    _height = height;
    _below = below;
    _beyond = beyond;
    if (_placed) {
      if (same) return;
      if (_over != null) _sunk.put(_sinksTo);
      return resized?.call();
    }
    _placed = true;
    if (_fresh) {
      final rises = _above == null;
      _y.put(rises ? _away + beyond : _rest);
      _show(shown: rises);
      if (rises && _full && _large && _rests.length > 1) {
        _fade.put(0);
        _fadesTo(1);
      }
    }
    _fresh = false;
    // Laid out a frame after it set off, as an overlay opens: it catches up with the time it waited, so that it is where it would be.
    final waited = _waited;
    _waited = 0;
    if (waited > 0 && _ticker.isActive) _advance(waited, inLayout: true);
  }

  double _from = 0;

  /// A finger takes hold of it.
  void grab() {
    if (_carried) {
      _tugged = _open && shrinks && goes;
      _from = _tug.x;
      return _tug.put(_tug.x);
    }
    _due = 0;
    _push = 0;
    _asked = false;
    _held = true;
    // On a desktop it may still be fading in.
    if (_way.x == 1 && _shaded.x == 1) _ticker.stop();
    _fade.put(opaque);
    _follow = false;
    final y = _y.x, low = _rests.last;
    // What it takes to pull it up or down that far.
    _from = y < 0
        ? y / (_give * (1 + y / _most))
        : goes || y <= low
        ? _wayOf(y)
        : _wayOf(low) + _unkept(y - low);
    _y.put(y);
  }

  // How far a finger has to come from the full height until the sheet stands in from the sides.
  static const _sets = 9.0;

  // How much further than the finger glass goes that is pulled away.
  static const _leads = .05;

  // How far below the highest place it is where a finger has come [way] down from there, and the other way round. Apple's is laid out as wide as
  // the screen and drawn smaller, round the middle of its foot, by as much as it stands in from the sides (see [drawnAt]). So on the way from
  // the full height to the next place its upper edge goes further than the finger, by 10 points in the end on an iPhone Air.
  double _downAt(double way) {
    if (aside == 0 || way <= 0) return way;
    final low = _rests.last, end = _wayToNext;
    final down = end == null
        ? way
        : way < end
        ? (way + _further(way, end)) / _stretches
        : _rests[1] + way - end;
    return down <= low || _large && _rests.length < 2
        ? down
        : low + (down - low) * (1 + _leads);
  }

  double _wayOf(double down) {
    if (aside == 0 || down <= 0) return down;
    final low = _rests.last, end = _wayToNext;
    if (down > low && !(_large && _rests.length < 2)) {
      return _wayOf(low) + (down - low) / (1 + _leads);
    }
    if (end == null) return down;
    if (down >= _rests[1]) return end + down - _rests[1];
    var way = down;
    for (var i = 0; i < 8; i++) {
      way = down * _stretches - _further(way, end);
    }
    return way;
  }

  // Its foot leaves the screen's meanwhile, which takes its upper edge along: so much further than it is down.
  double get _stretches => 1 + aside / _rests[1];

  // The way from the full height to the next place, where that is one.
  double? get _wayToNext {
    if (!_full || _rests.length < 2) return null;
    final k = 2 * aside / across,
        way = (_rests[1] + 2 * aside - k * (_away + aside)) / (1 - k);
    return way > _sets ? way : null;
  }

  // How much further its upper edge has gone, on a way that ends where it stands in as far as it does.
  double _further(double way, double end) {
    final inset = aside * ((way - _sets) / (end - _sets)).clamp(0.0, 1.0);
    return inset * (2 * (_away + aside - way) / across - 1);
  }

  /// The finger has moved by [way] since.
  void drag(double way) {
    final y = _from + way;
    if (_tugged) {
      // Up, not past its place before it is there.
      if (y < 0) _from -= y;
      _tug.put(math.max(y, 0));
      return notifyListeners();
    }
    if (!_held) return;
    final low = _wayOf(_rests.last);
    _y.put(
      y < 0
          ? y * _give / (1 - y * _give / _most)
          : goes || y <= low
          ? _downAt(y)
          : _rests.last + _kept(y - low),
    );
    _cross();
    notifyListeners();
  }

  void _cross() {
    if (!_full || _rests.length < 2) return;
    final mid = _rests[1] / 2,
        large = _large ? _y.x < mid + _band : _y.x < mid - _band;
    if (large == _large) return;
    _large = large;
    _fade.go(large ? 1 : 0, _spring, null);
    _groundTo(large, still: true);
    _start();
  }

  // On its way to rest at [_rest], or out of sight: when it turns there, as opaque as it has come of the way.
  void _aim({bool still = false, bool thrown = false, bool inLayout = false}) {
    final large = _full ? _rest == 0 && (_open || _rests.length < 2) : _fills,
        turns = large != _large;
    if (!turns && !_follow) return;
    _fadesTo(large ? 1 : 0);
    _large = large;
    if (!turns) return;
    _follow = !still;
    if (still) _fade.put(_fadeTo);
    _groundTo(large, still: still, thrown: thrown, inLayout: inLayout);
  }

  void _fadesTo(double to) {
    _fadeFrom = opaque;
    _fadeTo = to;
    _fadeY = _y.x;
    _fadeEnd = _open ? _rest : _away + _beyond;
    _follow = true;
  }

  /// Someone tapped beside it, to close it.
  void dismiss() => _held = true;

  /// The finger lets go at [speed]. Whether it should close; until it is told to, it goes back to its place.
  bool letGo(double speed) {
    if (!_held && !_tugged) return false;
    final ahead = (_tugged ? below : _y.x) + _ahead * speed,
        lowest = _rests.last,
        closes = goes && ahead > lowest + (_away - lowest) / 2;
    if (_tugged) {
      _tugged = false;
      _tug.go(0, _spring, null, push: speed);
      _start();
      return closes;
    }
    _push = speed;
    _due = _lagHeld;
    _asked = closes;
    _start();
    if (closes) return true;
    // Otherwise to the place nearest to where it is heading, where it stays when a keyboard goes.
    _rest = _rests.reduce(
      (a, b) => (a - ahead).abs() <= (b - ahead).abs() ? a : b,
    );
    _before = null;
    _aim(thrown: true);
    return false;
  }

  /// How many places it can rest at.
  int get places => _rests.length;

  /// The place it rests at, from 0 for the highest.
  int get resting => _nearest(_rests, _rest);

  /// The height it rests at, but for a keyboard; null before it is laid out, and where it has none.
  double? get height => _rested && _heights.isNotEmpty
      ? _heights[_nearest(_rests, _before ?? _rest)]
      : null;

  /// Goes to rest at [height], one of its own; while a keyboard holds it up, once that goes.
  void restAtHeight(double height, {required bool still}) {
    final at = _rested ? _heights.indexOf(height) : -1;
    if (_before == null || at < 0) return restAt(at, still: still);
    _before = _rests[at];
  }

  /// Goes to rest at its place [at], 0 being the highest, on the spring it comes back to a place by.
  // Apple's grabber moves its sheet critically damped at 18 to 18.5 a second, six moves.
  void restAt(int at, {required bool still}) {
    if (!_open || at < 0 || at >= _rests.length) return;
    _rest = _rests[at];
    _before = null;
    _aim(still: still);
    if (_held || _due > 0) return;
    if (still) {
      _ticker.stop();
      _y.put(_rest);
      return notifyListeners();
    }
    _y.go(_rest, _spring, null);
    _since = 0;
    _start();
  }

  /// A keyboard comes ([up]) or goes, and has come [share] of its way. While one is there it rests at its highest place, and then where it
  /// rested before. Told before the layout of the frame that shows the keyboard there, for the sheet to be as far in the same one.
  void keyboard({
    required bool up,
    required double share,
    required bool still,
  }) {
    if (!_open || up == (_before != null)) return;
    if (up) {
      _before = _rest;
      _rest = _rests.first;
    } else {
      _rest = _before!;
      _before = null;
    }
    _aim(still: still);
    // Held, the finger decides; setting off, it goes there anyway.
    if (_held || _due > 0) return;
    if (still) {
      _ticker.stop();
      _y.put(_rest);
      return notifyListeners();
    }
    _y.go(_rest, _keys, null);
    _start();
    if (_placed) _advance(_keysAfter(share));
  }

  void _start() {
    if (_ticker.isActive) return;
    _last = Duration.zero;
    _ticker.start();
  }

  void _tick(Duration now) {
    final dt = (now - _last).inMicroseconds / 1e6;
    _last = now;
    if (!_placed) {
      _waited += dt;
      return;
    }
    _advance(dt);
  }

  // Within the layout that places it, nothing is told: what lays it out reads where it is now, and the rest hear it at the next frame.
  void _advance(double dt, {bool inLayout = false}) {
    final tugged = _tug.step(dt);
    if (_due > 0) {
      // The answer to a pull comes with the widgets of this frame: until then it stays where the finger left it.
      if (!_asked) _due -= dt;
      _asked = false;
      if (_due > 0) {
        final moved = _y.step(dt), fading = _fades(dt);
        if ((moved || fading || tugged) && !inLayout) notifyListeners();
        return;
      }
      dt = -_due;
      if (_open && !_held) {
        inLayout ? scheduleMicrotask(opened.speak) : opened.speak();
      }
      _held = false;
      if (_above == null) _show(shown: true);
      // Pulled away from its place, a card goes down from there on a desktop too.
      final fades = _above != null && (_open || (_y.x - _rest).abs() < .5);
      if (fades) _comeOrGo();
      // Nobody closed it: it goes back to its place, as opaque as it is there.
      if (_open) _aim(inLayout: inLayout);
      _since = 0;
      if (_open || !fades) {
        _y.go(
          _open ? _rest : _away + _beyond,
          _open || _push < 100 ? _spring : _flung,
          null,
          push: _push,
        );
      }
      _push = 0;
    }
    _since += dt;
    final rising = _rising;
    if (rising) _raisedFor += dt;
    final moved = _y.step(dt),
        sinking = _sunk.step(dt),
        fading = _fade.step(dt),
        spreading = _spread.step(dt),
        grounding = _ground.step(dt),
        coming = _fades(dt);
    _noteGround(inLayout: inLayout);
    if (_follow && !moved) {
      _follow = false;
      _fade.put(_fadeTo);
    }
    if (!moved &&
            !sinking &&
            !fading &&
            !spreading &&
            !rising &&
            !grounding &&
            !coming &&
            !tugged ||
        !_open && out) {
      _ticker.stop();
    }
    if (!inLayout) notifyListeners();
  }

  bool _alive = true;

  @override
  void dispose() {
    _alive = false;
    groundNote.dispose();
    cover.dispose();
    _ticker.dispose();
    opened.dispose();
    super.dispose();
  }
}

/// What lies over a sheet, told as that is laid out, for the sheet to be drawn anew in the same frame.
class SheetCover extends ChangeNotifier {
  SheetMotion? _by;

  /// The sheet that lies over it, or null.
  SheetMotion? get by => _by;

  /// [sheet] lies over it, somewhere else than before, or with null none does.
  void put(SheetMotion? sheet) {
    if (sheet == null && _by == null) return;
    _by = sheet;
    notifyListeners();
  }
}

/// Glass that comes up from the bottom over what was there before, which gets darker. A finger can pull it away again.
///
/// Along the bottom of a narrow screen it is as wide as that. On one wider than [cardSize] it is a card: of one height, or as high as its
/// content, in the middle of the screen; of several, standing on the foot of the screen. On a phone on its side it covers the screen, whatever
/// its heights, as Apple's does.
///
/// With a Mac's sizes ([GlassDevice]) a card stands in the middle of the window, whatever its height, and doesn't come up from the bottom: it
/// fades in where it stands, coming down a little, and goes the same way.
///
/// With [from] it grows out of the button or the card that asked for it, and goes back into it.
///
/// It lies in the nearest [Overlay], which has to be inside the same [GlassScope]. While it is open the keyboard stays in it, Escape and the
/// system's back close it, and a screen reader reaches only it; the keyboard goes back to where it was in [child] as it goes.
///
/// ```dart
/// GlassSheet(
///   open: open,
///   onOpenChanged: (value) => setState(() => open = value),
///   heights: const [.5, 1],
///   semanticLabel: 'Comments',
///   content: (context) => const Comments(),
///   child: page,
/// )
/// ```
class GlassSheet extends StatefulWidget {
  /// Creates it.
  const GlassSheet({
    super.key,
    required this.open,
    this.onOpenChanged,
    this.from,
    this.kind = GlassKind.regular,
    this.shape,
    this.brightness,
    this.touch = const GlassTouch(),
    this.margin = 8,
    this.cardSize = const Size(580, 660),
    this.barrierColor,
    this.anchorPoint,
    this.semanticLabel,
    this.heights,
    this.height,
    this.onHeightChanged,
    this.undimmedUpTo,
    bool? dismissible,
    this.grabber,
    this.opaque,
    this.grouped = false,
    required this.content,
    required this.child,
  }) : dismissible = dismissible ?? true,
       _asked = dismissible,
       assert(
         undimmedUpTo == null || heights != null,
         'undimmedUpTo is one of heights',
       ),
       assert(height == null || heights != null, 'height is one of heights'),
       sideWidth = null;

  /// The same, as high as [content] wants to be, with what only this package's own parts set.
  @internal
  const GlassSheet.internal({
    super.key,
    required this.open,
    this.onOpenChanged,
    this.kind = GlassKind.regular,
    this.brightness,
    this.semanticLabel,
    required this.sideWidth,
    required this.content,
    required this.child,
  }) : from = null,
       shape = null,
       touch = const GlassTouch(),
       margin = 8,
       cardSize = const Size(580, 660),
       barrierColor = null,
       anchorPoint = null,
       heights = null,
       height = null,
       onHeightChanged = null,
       undimmedUpTo = null,
       dismissible = true,
       _asked = null,
       grabber = null,
       opaque = null,
       grouped = false;

  /// Whether it is there. It comes and goes by itself when this changes.
  final bool open;

  /// Asks to close it, after a tap beside it, when a finger has pulled it away, after Escape or the system's back.
  final ValueChanged<bool>? onOpenChanged;

  /// The key of what it comes out of on the page: a [GlassButton] or a [GlassButtonGroup], or a [GlassSource] round a card, a picture or a
  /// row. It grows out of that and goes back to where that is by then. Where nothing with this key is in sight, and with a Mac's sizes, it comes
  /// and goes as without it.
  final Key? from;

  /// What it is made of.
  final GlassKind kind;

  /// Its outline. When null, its lower corners are rounder along the bottom of a screen, to follow those of that, and a card's are all alike.
  final GlassShape? shape;

  /// Light or dark glass; the platform's when null.
  final Brightness? brightness;

  /// How the glass answers a finger.
  final GlassTouch? touch;

  /// How far it stays away from the sides of the overlay.
  final double margin;

  /// The room it has in the middle of a screen that is wider. It is as wide as this, and lies at its lower end; a keyboard takes the room
  /// up into the middle of what it leaves. With a Mac's sizes ([GlassDevice]) it is itself in the middle, and no higher than this.
  final Size cardSize;

  /// What lies over the page under it. When null, a black that is stronger in the dark; under a card with a Mac's sizes ([GlassDevice]) a
  /// grey, which takes the colour out of the page too, as under a Mac's sheet.
  final Color? barrierColor;

  /// On a folding screen held like a book, the sheet stands in the half nearest to this point; null uses the half where reading starts, as
  /// Apple's does.
  ///
  /// Half open on a table, the sheet lies over the fold. Only where a hinge hides a strip of the screen does it stand in one half there too:
  /// the lower, or the upper while the keyboard is open.
  final Offset? anchorPoint;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// The heights it can rest at: up to 1 each is a share of the room above the safe area at the foot of the screen, as SwiftUI's
  /// `.fraction`, and from 40 it is that many points above it, as its `.height`; the safe area lies under them. An iPhone's `.medium` is
  /// about .56. It opens at [height], or at the lowest. A finger lets it go to the nearest, and a list on it takes it up to the highest before it scrolls.
  ///
  /// At the full room, 1, it is opaque and as wide as the screen, and reaches up to where a [GlassNavigationBar]'s buttons start, over the
  /// page's bar: under the status bar, as Apple's large sheet does, or [GlassNavigationBar.bareTop] down in a window that has none. One that all
  /// but reaches that, by itself or raised by a keyboard, is opaque and as wide too; a lower one is raised as it is, in glass. A card of
  /// one height is that share of [cardSize]'s height; one of several, a share of the screen's. When null it is as high as [content] wants to be.
  final List<double>? heights;

  /// The one of [heights] it is at. When it changes, the sheet goes there. When null the sheet keeps it itself.
  final double? height;

  /// Asks for another of [heights], after a finger has let the sheet go near that, or its grabber was pressed. An app that sets [height] sets
  /// it to this; if it doesn't, the sheet goes back. A keyboard that takes the sheet up for a while isn't told.
  final ValueChanged<double>? onHeightChanged;

  /// Up to which of [heights] the page keeps its light and answers: it can be scrolled and pressed beside the sheet, the keyboard and a
  /// screen reader reach it, and only a pull or the app closes the sheet, not a tap beside it. Above that height the page gets darker as the
  /// sheet comes up, and waits. When null it is dark under every height. A Mac's sheet is over a dark page always.
  final double? undimmedUpTo;

  /// Whether a tap beside it, a pull, Escape and the system's back ask to close it. When false only the app closes it: a pull gives a little
  /// and it goes back, and one of a single height has no grabber.
  ///
  /// With a Mac's sizes a click beside it does nothing, as on a Mac, unless this is given as true: put a button on it that closes it.
  final bool dismissible;
  final bool? _asked;

  /// Whether a grabber shows at its top: a button that takes it to its next height, from the highest back to the lowest, and closes one of
  /// a single height. With the keyboard Up and Down take it a height up or down, and a screen reader can make it larger or smaller. When
  /// null, one shows when it has more than one of [heights], as Apple's does.
  final bool? grabber;

  /// Whether it is opaque at every height, or glass at every one. When null it is as Apple's: opaque at the full height of the room, and in the
  /// middle of an iPad without [heights]; glass elsewhere.
  final bool? opaque;

  /// Whether what lies on it is an inset grouped list, [GlassListSection]s as a SwiftUI Form's: where it is opaque, it is then the grouped page colour under the cards rather than white, as Apple's sheet is under a Form.
  final bool grouped;

  /// How wide it is on a phone on its side, in the middle and from the top of the screen to its foot, as the sheet of iOS's colour picker. It
  /// covers the screen there when null.
  @internal
  final double? sideWidth;

  /// What lies on it. It is as wide as the sheet, which is as high as this wants to be, up to the room there is, and ends at an on-screen
  /// keyboard. Put a form or a longer list in a [GlassList], which scrolls there and goes on under the keyboard. While the sheet is open, a tap
  /// on an iPhone's status bar takes a list on it to its top, one with no controller of its own.
  final WidgetBuilder content;

  /// What is there before.
  final Widget child;

  @override
  State<GlassSheet> createState() => _GlassSheetState();
}

class _GlassSheetState extends State<GlassSheet>
    with TickerProviderStateMixin, StaysUnder {
  // ui_core's popover holds the keys, the focus and what a screen reader hears; the glass moves by itself. It closes once the glass has
  // gone, and the focus goes back as that starts.
  final _menu = MenuController();
  final _child = FocusNode(
    debugLabel: 'GlassSheet page',
    canRequestFocus: false,
    skipTraversal: true,
  );
  FocusNode? _back; // where the keyboard was in the page when it opened, or what a pointer pressed to open it
  bool _keyed = false; // whether a key opened it
  late final RawFocusShown _keysLast;
  // Where and when a pointer last went down on the page.
  Offset? _pressedAt;
  DateTime? _pressedWhen;
  SheetMotion? _under; // of the sheet that this one is opened from
  final _inside = FocusNode(
    debugLabel: 'GlassSheet content',
    skipTraversal: true,
  );
  late final _motion = SheetMotion(this)..addListener(_moved);
  // The list on it, where that has no controller of its own: the sheet's and not the page's, so that a tap on the status bar takes it alone to
  // its top.
  final _list = ScrollController(debugLabel: 'GlassSheet');
  TintRaise? _tint; // the tint under it greys while it is there
  late final GlassMotion _touched = GlassMotion(this, (size) {
    // Opaque when the finger takes it, it stays as it is until the answer has run out. Glass answers less as it turns opaque.
    if (_touched.idle) _solid = _motion.opaque == 1;
    return SheetTouchLaws(size, opaque: _covered = _solid ? 1 : _motion.opaque);
  });
  bool _solid = false;
  double _covered = 0;
  GlassChange? _change;
  GlassLook? _look;
  late bool _there = widget.open;
  double _way = 0, _grabbed = 0;
  // The keyboard's height a frame ago, and the most since it came; whether it has taken the sheet to its highest place.
  double _keys = 0, _keysMost = 0;
  bool _raised = false;

  // The keyboard's height as last seen, and whether it is that of something on the sheet: one that was there as it opened is the page's, and
  // goes. It is the sheet's once it comes up with the focus on it, or a field on it takes the focus.
  double _seen = 0;
  bool _typed = false;
  double _keysOf(BuildContext context) {
    if (!_typed) return 0;
    final under = sizeOver(context).height - _partOf(context).bottom;
    return math.max(insetsOver(context).bottom - under, 0);
  }

  // The part of the screen it stands in: on one that folds it may be a half. Over a hinge on a table the keyboard takes the lower one.
  Rect _partOf(BuildContext context) => sheetPart(
    sizeOver(context),
    foldsOver(context),
    toward:
        (_typed && insetsOver(context).bottom > 0
                ? AlignmentDirectional.topStart
                : AlignmentDirectional.bottomStart)
            .resolve(Directionality.of(context)),
    anchorPoint: widget.anchorPoint,
  );

  // The same in an overlay of this size: all of it where no fold divides the screen, whatever [MediaQuery] has for that.
  Rect _partIn(BuildContext context, Size room) {
    final all = Offset.zero & room, part = _partOf(context);
    return part.size == sizeOver(context) || !all.overlaps(part)
        ? all
        : part.intersect(all);
  }

  @override
  void initState() {
    super.initState();
    FocusManager.instance.addListener(_looked);
    _keysLast = hearKeys();
  }

  void _looked() {
    // Beside the sheet a field of the page took the keyboard over.
    if (_typed && _clearNow && _child.hasFocus) {
      if (!isField(FocusManager.instance.primaryFocus)) return;
      setState(() => _typed = false);
      return _keyboard(0, Moves.of(context) == Moves.none);
    }
    if (_typed || !_there || !_inside.hasFocus) return;
    if (!isField(FocusManager.instance.primaryFocus)) return;
    setState(() => _typed = true);
    _keyboard(_keysOf(context), Moves.of(context) == Moves.none, there: true);
  }

  bool _begun = false;

  // What it comes out of ([GlassSheet.from]), which is lent to it meanwhile, and what carries it there and back.
  Key? _foundBy;
  SourceBox? _source;
  Passage? _passage;

  @override
  BuildContext? get openPlace => widget.open ? _inside.context : null;

  // Closed under an alert, it gives the keyboard back once that has gone.
  @override
  void coveredChanged() {
    if (!covered && !widget.open) return _giveBack();
    if (covered && widget.open && ModalRoute.of(context)?.isActive == false) {
      _left();
    }
  }

  // The page under it has gone back to the one before: it goes too.
  void _left() => SchedulerBinding.instance.addPostFrameCallback((_) {
    if (!mounted) return;
    final still = Moves.of(context) == Moves.none;
    widget.onOpenChanged?.call(false);
    _motion.go(open: false, still: still);
  });

  // Once, to open if it is open from the start: not again as what it depends on changes (the safe area does, as a keyboard comes), which
  // would forget where the keyboard was in the page.
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // With a Mac's sizes its glass doesn't answer a mouse.
    _touched.watch(context);
    _under = context.getInheritedWidgetOfExactType<_Beneath>()?.motion;
    if (_under != null) {
      _motion.resized = () => _sinkUnder(still: true);
    }
    if (!_begun && widget.open) _go();
    _begun = true;
    final keys = insetsOver(context).bottom;
    if (keys > _seen && _inside.hasFocus) _typed = true;
    _seen = keys;
    _keyboard(_keysOf(context), Moves.of(context) == Moves.none);
  }

  @override
  void didUpdateWidget(GlassSheet old) {
    super.didUpdateWidget(old);
    if (widget.open != old.open) _go();
    if (widget.height != old.height) _toHeight();
  }

  // Where the app has it.
  void _toHeight() {
    final to = widget.height, now = _motion.height;
    if (to == null || now == null || to == now || !widget.open) return;
    _motion.restAtHeight(to, still: Moves.of(context) == Moves.none);
  }

  // A finger or its grabber has set off for another height, from [was]: the app hears it, and the sheet goes back if that doesn't take it over.
  void _changed(double? was) {
    final now = _motion.height;
    if (now == null || now == was) return;
    widget.onHeightChanged?.call(now);
    if (widget.height == null) return;
    SchedulerBinding.instance
      ..addPostFrameCallback((_) => mounted ? _toHeight() : null)
      ..ensureVisualUpdate();
  }

  // The heights it has: a Mac's sheet is as high as what lies on it, or has its one.
  List<double>? _heightsOn({required bool desk}) =>
      desk && (widget.heights?.length ?? 0) > 1 ? null : widget.heights;

  // Whether the page under it keeps its light and answers: as last built, and whether it does at the height it is at but for a keyboard.
  bool _clear = false;
  bool get _clearNow => _motion.clearFor(_motion.height);

  bool _checked() {
    assert(() {
      final heights = widget.heights;
      if (heights == null) return true;
      for (final h in heights) {
        if (h <= 0 || h > 1 && h < 40) {
          throw FlutterError(
            'GlassSheet.heights has $h, which is no share of the room (up to 1) and too small for points (from 40).',
          );
        }
      }
      for (final (name, one) in [
        ('height', widget.height),
        ('undimmedUpTo', widget.undimmedUpTo),
      ]) {
        if (one != null && !heights.contains(one)) {
          throw FlutterError(
            'GlassSheet.$name is $one, which is none of its heights: $heights.',
          );
        }
      }
      return true;
    }());
    return true;
  }

  void _go() {
    if (widget.open) {
      // A field's on-screen keyboard goes as the sheet comes, and comes back once it has gone, wherever on the page the field is.
      final now = FocusManager.instance.primaryFocus,
          typed = typesOnScreen(context, now);
      // One that a function brought up lies on a route of its own, with nothing of the page in it.
      _keyed =
          (_child.hasFocus || ModalRoute.of(context) is StayRoute) &&
          _keysLast.value &&
          !typed;
      _back = typed || _child.hasFocus ? now : _pressed();
      final desk = macSizesAt(context);
      if (_menu.isOpen) {
        // Back up while it went.
        _there = true;
      } else {
        // An overlay may not open while widgets are built: it opens in the next frame, while the glass still waits to set off.
        SchedulerBinding.instance.addPostFrameCallback((_) {
          if (!mounted || !widget.open) return;
          enter(
            _inside,
            may: () => mounted && widget.open && !routeOver,
            keyed: _keyed,
            desk: desk,
          );
          _menu.open();
          _source?.lent = true;
          setState(() => _there = true);
        });
      }
    } else {
      _tint?.drop();
      _tint = null;
      // Back to the page, once nothing in the sheet holds the keyboard any more.
      SchedulerBinding.instance.addPostFrameCallback((_) => _giveBack());
    }
    final moves = Moves.of(context);
    // Still on its way back into what it came out of, it comes out of that again.
    if (widget.open &&
        (_foundBy != widget.from || _motion.gone && !_motion.carried)) {
      _find();
    }
    _carry(moves);
    _motion.go(
      open: widget.open,
      // Out of a card or a button it is there at once where nothing may grow.
      still:
          moves == Moves.none ||
          _motion.carried && widget.open && moves == Moves.calm,
    );
  }

  // What it comes out of, as it opens.
  void _find() {
    _letGoOfSource();
    _passage?.dispose();
    _passage = null;
    _motion
      ..carried = false
      ..shrinks = false;
    final from = _foundBy = widget.from;
    if (from == null || macSizesAt(context)) return;
    final found = sourceOf(from, context);
    if (found == null) return;
    final (box: source, :bar, :over) = found;
    _source = source;
    // Apple's runs out of a button in a bar and out of the glass over a tab bar as a drop where it leaves some of the page to see, and else
    // is carried out of it.
    final Passage passage = (bar || over) && _leavesPage
        ? UnfoldMotion(this, sheet: true, wide: over)
        : ZoomMotion(
            this,
            corner: source.shape.resolve(source.size),
            sheet: true,
            out: bar
                ? ZoomFrom.bar
                : over
                ? ZoomFrom.over
                : source is GlassSourceBox
                ? ZoomFrom.button
                : ZoomFrom.card,
          );
    _passage = passage..addListener(_moved);
    _motion.carried = true;
  }

  // Whether it opens as a card or below the full height.
  bool get _leavesPage {
    // Not the element's own size, which can't be read while widgets are built.
    final room = (overlayOver(context).context.findRenderObject()! as RenderBox)
            .size,
        wide = _partIn(context, room).width;
    if (wide > widget.cardSize.width + 2 * widget.margin) return true;
    final covers = onItsSide(room),
        lowest = widget.heights?.reduce(math.min) ?? 0;
    return !covers && (widget.height ?? lowest) != 1;
  }

  void _letGoOfSource() {
    _source?.lent = false;
    _source = null;
  }

  // Out of it, or back into it: where that lies now, as the page may have changed under the sheet. With nothing left to go back into, it
  // closes as one without [GlassSheet.from].
  void _carry(Moves moves) {
    final passage = _passage;
    if (passage == null) return;
    if (widget.open) {
      if (!_motion.carried) return;
      _motion.shrinks = moves == Moves.all;
      final source = _source;
      // While the overlay is still to open, nothing draws it yet in place of the page.
      if (_menu.isOpen) source?.lent = true;
      if (passage is UnfoldMotion) passage.sourceSize = source?.size;
      return passage.unfold(
        source == null ? passage.rect : placeOf(source, context),
        // There at once where nothing may grow.
        moves == Moves.all ? moves : Moves.none,
      );
    }
    final now = sourceOf(widget.from!, context)?.box;
    if (now != _source) {
      _letGoOfSource();
      // A drop can't run into a card.
      if (now is GlassSourceBox || passage is ZoomMotion) {
        _source = now?..lent = true;
      }
    }
    if (_motion.pulled > 0 && (_source != null || _motion.carried)) {
      passage.letGo();
    }
    if (_source case final source?) {
      _motion.carried = true;
      if (moves == Moves.calm) {
        if (passage is ZoomMotion) source.lent = false;
        return passage.vanish(moves);
      }
      if (passage is UnfoldMotion) passage.sourceSize = source.size;
      return passage.fold(moves, to: placeOf(source, context));
    }
    // On its way out of what is no more; from its place it goes down as it is.
    if (_motion.carried) {
      passage.vanish(moves);
    } else if (_motion.pulled == 0) {
      _motion.shrinks = false;
    }
  }

  void _moved() {
    if (_motion.clear != _clear) setState(() => _clear = _motion.clear);
    _greys();
    _sinkUnder();
    if (!_touched.idle && !_solid && _covered != _motion.opaque) {
      _touched.renew();
    }
    if (!_motion.carried || _motion.pulled > 0) {
      _touched.carried = Offset(
        0,
        _motion.below + _motion.sunk - _motion.grown - _grabbed,
      );
    }
    if (_passage case final passage? when _motion.carried) {
      if (widget.open) {
        if (passage.resting && _motion.settled) _motion.carried = false;
      } else if (passage.gone) {
        _motion
          ..carried = false
          ..go(open: false, still: true);
      } else {
        return;
      }
    }
    if (widget.open || !_motion.gone || !_there) return;
    _letGoOfSource();
    _keys = _keysMost = 0;
    _raised = _typed = false;
    _motion.raise(0);
    setState(() => _there = _clear = false);
    SchedulerBinding.instance.addPostFrameCallback(
      (_) => mounted && !widget.open && _menu.isOpen ? shut(_menu) : null,
    );
  }

  // The sheet it was opened from goes behind it, but for what a keyboard does to it.
  void _sinkUnder({bool? still}) {
    final under = _under;
    if (under == null || widget.open && (_motion.rests == null || _keys > 0)) {
      return;
    }
    // That one is built and laid out already.
    if (SchedulerBinding.instance.schedulerPhase ==
        SchedulerPhase.persistentCallbacks) {
      return scheduleMicrotask(() => mounted ? _sinkUnder(still: still) : null);
    }
    under.sink(
      _motion.rests,
      after: _motion.since,
      still: still ?? Moves.of(context) == Moves.none,
    );
  }

  // The tint under it greys the frame it sets off, and a sidebar's once it has come to rest; it comes back as it starts to go.
  void _greys() {
    if (!widget.open || _motion.gone || _motion.clear) {
      _tint?.drop();
      _tint = null;
      return;
    }
    if (!_motion.out) {
      _tint ??= TintDimScope.maybeOf(context)?.raise();
    }
    if (_motion.settled) _tint?.rest();
  }

  // The keyboard back where it was on the page, or on what opened the sheet; on the web, once the page's part of the tree is still.
  void _giveBack() {
    final back = _back;
    if (!mounted || widget.open || back == null || back.context == null) return;
    if (routeOver) return;
    if (kIsWeb && SemanticsBinding.instance.semanticsEnabled) {
      return settleFocus(
        node: back,
        busy: () => _there || _menu.isOpen,
        alive: () => mounted && !widget.open,
      );
    }
    // Beside a sheet that leaves the page in reach the keyboard may be in it already.
    if (_child.hasFocus) return;
    back.requestFocus();
    FocusManager.instance.applyFocusChangesIfNeeded();
  }

  // What a pointer pressed on the page just now, when the sheet opens with the keyboard nowhere in the page: the smallest part under the
  // press that takes the focus. The keyboard goes back to it when the sheet closes, as a browser's dialog gives it back to what opened it,
  // so that Tab goes on from there; it shows no ring until a key is pressed.
  FocusNode? _pressed() {
    final at = _pressedAt, when = _pressedWhen;
    if (at == null ||
        when == null ||
        DateTime.now().difference(when) > const Duration(seconds: 2)) {
      return null;
    }
    FocusNode? pressed;
    for (final node in _child.traversalDescendants) {
      final r = node.rect;
      if (r.contains(at) &&
          (pressed == null ||
              r.width * r.height < pressed.rect.width * pressed.rect.height)) {
        pressed = node;
      }
    }
    return pressed;
  }

  @override
  void dispose() {
    FocusManager.instance.removeListener(_looked);
    _keysLast.dispose();
    _tint?.drop();
    // Once the tree is still: the sheet under it comes back up.
    if (_under case final under?) {
      scheduleMicrotask(() => under.sink(null, after: 0, still: false));
    }
    _source?.lent = false;
    _passage?.dispose();
    _list.dispose();
    _inside.dispose();
    _child.dispose();
    _motion.dispose();
    _touched.dispose();
    _change?.dispose();
    super.dispose();
  }

  // Over a list on it the sheet waits as long as the list does, so that the list, nearer the finger, wins the tie and keeps the finger: a
  // quick first step of 28 points went past the sheet's own 10 and took it down over a list that was scrolled. A list is anything
  // on it that scrolls up and down, a ListView or a SingleChildScrollView.
  VerticalDragGestureRecognizer? _drag;
  bool _overList = false;

  // A Mac's sheet stays under the mouse and under two fingers on the trackpad, and so it does under them on a list on it; a finger on a screen
  // moves it there too.
  static const _fingers = {
    PointerDeviceKind.touch,
    PointerDeviceKind.stylus,
    PointerDeviceKind.invertedStylus,
  };
  bool _byFinger = true;
  final _content = GlobalKey();

  void _down(PointerDownEvent e) {
    _byFinger = _fingers.contains(e.kind);
    _hand._drawn = _motion.drawn;
    final hits = HitTestResult();
    WidgetsBinding.instance.hitTestInView(hits, e.position, e.viewId);
    final hit = {for (final h in hits.path) h.target};
    var over = false;
    void visit(Element element) {
      if (over) return;
      if (element case StatefulElement(state: final ScrollableState list)
          when axisDirectionToAxis(list.axisDirection) == Axis.vertical &&
              hit.contains(element.findRenderObject())) {
        over = true;
        return;
      }
      element.visitChildren(visit);
    }

    _content.currentContext?.visitChildElements(visit);
    _overList = over;
    _drag?.gestureSettings = DeviceGestureSettings(
      touchSlop: _overList ? kTouchSlop : 10,
    );
  }

  late final _gestures = <Type, GestureRecognizerFactory>{
    VerticalDragGestureRecognizer:
        GestureRecognizerFactoryWithHandlers<VerticalDragGestureRecognizer>(
          VerticalDragGestureRecognizer.new,
          (r) => (_drag = r)
            ..supportedDevices = macSizesAt(context) ? _fingers : null
            ..onlyAcceptDragOnThreshold =
                true // also when nothing else listens
            ..gestureSettings = DeviceGestureSettings(
              touchSlop: _overList ? kTouchSlop : 10,
            )
            ..onStart = ((_) => _take())
            ..onUpdate = ((e) => _motion.drag(_way += e.delta.dy))
            ..onEnd = ((e) => _letGo(e.primaryVelocity ?? 0))
            ..onCancel = (() => _letGo(0)),
        ),
  };

  // Whether a finger moves it.
  bool get _pulls => widget.onOpenChanged != null || !widget.dismissible;

  // A finger takes hold of it.
  void _take() {
    _way = 0;
    _grabbed = _motion.below + _motion.sunk - _motion.grown;
    _motion.grab();
  }

  void _letGo(double speed) {
    final was = _motion.height;
    if (_motion.letGo(speed)) return widget.onOpenChanged?.call(false);
    _changed(was);
  }

  // Asked for by a tap beside it, a key or the system.
  void _dismiss() {
    if (!widget.dismissible) return;
    widget.onOpenChanged?.call(false);
  }

  // Whether a tap beside it closes it. A Mac's stays, unless the app has asked for it.
  bool _closesBeside(BuildContext context) =>
      widget.dismissible && (!macSizesAt(context) || widget._asked == true);

  void _leave() {
    _motion.dismiss();
    _dismiss();
  }

  // A keyboard raises a sheet, and takes one of several heights to its highest as it comes, and back as it goes: from the frame it is lower
  // (Apple's sets off with the keyboard, both ways).
  // One that is [there] already as it becomes the sheet's own finds it where it is.
  void _keyboard(double keys, bool still, {bool there = false}) {
    final was = _keys;
    _keys = keys;
    final several = (_heightsOn(desk: macSizesAt(context))?.length ?? 0) > 1;
    if (!_raised && keys > was) {
      _raised = true;
      _keysMost = keys;
      // How high it will be is not told; a phone's is about this much of the screen, and a little more or less is a few milliseconds.
      final most = MediaQuery.sizeOf(context).height * .38,
          share = still ? 1.0 : keys / most;
      _motion.raise(keys, likely: most, share: share);
      if (several) {
        _motion.keyboard(up: true, share: there ? 0 : share, still: still);
      }
    } else if (_raised) {
      _keysMost = math.max(_keysMost, keys);
      if (keys >= _keysMost * .98) return _motion.raise(keys);
      _raised = false;
      _motion.raise(0);
      if (several) {
        _motion.keyboard(up: false, share: 1 - keys / _keysMost, still: still);
      }
    }
  }

  late final _hand = _Hand(this);

  // The content and, with [heights], a grabber over its top; the keyboard reaches the grabber after the content (with Full Keyboard Access,
  // Apple's sheet puts the keyboard on its content first).
  // Where it isn't [shown] the content keeps its place among the widgets, so that a phone can be turned on its side and back.
  Widget _withGrabber(
    List<double>? heights,
    bool dark,
    Widget content, {
    required bool shown,
  }) {
    content = ReturnPresses(
      name: widget.semanticLabel,
      child: PageOrder(child: content),
    );
    Widget named(Widget sheet) =>
        OpenedPage(name: widget.semanticLabel, holds: !_clear, child: sheet);
    if (heights == null) return named(content);
    final sheet = FocusTraversalGroup(
      policy: OrderedTraversalPolicy(requestFocusCallback: rawFocusInView),
      child: Stack(
        fit: StackFit.passthrough,
        children: [
          FocusTraversalOrder(
            order: const NumericFocusOrder(0),
            child: content,
          ),
          if (shown)
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              child: FocusTraversalOrder(
                order: const NumericFocusOrder(1),
                child: Center(
                  child: _Grabber(
                    motion: _motion,
                    heights: heights,
                    dark: dark,
                    still: Moves.of(context) == Moves.none,
                    onClose: () => widget.open ? _dismiss() : null,
                    onChanged: _changed,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
    return named(sheet);
  }

  // Along the bottom of a screen its lower corners follow those of the screen, the more as it comes out to them, and are square once it
  // meets them (square from a quarter of a point).
  GlassShape _foot() {
    final out = widget.margin * (1 - _motion.wide);
    return GlassShape.rounded(
      37,
      bottom: out < .25 ? 0 : 52.5 + widget.margin - out,
    );
  }

  // What it is laid out by while it isn't at its place.
  Passage? get _carrier =>
      _motion.carried || _motion.pulled > 0 ? _passage : null;

  // Its outline now, which is [rests] in its place. While it runs into the glass it goes back into, it has one radius.
  GlassShape _shapeNow(GlassShape rests) {
    final passage = _carrier;
    if (passage == null) return rests;
    if (!_motion.carried) {
      final k = passage.pulledScale, bottom = rests.bottom;
      return GlassShape.rounded(
        (rests.radius ?? double.infinity) * k,
        bottom: bottom == null ? null : bottom * k,
      );
    }
    final apart = passage is! UnfoldMotion || !passage.sourceThere,
        k = passage.pulledScale,
        top = passage.radius((rests.radius ?? double.infinity) * k),
        bottom = rests.bottom;
    if (!apart || bottom == null) return GlassShape.rounded(top);
    // One that lies on the foot of the screen, square there, is as round below as above until it comes to it.
    final short = passage.goal.bottom - passage.free.bottom;
    return GlassShape.rounded(
      top,
      bottom: bottom == 0
          ? top * (short / 8).clamp(0.0, 1.0)
          : passage.radius(bottom * k),
    );
  }

  // How much there is of what lies on it.
  double get _thereNow => _carrier?.carriedShare ?? 1;

  // What lies on it, on its [ground], on its way out of what asked for it and back too.
  Widget _carried(Widget words, CustomPainter ground) {
    if (_passage == null) return words;
    final passage = _carrier,
        carried = CarriedWords(
          key: const ValueKey('words'),
          passage: passage,
          ground: ground,
          // Glass that lies on it stays as it is while its own turns into a bar's.
          child: GlassFromBar(share: 1, child: words),
        ),
        card = switch ((passage, _source)) {
          (final ZoomMotion m, final source?) when !m.fades && m.card > 0 =>
            Positioned(
              left: 0,
              top: 0,
              child: IgnorePointer(
                child: ExcludeSemantics(
                  child: ZoomCard(motion: m, source: source),
                ),
              ),
            ),
          _ => null,
        },
        over = passage is ZoomMotion && passage.over;
    return Stack(
      fit: StackFit.passthrough,
      clipBehavior: Clip.none,
      children: [if (!over) ?card, carried, if (over) ?card],
    );
  }

  // With the glass it comes out of, into which it runs.
  Widget _poured(GlassLook look, Widget sheet) => switch (_passage) {
    final UnfoldMotion m => UnfoldPool(
      motion: m,
      source: switch (_source) {
        final GlassSourceBox glass => glass,
        _ => null,
      },
      look: look,
      child: sheet,
    ),
    _ => sheet,
  };

  @override
  Widget build(BuildContext context) => StaysOpen(
    // A node of the page's own: within [StaysOpen]'s a screen reader finds the sheet only as long as it hides the page.
    child: Semantics(
      container: widget.undimmedUpTo != null,
      child: _sheet(context),
    ),
  );

  Widget _sheet(BuildContext context) {
    assert(_checked());
    // Over a page that has been made darker, regular glass is a little closer to that page.
    // A sheet is a large pane (see GlassPanel).
    // A clear one is regular glass where clear glass would be dark on a light page: what lies on it is drawn for a light one, and at its full
    // height it is white.
    final look = lookOf(
          context,
          widget.kind == GlassKind.regular ||
                  clearTurnsDark(context, widget.kind)
              ? GlassKind.sheet
              : widget.kind,
          widget.brightness,
          null,
          1,
        ),
        before = _look;
    _look = look;
    if (before != null && before != look) {
      (_change ??= GlassChange(
        this,
      )).go(before, look, still: Moves.of(context) == Moves.none);
    }
    // Over another sheet Apple's shade is lighter than over the page: white to 224, not 204, and in the dark to 182, not 133.
    final over = Presented.of(context),
        page = look.dark ? .48 : .2,
        dim = !over
            ? page
            : look.dark
            ? .286
            : .12,
        shade = widget.barrierColor ?? Color.fromRGBO(0, 0, 0, dim),
        greys = widget.barrierColor ?? (look.dark ? _greyDark : _greyLight);
    // The sheet keeps to the screen's foot, under the safe area and a keyboard, as it did before: the popover's room is the whole overlay.
    // How it meets a keyboard is its own.
    final outer = RawPopoverPadding.of(context),
        safe = paddingOver(context),
        keys = insetsOver(context).bottom;
    return RawPopoverPadding(
      padding: EdgeInsets.fromLTRB(
        -safe.left,
        -safe.top,
        -safe.right,
        -math.max(safe.bottom, keys),
      ),
      child: RawPopover(
        controller: _menu,
        useRootOverlay: goesOver(context),
        trigger: RawPopoverTrigger.manual,
        motion: RawMotion.none,
        blockSemantics: !_clear,
        // Android's back closes what lies over the page first; elsewhere the page has its own way back beside the sheet.
        holdsBack:
            !_clear ||
            widget.dismissible &&
                defaultTargetPlatform == TargetPlatform.android,
        loopsFocus: !_clear,
        placement: const RawPopoverPlacement(
          matchAnchorWidth: false,
          margin: 0,
          flip: false,
        ),
        positionDelegate: (context) => context.bounds.topLeft,
        // Escape, the system's back: the app decides.
        onOpenChangeRequested: (request) {
          // A press on a page that answers is the page's.
          if (_clear && request.reason == RawOpenChangeReason.outsidePress) {
            return false;
          }
          if (request.open != widget.open &&
              (request.open || widget.dismissible)) {
            widget.onOpenChanged?.call(request.open);
          }
          return false;
        },
        // Closed by the popover itself: the glass is gone with it.
        onOpenChanged: (on) {
          if (on) return;
          if (widget.open) widget.onOpenChanged?.call(false);
          if (_there) {
            _letGoOfSource();
            _motion
              ..carried = false
              ..go(open: false, still: true);
            _passage?.fold(Moves.none);
            setState(() => _there = _clear = false);
          }
        },
        overlayBuilder: (context, _) => !_there
            ? const SizedBox.shrink()
            : IgnorePointer(
                ignoring: !widget.open,
                child: LeaveTold(
                  onLeave: _clear || !_closesBeside(context) ? null : _leave,
                  child: Stack(
                    children: [
                      Positioned.fill(
                        child: IgnorePointer(
                          ignoring: _clear,
                          child: GestureDetector(
                            behavior: HitTestBehavior.opaque,
                            onTap: () {
                              if (_closesBeside(context)) _leave();
                            },
                            excludeFromSemantics: true,
                            child: CustomPaint(
                              painter: _Shade(
                                _motion,
                                shade,
                                greys,
                                under: widget.barrierColor == null
                                    ? _under
                                    : null,
                                page: page,
                              ),
                            ),
                          ),
                        ),
                      ),
                      Positioned.fill(
                        child: LayoutBuilder(
                          builder: (context, room) {
                            // On a phone on its side Apple's covers the screen, whatever heights it has: a page of its own, with no
                            // grabber and no corners.
                            final all = Offset.zero & room.biggest,
                                part = _partIn(context, room.biggest),
                                desk = macSizesAt(context),
                                cover = !desk && onItsSide(room.biggest),
                                    // As wide as that, where it doesn't cover all of it.
                                    side =
                                    cover &&
                                        (widget.sideWidth ?? double.infinity) <
                                            part.width
                                    ? widget.sideWidth
                                    : null,
                                whole = cover && side == null,
                                heights = cover
                                    ? const [1.0]
                                    : _heightsOn(desk: desk),
                                margin = cover ? 0.0 : widget.margin,
                                card =
                                    !cover &&
                                    part.width >
                                        widget.cardSize.width + 2 * margin;
                            // Along the bottom a keyboard is the screen's lower end: the sheet runs on under it and its content ends at the
                            // keyboard. It is as much higher as the keyboard is high, one of several heights at its highest. A card of several
                            // goes to its highest, standing on the safe area; one of a single height keeps its room above the keyboard.
                            final keys = _keysOf(context),
                                several = (heights?.length ?? 0) > 1;
                            final grabber =
                                    (widget.grabber ??
                                        (_heightsOn(desk: desk)?.length ?? 0) >
                                            1) &&
                                    (widget.dismissible ||
                                        (_heightsOn(desk: desk)?.length ?? 0) >
                                            1),
                                foot = math.max(
                                  footOver(context) -
                                      (all.height - part.bottom),
                                  margin,
                                );
                            final lift = cover
                                ? keys
                                : card
                                ? (several ? math.max(keys - foot, 0.0) : 0.0)
                                : math.max(keys - margin, 0.0);
                            _motion
                              // One without heights is opaque on an iPad's card.
                              ..solid =
                                  widget.opaque ??
                                  (card && !desk && heights == null
                                      ? true
                                      : null)
                              ..across = side ?? part.width
                              ..aside = card || cover || desk ? 0 : margin
                              ..sinks = !cover && !desk
                              ..veil = widget.barrierColor == null
                                  ? shade
                                  : null
                              ..goes = widget.dismissible
                              ..start = cover || desk ? null : widget.height
                              ..clearUpTo = cover || desk
                                  ? null
                                  : widget.undimmedUpTo
                              ..above = card && desk
                                  ? (Moves.of(context) == Moves.all
                                        ? _comesFrom
                                        : 0)
                                  : null;
                            if (card &&
                                !several &&
                                (heights?.single ?? 0) >= 1) {
                              _motion.fillsAtOnce();
                            }
                            return _poured(
                              look,
                              _Place(
                                motion: _motion,
                                part: part,
                                under: _under,
                                passage: _passage,
                                heights: heights,
                                margin: margin,
                                card: card ? widget.cardSize : null,
                                side: side,
                                top: cover
                                    ? 0
                                    : math.max(safe.top - part.top, 0),
                                // Under a hinge there is no bar.
                                reach: cover
                                    ? 0
                                    : part.top > 0
                                    ? margin
                                    : GlassNavigationBar.topOf(context),
                                below: card ? keys : 0.0,
                                foot: foot,
                                still: Moves.of(context) == Moves.none,
                                centred: desk,
                                lift: card ? 0.0 : keys,
                                child: RawGestureDetector(
                                  behavior: HitTestBehavior.opaque,
                                  excludeFromSemantics: true,
                                  gestures: _pulls ? _gestures : const {},
                                  child: CustomPaint(
                                    foregroundPainter: _Veil(_motion),
                                    child: ListenableBuilder(
                                      listenable: Listenable.merge([
                                        _motion,
                                        _passage,
                                      ]),
                                      builder: (context, child) {
                                        final rests = whole
                                                ? const GlassShape.rounded(0)
                                                : side != null
                                                ? const GlassShape.rounded(
                                                    37,
                                                    bottom: 0,
                                                  )
                                                : alone(widget.shape) ??
                                                      (card
                                                          ? const GlassShape.rounded(
                                                              32,
                                                            )
                                                          : _foot()),
                                            shape = _shapeNow(rests),
                                            passage = _motion.carried
                                                ? _passage
                                                : null,
                                            dpr = MediaQuery.devicePixelRatioOf(
                                              context,
                                            );
                                        _motion.shape = shape;
                                        // One in the middle of the screen, a page beside it, is a card too.
                                        final apart = card || side != null,
                                            ground = _Opaque(
                                              _motion,
                                              shape,
                                              look.dark,
                                              card: apart,
                                              grouped: widget.grouped,
                                            );
                                        final pane = GlassPane(
                                          look: look,
                                          shape: shape,
                                          dpr: dpr,
                                          touch: passage != null
                                              ? null
                                              : Moves.of(context)
                                                    .touch(widget.touch),
                                          motion: _touched,
                                          change: _change,
                                          drop:
                                              passage is UnfoldMotion &&
                                                  passage.moving
                                              ? passage.drop(dark: look.dark)
                                              : null,
                                          share: switch (passage) {
                                            final UnfoldMotion m => m.share,
                                            // A card is whole on glass that comes in with what lies on it; a button is of glass itself.
                                            ZoomMotion(
                                              :final fades,
                                              :final page,
                                            ) =>
                                              (
                                                glass:
                                                    !fades &&
                                                        _source
                                                            is GlassSourceBox
                                                    ? 1.0
                                                    : page,
                                                words: fades ? page : 1.0,
                                              ),
                                            // An opaque card on an iPad has no rim and no shadow of glass: they go as the last of the glass does.
                                            _ when apart && !desk => (
                                              glass: ((1 - _motion.opaque) * 10)
                                                  .clamp(0.0, 1.0),
                                              words: 1.0,
                                            ),
                                            _ => null,
                                          },
                                          child: CustomPaint(
                                            painter: passage == null
                                                ? ground
                                                : null,
                                            // What lies on it ends at its outline, as a list that runs past the foot of Apple's sheet ends in its round
                                            // corners.
                                            child: GlassWords(
                                              brightness: look.dark
                                                  ? Brightness.dark
                                                  : Brightness.light,
                                              panel: look.thin > 0,
                                              child: ShapeCut(
                                                shape: shape,
                                                child: _carried(
                                                  ShapeHolder(
                                                    shape: rests,
                                                    child: Ground.glass(
                                                      child: child!,
                                                    ),
                                                  ),
                                                  ground,
                                                ),
                                              ),
                                            ),
                                          ),
                                        );
                                        return apart
                                            ? CustomPaint(
                                                painter: _Lifted(
                                                  _motion,
                                                  shape,
                                                  there: _thereNow,
                                                  desk: desk,
                                                ),
                                                child: pane,
                                              )
                                            : pane;
                                      },
                                      child: _Drawn(
                                        motion: _motion,
                                        // Going, nothing in it takes the focus.
                                        child: ExcludeFocus(
                                          excluding: !widget.open,
                                          // What opens on it keeps its room as it was.
                                          child: RawPopoverPadding(
                                            padding: outer,
                                            // A list on it hands the finger over to the sheet at its top.
                                            child: ScrollConfiguration(
                                              behavior: HandOver(
                                                ScrollConfiguration.of(context),
                                                _hand,
                                              ),
                                              child: NotificationListener<ScrollStartNotification>(
                                                key: _content,
                                                onNotification: (n) {
                                                  if (n.dragDetails != null &&
                                                      n.metrics.axis ==
                                                          Axis.vertical) {
                                                    _hand.fromTop =
                                                        n.metrics.pixels <=
                                                        n
                                                                .metrics
                                                                .minScrollExtent +
                                                            .5;
                                                  }
                                                  return false;
                                                },
                                                child: Listener(
                                                  onPointerDown: _down,
                                                  onPointerPanZoomStart: (_) =>
                                                      _byFinger = false,
                                                  child: Focus(
                                                    focusNode: _inside,
                                                    includeSemantics: false,
                                                    child: _withGrabber(
                                                      grabber
                                                          ? _heightsOn(
                                                                  desk: desk,
                                                                ) ??
                                                                const []
                                                          : null,
                                                      shown: !cover,
                                                      look.dark,
                                                      RepaintBoundary(
                                                        // Come out to the foot of the screen, its content still ends at the keyboard.
                                                        child: ListenableBuilder(
                                                          listenable: _motion,
                                                          builder: (context, child) => _Above(
                                                            least:
                                                                (_motion.sunk >
                                                                        0
                                                                    ? _motion
                                                                          .stood
                                                                    : several &&
                                                                          lift >
                                                                              0
                                                                    ? math.min(
                                                                        _motion
                                                                            .low,
                                                                        _motion.most -
                                                                            (card || _motion.full
                                                                                ? lift
                                                                                : 0),
                                                                      )
                                                                    : 0) /
                                                                _motion.drawn,
                                                            padding: EdgeInsets.only(
                                                              bottom: lift == 0
                                                                  ? 0
                                                                  : (lift +
                                                                            (card
                                                                                ? 0
                                                                                : margin * _motion.wide)) /
                                                                        _motion.drawn,
                                                            ),
                                                            child: child,
                                                          ),
                                                          child: MediaQuery(
                                                            data:
                                                                screenOver(
                                                                  context,
                                                                  part:
                                                                      part ==
                                                                          all
                                                                      ? null
                                                                      : part,
                                                                ).removeViewInsets(
                                                                  removeBottom:
                                                                      true,
                                                                ),
                                                            // Raised, as all that lies on Apple's sheets is: its cards a step lighter in the dark.
                                                            child: OnSheet(
                                                              ground: _motion
                                                                  .groundNote,
                                                              grouped: widget
                                                                  .grouped,
                                                              child: _Beneath(
                                                                motion: _motion,
                                                                child: Presented(
                                                                  child: SafeArea(
                                                                    left: whole,
                                                                    right:
                                                                        whole,
                                                                    top: false,
                                                                    bottom:
                                                                        false,
                                                                    minimum: EdgeInsets.only(
                                                                      top: whole
                                                                          ? _coverTop
                                                                          : 0,
                                                                    ),
                                                                    child: PrimaryScrollController(
                                                                      controller:
                                                                          _list,
                                                                      child: Builder(
                                                                        builder:
                                                                            widget.content,
                                                                      ),
                                                                    ),
                                                                  ),
                                                                ),
                                                              ),
                                                            ),
                                                          ),
                                                        ),
                                                      ),
                                                    ),
                                                  ),
                                                ),
                                              ),
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                      if (!_clear) StatusBarTop(controller: _list),
                    ],
                  ),
                ),
              ),
        anchorBuilder: (context, _) => Listener(
          onPointerDown: (e) {
            _pressedAt = e.position;
            _pressedWhen = DateTime.now();
          },
          child: Focus(
            focusNode: _child,
            includeSemantics: false,
            // What opens over the page keeps its room as it was.
            child: RawPopoverPadding(
              padding: outer,
              child: Opener(opened: _motion.opened, child: widget.child),
            ),
          ),
        ),
      ),
    );
  }
}

// Where a sheet opened from another finds that.
class _Beneath extends InheritedWidget {
  const _Beneath({required this.motion, required super.child});

  final SheetMotion motion;

  @override
  bool updateShouldNotify(_Beneath old) => false;
}

// The sheet's side of a list on it: while the list's finger moves the sheet.
class _Hand extends ListHand {
  _Hand(this._sheet);
  final _GlassSheetState _sheet;

  // How large what lies on the sheet was drawn as the finger came down: until it leaves, it goes in points of that size.
  double _drawn = 1;

  @override
  double get down => _sheet._motion.below / _drawn;

  @override
  bool get free =>
      _sheet._pulls &&
      _sheet.widget.open &&
      (_sheet._byFinger || !macSizesAt(_sheet.context));

  @override
  bool get onSheet => true;

  @override
  void take() => _sheet._take();

  @override
  void pull(double way) => _sheet._motion.drag(_sheet._way += way * _drawn);

  @override
  void letGo(double speed) => _sheet._letGo(speed * _drawn);
}

// Another sheet over one darkens that, though not the page beside them, as Apple's does. One at its full height is the page to the other: that
// one's own shade lies on it.
class _Veil extends CustomPainter {
  _Veil(this.motion) : super(repaint: motion.cover);

  final SheetMotion motion;

  @override
  void paint(Canvas canvas, Size size) {
    final over = motion.sinks && !motion.large ? motion.cover.by : null,
        veil = over?.veil;
    if (over == null || veil == null || over.shaded == 0) return;
    canvas.drawPath(
      motion.shape.path(Offset.zero & size),
      Paint()..color = veil.withValues(alpha: veil.a * over.shaded),
    );
  }

  @override
  bool shouldRepaint(_Veil old) => old.motion != motion;
}

class _Shade extends CustomPainter {
  _Shade(
    this.motion,
    this.rising,
    this.standing, {
    required this.under,
    required this.page,
  }) : super(repaint: Listenable.merge([motion, ?under]));

  final SheetMotion motion;
  // Under a sheet that rises, and under one that fades in where it stands.
  final Color rising, standing;

  // The sheet it was opened from, and how dark a page gets under one. Over one that isn't at its full height the page gets no darker than
  // under one alone: this adds what that one leaves out.
  final SheetMotion? under;
  final double page;

  @override
  void paint(Canvas canvas, Size size) {
    final under = this.under;
    var colour = motion.stands ? standing : rising, share = motion.shaded;
    if (under != null && motion.sinks && !under.large) {
      final there = under.shaded,
          both = math.max(there, math.min(share, under.share));
      share = page * (both - there) / (1 - page * there);
      colour = colour.withValues(alpha: 1);
    }
    canvas.drawRect(
      Offset.zero & size,
      Paint()..color = colour.withValues(alpha: colour.a * share),
    );
  }

  @override
  bool shouldRepaint(_Shade old) =>
      old.rising != rising ||
      old.standing != standing ||
      old.motion != motion ||
      old.under != under ||
      old.page != page;
}

// A sheet at the full height of the room is opaque over its glass and under what lies on it (white, and 28, 28, 30 in the dark; under a Form,
// the grouped page's 242, 242, 247, and 28, 28, 30 in the dark; a card, 243, 244, 242, and 20, 25, 18 in the dark, over every page, but
// under a Form the same grouped colours).
class _Opaque extends CustomPainter {
  _Opaque(
    this.motion,
    this.shape,
    this.dark, {
    required this.card,
    required this.grouped,
  }) : solid = motion.solid,
       super(repaint: motion);

  final SheetMotion motion;
  final GlassShape shape;
  final bool dark, card, grouped;
  final bool? solid;

  @override
  void paint(Canvas canvas, Size size) {
    final share = motion.opaque;
    final color = card
        ? (dark ? const Color(0xFF141912) : const Color(0xFFF3F4F2))
        : (dark ? const Color(0xFF1C1C1E) : const Color(0xFFFFFFFF));
    final path = shape.path(Offset.zero & size);
    if (share > 0) {
      canvas.drawPath(path, Paint()..color = color.withValues(alpha: share));
    }
    // Over it, under a grouped list, the grouped page's colour.
    final ground = grouped ? motion.grounded : 0.0;
    if (ground > 0) {
      canvas.drawPath(
        path,
        Paint()
          ..color = (dark ? const Color(0xFF1C1C1E) : const Color(0xFFF2F2F7))
              .withValues(alpha: ground),
      );
    }
  }

  @override
  bool shouldRepaint(_Opaque old) =>
      old.shape != shape ||
      old.dark != dark ||
      old.card != card ||
      old.grouped != grouped ||
      old.solid != solid ||
      old.motion != motion;
}

// An opaque card casts a wide shadow all round and outside it only, not offset: on an iPad 7 % black at its edge, half that 45 points out and
// nothing past 120. On a Mac it is darker, and stands beside what its glass casts.
class _Lifted extends CustomPainter {
  _Lifted(this.motion, this.shape, {required this.there, required this.desk})
    : solid = motion.solid,
      super(repaint: motion);

  final bool desk;
  final bool? solid;
  double get _spread => desk ? 57 : 42;
  double get _blur => desk ? 29 : 34;

  final SheetMotion motion;
  final GlassShape shape;
  final double there; // how much there is of what lies on it

  @override
  void paint(Canvas canvas, Size size) {
    final share = motion.opaque * there;
    if (share <= 0) return;
    final rect = Offset.zero & size, wide = rect.inflate(_spread);
    LayerCut.outside(
      canvas,
      rect.inflate(_spread + 4 * _blur),
      shape.path(rect),
      // As a rounded box, for whose blur the renderer has a shader of its own: another outline it blurs in passes, anew in every frame. In a
      // blur this wide no one tells the corners apart.
      () => canvas.drawRRect(
        shape.cornersOn(wide.size).toRRect(wide).scaleRadii(),
        Paint()
          ..color = Color.fromRGBO(0, 0, 0, (desk ? .132 : .08) * share)
          ..maskFilter = MaskFilter.blur(BlurStyle.normal, _blur),
      ),
    );
  }

  @override
  bool shouldRepaint(_Lifted old) =>
      old.shape != shape ||
      old.there != there ||
      old.desk != desk ||
      old.solid != solid ||
      old.motion != motion;
}

/// Puts its child where the sheet is.
class _Larger extends Intent {
  const _Larger();
}

class _Smaller extends Intent {
  const _Smaller();
}

// What lies under a grabber, made darker by 56 levels (light) or lighter by 71 (dark): the same on Apple's glass and on its opaque white
// (138, 158, 194 to 81, 103, 140; 253 to 195; dark 41, 51, 72 to 112, 122, 143).
const _darker = <double>[
  1,
  0,
  0,
  0,
  -56,
  0,
  1,
  0,
  0,
  -56,
  0,
  0,
  1,
  0,
  -56,
  0,
  0,
  0,
  1,
  0,
];
const _lighter = <double>[
  1,
  0,
  0,
  0,
  71,
  0,
  1,
  0,
  0,
  71,
  0,
  0,
  1,
  0,
  71,
  0,
  0,
  0,
  1,
  0,
];
final _still = Matrix4.identity().storage;

// A sheet's grabber (iOS 27.2): a bar 60 by 4 points, 6 below the sheet's top, in a place to press 100 wide around it. A button that
// takes the sheet to its next height, from the highest back to the lowest, and closes one of a single height, as Apple's does; Up and
// Down, and a screen reader's increase and decrease, take it a height up or down. Its words are ui_core's for a drag handle. Its value is
// how much of the room the sheet takes: "Half screen" as Apple's, "Full screen", and of any other height the share, as ui_core's handle says it.
class _Grabber extends StatelessWidget {
  const _Grabber({
    required this.motion,
    required this.heights,
    required this.dark,
    required this.still,
    required this.onClose,
    required this.onChanged,
  });

  final SheetMotion motion;
  final List<double> heights;
  final bool dark, still;
  final VoidCallback onClose;
  final void Function(double? was) onChanged;

  @override
  Widget build(BuildContext context) {
    final words = RawWidgetsLocalizations.of(context);
    return ListenableBuilder(
      listenable: motion,
      builder: (context, _) {
        // In points they are shares of the room it has.
        double part(double height) => height <= 1
            ? height
            : motion.room == 0
            ? 0
            : math.min(height / motion.room, 1);
        final shares = [for (final h in heights) part(h)]
          ..sort((a, b) => b.compareTo(a));
        final n = motion.places, at = motion.resting;
        final larger = at > 0 ? at - 1 : null,
            smaller = at < n - 1 ? at + 1 : null;
        String? share(int? at) {
          if (at == null || n < 2 || at >= shares.length) return null;
          final own = BuiltInWords.of(context), share = shares[at];
          return share > .95
              ? own.fullScreen
              : (share - .5).abs() < .05
              ? own.halfScreen
              : words.formatPercent(math.max(share, 0));
        }

        void to(int? at) {
          if (at == null) return;
          final was = motion.height;
          motion.restAt(at, still: still);
          onChanged(was);
        }

        void press() => n < 2 ? onClose() : to(at == 0 ? n - 1 : larger);
        return MergeSemantics(
          child: Semantics(
            value: share(at),
            increasedValue: share(larger),
            decreasedValue: share(smaller),
            onIncrease: larger == null ? null : () => to(larger),
            onDecrease: smaller == null ? null : () => to(smaller),
            child: RawButton(
              onPressed: press,
              semanticLabel: words.dragHandleLabel,
              excludeSemantics: true,
              shortcuts: const {
                SingleActivator(LogicalKeyboardKey.arrowUp): _Larger(),
                SingleActivator(LogicalKeyboardKey.arrowDown): _Smaller(),
              },
              actions: {
                _Larger: CallbackAction<_Larger>(onInvoke: (_) => to(larger)),
                _Smaller: CallbackAction<_Smaller>(
                  onInvoke: (_) => to(smaller),
                ),
              },
              builder: (context, states, _) => Ring(
                shown: states.contains(WidgetState.focused),
                child: SizedBox(
                  width: 100,
                  height: 20,
                  child: Align(
                    alignment: Alignment.topCenter,
                    child: Padding(
                      padding: const EdgeInsets.only(top: 6),
                      child: ClipPath(
                        clipper: const ShapeBorderClipper(
                          shape: StadiumBorder(),
                        ),
                        // A colour filter composed with nothing, as nav.dart's vibrant capsule: Flutter's web renderer on WebAssembly can free a bare
                        // one that the next frame still uses.
                        child: BackdropFilter(
                          filter: ImageFilter.compose(
                            outer: ColorFilter.matrix(
                              dark ? _lighter : _darker,
                            ),
                            inner: ImageFilter.matrix(
                              _still,
                              filterQuality: FilterQuality.none,
                            ),
                          ),
                          child: const SizedBox(width: 60, height: 4),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

// How far above its place a card is where it starts to fade in on a desktop, and where it has gone.
const _comesFrom = 33.0;

// What lies over the page under such a card.
const _greyLight = Color.fromRGBO(171, 171, 171, .6),
    _greyDark = Color.fromRGBO(21, 21, 21, .61);

// A window lower than this and wider than high is a phone on its side (an iPhone's is 375 to 440 high). There a sheet's content starts this
// far under the top, its bar's buttons 24 down, 10 more than on a sheet.
const _low = 480.0, _coverTop = 10.0;

/// Whether a screen of this size is that of a phone on its side.
bool onItsSide(Size screen) =>
    screen.height < _low && screen.width > screen.height;

class _Place extends SingleChildRenderObjectWidget {
  const _Place({
    required this.motion,
    required this.part,
    required this.under,
    required this.passage,
    required this.heights,
    required this.margin,
    required this.card,
    required this.side,
    required this.top,
    required this.reach,
    required this.below,
    required this.foot,
    required this.still,
    required this.centred,
    required this.lift,
    super.child,
  });

  final SheetMotion motion;
  final Rect part; // of the screen, which it stands in
  final SheetMotion? under; // of the sheet it was opened from
  final Passage? passage;
  final List<double>? heights;
  // below: a keyboard a card keeps above; foot: how far above the screen's lower end a card of several heights stands; lift: how high
  // a keyboard under one along the bottom is; reach: how far from the top of the screen one along the bottom is at the full height.
  final double margin, top, reach, below, foot, lift;
  final Size? card; // the room of a card, or null along the bottom
  final double?
  side; // how wide one as high as a phone's screen is, if not as wide
  final bool still; // nothing may move
  final bool
  centred; // a card stands in the middle of the window, whatever its height

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderPlace(
          motion,
          part,
          under,
          margin,
          card,
          top,
          reach,
          below,
          foot,
          lift,
          still: still,
          centred: centred,
        )
        .._heights = heights
        .._side = side
        ..passage = passage;

  @override
  void updateRenderObject(BuildContext context, RenderObject renderObject) =>
      (renderObject as _RenderPlace)
        ..update(
          heights,
          margin,
          card,
          top,
          reach,
          below,
          foot,
          lift,
          still: still,
          centred: centred,
        )
        ..part = part
        ..side = side
        ..passage = passage;
}

// What lies on a sheet, laid out as wide as the screen and drawn as large as the sheet is wide (see [SheetMotion.drawn]).
class _Drawn extends SingleChildRenderObjectWidget {
  const _Drawn({required this.motion, super.child});

  final SheetMotion motion;

  @override
  RenderObject createRenderObject(BuildContext context) => _RenderDrawn(motion);
}

class _RenderDrawn extends RenderProxyBox {
  _RenderDrawn(this._motion);

  final SheetMotion _motion;
  double _k = 1;

  // The sheet's own constraints say that it has changed: its width goes with it.
  @override
  void performLayout() {
    _k = _motion.drawn;
    if (_k == 1) return super.performLayout();
    child!.layout(constraints / _k, parentUsesSize: true);
    size = constraints.constrain(child!.size * _k);
  }

  @override
  Size computeDryLayout(BoxConstraints constraints) {
    final k = _motion.drawn;
    return constraints.constrain(child!.getDryLayout(constraints / k) * k);
  }

  Matrix4 get _to => Matrix4.diagonal3Values(_k, _k, 1);

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) =>
      _k == 1
      ? super.hitTestChildren(result, position: position)
      : result.addWithPaintTransform(
          transform: _to,
          position: position,
          hitTest: (result, at) => super.hitTestChildren(result, position: at),
        );

  @override
  void applyPaintTransform(RenderBox child, Matrix4 transform) =>
      transform.multiply(_to);

  final _layer = LayerHandle<TransformLayer>();

  @override
  void paint(PaintingContext context, Offset offset) => _layer.layer = _k == 1
      ? _plain(context, offset)
      : context.pushTransform(
          needsCompositing,
          offset,
          _to,
          super.paint,
          oldLayer: _layer.layer,
        );

  TransformLayer? _plain(PaintingContext context, Offset offset) {
    super.paint(context, offset);
    return null;
  }

  @override
  void dispose() {
    _layer.layer = null;
    super.dispose();
  }
}

// The room a keyboard leaves the content. A keyboard that is there before the sheet has come to its highest place would squeeze it for
// some frames: it keeps at least the [least] of the two rooms it has at rest.
class _Above extends SingleChildRenderObjectWidget {
  const _Above({required this.least, required this.padding, super.child});

  final double least;
  final EdgeInsets padding;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderAbove(least, padding);

  @override
  void updateRenderObject(BuildContext context, _RenderAbove renderObject) =>
      renderObject
        ..least = least
        ..padding = padding;
}

class _RenderAbove extends RenderPadding implements KeyboardRoom {
  _RenderAbove(this._least, EdgeInsets padding) : super(padding: padding);

  @override
  double get end => size.height - under;

  @override
  double get under => (padding as EdgeInsets).bottom;

  double _least;
  set least(double value) {
    if (value == _least) return;
    _least = value;
    markNeedsLayout();
  }

  @override
  void performLayout() {
    final room = constraints.deflate(padding), child = this.child;
    if (child == null || room.maxHeight >= _least) return super.performLayout();
    child.layout(room.copyWith(minHeight: _least, maxHeight: _least));
    (child.parentData! as BoxParentData).offset = Offset.zero;
    size = constraints.biggest;
  }
}

class _RenderPlace extends RenderShiftedBox {
  _RenderPlace(
    this._motion,
    this._part,
    this._under,
    this._margin,
    this._card,
    this._top,
    this._reach,
    this._below,
    this._foot,
    this._lift, {
    required bool still,
    required bool centred,
  }) : _still = still,
       _centred = centred,
       super(null);

  final SheetMotion _motion;
  final SheetMotion? _under;
  double _margin, _top, _reach, _below, _foot, _lift;
  bool _still, _centred;
  Size? _card;
  List<double>? _heights;

  // It can set off before the sheet's own motion does.
  Passage? _passage;
  set passage(Passage? value) {
    if (value == _passage) return;
    if (attached) {
      _passage?.removeListener(markNeedsLayout);
      value?.addListener(markNeedsLayout);
    }
    _passage = value;
    markNeedsLayout();
  }

  Rect _part;
  set part(Rect value) {
    if (value == _part) return;
    _part = value;
    markNeedsLayout();
  }

  double? _side;
  set side(double? value) {
    if (value == _side) return;
    _side = value;
    markNeedsLayout();
  }

  // Lays the sheet out in [box] and puts it where [inPart] says. On its way out of what asked for it and back it is where that has come, and what
  // lies on it is laid out for its place.
  // [inPart] is asked within the layout of the sheet, where this box's own size can't be read.
  void _lay(BoxConstraints box, Offset Function(Size size) inPart) {
    Offset at(Size size) => _part.topLeft + inPart(size);
    final child = this.child!,
        data = child.parentData! as BoxParentData,
        passage = _passage;
    passage
      ?..pulled = _motion.pulled
      // Not at its place yet, that place stays where it is.
      ..lowered = _motion.carried ? _motion.pulled : 0;
    if (passage != null && (_motion.carried || passage.pulled > 0)) {
      if (passage is ZoomMotion) passage.half = !_motion.large;
      passage.room = (box: box, at: at);
      child.layout(const BoxConstraints(), parentUsesSize: true);
      data.offset = passage.rect.topLeft;
      return _covers();
    }
    child.layout(box, parentUsesSize: true);
    data.offset = at(child.size) + Offset(0, _under?.leaves ?? 0);
    passage?.put(data.offset & child.size);
    _covers();
  }

  // The sheet it was opened from is drawn only where this one isn't.
  void _covers() {
    final data = child!.parentData! as BoxParentData;
    _motion.box = data.offset & child!.size;
    _under?.cover.put(_motion);
  }

  // A card's room keeps this far from the top of the screen when a keyboard leaves it too little; one of several heights reaches this far
  // under the safe area's top at the full height (32 under the iPad Pro 11 inch's 24 point status bar, upright and on its side). In a window
  // without one it reaches as near the top, over the middle of the page's bar, not half way down its title.
  static const _roomTop = 42.0, _cardTop = 8.0;

  // A card in the middle of a Mac's window keeps at least this far from its top and its foot (ours).
  static const _windowEdge = 24.0;

  // The most room such a card has in [height].
  double _between(double height) =>
      math.max(height - 2 * math.max(_windowEdge, _top), 0);

  void update(
    List<double>? heights,
    double margin,
    Size? card,
    double top,
    double reach,
    double below,
    double foot,
    double lift, {
    required bool still,
    required bool centred,
  }) {
    _still = still;
    if (listEquals(heights, _heights) &&
        centred == _centred &&
        margin == _margin &&
        card == _card &&
        top == _top &&
        reach == _reach &&
        below == _below &&
        foot == _foot &&
        lift == _lift) {
      return;
    }
    _heights = heights;
    _margin = margin;
    _card = card;
    _top = top;
    _reach = reach;
    _below = below;
    _foot = foot;
    _lift = lift;
    _centred = centred;
    markNeedsLayout();
  }

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    _motion.addListener(markNeedsLayout);
    _passage?.addListener(markNeedsLayout);
    _motion.cover.addListener(markNeedsPaint);
    _under?.addListener(markNeedsLayout);
  }

  @override
  void detach() {
    _motion.removeListener(markNeedsLayout);
    _passage?.removeListener(markNeedsLayout);
    _motion.cover.removeListener(markNeedsPaint);
    _under?.removeListener(markNeedsLayout);
    _under?.cover.put(null);
    super.detach();
  }

  double _rest = 0;

  @override
  void performLayout() {
    size = constraints.biggest;
    final all = _part.size;
    final heights = _heights ?? const <double>[], card = _card;
    if (card != null && heights.length > 1) return _layoutCard(card, heights);
    if (card == null) {
      return heights.isEmpty ? _layoutOwn() : _layoutAt(heights);
    }
    _motion.full = false;
    var below = _margin, room = 0.0;
    final open = all.height - _below, w = card.width;
    if (_centred) {
      room = math.min(card.height, _between(open));
    } else {
      // A card's room is in the middle of the screen, or of what a keyboard leaves above it; no higher than [_roomTop], and then down to
      // the keyboard.
      final top = math.max((open - card.height) / 2, _roomTop);
      room = math.max(
        math.min(card.height, open - (_below > 0 ? 0 : _margin) - top),
        0.0,
      );
      below = all.height - top - room;
    }
    // One of a single height is that share of its room's height, and opaque when it fills the room, as a keyboard can make it.
    final tall = heights.length == 1
        ? (heights.first <= 1 ? heights.first * card.height : heights.first)
        : null;
    _motion.fill(
      tall != null && room > 0 && tall >= room - .5,
      still: tall == null || _still,
    );
    final sunk = _motion.sunk, rests = sunk == 0 || _rest == 0;
    _lay(
      !rests
          ? BoxConstraints.tightFor(width: w, height: _rest - sunk)
          : tall != null
          ? BoxConstraints.tightFor(width: w, height: math.min(tall, room))
          : BoxConstraints(minWidth: w, maxWidth: w, maxHeight: room),
      (sheet) {
        // On a Mac a card itself is in the middle, not its room, also as it gets higher or lower.
        if (_centred) below = _below + (open - sheet.height) / 2;
        if (rests) {
          _rest = sheet.height;
          _motion.place(_rest, below, 0);
        }
        // Pulled up, a card goes up.
        return Offset(
          (all.width - w) / 2,
          all.height -
              below -
              sheet.height +
              _motion.down -
              _motion.grown -
              _motion.higher,
        );
      },
    );
  }

  // Along the bottom as high as what lies on it, which a keyboard pads as high as it is. Pulled up it gets higher.
  void _layoutOwn() {
    _motion.full = false;
    final whole = _part.height - _reach, was = _motion.wide;
    _motion.fill(
      _motion.nears(_layOwn(whole), whole),
      still: _still,
      sides: true,
    );
    if (_motion.wide != was) _layOwn(whole);
  }

  // Lays it out as far out to the sides as it is, and gives how high it is without a keyboard, laid out as wide as the screen.
  double _layOwn(double whole) {
    final all = _part.size,
        wide = _motion.wide,
        out = _margin * wide,
        w = math.max(all.width - 2 * (_margin - out), 0.0),
        inside = all.height - 2 * _margin - _top,
        room = math.max(inside + (whole - inside) * wide, 0.0),
        grown = _motion.grown,
        sunk = _motion.sunk,
        rests = grown == 0 && sunk == 0 || _rest == 0;
    _lay(
      rests
          ? BoxConstraints(minWidth: w, maxWidth: w, maxHeight: room)
          : BoxConstraints.tightFor(width: w, height: _rest + grown - sunk),
      (sheet) {
        if (rests) {
          _rest = sheet.height;
          _motion.place(_rest, _margin - out, _margin);
        }
        return Offset(
          (all.width - w) / 2,
          all.height - _margin + out - sheet.height + _motion.down,
        );
      },
    );
    final keys = _lift > _margin ? _lift - _margin + out : 0.0;
    return (_rest - keys) / _motion.drawn;
  }

  // Tells the motion where it can rest, each of [heights] as high as [tall] says, and returns how high the highest is.
  double _rests(
    List<double> heights,
    double Function(double height) tall,
    double room,
  ) {
    final highest = [...heights]..sort((a, b) => tall(b).compareTo(tall(a))),
        most = tall(highest.first);
    _motion
      ..room = room
      ..full = highest.first == 1
      ..rest(highest, [for (final h in highest) most - tall(h)], most);
    return most;
  }

  // A card of several heights stands on the safe area at the foot of the screen and reaches up to [_cardTop] under the top, each height a share of that
  // room; it stays as wide and as round all the way. Otherwise as along the bottom.
  void _layoutCard(Size card, List<double> heights) {
    final all = _part.size,
        room = math.max(all.height - _foot - _top - _cardTop, 0.0),
        w = card.width;
    double tall(double height) =>
        height <= 1 ? height * room : math.min(height, room);
    final most = _rests(heights, tall, room);
    _motion.place(most, _foot, 0);
    final lowest = most - heights.map(tall).reduce(math.min),
        down = _motion.down,
        high = most + _motion.grown - math.min(down, lowest) - _motion.sunk;
    _lay(
      BoxConstraints.tightFor(width: w, height: high),
      (_) => Offset(
        (all.width - w) / 2,
        all.height - _foot - high + math.max(down - lowest, 0) - _motion.higher,
      ),
    );
  }

  // Resting at one of [heights]: as high as where it is between them, below the lowest it goes down as it is. The full height reaches
  // up to [_reach] once it has come out to the sides (the safe area's top, over the page's bar). A share is one of the room between that and
  // the safe area at the foot, which lies under it besides, as under one in points (Apple's .fraction(0.3) on an iPhone Air: 243 of 810).
  void _layoutAt(List<double> heights) {
    final all = Size(_side ?? _part.width, _part.height),
        start = (_part.width - all.width) / 2,
        room = math.max(all.height - 2 * _margin - _top, 0.0),
        w = math.max(all.width - 2 * _margin, 0.0),
        under = _foot > _margin ? _foot : 0.0,
        small = _motion.drawnAt(0),
        whole = all.height - _reach,
        within = math.max(whole - under, 0.0);
    double tall(double height) => height == 1
        ? math.max(whole - 2 * _margin, 0.0)
        // The strip under the safe area is as much of it as what lies above that.
        : math.min(
            ((height < 1 ? height * within : height) + under) * small,
            room,
          );
    final most = _rests(heights, tall, within);
    if (!_motion.full) {
      final nears = _motion.nears(most / small, whole);
      _motion.fill(nears, still: _still, sides: true);
    }
    _motion.place(most, _margin, _margin);
    final lowest = most - heights.map(tall).reduce(math.min),
        down = _motion.down,
        base = most + _motion.grown - math.min(down, lowest) - _motion.sunk;
    // On its way to the full height of the room it comes out to the sides and the foot of the screen, and up to the safe area (from 8 points
    // at the place below to none, as far as it has come).
    final out = _margin * _motion.wide,
        // A keyboard makes one that doesn't reach the full height as much higher as it is high itself, up to that, all of it drawn as large as
        // what lies on it (Apple's, .3 of the room on an iPhone Air: 266.4 high, and with a keyboard of 347 points 600.2, .962 of that more).
        high = _motion.full
            ? base + 2 * out
            : (math.min(most / small + _lift, whole) + (base - most) / small) *
                  _motion.drawn;
    _lay(
      BoxConstraints.tightFor(width: w + 2 * out, height: high),
      (_) => Offset(
        start + (all.width - w) / 2 - out,
        all.height - _margin + out - high + math.max(down - lowest, 0),
      ),
    );
  }

  // It fades with its glass and its shadow.
  @override
  bool get alwaysNeedsCompositing => true;

  final _fade = LayerHandle<OpacityLayer>();
  final _cut = LayerHandle<ClipPathLayer>();

  // What of it another sheet's glass leaves to see: that shows the page under them both, as Apple's does. One that is opaque lies under it
  // as the page does.
  void _uncovered(PaintingContext context, Offset offset) {
    final over = _motion.sinks && !_motion.large ? _motion.cover.by : null;
    if (over == null || over.out || !over.box.overlaps(_motion.box)) {
      _cut.layer = null;
      return super.paint(context, offset);
    }
    final all = Offset.zero & size, under = _motion.box, on = over.box;
    if (under.top > on.top - .5 &&
        under.bottom < on.bottom + .5 &&
        under.left > on.left - .5 &&
        under.right < on.right + .5) {
      _cut.layer = null;
      return;
    }
    _cut.layer = context.pushClipPath(
      needsCompositing,
      offset,
      all,
      Path()
        ..fillType = PathFillType.evenOdd
        ..addRect(all)
        ..addPath(over.shape.path(on), Offset.zero),
      super.paint,
      oldLayer: _cut.layer,
    );
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    if (_motion.out || _motion.there == 1) {
      _fade.layer = null;
      if (!_motion.out) _uncovered(context, offset);
      return;
    }
    _fade.layer = context.pushOpacity(
      offset,
      (255 * _motion.there).round(),
      super.paint,
      oldLayer: _fade.layer,
    );
  }

  @override
  void dispose() {
    _fade.layer = null;
    _cut.layer = null;
    super.dispose();
  }
}
