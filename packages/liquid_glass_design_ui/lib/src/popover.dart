import 'dart:async' show scheduleMicrotask;
import 'dart:math' as math;

import 'package:flutter/foundation.dart' show internal, precisionErrorTolerance;
import 'package:flutter/rendering.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart' show KeyDownEvent, LogicalKeyboardKey;
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart'
    show
        RawFocusShown,
        RawMotion,
        RawPopover,
        RawPopoverInfo,
        RawPopoverPadding,
        RawPopoverPlacement,
        RawPopoverTrigger;

import 'bar.dart' show inGlassBar, outOfGlassBar;
import 'beside_open.dart';
import 'change.dart';
import 'concentric.dart';
import 'dim.dart';
import 'enter.dart';
import 'fold.dart' show halfAt;
import 'glass.dart';
import 'ground.dart';
import 'laws.dart';
import 'motion.dart';
import 'over_all.dart';
import 'passage.dart' show GoesWith;
import 'reader.dart';
import 'resize.dart';
import 'return_presses.dart';
import 'run.dart';
import 'sizes.dart';
import 'source.dart';
import 'stays_under.dart';
import 'tone.dart' show GlassWords;
import 'too_soon.dart';
import 'traversal.dart';
import 'unfold.dart';

/// How far a popover is there. `doc/provenance.md` says where the numbers come from.
class PopoverMotion extends ChangeNotifier {
  /// Runs on [vsync].
  PopoverMotion(TickerProvider vsync) {
    _ticker = vsync.createTicker(_tick);
  }

  late final Ticker _ticker;
  Duration _last = Duration.zero;
  final _x = Run();

  // Where less is to move it keeps its size and only fades.
  final _fade = Fade(shown: false);
  bool _calm = false;

  /// Speaks up when it sets off to open.
  final opened = OpenSignal();
  bool _open = false;
  double _due = 0;

  /// How it comes and goes; read each time it sets off.
  GlassPopoverFeel feel = const GlassPopoverFeel();
  SpringDescription? _spring;

  /// Its size against its size at rest. It swings past 1 a little.
  double get scale => _calm ? (_fade.x > 0 ? 1 : 0) : math.max(_x.x, 0);

  /// How opaque it is.
  double get fade => _calm ? _fade.x : _x.x.clamp(0.0, 1.0);

  /// How far the glass of a date's capsule is there, which folds (see [GlassPopover.folds]): the size of all of it, how much of its glass there
  /// is and how much of what lies on it. Apple's goes to .15 of its size while its words fade as evenly, and the glass goes before them: in the
  /// first picture on its way back a page shows through already, and its shadow is gone. Null where it doesn't move, or only fades.
  ({double scale, GlassShare share, double shadow})? get fold {
    final x = _x.x;
    if (_calm || !_ticker.isActive || x <= 0) return null;
    final words = x.clamp(0.0, 1.0);
    return (
      scale: .15 + .85 * x,
      shadow: _open ? 1 : 0,
      share: (
        glass: (_open ? 1 : .95) * math.pow(words, 2.4).toDouble(),
        words: words,
      ),
    );
  }

  /// Whether nothing of it is left.
  bool get gone => !_open && !_ticker.isActive;

  /// Whether it is open and has come to rest.
  bool get resting => _open && !_ticker.isActive;

  /// Whether what lies on it can be read, half of it there.
  bool get readable => _open && fade >= .5;

  /// Comes or goes.
  void go({required bool open, required Moves moves}) {
    if (open == _open) return;
    if (gone) _calm = moves == Moves.calm;
    _open = open;
    if (moves == Moves.none) {
      _x.put(open ? 1 : 0);
      _fade.put(shown: open);
      _ticker.stop();
      return notifyListeners();
    }
    // It sets off a little after it is asked to.
    _due = (open ? feel.delay : feel.closeDelay).inMicroseconds / 1e6;
    _spring = open
        ? spring(feel.duration.inMilliseconds, feel.bounce)
        : spring(feel.closeDuration.inMilliseconds, feel.closeBounce);
    if (!_ticker.isActive) {
      _last = Duration.zero;
      _ticker.start();
    }
  }

  void _tick(Duration now) {
    var dt = (now - _last).inMicroseconds / 1e6;
    _last = now;
    if (_due > 0) {
      _due -= dt;
      if (_due > 0) {
        if (_step(dt)) notifyListeners();
        return;
      }
      dt = -_due;
      _calm
          ? _fade.go(
              shown: _open,
              wait: _open ? .052 : .01,
              time: _open ? .185 : .23,
              curve: Curves.easeOut,
            )
          : _x.go(_open ? 1 : 0, _spring!, null);
      if (_open) opened.speak();
    }
    final busy = _step(dt);
    if (!_open && _x.x <= .01) _x.put(0);
    if (!busy || !_open && fade == 0) _ticker.stop();
    notifyListeners();
  }

  bool _step(double dt) => _calm ? _fade.step(dt) : _x.step(dt);

  @override
  void dispose() {
    _ticker.dispose();
    opened.dispose();
    super.dispose();
  }
}

