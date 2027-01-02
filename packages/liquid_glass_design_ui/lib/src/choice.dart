import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart' show PointerDeviceKind, kTouchSlop;
import 'package:flutter/rendering.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart'
    show
        RawFocusShown,
        RawPaintsNothing,
        RawSegmentedButton,
        RawTabGroup,
        RawTabGroupTab;

import 'badge_said.dart';
import 'change.dart';
import 'dim.dart' show greyShare;
import 'faint.dart';
import 'glass.dart';
import 'hover.dart';
import 'laws.dart' show GlassKind;
import 'lens.dart';
import 'pull.dart';
import 'ring.dart';
import 'run.dart';
import 'squircle.dart';
import 'style.dart';
import 'tone.dart' show GlassToned;
import 'tones.dart' show macLineEdge;

/// Builds what is on one place of a [GlassChoice]: as it looks there, or as it looks where it is [chosen].
typedef GlassChoiceBuilder = Widget Function(
  BuildContext context,
  int index,
  bool chosen,
);

/// Puts something round one [place] of a [GlassChoice], which a pointer and the keys reach. [letGo] takes the press that is on the places from
/// them, for what is round one and answers it.
typedef GlassChoiceAround = Widget Function(
  int index,
  VoidCallback letGo,
  Widget place,
);

/// What the chosen tab's words and sign, or a [sign] alone, keep at the least against what lies under them where someone asks for more
/// contrast; see [LensPane.contrast]. For everyone else 0: they are the accent itself over any page, as Apple's. Less the greyer they are under
/// what is presented, so that they go straight to their grey, which is as faint as Apple's.
@internal
double chosenHold(BuildContext context, {bool sign = false}) =>
    GlassScope.highContrastOf(context)
    ? 1 + (sign ? 2 : 3.6) * (1 - greyShare(context))
    : 0;

/// A row of places of which one is chosen. A flat fill marks it; touched, that rises into a clear lens that can be pulled along the row.
///
/// It draws neither a bar nor a track: put it on a [Glass] or on a fill of your own. Needs a [GlassScope] above it.
class GlassChoice extends StatefulWidget {
  /// The places of a tab bar: a touch anywhere calls the lens at once, a mouse's press too, and what it lies over gets larger. At rest the
  /// lens is [overlap] wider than its place.
  const GlassChoice.tabs({
    super.key,
    required this.count,
    required this.chosen,
    required this.onChosen,
    this.onChosenAgain,
    required this.itemBuilder,
    this.fill,
    this.tinted = false,
    this.brightness,
    this.semanticLabel,
    double overlap = GlassChoice.overlap,
  }) : line = null,
       off = const {},
       around = null,
       held = const {},
       _tabbed = true,
       _asTabs = true,
       _atOnce = true,
       _own = false,
       _overlap = overlap,
       _grows = 1,
       _gap = 0,
       _give = .07,
       _swell = 1.16,
       _feel = _tabs,
       _calm = _calmTabs,
       _axis = Axis.horizontal,
       _ends = null;

  /// The places of a tab bar along the top of a wide screen: as [GlassChoice.tabs], but each is as wide as what is on it, none gets
  /// larger, and what is on the one the lens belongs to looks chosen all over, not only under the lens. Leave some space beside the words.
  const GlassChoice.strip({
    super.key,
    required this.count,
    required this.chosen,
    required this.onChosen,
    this.onChosenAgain,
    required this.itemBuilder,
    this.fill,
    this.tinted = false,
    this.brightness,
    this.semanticLabel,
  }) : line = null,
       off = const {},
       around = null,
       held = const {},
       _tabbed = true,
       _asTabs = true,
       _atOnce = true,
       _own = true,
       _overlap = 0,
       _grows = 1,
       _gap = 0,
       _give = .07,
       _swell = 1,
       _feel = _strip,
       _calm = _calmTabs,
       _axis = Axis.horizontal,
       _ends = null;

  /// The places of a tab bar that stands upright: as [GlassChoice.tabs], but one under another, each as high as the rest and wider than
  /// high. At rest the lens is [overlap] higher than its place, as a tab bar's is wider than its, with half of that left before the first
  /// place and after the last. The lens grows by the share [grows] of what a tab bar's does. At the ends it presses against what it lies on,
  /// [ends] points past them, and gets shorter there.
  const GlassChoice.rail({
    super.key,
    required this.count,
    required this.chosen,
    required this.onChosen,
    this.onChosenAgain,
    required this.itemBuilder,
    this.fill,
    this.tinted = false,
    this.brightness,
    this.semanticLabel,
    double grows = 1,
    double ends = 3,
    double overlap = 0,
  }) : line = null,
       off = const {},
       around = null,
       held = const {},
       _tabbed = true,
       _asTabs = true,
       _atOnce = true,
       _own = false,
       _overlap = overlap,
       _grows = grows,
       _gap = 0,
       _give = .07,
       _swell = 1.16,
       _feel = _tabs,
       _calm = _calmTabs,
       _axis = Axis.vertical,
       _ends = ends;

  /// The places of a segmented control: the lens can be pulled from where it is, and goes to another place once that is let go. At rest it
  /// stays [inset] inside its place. With [atOnce] it goes to a pressed place at once, as in a tab bar; in a Mac's bar ([macBar]) it does so
  /// too, and grows and gives less. With [asTabs] a screen reader and the keys take them for tabs. In [line]'s colour a hairline stands
  /// between two places that are both not chosen. Those that are [off] can't be chosen, and the lens goes past them. What [around] puts round
  /// one opens where a mouse is held on it, on those in [held]: there the lens waits for the click or the pull.
  const GlassChoice.segments({
    super.key,
    required this.count,
    required this.chosen,
    required this.onChosen,
    required this.itemBuilder,
    this.fill,
    this.brightness,
    this.semanticLabel,
    double inset = 2,
    bool atOnce = false,
    bool macBar = false,
    bool asTabs = false,
    this.line,
    this.off = const {},
    this.around,
    this.held = const {},
  }) : onChosenAgain = null,
       tinted = false,
       _tabbed = false,
       _asTabs = asTabs,
       _atOnce = atOnce || macBar,
       _own = false,
       _overlap = -2 * inset,
       _grows = 1,
       _gap = inset,
       _give = macBar ? .06 : .14,
       _swell = 1,
       _feel = macBar ? _macSegments : _segments,
       _calm = const LensFeel.flat(fades: true),
       _axis = Axis.horizontal,
       _ends = null;

