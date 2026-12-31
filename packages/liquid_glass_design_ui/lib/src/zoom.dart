import 'dart:math' as math;

import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';

import 'passage.dart';
import 'run.dart';
import 'source.dart';
import 'soft.dart';

/// What a [ZoomMotion] comes out of: a card, a button in the page, one in a bar, or the glass over a tab bar. A card is carried along with
/// its picture; a button grows itself, and only what lies on it is carried.
enum ZoomFrom {
  /// See above.
  card,

  /// See above.
  button,

  /// See above.
  bar,

  /// See above.
  over,
}

/// Carries a sheet or a page out of a card or a button and back: both grow and go together, each as wide as the whole is now, and the one
/// shows through the other for a moment. Points and seconds; `doc/provenance.md` says where the numbers come from.
class ZoomMotion extends Passage {
  /// Runs on [vsync].
  ZoomMotion(
    TickerProvider vsync, {
    this.corner = 0,
    this.sheet = false,
    this.out = ZoomFrom.card,
  }) {
    _ticker = vsync.createTicker(_tick);
  }

  /// The radius of the corners of what it comes out of.
  double corner;

  /// Whether it is a sheet, not a page.
  final bool sheet;

  /// What it comes out of.
  final ZoomFrom out;

  /// Whether it leaves some of the page to see at rest.
  bool half = false;

  late final Ticker _ticker;
  Duration _last = Duration.zero;
  bool _asked = false, _placed = false, _fades = false;
  Rect _from = Rect.zero, _to = Rect.zero;

  // The size of what comes out and its middle, and how wide the card is.
  final _w = _Late(), _h = _Late(), _x = _Late(), _y = _Late(), _wide = _Late();

  // The glass over a tab bar draws together as it sets off, all of it about its middle, and is as large as the rest says again on its way.
  final _drawn = Run()..put(1);
  final _page = Fade(shown: false), _card = Fade(shown: true);

  _Way get _way => switch ((sheet, out, half)) {
    (false, ZoomFrom.card, _) => _asked ? _Way.page : _Way.pageBack,
    (false, ZoomFrom.button, _) => _asked ? _Way.asked : _Way.askedBack,
    (false, ZoomFrom.bar, _) => _asked ? _Way.barPage : _Way.barPageBack,
    (false, ZoomFrom.over, _) => _asked ? _Way.overPage : _Way.overPageBack,
    (_, ZoomFrom.bar, _) => _asked ? _Way.bar : _Way.barBack,
    (_, ZoomFrom.over, _) => _asked ? _Way.overHigh : _Way.overHighBack,
    (_, _, false) => _asked ? _Way.high : _Way.highBack,
    (_, ZoomFrom.button, _) => _asked ? _Way.button : _Way.buttonBack,
    _ => _asked ? _Way.half : _Way.halfBack,
  };

  @override
  bool get asked => _asked;

  @override
  bool get gone => !_asked && !_ticker.isActive;

  @override
  bool get resting => _asked && !_ticker.isActive;

  /// Whether the card is to be seen, in its place or on its way.
  double get card => _card.x;

  /// How much there is of what comes out of it.
  double get page => _page.x;

  /// Whether the card lies over what comes out of it: so it does on the way back, where it comes in as the other still is whole.
  bool get over => _over;
  bool _over = false;

  /// Whether it fades in its place, whole, and the card is back in its own.
  bool get fades => _fades;

  @override
  double get carriedShare => _fades ? 1 : page;

  @override
  Carried carry(Size size) => (
    at: Offset.zero,
    scale: size.width == 0
        ? 1
        : (_fades
                  ? _to.width
                  : _held != null
                  ? rect.width
                  : _w.x * _drawn.x) *
              pulledScale /
              size.width,
    blur: 0,
  );

  /// How far it has come, 0 to 1.
  double get way {
    final whole = _to.width - _from.width;
    return whole.abs() < 1
        ? page
        : ((math.max(_w.x, _wide.x) - _from.width) / whole).clamp(0.0, 1.0);
  }

