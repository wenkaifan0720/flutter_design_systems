import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' show ImageFilter;

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart'
    show
        RawButton,
        RawMotion,
        RawPopover,
        RawPopoverPadding,
        RawPopoverPlacement,
        RawPopoverTrigger,
        RawWidgetsLocalizations;

import 'bar.dart' show GlassNavigationBar;
import 'change.dart';
import 'dim.dart';
import 'glass.dart';
import 'laws.dart';
import 'motion.dart';
import 'on_glass.dart';
import 'resize.dart';
import 'ring.dart';
import 'run.dart';
import 'sizes.dart';
import 'stays_under.dart';
import 'tone.dart';
import 'web_focus.dart';

/// Where a sheet is. Points and seconds; `doc/provenance.md` says where the numbers come from.
class SheetMotion extends ChangeNotifier {
  /// Runs on [vsync].
  SheetMotion(TickerProvider vsync) {
    _ticker = vsync.createTicker(_tick);
  }

  late final Ticker _ticker;
  Duration _last = Duration.zero;

  // How far it is below its place, or with less than 0 how much higher it has become.
  final _y = Run();

  /// Speaks up when it sets off to open.
  final opened = OpenSignal();
  double _height = 0, _below = 0, _beyond = 0, _due = 0, _push = 0;
  bool _open = false, _fresh = true, _placed = false, _held = false;
  double _waited = 0; // set off before it knew how high it is
  // Where it can rest, as how far below its highest place, the highest first; and where it rests now.
  List<double> _rests = const [0];
  double _rest = 0;
  bool _rested = false;
  double?
  _before; // where it rested before a keyboard took it to its highest place

  // At the full height of the room it is opaque, as Apple's sheet is at its large height: whether it can rest there, whether it is there
  // or on its way, and how opaque it is. A finger that takes it across the middle between there and the place below turns it on its own
  // spring; on its way to rest it is as opaque as it has come of the way.
  bool _full = false, _large = false, _follow = false;
  // A card of one height that fills its room, as a keyboard can make it, is opaque as at the full height: whether it does, and
  // whether it has been told since it opened.
  bool _fills = false, _filled = false;
  final _fade = Run();
  double _fadeFrom = 0, _fadeTo = 0, _fadeY = 0;

  // Under a grouped list, as a Form is on Apple's sheet, the grouped page colour shows at the full height too, on its own time: at once as it
  // turns there, and fading out linearly in a third of a second as it turns away (iPhone 16e: a tap takes it up with the colour from the
  // first frame it moves and down with it gone over 340 ms; a finger turns it as it crosses the middle, up at once and down over some 300
  // ms). Plain content shows the sheet's own opaque white as far as it has come.
  final _ground = Fade(shown: false);
  static const _groundOut = .34;

  /// How much of the grouped page colour shows, 0 to 1.
  double get grounded => _ground.x;

  /// The grouped page colour, for what lies on the sheet: its cards and the values in them turn with it.
  // Measured on Apple's.
  final groundNote = SheetGround();
  bool _groundShown = false;
  void _noteGround({bool inLayout = false}) =>
      groundNote.set(_ground.x, _groundShown, inLayout: inLayout);

