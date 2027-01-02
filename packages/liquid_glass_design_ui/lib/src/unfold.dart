import 'dart:async' show Timer, scheduleMicrotask;
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, internal, kIsWeb;
import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart'
    show
        RawFocusShown,
        RawMotion,
        RawOpenChangeReason,
        RawPopover,
        RawPopoverPadding,
        RawPopoverPlacement,
        RawPopoverTrigger,
        RawPressAction,
        RawSelectKeys,
        RawWidgetsLocalizations;

import 'bar.dart' show glassScreenText, inGlassBar;
import 'beside_open.dart';
import 'change.dart';
import 'concentric.dart';
import 'faint.dart';
import 'fold.dart' show halfAt;
import 'glass.dart';
import 'group.dart';
import 'hover.dart';
import 'keyboard_gate.dart';
import 'laws.dart';
import 'menu_press.dart';
import 'large_sign.dart' show LargeSigns;
import 'motion.dart';
import 'near_tap.dart' show NearTap;
import 'over_all.dart';
import 'page.dart';
import 'passage.dart';
import 'popover.dart' show overlayOrigin, popoverShapeAt, roomFrom;
import 'programs.dart';
import 'resize.dart';
import 'ring.dart';
import 'rows.dart';
import 'run.dart';
import 'shade.dart';
import 'source.dart';
import 'squircle.dart';
import 'stays_under.dart';
import 'strips.dart';
import 'tone.dart';
import 'too_soon.dart';
import 'soft.dart';

/// How what lies on a moving piece of glass looks.
typedef WordsLook = ({
  double scale,
  double blur,
  double share,
  double bend,
  double over,
  Offset shift,
});

/// Moves a piece of glass out of another one and back. Points and seconds; `doc/provenance.md` says where the numbers come from.
class UnfoldMotion extends Passage {
  /// Runs on [vsync].
  UnfoldMotion(TickerProvider vsync, {this.sheet = false, this.wide = false}) {
    _ticker = vsync.createTicker(_tick);
  }

  /// Whether a sheet comes out, which is always as wide as its glass, not a menu, whose rows come into sight in their places.
  final bool sheet;

  /// Whether a [sheet] comes out of the middle of glass that is far wider than high, as what stands over a tab bar: that draws together to there
  /// first, and spreads from there again.
  final bool wide;

  late Ticker _ticker;
  Duration _last = Duration.zero;

  /// Goes on where it is, on [vsync].
  void goOnWith(TickerProvider vsync) {
    final had = _ticker;
    _ticker = vsync.createTicker(_tick)..absorbTicker(had);
  }

  // The stage, and the room on it that the open piece keeps to.
  Size _stage = Size.zero;
  Rect _room = Rect.zero;
  Rect _from = Rect.zero, _to = Rect.zero;

  // What was asked for, and the seconds until it starts.
  bool _asked = false;
  double? _due;

  // What it is doing, for how long, and whether it came from the one piece alone.
  bool _open = false, _placed = false, _fresh = true;
  double _t = _long;
  // A time long past, in seconds, for one that hasn't moved yet.
  static const _long = 9.0;

  // How all looked when it turned round half-way.
  _Looks? _was;

  // Where less is to move it lies in its place at once, and the two fade.
  bool _calm = false;
  final _glass = Fade(shown: false),
      _content = Fade(shown: false),
      _source = Fade(shown: true),
      _label = Fade(shown: true);

  // Width, height, and the middle as a share of the way from the one piece to the other.
  final _w = Run(points: true), _h = Run(points: true), _x = Run(), _y = Run();
  double _hAt = 0;

  // How early in coming out it turned round, 1 while it was a drop still, 0 once it was all but open; and its height as such a drop's.
  double _early = 0;
  final _hDrop = Run(points: true);

  @override
  bool get asked => _asked;

  @override
  bool get gone => !_asked && !_open && !_ticker.isActive;

  /// Whether the one piece flows into the other, rather than that one fades and the other comes.
  bool get flows => !_calm;

  /// Whether it is on its way out of the other piece or back.
  bool get moving => flows && _ticker.isActive;

  @override
  bool get resting => _open && _asked && !_ticker.isActive;

  /// How much there is of the opening piece where it doesn't flow, and of the one it comes from.
  GlassShare? get share => flows ? null : (glass: _glass.x, words: _content.x);

  /// See [share].
  GlassShare? get sourceShare =>
      flows ? null : (glass: _source.x, words: _label.x);

  static final _wOut = spring(367, .24),
      _xOut = spring(368, .231),
      _yOut = spring(331, .281);
  static final _wBack = spring(432, .01),
      _xBack = spring(521, .3),
      _yBack = spring(426, .271);

  // A drop that turns round goes on as one, all of it on the same spring.
  static const _dropBack = 250.0;
  static SpringDescription _soft(SpringDescription of, double early) =>
      SpringDescription(
        mass: 1,
        stiffness: of.stiffness + (_dropBack - of.stiffness) * early,
        damping: of.damping + (2 * math.sqrt(_dropBack) - of.damping) * early,
      );

  // A sheet's way back, for which it heads past the size of the glass it goes into: that much less than its own in width and in height.
  static final _wHome = spring(450, 0),
      _hHome = spring(414, .056),
      _xHome = spring(452, .152),
      _yHome = spring(471, .214);
  static const _less = Size(62, 41);

  // A tall piece swings a little further past its height than a low one.
  static SpringDescription _hOut(double height) {
    final low = math.min(146 / height, 1.6);
    return SpringDescription.withDampingRatio(
      mass: 1,
      stiffness: 258 + 81 * low,
      ratio: .61 + .24 * low,
    );
  }

  // However far it is to go: beyond about this many points it is pushed no harder.
  static double _reach(double way, double most) =>
      most * (1 - 2 / (math.exp(2 * way / most) + 1));

  // It sets off a little after it is asked to, a little later still on its way back.
  static const _lag = .035;
  double get _lagBack => sheet ? .027 : .05;

  // The smallest drop against the glass it comes from, and how long that takes to become one.
  static const _small = Size(.77, .92), _wait = .033;

  // How long the way back takes, up to where the one piece is lost in the other.
  static const _back = .25;

  // Seconds since the drop was there.
  double get _out => math.max(_fresh ? _t - _wait : _t, 0);

  // How much is left of how it looked when it turned round.
  double get _kept => _was == null ? 0 : math.exp(-_t / .04);

  double _mixed(double now, double Function(_Looks was) was) =>
      _was == null ? now : now + (was(_was!) - now) * _kept;

  /// Opens out of [from], inside [column] where it lies in one.
  @override
  void unfold(Rect from, Moves moves, {Rect? column}) {
    // Its words show after a few frames, and the glass it grows out of is already on its way then.
    GlassPrograms.want(.words);
    GlassPrograms.want(.glass);
    _from = from;
    _column = column;
    _ask(true, moves);
  }

  Rect? _column;

  /// How large the glass it comes from is laid out, where that isn't how large it is drawn: on a sheet short of its full height.
  Size? sourceSize;

  Size get _sourceSize => sourceSize ?? _from.size;

  // How large that glass is drawn, 1 as it is laid out.
  double get _drawn =>
      _sourceSize.width > 0 ? _from.width / _sourceSize.width : 1;

  // Where it is laid out: scaled from there, it lies where it has come from.
  Rect get _laid => Rect.fromCenter(
    center: _from.center,
    width: _sourceSize.width * _broad,
    height: _sourceSize.height * math.pow(_broad, .35),
  );

  // What the drop is one with first and last: a round piece in the middle of glass that is [wide].
  Rect get _bud => wide
      ? Rect.fromCenter(
          center: _from.center,
          width: math.min(_from.width, _from.height),
          height: _from.height,
        )
      : _from;

  // How far glass that is [wide] is spread, from that round piece to all of its width.
  double get _spread {
    if (!wide || !_placed || _calm) return 1;
    final double now;
    if (_open) {
      now = _fresh ? 1 - _smooth(_t / _draws) : 0;
    } else {
      final z = math.max(_t - .076, 0) * 20;
      now = _t > .6 ? 1 : 1 - (1 + z) * math.exp(-z);
    }
    return _mixed(now, (was) => was.spread);
  }

  // How long it takes to draw together.
  static const _draws = .077;

  // How wide that glass is, as a share of its width.
  double get _broad {
    if (!wide || _from.width <= 0) return 1;
    final least = _bud.width / _from.width;
    return least + (1 - least) * _spread;
  }

  @override
  void fold(Moves moves, {Rect? to}) {
    if (to != null) _from = to;
    _ask(false, moves);
  }

  @override
  void vanish(Moves moves) {
    if (!_calm && _open) {
      _calm = true;
      for (final what in [_glass, _content, _source, _label]) {
        what.put(shown: what == _glass || what == _content);
      }
    }
    _ask(false, moves);
  }

  void _ask(bool open, Moves moves) {
    if (open == _asked) return;
    if (open && gone) {
      _placed = false;
      _calm = moves == Moves.calm;
    }
    _asked = open;
    if (_calm && moves != Moves.none) {
      _open = open;
      // The words come before the glass they lie on, and the glass that is always there is back last.
      void fade(Fade what, double wait, double time) => what.go(
        shown: (what == _glass || what == _content) == open,
        wait: wait,
        time: time,
        curve: Curves.ease,
      );
      fade(_content, open ? .03 : .054, open ? .53 : .235);
      fade(_glass, open ? .135 : .042, open ? .545 : .13);
      fade(_label, open ? .045 : .08, open ? .22 : .34);
      fade(_source, open ? .045 : .158, open ? .22 : .52);
      return _start();
    }
    for (final what in [_glass, _content, _source, _label]) {
      what.put(shown: (what == _glass || what == _content) == open);
    }
    if (moves == Moves.none) {
      _due = null;
      _open = open;
      _fresh = true;
      if (_placed) _head();
      return _end();
    }
    _due = open == _open ? null : (open ? _lag : _lagBack);
    _start();
  }

  // Now it starts, [over] seconds ago.
  void _turn(double over) {
    _due = null;
    final there = this.there;
    _was = there && _t < .6 ? _Looks(this) : null;
    _open = _asked;
    _fresh = _open && !there;
    _t = over;
    if (!_open && !there) return _end();
    if (_fresh) _place();
    _head();
  }

  void _place() {
    _w.put(_bud.width * _small.width);
    _h.put(_bud.height * _small.height);
    _x.put(.101);
    _y.put(.011);
  }

  /// The side or corner of the open glass that lies where it has come from.
  Alignment anchor = Alignment.center;

  @override
  PassageRoom room = noRoom;

  /// Where the piece is that it comes out of.
  Rect get from => _from;

  /// The page has been laid out anew under the open piece, and what that came out of lies at [from] now.
  void follow(Rect from) {
    if (from == _from) return;
    _from = from;
    notifyListeners();
  }

  /// On its way back, the glass that it goes into is itself on its way, and lies at [from] now.
  void along(Rect from) {
    if (_asked || from == _from) return;
    _from = from;
    sourceSize = from.size;
    notifyListeners();
  }

  /// On its way back, the glass that it goes into has changed: it lies at [from] now and is laid out in this [size].
  void home(Rect from, Size size) {
    if (_asked) return;
    _from = from;
    sourceSize = size;
    if (!_open && _ticker.isActive && !_calm) _head();
    notifyListeners();
  }

  @override
  void put(Rect at) {
    _to = at;
    _placed = true;
    _w.put(at.width);
    _h.put(at.height);
    _x.put(1);
    _y.put(1);
  }

  @override
  void place(Rect to) {
    if (_placed && to == _to) return;
    final was = _to, first = !_placed;
    _to = to;
    _placed = true;
    if (!_open || _calm) return;
    if (first) {
      _place();
      _head();
    } else if (was.size != to.size) {
      _w.go(to.width, _wOut, 0);
      _h.go(to.height, _hOut(to.height), 0);
    }
    if (!_ticker.isActive) _later(first ? _end : _start);
  }

  // This is the middle of a layout: listeners hear of it in the next frame.
  void _later(VoidCallback then) => WidgetsBinding.instance
    ..addPostFrameCallback((_) => _gone ? null : then())
    ..scheduleFrame();

  bool _gone = false;

  void _head() {
    final way = math.max((_to.center.dy - _from.center.dy).abs(), 1.0);
    if (_open) {
      _w.go(_to.width, _wOut, _fresh ? 7.91 : null);
      _h.go(
        _to.height,
        _hOut(_to.height),
        null,
        push: _fresh ? 1677 + .54 * _to.height : 0,
      );
      _x.go(1, _xOut, _fresh ? 9.43 : null);
      _y.go(1, _yOut, null, push: _fresh ? 28.6 * _reach(way, 102) / way : 0);
    } else {
      _hAt = _h.x;
      _early = sheet || _was == null
          ? 0
          : 1 -
                _smooth(
                  (math.min(
                            _w.x / math.max(_to.width, 1),
                            _h.x / math.max(_to.height, 1),
                          ) -
                          .6) /
                      .35,
                );
      _hDrop
        ..put(_h.x)
        ..v = _h.v
        ..go(.83 * _from.height, _soft(_wBack, 1), null);
      if (sheet) {
        _w.go(_bud.width - _less.width, _wHome, null);
        _h.go(_from.height - _less.height, _hHome, null);
      } else {
        _w.go(.27 * _from.width, _soft(_wBack, _early), null);
      }
      _x.go(0, sheet ? _xHome : _soft(_xBack, _early), null);
      // First it starts back.
      final push = sheet ? 6.4 * _reach(way, 220) : 25.4 * _reach(way, 66);
      _y.go(
        0,
        sheet ? _yHome : _soft(_yBack, _early),
        null,
        push: (1 - _early) * push / way * _y.x.clamp(0.0, 1.0),
      );
    }
  }