  @override
  Rect get goal => _to;

  @override
  Rect get free {
    if (_fades) return _to;
    final by = _drawn.x;
    return Rect.fromLTWH(
      _x.x - _w.x * by / 2,
      _y.x - _h.x * by / 2,
      math.max(math.max(_w.x, _wide.x) * by, 1),
      math.max(_h.x * by, 1),
    );
  }

  // Where a finger has it, while one does; see [hold].
  Rect? _held;

  /// Whether a finger has it.
  bool get held => _held != null;

  /// A finger has it [at] this place, not at its own, and smaller, with its lower end cut off where [at] is less high than it is then. Still on
  /// its way there it goes on as it did, within that.
  void hold(Rect at) {
    _held = at;
    notifyListeners();
  }

  /// The finger lets go of it, going at [speed] points a second: from there it heads for its place.
  void leave(Offset speed) {
    if (_held == null) return;
    final at = rect;
    _held = null;
    _at(at);
    _x.v = speed.dx;
    _y.v = speed.dy;
    _head(fresh: false);
    _start();
  }

  /// What it goes back into has turned out to lie at [to].
  void home(Rect to) {
    if (_asked || _fades || gone || to == _from) return;
    _from = to;
    _head(fresh: false);
  }

  @override
  Rect get rect {
    final held = _held, at = super.rect;
    if (held == null || _fades || _to.isEmpty) return at;
    final wide = held.width / _to.width, high = held.height / _to.height;
    return Rect.fromLTWH(
      held.left + (at.left - _to.left) * wide,
      held.top + (at.top - _to.top) * high,
      at.width * wide,
      at.height * high,
    );
  }

  // How much rounder its corners are half way.
  double get _rounder => out == ZoomFrom.bar || out == ZoomFrom.over
      ? (_asked ? 45 : 25)
      : half
      ? 45
      : 0;

  @override
  double radius(double end) {
    if (_fades) return end;
    final k = way,
        to = math.min(end, _to.shortestSide / 2),
        now = corner + (to - corner) * k + _rounder * 4 * k * (1 - k);
    return math.min(
      _held == null ? now : now * rect.width / free.width,
      rect.shortestSide / 2,
    );
  }

  @override
  PassageRoom room = noRoom;

  @override
  void unfold(Rect from, Moves moves) {
    if (_asked) return;
    final fresh = gone;
    _asked = true;
    _from = from;
    if (fresh) {
      _placed = _fades = _over = false;
      _at(from);
      _page.put(shown: false);
      _card.put(shown: true);
    }
    if (moves != Moves.all) {
      _page.put(shown: true);
      _card.put(shown: false);
      return _end();
    }
    _waited = 0;
    if (_fades) {
      _fade(shown: true);
    } else if (_placed) {
      _mix(fresh: false);
      _head(fresh: false);
    }
    _start();
  }

  // How long it has waited to hear where it will be, as an overlay opens a frame after it is asked to.
  double _waited = 0;

  void _mix({required bool fresh}) {
    final way = _way;
    way.whole.on(_page, shown: _asked, late: fresh);
    way.small.on(_card, shown: !_asked, late: fresh);
  }

  @override
  void fold(Moves moves, {Rect? to}) {
    if (!_asked) return;
    if (to != null) _from = to;
    if (moves == Moves.calm) return vanish(moves);
    final fresh = !_ticker.isActive;
    _asked = false;
    if (moves == Moves.none || !_placed) {
      _page.put(shown: false);
      return _end();
    }
    if (_fades) {
      _fade(shown: false);
    } else {
      if (_card.x == 0) _over = true;
      _mix(fresh: fresh);
      _head(fresh: fresh);
    }
    _start();
  }