  void _groundTo(bool large, {bool still = false, bool inLayout = false}) {
    _groundShown = large;
    if (large || still) {
      _ground.put(shown: large);
    } else {
      _ground.go(shown: false, time: _groundOut, curve: Curves.linear);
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

  // A keyboard's own curve, which a sheet keeps to as it changes place for one: critically damped at 24 a second (seven moves, 23 to 25 a
  // second each).
  static final _keys = spring(262, 0);

  // It sets off a little after it is asked to, and after a finger has let go.
  static const _lagOut = .01, _lagBack = .02, _lagHeld = .003;

  // A finger pulls it up less and less: at first by this share, and never further than that.
  static const _give = .505, _most = 106.0;

  // Let go, it closes where it would be below half its height after this long at the finger's speed.
  static const _ahead = .19;

  double get _away => _height + _below;

  /// How far it is below its place.
  double get down => math.max(_y.x, 0);

  /// How far it has been pulled up.
  double get grown => math.max(-_y.x, 0);

  /// How much of it is there, 0 to 1: all of it at any place it can rest.
  double get share => _placed
      ? _shaded.x *
            (1 - math.max(down - _rests.last, 0) / (_away - _rests.last)).clamp(
              0.0,
              1.0,
            )
      : 0;

  /// Whether the highest of its places is the full height of the room. Set before [rests].
  set full(bool value) => _full = value;

  /// Whether a card of a single height fills its room: then it is opaque, as at the full height. Turning so, it fades on its own spring;
  /// as it opens, or when nothing may move, at once. Told within the layout that finds it out, or before the first one by [fillsAtOnce].
  void fill(bool fills, {required bool still}) {
    if (_filled && fills == _fills) return;
    final first = !_filled;
    _filled = true;
    _fills = fills;
    if (fills == _large) return;
    _large = fills;
    _follow = false;
    _groundTo(fills, still: first || still, inLayout: true);
    if (first || still) return _fade.put(fills ? 1 : 0);
    _fade.go(fills ? 1 : 0, _spring, null);
    _start();
  }

  /// Before a card of the full height is first laid out: what lies on it is then built on the page's colour from the first frame.
  void fillsAtOnce() {
    if (!_filled) fill(true, still: true);
  }

  /// How opaque it is, 0 to 1: all of it at the full height of the room.
  double get opaque {
    if (!_follow) return _fade.x;
    final way = _fadeY - _rest,
        k = way == 0 ? 1.0 : ((_fadeY - _y.x) / way).clamp(0.0, 1.0);
    return _fadeFrom + (_fadeTo - _fadeFrom) * k;
  }

  /// How far it has come from the place below the full height of the room to that, 0 to 1: always all of it when that is its only place,
  /// and nothing when it has none.
  double get wide => !_full
      ? 0
      : (_rests.length < 2 ? 1 : (1 - _y.x / _rests[1]).clamp(0.0, 1.0));

  /// The places it can rest, as how far below its highest one, the highest first. It opens at the lowest. Told within the layout that
  /// finds them out.
  set rests(List<double> value) {
    final was = _rests;
    _rests = value;
    _filled = _fills = false;
    if (_rested) return _resized(was);
    _rested = true;
    _rest = value.last;
    _large = _full && _rest == 0;
    _follow = false;
    _fade.put(_large ? 1 : 0);
    _ground.put(shown: _large);
    _groundShown = _large;
    _noteGround(inLayout: true);
    // Put in its place at once (Reduce Motion) before it knew its places: at the lowest now, in the layout that reads it, and what listens
    // hears of it after that.
    if (_open && !_ticker.isActive && !_held) {
      _y.put(_rest);
      scheduleMicrotask(() => _alive ? notifyListeners() : null);
    }
  }

  // Which of how many places it rested at before only one was left, as on a phone turned on its side.
  (int, int)? _turned;

  // Its room has changed, as when a phone is turned: it stays at the one of its places where it was, wherever that is now.
  void _resized(List<double> was) {
    if (_held) return;
    if (_rests.length == 1 && was.length > 1) {
      _turned = (_nearest(was, _rest), was.length);
    }
    final back = switch (_turned) {
      (final at, final places) when places == _rests.length => at,
      _ => null,
    };
    if (_rests.length > 1) _turned = null;
    double now(double rest) => back != null
        ? _rests[back]
        : was.length == _rests.length
        ? _rests[_nearest(was, rest)]
        : _rests[_nearest(_rests, rest)];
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
    _aim(still: true, inLayout: true);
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

  /// Comes or goes.
  void go({required bool open, required bool still}) {
    if (open == _open) return;
    final fresh = gone;
    _open = open;
    if (fresh) {
      _fresh = true;
      _placed = false;
      _rested = false;
      _filled = false;
      _before = _turned = null;
    }
    if (still) {
      _ticker.stop();
      _fresh = false;
      _y.put(open ? _rest : _away + _beyond);
      _show(shown: open);
      return notifyListeners();
    }
    _due = _held ? _lagHeld : (open ? _lagOut : _lagBack);
    _held = false;
    _start();
  }

  /// How high it is at rest, how far above the lower end of what it lies on, and how far past that it goes when it goes away.
  void place(double height, double below, double beyond) {
    _height = height;
    _below = below;
    _beyond = beyond;
    if (_placed) return;
    _placed = true;
    if (_fresh) {
      final rises = _above == null;
      _y.put(rises ? _away + beyond : _rest);
      _show(shown: rises);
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
    _due = 0;
    _push = 0;
    _held = true;
    // On a desktop it may still be fading in.
    if (_way.x == 1 && _shaded.x == 1) _ticker.stop();
    _fade.put(opaque);
    _follow = false;
    final y = _y.x;
    _from = y >= 0
        ? y
        : y / (_give * (1 + y / _most)); // what it takes to pull it up that far
    _y.put(y);
  }

  /// The finger has moved by [way] since.
  void drag(double way) {
    if (!_held) return;
    final y = _from + way;
    _y.put(y >= 0 ? y : y * _give / (1 - y * _give / _most));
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
    _groundTo(large);
    _start();
  }

  // On its way to rest at [_rest]: when it turns there, as opaque as it has come of the way.
  void _aim({bool still = false, bool inLayout = false}) {
    final large = _full ? _rest == 0 : _fills;
    if (large == _large) return;
    _large = large;
    _fadeFrom = opaque;
    _fadeTo = large ? 1 : 0;
    _fadeY = _y.x;
    _follow = !still;
    _fade.put(still ? _fadeTo : _fadeFrom);
    _groundTo(large, still: still, inLayout: inLayout);
  }

  /// Someone tapped beside it, to close it.
  void dismiss() => _held = true;

  /// The finger lets go at [speed]. Whether it should close; until it is told to, it goes back to its place.
  bool letGo(double speed) {
    if (!_held) return false;
    _push = speed;
    _due = _lagHeld;
    _start();
    final ahead = _y.x + _ahead * speed, lowest = _rests.last;
    if (ahead > lowest + (_away - lowest) / 2) return true;
    // Otherwise to the place nearest to where it is heading, where it stays when a keyboard goes.
    _rest = _rests.reduce(
      (a, b) => (a - ahead).abs() <= (b - ahead).abs() ? a : b,
    );
    _before = null;
    _aim();
    return false;
  }

  /// How many places it can rest at.
  int get places => _rests.length;

  /// The place it rests at, from 0 for the highest.
  int get resting => _nearest(_rests, _rest);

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
    _start();
  }

  /// A keyboard comes ([up]) or goes. While one is there it rests at its highest place, and then where it rested before.
  void keyboard({required bool up, required bool still}) {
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
    if (_due > 0) {
      _due -= dt;
      if (_due > 0) {
        final moved = _y.step(dt), fading = _fades(dt);
        if ((moved || fading) && !inLayout) notifyListeners();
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
    final moved = _y.step(dt),
        fading = _fade.step(dt),
        grounding = _ground.step(dt),
        coming = _fades(dt);
    _noteGround(inLayout: inLayout);
    if (_follow && !moved) {
      _follow = false;
      _fade.put(_fadeTo);
    }
    if (!moved && !fading && !grounding && !coming || !_open && out) {
      _ticker.stop();
    }
    if (!inLayout) notifyListeners();
  }

  bool _alive = true;

  @override
  void dispose() {
    _alive = false;
    groundNote.dispose();
    _ticker.dispose();
    opened.dispose();
    super.dispose();
  }
}

/// Glass that comes up from the bottom over what was there before, which gets darker. A finger can pull it away again.
///
/// Along the bottom of a narrow screen it is as wide as that. On one wider than [card] it is a card: of one height, or as high as its
/// content, in the middle of the screen; of several, standing on the foot of the screen. On a phone on its side it covers the screen, whatever
/// its heights, as Apple's does.
///
/// With a Mac's sizes ([GlassSizes]) a card doesn't come up from the bottom: it fades in where it stands, coming down a little, and goes the
/// same way.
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
    this.kind = GlassKind.regular,
    this.shape,
    this.brightness,
    this.touch = const GlassTouch(),
    this.margin = 8,
    this.card = const Size(580, 660),
    this.shade,
    this.semanticLabel,
    this.heights,
    this.grabber,
    this.grouped = false,
    required this.content,
    required this.child,
  });

  /// Whether it is there. It comes and goes by itself when this changes.
  final bool open;

  /// Asks to close it, after a tap beside it, when a finger has pulled it away, after Escape or the system's back.
  final ValueChanged<bool>? onOpenChanged;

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
  /// up into the middle of what it leaves.
  final Size card;

  /// What lies over the page under it. When null, a black that is stronger in the dark; under a card with a Mac's sizes ([GlassSizes]) a
  /// grey, which takes the colour out of the page too, as under a Mac's sheet.
  final Color? shade;

  /// What a screen reader calls it.
  final String? semanticLabel;

  /// The heights it can rest at, each a share of the room there is, from 0 to 1; it opens at the lowest. A finger lets it go to the nearest,
  /// and a list on it takes it up to the highest before it scrolls. At the full room, 1, it is opaque and as wide as the screen, and reaches
  /// up to where a [GlassNavigationBar]'s buttons start, over the page's bar: under the status bar, as Apple's large sheet does, or
  /// [GlassNavigationBar.bareTop] down in a window that has none. A card of one height is that share of
  /// [card]'s height; one of several, a share of the screen's. When null it is as high as [content] wants to be.
  final List<double>? heights;

  /// Whether a grabber shows at its top: a button that takes it to its next height, from the highest back to the lowest, and closes one of
  /// a single height. With the keyboard Up and Down take it a height up or down, and a screen reader can make it larger or smaller. When
  /// null, one shows when it has more than one of [heights], as Apple's does.
  final bool? grabber;

  /// Whether what lies on it is an inset grouped list, [GlassListSection]s as a SwiftUI Form's: at the full height of the room, where it is
  /// opaque, it is then the grouped page colour under the cards rather than white, as Apple's sheet is under a Form.
  final bool grouped;

  /// What lies on it. It is as wide as the sheet, which is as high as this wants to be, up to the room there is.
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
  bool _keyed = false; // whether the keyboard was in the page when it opened
  // Where and when a pointer last went down on the page.
  Offset? _pressedAt;
  DateTime? _pressedWhen;
  final _inside = FocusNode(
    debugLabel: 'GlassSheet content',
    skipTraversal: true,
  );
  late final _motion = SheetMotion(this)..addListener(_moved);
  TintRaise? _tint; // the tint under it greys while it is there
  late final _touched = GlassMotion(this, SheetTouchLaws.new);
  GlassChange? _change;
  GlassLook? _look;
  late bool _there = widget.open;
  double _way = 0, _grabbed = 0;
  // The keyboard's height a frame ago, and the most since it came; whether it has taken the sheet to its highest place.
  double _keys = 0, _keysMost = 0;
  bool _raised = false;

  bool _begun = false;

  @override
  BuildContext? get openPlace => widget.open ? _inside.context : null;

  // Closed under an alert, it gives the keyboard back once that has gone.
  @override
  void coveredChanged() => covered || widget.open ? null : _giveBack();

  // Once, to open if it is open from the start: not again as what it depends on changes (the safe area does, as a keyboard comes), which
  // would forget where the keyboard was in the page.
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_begun && widget.open) _go();
    _begun = true;
    _keyboard(
      MediaQuery.viewInsetsOf(context).bottom,
      Moves.of(context) == Moves.none,
    );
  }

