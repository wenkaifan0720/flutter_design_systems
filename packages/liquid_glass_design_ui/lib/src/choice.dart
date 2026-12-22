import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:flutter/rendering.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart'
    show RawFocusShown, RawSegmentedButton, RawTabGroup, RawTabGroupTab;

import 'change.dart';
import 'glass.dart';
import 'hover.dart';
import 'lens.dart';
import 'pull.dart';
import 'ring.dart';
import 'run.dart';

/// Builds what is on one place of a [GlassChoice]: as it looks there, or as it looks where it is [chosen].
typedef GlassChoiceBuilder = Widget Function(
  BuildContext context,
  int index,
  bool chosen,
);

/// A row of places of which one is chosen. A flat fill marks it; touched, that rises into a clear lens that can be pulled along the row.
///
/// It draws neither a bar nor a track: put it on a [Glass] or on a fill of your own. Needs a [GlassScope] above it.
class GlassChoice extends StatefulWidget {
  /// The places of a tab bar: a touch anywhere calls the lens at once, and what it lies over gets larger. At rest the lens is [overlap] wider
  /// than its place.
  const GlassChoice.tabs({
    super.key,
    required this.count,
    required this.chosen,
    required this.onChosen,
    required this.itemBuilder,
    this.fill,
    this.brightness,
    this.semanticLabel,
    double overlap = GlassChoice.overlap,
  }) : _atOnce = true,
       _own = false,
       _overlap = overlap,
       _gap = 0,
       _give = .07,
       _swell = 1.16,
       _feel = _tabs,
       _calm = _calmTabs;

  /// The places of a tab bar along the top of a wide screen: as [GlassChoice.tabs], but each is as wide as what is on it, none gets
  /// larger, and what is on the one the lens belongs to looks chosen all over, not only under the lens. Leave some space beside the words.
  const GlassChoice.strip({
    super.key,
    required this.count,
    required this.chosen,
    required this.onChosen,
    required this.itemBuilder,
    this.fill,
    this.brightness,
    this.semanticLabel,
  }) : _atOnce = true,
       _own = true,
       _overlap = 0,
       _gap = 0,
       _give = .07,
       _swell = 1,
       _feel = _strip,
       _calm = _calmTabs;