  // Closing where nothing may grow it is gone in some 170 ms.
  void _fade({required bool shown}) => _page.go(
    shown: shown,
    wait: shown ? 0 : .025,
    time: .17,
    curve: Curves.ease,
  );

  @override
  void vanish(Moves moves) {
    if (!_asked) return;
    _asked = false;
    if (moves == Moves.none) {
      _page.put(shown: false);
      return _end();
    }
    _fades = true;
    _card.put(shown: false);
    _fade(shown: false);
    _start();
  }

  void _at(Rect r) {
    _w.put(r.width);
    _wide.put(r.width);
    _h.put(r.height);
    _x.put(r.center.dx);
    _y.put(r.center.dy);
    _drawn.put(1);
  }

  @override
  void put(Rect at) {
    _to = at;
    _placed = true;
    _fades = false;
    _at(at);
  }

  @override
  void place(Rect to) {
    if (_placed && to == _to) return;
    final first = !_placed;
    _to = to;
    _placed = true;
    if (_fades) return;
    if (!_asked || !_ticker.isActive) return _at(to);
    if (!first) return _head(fresh: false);
    _mix(fresh: true);
    _head(fresh: true);
    _step(_waited);
  }

  // Heads for where it is asked to go; from rest each part sets off at its own moment.
  void _head({required bool fresh}) {
    final to = _asked ? _to : _from, c = to.center, way = _way;
    way.w.on(_w, to.width, late: fresh);
    (way.wide ?? way.w).on(_wide, to.width, late: fresh);
    way.h.on(_h, to.height, late: fresh);
    (way.x ?? way.w).on(_x, c.dx, late: fresh);
    way.y.on(_y, c.dy, late: fresh);
    if (way.draws case (:final rate, :final push)?) {
      final spring = SpringDescription.withDampingRatio(
        mass: 1,
        stiffness: rate * rate,
      );
      _drawn.go(1, spring, null, push: fresh ? -push : 0);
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
    if (_asked && _placed) _at(_to);
    notifyListeners();
  }

  void _tick(Duration now) {
    final dt = (now - _last).inMicroseconds / 1e6;
    _last = now;
    if (!_placed) {
      _waited += dt;
      return;
    }
    if (!_step(dt)) return _end();
    notifyListeners();
  }

  // Goes on for [dt] seconds. Whether any of it isn't done.
  bool _step(double dt) {
    var busy = _page.step(dt);
    busy = _card.step(dt) || busy;
    if (_fades) return busy;
    for (final v in [_w, _wide, _h, _x, _y, _drawn]) {
      busy = v.step(dt) || busy;
    }
    return busy;
  }

  @override
  void dispose() {
    _ticker.dispose();
    super.dispose();
  }
}

/// The card a [ZoomMotion] carries with what comes out of it, as wide as that is now, at its top. Of a button it is what lies on the glass,
/// more and more blurred.
class ZoomCard extends StatelessWidget {
  /// Shows [source] as [motion] says: build it anew as that moves.
  const ZoomCard({super.key, required this.motion, required this.source});

  /// How it moves.
  final ZoomMotion motion;

  /// The card on the page.
  final SourceBox source;

  @override
  Widget build(BuildContext context) {
    final scale = motion.rect.width / source.size.width,
        blur = motion.out == ZoomFrom.card
            ? 0.0
            : Soft.points(4 * (1 - motion.card), scale);
    return Opacity(
      opacity: motion.card,
      child: Transform.scale(
        scale: scale,
        alignment: Alignment.topLeft,
        child: ImageFiltered(
          enabled: blur > .1,
          imageFilter: Soft.filter(blur, scale),
          child: SizedBox.fromSize(size: source.size, child: HeldBy(source)),
        ),
      ),
    );
  }
}

// How it goes one way: when each side sets off and on which spring, and when the one picture comes in and the other goes.
class _Way {
  const _Way({
    required this.w,
    this.wide,
    required this.h,
    this.x,
    required this.y,
    required this.whole,
    required this.small,
    this.draws,
  });