/// How a [GlassPopover] comes and goes: how long after it is asked it sets off, and the spring it moves by then, given by its duration and its
/// bounce. With less motion it only fades, whatever this says.
///
/// ```dart
/// GlassHoverCard(
///   feel: const GlassPopoverFeel(duration: Duration(milliseconds: 250), bounce: 0),
///   content: (context) => const Text('Robin Okafor, in Lisbon'),
///   child: const Text('@robin'),
/// )
/// ```
@immutable
class GlassPopoverFeel {
  /// Creates it; by default as a popover with a tail comes and goes.
  const GlassPopoverFeel({
    this.delay = const Duration(milliseconds: 18),
    this.duration = const Duration(milliseconds: 345),
    this.bounce = .2,
    this.closeDelay = const Duration(milliseconds: 42),
    this.closeDuration = const Duration(milliseconds: 380),
    this.closeBounce = .157,
  });

  /// How long after it is asked to open it sets off.
  final Duration delay;

  /// How long it takes to open, as a spring's duration.
  final Duration duration;

  /// How far it swings past its size at rest as it opens, from 0 for not at all.
  final double bounce;

  /// How long after it is asked to close it sets off.
  final Duration closeDelay;

  /// How long it takes to close, as a spring's duration.
  final Duration closeDuration;

  /// How much it bounces as it closes.
  final double closeBounce;

  @override
  bool operator ==(Object other) =>
      other is GlassPopoverFeel &&
      other.delay == delay &&
      other.duration == duration &&
      other.bounce == bounce &&
      other.closeDelay == closeDelay &&
      other.closeDuration == closeDuration &&
      other.closeBounce == closeBounce;

  @override
  int get hashCode => Object.hash(
    delay,
    duration,
    bounce,
    closeDelay,
    closeDuration,
    closeBounce,
  );
}

/// Where [GlassPopover.place] puts the glass: its top left corner, and the point it grows out of and goes back into.
typedef GlassPopoverPlace = ({Offset topLeft, Offset growsFrom}) Function(
  Rect anchor,
  Size glass,
  Rect room,
);

/// The corners of a popover's glass and a hover card's, where nobody gives others: 34, and with a Mac's sizes 20 (ours).
GlassShape popoverShapeAt(BuildContext context) =>
    GlassShape.rounded(macSizesAt(context) ? 20 : 34);

/// Glass that comes out of [child], which it points at with its tail, and goes back into it. With [place] its caller puts it, and it has no
/// tail. From a button in a [GlassNavigationBar] or a [GlassToolbar] it grows out of the button's own glass instead, as a menu does, and lies
/// over it.
///
/// It lies over it in the nearest [Overlay], which has to be inside the same [GlassScope]; under it or beside it where there is no room. While
/// it is open the keyboard stays in it, Escape closes it, a tap beside it anywhere only closes it, and a screen reader reaches only it; the
/// focus goes back to [child] if it came from there. Make [child] something the keyboard reaches, such as a [GlassButton].
///
/// Opened with a press while a field of the page has the on-screen keyboard, it leaves the field its focus, and the keyboard stays up.
///
/// ```dart
/// GlassPopover(
///   open: open,
///   onOpenChanged: (value) => setState(() => open = value),
///   content: (context) => const Padding(padding: EdgeInsets.all(20), child: Text('Saved to Photos')),
///   child: GlassButton(onPressed: () => setState(() => open = true), child: const Text('Details')),
/// )
/// ```
class GlassPopover extends StatefulWidget {
  /// Creates it.
  const GlassPopover({
    super.key,
    required this.open,
    this.onOpenChanged,
    this.kind = GlassKind.regular,
    this.shape,
    this.brightness,
    this.margin = 7,
    this.place,
    this.feel = const GlassPopoverFeel(),
    this.semanticLabel,
    required this.content,
    required this.child,
  }) : greysTint = true,
       flows = true,
       folds = false;

  /// The same, with what only this package's own parts set.
  @internal
  const GlassPopover.internal({
    super.key,
    required this.open,
    this.onOpenChanged,
    this.kind = GlassKind.regular,
    this.shape,
    this.brightness,
    this.margin = 7,
    this.place,
    this.feel = const GlassPopoverFeel(),
    this.semanticLabel,
    this.greysTint = true,
    this.flows = false,
    this.folds = false,
    required this.content,
    required this.child,
  });

  /// Whether it is there. It comes and goes by itself when this changes.
  final bool open;

  /// Asks to close it, after a tap beside it, Escape or the system's back.
  final ValueChanged<bool>? onOpenChanged;

  /// Regular or clear.
  final GlassKind kind;

  /// The outline of the glass without its tail; corners of 34 when null, and of 20 with a Mac's sizes ([GlassDevice]).
  final GlassShape? shape;

  /// Light or dark glass; the platform's when null.
  final Brightness? brightness;

  /// How far it stays away from the sides of the overlay and from what covers those, such as a notch.
  final double margin;

  /// Where it goes, when its caller decides that rather than the popover: given the box of [child], the size of the glass and the room there
  /// is inside [margin], all in one space, it says where the glass's top left corner goes and where it grows from. It stays in that room. A
  /// popover placed so has no tail. When null it lies over [child], under it or beside it, and grows out of its tail, or out of the glass of
  /// a bar's button.
  final GlassPopoverPlace? place;

  /// How it comes and goes. Out of a bar's button it moves as a menu does.
  final GlassPopoverFeel feel;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// Whether the tint of what lies under it is grey while it is there, as iOS greys it under a popover; what lies on it keeps its colour.
  /// The calendar of a [GlassDatePicker] leaves it as it is, as iOS's does. With a Mac's sizes ([GlassDevice]) nothing greys, as on a Mac,
  /// where what lies under a popover keeps its colour, behind the glass too.
  @internal
  final bool greysTint;