  /// The places of a segmented control: the lens can be pulled from where it is, and goes to another place once that is let go.
  const GlassChoice.segments({
    super.key,
    required this.count,
    required this.chosen,
    required this.onChosen,
    required this.itemBuilder,
    required Color this.fill,
    this.brightness,
    this.semanticLabel,
  }) : _atOnce = false,
       _own = false,
       _overlap = -4,
       _gap = 2,
       _give = .14,
       _swell = 1,
       _feel = _segments,
       _calm = const LensFeel.flat(fades: true);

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
    rim: LensRim(
      reach: 36.2,
      back: 1.25,
      backReach: 4.73,
      step: 1,
      fringe: 9.32,
      side: .568,
      ends: .78,
    ),
  );

  /// How many places there are.
  final int count;

  /// The chosen one.
  final int chosen;

  /// Called when another one is chosen; the row doesn't answer when null.
  final ValueChanged<int>? onChosen;

  /// What is on the places.
  final GlassChoiceBuilder itemBuilder;

  /// The colour that marks the chosen place at rest.
  ///
  /// Null, as tabs have it, makes the place glass: it blurs and deepens what is under it, and coloured words on it get lighter or darker with that.
  final Color? fill;

  /// Light or dark; the platform's when null.
  final Brightness? brightness;

  /// What a screen reader calls the row.
  final String? semanticLabel;

  final bool _atOnce, _own; // whether a touch calls it at once, and whether places are as wide as what is on them
  // How much wider than its place the lens is at rest, how far it stays from the upper and lower edge, how much it gives way past the ends, and
  // how much larger what it lies over gets.
  final double _overlap, _gap, _give, _swell;
  final LensFeel _feel, _calm; // the other one where less is to move

  LensRoom _room(
    Size size,
    List<double>? widths,
    TextDirection direction,
    Moves moves,
  ) {
    final margin = math.max(_overlap, 0.0) / 2,
        pitch = (size.width - 2 * margin) / count;
    final own = widths?.length == count ? widths : null;
    return LensRoom(
      size: size,
      rest: Size(pitch + _overlap, size.height - 2 * _gap),
      margin: margin,
      pitch: pitch,
      count: count,
      widths: own,
      swell: moves == Moves.all && own == null ? _swell : 1,
      feel: switch (moves) {
        Moves.all => _feel,
        Moves.calm => _calm,
        Moves.none => const LensFeel.flat(jumps: true),
      },
      rtl: direction == TextDirection.rtl,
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
  double? _base, _from; // the lens is held: from where, by a finger from where
  int? _over; // a pointer is there
  // A press, and the lens until it has sunk back into its place, own the look: no mark under a pointer shows meanwhile, so one highlight shows at a time.
  bool _holding = false, _wasHushed = false;
  bool get _hushed => _holding || !_motion.settled;
  LensPull? _pull;
  // Where a mouse on a desktop came down, until it is held longer than a click or dragged: let go before that, it was a click.
  Offset? _clicked;
  Timer? _clicking;
  // Ours: held longer than this, a mouse press is no longer a click.
  static const _click = Duration(milliseconds: 250);
  final _ring = ValueNotifier<int?>(null); // the keyboard is there
  final _widths = _Widths();

  @override
  void initState() {
    super.initState();
    _motion.addListener(_rested);
  }

  // The lens has sunk back into its place: a mark shows again where the pointer is now.
  void _rested() {
    if (!_wasHushed || _hushed || !mounted) return;
    _wasHushed = false;
    if (SchedulerBinding.instance.schedulerPhase ==
        SchedulerPhase.persistentCallbacks) {
      SchedulerBinding.instance.addPostFrameCallback(
        (_) => mounted ? setState(() {}) : null,
      );
    } else {
      setState(() {});
    }
  }

  @override
  void didUpdateWidget(GlassChoice old) {
    super.didUpdateWidget(old);
    if (widget.onChosen == null) _cancel();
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

  void _point(int? place) => setState(() => _over = place);

  // Under a finger up, over and down again. Anything else glides it flat, as a click does, the lens being for seeing what is under a finger: a
  // key, a tap through semantics (a click on the web comes this way when semantics is on) and a change the app makes. On a desktop always.
  void _go(int place, {bool finger = false}) {
    _turn(place);
    final room = _motion.room;
    if (room == null) return;
    if (!finger || presentsAsDesktop(context)) {
      return _motion.glide(room.middle(place));
    }
    _motion
      ..lift()
      ..call(room.middle(place))
      ..drop();
  }

  void _choose(int place) {
    if (place == widget.chosen) return;
    widget.onChosen?.call(place);
    // Back where it was if the app leaves it there.
    SchedulerBinding.instance.addPostFrameCallback((_) {
      if (mounted && _base == null && widget.chosen != _going) {
        _go(widget.chosen);
      }
    });
    SchedulerBinding.instance.ensureVisualUpdate();
  }

  // On a desktop a mouse click moves the choice with no lens: the lens is for seeing what is under a finger. Held longer than a click, or
  // dragged, the mouse takes the lens as a finger does, from where it came down. On an iPad a pointer's press is a finger's, as there.
  void _down(Offset at) {
    setState(() => _holding = true);
    if (_pull?.kind == PointerDeviceKind.mouse && presentsAsDesktop(context)) {
      _clicked = at;
      _clicking = Timer(_click, () => mounted ? _take(at) : null);
      return;
    }
    _take(at);
  }

  void _take(Offset at) {
    _clicked = null;
    _clicking?.cancel();
    final room = _motion.room!, place = room.nearest(at.dx);
    if (!widget._atOnce && place != _going) {
      return setState(() => _pressed = place);
    }
    _base = room.middle(place);
    _from = at.dx;
    _turn(place);
    _motion
      ..lift()
      ..call(_base!);
  }

  void _move(Offset at) {
    if (_clicked case final down?) {
      if ((at.dx - down.dx).abs() <= 3) return;
      _take(down);
    }
    final room = _motion.room!, base = _base;
    if (base == null) {
      final on =
          (Offset.zero & room.size).inflate(8).contains(at) &&
          room.nearest(at.dx) == _pressed;
      if (_pressed != null && !on) setState(() => _pressed = null);
      return;
    }
    final x = base + at.dx - _from!,
        first = room.middle(0),
        last = room.middle(room.count - 1),
        a = math.min(first, last),
        b = math.max(first, last);
    // A place is left once the middle of the lens leaves where it rests.
    if ((x - room.middle(_going)).abs() >
        room.restAt(room.middle(_going)).width / 2) {
      _turn(room.nearest(x));
    }
    // Past the ends it gives way a little.
    _motion.follow(x.clamp(a, b) + widget._give * (x - x.clamp(a, b)));
  }

  void _up(double speed) {
    final room = _motion.room!, pressed = _pressed;
    _holding = false;
    if (_clicked case final down?) {
      final place = room.nearest(down.dx);
      _clicked = null;
      _clicking?.cancel();
      _turn(place);
      _motion.glide(room.middle(place));
      _choose(place);
    } else if (_base != null) {
      _base = null;
      _motion
        ..go(room.middle(_going))
        ..drop();
      _choose(_going);
    } else if (pressed != null) {
      setState(() => _pressed = null);
      _go(pressed, finger: true);
      _choose(pressed);
    }
    _rested();
  }

  // Something else took the finger.
  void _cancel() {
    _holding = false;
    _clicked = null;
    _clicking?.cancel();
    if (_pressed != null) setState(() => _pressed = null);
    _rested();
    if (_base == null) return;
    _base = null;
    _turn(widget.chosen);
    _motion
      ..go(_motion.room!.middle(_going))
      ..drop();
  }

  // Two rows lie one above the other: the lens shows the [chosen] one, and the other is cut out there.
  Widget _row({required bool chosen, bool still = false}) {
    if (chosen) {
      return _side([
        for (var i = 0; i < widget.count; i++)
          _lit(i, widget.itemBuilder(context, i, !widget._own || i == _going)),
      ], measures: false);
    }
    final choose = widget.onChosen;
    if (widget._atOnce) {
      return RawTabGroup<int>(
        groupValue: widget.chosen,
        onChanged: choose == null ? null : _choose,
        semanticLabel: widget.semanticLabel,
        child: _side([
          for (var i = 0; i < widget.count; i++)
            _Tab(
              place: i,
              ring: _ring,
              child: _under(i, still: still),
            ),
        ], measures: true),
      );
    }
    return RawSegmentedButton<int>(
      options: [for (var i = 0; i < widget.count; i++) i],
      selected: {widget.chosen},
      onSelectionChanged: choose == null
          ? null
          : (places) => _choose(places.first),
      semanticLabel: widget.semanticLabel,
      minimumSize: Size.zero,
      layoutBuilder: (context, places) => _side(places, measures: true),
      itemBuilder: (context, i, _) => _under(i, still: still),
    );
  }

  Widget _side(List<Widget> places, {required bool measures}) => widget._own
      ? _Places(widths: _widths, measures: measures, children: places)
      : widget._atOnce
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

  // On a desktop a place with a pointer over it gets a capsule under what is on it, black in the light and white in the dark, as large as the
  // chosen place's mark, shown and gone at once (54 by 28 in 60 by 36, as the chosen one's; 255 to 245, 69 to 89: a 3.9 % black, a 10.7 %
  // white); over the chosen place, where the lens is, nothing shows. On an iPad, as on an iPhone, nothing marks a place before a press.
  Widget _under(int i, {required bool still}) {
    final dark =
        (widget.brightness ?? MediaQuery.platformBrightnessOf(context)) ==
        Brightness.dark;
    return MouseRegion(
      onEnter: (_) => presentsAsDesktop(context) ? _point(i) : null,
      onExit: (_) => _over == i ? _point(null) : null,
      child: _Over(
        shown:
            _over == i && i != _going && widget.onChosen != null && !_wasHushed,
        inset: EdgeInsetsDirectional.symmetric(
          horizontal: -widget._overlap / 2,
          vertical: widget._gap,
        ),
        color: dark
            ? const Color.from(alpha: .107, red: 1, green: 1, blue: 1)
            : const Color.from(alpha: .039, red: 0, green: 0, blue: 0),
        child: _face(i, still: still),
      ),
    );
  }

  // On a desktop the chosen place under a pointer: all of its mark darkens in the light and lightens in the dark, at once (235 to 215, 89 to
  // 129: an 8.5 % black, a 24 % white).
  Widget _lit(int i, Widget child) {
    final dark =
        (widget.brightness ?? MediaQuery.platformBrightnessOf(context)) ==
        Brightness.dark;
    return _Over(
      shown:
          _over == i && i == _going && widget.onChosen != null && !_wasHushed,
      inset: EdgeInsetsDirectional.symmetric(
        horizontal: -widget._overlap / 2,
        vertical: widget._gap,
      ),
      color: dark
          ? const Color.from(alpha: .24, red: 1, green: 1, blue: 1)
          : const Color.from(alpha: .085, red: 0, green: 0, blue: 0),
      child: child,
    );
  }

  // What is on a place where the lens is not.
  Widget _face(int i, {required bool still}) => Eased(
    to: i == _pressed ? .27 : 1,
    seconds: still
        ? 0
        : i == _pressed
        ? .47
        : .2,
    curve: Curves.easeOut,
    builder: (context, share, child) => Opacity(opacity: share, child: child),
    child: RepaintBoundary(
      child: widget._own
          // As wide as the wider one of its two looks.
          ? Stack(
              alignment: Alignment.center,
              children: [
                Visibility.maintain(
                  visible: false,
                  child: ExcludeSemantics(
                    child: widget.itemBuilder(context, i, i != _going),
                  ),
                ),
                widget.itemBuilder(context, i, i == _going),
              ],
            )
          : widget.itemBuilder(context, i, false),
    ),
  );

  // Its motion repaints only itself: the page around it, which glass elsewhere sees, stays as it is.
  @override
  Widget build(BuildContext context) => RepaintBoundary(child: _build(context));

  Widget _build(BuildContext context) {
    final dark =
            (widget.brightness ?? MediaQuery.platformBrightnessOf(context)) ==
            Brightness.dark,
        moves = Moves.of(context),
        still = moves == Moves.none;
    final direction = Directionality.of(context);
    LensRoom room(Size size) => widget._room(
      size,
      widget._own || !_widths.even ? _widths.of : null,
      direction,
      moves,
    );
    _wasHushed = _hushed;
    // Other words may be wider while the row stays as large as it is.
    _widths.changed = () {
      if (_motion.room case final old?) _motion.settle(room(old.size), _going);
    };
    return RawGestureDetector(
      behavior: HitTestBehavior.opaque,
      excludeFromSemantics: true,
      gestures: {
        if (widget.onChosen != null)
          LensPull: GestureRecognizerFactoryWithHandlers<LensPull>(
            () => LensPull(debugOwner: this),
            (r) => (_pull = r)
              ..atOnce = widget._atOnce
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
            _Cut(
              motion: _motion,
              child: _row(chosen: false, still: still),
            ),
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
                      dark: dark,
                      dpr: MediaQuery.devicePixelRatioOf(context),
                      child: child,
                    ),
                    child: RepaintBoundary(child: _row(chosen: true)),
                  ),
                ),
              ),
            ),
            if (widget._atOnce)
              Positioned.fill(
                child: IgnorePointer(
                  child: CustomPaint(
                    painter: _RingPainter(
                      _motion,
                      _ring,
                      () => _going,
                      GlassScope.accentOf(context),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// On a desktop, a faint mark on a place with a pointer over it, as large as the lens would be there.
class _Over extends StatelessWidget {
  const _Over({
    required this.shown,
    required this.inset,
    required this.color,
    required this.child,
  });
  final bool shown;
  // How far inside the place the capsule lies (outside where it is less than 0).
  final EdgeInsetsDirectional inset;
  final Color color;
  final Widget child;

  @override
  Widget build(BuildContext context) => CustomPaint(
    painter: _Light(
      shown ? color : const Color(0x00000000),
      inset.resolve(Directionality.of(context)),
    ),
    child: child,
  );
}

class _Light extends CustomPainter {
  const _Light(this.color, this.inset);
  final Color color;
  final EdgeInsets inset;

  @override
  void paint(Canvas canvas, Size size) {
    if (color.a == 0) return;
    final capsule = inset.deflateRect(Offset.zero & size);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        capsule,
        Radius.circular(capsule.shortestSide / 2),
      ),
      Paint()..color = color,
    );
  }

  @override
  bool shouldRepaint(_Light old) => old.color != color || old.inset != inset;
}

/// One tab of the row, which tells the [ring] that the keyboard is on it.
class _Tab extends StatefulWidget {
  const _Tab({required this.place, required this.ring, required this.child});
  final int place;
  final ValueNotifier<int?> ring;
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
    child: RawTabGroupTab<int>(
      value: widget.place,
      builder: (context, _, child) => child!,
      child: widget.child,
    ),
  );
}

/// The keyboard's ring: on the lens, or on another place if the app doesn't follow the keys.
class _RingPainter extends CustomPainter {
  _RingPainter(this.motion, this.ring, this.going, this.accent)
    : super(repaint: Listenable.merge([motion, ring]));
  final LensMotion motion;
  final ValueNotifier<int?> ring;
  final int Function() going; // where the lens belongs
  final Color accent;

  @override
  void paint(Canvas canvas, Size size) {
    final room = motion.room, place = ring.value;
    if (room == null || place == null) return;
    final x = room.middle(place), rest = room.restAt(x);
    final outline = place == going()
        ? motion.outline
        : RSuperellipse.fromRectAndRadius(
            Rect.fromCenter(
              center: Offset(x, size.height / 2),
              width: rest.width,
              height: rest.height,
            ),
            Radius.circular(rest.height / 2),
          );
    RingPainter.draw(canvas, Path()..addRSuperellipse(outline), accent);
  }

  @override
  bool shouldRepaint(_RingPainter old) =>
      old.motion != motion || old.ring != ring || old.accent != accent;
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

/// Hides its child where the lens is.
class _Cut extends SingleChildRenderObjectWidget {
  const _Cut({required this.motion, super.child});
  final LensMotion motion;

  @override
  RenderObject createRenderObject(BuildContext context) => _RenderCut(motion);
}

class _RenderCut extends RenderProxyBox {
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

  @override
  void paint(PaintingContext context, Offset offset) {
    if (child == null || _motion.room == null) return;
    // It fades in over its child.
    if (_motion.shown < 1) {
      _clip.layer = null;
      return super.paint(context, offset);
    }
    final all = (Offset.zero & size).inflate(60);
    final path = Path()
      ..addRSuperellipse(_motion.outline)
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
    super.dispose();
  }
}