  void _start() {
    if (!_ticker.isActive) {
      _last = Duration.zero;
      _ticker.start();
    }
    notifyListeners();
  }

  void _end() {
    _ticker.stop();
    for (final v in [_w, _h, _x, _y]) {
      v.end();
    }
    _t = _long;
    _was = null;
    notifyListeners();
  }

  void _tick(Duration now) {
    var dt = (now - _last).inMicroseconds / 1e6;
    _last = now;
    if (_calm) {
      var busy = false;
      for (final what in [_glass, _content, _source, _label]) {
        busy = what.step(dt) || busy;
      }
      if (!busy) _ticker.stop();
      return notifyListeners();
    }
    if (_due case final due?) {
      if (dt < due) {
        _due = due - dt;
      } else {
        _go(due);
        dt -= due;
        _turn(0);
        if (!_ticker.isActive) return;
      }
    }
    if (!_go(dt) && _due == null && _t > .6) return _end();
    notifyListeners();
  }

  // Goes on for [dt] seconds. Whether anything moved.
  bool _go(double dt) {
    _t += dt;
    if (!_placed) return true;
    final late = math.min(_open && _fresh ? _out : _t, dt);
    var busy = false;
    for (final v in [_w, if (_open || sheet) _h, _x, _y]) {
      busy = v.step(late) || busy;
    }
    if (!_open && !sheet) {
      // What is more than a low piece goes first.
      final end = .83 * _from.height,
          low = math.min(1.516 * _hAt, 146.0),
          z = 21.3 * _t,
          open =
              end +
              (low - end) *
                  (1 +
                      math.cos(
                        math.pi * ((_t - .0075) / _back).clamp(0.0, 1.0),
                      )) /
                  2 +
              (_hAt - low) * (1 + z) * math.exp(-z);
      _hDrop.step(late);
      _h.put(open + (_hDrop.x - open) * _early);
    }
    return busy;
  }

  // When the glass it goes back into begins to come out of it: later where a sheet has further to go.
  double get _comes => sheet
      ? .079 +
            .04 * _smooth(((_to.center.dy - _from.center.dy).abs() - 180) / 380)
      : .075;

  /// How much of the glass it comes from is there, as a share of its size.
  double get source {
    if (!_placed || _calm) return 1;
    final double now;
    if (wide) {
      // It is in the drop, or draws together and spreads.
      now = (_open ? _fresh && _t < _draws : _t > _comes) ? 1 : 0;
    } else if (_open) {
      now = there ? 0 : 1 - .24 * math.pow(_t / _wait, 1.5);
    } else {
      final z = math.max(_t - _comes, 0) * (sheet ? 34 : 23.5);
      now = _t > .6 ? 1 : 1 - (1 + z) * math.exp(-z);
    }
    return _mixed(now, (was) => was.source);
  }

  /// Whether the glass it comes from is there at all.
  bool get sourceThere => flows ? source > .02 : _source.x > 0 || _label.x > 0;

  /// How far that is from its place: it comes back along with the other piece, swings past and settles.
  Offset get sourceShift {
    if (_open && !wide || _calm || _t > .6) return Offset.zero;
    final way = _to.center - _from.center,
        z = math.max(_t - .19, 0) * 16,
        now = rect;
    // Glass that is wide goes along with the drop as it draws together, and comes from there again.
    if (wide) {
      return Offset(
        _open ? 0 : .25 * (now.center.dx - _from.center.dx) * (1 - _spread),
        way.dy.sign *
            (_open
                ? 6400 * math.pow(math.min(_t, _draws), 2)
                : 27 * math.exp(-math.max(_t - .09, 0) / .06)),
      );
    }
    // It comes out of the edge of the other piece, however far that still is.
    final gap = math.max(
      way.dy > 0 ? now.top - _from.center.dy : _from.center.dy - now.bottom,
      0.0,
    );
    // Ahead of a sheet, a quarter of the way to its middle and two thirds of the way to its edge.
    if (sheet) {
      return Offset(
        .25 * (now.center.dx - _from.center.dx),
        way.dy.sign *
            (.67 * gap + 8.7 * math.min(math.exp(-(_t - .115) / .025), 2)),
      );
    }
    return Offset(
      .14 * way.dx * math.min(math.exp(-(_t - .12) / .075), 1.4),
      way.dy.sign *
          ((19 + gap) * (1 - _smooth((_t - .07) / .1)) -
              .223 * _reach(way.dy.abs(), 52) * (1 + z) * math.exp(-z)),
    );
  }

  /// How it is drawn on its way, with the light on it in a [dark] interface or not.
  GlassDrop drop({required bool dark}) {
    final now = _drop(dark: dark), was = dark ? _was?.dark : _was?.light;
    if (was == null) return now;
    double mix(double a, double b) => b + (a - b) * _kept;
    return (
      stretch: mix(was.stretch, now.stretch),
      lift: mix(was.lift, now.lift),
      light: mix(was.light, now.light),
      finger: now.finger,
      through: mix(was.through, now.through),
      thick: mix(was.thick, now.thick),
    );
  }

  GlassDrop _drop({required bool dark}) {
    final size = rect.size, t = _out, large = _to.shortestSide;
    if (!_open) {
      // It clears up at once and frosts over again, on its way to being as thin as the glass it goes into.
      final z = _t / .045,
          through = .32 * math.pow(z * math.exp(1 - z), 1.6).toDouble();
      final thick =
          _from.shortestSide +
          (large - _from.shortestSide) * math.exp(-_t / .13);
      final share = .7 * _smooth((_t - .04) / .07);
      return (
        stretch: math.pow(size.width / size.height, share / 2).toDouble(),
        lift: (dark ? .07 : .1) * through,
        light: 0,
        finger: Offset.zero,
        through: through,
        thick: thick,
      );
    }
    final z = math.max(t - .04, 0) * 31.5,
        through = .25 * (1 + z) * math.exp(-z);
    final share = .6 * (1 - _smooth((t - .03) / .06)),
        lit = 1 - _smooth(t / .07),
        far = _from.center - rect.center;
    return (
      stretch: math.pow(size.width / size.height, share / 2).toDouble(),
      lift: (dark ? .1 : .22) * through,
      light: .394 * lit,
      finger: Offset(
        far.dx.clamp(-size.width / 2, size.width / 2),
        far.dy.clamp(-size.height / 2, size.height / 2),
      ),
      through: through,
      thick: large,
    );
  }

  /// Whether the opening piece is there at all.
  bool get there =>
      _placed &&
      (_calm
          ? _open || _glass.x > 0 || _content.x > 0
          : (_open
                ? !_fresh || _t >= _wait - 1e-6
                : _t < (sheet ? .3 : _back + .04)));

  double get _shrink => _mixed(
    _open
        ? 1
        : 1 - _smooth(sheet ? (_t - .27) / .03 : (_t - _back + .015) / .06),
    (was) => was.shrink,
  );

  @override
  Rect get free {
    if (_calm) return _to;
    final a = _from.center, b = _to.center, k = _shrink;
    return Rect.fromCenter(
      center: Offset(a.dx + (b.dx - a.dx) * _x.x, a.dy + (b.dy - a.dy) * _y.x),
      width: math.max(_w.x * k, 1),
      height: math.max(_h.x * k, 1),
    );
  }

  static double _smooth(double x) {
    final z = x.clamp(0.0, 1.0);
    return z * z * (3 - 2 * z);
  }

  // Round while it is small.
  @override
  double radius(double end) {
    final short = rect.shortestSide / 2;
    if (_calm) return math.min(end, short);
    final double now;
    if (_open) {
      final z = math.max(_out - .133, 0) * 27;
      now = end >= short ? short : end + (short - end) * (1 + z) * math.exp(-z);
    } else {
      final z = _t * (sheet ? 34 : 50),
          round = sheet
              ? math.min(short, 30 * math.pow(short / 30, .66))
              : math.min(
                  (.86 + .14 * _smooth((_t - .05) / .07)) * short,
                  1.5 * end,
                );
      final open =
          round + (math.min(end, short) - round) * (1 + z) * math.exp(-z);
      now = open + (short - open) * _early;
    }
    // What is still round when it turns is round as it goes on, too, larger for a moment.
    _radius = math.min(
      _mixed(now, (was) => sheet ? was.radius : was.round * short),
      short,
    );
    _round = _radius / math.max(short, .5);
    return _radius;
  }

  // As it was drawn last, and as a share of the roundest it can be.
  double _radius = 0, _round = 1;

  /// Over how much of their depth the two pieces run into each other.
  double get melt => _open ? 24 : 26 - 14 * _smooth((_t - .14) / .07);

  /// How much of its own look a sheet has: on its way back it turns into the glass it goes into, and else has all of it.
  double get own => _calm
      ? 1
      : _mixed(
          _open || !sheet ? 1 : 1 - _smooth((_t - .06) / .15),
          (was) => was.own,
        );

  /// How far it has gone past its place, as a share of the way.
  double get _past => _y.x - 1;

  static const WordsLook _plain = (
    scale: 1,
    blur: 0,
    share: 1,
    bend: 0,
    over: 1,
    shift: Offset.zero,
  );

  /// How what lies on it looks.
  WordsLook get words => _calm ? _plain : _mixedWords(_words, _was?.words);

  /// Whether what lies on it can be read, half of it there.
  bool get readable =>
      _open && _due == null && (_calm ? _content.x : words.share) >= .5;

  @override
  Rect get goal => _to;

  // The last hundredths don't show, and would keep it on a layer of its own for as long again.
  @override
  double get carriedShare => words.share > .985 ? 1 : words.share;

  @override
  Carried carry(Size size) {
    final w = words,
        scale = sheet && size.width > 0 ? rect.width / size.width : w.scale;
    return (
      at:
          rect.size.center(Offset.zero) +
          w.shift -
          size.center(Offset.zero) * scale,
      scale: scale,
      blur: w.blur < .3 ? 0 : w.blur,
    );
  }

  WordsLook _mixedWords(WordsLook now, WordsLook? was) {
    if (was == null) return now;
    double mix(double a, double b) => b + (a - b) * _kept;
    return (
      scale: mix(was.scale, now.scale),
      blur: mix(was.blur, now.blur),
      share: mix(was.share, now.share),
      bend: mix(was.bend, now.bend),
      over: mix(was.over, now.over),
      shift: Offset.lerp(now.shift, was.shift, _kept)!,
    );
  }

  WordsLook get _words {
    if (sheet) return _sheetWords;
    final t = _out;
    if (!_open) {
      final was = _was?.words ?? _plain;
      return (
        // They get lower with the glass, and larger as if it came closer.
        // Before it has been out at all it has no height to get lower from.
        scale:
            was.scale *
            (_hAt == 0 ? 1 : _h.x / _hAt) *
            (1 + .4 * _smooth(_t / .08)),
        blur: was.blur + 42 * _t,
        share: was.share * (1 - _smooth(_t / .1)),
        bend: 3 * _smooth(_t / .05),
        over: 21,
        shift: Offset.zero,
      );
    }
    final z = math.max(t - .033, 0) * 36,
        k = math.exp(-math.max(t - .117, 0) / .085);
    return (
      scale: 1 + .48 * _past,
      blur: t > .5 ? 0 : math.min(4.3 * math.exp(-(t - .05) / .062), 8),
      share: t > .5
          ? 1
          : (1 - .67 * math.exp(-(t - .05) / .058)).clamp(0.0, 1.0),
      bend: t > .5 ? 0 : 12 * k,
      over: 14 + 7 * k,
      shift: t > .5
          ? Offset.zero
          : Offset(
              0,
              -.55 * (_to.center.dy - _from.center.dy) * (1 + z) * math.exp(-z),
            ),
    );
  }

  WordsLook get _sheetWords {
    final t = _out - .002;
    return (
      // See [carry].
      scale: 1,
      blur: _open
          ? (t > .5 ? 0 : math.min(4.3 * math.exp(-(t - .05) / .062), 8))
          : 25 * _t,
      share: _open
          ? Curves.easeOut.transform((t / .16).clamp(0.0, 1.0))
          : math.exp(-math.pow(_t / .053, 1.37)),
      bend: 0,
      over: 1,
      shift: Offset.zero,
    );
  }

  /// How what lies on the glass it comes from looks.
  WordsLook get sourceWords =>
      _calm ? _plain : _mixedWords(_sourceWords, _was?.sourceWords);