  /// How much wider than its place the lens of a tab bar is at rest.
  static const overlap = 13.1;

  // What both have in common.
  static const LensSpring _follow = (rate: 29.5, damping: .86),
      _go = (rate: 16.1, damping: .83),
      _rise = (rate: 26.8, damping: .99),
      _swings = (rate: 10.2, damping: .345);
  static const _swing = .0072, _lag = .26, _top = 880.0;

  static const _calmTabs = LensFeel.flat(
    follow: (rate: 37.6, damping: 1.22),
    wait: .02,
  );

  static const _tabs = LensFeel(
    growth: Size(16.6, 16),
    squash: 1.45,
    sway: .82,
    follow: _follow,
    go: _go,
    call: (rate: 21, damping: .87),
    wait: .02,
    jolt: .05,
    rise: _rise,
    fall: (rate: 17.2, damping: .99),
    swing: _swing,
    swings: _swings,
    lag: _lag,
    top: _top,
    stay: .23,
    clear: .025,
    fade: 0,
    trace: .29,
    rim: LensRim(
      reach: 27.1,
      back: 2.18,
      backReach: 8.5,
      step: 2.2,
      fringe: 16.5,
      side: .304,
      ends: .69,
    ),
  );

  // The rim lies between the other two's, as its height does.
  static const _strip = LensFeel(
    growth: Size(16.6, 16),
    squash: 1.16,
    follow: _follow,
    go: _go,
    call: (rate: 37, damping: .98),
    wait: .007,
    rise: _rise,
    fall: (rate: 17.2, damping: .99),
    swing: .0103,
    swings: (rate: 14.3, damping: .5),
    lag: .053,
    late: .053,
    top: _top,
    stay: .23,
    clear: .025,
    fade: 0,
    trace: .29,
    square: .72,
    rim: LensRim(
      reach: 32.2,
      back: 1.5,
      backReach: 6.4,
      step: 1.95,
      fringe: 11.7,
      side: .4,
      ends: .74,
      line: .62,
      ink: 1.35,
    ),
  );

  static const _segments = LensFeel(
    growth: Size(24.7, 15.2),
    squash: 1.2,
    // As far as iPhone's stretches as it lands (13.7 points wider, then 16 narrower, then still by 880 ms).
    sway: .75,
    follow: _follow,
    go: _go,
    call: (rate: 17, damping: .89),
    rise: _rise,
    fall: (rate: 23, damping: .99),
    swing: _swing,
    swings: _swings,
    lag: _lag,
    top: _top,
    stay: .22,
    clear: .012,
    fade: .1,
    trace: .32,
    rim: _segmentsRim,
  );

  // In a Mac's bar, on places of 51 by 28.
  static const _macSegments = LensFeel(
    growth: Size(20.4, 16.3),
    squash: 1.2,
    sway: .75,
    follow: _follow,
    go: _go,
    call: (rate: 17, damping: .89),
    rise: _rise,
    fall: (rate: 23, damping: .99),
    swing: _swing,
    swings: _swings,
    lag: _lag,
    top: _top,
    stay: .22,
    clear: .012,
    fade: .1,
    trace: .32,
    rim: _segmentsRim,
  );

  static const _segmentsRim = LensRim(
    reach: 36.2,
    back: 1.25,
    backReach: 4.73,
    step: 1,
    fringe: 9.32,
    side: .568,
    ends: .78,
  );

  /// How many places there are.
  final int count;

  /// The chosen one.
  final int chosen;

  /// Called when another one is chosen; the row doesn't answer when null.
  final ValueChanged<int>? onChosen;

  /// The places nobody can choose now. One of them may still be the chosen one.
  final Set<int> off;

  /// Called when the chosen one is pressed, by a finger, a key or a screen reader; not when the lens was pulled away and back.
  final VoidCallback? onChosenAgain;

  /// What is on the places.
  final GlassChoiceBuilder itemBuilder;

  /// What lies round each place; null: nothing.
  final GlassChoiceAround? around;

  /// The places that something in [around] opens out of where a mouse is held on them.
  final Set<int> held;

  /// The colour that marks the chosen place at rest.
  ///
  /// Null, as tabs have it, makes the place glass: it blurs and deepens what is under it, and coloured words on it get lighter or darker with that.
  final Color? fill;

  /// Whether it lies on glass of a colour of its own. There the lens's rim and the light inside it are stronger, so that it shows as it goes.
  final bool tinted;

  /// The colour of the hairlines between places that aren't chosen; none when null.
  final Color? line;

  /// Light or dark; null follows the platform.
  final Brightness? brightness;

  /// The name for a screen reader.
  final String? semanticLabel;

  // Whether they are a tab bar's places, whether they are tabs to a screen reader and the keys, whether a touch calls the lens at once, and
  // whether places are as wide as what is on them.
  final bool _tabbed, _asTabs, _atOnce, _own;
  // How much wider than its place the lens is at rest, which share of its feel's growth it has, how far it stays from the upper and lower edge,
  // how much it gives way past the ends, and how much larger what it lies over gets.
  final double _overlap, _grows, _gap, _give, _swell;
  final LensFeel _feel, _calm; // the other one where less is to move
  final Axis _axis; // which way the places follow each other
  // How far past the places the lens presses against what it lies on.
  final double? _ends;