  @override
  void didUpdateWidget(GlassSheet old) {
    super.didUpdateWidget(old);
    if (widget.open != old.open) _go();
  }

  void _go() {
    if (widget.open) {
      _keyed = _child.hasFocus;
      _back = _keyed ? FocusManager.instance.primaryFocus : _pressed();
      if (_menu.isOpen) {
        // Back up while it went.
        _there = true;
      } else {
        // An overlay may not open while widgets are built: it opens in the next frame, while the glass still waits to set off.
        SchedulerBinding.instance.addPostFrameCallback((_) {
          if (!mounted || !widget.open) return;
          _menu.open();
          setState(() => _there = true);
          _enter();
        });
      }
    } else {
      _tint?.drop();
      _tint = null;
      // Back to the page, once nothing in the sheet holds the keyboard any more.
      SchedulerBinding.instance.addPostFrameCallback((_) => _giveBack());
    }
    _motion.go(open: widget.open, still: Moves.of(context) == Moves.none);
  }

  void _moved() {
    _greys();
    _touched.carried = Offset(0, _motion.down - _motion.grown - _grabbed);
    if (!_motion.gone || !_there) return;
    _keys = _keysMost = 0;
    _raised = false;
    setState(() => _there = false);
    SchedulerBinding.instance.addPostFrameCallback(
      (_) => mounted && !widget.open && _menu.isOpen ? shut(_menu) : null,
    );
  }