  /// Whether it grows out of the glass of [child] and goes back into it where that is one piece of glass in a bar, as a menu does out of its
  /// button: over it, without a tail. Elsewhere, and with a Mac's sizes, it points at [child].
  @internal
  final bool flows;

  /// Whether it folds, as the glass of iOS's compact date picker: it grows out of the edge that lies at what [place] says it grows from, what lies
  /// on it stays at its top, and its foot cuts that off until it is all there.
  @internal
  final bool folds;

  /// What lies on it. It is as large as it wants to be, up to the room there is.
  final WidgetBuilder content;

  /// What it points at.
  final Widget child;

  @override
  State<GlassPopover> createState() => _GlassPopoverState();
}

class _GlassPopoverState extends State<GlassPopover>
    with TickerProviderStateMixin, StaysUnder {
  // ui_core's popover holds the keys, the focus and what a screen reader hears; the glass moves by itself. It closes once the glass has
  // gone back, and the focus goes back as that starts.
  final _menu = MenuController();
  final _anchor = FocusNode(
    debugLabel: 'GlassPopover anchor',
    canRequestFocus: false,
    skipTraversal: true,
  );
  Offset _safe = Offset.zero; // where the safe area starts
  Rect? _half; // of a screen that folds, which what it points at is in
  // Where the glass is laid out.
  Offset get _inset => switch (_half) {
    final half? => Offset(
      math.max(_safe.dx, half.left),
      math.max(_safe.dy, half.top),
    ),
    null => _safe,
  };
  FocusNode?
  _back; // where the keyboard was in what it points at, when it opened
  final _inside = FocusNode(
    debugLabel: 'GlassPopover content',
    skipTraversal: true,
  );
  late final _motion = PopoverMotion(this)..addListener(_moved);
  final _tail = ValueNotifier<GlassTail?>(null);

  // Growing out of the glass of its child (see [GlassPopover.flows]): how it moves then, in place of [_motion], and that glass, which is lent
  // to it meanwhile. No glass any more: it has nothing to go back into.
  UnfoldMotion? _flow;
  GlassSourceBox? _source;
  bool _flows = false;
  bool get _gone => _flows ? _flow!.gone : _motion.gone;

  late bool _there = widget.open;
  TintRaise? _tint; // the tint under it greys while it is there

  late final RawFocusShown _keysLast;
  @override
  void initState() {
    super.initState();
    _keysLast = hearKeys();
  }

  bool _begun = false;

  // Opened with a press while a field of the page has the on-screen keyboard: the field keeps the focus, and the keyboard stays, as on
  // iOS. A field in the content still takes it, asking for it or tapped.
  bool _stays = false;

  // Escape closes it from the page's field as well, before the field hears of it.
  KeyEventResult _escape(KeyEvent event) {
    if (event is! KeyDownEvent ||
        event.logicalKey != LogicalKeyboardKey.escape ||
        !widget.open ||
        covered ||
        routeOver) {
      return KeyEventResult.ignored;
    }
    widget.onOpenChanged?.call(false);
    return KeyEventResult.handled;
  }

  // A click beside it with a Mac's sizes is heard twice, by [RawPopover] and by what lies over the page, and told once.
  bool _left = false;

  void _leave() {
    if (_left || !widget.open) return;
    _left = true;
    scheduleMicrotask(() => _left = false);
    widget.onOpenChanged?.call(false);
  }

  @override
  BuildContext? get openPlace => widget.open ? _inside.context : null;

  // Under an alert it leaves the taps to that. Closed there, it gives the keyboard back once the alert has gone.
  @override
  void coveredChanged() {
    setState(() {});
    if (!covered && !widget.open) _giveBack();
  }

  // Once, to open if it is open from the start: not again as the window changes, which would forget where the keyboard was.
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final safe = paddingOver(context) + insetsOver(context),
        more = RawPopoverPadding.of(context);
    _safe = Offset(safe.left + more.left, safe.top + more.top);
    if (!_begun && widget.open) _go();
    _begun = true;
  }

  @override
  void didUpdateWidget(GlassPopover old) {
    super.didUpdateWidget(old);
    if (widget.open != old.open) _go();
  }

  void _go() {
    if (widget.open) {
      final now = FocusManager.instance.primaryFocus;
      final desk = macSizesAt(context), keyed = _anchor.hasFocus;
      // On a Mac a click on its button leaves the keyboard in the field it is in, and there it goes back.
      _back = keyed || desk && now is! FocusScopeNode ? now : null;
      _stays = typesOnScreen(context, now);
      if (_stays) FocusManager.instance.addEarlyKeyEventHandler(_escape);
      if (_menu.isOpen) {
        // Back out while it went home.
        _there = true;
      } else {
        // An overlay may not open while widgets are built: it opens in the next frame, while the glass still waits to set off.
        SchedulerBinding.instance.addPostFrameCallback((_) {
          if (!mounted || !widget.open) return;
          if (!_stays) {
            enter(
              _inside,
              may: () => mounted && widget.open && !routeOver,
              keyed: keyed && _keysLast.value,
              desk: desk,
            );
          }
          _menu.open();
          _source?.lent = true;
          setState(() {
            _there = true;
            _stays = false;
          });
        });
      }
    } else {
      FocusManager.instance.removeEarlyKeyEventHandler(_escape);
      _tint?.drop();
      _tint = null;
      // Back to what it points at, once nothing in it holds the keyboard any more.
      SchedulerBinding.instance.addPostFrameCallback((_) => _giveBack());
    }
    final moves = Moves.of(context);
    if (_anchor.context?.findRenderObject() case final RenderBox anchor?
        when widget.open && anchor.hasSize) {
      _half = halfAt(context, placeOf(anchor, context).center);
    }
    if (widget.open && _gone) {
      _source =
          widget.flows &&
              widget.place == null &&
              inGlassBar(context) &&
              !macSizesAt(context)
          ? loneGlassUnder(_anchor.context)
          : null;
      _flows = _source != null;
    }
    if (_flows) return _pour(moves);
    _motion
      ..feel = widget.feel
      ..go(open: widget.open, moves: moves);
  }

  // Out of the glass of its child, or back into it: where that lies now, as the page may have changed under it.
  void _pour(Moves moves) {
    final flow = _flow ??= UnfoldMotion(this)..addListener(_moved);
    if (widget.open) return flow.unfold(_placeOf(_source!), moves);
    final now = loneGlassUnder(_anchor.context);
    if (now != _source) {
      _source?.lent = false;
      _source = now?..lent = true;
    }
    now == null ? flow.vanish(moves) : flow.fold(moves, to: _placeOf(now));
  }

  Rect _placeOf(GlassSourceBox glass) {
    _flow!.sourceSize = glass.size;
    return placeOf(glass, context).shift(-_inset);
  }

  void _giveBack() {
    final back = _back, now = FocusManager.instance.primaryFocus;
    // With a Mac's sizes the click that closed it may have given the keyboard to what it landed on.
    final taken =
        now != null &&
        now is! FocusScopeNode &&
        now != _inside &&
        !now.ancestors.contains(_inside);
    if (taken ||
        !mounted ||
        widget.open ||
        back == null ||
        back.hasFocus ||
        back.context == null ||
        routeOver) {
      return;
    }
    back.requestFocus();
    FocusManager.instance.applyFocusChangesIfNeeded();
  }

  void _moved() {
    _greys();
    if (!_gone || !_there) return;
    _source?.lent = false;
    setState(() => _there = false);
    SchedulerBinding.instance.addPostFrameCallback(
      (_) => mounted && !widget.open && _menu.isOpen ? shut(_menu) : null,
    );
  }

  // The tint under it greys the frame it sets off, and a sidebar's once it has come to rest; it comes back as it starts to go.
  void _greys() {
    if (!widget.open || !widget.greysTint || _gone || macSizesAt(context)) {
      _tint?.drop();
      _tint = null;
      return;
    }
    if (_flows ? _flow!.there : _motion.fade > 0 || _motion.scale > 0) {
      _tint ??= TintDimScope.maybeOf(context)?.raise();
    }
    if (_flows ? _flow!.resting : _motion.resting) _tint?.rest();
  }

  @override
  void dispose() {
    _tint?.drop();
    FocusManager.instance.removeEarlyKeyEventHandler(_escape);
    _keysLast.dispose();
    _inside.dispose();
    _anchor.dispose();
    _motion.dispose();
    _source?.lent = false;
    _flow?.dispose();
    _change?.dispose();
    _tail.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => StaysOpen(child: _popover(context));

  Widget _popover(BuildContext context) => RawPopover(
    controller: _menu,
    useRootOverlay: goesOver(context),
    trigger: RawPopoverTrigger.manual,
    motion: RawMotion.none,
    focusOnOpen: !_stays,
    blockSemantics: true,
    // A tap beside it only closes it, wherever it lands, as on an iPad: a place in the sidebar is not chosen. On its way back one counts again.
    // With a Mac's sizes a click closes it and does what it does there, as on a Mac.
    consumeOutsideTaps: widget.open && !covered && !macSizesAt(context),
    placement: const RawPopoverPlacement(
      matchAnchorWidth: false,
      margin: 0,
      flip: false,
    ),
    // Over the whole overlay, so that a tap anywhere beside the glass lands on it: beside a page in a split view, on its sidebar too.
    positionDelegate: (c) => c.bounds.topLeft,
    // Escape, a press beside it, the system's back: the app decides.
    onOpenChangeRequested: (request) {
      if (!request.open) {
        _leave();
      } else if (!widget.open) {
        widget.onOpenChanged?.call(true);
      }
      return false;
    },
    // Closed by the popover itself: the glass is gone with it.
    onOpenChanged: (on) {
      if (on) return;
      if (widget.open) widget.onOpenChanged?.call(false);
      if (_there) {
        _source?.lent = false;
        _flows
            ? _flow!.fold(Moves.none)
            : _motion.go(open: false, moves: Moves.none);
        setState(() => _there = false);
      }
    },
    overlayBuilder: (context, info) => !_there
        ? const SizedBox.shrink()
        : OpenedPage(
            name: widget.semanticLabel,
            child: OverScreen(builder: (context) => _stage(context, info)),
          ),
    anchorBuilder: (context, _) => Focus(
      focusNode: _anchor,
      includeSemantics: false,
      child: Opener(opened: _motion.opened, child: widget.child),
    ),
  );

  Widget _stage(BuildContext context, RawPopoverInfo info) {
    _half = halfAt(context, info.anchorRect.center);
    return _stageIn(context, info);
  }

  Widget _stageIn(BuildContext context, RawPopoverInfo info) => IgnorePointer(
    ignoring: !widget.open,
    child: TooSoon(
      when: () => !(_flows ? _flow!.readable : _motion.readable),
      child: LeaveTold(
        onLeave: macSizesAt(context) ? null : _leave,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            // On a Mac only its own button is covered: a click there closes it too, and one elsewhere is the page's as well. On a page that lies in
            // a [GlassSheet], as an app's does, [RawPopover] doesn't hear of that one: all of the page counts as the sheet's.
            if (macSizesAt(context)) ...[
              if (!covered)
                Positioned.fill(
                  child: Listener(
                    behavior: HitTestBehavior.translucent,
                    onPointerDown: (_) => _leave(),
                  ),
                ),
              Positioned.fromRect(
                rect: info.anchorRect.shift(-overlayOrigin(context)),
                child: BesideOpen(
                  open: widget.open,
                  pulls: false,
                  onLeave: _leave,
                ),
              ),
            ] else
              Positioned.fill(
                child: BesideOpen(
                  open: widget.open,
                  waits: settlesIn(context),
                  onLeave: () => widget.onOpenChanged?.call(false),
                ),
              ),
            // The glass is laid out where the safe area of what it points at starts.
            Positioned.fromRect(
              rect: roomFrom(
                _inset,
                overlayOrigin(context),
                info.maxSize,
                _half,
              ),
              child: _flows
                  ? GoesWith(
                      motion: _flow!,
                      piece: () => widget.open ? null : _source,
                      from: () => _flow!.from.topLeft,
                      child: _poured(context),
                    )
                  : PopoverPlace(
                      motion: _motion,
                      tail: _tail,
                      at: info.anchorRect.shift(-_inset),
                      margin: EdgeInsets.all(widget.margin),
                      place: widget.place,
                      folds: widget.folds,
                      typing: MediaQuery.viewInsetsOf(context).bottom > 0,
                      child: ListenableBuilder(
                        listenable: _motion,
                        builder: (context, glass) {
                          final fold = widget.folds ? _motion.fold : null;
                          return GlassShared(
                            share: fold?.share,
                            shadow: fold?.shadow ?? 1,
                            child: glass!,
                          );
                        },
                        child: GlassPanel(
                          thin: 1,
                          child: Glass(
                            kind: widget.kind,
                            shape:
                                alone(widget.shape) ?? popoverShapeAt(context),
                            brightness: widget.brightness,
                            tail: _tail,
                            child: _held,
                          ),
                        ),
                      ),
                    ),
            ),
          ],
        ),
      ),
    ),
  );

  // Apple's with one line of words, 20 round them, is 68 high and not 60, the words in its middle: as high as its two corners.
  static const _least = 68.0;

  // What lies on the glass. A tap on it isn't one beside it.
  Widget get _held {
    final own = alone(widget.shape),
        shape = own ?? popoverShapeAt(context),
        least = own == null && !macSizesAt(context) ? _least : 0.0;
    return Listener(
      behavior: HitTestBehavior.opaque,
      // Going back, nothing in it takes the focus.
      child: ExcludeFocus(
        excluding: !widget.open,
        child: Focus(
          focusNode: _inside,
          includeSemantics: false,
          child: RepaintBoundary(
            child: Presented(
              child: outOfGlassBar(
                // A list that runs past its foot ends in its round corners, as on Apple's.
                ShapeCut(
                  shape: shape,
                  // Taller than the room there is (a phone on its side, its keyboard up), it scrolls: the field typed in stays in view.
                  child: _Room(
                    child: SingleChildScrollView(
                      primary: false,
                      child: _Held(
                        child: ShapeHolder(
                          shape: shape,
                          child: Ground.glass(
                            child: PageOrder(
                              child: ConstrainedBox(
                                constraints: BoxConstraints(minHeight: least),
                                child: Center(
                                  widthFactor: 1,
                                  heightFactor: 1,
                                  child: ReturnPresses(
                                    name: widget.semanticLabel,
                                    child: Builder(builder: widget.content),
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
  }

  // Its glass on the way from one look to another, where it isn't a [Glass] that sees to that itself.
  GlassChange? _change;
  GlassLook? _look;

  // Over the middle of what it comes out of, 10 from the sides of the safe area and as far up or down as that goes, but no higher than the
  // top of what it comes out of in the upper half of the screen (Apple's on an iPad without a status bar: both from 10 on).
  static const _beside = EdgeInsets.symmetric(horizontal: 10);
  static Offset _over(Rect from, Size glass, Rect room) {
    final least = from.center.dy < room.center.dy
        ? math.max(room.top, from.top)
        : room.top;
    return Offset(
      (from.center.dx - glass.width / 2).clamp(
        room.left,
        math.max(room.left, room.right - glass.width),
      ),
      math
          .max(from.center.dy - glass.height / 2, least)
          .clamp(room.top, math.max(room.top, room.bottom - glass.height)),
    );
  }

  Widget _poured(BuildContext context) {
    final flow = _flow!,
        source = _source,
        shape = alone(widget.shape) ?? popoverShapeAt(context),
        dpr = MediaQuery.devicePixelRatioOf(context),
        look = lookOf(context, widget.kind, widget.brightness, null, 1),
        before = _look;
    _look = look;
    if (before != null && before != look) {
      (_change ??= GlassChange(
        this,
      )).go(before, look, still: Moves.of(context) == Moves.none);
    }
    return ListenableBuilder(
      listenable: flow,
      builder: (context, held) => UnfoldStage(
        motion: flow,
        margin: _beside,
        alike:
            source == null ||
            source.look.kind == look.kind && source.look.dark == look.dark,
        source: source == null
            ? null
            : () => UnfoldSource(motion: flow, source: source),
        drop: () {
          final radius = flow.radius(shape.radius ?? double.infinity);
          return Visibility.maintain(
            // Not seen before it is known how large it will be.
            visible: flow.there,
            child: GlassPane(
              look: look,
              shape: GlassShape.rounded(radius),
              dpr: dpr,
              change: _change,
              drop: flow.moving ? flow.drop(dark: look.dark) : null,
              share: flow.share,
              child: UnfoldWords(
                motion: flow,
                look: flow.words,
                dpr: dpr,
                radius: radius,
                content: true,
                place: _over,
                child: held,
              ),
            ),
          );
        },
      ),
      child: GlassWords(
        brightness: look.dark ? Brightness.dark : Brightness.light,
        panel: look.thin > 0,
        child: _held,
      ),
    );
  }
}

/// Puts its child, a glass, next to [at] and turns its [tail] there, out of whose tip it grows; or where [place] says. The popover,
/// the hover card and the tour lay their glass out with it.
class PopoverPlace extends SingleChildRenderObjectWidget {
  /// Creates it.
  const PopoverPlace({
    required this.motion,
    required this.tail,
    required this.at,
    required this.margin,
    this.place,
    this.folds = false,
    this.under = false,
    this.typing = false,
    super.child,
  });

  /// How far the glass is there.
  final PopoverMotion motion;

  /// The tail it turns.
  final ValueNotifier<GlassTail?> tail;

  /// The box it points at, in its own space.
  final Rect at;

  /// How far it keeps from its sides.
  final EdgeInsets margin;

  /// Where the caller puts it instead; it has no tail then.
  final GlassPopoverPlace? place;

  /// See [GlassPopover.folds]. Only with [place].
  final bool folds;

  /// Whether it tries under what it points at before over it, as a tip does on iPhone; over it first otherwise.
  final bool under;

  /// Whether a keyboard is up: with too little room above and under what it points at, it stands beside it, as tall as the room, where
  /// that fits across. Without one only where what it holds would run off.
  final bool typing;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderPlace(motion, tail, at, margin, place, folds, under, typing);

  @override
  void updateRenderObject(BuildContext context, RenderObject renderObject) =>
      (renderObject as _RenderPlace).update(at, margin, place, under, typing);
}

class _RenderPlace extends RenderShiftedBox {
  _RenderPlace(
    this._motion,
    this._tail,
    this._at,
    this._margin,
    this._place,
    this._folds,
    this._under,
    this._typing,
  ) : super(null);

  final PopoverMotion _motion;
  final ValueNotifier<GlassTail?> _tail;
  Rect _at;
  EdgeInsets _margin;
  GlassPopoverPlace? _place;
  final bool _folds;
  bool _under;
  bool _typing;
  Offset _tip = Offset.zero;

  // How large it is once it is there, kept as it folds.
  Size? _whole;

  // What the glass holds, where it scrolls.
  _RenderRoom? _room;

  void update(
    Rect at,
    EdgeInsets margin,
    GlassPopoverPlace? place,
    bool under,
    bool typing,
  ) {
    if (at == _at &&
        margin == _margin &&
        place == _place &&
        under == _under &&
        typing == _typing) {
      return;
    }
    _at = at;
    _margin = margin;
    _place = place;
    _under = under;
    _typing = typing;
    markNeedsLayout();
  }

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    _motion.addListener(_moved);
  }

  @override
  void detach() {
    _motion.removeListener(_moved);
    super.detach();
  }

  // A screen reader finds the content where it is drawn, as with a Transform, also once it has settled.
  void _moved() {
    // As it folds it is as much lower as it is smaller, and it is laid out once more as it comes to rest.
    if (_folds && (_motion.fold != null || _whole != null)) markNeedsLayout();
    markNeedsPaint();
    markNeedsSemanticsUpdate();
  }

  @override
  void performLayout() {
    size = constraints.biggest;
    final room = _margin.deflateRect(Offset.zero & size), child = this.child!;
    final part = !_folds ? 1.0 : math.min(_motion.fold?.scale ?? 1, 1.0);
    if (part == 1 || _whole == null) {
      _whole = null;
      child.layout(BoxConstraints.loose(room.size), parentUsesSize: true);
    }
    var s = _whole ?? child.size;
    if (part < 1) {
      _whole = s;
      child.layout(BoxConstraints.tight(Size(s.width, s.height * part)));
    }
    if (_place case final place?) {
      final (:topLeft, :growsFrom) = place(_at, s, room);
      final at = Offset(
        topLeft.dx.clamp(room.left, math.max(room.left, room.right - s.width)),
        topLeft.dy.clamp(room.top, math.max(room.top, room.bottom - s.height)),
      );
      // From its foot, where that lies at what it grows from.
      final up = _folds && growsFrom.dy > at.dy + s.height / 2,
          foot = at.dy + s.height;
      (child.parentData! as BoxParentData).offset = !up
          ? at
          : Offset(at.dx, foot - s.height * part);
      _tip = !_folds ? growsFrom : Offset(growsFrom.dx, up ? foot : at.dy);
      _tail.value = null;
      return;
    }
    const out = GlassTail.height;
    // Over it, under it, after it or before it (under it first for a tip): the first where it fits with its middle at that of what it belongs to.
    Offset over(double y) => Offset(_at.center.dx - s.width / 2, y);
    Offset beside(double x) => Offset(x, _at.center.dy - s.height / 2);
    List<(AxisDirection, Offset)> places() => [
      if (!_under) (AxisDirection.down, over(_at.top - out - s.height)),
      (AxisDirection.up, over(_at.bottom + out)),
      if (_under) (AxisDirection.down, over(_at.top - out - s.height)),
      (AxisDirection.left, beside(_at.right + out)),
      (AxisDirection.right, beside(_at.left - out - s.width)),
    ];
    bool fits((AxisDirection, Offset) p) {
      final r = p.$2 & s;
      return r.left >= room.left &&
          r.right <= room.right &&
          r.top >= room.top &&
          r.bottom <= room.bottom;
    }

    var pick = places().where(fits).firstOrNull;
    if (pick == null) {
      // Nowhere: on the side with more room above or below, no taller than that room (so it never covers what it points at; what it
      // holds scrolls), moved along until it fits.
      final below = room.bottom - _at.bottom > _at.top - room.top;
      final most = math.max(
        0.0,
        below ? room.bottom - _at.bottom - out : _at.top - out - room.top,
      );
      if (s.height > most) {
        child.layout(
          BoxConstraints(maxWidth: room.width, maxHeight: most),
          parentUsesSize: true,
        );
        // Beside it instead, as tall as the room, where that fits across and a keyboard is up, or what it holds would run off there: a
        // phone on its side with its keyboard up has little room above and under what the glass points at, and much beside it. Without a
        // keyboard a list that scrolls by itself stays.
        final after = room.right - _at.right - out,
            before = _at.left - out - room.left;
        var runsOff = false;
        invokeLayoutCallback<BoxConstraints>(
          (_) => runsOff = _room?.runsOff ?? false,
        );
        if ((_typing || runsOff) && s.width <= math.max(after, before)) {
          child.layout(BoxConstraints.loose(room.size), parentUsesSize: true);
          s = child.size;
          pick = places()[s.width <= after ? 2 : 3];
        } else {
          s = child.size;
        }
      }
      pick ??= places()[below != _under ? 1 : 0];
    }
    final (side, wanted) = pick;
    final at = Offset(
      wanted.dx.clamp(room.left, math.max(room.left, room.right - s.width)),
      wanted.dy.clamp(room.top, math.max(room.top, room.bottom - s.height)),
    );
    (child.parentData! as BoxParentData).offset = at;
    final middle = at + s.center(Offset.zero),
        away = _at.center - middle,
        tail = GlassTail(
          side,
          side == AxisDirection.up || side == AxisDirection.down
              ? away.dx
              : away.dy,
        );
    _tip = middle + tail.resolve(s).$1;
    _tail.value = tail;
  }

  Matrix4 get _turn {
    final k = (_folds ? _motion.fold?.scale : null) ?? _motion.scale;
    return Matrix4.diagonal3Values(k, k, 1)
      ..setTranslationRaw(_tip.dx * (1 - k), _tip.dy * (1 - k), 0);
  }

  @override
  void applyPaintTransform(RenderBox child, Matrix4 transform) {
    transform.multiply(_turn);
    super.applyPaintTransform(child, transform);
  }

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) =>
      _motion.scale > 0 &&
      result.addWithPaintTransform(
        transform: _turn,
        position: position,
        hitTest: (result, at) => super.hitTestChildren(result, position: at),
      );

  @override
  bool get alwaysNeedsCompositing => true;

  final _fade = LayerHandle<OpacityLayer>(),
      _scaled = LayerHandle<TransformLayer>();

  @override
  void paint(PaintingContext context, Offset offset) {
    if (_motion.scale < .005) {
      _fade.layer = null;
      _scaled.layer = null;
      return;
    }
    _fade.layer = context.pushOpacity(
      offset,
      // As it folds, its glass and what lies on it fade by themselves.
      _folds && _motion.fold != null ? 255 : (255 * _motion.fade).round(),
      (context, offset) => _scaled.layer = context.pushTransform(
        true,
        offset,
        _turn,
        super.paint,
        oldLayer: _scaled.layer,
      ),
      oldLayer: _fade.layer,
    );
  }

  @override
  void dispose() {
    _fade.layer = null;
    _scaled.layer = null;
    super.dispose();
  }
}

// The height there is for what a popover holds, handed past the scroll view round it to the [_Held] in it.
class _Room extends SingleChildRenderObjectWidget {
  const _Room({super.child});

  @override
  RenderObject createRenderObject(BuildContext context) => _RenderRoom();
}

class _RenderRoom extends RenderProxyBox {
  double _height = double.infinity;
  _RenderHeld? _held;
  _RenderPlace? _place;

  // Whether what it holds is taller than it, and scrolls.
  bool get runsOff {
    final held = _held;
    return hasSize &&
        held != null &&
        held.hasSize &&
        held.size.height > size.height + precisionErrorTolerance;
  }

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    var up = parent;
    while (up != null && up is! _RenderPlace) {
      up = up.parent;
    }
    _place = up as _RenderPlace?;
    _place?._room = this;
  }

  @override
  void detach() {
    if (_place?._room == this) _place!._room = null;
    _place = null;
    super.detach();
  }

  @override
  void performLayout() {
    // As the glass folds, what it holds stays as it is.
    final height = _place?._whole?.height ?? constraints.maxHeight;
    if (height != _height) {
      _height = height;
      // Laid out again, though the scroll view gives it the same constraints.
      if (_held case final held?) {
        invokeLayoutCallback<BoxConstraints>((_) => held.markNeedsLayout());
      }
    }
    super.performLayout();
  }
}

// What a popover holds, in a scroll view: as high as the room there is, as without one, so that a list fills it and scrolls by itself and
// one that shrinks builds only the rows that show. Where a column, a wrap or words in it would run off that height, it is as much taller,
// and scrolls in the glass.
class _Held extends SingleChildRenderObjectWidget {
  const _Held({super.child});

  @override
  RenderObject createRenderObject(BuildContext context) => _RenderHeld();
}

class _RenderHeld extends RenderProxyBox {
  _RenderRoom? _room;

  double get _most => _room?._height ?? double.infinity;

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    var up = parent;
    while (up != null && up is! _RenderRoom) {
      up = up.parent;
    }
    _room = up as _RenderRoom?;
    _room?._held = this;
  }

  @override
  void detach() {
    if (_room?._held == this) _room!._held = null;
    _room = null;
    super.detach();
  }

  @override
  Size computeDryLayout(BoxConstraints constraints) =>
      child?.getDryLayout(
        constraints.copyWith(
          maxHeight: math.max(
            constraints.minHeight,
            math.min(constraints.maxHeight, _most),
          ),
        ),
      ) ??
      constraints.smallest;

  @override
  void performLayout() {
    final child = this.child;
    if (child == null || _most.isInfinite) return super.performLayout();
    var height = _most;
    // Once more, as much taller as it ran off; more only where a column stands in another that ran off too.
    for (var i = 0; i < 4; i++) {
      child.layout(
        constraints.copyWith(
          maxHeight: math.max(
            constraints.minHeight,
            math.min(constraints.maxHeight, height),
          ),
        ),
        parentUsesSize: true,
      );
      // The sizes further in may be read in a layout callback only.
      var missing = 0.0;
      invokeLayoutCallback<BoxConstraints>((_) => missing = _missing(child));
      if (missing <= precisionErrorTolerance) break;
      height += missing;
    }
    size = constraints.constrain(child.size);
  }

  // How much taller the columns, the wraps and the words in [box] are than they were let be. What a scroll view holds is its own affair, and
  // a box laid out later in the frame has no size yet.
  static double _missing(RenderObject box) {
    if (box is RenderAbstractViewport) return 0;
    if (box is RenderBox && !box.hasSize) return 0;
    if (box is RenderParagraph) {
      final given = box.constraints, height = box.size.height;
      if (height < given.maxHeight || box.childCount > 0) return 0;
      return box
              .getDryLayout(given.copyWith(maxHeight: double.infinity))
              .height -
          height;
    }
    final lays =
        box is RenderFlex && box.direction == Axis.vertical ||
        box is RenderWrap && box.direction == Axis.horizontal;
    var most = 0.0, first = 0.0;
    var last = lays ? (box as RenderBox).size.height : 0.0;
    box.visitChildren((child) {
      most = math.max(most, _missing(child));
      if (!lays || child is! RenderBox || !child.hasSize) return;
      final at = (child.parentData! as BoxParentData).offset.dy;
      first = math.min(first, at);
      last = math.max(last, at + child.size.height);
    });
    return lays
        ? math.max(most, last - first - (box as RenderBox).size.height)
        : most;
  }
}

/// The room of glass that is laid out from [inset] in an overlay with so much [room] from [origin], in the space that starts there: no more than the
/// [half] of a screen that folds.
Rect roomFrom(Offset inset, Offset origin, Size room, Rect? half) {
  final from = inset - origin;
  if (half == null) return from & room;
  final end = half.bottomRight - origin;
  return Rect.fromLTRB(
    from.dx,
    from.dy,
    math.max(from.dx, math.min(room.width, end.dx)),
    math.max(from.dy, math.min(room.height, end.dy)),
  );
}

/// Where the surface of a [RawPopover] that lies at the corner of its bounds (`positionDelegate: (c) => c.bounds.topLeft`) starts in its
/// overlay, as ui_core works it out: past the overlay's safe area or keyboard, whichever is larger, and a [RawPopoverPadding].
Offset overlayOrigin(BuildContext context) {
  final view =
          maybeOverlayOver(context)?.context
              .getInheritedWidgetOfExactType<MediaQuery>()
              ?.data ??
          MediaQuery.maybeOf(context),
      more = RawPopoverPadding.of(context);
  final safe = view?.padding ?? EdgeInsets.zero,
      keys = view?.viewInsets ?? EdgeInsets.zero;
  return Offset(
    math.max(safe.left, keys.left) + more.left,
    math.max(safe.top, keys.top) + more.top,
  );
}