  LensRoom _room(
    Size size,
    List<double>? widths,
    TextDirection direction,
    Moves moves,
    GlassStyle style,
  ) {
    final upright = _axis == Axis.vertical,
        margin = math.max(_overlap, 0.0) / 2,
        pitch = ((upright ? size.height : size.width) - 2 * margin) / count;
    final own = widths?.length == count && !upright ? widths : null;
    return LensRoom(
      size: size,
      rest: upright
          ? Size(size.width - 2 * _gap, pitch + _overlap)
          : Size(pitch + _overlap, size.height - 2 * _gap),
      margin: margin,
      pitch: pitch,
      count: count,
      widths: own,
      swell: moves == Moves.all && own == null ? _swell : 1,
      grows: _grows,
      feel: switch (moves) {
        Moves.all => _feel.felt(style),
        Moves.calm => _calm,
        Moves.none => const LensFeel.flat(jumps: true),
      },
      rtl: !upright && direction == TextDirection.rtl,
      axis: _axis,
      ends: _ends,
    );
  }

  @override
  State<GlassChoice> createState() => _GlassChoiceState();
}

class _GlassChoiceState extends State<GlassChoice>
    with TickerProviderStateMixin {
  late final LensMotion _motion = LensMotion(this);
  late int _going = widget.chosen;
  int? _pressed; // let go there, the lens comes
  bool _over = false; // the press has ended, though the finger is still down
  double? _base, _from; // the lens is held: from where, by a finger from where
  bool _pulled = false; // it was pulled along, not only pressed
  LensPull? _pull;
  // Where a mouse on a desktop came down, until it is held longer than a click or dragged: let go before that, it was a click.
  Offset? _clicked;
  Timer? _clicking;
  // Ours: held longer than this, a mouse press is no longer a click.
  static const _click = Duration(milliseconds: 250);
  final _ring = ValueNotifier<int?>(null); // the keyboard is there
  final _widths = _Widths();
  final _badges = _Badges();

  // Only tabs on a bar have badges.
  Widget _lensRow({required bool under, required Widget child}) =>
      widget._tabbed
      ? _LensRow(badges: under ? null : _badges, child: child)
      : child;

  // Also where the row goes on under something else that asks, as a tab bar does that gets an accessory.
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    context.getInheritedWidgetOfExactType<LensKnown>()?.tell(_motion);
  }

  @override
  void didUpdateWidget(GlassChoice old) {
    super.didUpdateWidget(old);
    final count = widget.count;
    if (_ring.value case final place? when place >= count) _ring.value = null;
    // A press on a place that is taken away is over. Nobody pressed the one that is under it now.
    final held = _held;
    if (widget.onChosen == null ||
        held != null && held >= count ||
        widget.off.contains(_pressed)) {
      _cancel();
    }
    if (widget.chosen != _going && _base == null) _go(widget.chosen);
  }

  @override
  void dispose() {
    _clicking?.cancel();
    _motion.dispose();
    _ring.dispose();
    super.dispose();
  }

  // The lens belongs to that place now.
  void _turn(int place) {
    if (place == _going) return;
    widget._own ? setState(() => _going = place) : _going = place;
  }

  // Round the lens the keyboard's ring lies on, or round another place if the app doesn't follow the keys. One over the other the places touch:
  // there a Mac's ring lies within its place, off the next one's name.
  Path? _ringed(int? place, {required bool round}) {
    final room = _motion.room;
    if (room == null || place == null) return null;
    final lap = round && widget._axis == Axis.vertical ? Ring.wide : 0.0;
    if (place == _going) return Squircle.path(_motion.outline.deflate(lap));
    final x = room.middle(place), rest = room.restAt(x);
    return const GlassShape.capsule().path(
      Rect.fromCenter(
        center: room.centre(x),
        width: rest.width,
        height: rest.height,
      ).deflate(lap),
    );
  }

  // Under a finger up, over and down again. Anything else glides it flat, as a click does, the lens being for seeing what is under a finger: a
  // key, a tap through semantics (a click on the web comes this way when semantics is on) and a change the app makes. On a desktop always.
  void _go(int place, {bool finger = false}) {
    _turn(place);
    final room = _motion.room;
    if (room == null) return;
    // The room is as it was laid out last: a place that has just been added is not in it yet, and the lens sets out for the last one that is.
    // Laid out again, it goes on to its own.
    final to = room.middle(math.min(place, room.count - 1));
    if (!finger || presentsAsDesktop(context)) return _motion.glide(to);
    _motion
      ..lift()
      ..call(to)
      ..drop();
  }

  void _choose(int place) {
    if (place == widget.chosen) {
      if (!_pulled) widget.onChosenAgain?.call();
      return;
    }
    widget.onChosen?.call(place);
    // Back where it was if the app leaves it there.
    SchedulerBinding.instance.addPostFrameCallback((_) {
      if (mounted && _base == null && widget.chosen != _going) {
        _go(widget.chosen);
      }
    });
    SchedulerBinding.instance.ensureVisualUpdate();
  }

  // On a desktop a mouse click moves a segmented control's choice with no lens, as a Mac's does on a page. Held longer than a click, or
  // dragged, the mouse takes the lens as a finger does, from where it came down. Tabs raise it at once under any press, a mouse's too, as a
  // finger's, and so do segments in a Mac's bar.
  void _down(Offset at) {
    _over = false;
    final room = _motion.room!,
        held = widget.held.contains(room.nearest(room.along(at)));
    if ((held || !widget._atOnce) && _byMouse) {
      _clicked = at;
      if (!held) _clicking = Timer(_click, () => mounted ? _take(at) : null);
      return;
    }
    _take(at);
  }

  // Pressed by a desktop's mouse; an iPad's is taken as a finger.
  bool get _byMouse =>
      _pull?.kind == PointerDeviceKind.mouse && presentsAsDesktop(context);

  // The place that is pressed or that the lens is held on, if any.
  int? get _held {
    if (_base != null) return _going;
    final room = _motion.room;
    if (_clicked case final down? when room != null) {
      return room.nearest(room.along(down));
    }
    return _pressed;
  }

  // Whether a mouse at [at] is on the row, or beside it by no more than a press may slip.
  bool _onRow(Offset at) =>
      (Offset.zero & _motion.room!.size).inflate(8).contains(at);

  void _take(Offset at) {
    _clicked = null;
    _clicking?.cancel();
    final room = _motion.room!, place = room.nearest(room.along(at));
    if (widget.off.contains(place)) return;
    if (!widget._atOnce && place != _going) {
      return setState(() => _pressed = place);
    }
    _base = room.middle(place);
    _from = room.along(at);
    _pulled = false;
    _turn(place);
    _motion
      ..lift()
      ..call(_base!);
  }

  void _move(Offset at) {
    if (_over) return;
    final room = _motion.room!;
    if (_clicked case final down?) {
      if ((room.along(at) - room.along(down)).abs() <= 3 && _onRow(at)) return;
      _take(down);
    }
    final base = _base;
    if (base == null) {
      // Pressed on one that isn't chosen, the press goes along to whichever it is over, and that one is chosen as it is let go; on the chosen
      // one, none is. A finger is never let go of, however far off the row it is; a Mac's mouse is, beside the row.
      final near = room.nearest(room.along(at));
      final pressed =
          near != _going &&
              !widget.off.contains(near) &&
              (!_byMouse || _onRow(at))
          ? near
          : null;
      if (pressed != _pressed) setState(() => _pressed = pressed);
      return;
    }
    if ((room.along(at) - _from!).abs() > kTouchSlop) _pulled = true;
    final x = base + room.along(at) - _from!,
        first = room.middle(0),
        last = room.middle(room.count - 1),
        a = math.min(first, last),
        b = math.max(first, last);
    // Apple's: the finger chooses, wherever it holds the lens. A place is left once the finger leaves where the lens rests on it.
    final finger = room.along(at);
    if ((finger - room.middle(_going)).abs() >
        room.lengthOf(room.restAt(room.middle(_going))) / 2) {
      final near = room.nearest(finger);
      if (!widget.off.contains(near)) _turn(near);
    }
    // Past the ends it gives way a little.
    _motion.follow(
      x.clamp(a, b) + widget._give * room.feel.give * (x - x.clamp(a, b)),
    );
  }

  void _up(double speed) {
    final room = _motion.room!, pressed = _pressed;
    if (_clicked case final down?) {
      final place = room.nearest(room.along(down));
      _clicked = null;
      _clicking?.cancel();
      if (widget.off.contains(place)) return;
      _turn(place);
      _motion.glide(room.middle(place));
      _choose(place);
    } else if (_base != null) {
      _base = null;
      _motion
        ..go(room.middle(_going))
        ..drop();
      _choose(_going);
      _pulled = false;
    } else if (pressed != null) {
      setState(() => _pressed = null);
      _go(pressed, finger: true);
      _choose(pressed);
    }
  }

  // Something else took the finger, or there is nothing to choose any more.
  void _cancel() {
    _over = true;
    _clicked = null;
    _clicking?.cancel();
    if (_pressed != null) setState(() => _pressed = null);
    _pulled = false;
    if (_base == null) return;
    _base = null;
    final room = _motion.room!;
    _turn(widget.chosen);
    _motion
      ..go(room.middle(math.min(_going, room.count - 1)))
      ..drop();
  }

  // Two rows lie one above the other: the lens shows the [chosen] one, and the other is cut out there.
  Widget _row({required bool chosen, bool still = false}) {
    if (chosen) {
      return _side([
        for (var i = 0; i < widget.count; i++)
          widget.itemBuilder(context, i, !widget._own || i == _going),
      ], measures: false);
    }
    final choose = widget.onChosen;
    if (widget._asTabs) {
      return RawTabGroup<int>(
        orientation: widget._axis,
        groupValue: widget.chosen,
        onChanged: choose == null ? null : _choose,
        semanticLabel: widget.semanticLabel,
        child: _side([
          for (var i = 0; i < widget.count; i++)
            _round(
              i,
              _Tab(
                place: i,
                ring: _ring,
                enabled: !widget.off.contains(i),
                child: _face(i, still: still),
              ),
            ),
        ], measures: true),
      );
    }
    return RawSegmentedButton<int>(
      options: [for (var i = 0; i < widget.count; i++) i],
      isEnabled: (i) => !widget.off.contains(i),
      selected: {widget.chosen},
      onSelectionChanged: choose == null
          ? null
          : (places) => _choose(places.first),
      semanticLabel: widget.semanticLabel,
      minimumSize: Size.zero,
      layoutBuilder: (context, places) => _side([
        for (final (i, place) in places.indexed) _round(i, place),
      ], measures: true),
      itemBuilder: (context, i, _) => _face(i, still: still),
    );
  }

  Widget _round(int i, Widget place) =>
      widget.around?.call(i, _cancel, place) ?? place;

  Widget _side(List<Widget> places, {required bool measures}) =>
      widget._axis == Axis.vertical
      ? Padding(
          padding: EdgeInsets.symmetric(
            vertical: math.max(widget._overlap, 0) / 2,
          ),
          child: Column(
            children: [for (final place in places) Expanded(child: place)],
          ),
        )
      : widget._own
      ? _Places(widths: _widths, measures: measures, children: places)
      : widget._tabbed
      ? Padding(
          padding: EdgeInsets.symmetric(horizontal: widget._overlap / 2),
          child: _Places(
            widths: _widths,
            measures: measures,
            beside: 16,
            children: places,
          ),
        )
      : Padding(
          padding: EdgeInsets.symmetric(
            horizontal: math.max(widget._overlap, 0) / 2,
          ),
          child: Row(
            children: [for (final place in places) Expanded(child: place)],
          ),
        );

  // What is on a place where the lens is not. A pointer over it changes nothing, on a desktop too: a mark there would lie beside the chosen
  // one and look like a second choice.
  Widget _face(int i, {required bool still}) => _Cut(
    motion: _motion,
    child: Eased(
      to: i == _pressed ? .27 : 1,
      seconds: still
          ? 0
          : i == _pressed
          ? .47
          : .2,
      curve: Curves.easeOut,
      builder: (context, share, child) =>
          Strength(strength: share, child: child),
      child: RepaintBoundary(
        child: NameFirst(
          child: widget._own
              // As wide as the wider one of its two looks.
              ? Stack(
                  alignment: Alignment.center,
                  children: [
                    Visibility(
                      visible: false,
                      maintainState: true,
                      maintainAnimation: true,
                      maintainSize: true,
                      // Its badge stands over the lens once, for the look that shows.
                      child: _lensRow(
                        under: true,
                        child: widget.itemBuilder(context, i, i != _going),
                      ),
                    ),
                    widget.itemBuilder(context, i, i == _going),
                  ],
                )
              : widget.itemBuilder(context, i, false),
        ),
      ),
    ),
  );

  // Its motion repaints only itself: the page around it, which glass elsewhere sees, stays as it is.
  @override
  Widget build(BuildContext context) => RepaintBoundary(child: _build(context));

  Widget _build(BuildContext context) {
    final look = lookOf(context, GlassKind.regular, widget.brightness),
        dark = look.dark;
    final moves = Moves.of(context), still = moves == Moves.none;
    final direction = Directionality.of(context);
    final style = pageStyle(context);
    LensRoom room(Size size) => widget._room(
      size,
      widget._own || !_widths.even ? _widths.of : null,
      direction,
      moves,
      style,
    );
    // Other words may be wider while the row stays as large as it is.
    _widths.changed = () {
      if (_motion.room case final old?) _motion.settle(room(old.size), _going);
    };
    final row = RawGestureDetector(
      behavior: HitTestBehavior.opaque,
      excludeFromSemantics: true,
      gestures: {
        if (widget.onChosen != null)
          LensPull: GestureRecognizerFactoryWithHandlers<LensPull>(
            () => LensPull(debugOwner: this),
            (r) => (_pull = r)
              ..atOnce = widget._atOnce
              ..leaves = false
              ..axis = widget._axis
              ..onDown = _down
              ..onMove = _move
              ..onUp = _up
              ..onCancel = _cancel,
          ),
      },
      child: LensPlaces(
        motion: _motion,
        place: () => _going,
        make: room,
        child: Stack(
          clipBehavior: Clip.none,
          fit: StackFit.passthrough,
          children: [
            if (widget.line case final color?)
              Positioned.fill(
                child: IgnorePointer(
                  child: CustomPaint(painter: _Lines(_motion, color)),
                ),
              ),
            _lensRow(under: false, child: _row(chosen: false, still: still)),
            Positioned.fill(
              // A pointer finds the places below it.
              child: IgnorePointer(
                child: ExcludeSemantics(
                  // Along with the glass it lies on.
                  child: Eased(
                    to: dark ? 1 : 0,
                    seconds: still ? 0 : GlassChange.duration,
                    curve: GlassChange.curve(dark: dark),
                    builder: (context, dark, child) => LensPane(
                      motion: _motion,
                      fill: widget.fill,
                      tinted: widget.tinted,
                      contrast: widget._tabbed ? chosenHold(context) : 0,
                      dark: dark,
                      dpr: MediaQuery.devicePixelRatioOf(context),
                      look: look,
                      keep: pageStyle(context).feel != GlassFeel.standard,
                      child: child,
                    ),
                    child: RepaintBoundary(
                      child: _lensRow(under: true, child: _row(chosen: true)),
                    ),
                  ),
                ),
              ),
            ),
            if (widget._tabbed) ...[
              Positioned.fill(child: _BadgesOver(_badges, _motion)),
              Positioned.fill(
                child: IgnorePointer(
                  child: ValueListenableBuilder(
                    valueListenable: _ring,
                    builder: (context, place, child) => Ring.along(
                      shown: place != null,
                      outline: (size, {required round}) =>
                          _ringed(place, round: round),
                      follows: _motion,
                      child: child,
                    ),
                    child: const SizedBox.expand(),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
    // Round the places too, where a press takes the nearest one.
    return MouseRegion(
      cursor: widget.onChosen == null
          ? MouseCursor.defer
          : SystemMouseCursors.click,
      child: row,
    );
  }
}

/// Tells what holds a [GlassChoice] which lens lies over it.
@internal
class LensKnown extends InheritedWidget {
  /// Calls [tell] for the choice below it.
  const LensKnown({super.key, required this.tell, required super.child});

  /// Told as the choice is there first, and when it comes from elsewhere.
  final ValueSetter<LensMotion> tell;

  @override
  bool updateShouldNotify(LensKnown old) => false;
}

/// Which of the two rows of a [GlassChoice] of tabs this is: the one beside the lens has [badges], the one under it none.
class _LensRow extends InheritedWidget {
  const _LensRow({required this.badges, required super.child});

  final _Badges? badges;

  @override
  bool updateShouldNotify(_LensRow old) => badges != old.badges;
}

/// Lays [child], a badge on a tab, over the lens. The sign and the name of a held tab grow under the glass and bend at its rim; the badge
/// keeps its place on the bar and stays whole, also while the rim passes over it. Elsewhere it is [child] alone.
@internal
class OverLens extends StatelessWidget {
  /// Lays [child] over the lens.
  const OverLens({super.key, required this.child});

  /// The badge.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final row = context.dependOnInheritedWidgetOfExactType<_LensRow>();
    if (row == null) return child;
    final badges = row.badges;
    return badges == null
        ? const SizedBox.shrink()
        : _Lifted(badges: badges, child: child);
  }
}

// The badges of a bar, and what paints them.
class _Badges {
  final lifted = <_RenderLifted>{};
  _RenderBadges? over;
}

// Takes the room of a badge in its row, and leaves painting it to what lies over the lens.
class _Lifted extends SingleChildRenderObjectWidget {
  const _Lifted({required this.badges, required super.child});

  final _Badges badges;

  @override
  _RenderLifted createRenderObject(BuildContext context) =>
      _RenderLifted(badges);
}

class _RenderLifted extends RenderProxyBox {
  _RenderLifted(this._badges);

  final _Badges _badges;
  final _layer = LayerHandle<TransformLayer>();
  Matrix4? _at;

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    _badges.lifted.add(this);
    _badges.over?.markNeedsPaint();
  }

  @override
  void detach() {
    _badges.lifted.remove(this);
    _badges.over?.markNeedsPaint();
    super.detach();
  }

  @override
  void markNeedsPaint() {
    super.markNeedsPaint();
    _badges.over?.markNeedsPaint();
  }

  // Its row was painted anew. Where it has moved in it, it is painted there in the next frame.
  @override
  void paint(PaintingContext context, Offset offset) {
    final over = _badges.over;
    if (over == null || _at == null || getTransformTo(over) == _at) return;
    SchedulerBinding.instance.addPostFrameCallback((_) {
      if (over.attached) over.markNeedsPaint();
    });
  }

  void _paintOver(PaintingContext context, Offset offset, Matrix4 lens) {
    final at = _at = getTransformTo(_badges.over);
    _layer.layer = context.pushTransform(
      needsCompositing,
      offset,
      lens.multiplied(at),
      super.paint,
      oldLayer: _layer.layer,
    );
  }

  @override
  void dispose() {
    _layer.layer = null;
    super.dispose();
  }
}

// Paints the badges of a bar over its lens.
class _BadgesOver extends LeafRenderObjectWidget {
  const _BadgesOver(this.badges, this.motion);

  final _Badges badges;
  final LensMotion motion;

  @override
  _RenderBadges createRenderObject(BuildContext context) =>
      _RenderBadges(badges, motion);
}

class _RenderBadges extends RenderBox {
  _RenderBadges(this._badges, this._motion);

  // Measured on Apple's: a badge of 19 points is 17.3 under the lens, and as much nearer to its middle.
  static const _smaller = .91;

  final _Badges _badges;
  final LensMotion _motion;

  @override
  bool get sizedByParent => true;

  @override
  Size computeDryLayout(BoxConstraints constraints) => constraints.biggest;

  @override
  bool hitTestSelf(Offset position) => false;

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    _badges.over = this;
    _motion.addListener(markNeedsPaint);
  }

  @override
  void detach() {
    _motion.removeListener(markNeedsPaint);
    if (_badges.over == this) _badges.over = null;
    super.detach();
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    for (final badge in _badges.lifted) {
      if (!badge.attached || !badge.hasSize) continue;
      badge._paintOver(context, offset, _under(badge));
    }
  }

  // How the lens shows [badge]: smaller by as much of it as lies under the glass, towards the lens's middle.
  Matrix4 _under(RenderBox badge) {
    if (_motion.room == null || _motion.rise == 0) return Matrix4.identity();
    final lens = _motion.outline.outerRect,
        at = MatrixUtils.transformRect(
          badge.getTransformTo(this),
          Offset.zero & badge.size,
        ),
            // How far it is in from the rim of a capsule: its ends are half circles round the ends of a line.
            half =
            lens.shortestSide / 2,
        off = at.center - lens.center,
        deep =
            half -
            Offset(
              math.max(off.dx.abs() - math.max(lens.width / 2 - half, 0), 0),
              math.max(off.dy.abs() - math.max(lens.height / 2 - half, 0), 0),
            ).distance,
        share = clampDouble(deep / (at.shortestSide / 2), 0, 1),
        k = 1 - (1 - _smaller) * _motion.rise * share * share * (3 - 2 * share),
        middle = lens.center;
    return Matrix4.translationValues(middle.dx, middle.dy, 0)
      ..scaleByDouble(k, k, 1, 1)
      ..translateByDouble(-middle.dx, -middle.dy, 0, 1);
  }
}

/// Hairlines between the places, but for the two beside the lens wherever it is.
class _Lines extends CustomPainter {
  _Lines(this.motion, this.color) : super(repaint: motion);
  final LensMotion motion;
  final Color color;

  // Ours: how far from it the lens is when a line is all there again.
  static const _clear = 12.0;

  @override
  void paint(Canvas canvas, Size size) {
    final room = motion.room;
    if (room == null) return;
    final lens = motion.outline.outerRect;
    for (var i = 1; i < room.count; i++) {
      final x = (room.middle(i - 1) + room.middle(i)) / 2,
          free = math.max(lens.left - x, x - lens.right);
      if (free < .5) continue;
      canvas.drawRect(
        Rect.fromLTRB(x - .5, macLineEdge, x + .5, size.height - macLineEdge),
        Paint()
          ..color = color.withValues(
            alpha: color.a * math.min(free / _clear, 1),
          ),
      );
    }
  }

  @override
  bool shouldRepaint(_Lines old) => old.color != color || old.motion != motion;
}

/// One tab of the row, which tells the [ring] that the keyboard is on it.
class _Tab extends StatefulWidget {
  const _Tab({
    required this.place,
    required this.ring,
    this.enabled = true,
    required this.child,
  });
  final int place;
  final ValueNotifier<int?> ring;
  final bool enabled;
  final Widget child;

  @override
  State<_Tab> createState() => _TabState();
}

class _TabState extends State<_Tab> {
  late final _focus = RawFocusShown((shown) {
    final ring = widget.ring;
    if (shown) {
      ring.value = widget.place;
    } else if (ring.value == widget.place) {
      ring.value = null;
    }
  });

  @override
  void dispose() {
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Focus(
    canRequestFocus: false,
    skipTraversal: true,
    includeSemantics: false,
    onFocusChange: _focus.onFocusChange,
    // The arrows go from place to place in their order, also onto one a strip's page has left out, which then comes up.
    child: RawTabGroupTab<int>(
      value: widget.place,
      order: widget.place,
      enabled: widget.enabled,
      builder: (context, _, child) => child!,
      child: widget.child,
    ),
  );
}

/// How wide each place is, for both rows of them.
class _Widths {
  List<double> of = const [];

  /// Whether they are all of one width.
  bool even = true;

  /// Told when that has changed.
  VoidCallback? changed;
}

/// Places side by side, each as wide as what is on it; or, with [beside], all of one width where what is on each has that much room beside it
/// there. The row that [measures] tells the other one.
class _Places extends MultiChildRenderObjectWidget {
  const _Places({
    required this.widths,
    required this.measures,
    this.beside,
    required super.children,
  });
  final _Widths widths;
  final bool measures;
  final double? beside;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderRow(widths, measures, beside, Directionality.of(context));

  @override
  void updateRenderObject(BuildContext context, _RenderRow renderObject) =>
      renderObject
        ..direction = Directionality.of(context)
        .._beside = beside
        ..markNeedsLayout();
}

class _PlaceData extends ContainerBoxParentData<RenderBox> {}

class _RenderRow extends RenderBox
    with
        ContainerRenderObjectMixin<RenderBox, _PlaceData>,
        RenderBoxContainerDefaultsMixin<RenderBox, _PlaceData> {
  _RenderRow(this._widths, this._measures, this._beside, this._direction);
  final _Widths _widths;
  final bool _measures;
  double? _beside;

  set direction(TextDirection value) {
    if (value == _direction) return;
    _direction = value;
    markNeedsLayout();
  }

  TextDirection _direction;

  @override
  void setupParentData(RenderObject child) {
    if (child.parentData is! _PlaceData) child.parentData = _PlaceData();
  }

  static const _leastBeside = 4.0;

  // Less wide than what is on them where there is less room, and wider where they have to fill more.
  List<double> _measure(BoxConstraints constraints) {
    final beside = _beside ?? 0,
        own = [
          for (final child in getChildrenAsList())
            child.getMaxIntrinsicWidth(constraints.maxHeight) + beside,
        ],
        all = own.fold(0.0, (sum, w) => sum + w);
    if (_beside != null &&
        constraints.hasBoundedWidth &&
        own.every((w) => w <= constraints.maxWidth / own.length)) {
      return List.filled(own.length, constraints.maxWidth / own.length);
    }
    final width = constraints.constrainWidth(all);
    if (_beside != null && width < all) {
      // First the room beside the names goes, to the least that keeps them apart. Then the longest give way, as long as the others are shorter.
      final names = [for (final w in own) w - beside],
          bare = all - own.length * beside;
      final room = math.max((width - bare) / own.length, _leastBeside);
      var left = width - own.length * room, most = double.infinity;
      for (final (i, w) in ([...names]..sort()).indexed) {
        final even = left / (own.length - i);
        if (w > even) {
          most = math.max(even, 0);
          break;
        }
        left -= w;
      }
      return [for (final w in names) math.min(w, most) + room];
    }
    return [
      for (final w in own)
        width < all ? w * width / all : w + (width - all) / own.length,
    ];
  }

  @override
  double computeMaxIntrinsicWidth(double height) => getChildrenAsList().fold(
    0,
    (sum, child) => sum + child.getMaxIntrinsicWidth(height) + (_beside ?? 0),
  );

  @override
  double computeMinIntrinsicWidth(double height) => getChildrenAsList().fold(
    0,
    (sum, child) => sum + child.getMinIntrinsicWidth(height),
  );

  @override
  double computeMaxIntrinsicHeight(double width) => getChildrenAsList().fold(
    0,
    (most, child) =>
        math.max(most, child.getMaxIntrinsicHeight(double.infinity)),
  );

  @override
  double computeMinIntrinsicHeight(double width) =>
      computeMaxIntrinsicHeight(width);

  @override
  Size computeDryLayout(BoxConstraints constraints) {
    final widths = _measure(constraints);
    var i = 0, height = 0.0;
    for (final child in getChildrenAsList()) {
      height = math.max(
        height,
        child
            .getDryLayout(
              BoxConstraints(
                minWidth: widths[i],
                maxWidth: widths[i++],
                maxHeight: constraints.maxHeight,
              ),
            )
            .height,
      );
    }
    return constraints.constrain(
      Size(widths.fold(0, (sum, w) => sum + w), height),
    );
  }

  @override
  void performLayout() {
    if (_measures) {
      final now = _measure(constraints);
      if (!listEquals(now, _widths.of)) {
        _widths
          ..of = now
          ..even = now.every((w) => w == now.first);
        _widths.changed?.call();
      }
    }
    final children = getChildrenAsList(), widths = _widths.of;
    var height = 0.0, x = 0.0;
    for (final (i, child) in children.indexed) {
      child.layout(
        BoxConstraints(
          minWidth: widths[i],
          maxWidth: widths[i],
          maxHeight: constraints.maxHeight,
        ),
        parentUsesSize: true,
      );
      height = math.max(height, child.size.height);
    }
    size = constraints.constrain(
      Size(widths.fold(0, (sum, w) => sum + w), height),
    );
    for (final (i, child) in children.indexed) {
      (child.parentData! as _PlaceData).offset = Offset(
        _direction == TextDirection.rtl ? size.width - x - widths[i] : x,
        (size.height - child.size.height) / 2,
      );
      x += widths[i];
    }
  }

  @override
  void paint(PaintingContext context, Offset offset) =>
      defaultPaint(context, offset);

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) =>
      defaultHitTestChildren(result, position: position);
}

/// Hides what is on a place, its child, where the lens is.
///
/// It cuts only a place through which the lens's outline passes. One beside the lens is drawn as it is and one under it not at all, which is all of
/// them while the lens rests.
///
/// In a browser no shader cuts a hole: Skia paints a picture of it on the processor for each sign and each word, in every frame. There a sign is
/// drawn on a layer of its own and the lens's outline is taken out of that, which the graphics chip does.
class _Cut extends SingleChildRenderObjectWidget {
  const _Cut({required this.motion, super.child});
  final LensMotion motion;

  @override
  RenderObject createRenderObject(BuildContext context) => _RenderCut(motion);
}

class _RenderCut extends RenderProxyBox implements RawPaintsNothing {
  _RenderCut(this._motion);
  final LensMotion _motion;

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    _motion.addListener(markNeedsPaint);
  }

  @override
  void detach() {
    _motion.removeListener(markNeedsPaint);
    super.detach();
  }

  final _clip = LayerHandle<ClipPathLayer>();
  final _cut = LayerCut();

  // Ours: how much further than its box a sign may reach, in points.
  static const _past = 1.5;

  // What only places others, fades them or gives them a name.
  static const _places = {
    RenderAbsorbPointer,
    RenderAnimatedOpacity,
    RenderAspectRatio,
    RenderBlockSemantics,
    RenderConstrainedBox,
    RenderConstrainedOverflowBox,
    RenderExcludeSemantics,
    RenderFittedBox,
    RenderFlex,
    RenderFractionalTranslation,
    RenderIgnorePointer,
    RenderIntrinsicHeight,
    RenderIntrinsicWidth,
    RenderLimitedBox,
    RenderMergeSemantics,
    RenderOffstage,
    RenderOpacity,
    RenderPadding,
    RenderPointerListener,
    RenderPositionedBox,
    RenderRepaintBoundary,
    RenderSemanticsAnnotations,
    RenderSemanticsGestureHandler,
    RenderStack,
    RenderTransform,
    RenderWrap,
  };

  // Whether [it] paints a shadow, which goes on past its box.
  static bool _shades(RenderObject it) => switch (it) {
    RenderDecoratedBox(decoration: BoxDecoration(:final boxShadow?)) =>
      boxShadow.isNotEmpty,
    RenderDecoratedBox(decoration: ShapeDecoration(:final shadows?)) =>
      shadows.isNotEmpty,
    RenderPhysicalModel(:final elevation) ||
    RenderPhysicalShape(:final elevation) => elevation > 0,
    _ => false,
  };

  // Whether all that is drawn here lies under [lens], whether all of it lies beside it, and whether it takes its tone from the glass. It is neither
  // where nobody can say. A box that holds others counts as well, but for one that is known to paint nothing. A badge is painted over the lens, not
  // here.
  (bool under, bool beside, bool toned) _lies(RRect lens) {
    final middles = Rect.fromLTRB(
      lens.left + lens.tlRadiusX,
      lens.top + lens.tlRadiusY,
      lens.right - lens.brRadiusX,
      lens.bottom - lens.brRadiusY,
    );
    var under = true, beside = true, toned = false;
    void look(RenderObject it) {
      if (it is _RenderLifted || !under && !beside && toned) return;
      if (it is GlassToned && it.on) toned = true;
      var last = true;
      it.visitChildren((inner) {
        last = false;
        look(inner);
      });
      if (it is! RenderBox || !it.hasSize) return;
      if (!last &&
          (_places.contains(it.runtimeType) ||
              it is RawPaintsNothing ||
              it is RenderMouseRegion)) {
        return;
      }
      if (_shades(it)) under = beside = false;
      final box = MatrixUtils.transformRect(
        it.getTransformTo(this),
        it.paintBounds,
      );
      if (box.isEmpty) return;
      final all = box.inflate(_past);
      under &= [
        all.topLeft,
        all.topRight,
        all.bottomLeft,
        all.bottomRight,
      ].every(lens.contains);
      // Its point that is nearest to the lens.
      beside &= !lens.contains(
        Offset(
          middles.left.clamp(all.left, all.right),
          middles.top.clamp(all.top, all.bottom),
        ),
      );
    }

    look(child!);
    return (under, beside, toned);
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    if (child == null || _motion.room == null) return;
    void whole() {
      _clip.layer = null;
      _cut.clear();
    }

    // It fades in over its child.
    if (_motion.shown < 1) {
      whole();
      return super.paint(context, offset);
    }
    RenderObject room = this;
    while (room is! RenderLensPlaces) {
      room = room.parent!;
    }
    final lens = _motion.outline.shift(
      -MatrixUtils.transformPoint(getTransformTo(room), Offset.zero),
    );
    final (under, beside, toned) = _lies(Squircle.rounded(lens));
    if (under || beside) {
      whole();
      if (beside) super.paint(context, offset);
      return;
    }
    // Words that take their tone from the glass can't lie apart from it.
    if (Squircle.round && !toned) {
      _clip.layer = null;
      return _cut.around(context, offset, Squircle.path(lens), super.paint);
    }
    _cut.clear();
    final all = (Offset.zero & size).inflate(60);
    final path = Path()
      ..addRSuperellipse(lens)
      ..addRect(all)
      ..fillType = PathFillType.evenOdd;
    _clip.layer = context.pushClipPath(
      needsCompositing,
      offset,
      all,
      path,
      super.paint,
      oldLayer: _clip.layer,
    );
  }

  @override
  void dispose() {
    _clip.layer = null;
    _cut.clear();
    super.dispose();
  }
}