  final _Go w, h, y;
  final _Go? wide, x;
  final _Mix whole, small;

  // See [ZoomMotion._drawn]: the rate of its spring, and how hard it is pushed.
  final ({double rate, double push})? draws;

  // A page out of a card.
  static const page = _Way(
    w: _Go(0, 18.7, 1),
    h: _Go(.013, 18, 1),
    y: _Go(0, 18.7, 1),
    whole: _Mix(.017, .09, Curves.linear),
    small: _Mix(.01, .16, Curves.linear),
  );
  static const pageBack = _Way(
    w: _Go(0, 17.8, .9),
    h: _Go(0, 17.8, .9),
    y: _Go(0, 17.8, .9),
    whole: _Mix(.06, .17, Curves.linear),
    small: _Mix(.01, .1, Curves.linear),
  );

  // One out of a button in the page, which is carried whole.
  static const asked = _Way(
    w: _Go(0, 18.7, 1),
    h: _Go(.013, 18, 1),
    y: _Go(0, 18.7, 1),
    whole: _Mix(.013, .1, Curves.linear),
    small: _Mix(.05, .06, Curves.linear),
  );
  static const askedBack = _Way(
    w: _Go(.012, 17.8, .9),
    h: _Go(.012, 17.8, .9),
    y: _Go(.012, 17.8, .9),
    whole: _Mix(.07, .17, Curves.easeOut),
    small: _Mix(.02, .08, Curves.linear),
  );

  // One out of a button in a bar, which stays there and goes with its bar.
  static const barPage = _Way(
    w: _Go(.024, 16.9, .8),
    h: _Go(.027, 16.2, .8),
    y: _Go(.008, 16.9, .8),
    whole: _Mix(.035, .17, Curves.easeOut),
    small: _Mix(0, .01, Curves.linear),
  );
  static const barPageBack = _Way(
    w: _Go(.012, 17.8, .9),
    h: _Go(.012, 17.8, .9),
    y: _Go(.012, 17.8, .9),
    whole: _Mix(.045, .15, Curves.easeOut),
    small: _Mix(0, .01, Curves.linear),
  );

  // One out of the glass over a tab bar, which goes along.
  static const overPage = _Way(
    w: _Go(0, 18.7, 1),
    h: _Go(.013, 18, 1),
    y: _Go(0, 18.7, 1),
    whole: _Mix(.02, .13, Curves.linear),
    small: _Mix(0, .07, Curves.linear),
    draws: (rate: 10, push: 7.1),
  );
  static const overPageBack = _Way(
    w: _Go(0, 17.8, .9),
    h: _Go(0, 17.8, .9),
    y: _Go(0, 17.8, .9),
    whole: _Mix(0, .12, Curves.linear),
    small: _Mix(.05, .12, Curves.linear),
    draws: (rate: 16, push: 15),
  );

  // A sheet of the whole height out of a card.
  static const high = _Way(
    w: _Go(.017, 18.7, 1),
    h: _Go(.03, 18, 1),
    y: _Go(.017, 18.7, 1),
    whole: _Mix(.048, .1, Curves.linear),
    small: _Mix(.048, .1, Curves.linear),
  );
  static const highBack = _Way(
    w: _Go(.032, 17.6, .9),
    h: _Go(.032, 17.6, .9),
    y: _Go(.032, 17.6, .9),
    whole: _Mix(.096, .14, Curves.linear),
    small: _Mix(.045, .1, Curves.linear),
  );

  // One out of the glass over a tab bar.
  static const overHigh = _Way(
    w: _Go(.017, 18.7, 1),
    h: _Go(.03, 18, 1),
    y: _Go(.017, 18.7, 1),
    whole: _Mix(.03, .08, Curves.linear),
    small: _Mix(.03, .1, Curves.linear),
    draws: (rate: 10, push: 5.4),
  );
  static const overHighBack = _Way(
    w: _Go(.032, 17.6, .9),
    h: _Go(.032, 17.6, .9),
    y: _Go(.032, 17.6, .9),
    whole: _Mix(.09, .14, Curves.linear),
    small: _Mix(.08, .1, Curves.linear),
    draws: (rate: 11, push: 7.6),
  );