  WordsLook get _sourceWords {
    if (wide) {
      final spread = _spread;
      return (
        scale: math.pow(_broad, .75).toDouble(),
        blur: 2.4 * (1 - spread),
        share: _open
            ? .35 + .65 * spread
            : 1 - math.exp(-math.max(_t - _comes - .01, 0) / .05),
        bend: 0,
        over: 1,
        shift: Offset.zero,
      );
    }
    if (_open) {
      return (
        scale: 1,
        blur: 0,
        share: _fresh ? 1 : 0,
        bend: 0,
        over: 1,
        shift: Offset.zero,
      );
    }
    final share = _t > .6
        ? 1.0
        : sheet
        ? 1 - math.exp(-math.max(_t - _comes - .01, 0) / .05)
        : 1 - math.exp(-math.max(_t - .108, 0) / .06);
    // They keep their size while the glass under them grows.
    return (
      scale: (.8 + .2 * share) / math.max(source, .01),
      blur: 2 * (1 - share),
      share: share,
      bend: 0,
      over: 1,
      shift: Offset.zero,
    );
  }

  @override
  void dispose() {
    _gone = true;
    _ticker.dispose();
    super.dispose();
  }
}

// How all looks at one moment.
class _Looks {
  _Looks(UnfoldMotion of)
    : light = of.drop(dark: false),
      dark = of.drop(dark: true),
      words = of.words,
      sourceWords = of.sourceWords,
      source = of.source,
      spread = of._spread,
      shrink = of._shrink,
      own = of.own,
      radius = of._radius,
      round = of._round;

  final GlassDrop light, dark;
  final WordsLook words, sourceWords;
  final double source, spread, shrink, own, radius, round;
}

/// A piece of glass that opens out of another one and goes back into it, as a menu does from its button.
///
/// [child] lies on the glass that is always there. While [open], [content] lies on the glass that has come out of it, in the nearest [Overlay],
/// which has to be inside the same [GlassScope]. It is a menu for the keyboard and for screen readers: the button is a Tab stop that Enter or
/// Space opens, the arrows, Home and End go through the [GlassRow]s, Escape closes it and gives the focus back to the button, and the page
/// behind it is out of a screen reader's reach while it is open.
///
/// With [button] off, the glass that is always there is no button: buttons in [child] act on their own, and one of them opens it with
/// [GlassUnfold.ask], as the arrow of a split button does.
///
/// ```dart
/// GlassUnfold(
///   open: open,
///   onOpenChanged: (value) => setState(() => open = value),
///   semanticLabel: 'Sort',
///   content: (context) => GlassRows(
///     child: Column(
///       mainAxisSize: MainAxisSize.min,
///       children: [
///         for (final way in ['Name', 'Date', 'Size'])
///           GlassRow(onTap: () => sortBy(way), child: Padding(padding: const EdgeInsets.all(14), child: Text(way))),
///       ],
///     ),
///   ),
///   child: const SizedBox.square(dimension: 48, child: Icon(Symbols.sort)),
/// )
/// ```
class GlassUnfold extends StatefulWidget {
  /// Creates it.
  const GlassUnfold({
    super.key,
    required this.open,
    this.onOpenChanged,
    this.kind = GlassKind.regular,
    this.shape = const GlassShape.capsule(),
    this.openShape = const GlassShape.rounded(34),
    this.brightness,
    this.touch = const GlassTouch(),
    this.margin = 14,
    this.semanticLabel,
    required this.content,
    required this.child,
  }) : _asPopover = false,
       button = true,
       acts = null,
       near = true,
       pressed = false,
       pane = false,
       bare = false,
       framed = false,
       ringRoom = 0,
       below = null,
       past = null,
       side = null,
       from = null,
       tint = null,
       fade = null,
       onGone = null,
       round = null,
       select = null,
       back = 1;

  /// Creates glass that opens into a larger pane while the page beside it stays in use, as a player at the bottom of a page: a pill with the title
  /// and a play button, and out of it the pane with all the controls.
  ///
  /// The glass that is always there is no button. Buttons in [child] act on their own ([GlassButton.onGlass]), and one of them sets [open]. The
  /// page scrolls and answers beside the open pane, and a press there doesn't close it. A button in [content] does, and Escape while the keyboard
  /// is in the pane, a swipe back to where it came from and Android's back button ask for it with [onOpenChanged]. The keyboard goes into the
  /// pane as it opens and back to the button that opened it.
  ///
  /// ```dart
  /// GlassUnfold.pane(
  ///   open: open,
  ///   onOpenChanged: (value) => setState(() => open = value),
  ///   semanticLabel: 'Player',
  ///   content: (context) => Player(onClose: () => setState(() => open = false)),
  ///   child: GlassButton.onGlass(
  ///     onPressed: () => setState(() => open = true),
  ///     child: const Text('Morning Walk'),
  ///   ),
  /// )
  /// ```
  const GlassUnfold.pane({
    super.key,
    required this.open,
    this.onOpenChanged,
    this.kind = GlassKind.regular,
    this.shape = const GlassShape.capsule(),
    GlassShape? openShape,
    this.brightness,
    this.touch = const GlassTouch(),
    this.margin = 14,
    this.semanticLabel,
    required this.content,
    required this.child,
  }) : openShape = openShape ?? const GlassShape.rounded(34),
       _asPopover = openShape == null,
       button = false,
       acts = null,
       near = false,
       pressed = false,
       pane = true,
       bare = false,
       framed = false,
       ringRoom = 0,
       below = null,
       past = null,
       side = null,
       from = null,
       tint = null,
       fade = null,
       onGone = null,
       round = null,
       select = null,
       back = 1;

  /// The same, with what only this package's own parts set.
  @internal
  const GlassUnfold.internal({
    super.key,
    required this.open,
    this.onOpenChanged,
    this.kind = GlassKind.regular,
    this.shape = const GlassShape.capsule(),
    this.openShape = const GlassShape.rounded(34),
    this.brightness,
    this.tint,
    this.fade,
    this.onGone,
    this.touch = const GlassTouch(),
    this.margin = 14,
    this.semanticLabel,
    this.button = true,
    this.acts,
    this.near = false,
    this.pressed = false,
    this.pane = false,
    this.bare = false,
    this.framed = false,
    this.ringRoom = 0,
    this.below,
    this.past,
    this.side,
    this.from,
    this.round,
    this.select,
    this.back = 1,
    required this.content,
    required this.child,
  }) : _asPopover = false;

  /// Asks the [GlassUnfold] around [context] to open, as a tap on its glass does: for a button in [child] when [button] is off. With
  /// [keys], as after Enter, Space or a screen reader, the keyboard starts on the first row. Escape or a choice gives the focus back to
  /// what had it when this was asked. Outside a [GlassUnfold] it does nothing.
  @internal
  static void ask(BuildContext context, {bool keys = false}) {
    final unfold = context.findAncestorStateOfType<_GlassUnfoldState>();
    if (unfold == null) return;
    _asked(context, () => unfold._askFor(keys: keys));
  }

  static BuildContext? _asking;

  /// The button in a [GlassUnfold]'s child that asks it to open with [ask], while it asks; null at other times.
  @internal
  static BuildContext? get asking => _asking;

  static T _asked<T>(BuildContext asker, T Function() ask) {
    _asking = asker;
    try {
      return ask();
    } finally {
      _asking = null;
    }
  }

  /// Whether a [GlassUnfold] in what [context] holds is open, or still on its way out or back: a bar that goes on scrolling stays meanwhile.
  @internal
  static bool anyOpenIn(BuildContext context) {
    var open = false;
    void visit(Element e) {
      if (open) return;
      if (e is StatefulElement && e.state is _GlassUnfoldState) {
        open = (e.state as _GlassUnfoldState)._busy;
        if (open) return;
      }
      e.visitChildren(visit);
    }

    // Not visitChildElements, which can't be asked while widgets are built.
    (context as Element).visitChildren(visit);
    return open;
  }

  /// What folds back now somewhere in what [context] holds, for whoever draws its glass meanwhile, as the buttons of two pages' bars are drawn
  /// while one page comes: told of that glass, it folds into it. Null where nothing folds back.
  @internal
  static ValueSetter<GlassSourceBox>? foldingIn(BuildContext context) {
    ValueSetter<GlassSourceBox>? into;
    void visit(Element e) {
      if (into != null) return;
      if (e is StatefulElement && e.state is _GlassUnfoldState) {
        final state = e.state as _GlassUnfoldState;
        if (state._folding) {
          into = state._into;
          return;
        }
      }
      e.visitChildren(visit);
    }

    (context as Element).visitChildren(visit);
    return into;
  }

  /// Whether the content is there. It comes and goes by itself when this changes.
  final bool open;

  /// Asks to open it, after a tap on the glass or while a finger rests on it, and to close it, after a tap beside it.
  ///
  /// The finger can stay down and go on into [GlassRows] in [content].
  final ValueChanged<bool>? onOpenChanged;

  /// Regular or clear.
  final GlassKind kind;

  /// The outline of the glass that is always there.
  final GlassShape shape;

  /// The outline of the glass that opens. [GlassUnfold.pane] without one has a popover's corners there: 34, and 20 with a Mac's sizes
  /// ([GlassDevice]).
  final GlassShape openShape;

  // Whether nobody gave a pane an openShape.
  final bool _asPopover;

  /// Light or dark glass; the platform's when null.
  final Brightness? brightness;

  /// How the glass that is always there answers a finger.
  final GlassTouch? touch;

  /// How far the open glass stays away from the sides of the overlay, inside the screen's safe area.
  final double margin;

  /// What a screen reader calls the button, and the open glass: a menu when it holds [GlassRows].
  final String? semanticLabel;

  /// Whether the glass that is always there is the button that opens it: a tap or a resting finger on it, Enter or Space while it has the
  /// focus, and a screen reader's button. Off, it is only glass under [child], whose own buttons act, and [GlassUnfold.ask] opens it.
  @internal
  final bool button;

  /// What a tap on the [button] does in place of opening it, Enter and Space, and a screen reader's press. What opens it then is a hold, which
  /// goes on to a row as one on any menu's button, a mouse's second button, the arrow down, and what a screen reader offers beside the press.
  /// Without [onOpenChanged] it is a button like any other. Null: all of them open it.
  @internal
  final VoidCallback? acts;

  /// Whether a finger beside the [button] opens it too, as a [GlassButton] answers. A menu doesn't, as on an iPhone.
  @internal
  final bool near;

  /// Whether a mouse opens it as it presses the [button], not only as it lets go.
  @internal
  final bool pressed;

  /// See [GlassUnfold.pane].
  @internal
  final bool pane;

  /// Whether the glass that is always there is left out, so that [child] lies on the page, as a `.menu` Picker's words do in a page's
  /// content: it is fainter while held, and the open glass grows out of where it is. [child] shows by itself when it can't be used.
  @internal
  final bool bare;

  /// With [bare], whether [child] draws its own frame and its own press, as a Mac's pop-up button: it doesn't fade while held, and the
  /// keyboard's ring lies round its edge.
  @internal
  final bool framed;

  /// With [bare], how far the keyboard's ring goes out over and under [child] where it is drawn inwards, as on a phone: for words with no room
  /// of their own there.
  @internal
  final double ringRoom;

  /// Where set, the glass opens under the button rather than over it, its top this many points under the button's middle and its end 13.6
  /// points past the button's, where there is room for it there; as a `.menu` Picker's menu does standing alone on a page, under its words.
  /// Null: over the button, level with its top or its bottom, towards the side with more room.
  @internal
  final double? below;

  /// Where set, the button stands in a bar: how far the open glass goes past the button's side at the start or at the end, and over the
  /// button's top or past its foot, no further than the safe area. It keeps no other distance there. Null: the button lies on a page.
  @internal
  final ({double start, double end, double over})? past;

  /// Hears which way the glass opens.
  @internal
  final UnfoldSide? side;

  /// Where set, the open glass comes out of a piece of the page and goes back into it, where that lies then: what this gives as it opens, and
  /// as it closes. The piece is lent meanwhile, so that it isn't on the page. With null the glass fades as it goes. Nothing stands in the place
  /// of this widget itself, as with [bare], and [child] isn't shown.
  @internal
  final ValueGetter<SourceBox?>? from;

  /// What the glass that is always there is dyed with, and the open glass on its way back into it.
  @internal
  final Color? tint;

  /// See [tint].
  @internal
  final GlassFade? fade;

  /// Hears when the open glass has gone back, or is gone.
  @internal
  final VoidCallback? onGone;

  /// Put round all that is drawn over the page, for as long as there is any of it.
  @internal
  final Widget Function(Widget all)? round;

  /// Where set, the button is a closed select's: Down, Up, Alt with Down and a letter open it, and Alt with Up chooses the row that the keys
  /// are on. After a key they start on the row whose words have the key `value`. `shown` tells whether its rows are there, on this glass or in
  /// a Mac's menu.
  @internal
  final ({bool shown, GlobalKey value})? select;

  /// How large the open glass is: a little less than 1 while a submenu of it is open. It draws back towards its button.
  @internal
  final double back;

  /// What lies on the open glass. It is as large as it wants to be, up to the overlay without [margin].
  final WidgetBuilder content;

  /// What lies on the glass that is always there.
  final Widget child;

  @override
  State<GlassUnfold> createState() => _GlassUnfoldState();
}

/// Whether open glass lies above the button it came out of, for rows that begin at the button. It is known once the glass has been laid out.
class UnfoldSide {
  bool _above = false;
  double _across = 0;
  final _heard = <VoidCallback>{};

  /// Whether it lies above.
  bool get above => _above;