  // The tint under it greys the frame it sets off, and a sidebar's once it has come to rest; it comes back as it starts to go.
  void _greys() {
    if (!widget.open || _motion.gone) {
      _tint?.drop();
      _tint = null;
      return;
    }
    if (!_motion.out) {
      _tint ??= TintDimScope.maybeOf(context)
          ?.raise(PresentedLevel.of(context));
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
    if (back.hasFocus) return;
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

  // The keyboard goes in once the content is there: onto its first stop when the keyboard was on the page, else onto the sheet itself, so
  // that no ring shows for a finger, or before anything was pressed.
  void _enter([int tries = 3]) {
    SchedulerBinding.instance
      ..addPostFrameCallback((_) {
        if (!mounted || !widget.open || routeOver) return;
        if (_inside.context == null) {
          return tries > 0 ? _enter(tries - 1) : null;
        }
        // A field in the content that took the keyboard itself (one that asks for it) keeps it.
        FocusManager.instance.applyFocusChangesIfNeeded();
        final now = FocusManager.instance.primaryFocus;
        if (now != null &&
            now != _inside &&
            _inside.hasFocus &&
            now.context?.findAncestorStateOfType<EditableTextState>() != null) {
          return;
        }
        // Else its first stop in reading order, as Tab would find it.
        final first = !_keyed
            ? null
            : (FocusTraversalGroup.maybeOf(_inside.context!) ??
                      ReadingOrderTraversalPolicy())
                  .findFirstFocus(_inside, ignoreCurrentFocus: true);
        (first != null && first.ancestors.contains(_inside) ? first : _inside)
            .requestFocus();
      })
      ..ensureVisualUpdate();
  }

  @override
  void dispose() {
    _tint?.drop();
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
  final _content = GlobalKey();

  void _down(PointerDownEvent e) {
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
            ..onlyAcceptDragOnThreshold =
                true // also when nothing else listens
            ..gestureSettings = DeviceGestureSettings(
              touchSlop: _overList ? kTouchSlop : 10,
            )
            ..onStart = ((_) {
              _way = 0;
              _grabbed = _motion.down - _motion.grown;
              _motion.grab();
            })
            ..onUpdate = ((e) => _motion.drag(_way += e.delta.dy))
            ..onEnd = ((e) => _letGo(e.primaryVelocity ?? 0))
            ..onCancel = (() => _letGo(0)),
        ),
  };

  void _letGo(double speed) {
    if (_motion.letGo(speed)) widget.onOpenChanged?.call(false);
  }

  // A keyboard takes a sheet of several heights to its highest one as it comes, and back as it goes: from the frame it is lower
  // (Apple's sets off with the keyboard, both ways).
  void _keyboard(double keys, bool still) {
    final was = _keys;
    _keys = keys;
    if ((widget.heights?.length ?? 0) < 2) return;
    if (!_raised && keys > was) {
      _raised = true;
      _keysMost = keys;
      _motion.keyboard(up: true, still: still);
    } else if (_raised) {
      _keysMost = math.max(_keysMost, keys);
      if (keys < _keysMost * .98) {
        _raised = false;
        _motion.keyboard(up: false, still: still);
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
    if (heights == null) return content;
    return FocusTraversalGroup(
      policy: OrderedTraversalPolicy(),
      child: Stack(
        fit: StackFit.passthrough,
        children: [
          FocusTraversalOrder(
            order: const NumericFocusOrder(0),
            child: FocusTraversalGroup(child: content),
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
                    onClose: () =>
                        widget.open ? widget.onOpenChanged?.call(false) : null,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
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

  @override
  Widget build(BuildContext context) => StaysOpen(child: _sheet(context));

  Widget _sheet(BuildContext context) {
    // Over a page that has been made darker, regular glass is a little closer to that page.
    // A sheet is a large pane (see GlassPanel).
    final look = lookOf(
          context,
          widget.kind == GlassKind.regular ? GlassKind.sheet : widget.kind,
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
    final shade = widget.shade ?? Color.fromRGBO(0, 0, 0, look.dark ? .48 : .2),
        greys = widget.shade ?? (look.dark ? _greyDark : _greyLight);
    // The sheet keeps to the screen's foot, under the safe area and a keyboard, as it did before: the popover's room is the whole overlay.
    // How it meets a keyboard is its own.
    final outer = RawPopoverPadding.of(context),
        safe = MediaQuery.paddingOf(context),
        keys = MediaQuery.viewInsetsOf(context).bottom;
    return RawPopoverPadding(
      padding: EdgeInsets.fromLTRB(
        -safe.left,
        -safe.top,
        -safe.right,
        -math.max(safe.bottom, keys),
      ),
      child: RawPopover(
        controller: _menu,
        trigger: RawPopoverTrigger.manual,
        motion: RawMotion.none,
        blockSemantics: true,
        semanticLabel: widget.semanticLabel,
        placement: const RawPopoverPlacement(
          matchAnchorWidth: false,
          margin: 0,
          flip: false,
        ),
        positionDelegate: (context) => context.bounds.topLeft,
        // Escape, the system's back: the app decides.
        onOpenChangeRequested: (request) {
          if (request.open != widget.open) {
            widget.onOpenChanged?.call(request.open);
          }
          return false;
        },
        // Closed by the popover itself: the glass is gone with it.
        onOpenChanged: (on) {
          if (on) return;
          if (widget.open) widget.onOpenChanged?.call(false);
          if (_there) {
            _motion.go(open: false, still: true);
            setState(() => _there = false);
          }
        },
        overlayBuilder: (context, _) => !_there
            ? const SizedBox.shrink()
            : IgnorePointer(
                ignoring: !widget.open,
                child: SizedBox.expand(
                  child: Stack(
                    children: [
                      Positioned.fill(
                        child: GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTap: () {
                            _motion.dismiss();
                            widget.onOpenChanged?.call(false);
                          },
                          excludeFromSemantics: true,
                          child: CustomPaint(
                            painter: _Shade(_motion, shade, greys),
                          ),
                        ),
                      ),
                      Positioned.fill(
                        child: LayoutBuilder(
                          builder: (context, room) {
                            // On a phone on its side Apple's covers the screen, whatever heights it has: a page of its own, with no
                            // grabber and no corners.
                            final cover =
                                    room.maxHeight < _low &&
                                    room.maxWidth > room.maxHeight &&
                                    !GlassSizes.isDesktopOf(context),
                                heights = cover ? const [1.0] : widget.heights,
                                margin = cover ? 0.0 : widget.margin,
                                card =
                                    !cover &&
                                    room.maxWidth >
                                        widget.card.width + 2 * margin;
                            // Along the bottom a keyboard is the screen's lower end: the sheet runs on under it and its content ends at the
                            // keyboard. One of a single height is raised so that it shows as high as it was less 4.4 points; one of several
                            // goes to its highest instead. A card of several does the same, standing on the safe area; one of a single height
                            // keeps its room above the keyboard.
                            final keys = MediaQuery.viewInsetsOf(context)
                                    .bottom,
                                several = (heights?.length ?? 0) > 1;
                            final grabber =
                                    widget.grabber ??
                                    (widget.heights?.length ?? 0) > 1,
                                foot = math.max(
                                  MediaQuery.viewPaddingOf(context).bottom,
                                  margin,
                                );
                            final lift = cover
                                ? keys
                                : card
                                ? (several ? math.max(keys - foot, 0.0) : 0.0)
                                : math.max(keys - margin - _sink, 0.0);
                            _motion.above =
                                card && GlassSizes.isDesktopOf(context)
                                ? (Moves.of(context) == Moves.all
                                      ? _comesFrom
                                      : 0)
                                : null;
                            if (card &&
                                !several &&
                                (heights?.single ?? 0) >= 1) {
                              _motion.fillsAtOnce();
                            }
                            return _Place(
                              motion: _motion,
                              heights: heights,
                              margin: margin,
                              card: card ? widget.card : null,
                              top: cover ? 0 : safe.top,
                              reach: cover
                                  ? 0
                                  : GlassNavigationBar.topOf(context),
                              below: card ? keys : 0.0,
                              foot: foot,
                              still: Moves.of(context) == Moves.none,
                              lift: several ? 0.0 : lift,
                              child: RawGestureDetector(
                                behavior: HitTestBehavior.opaque,
                                excludeFromSemantics: true,
                                gestures: widget.onOpenChanged == null
                                    ? const {}
                                    : _gestures,
                                child: ListenableBuilder(
                                  listenable: _motion,
                                  builder: (context, child) {
                                    final shape = cover
                                        ? const GlassShape.rounded(0)
                                        : widget.shape ??
                                              (card
                                                  ? const GlassShape.rounded(32)
                                                  : _foot());
                                    final pane = GlassPane(
                                      look: look,
                                      shape: shape,
                                      dpr: MediaQuery.devicePixelRatioOf(
                                        context,
                                      ),
                                      touch: Moves.of(context)
                                          .touch(widget.touch),
                                      motion: _touched,
                                      change: _change,
                                      child: CustomPaint(
                                        painter: _Opaque(
                                          _motion,
                                          shape,
                                          look.dark,
                                          card: card,
                                          grouped: widget.grouped,
                                        ),
                                        // What lies on it ends at its outline, as a list that runs past the foot of Apple's sheet ends in its round
                                        // corners.
                                        child: GlassWords(
                                          brightness: look.dark
                                              ? Brightness.dark
                                              : Brightness.light,
                                          panel: look.thin > 0,
                                          child: ClipPath(
                                            clipper: _Outline(shape),
                                            child: child,
                                          ),
                                        ),
                                      ),
                                    );
                                    return card
                                        ? CustomPaint(
                                            painter: _Lifted(_motion, shape),
                                            child: pane,
                                          )
                                        : pane;
                                  },
                                  // Going, nothing in it takes the focus.
                                  child: ExcludeFocus(
                                    excluding: !widget.open,
                                    // What opens on it keeps its room as it was.
                                    child: RawPopoverPadding(
                                      padding: outer,
                                      // A list on it hands the finger over to the sheet at its top.
                                      child: ScrollConfiguration(
                                        behavior: _HandOver(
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
                                                  n.metrics.minScrollExtent +
                                                      .5;
                                            }
                                            return false;
                                          },
                                          child: Listener(
                                            onPointerDown: _down,
                                            child: Focus(
                                              focusNode: _inside,
                                              includeSemantics: false,
                                              child: _withGrabber(
                                                grabber
                                                    ? widget.heights ?? const []
                                                    : null,
                                                shown: !cover,
                                                look.dark,
                                                RepaintBoundary(
                                                  // Come out to the foot of the screen, its content still ends at the keyboard.
                                                  child: ListenableBuilder(
                                                    listenable: _motion,
                                                    builder: (context, child) => Padding(
                                                      padding: EdgeInsets.only(
                                                        bottom: lift == 0
                                                            ? 0
                                                            : lift +
                                                                  (card
                                                                      ? 0
                                                                      : margin *
                                                                            _motion.wide),
                                                      ),
                                                      child: child,
                                                    ),
                                                    child: MediaQuery.removeViewInsets(
                                                      context: context,
                                                      removeBottom: true,
                                                      // Raised, as all that lies on Apple's sheets is: its cards a step lighter in the dark.
                                                      child: OnSheet(
                                                        ground:
                                                            _motion.groundNote,
                                                        grouped: widget.grouped,
                                                        child: PresentedLevel(
                                                          level:
                                                              PresentedLevel.of(
                                                                this.context,
                                                              ) +
                                                              1,
                                                          child: SafeArea(
                                                            left: cover,
                                                            right: cover,
                                                            top: false,
                                                            bottom: false,
                                                            minimum:
                                                                EdgeInsets.only(
                                                                  top: cover
                                                                      ? _coverTop
                                                                      : 0,
                                                                ),
                                                            child: Builder(
                                                              builder: widget
                                                                  .content,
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

/// The sheet's side of a list on it: while the list's finger moves the sheet.
class _Hand {
  _Hand(this._sheet);
  final _GlassSheetState _sheet;

  /// Whether the list's finger came down with the list at its top. One that came down with it scrolled takes it back to its top and no
  /// further, the list bouncing there, as on iPhone, where the sheet stays put however fast the finger goes on.
  bool fromTop = true;

  /// Whether the list's finger moves the sheet now.
  bool active = false;

  /// How far the sheet lies below its place.
  double get down => _sheet._motion.down;

  /// Whether a finger may move the sheet.
  bool get free => _sheet.widget.onOpenChanged != null && _sheet.widget.open;

  void move(double way) {
    final sheet = _sheet;
    if (!active) {
      active = true;
      sheet._way = 0;
      sheet._grabbed = sheet._motion.down - sheet._motion.grown;
      sheet._motion.grab();
    }
    sheet._motion.drag(sheet._way += way);
  }

  void end(double speed) {
    if (!active) return;
    active = false;
    _sheet._letGo(speed);
  }
}

/// Gives the lists on a sheet [_SheetPhysics].
class _HandOver extends ScrollBehavior {
  const _HandOver(this.inner, this.hand);
  final ScrollBehavior inner;
  final _Hand hand;

  @override
  ScrollPhysics getScrollPhysics(BuildContext context) =>
      _SheetPhysics(hand, parent: inner.getScrollPhysics(context));

  @override
  Widget buildScrollbar(
    BuildContext context,
    Widget child,
    ScrollableDetails details,
  ) => inner.buildScrollbar(context, child, details);

  @override
  Widget buildOverscrollIndicator(
    BuildContext context,
    Widget child,
    ScrollableDetails details,
  ) => inner.buildOverscrollIndicator(context, child, details);

  @override
  Set<PointerDeviceKind> get dragDevices => inner.dragDevices;

  @override
  bool shouldNotify(_HandOver old) => inner != old.inner || hand != old.hand;
}

/// A list on a sheet: a finger that pulls it down at its top pulls the sheet instead, and pushes the sheet back up before the list scrolls on.
/// A finger that set off on the list scrolled away takes it to its top and on past it, the sheet staying where it is, as Apple's; past an
/// edge the list gives less than a page's under a large title.
class _SheetPhysics extends ScrollPhysics {
  const _SheetPhysics(this.hand, {super.parent});
  final _Hand hand;

  // Past an edge it lies .437 d (1 - e^(-f / .753 d)) past it for f points of finger, d its length on screen: some .58 of the finger at
  // first, .44 by 300 points. (A Form on the large sheet of an iPhone 16e scrolled 209 down, a finger down 510 points in 1.34 s: the list to
  // its top and 130 past, the sheet still; an inline list on its page, the same within 5 points to 500 of finger.) Letting go is the
  // parent's.
  static const _give = .437, _reach = .753;
  static double _past(double finger, double d) =>
      _give * d * (1 - math.exp(-finger / (_reach * d)));
  static double _fingerFor(double past, double d) =>
      -_reach * d * math.log(1 - math.min(past / (_give * d), 1 - 1e-9));

  bool get _bounces {
    for (ScrollPhysics? p = parent; p != null; p = p.parent) {
      if (p is BouncingScrollPhysics) return true;
    }
    return false;
  }

  // As the parent's, along this list's own give past an edge where the list may go past it.
  double _pull(ScrollMetrics position, double offset) {
    if (position.axis != Axis.vertical || !_bounces) {
      return super.applyPhysicsToUserOffset(position, offset);
    }
    final view = position.viewportDimension,
        d = view > 0 && view.isFinite ? view : 800.0;
    final toStart = offset > 0, step = offset.abs(), sign = offset.sign;
    final ahead = toStart
        ? position.minScrollExtent - position.pixels
        : position.pixels - position.maxScrollExtent;
    final behind = toStart
        ? position.pixels - position.maxScrollExtent
        : position.minScrollExtent - position.pixels;
    if (behind > 0) {
      // Back from past the other edge: along the same curve, and one to one once there.
      final finger = _fingerFor(behind, d);
      return sign *
          (step <= finger
              ? behind - _past(finger - step, d)
              : behind + step - finger);
    }
    final room = math.max(-ahead, 0.0);
    if (step <= room) return offset;
    final past = math.max(ahead, 0.0);
    return sign * (room + _past(_fingerFor(past, d) + step - room, d) - past);
  }

  @override
  _SheetPhysics applyTo(ScrollPhysics? ancestor) =>
      _SheetPhysics(hand, parent: buildParent(ancestor));

  @override
  double applyPhysicsToUserOffset(ScrollMetrics position, double offset) {
    if (position.axis == Axis.vertical && hand.free) {
      final top = position.axisDirection == AxisDirection.down
          ? position.pixels <= position.minScrollExtent
          : position.pixels >= position.maxScrollExtent;
      // Downwards at its top, the sheet goes.
      if (offset > 0 && top && hand.fromTop) {
        hand.move(offset);
        return 0;
      }
      // Upwards while the sheet lies lower, or rests lower than its highest place, the sheet goes up first.
      if (offset < 0 && hand.down > 0) {
        final back = math.max(offset, -hand.down);
        hand.move(back);
        final rest = offset - back;
        return rest == 0 ? 0 : _pull(position, rest);
      }
    }
    return _pull(position, offset);
  }

  @override
  Simulation? createBallisticSimulation(
    ScrollMetrics position,
    double velocity,
  ) {
    // Let go while it moved the sheet: the sheet decides, the list stays.
    if (hand.active) {
      hand.end(-velocity);
      return null;
    }
    return super.createBallisticSimulation(position, velocity);
  }
}

class _Shade extends CustomPainter {
  _Shade(this.motion, this.rising, this.standing) : super(repaint: motion);

  final SheetMotion motion;
  // Under a sheet that rises, and under one that fades in where it stands.
  final Color rising, standing;

  @override
  void paint(Canvas canvas, Size size) {
    final colour = motion.stands ? standing : rising;
    canvas.drawRect(
      Offset.zero & size,
      Paint()..color = colour.withValues(alpha: colour.a * motion.share),
    );
  }

  @override
  bool shouldRepaint(_Shade old) =>
      old.rising != rising || old.standing != standing || old.motion != motion;
}

// A sheet at the full height of the room is opaque over its glass and under what lies on it (white, and 28, 28, 30 in the dark; under a Form,
// the grouped page's 242, 242, 247, and 28, 28, 30 in the dark; a card, 243, 244, 242, and 20, 25, 18 in the dark, over every page, but
// under a Form the same grouped colours).
class _Outline extends CustomClipper<Path> {
  const _Outline(this.shape);
  final GlassShape shape;

  @override
  Path getClip(Size size) => shape.path(Offset.zero & size);

  @override
  bool shouldReclip(_Outline old) => old.shape != shape;
}

class _Opaque extends CustomPainter {
  _Opaque(
    this.motion,
    this.shape,
    this.dark, {
    required this.card,
    required this.grouped,
  }) : super(repaint: motion);

  final SheetMotion motion;
  final GlassShape shape;
  final bool dark, card, grouped;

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
      old.motion != motion;
}

// An opaque card casts a wide shadow all round, beside what its glass casts, and outside it only (over grey: as dark for some 30 points
// out, half that 57 points out: 13 % black spread 57 points past its outline, blurred by 29, not offset).
class _Lifted extends CustomPainter {
  _Lifted(this.motion, this.shape) : super(repaint: motion);

  static const _spread = 57.0, _blur = 29.0;

  final SheetMotion motion;
  final GlassShape shape;

  @override
  void paint(Canvas canvas, Size size) {
    final share = motion.opaque;
    if (share <= 0) return;
    final rect = Offset.zero & size;
    canvas
      ..save()
      ..clipPath(
        Path.combine(
          PathOperation.difference,
          Path()..addRect(rect.inflate(_spread + 4 * _blur)),
          shape.path(rect),
        ),
      )
      ..drawPath(
        shape.path(rect.inflate(_spread)),
        Paint()
          ..color = Color.fromRGBO(0, 0, 0, .132 * share)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, _blur),
      )
      ..restore();
  }

  @override
  bool shouldRepaint(_Lifted old) => old.shape != shape || old.motion != motion;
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

// A sheet's grabber (iOS 27.2): a bar 57 by 3.67 points, 5.9 below the sheet's top, in a place to press 96.4 wide around it. A button that
// takes the sheet to its next height, from the highest back to the lowest, and closes one of a single height, as Apple's does; Up and
// Down, and a screen reader's increase and decrease, take it a height up or down. Its words are ui_core's for a drag handle, and its value
// the share of the room the sheet takes, as ui_core's handle says it.
class _Grabber extends StatelessWidget {
  const _Grabber({
    required this.motion,
    required this.heights,
    required this.dark,
    required this.still,
    required this.onClose,
  });

  final SheetMotion motion;
  final List<double> heights;
  final bool dark, still;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final words = RawWidgetsLocalizations.of(context),
        shares = [...heights]..sort((a, b) => b.compareTo(a));
    return ListenableBuilder(
      listenable: motion,
      builder: (context, _) {
        final n = motion.places, at = motion.resting;
        final larger = at > 0 ? at - 1 : null,
            smaller = at < n - 1 ? at + 1 : null;
        String? share(int? at) => at == null || n < 2 || at >= shares.length
            ? null
            : words.formatPercent(shares[at].clamp(0.0, 1.0));
        void to(int? at) => at == null ? null : motion.restAt(at, still: still);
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
                  width: 96.4,
                  height: 19.3,
                  child: Align(
                    alignment: Alignment.topCenter,
                    child: Padding(
                      padding: const EdgeInsets.only(top: 5.9),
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
                          child: const SizedBox(width: 57, height: 3.67),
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

// How far into a keyboard a sheet sits that is raised for it: what shows of it is as high as it was at rest, less this (492 of 496.4
// points).
const _sink = 4.4;

// How far above its place a card is where it starts to fade in on a desktop, and where it has gone.
const _comesFrom = 33.0;

// What lies over the page under such a card.
const _greyLight = Color.fromRGBO(171, 171, 171, .6),
    _greyDark = Color.fromRGBO(21, 21, 21, .61);

// A window lower than this and wider than high is a phone on its side (an iPhone's is 375 to 440 high). There a sheet's content starts this
// far under the top, its bar's buttons 24 down, 10 more than on a sheet.
const _low = 480.0, _coverTop = 10.0;

class _Place extends SingleChildRenderObjectWidget {
  const _Place({
    required this.motion,
    required this.heights,
    required this.margin,
    required this.card,
    required this.top,
    required this.reach,
    required this.below,
    required this.foot,
    required this.still,
    required this.lift,
    super.child,
  });

  final SheetMotion motion;
  final List<double>? heights;
  // below: a keyboard a card keeps above; foot: how far above the screen's lower end a card of several heights stands; lift: how much
  // higher a keyboard makes one along the bottom; reach: how far from the top of the screen one along the bottom is at the full height.
  final double margin, top, reach, below, foot, lift;
  final Size? card; // the room of a card, or null along the bottom
  final bool still; // nothing may move

  @override
  RenderObject createRenderObject(BuildContext context) => _RenderPlace(
    motion,
    margin,
    card,
    top,
    reach,
    below,
    foot,
    lift,
    still: still,
  ).._heights = heights;

  @override
  void updateRenderObject(BuildContext context, RenderObject renderObject) =>
      (renderObject as _RenderPlace)
        ..update(margin, card, top, reach, below, foot, lift, still: still)
        .._heights = heights;
}

class _RenderPlace extends RenderShiftedBox {
  _RenderPlace(
    this._motion,
    this._margin,
    this._card,
    this._top,
    this._reach,
    this._below,
    this._foot,
    this._lift, {
    required bool still,
  }) : _still = still,
       super(null);

  final SheetMotion _motion;
  double _margin, _top, _reach, _below, _foot, _lift;
  bool _still;
  Size? _card;
  List<double>? _heights;

  // A card's room keeps this far from the top of the screen when a keyboard leaves it too little; one of several heights reaches this far
  // under the safe area's top at the full height (32 under the iPad Pro 11 inch's 24 point status bar, upright and on its side). In a window
  // without one it reaches as near the top, over the middle of the page's bar, not half way down its title.
  static const _roomTop = 42.0, _cardTop = 8.0;

  void update(
    double margin,
    Size? card,
    double top,
    double reach,
    double below,
    double foot,
    double lift, {
    required bool still,
  }) {
    _still = still;
    if (margin == _margin &&
        card == _card &&
        top == _top &&
        reach == _reach &&
        below == _below &&
        foot == _foot &&
        lift == _lift) {
      return;
    }
    _margin = margin;
    _card = card;
    _top = top;
    _reach = reach;
    _below = below;
    _foot = foot;
    _lift = lift;
    markNeedsLayout();
  }

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    _motion.addListener(markNeedsLayout);
  }

  @override
  void detach() {
    _motion.removeListener(markNeedsLayout);
    super.detach();
  }

  double _rest = 0;

  @override
  void performLayout() {
    size = constraints.biggest;
    final heights = _heights ?? const <double>[], card = _card;
    if (card != null && heights.length > 1) return _layoutCard(card, heights);
    if (card == null && heights.isNotEmpty) return _layoutAt(heights);
    _motion.full = false;
    final child = this.child!, grown = card == null ? _motion.grown : 0.0;
    var w = math.max(size.width - 2 * _margin, 0.0),
        below = _margin,
        room = math.max(size.height - 2 * _margin - _top, 0.0);
    if (card != null) {
      // A card's room is in the middle of the screen, or of what a keyboard leaves above it; no higher than [_roomTop], and then down to
      // the keyboard.
      final open = size.height - _below,
          top = math.max((open - card.height) / 2, _roomTop);
      w = card.width;
      room = math.max(
        math.min(card.height, open - (_below > 0 ? 0 : _margin) - top),
        0.0,
      );
      below = size.height - top - room;
    }
    // One of a single height is that share of its room's height, and opaque when it fills the room, as a keyboard can make it.
    final tall = card != null && heights.length == 1
        ? heights.first.clamp(0.0, 1.0) * card.height
        : null;
    _motion.fill(
      tall != null && room > 0 && tall >= room - .5,
      still: tall == null || _still,
    );
    if (grown == 0 || _rest == 0) {
      child.layout(
        tall != null
            ? BoxConstraints.tightFor(width: w, height: math.min(tall, room))
            : BoxConstraints(minWidth: w, maxWidth: w, maxHeight: room),
        parentUsesSize: true,
      );
      _rest = child.size.height;
      _motion.place(_rest, below, card == null ? _margin : 0);
    } else {
      child.layout(
        BoxConstraints.tightFor(width: w, height: _rest + grown),
        parentUsesSize: true,
      );
    }
    // Pulled up, one along the bottom gets higher, and a card goes up.
    (child.parentData! as BoxParentData).offset = Offset(
      (size.width - w) / 2,
      size.height -
          below -
          child.size.height +
          _motion.down -
          (card == null ? 0 : _motion.grown) -
          _motion.higher,
    );
  }

  // A card of several heights stands on the safe area at the foot of the screen and reaches up to [_cardTop] under the top, each height a share of that
  // room; it stays as wide and as round all the way. Otherwise as along the bottom.
  void _layoutCard(Size card, List<double> heights) {
    final child = this.child!,
        room = math.max(size.height - _foot - _top - _cardTop, 0.0),
        w = card.width;
    final shares = [...heights]..sort(),
        most = shares.last.clamp(0.0, 1.0) * room;
    _motion
      ..full = shares.last >= 1
      ..rests = [
        for (final s in shares.reversed) most - s.clamp(0.0, 1.0) * room,
      ]
      ..place(most, _foot, 0);
    final lowest = most - shares.first.clamp(0.0, 1.0) * room,
        down = _motion.down,
        high = most + _motion.grown - math.min(down, lowest);
    child.layout(
      BoxConstraints.tightFor(width: w, height: high),
      parentUsesSize: true,
    );
    (child.parentData! as BoxParentData).offset = Offset(
      (size.width - w) / 2,
      size.height - _foot - high + math.max(down - lowest, 0) - _motion.higher,
    );
  }

  // Resting at one of [heights]: as high as where it is between them, below the lowest it goes down as it is. The full height reaches up to
  // [_reach] once it has come out to the sides (the safe area's top, over the page's bar).
  void _layoutAt(List<double> heights) {
    final child = this.child!,
        room = math.max(size.height - 2 * _margin - _top, 0.0),
        w = math.max(size.width - 2 * _margin, 0.0);
    double tall(double share) => share >= 1
        ? math.max(size.height - 2 * _margin - _reach, 0.0)
        : math.max(share, 0.0) * room;
    final shares = [...heights]..sort(), most = tall(shares.last);
    _motion
      ..full = shares.last >= 1
      ..rests = [for (final s in shares.reversed) most - tall(s)]
      ..place(most, _margin, _margin);
    // A keyboard makes it higher, up to the room there is; at its natural height its content does that, padded as high as the keyboard.
    final lowest = most - tall(shares.first),
        down = _motion.down,
        base = most + _motion.grown - math.min(down, lowest);
    final high = base + math.min(_lift, math.max(room - base, 0.0));
    // On its way to the full height of the room it comes out to the sides and the foot of the screen, and up to the safe area (from 8 points
    // at the place below to none, as far as it has come).
    final out = _margin * _motion.wide;
    child.layout(
      BoxConstraints.tightFor(width: w + 2 * out, height: high + 2 * out),
      parentUsesSize: true,
    );
    (child.parentData! as BoxParentData).offset = Offset(
      (size.width - w) / 2 - out,
      size.height - _margin - high + math.max(down - lowest, 0) - out,
    );
  }

  // It fades with its glass and its shadow.
  @override
  bool get alwaysNeedsCompositing => true;

  final _fade = LayerHandle<OpacityLayer>();

  @override
  void paint(PaintingContext context, Offset offset) {
    if (_motion.out || _motion.there == 1) {
      _fade.layer = null;
      if (!_motion.out) super.paint(context, offset);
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
    super.dispose();
  }
}