  // A lower one out of a card, which runs ahead of it.
  static const half = _Way(
    w: _Go(.067, 20.3, .81),
    wide: _Go(.026, 14.9, .81),
    h: _Go(.038, 17.8, .82),
    x: _Go(.052, 20.3, .81),
    y: _Go(.029, 20.3, .81),
    whole: _Mix(.062, .155, Curves.easeOut),
    small: _Mix(.062, .155, Curves.easeOut),
  );
  static const halfBack = _Way(
    w: _Go(.038, 21.2, .8),
    h: _Go(.044, 22.5, .79),
    y: _Go(.05, 16.9, .81),
    whole: _Mix(.048, .14, Curves.linear),
    small: _Mix(.048, .1, Curves.linear),
  );

  // A lower one out of a button in the page.
  static const button = _Way(
    w: _Go(.03, 16, 1),
    h: _Go(.059, 18, .92),
    y: _Go(.021, 18.4, .83),
    whole: _Mix(.08, .15, Curves.easeOut),
    small: _Mix(.04, .14, Curves.linear),
  );
  static const buttonBack = _Way(
    w: _Go(.017, 20, .85),
    h: _Go(.018, 18.6, .85),
    y: _Go(.055, 14.5, .85),
    whole: _Mix(.05, .13, Curves.linear),
    small: _Mix(.05, .13, Curves.linear),
  );

  // A sheet of the whole height out of a button in a bar.
  static const bar = _Way(
    w: _Go(.045, 17.9, .85),
    h: _Go(.051, 17.7, .85),
    y: _Go(.035, 18.9, .85),
    whole: _Mix(.08, .15, Curves.easeOut),
    small: _Mix(.04, .12, Curves.easeOut),
  );
  static const barBack = _Way(
    w: _Go(.031, 20, .85),
    h: _Go(.032, 20.9, .85),
    y: _Go(.071, 23, .85),
    whole: _Mix(.045, .15, Curves.easeOut),
    small: _Mix(.1, .085, Curves.linear),
  );
}

// A side sets off this many seconds after it is asked to, on a spring of this rate and damping ratio.
class _Go {
  const _Go(this.at, this.rate, this.damping);

  final double at, rate, damping;

  void on(_Late side, double goal, {required bool late}) => side.go(
    goal,
    SpringDescription.withDampingRatio(
      mass: 1,
      stiffness: rate * rate,
      ratio: damping,
    ),
    late ? at : null,
  );
}

// A picture comes in or goes from this moment on, in this time.
class _Mix {
  const _Mix(this.at, this.time, this.curve);

  final double at, time;
  final Curve curve;

  void on(Fade picture, {required bool shown, required bool late}) =>
      picture.go(shown: shown, wait: late ? at : 0, time: time, curve: curve);
}

// A value on a spring that sets off after a while.
class _Late extends Run {
  _Late() : super(points: true);

  double _wait = 0;
  (double, SpringDescription)? _next;

  @override
  void put(double to) {
    _next = null;
    super.put(to);
  }

  @override
  void go(
    double goal,
    SpringDescription spring,
    double? wait, {
    double push = 0,
  }) {
    // On its way already it turns at once.
    if (v != 0 || (wait ?? 0) <= 0) {
      _next = null;
      return super.go(goal, spring, null);
    }
    _wait = wait!;
    _next = (goal, spring);
  }

  @override
  bool step(double dt) {
    final next = _next;
    if (next == null) return super.step(dt);
    _wait -= dt;
    if (_wait > 0) return true;
    _next = null;
    super.go(next.$1, next.$2, null);
    super.step(-_wait);
    return true;
  }
}