  /// The place of it that is at what it opened from.
  Alignment get held => Alignment(_across, _above ? 1 : -1);

  // Told in the middle of a layout, after that of the rows.
  void _is(Alignment held) {
    _across = held.x;
    final above = held.y > 0;
    if (above == _above) return;
    _above = above;
    for (final heard in _heard) {
      heard();
    }
  }

  /// Calls [heard] when it changes, until [unheard].
  void hear(VoidCallback heard) => _heard.add(heard);

  /// Stops calling [heard].
  void unheard(VoidCallback heard) => _heard.remove(heard);
}

/// A column, as a sidebar is, in which a [GlassUnfold] opens towards the side of the column with more room rather than the screen's: a
/// menu from a sidebar's head stays over the sidebar, as an iPad's does.
class UnfoldColumn extends InheritedWidget {
  /// Makes [child] a column.
  const UnfoldColumn({super.key, required super.child});

  @override
  bool updateShouldNotify(UnfoldColumn oldWidget) => false;
}

// The open glass for a screen reader: a page called [name], where no [GlassRows] on it are a menu of that name. Known after the first frame.
class _OpenName extends StatefulWidget {
  const _OpenName({
    required this.name,
    required this.rows,
    required this.child,
  });

  final String? name;
  final OpenedRows rows;
  final Widget child;

  @override
  State<_OpenName> createState() => _OpenNameState();
}

class _OpenNameState extends State<_OpenName> {
  bool _page = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && widget.rows.isEmpty) setState(() => _page = true);
    });
  }

  @override
  Widget build(BuildContext context) {
    final page = _page && widget.name != null;
    return Semantics(
      container: page,
      explicitChildNodes: page,
      scopesRoute: page ? true : null,
      namesRoute: page ? true : null,
      label: page ? widget.name : null,
      child: widget.child,
    );
  }
}

class _GlassUnfoldState extends State<GlassUnfold>
    with TickerProviderStateMixin, Hovers, ClosesOnResize, StaysUnder {
  // ui_core's popover holds the keys, the focus and what a screen reader hears; the glass moves by itself. It closes once the glass has
  // folded back, and the focus goes back to the button as that starts.
  final _menu = MenuController();
  final _button = FocusNode(debugLabel: 'GlassUnfold'),
      _inside = FocusNode(
        debugLabel: 'GlassUnfold content',
        skipTraversal: true,
      );
  bool _keys =
      false; // opened by a key or a screen reader, which start on the first row
  FocusNode? _asker; // what had the focus when a button in the child asked, which gets it back
  FocusNode? _before; // what had the focus as it opened, which gets it back after a finger or a pointer
  bool _escaped = false; // whether Escape closes it
  Offset _inset = Offset.zero; // where the safe area starts, which is where the open glass is laid out
  Rect? _half; // of a screen that folds, which the button is in
  bool _ringed = false;
  late final _focus = RawFocusShown((shown) => setState(() => _ringed = shown));
  late UnfoldMotion _motion = UnfoldMotion(this)..addListener(_moved);
  // Open, or on its way out or back.
  bool get _busy => widget.open || !_motion.gone;
  late final _touched = GlassMotion(this),
      _pulled = GlassMotion(this, OpenTouchLaws.new);
  final _rows = OpenedRows();
  Offset? _from; // the finger that opens it, where it came down
  bool _slides = false; // it has gone on from there, and is now at
  Offset _at = Offset.zero;
  Timer? _resting; // until it has rested over the open menu long enough to choose the row under it
  bool _rested = false;
  GlassChange? _change, _paneChange;
  GlassLook? _look, _paneLook;
  late bool _away = widget.open;
  bool _down = false; // held, without glass

  // On its way back.
  bool get _folding => !widget.open && _away;

  // A place on the popover.
  BuildContext? _surface;

  // What was chosen may have opened a page, or left this one. A popover closes under a route, but the glass folds back all the same, over both
  // pages.
  @override
  BuildContext? get openPlace =>
      _away && !widget.pane && (_surface?.mounted ?? false) ? _surface : null;

  // An open menu folds back under an alert, as Apple's (iOS 27.2).
  @override
  void coveredChanged() {
    if (!covered || !widget.open || widget.pane) return;
    SchedulerBinding.instance
      ..addPostFrameCallback((_) {
        if (!mounted || !widget.open) return;
        widget.onOpenChanged?.call(false);
        // An app that keeps it open all the same has it closed.
        SchedulerBinding.instance
          ..addPostFrameCallback(
            (_) => mounted && widget.open ? shut(_menu) : null,
          )
          ..ensureVisualUpdate();
      })
      ..ensureVisualUpdate();
  }

  // In an app with one navigator the page that comes lies over what the page under it has opened: what is left of the menu is drawn over that
  // one too. Under an alert it stays, and a page that goes is over the other one itself.
  final _stageKey = GlobalKey();
  OverlayEntry? _above;
  void _rise() {
    final route = ModalRoute.of(context),
        stage = _stageKey.currentContext?.findRenderObject();
    if (_above != null ||
        !_folding ||
        route == null ||
        !route.isActive ||
        route.isCurrent ||
        goesOver(_here) ||
        stage is! SourceBox) {
      return;
    }
    if (_onTop(route) is! PageRoute) return;
    final over = Overlay.of(_here),
        at = boxIn(stage, over.context.findRenderObject()!);
    stage.lent = true;
    over.insert(
      _above = OverlayEntry(
        builder: (_) => Stack(
          children: [
            Positioned.fromRect(
              rect: at,
              child: IgnorePointer(child: HeldBy(stage)),
            ),
          ],
        ),
      ),
    );
  }

  static Route<Object?>? _onTop(ModalRoute<Object?> route) {
    Route<Object?>? top;
    route.navigator?.popUntil((route) {
      top = route;
      return true;
    });
    return top;
  }

  // What was chosen has opened a page or an alert, or left the page: the keyboard was on the rows, and goes to what is on top now.
  void _handOver() {
    if (!(_inside.enclosingScope?.hasFocus ?? false)) return;
    final route = ModalRoute.of(context),
        top = route == null ? null : _onTop(route);
    if (top is! ModalRoute || top.subtreeContext == null) return;
    FocusScope.of(top.subtreeContext!).requestFocus();
    FocusManager.instance.applyFocusChangesIfNeeded();
  }

  void _sink() {
    final above = _above;
    if (above == null) return;
    _above = null;
    above
      ..remove()
      ..dispose();
    if (_stageKey.currentContext?.findRenderObject()
        case final SourceBox stage) {
      stage.lent = false;
    }
  }

  // This state's own place, under what says that it [StaysOver] all.
  late BuildContext _here = context;

  // The piece of the page that is lent to this one (see [GlassUnfold.from]). A second menu asked for while the first folds back takes it over.
  SourceBox? _lent;
  // Whether that is the button's glass as it is drawn over two pages.
  bool _flies = false;
  static final _holds = Expando<_GlassUnfoldState>();
  void _lend(SourceBox? box, {bool flies = false}) {
    final had = _lent;
    if (box == had) return;
    _lent = box;
    _flies = flies;
    if (had != null && _holds[had] == this) {
      _holds[had] = null;
      had.lent = false;
    }
    if (box == null) return;
    final other = _holds[box];
    _holds[box] = this;
    box.lent = true;
    other?._ends();
    _watch();
  }

  // While its page goes, or another comes, the button's glass is drawn over both: this one.
  void _into(GlassSourceBox glass) {
    if (mounted && _folding) _lend(glass, flies: true);
  }

  // The page may put another one in its place while the menu is out, as after a change of what the button shows.
  void _watch() => SchedulerBinding.instance.addPostFrameCallback((_) {
    final lent = _lent;
    if (!mounted || lent == null) return;
    if (lent.attached || !widget.open) return _watch();
    _lend(widget.from!());
  });

  // Before the frame is painted from which this one is gone: [dispose] comes after it.
  @override
  void deactivate() {
    _lend(null);
    super.deactivate();
  }

  final _place = GlobalKey(), _dropPlace = GlobalKey();

  @override
  void initState() {
    super.initState();
    if (widget.open) {
      WidgetsBinding.instance.addPostFrameCallback(
        (_) => mounted && widget.open ? _go() : null,
      );
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _touched.watch(context);
    if (!(ModalRoute.isCurrentOf(context) ?? true)) {
      SchedulerBinding.instance.addPostFrameCallback(
        (_) => mounted ? _rise() : null,
      );
    }
    // Nothing moves on a page that isn't shown any more.
    if (!TickerMode.valuesOf(context).enabled && _folding) {
      SchedulerBinding.instance.addPostFrameCallback(
        (_) => mounted && _folding ? _ends() : null,
      );
    }
    if (!widget.pane) return;
    // The page beside it is laid out anew as the window changes size or a keyboard comes.
    final at = (
      MediaQuery.sizeOf(context),
      MediaQuery.viewInsetsOf(context),
      MediaQuery.paddingOf(context),
    );
    if (_window != null && at != _window) {
      SchedulerBinding.instance.addPostFrameCallback((_) {
        if (mounted && widget.open && _away) _follow();
      });
    }
    _window = at;
  }

  (Size, EdgeInsets, EdgeInsets)? _window;

  void _follow() {
    final (from, inset) = _measured(_ownBox!);
    if (inset != _inset) setState(() => _inset = inset);
    _motion.follow(from);
  }

  // Where [box] lies from where the open glass is laid out, and where that starts.
  (Rect, Offset) _measured(RenderBox box) {
    final safe = paddingOver(_here) + insetsOver(_here),
        more = RawPopoverPadding.of(_here),
        at = placeOf(box, _here),
        half = _half = halfAt(_here, at.center),
        inset = Offset(
          math.max(safe.left + more.left, half?.left ?? 0),
          math.max(safe.top + more.top, half?.top ?? 0),
        );
    return (at.shift(-inset), inset);
  }

  @override
  void didUpdateWidget(GlassUnfold old) {
    super.didUpdateWidget(old);
    if (widget.open != old.open) {
      _go();
    } else if (!widget.open && _away) {
      // The app may take a moment over what was chosen, and only then say it on the button.
      _aim();
    }
  }

  @override
  void closeForResize() {
    if (widget.open && !widget.pane) widget.onOpenChanged?.call(false);
  }

  void _go() {
    final moves = Moves.of(context);
    if (widget.open) {
      _sink();
      if (_flies) _lend(null);
      _escaped = false;
      if (!_inside.hasFocus) _before = FocusManager.instance.primaryFocus;
      if (widget.pane) _keys = _button.hasFocus && !_pointed;
      final box = _place.currentContext!.findRenderObject()! as RenderBox,
          stage = overlayOver(_here).context.findRenderObject()! as RenderBox;
      _inset = _measured(box).$2;
      final column = context
          .getElementForInheritedWidgetOfExactType<UnfoldColumn>()
          ?.findRenderObject();
      final piece = widget.from?.call(),
          from = piece ?? box,
          back = piece == null ? null : _holds[piece];
      void sets() => _motion
        ..sourceSize = from.size
        ..unfold(
          boxIn(from, stage).shift(-_inset),
          moves,
          column: column is RenderBox && column.hasSize
              ? boxIn(column, stage).shift(-_inset)
              : null,
        );
      if (back == null) sets();
      if (_menu.isOpen) {
        // Opened as it was asked for, or back out while it folded home: the glass goes over to it now.
        _away = true;
        _enter();
      } else {
        // Opened by the app: an overlay may not open while widgets are built, so the glass goes over to it in the next frame.
        SchedulerBinding.instance.addPostFrameCallback((_) {
          if (!mounted || !widget.open) return;
          _menu.open();
          if (back != null) {
            _goOnFrom(back);
            sets();
          }
          if (piece != null && piece.attached) _lend(piece);
          setState(() => _away = true);
          _enter();
        });
      }
    } else {
      _pulled.darken();
      _entered = false;
      final escaped = _escaped;
      _escaped = false;
      // Once nothing in the menu holds the keyboard any more, it goes back: to the button after a key or a screen reader opened it, and after a
      // finger or a pointer to what had it before, or nowhere, as a touch moves no focus on an iPad. Where nothing had it and Escape closes it,
      // somebody is at the keys: the button has it then.
      SchedulerBinding.instance.addPostFrameCallback((_) {
        if (!mounted || widget.open || !_menu.isOpen) return;
        // Another page has it now.
        if (!(ModalRoute.isCurrentOf(context) ?? true)) return _handOver();
        // The page beside a pane has it, where someone has gone on there.
        if (widget.pane && !_inside.hasFocus) return;
        final before = _before is FocusScopeNode ? null : _before,
            back = _keys && !widget.pane
                ? (widget.button ? _button : _asker)
                : before == null && escaped && widget.button
                ? _button
                : before;
        if (back != null && back.context != null && back.canRequestFocus) {
          if (back.hasPrimaryFocus) return;
          back.requestFocus();
        } else if (_inside.hasFocus) {
          // Out to the page's own scope, so that the popover gives it to no key of its own as it shuts.
          FocusScope.of(context).requestScopeFocus();
        } else {
          return;
        }
        FocusManager.instance.applyFocusChangesIfNeeded();
      });
      // Into it where it lies now, as the page may have changed under the menu.
      final RenderBox? now;
      if (_lent == null) {
        now = _ownBox;
      } else {
        final piece = widget.from!();
        _lend(piece);
        now = piece;
      }
      if (now == null) return _motion.vanish(moves);
      _motion
        ..sourceSize = now.size
        ..fold(moves, to: placeOf(now, _here).shift(-_inset));
      _aim();
    }
  }

  // What was chosen may have put something else in the button's place, as Select in a bar's menu puts Done there. That is laid out only
  // now.
  void _aim() => SchedulerBinding.instance.addPostFrameCallback((_) {
    final now = _ownBox;
    if (!mounted || widget.open || !_away || _lent != null) return;
    if (now == null || !now.hasSize || now.size == _motion.sourceSize) return;
    _motion.home(placeOf(now, _here).shift(-_inset), now.size);
  });

  RenderBox? get _ownBox =>
      _place.currentContext?.findRenderObject() as RenderBox?;

  // What it goes back into, while it does; but not yet where that has just become another one (see [_aim]).
  RenderBox? get _goesInto {
    if (widget.open || !_away) return null;
    if (_lent != null || widget.from != null) return _lent;
    final own = _ownBox;
    return own != null && own.hasSize && own.size != _motion.sourceSize
        ? null
        : own;
  }

  void _moved() {
    _pulled.anchor = _motion.anchor;
    if (_slides && widget.open && _motion.there) _pull();
    if (!_away) return;
    // With the page that it lies on it has left the screen on the way.
    final lent = _lent,
        left =
            !widget.open &&
            lent != null &&
            (_flies ? !lent.attached : widget.from!() == null);
    if (_motion.gone || left) return _ends();
    if (_flies) _motion.along(placeOf(lent!, _here).shift(-_inset));
  }

  // Asked for again while the first menu folds back into the same button, it goes on from where that is, as a button's own menu turns round.
  void _goOnFrom(_GlassUnfoldState other) {
    if (!other.mounted || other._motion.gone) return;
    final its = other._motion..removeListener(other._moved),
        own = _motion..removeListener(_moved);
    _motion = its
      ..goOnWith(this)
      ..addListener(_moved);
    other._motion = own
      ..goOnWith(other)
      ..addListener(other._moved);
  }

  // Wherever it is on its way back.
  void _ends() {
    _lend(null);
    _sink();
    if (_away) setState(() => _away = false);
    widget.onGone?.call();
    SchedulerBinding.instance.addPostFrameCallback(
      (_) => mounted && !widget.open && _menu.isOpen ? shut(_menu) : null,
    );
  }

  @override
  void dispose() {
    _sink();
    _resting?.cancel();
    _inside.dispose();
    _button.dispose();
    _focus.dispose();
    _motion.dispose();
    _touched.dispose();
    _pulled.dispose();
    _change?.dispose();
    _paneChange?.dispose();
    super.dispose();
  }

  void _hold(Offset at) {
    _from = at;
    _askFor(keys: false);
  }

  // The same where the menu comes under a finger that has long been there. As on an iPhone, lifted soon it leaves the menu open, and after a
  // rest it chooses the row that has come under it: held .6 s Back's menu stays, held .8 s one is on the page before.
  void _holdBack(Offset at) {
    _hold(_at = at);
    _resting = Timer(
      const Duration(milliseconds: 300),
      () => _rested = _from != null,
    );
  }

  // Asks the app to open it. The overlay opens at once, outside a build, so that the glass can go over to it in the frame that the app opens
  // it in; it closes again if the app doesn't.
  void _askFor({required bool keys}) {
    _asker = widget.button ? null : FocusManager.instance.primaryFocus;
    if (widget.onOpenChanged != null) _ask(keys: keys);
  }

  void _ask({required bool keys}) {
    _keys = keys;
    if (!widget.open && !_menu.isOpen) _menu.open();
    widget.onOpenChanged?.call(true);
    SchedulerBinding.instance
      ..addPostFrameCallback(
        (_) => mounted && !widget.open && !_away && _menu.isOpen
            ? _menu.close()
            : null,
      )
      ..ensureVisualUpdate();
  }

  // The keyboard goes in once the rows are there: after a key or a screen reader onto the row of a picker's value or else the first one,
  // otherwise onto the menu itself, so that the arrows go from there.
  void _enter([int tries = 60]) {
    SchedulerBinding.instance
      ..addPostFrameCallback((_) {
        if (!mounted || !widget.open) return;
        // The rows are built again as the glass shows up.
        if (_inside.context == null || !_motion.there) {
          return tries > 0 ? _enter(tries - 1) : null;
        }
        final rows = !_keys
            ? const <FocusNode>[]
            : _inside.traversalDescendants.where(
                (node) => node.canRequestFocus && !node.skipTraversal,
              );
        final value = widget.select?.value;
        final first = value == null
            ? null
            : rows.where((node) => _isRow(node, value)).firstOrNull;
        (first ?? rows.firstOrNull ?? _inside).requestFocus();
        if (widget.pane) setState(() => _entered = true);
      })
      ..ensureVisualUpdate();
  }

  // The keys of a closed select, round its button alone: the rows on the open glass aren't in it.
  Widget _selectKeys({required bool button, required Widget child}) =>
      switch (widget.select) {
        null => child,
        final select => RawSelectKeys(
          isOpen: select.shown,
          onOpen: button ? () => _ask(keys: true) : null,
          child: child,
        ),
      };

  // Whether [node] is of the row whose words have the key [words].
  static bool _isRow(FocusNode node, GlobalKey words) {
    final row = words.currentContext?.findAncestorWidgetOfExactType<GlassRow>();
    return row != null &&
        row == node.context?.findAncestorWidgetOfExactType<GlassRow>();
  }

  // The keyboard has gone into the open pane, and doesn't find what it came out of any more.
  bool _entered = false;

  // A finger or a mouse has just pressed a button on the glass that is always there: the app opens it in the next frame.
  bool _pointed = false;
  void _point() => _pointed = true;
  void _unpoint() => SchedulerBinding.instance
    ..addPostFrameCallback((_) => _pointed = false)
    ..ensureVisualUpdate();

  // What lies on the glass that is always there, of a pane: out of reach while that is open.
  Widget _under(Widget child) => !widget.pane
      ? child
      : ExcludeSemantics(
          excluding: widget.open,
          child: KeyboardGate(
            open: !widget.open || !_entered,
            child: IgnorePointer(
              ignoring: widget.open,
              child: Listener(
                onPointerDown: (_) => _point(),
                onPointerUp: (_) => _unpoint(),
                onPointerCancel: (_) => _unpoint(),
                child: child,
              ),
            ),
          ),
        );

  // A finger takes an open pane back to where it came from: ours, after 80 points, or 10 of a quick swipe.
  Widget _swept(Widget child) => !widget.pane
      ? child
      : Semantics(
          container: true,
          explicitChildNodes: true,
          label: widget.semanticLabel,
          child: GlassMotionScope(
            motion: _pulled,
            child: GestureDetector(
              // Also where nothing lies on it.
              behavior: HitTestBehavior.opaque,
              excludeFromSemantics: true,
              supportedDevices: const {
                PointerDeviceKind.touch,
                PointerDeviceKind.stylus,
                PointerDeviceKind.invertedStylus,
              },
              onVerticalDragStart: (_) => _swiped = 0,
              onVerticalDragUpdate: (details) => _swiped += details.delta.dy,
              onVerticalDragEnd: (details) {
                final home = _motion.anchor.y < 0 ? -1 : 1,
                    fast = details.velocity.pixelsPerSecond.dy * home;
                if (_swiped * home > (fast > 300 ? 10 : 80)) {
                  widget.onOpenChanged?.call(false);
                }
              },
              child: child,
            ),
          ),
        );
  double _swiped = 0;

  void _slide(Offset at) {
    final from = _from;
    if (from == null) return;
    _at = at;
    _slides = _slides || (at - from).distance > 10;
    if (_slides && widget.open) _pull();
  }

  void _pull() {
    _rows.point(_at);
    final box = _dropPlace.currentContext?.findRenderObject();
    if (box is! RenderBox) return;
    final on = box.globalToLocal(_at);
    _pulled
      ..press(-1, on)
      ..move(-1, on);
  }

  void _letGo(Offset at) {
    final slid = (_slides || _rested) && widget.open;
    _lose();
    if (slid) _rows.choose(at);
  }

  void _lose() {
    if (_from == null) return;
    _from = null;
    _slides = _rested = false;
    _resting?.cancel();
    _rows.leave();
    _pulled.release(-1);
  }

  // A finger opens it by a tap or by resting on it, a mouse also by pulling, or by its press ([GlassUnfold.pressed]).
  late final _gestures = <Type, GestureRecognizerFactory>{
    MenuPress: _press(
      opens: () => widget.pressed && widget.onOpenChanged != null,
      hold: _hold,
      unfold: () => this,
    ),
    TapGestureRecognizer:
        GestureRecognizerFactoryWithHandlers<TapGestureRecognizer>(
          TapGestureRecognizer.new,
          (r) => r.onTap = () => _ask(keys: false),
        ),
    LongPressGestureRecognizer:
        GestureRecognizerFactoryWithHandlers<LongPressGestureRecognizer>(
          () => LongPressGestureRecognizer(duration: _rests(context)),
          (r) => r
            ..onLongPressStart = ((e) => _hold(e.globalPosition))
            ..onLongPressMoveUpdate = ((e) => _slide(e.globalPosition))
            ..onLongPressEnd = ((e) => _letGo(e.globalPosition)),
        ),
    PanGestureRecognizer:
        GestureRecognizerFactoryWithHandlers<PanGestureRecognizer>(
          () => PanGestureRecognizer(
            supportedDevices: const {PointerDeviceKind.mouse},
          ),
          (r) => r
            ..dragStartBehavior = DragStartBehavior.down
            ..onStart = ((e) => _hold(e.globalPosition))
            ..onUpdate = ((e) => _slide(e.globalPosition))
            ..onEnd = ((e) => _letGo(e.globalPosition)),
        ),
  };

  // The same for a button that does something else when it is tapped ([GlassUnfold.acts]), as [UnfoldHold.late] round one in its child.
  late final _gesturesOfTwo = <Type, GestureRecognizerFactory>{
    MenuPress: _press(
      first: false,
      opens: () => widget.onOpenChanged != null,
      hold: _hold,
      unfold: () => this,
    ),
    TapGestureRecognizer:
        GestureRecognizerFactoryWithHandlers<TapGestureRecognizer>(
          TapGestureRecognizer.new,
          (r) => r.onTap = () => widget.acts?.call(),
        ),
    LongPressGestureRecognizer: _restsLate(
      rest: kLongPressTimeout,
      hold: _hold,
      unfold: () => this,
    ),
  };

  // The glass that is always there, while the other one is too.
  Widget _source(GlassLook look, double dpr, Moves moves) => GlassPane(
    look: look,
    shape: _shape,
    dpr: dpr,
    touch: moves.touch(widget.touch),
    motion: _touched,
    change: _change,
    share: _motion.sourceShare,
    // The keyboard's ring comes home with what is on the button.
    child: UnfoldWords(
      motion: _motion,
      look: _motion.sourceWords,
      dpr: dpr,
      child: Ring(
        shown: widget.button && _ringed && !widget.open,
        shape: _shape,
        child: OnPane(
          look: look,
          child: _AsAtHome(home: () => _ownBox, child: widget.child),
        ),
      ),
    ),
  );

  Widget _drop(GlassLook look, double dpr, Moves moves, Widget? content) {
    final radius = _motion.radius(
      (widget._asPopover ? popoverShapeAt(context) : widget.openShape).radius ??
          double.infinity,
    );
    return AnimatedScale(
      scale: widget.back,
      alignment: _motion.anchor,
      duration: moves == Moves.none
          ? Duration.zero
          : const Duration(milliseconds: 150),
      child: Visibility.maintain(
        // Not seen before it is known how large it will be.
        visible: _motion.there,
        child: GlassPane(
          key: _dropPlace,
          look: look,
          shape: GlassShape.rounded(radius),
          dpr: dpr,
          touch: widget.open ? moves.touch(const GlassTouch()) : null,
          motion: _pulled,
          change: _paneChange,
          drop: _motion.moving ? _motion.drop(dark: look.dark) : null,
          share: _motion.share,
          // A tap on it isn't one beside it.
          child: Listener(
            behavior: HitTestBehavior.opaque,
            child: UnfoldWords(
              motion: _motion,
              look: _motion.words,
              dpr: dpr,
              radius: radius,
              content: true,
              below: widget.below,
              past: widget.past,
              way: Directionality.of(context),
              side: widget.side,
              child: content == null
                  ? null
                  : OnPane(
                      look: look,
                      panel: look.thin > 0,
                      child: _swept(content),
                    ),
            ),
          ),
        ),
      ),
    );
  }

  // The words alone, on the page: fainter while held, as a plain button's.
  // What is on the button; a screen reader hears the button's name in place of its words when it is given one.
  Widget get _named => ExcludeSemantics(
    excluding: widget.button && widget.semanticLabel != null,
    child: widget.child,
  );

  // In place of a button of its own there is nothing, but words that are lent as they come home. Lent glass is drawn with the open glass.
  Widget _home() => KeyedSubtree(
    key: _place,
    child: GoesWith(
      motion: _motion,
      piece: () => _goesInto,
      from: () => Offset.zero,
      child: _Homing(
        key: ObjectKey(_motion),
        motion: _motion,
        away: _away,
        open: widget.open,
        lent: true,
        child: switch (_lent) {
          null || GlassSourceBox() => null,
          final words => FittedBox(
            fit: BoxFit.fill,
            child: SizedBox.fromSize(size: words.size, child: HeldBy(words)),
          ),
        },
      ),
    ),
  );

  Widget _bare(bool button) {
    void up() => mounted && _down ? setState(() => _down = false) : null;
    return KeyedSubtree(
      key: _place,
      child: Listener(
        // All of the button answers, not its words alone.
        behavior: button
            ? HitTestBehavior.opaque
            : HitTestBehavior.deferToChild,
        onPointerDown: button ? (_) => setState(() => _down = true) : null,
        onPointerUp: (_) => up(),
        onPointerCancel: (_) => up(),
        child: _Homing(
          motion: _motion,
          away: _away,
          open: widget.open,
          beside: widget.button && _ringed ? 8 + Ring.wide : 0,
          // The keyboard's ring lies round the words and clear of them, as they run to the button's ends (a menu picker's value). It goes along
          // with them.
          child: Ring.along(
            shown: widget.button && _ringed,
            // Ours: 8 points out from the words on each side, a ring round them 5.
            outline: (size, {required round}) => _shape.path(
              widget.framed
                  ? Offset.zero & size
                  : EdgeInsets.symmetric(
                      horizontal: round ? 5 : 8,
                      vertical: round ? 0 : widget.ringRoom,
                    ).inflateRect(Offset.zero & size),
            ),
            child: Strength(
              strength: _down && !widget.framed ? .3 : 1,
              child: _named,
            ),
          ),
        ),
      ),
    );
  }

  // Until it can be read a press on it does nothing.
  Widget _unread({required bool on, required Widget child}) => !on
      ? child
      : TooSoon(when: () => !_motion.readable, rows: _rows, child: child);

  // What lies in the overlay while it is open, and while it folds back.
  Widget _stageOf(
    BuildContext context,
    Size room,
    GlassLook look,
    GlassLook pane,
    double dpr,
    Moves moves,
  ) => !_away
      ? const SizedBox.shrink()
      // On its way back a tap goes to what is under it: the button can open it again.
      : WordsSource(
          key: _stageKey,
          child: IgnorePointer(
            ignoring: !widget.open,
            // Beside a pane the page stays in use.
            child: _unread(
              on: !widget.pane,
              child: SizedBox.expand(
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    if (!widget.pane)
                      Positioned.fill(
                        child: BesideOpen(
                          open: widget.open,
                          onLeave: () => widget.onOpenChanged?.call(false),
                        ),
                      ),
                    // The glass is laid out where the safe area of its button starts.
                    Positioned.fromRect(
                      rect: roomFrom(
                        _inset,
                        overlayOrigin(context),
                        room,
                        _half,
                      ),
                      child: GoesWith(
                        motion: _motion,
                        piece: () => _goesInto,
                        from: () => _motion.from.topLeft,
                        child: ListenableBuilder(
                          listenable: _motion,
                          builder: (context, content) => UnfoldStage(
                            motion: _motion,
                            margin: EdgeInsets.all(widget.margin),
                            alike: switch (_lent) {
                              GlassSourceBox(look: final its, :final share) =>
                                share == null &&
                                    its.kind == pane.kind &&
                                    its.dark == pane.dark,
                              _ => true,
                            },
                            source: switch (_lent) {
                              final GlassSourceBox glass => () => UnfoldSource(
                                motion: _motion,
                                source: glass,
                              ),
                              _ when widget.bare || widget.from != null => null,
                              _ => () => _source(look, dpr, moves),
                            },
                            drop: () => _drop(pane, dpr, moves, content),
                          ),
                          // Folding back, nothing in it takes the focus.
                          child: ExcludeFocus(
                            excluding: !widget.open,
                            child: Focus(
                              focusNode: _inside,
                              includeSemantics: false,
                              child: ExcludeSemantics(
                                excluding: !widget.open,
                                child: RepaintBoundary(
                                  child: RowsScope(
                                    opened: _rows,
                                    label: widget.semanticLabel,
                                    // What opens takes the app's size of text, not the cap a bar puts on its own keys: a menu from a sidebar's head
                                    // grows as the same menu does on a page.
                                    child: MediaQuery(
                                      data: MediaQuery.of(context).copyWith(
                                        textScaler: glassScreenText(context),
                                      ),
                                      child: _OpenName(
                                        name: widget.button
                                            ? widget.semanticLabel
                                            : null,
                                        rows: _rows,
                                        child: _unread(
                                          on: widget.pane,
                                          child: Builder(
                                            builder: widget.content,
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
                  ],
                ),
              ),
            ),
          ),
        );

  @override
  Widget build(BuildContext context) => StaysOver(
    stays: _folding,
    child: Builder(
      builder: (context) => NearTap(
        on: widget.near && !widget.open && widget.onOpenChanged != null,
        child: _built(_here = context),
      ),
    ),
  );

  Widget _built(BuildContext context) => placedGlass(
    context,
    widget.shape,
    builder: (shape) {
      _shape = shape;
      return _build(context);
    },
  );

  // The outline of the button where it lies.
  late GlassShape _shape;

  Widget _build(BuildContext context) {
    final look = lookOf(
          context,
          widget.kind,
          widget.brightness,
          widget.tint,
          null,
          widget.fade,
        ),
        dpr = MediaQuery.devicePixelRatioOf(context),
        moves = Moves.of(context),
        before = _look,
        choose = widget.onOpenChanged,
        acts = widget.acts,
        showMenu = RawWidgetsLocalizations.of(context).showMenuTooltip,
        button = widget.button && (choose != null || acts != null);
    _look = look;
    if (before != null && before != look) {
      (_change ??= GlassChange(
        this,
      )).go(before, look, still: moves == Moves.none);
    }
    // Unfolded, it is a large pane, a menu's (see GlassPanel).
    final back = !widget.open,
        pane = lookOf(
          context,
          widget.kind,
          widget.brightness,
          back ? widget.tint : null,
          .75,
          back ? widget.fade : null,
        ),
        paneBefore = _paneLook;
    _paneLook = pane;
    if (paneBefore != null && paneBefore != pane) {
      (_paneChange ??= GlassChange(
        this,
      )).go(paneBefore, pane, still: moves == Moves.none);
    }
    final media = widget.pane ? MediaQuery.of(context) : null;
    Widget inWindow(Widget child) =>
        media == null ? child : MediaQuery(data: media, child: child);
    Widget anchored(Widget child) =>
        _selectKeys(button: button, child: inWindow(child));
    final popover = RawPopover(
      controller: _menu,
      useRootOverlay: goesOver(context),
      trigger: RawPopoverTrigger.manual,
      arrowKeyNavigation: !widget.pane,
      // Until it is measured what Tab does in a menu of Apple's, it goes from row to row.
      tabCloses: false,
      // Android's back closes what lies over the page first; elsewhere the page has its own way back beside a pane. As it folds back the page
      // can go again at once.
      holdsBack:
          !(_away && !widget.open) &&
          (!widget.pane || defaultTargetPlatform == TargetPlatform.android),
      loopsFocus: !widget.pane,
      // Its scope takes the keyboard only so; where in it is said in [_enter].
      focusOnOpen: widget.pane,
      // As it folds back the page is heard again at once, and what folds no longer. Closed it is as while open, so that nothing changes on the
      // page as it opens.
      blockSemantics: widget.pane || _away && !widget.open ? false : null,
      // A tap beside it only closes it, wherever it lands, as an iPad's menu does: the row under it is not pressed.
      // On its way back one counts again.
      consumeOutsideTaps: widget.open && !widget.pane,
      motion: RawMotion.none,
      placement: const RawPopoverPlacement(
        matchAnchorWidth: false,
        margin: 0,
        flip: false,
      ),
      // Over the whole overlay, so that a tap anywhere beside the glass lands on it: beside a page in a split view, on its sidebar too.
      positionDelegate: (c) => c.bounds.topLeft,
      // Escape, a press beside it, the system's back: the app decides.
      onOpenChangeRequested: (request) {
        // A press on a page that stays in use is the page's.
        if (widget.pane && request.reason == RawOpenChangeReason.outsidePress) {
          return false;
        }
        // So is Escape while the keyboard is there: refused here, it goes on to the page.
        if (widget.pane &&
            request.reason == RawOpenChangeReason.escape &&
            !_inside.hasFocus &&
            !_button.hasFocus) {
          return false;
        }
        if (request.open != widget.open) {
          _escaped = request.reason == RawOpenChangeReason.escape;
          // An app that keeps it open closes it for another reason later.
          SchedulerBinding.instance
            ..addPostFrameCallback((_) => _escaped = false)
            ..scheduleFrame();
          choose?.call(request.open);
        }
        return false;
      },
      // Closed by the popover itself, as when a route covers it: the glass is gone with it.
      onOpenChanged: (on) {
        if (on) return;
        if (widget.open) choose?.call(false);
        _lend(null);
        _sink();
        if (_away) {
          _motion.fold(Moves.none);
          setState(() => _away = false);
          widget.onGone?.call();
        }
      },
      overlayBuilder: (_, info) => OverScreen(
        builder: (context) {
          _surface = context;
          final all = inWindow(
            _stageOf(context, info.maxSize, look, pane, dpr, moves),
          );
          return _away ? widget.round?.call(all) ?? all : all;
        },
      ),
      anchorBuilder: (context, _) => anchored(
        Semantics(
          container: true,
          explicitChildNodes: !widget.button,
          button: widget.button,
          label: widget.button ? widget.semanticLabel : null,
          expanded: widget.button && acts == null ? widget.open : null,
          onTap: !button ? null : acts ?? () => _ask(keys: true),
          // What a hold does is among what it can do, by name.
          onLongPress: button && acts != null && choose != null
              ? () => _ask(keys: true)
              : null,
          onLongPressHint: acts == null ? null : showMenu,
          customSemanticsActions: {
            if (button && acts != null && choose != null)
              CustomSemanticsAction(label: showMenu): () => _ask(keys: true),
          },
          child: FocusableActionDetector(
            focusNode: _button,
            enabled: button,
            shortcuts: button
                ? {
                    const SingleActivator(LogicalKeyboardKey.enter):
                        const ActivateIntent(),
                    const SingleActivator(LogicalKeyboardKey.space):
                        const ActivateIntent(),
                    if (acts != null && choose != null)
                      const SingleActivator(LogicalKeyboardKey.arrowDown):
                          const ShowMenuIntent(),
                  }
                : const {},
            actions: button
                ? {
                    ActivateIntent: RawPressAction<ActivateIntent>(
                      acts ?? () => _ask(keys: true),
                    ),
                    ShowMenuIntent: RawPressAction<ShowMenuIntent>(
                      () => _ask(keys: true),
                    ),
                  }
                : const {},
            onFocusChange: _focus.onFocusChange,
            mouseCursor: button ? SystemMouseCursors.click : MouseCursor.defer,
            child: MouseRegion(
              onEnter: (_) => follow({if (button) WidgetState.hovered}),
              onExit: (_) => follow(const {}),
              child: Listener(
                onPointerCancel: (_) => _lose(),
                child: RawGestureDetector(
                  excludeFromSemantics: true,
                  behavior: button
                      ? HitTestBehavior.opaque
                      : HitTestBehavior.deferToChild,
                  gestures: !button
                      ? const {}
                      : acts == null
                      ? _gestures
                      // Without a menu a long press is a tap.
                      : {
                          for (final MapEntry(:key, :value)
                              in _gesturesOfTwo.entries)
                            if (choose != null || key == TapGestureRecognizer)
                              key: value,
                        },
                  child: Visibility.maintain(
                    visible: !_away || widget.bare || widget.from != null,
                    child: widget.from != null
                        ? _home()
                        : widget.bare
                        ? _bare(button)
                        : GlassPane(
                            key: _place,
                            look: look,
                            shape: _shape,
                            dpr: dpr,
                            touch: moves.touch(widget.touch),
                            motion: _touched,
                            change: _change,
                            child: GlassMotionScope(
                              motion: _touched,
                              child: PointerShade(
                                over: hover,
                                path: (size) => _shape.path(Offset.zero & size),
                                color: button
                                    ? shadeOver(
                                        (widget.brightness ??
                                                    MediaQuery.platformBrightnessOf(
                                                      context,
                                                    )) ==
                                                Brightness.dark
                                            ? 1
                                            : 0,
                                        dyed: look.tint != null,
                                        bar: inGlassBar(context),
                                      )
                                    : const Color(0x00000000),
                                child: Ring(
                                  shown: widget.button && _ringed,
                                  shape: _shape,
                                  child: Faint(
                                    off:
                                        !button &&
                                        choose == null &&
                                        !widget.pane,
                                    child: OnPane(
                                      look: look,
                                      child: _under(_named),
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
    // A window that changes size closes every popover. A pane goes on beside its page: its popover doesn't hear of it.
    return media == null
        ? popover
        : MediaQuery(
            data: media.copyWith(size: Size.zero),
            child: popover,
          );
  }
}

/// Bare words, which come home with the glass that folds into them, as an iPhone list's menu picker's value does: faint and small at 200 ms
/// after a tap beside the menu, whole by 400. They are gone while it is open, and back for good once it has folded.
///
/// They are painted anew for each step and built for none: where a page is built in a LayoutBuilder, a widget on it that builds again has all
/// of the page laid out and painted again, and all glass on it takes a new picture of it.
class _Homing extends SingleChildRenderObjectWidget {
  const _Homing({
    super.key,
    required this.motion,
    required this.away,
    required this.open,
    this.lent = false,
    this.beside = 0,
    super.child,
  });

  final UnfoldMotion motion;
  final bool away, open;

  /// How far a ring round the words goes out over them.
  final double beside;

  /// Whether the words lie on the page elsewhere, and here only on their way.
  final bool lent;

  @override
  _RenderHoming createRenderObject(BuildContext context) =>
      _RenderHoming(motion, lent: lent)
        ..set(away: away, open: open, beside: beside);

  @override
  void updateRenderObject(BuildContext context, _RenderHoming renderObject) =>
      renderObject.set(away: away, open: open, beside: beside);
}

class _RenderHoming extends RenderProxyBox {
  _RenderHoming(this._motion, {required this.lent});

  final UnfoldMotion _motion;
  final bool lent;
  bool _away = false, _open = false;
  double _beside = 0;

  void set({required bool away, required bool open, required double beside}) {
    if (away == _away && open == _open && beside == _beside) return;
    if (away != _away) markNeedsCompositingBitsUpdate();
    _away = away;
    _open = open;
    _beside = beside;
    markNeedsPaint();
  }

  // On its way it has a layer of its own, so that the page keeps what it has painted.
  @override
  bool get isRepaintBoundary => _away;

  void _step() {
    if (_away && !_open) markNeedsPaint();
  }

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    _motion.addListener(_step);
  }

  @override
  void detach() {
    _motion.removeListener(_step);
    super.detach();
  }

  @override
  bool paintsChild(RenderBox child) =>
      _away ? !_open && _motion.sourceThere : !lent;

  @override
  void paint(PaintingContext context, Offset offset) {
    final child = this.child;
    if (child == null || !paintsChild(child)) return;
    if (!_away) return super.paint(context, offset);
    // Without the glass under them, at the size they keep while it grows; plain layers, as they lie on the page.
    final look = _motion.sourceWords,
        scale = look.scale * _motion.source,
        middle = size.center(Offset.zero),
        to = middle + _motion.sourceShift,
        turn = Matrix4.translationValues(to.dx, to.dy, 0)
          ..scaleByDouble(scale, scale, 1, 1)
          ..translateByDouble(-middle.dx, -middle.dy, 0, 1),
        share = look.share * (_motion.sourceShare?.words ?? 1),
        blur = Soft.points(look.blur, scale);
    context.pushTransform(
      true,
      offset,
      turn,
      (context, offset) => context.pushOpacity(
        offset,
        (255 * share).round().clamp(0, 255),
        // Cut where the blur ends: glass that lies elsewhere needs no new picture for it.
        (context, offset) => context.pushClipRect(
          true,
          offset,
          (Offset.zero & size).inflate(3 * look.blur + _beside + 1),
          (context, offset) => blur > .05
              ? context.pushLayer(
                  ImageFilterLayer(
                    imageFilter: Soft.filter(blur, scale),
                    offset: offset,
                  ),
                  super.paint,
                  Offset.zero,
                )
              : super.paint(context, offset),
        ),
      ),
    );
  }
}

// What is on the button, laid out with the room it has there on the page, whatever size the glass under it has on its way: where it has
// just changed, the glass is still as large as with the words before.
class _AsAtHome extends SingleChildRenderObjectWidget {
  const _AsAtHome({required this.home, required super.child});

  final ValueGetter<RenderBox?> home;

  @override
  _RenderAsAtHome createRenderObject(BuildContext context) =>
      _RenderAsAtHome(home);

  @override
  void updateRenderObject(BuildContext context, _RenderAsAtHome renderObject) =>
      renderObject.home = home;
}

class _RenderAsAtHome extends RenderShiftedBox {
  _RenderAsAtHome(this.home) : super(null);

  ValueGetter<RenderBox?> home;

  @override
  void performLayout() {
    size = constraints.biggest;
    final child = this.child, own = home();
    if (child == null) return;
    child.layout(
      own != null && own.hasSize ? own.constraints : constraints,
      parentUsesSize: true,
    );
    (child.parentData! as BoxParentData).offset =
        size.center(Offset.zero) - child.size.center(Offset.zero);
  }
}

/// A piece of glass as it comes out of another one or goes back into it, and that one while it can be seen. They run into each other where they
/// overlap.
class UnfoldStage extends StatelessWidget {
  /// Shows them as [motion] says now: build it anew as that moves.
  const UnfoldStage({
    super.key,
    required this.motion,
    required this.margin,
    this.source,
    required this.drop,
    this.alike = true,
  });

  /// How they move.
  final UnfoldMotion motion;

  /// How far the open piece keeps from the sides.
  final EdgeInsets margin;

  /// The glass it comes from, at the size it has at rest; none when null, as for words without glass.
  final ValueGetter<Widget>? source;

  /// The glass that opens, with an [UnfoldWords] on it that lays out its content.
  final ValueGetter<Widget> drop;

  /// Whether both are of one kind and brightness. Others don't run into each other.
  final bool alike;

  @override
  Widget build(BuildContext context) {
    final stage = CustomMultiChildLayout(
      delegate: _Stage(motion, margin),
      children: [
        if (source case final source? when motion.sourceThere)
          LayoutId(id: 0, child: _shifted(motion, source())),
        if (motion.there || !motion._placed) LayoutId(id: 1, child: drop()),
      ],
    );
    return motion.flows && alike
        ? GlassGroup.melting(melt: motion.melt, child: stage)
        : stage;
  }
}

// The glass a piece comes out of, as far as it is there now and how far from its place.
Widget _shifted(UnfoldMotion motion, Widget source) {
  final k = motion.source * motion._drawn, at = motion.sourceShift;
  return IgnorePointer(
    child: ExcludeSemantics(
      child: Transform(
        alignment: Alignment.center,
        transform: Matrix4.diagonal3Values(k, k, 1)
          ..setTranslationRaw(at.dx, at.dy, 0),
        child: source,
      ),
    ),
  );
}

/// Glass of the page that another piece comes out of, as [motion] shows it now.
class UnfoldSource extends StatelessWidget {
  /// Shows [source].
  const UnfoldSource({super.key, required this.motion, required this.source});

  /// How it moves.
  final UnfoldMotion motion;

  /// The glass, which is lent.
  final GlassSourceBox source;

  @override
  Widget build(BuildContext context) {
    final dpr = MediaQuery.devicePixelRatioOf(context);
    return LentGlass(
      source: source,
      dpr: dpr,
      share: motion.sourceShare,
      words: (words) {
        final moved = UnfoldWords(
          motion: motion,
          look: motion.sourceWords,
          dpr: dpr,
          child: words,
        );
        // They keep the room they have at rest while the glass under them is narrower.
        return motion.wide
            ? ClipRRect(
                borderRadius: const BorderRadius.all(Radius.circular(999)),
                child: OverflowBox(
                  minWidth: source.size.width,
                  maxWidth: source.size.width,
                  minHeight: source.size.height,
                  maxHeight: source.size.height,
                  child: moved,
                ),
              )
            : moved;
      },
    );
  }
}

/// A sheet that comes out of glass of the page and goes back into it, with that glass while it can be seen.
class UnfoldPool extends StatelessWidget {
  /// Shows [child], which places itself.
  const UnfoldPool({
    super.key,
    required this.motion,
    required this.source,
    required this.look,
    required this.child,
  });

  /// How they move.
  final UnfoldMotion motion;

  /// The glass it comes from, or null when that is no more.
  final GlassSourceBox? source;

  /// What the sheet is made of.
  final GlassLook look;

  /// The sheet.
  final Widget child;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: motion,
    builder: (context, child) {
      final source = this.source, kind = source?.look.kind ?? look.kind;
      final pool = Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned.fill(
            key: const ValueKey(1),
            child: GlassFromBar(share: motion.own, kind: kind, child: child!),
          ),
          // Its sign lies on the drop from the first.
          if (source != null && motion.sourceThere)
            Positioned.fromRect(
              key: const ValueKey(0),
              rect: motion._laid,
              child: _shifted(
                motion,
                UnfoldSource(motion: motion, source: source),
              ),
            ),
        ],
      );
      // Clear glass and glass of another brightness don't run into it.
      return source == null ||
              look.kind.alike(kind) && source.look.dark == look.dark
          ? GlassGroup.melting(melt: motion.melt, child: pool)
          : pool;
    },
    child: child,
  );
}

class _Stage extends MultiChildLayoutDelegate {
  _Stage(this.motion, this.margin);

  final UnfoldMotion motion;
  final EdgeInsets margin;

  @override
  void performLayout(Size size) {
    final room = Rect.fromLTRB(
      margin.left,
      margin.top,
      math.max(size.width - margin.right, margin.left),
      math.max(size.height - margin.bottom, margin.top),
    );
    motion
      .._stage = size
      .._room = room;
    if (hasChild(0)) {
      final laid = motion._laid;
      layoutChild(0, BoxConstraints.tight(laid.size));
      positionChild(0, laid.topLeft);
    }
    if (hasChild(1)) {
      layoutChild(1, BoxConstraints.loose(room.size));
      positionChild(1, motion.rect.topLeft);
    }
  }

  @override
  bool shouldRelayout(_Stage old) => true;
}

/// Where the open glass, of the size [glass], has its top left corner: it comes [from] there and keeps to [room].
typedef UnfoldPlace = Offset Function(Rect from, Size glass, Rect room);

/// Shows its child as [look] says. With [content], it lays the child out at its own size and is itself as large as the moving glass.
class UnfoldWords extends SingleChildRenderObjectWidget {
  /// Shows [child] on glass that moves as [motion] says.
  const UnfoldWords({
    super.key,
    required this.motion,
    required this.look,
    required this.dpr,
    this.radius = double.infinity,
    this.content = false,
    this.place,
    this.below,
    this.past,
    this.way = TextDirection.ltr,
    this.side,
    super.child,
  });

  /// How the glass moves.
  final UnfoldMotion motion;

  /// How what lies on it looks now.
  final WordsLook look;

  /// Device pixels per point, and the radius of the glass's corners.
  final double dpr, radius;

  /// Whether the child is laid out at its own size and placed beside the glass it comes from, as a menu is.
  final bool content;

  /// With [content], where the glass lies at rest; as a menu does when null.
  final UnfoldPlace? place;

  /// With [content], see [GlassUnfold.below].
  final double? below;

  /// With [content], see [GlassUnfold.past].
  final ({double start, double end, double over})? past;

  /// Which way the page reads: where the start of [past] is.
  final TextDirection way;

  /// With [content], see [GlassUnfold.side].
  final UnfoldSide? side;

  @override
  RenderObject createRenderObject(BuildContext context) => _RenderWords(this);

  @override
  void updateRenderObject(BuildContext context, RenderObject renderObject) =>
      (renderObject as _RenderWords).widget = this;
}

class _RenderWords extends RenderProxyBox {
  _RenderWords(this._widget);

  UnfoldWords _widget;
  set widget(UnfoldWords value) {
    if (value.content || _widget.content) markNeedsLayout();
    _widget = value;
    markNeedsPaint();
  }

  @override
  void performLayout() {
    if (!_widget.content) return super.performLayout();
    final m = _widget.motion;
    final child = this.child!..layout(constraints, parentUsesSize: true),
        all = m._stage,
        from = m._from,
        s = child.size;
    if (_widget.place case final place?) {
      m
        ..anchor = Alignment.center
        ..place(place(from, s, m._room) & s);
      size = constraints.constrain(m.rect.size);
      return;
    }
    // Over the glass it comes from, towards the side with more room, of the column it lies in where it lies in one: level with its top or its
    // bottom, and with its left or its right unless that glass is about in the middle.
    final column = m._column,
        side =
            from.center.dx -
            (column == null ? all.width / 2 : column.center.dx);
    final margin = m._room.left, below = from.center.dy <= all.height / 2;
    // Asked to open under the button, it does where there is room for it there.
    final under = _widget.below == null
            ? null
            : from.center.dy + _widget.below!,
        fits = under != null && under + s.height <= all.height - margin;
    final at = m.anchor = Alignment(
      side.abs() < 22 ? 0 : side.sign,
      fits || below ? -1 : 1,
    );
    _widget.side?._is(at);
    // [least] is what it keeps free on both sides.
    double inside(double x, double size, double room, double least) =>
        math.max(math.min(x, room - least - size), least);
    // Under the button its end goes 13.6 points past the button's, as far as the capsule round Apple's picker words reaches.
    final past = _widget.past,
        start = (at.x < 0) == (_widget.way == TextDirection.ltr);
    final reach = fits
        ? 13.6 * at.x
        : past == null
        ? 0.0
        : (start ? past.start : past.end) * at.x;
    final left = from.left + (from.width - s.width) * (at.x + 1) / 2 + reach,
        over = past?.over ?? 0,
        top = fits
            ? under
            : (below ? from.top - over : from.bottom - s.height + over);
    // Measured on Apple's: a menu over a bar that is nearer to the keyboard than that goes down as far as the bar.
    final foot = fits || below
        ? all.height
        : math.max(all.height, from.bottom + margin);
    // Measured on Apple's: out of a bar it lies over the bar, up to the safe area.
    final edge = past == null || at.x == 0
        ? margin
        : math.min(margin, at.x < 0 ? left : all.width - left - s.width);
    m.place(
      Rect.fromLTWH(
        inside(left, s.width, all.width, math.max(edge, 0)),
        past == null
            ? inside(top, s.height, foot, margin)
            : inside(top, s.height, all.height, 0),
        s.width,
        s.height,
      ),
    );
    size = constraints.constrain(m.rect.size);
  }

  Offset get _childAt => _widget.content
      ? (size.center(Offset.zero) - child!.size.center(Offset.zero))
      : Offset.zero;

  @override
  void applyPaintTransform(RenderBox child, Matrix4 transform) =>
      transform.translateByDouble(_childAt.dx, _childAt.dy, 0, 1);

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) =>
      result.addWithPaintOffset(
        offset: _childAt,
        position: position,
        hitTest: (result, at) => child?.hitTest(result, position: at) ?? false,
      );

  final _layer = LayerHandle<_WordsLayer>();

  @override
  bool get alwaysNeedsCompositing => true;

  @override
  void paint(PaintingContext context, Offset offset) {
    final layer = _layer.layer ??= _WordsLayer();
    layer
      ..look = _widget.look
      ..dpr = _widget.dpr
      ..radius = math.min(_widget.radius, size.shortestSide / 2)
      ..rect = offset & size
      ..whole = (offset + _childAt) & child!.size;
    context.pushLayer(
      layer,
      (context, offset) => context.paintChild(child!, offset + _childAt),
      offset,
    );
  }

  @override
  void dispose() {
    _layer.layer = null;
    super.dispose();
  }
}

class _WordsLayer extends OwnWordsLayer {
  WordsLook look = (
    scale: 1,
    blur: 0,
    share: 1,
    bend: 0,
    over: 1,
    shift: Offset.zero,
  );
  double dpr = 1, radius = 0;

  /// The glass, and what lies on it at its own size.
  Rect rect = Rect.zero, whole = Rect.zero;

  final _photo = Photo();
  ui.FragmentShader? _shader;

  @override
  bool get alwaysNeedsAddToScene => true;

  @override
  bool get draws =>
      look.blur >= .02 ||
      look.share <= .999 ||
      (look.scale - 1).abs() >= 5e-4 ||
      look.bend >= .02 ||
      look.shift.distance >= .02;

  @override
  void addToScene(ui.SceneBuilder builder) =>
      draws ? withToned(() => _draw(builder)) : addChildrenToScene(builder);

  void _draw(ui.SceneBuilder builder) {
    final l = look;
    if (l.share < .002 || rect.isEmpty) return;
    // They read the blur's program too, and either may come first.
    final program = builder is PageRecorder && GlassPrograms.ready
        ? GlassPrograms.of(.words)
        : null;
    if (builder is! PageRecorder || program == null) return _addPlain(builder);
    final room = (3 * l.blur).ceilToDouble() + 1,
        area = whole.inflate(room),
        sharp = _photo.take(builder.page, area, dpr, (builder) {
          // Apart from the glass: coloured words show as on plain glass.
          ColourOnGlass.apart = true;
          addChildrenToScene(builder);
          ColourOnGlass.apart = false;
        });
    var picture = sharp, by = 1.0;
    var middle = (whole.center - area.topLeft - l.shift / l.scale) * dpr;
    if (l.blur > .05) {
      // The blur of the glass itself: the engine's has a program for each of several widths, and a browser would compile them one after another
      // as the words get sharp.
      final strips = Strips.clear(sharp.clone())..hold(),
          looks = strips.blurred(l.blur * dpr)..hold(),
          spot = looks.at.single;
      onceDrawn(builder, () {
        looks.release();
        strips.release();
      });
      picture = looks.image;
      by = spot.by;
      middle = spot.at.topLeft + (middle - spot.part.topLeft) / by;
    }
    final s = _shader ??= program.fragmentShader(),
        size = rect.size * dpr,
        r = radius * dpr;
    final values = <double>[
      size.width, size.height, r, math.min(1.53 * r, size.shortestSide / 2), //
      for (final side in [size.width, size.height])
        ((side / 2 - r) / math.max(.6 * r, 1e-3)).clamp(0.0, 1.0),
      l.bend * dpr,
      l.over * dpr, //
      middle.dx,
      middle.dy,
      picture.width.toDouble(),
      picture.height.toDouble(),
      1 / l.scale / by,
      l.share,
      0,
      0, //
    ];
    for (final (i, v) in values.indexed) {
      s.setFloat(i, v);
    }
    s.setImageSampler(0, picture, filterQuality: ui.FilterQuality.low);
    final rec = ui.PictureRecorder();
    ui.Canvas(rec)
      ..scale(1 / dpr)
      ..drawRect(Offset.zero & size, GlassPrograms.paint(s));
    final drawn = rec.endRecording();
    builder.addPicture(rect.topLeft, drawn);
    // The page draws it again for glass that comes over it later in the frame (a sheet a row opens as the menu folds): it lasts the frame.
    onceDrawn(builder, drawn.dispose);
  }

  // Without the shaders the words fade and grow, but don't blur or bend.
  void _addPlain(ui.SceneBuilder builder) {
    final to = rect.center,
        from = whole.center - look.shift / look.scale,
        alpha = (255 * look.share).round();
    if (alpha < 255) forOneFrame(builder, builder.pushOpacity(alpha));
    forOneFrame(
      builder,
      builder.pushClipRRect(
        Squircle.edge(RRect.fromRectAndRadius(rect, Radius.circular(radius))),
        clipBehavior: Clip.antiAlias,
      ),
    );
    forOneFrame(
      builder,
      builder.pushTransform(
        (Matrix4.translationValues(to.dx, to.dy, 0)
              ..scaleByDouble(look.scale, look.scale, 1, 1)
              ..translateByDouble(-from.dx, -from.dy, 0, 1))
            .storage,
      ),
    );
    addChildrenToScene(builder);
    builder
      ..pop()
      ..pop();
    if (alpha < 255) builder.pop();
  }

  @override
  void dispose() {
    _photo.dispose();
    _shader?.dispose();
    super.dispose();
  }
}

// A mouse's press on a menu's button: it opens the menu, as a finger does that rests there, and can go on to a row in the same way. So does
// the second button's; with [first] off that alone. A browser that shows its own menu there keeps it.
GestureRecognizerFactory _press({
  bool first = true,
  required bool Function() opens,
  required ValueChanged<Offset> hold,
  required _GlassUnfoldState? Function() unfold,
}) => GestureRecognizerFactoryWithHandlers<MenuPress>(
  MenuPress.new,
  (r) => r
    ..opens = ((event) =>
        switch (event.buttons) {
          kPrimaryButton => first,
          kSecondaryButton => !kIsWeb || !BrowserContextMenu.enabled,
          _ => false,
        } &&
        opens())
    ..onPress = hold
    ..onMove = ((Offset at) => unfold()?._slide(at))
    ..onUp = ((Offset at) => unfold()?._letGo(at))
    ..onLost = () => unfold()?._lose(),
);

// How long a finger rests on a menu's button until it opens. As on an iPhone: in a page that scrolls the button gives way 390 ms into a press
// (ours starts 30 ms after this), and a tap held 267 ms opens it only as the finger lifts. What scrolls has a touch for 150 ms first, to see
// whether it is a scroll, so where nothing does, as in a bar, the menu opens that much sooner.
Duration _rests(BuildContext context) => Duration(
  milliseconds: context.findAncestorStateOfType<ScrollableState>() == null
      ? 180
      : 330,
);

// The same where a tap does something else. Apple's (iOS 27.2): held .25 s it is a tap, held .44 s it is nothing, and the menu comes at .55 s, where
// ours is a tap until then. Its Back is quicker: held .31 s it goes back, from .42 s on its menu comes.
const _backRest = Duration(milliseconds: 400);

GestureRecognizerFactory _restsLate({
  required Duration rest,
  required ValueChanged<Offset> hold,
  required _GlassUnfoldState? Function() unfold,
}) => GestureRecognizerFactoryWithHandlers<LongPressGestureRecognizer>(
  () => LongPressGestureRecognizer(duration: rest),
  (r) => r
    ..onLongPressStart = ((e) => hold(e.globalPosition))
    ..onLongPressMoveUpdate = ((e) => unfold()?._slide(e.globalPosition))
    ..onLongPressEnd = ((e) => unfold()?._letGo(e.globalPosition)),
);

/// Opens the menu of a button that does something else when it is pressed: the arrow down, with the keyboard on it.
class ShowMenuIntent extends Intent {
  /// Creates it.
  const ShowMenuIntent();
}

/// Round a button in the child of a [GlassUnfold] whose glass is no button ([GlassUnfold.button]), which opens it with [GlassUnfold.ask] when
/// it is tapped: a finger that rests on the button opens it too, and can go on from there to a row and choose it by letting go. A mouse does
/// so from its press on, with either of its buttons.
class UnfoldHold extends StatelessWidget {
  /// Creates it. [mouse] is off where a mouse gets another menu.
  const UnfoldHold({
    super.key,
    this.mouse = true,
    this.finger = true,
    required this.child,
  }) : _asks = true,
       _late = false,
       _back = false;

  /// The same round a button that does something else when it is tapped: only a mouse's second button opens the menu.
  const UnfoldHold.second({super.key, this.mouse = true, required this.child})
    : finger = true,
      _asks = false,
      _late = false,
      _back = false;

  /// The same round a button that does something else when it is tapped, and opens the menu when a finger or a mouse rests on it for longer, or
  /// a mouse's second button presses it.
  const UnfoldHold.late({super.key, required this.child})
    : mouse = true,
      finger = true,
      _asks = false,
      _late = true,
      _back = false;

  /// The same round a bar's Back: a little sooner, and a longer rest chooses the row that has come under the finger.
  const UnfoldHold.back({super.key, required this.child})
    : mouse = true,
      finger = true,
      _asks = false,
      _late = true,
      _back = true;

  /// Whether a mouse's press opens it.
  final bool mouse;

  /// Whether a finger that rests on it does. Without it the menu opens as the finger lifts.
  final bool finger;

  final bool _asks, _late, _back;

  /// The button.
  final Widget child;

  static const _fingers = {
    PointerDeviceKind.touch,
    PointerDeviceKind.stylus,
    PointerDeviceKind.invertedStylus,
    PointerDeviceKind.unknown,
  };

  @override
  Widget build(BuildContext context) {
    _GlassUnfoldState? unfold() =>
        context.findAncestorStateOfType<_GlassUnfoldState>();
    return Listener(
      onPointerCancel: (_) => unfold()?._lose(),
      child: RawGestureDetector(
        excludeFromSemantics: true,
        gestures: {
          if (mouse)
            MenuPress: _press(
              first: _asks,
              opens: () => unfold()?.widget.onOpenChanged != null,
              hold: (at) =>
                  GlassUnfold._asked(context, () => unfold()?._hold(at)),
              unfold: unfold,
            ),
          if (_late)
            LongPressGestureRecognizer: _restsLate(
              rest: _back ? _backRest : kLongPressTimeout,
              hold: (at) => GlassUnfold._asked(context, () {
                LargeSigns.leave(context);
                final state = unfold();
                _back ? state?._holdBack(at) : state?._hold(at);
              }),
              unfold: unfold,
            )
          else if (_asks && finger)
            LongPressGestureRecognizer:
                GestureRecognizerFactoryWithHandlers<
                  LongPressGestureRecognizer
                >(
                  () => LongPressGestureRecognizer(
                    duration: _rests(context),
                    supportedDevices: _fingers,
                  ),
                  (r) => r
                    ..onLongPressStart = ((e) => GlassUnfold._asked(
                      context,
                      () => unfold()?._hold(e.globalPosition),
                    ))
                    ..onLongPressMoveUpdate = ((e) =>
                        unfold()?._slide(e.globalPosition))
                    ..onLongPressEnd = ((e) =>
                        unfold()?._letGo(e.globalPosition)),
                ),
        },
        child: child,
      ),
    );
  }
}

/// Tells a pointer's press from a key's or a screen reader's, for a button that opens a menu: [wrap] goes round the button, and [keys] is
/// read as it is pressed. A click or a tap opens the menu with nothing marked; Enter, Space or a screen reader start the keyboard on its
/// first row. (A mouse is the keyboard's in Flutter's highlight mode, so that can't tell them apart.)
class PressSource {
  bool _pointer = false;

  /// Whether the press being handled came from a key or a screen reader.
  bool get keys => !_pointer;

  /// [child], with the pointers that press on it seen.
  Widget wrap(Widget child) => Listener(
    onPointerDown: (_) => _pointer = true,
    // The press is handled as the pointer lifts, before this.
    onPointerUp: (_) => scheduleMicrotask(() => _pointer = false),
    onPointerCancel: (_) => _pointer = false,
    child: child,
  );
}
