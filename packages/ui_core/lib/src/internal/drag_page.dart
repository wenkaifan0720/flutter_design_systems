/// What is carried through a page, from where it is taken to where it is put.
/// Inside ui_core; not exported.
library;

import 'dart:math' as math;

import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../haptics.dart';
import '../localizations.dart';
import '../motion.dart';
import '../shortcut_label.dart';
import 'dragging.dart';
import 'edge_scroll.dart';

/// Where a key or a screen reader moves a held thing.
enum DragStep {
  /// Up, as the arrow key.
  up,

  /// Down, as the arrow key.
  down,

  /// To the left, as the arrow key.
  left,

  /// To the right, as the arrow key.
  right,

  /// To the next place in reading order.
  next,

  /// To the place before in reading order.
  last,
}

/// A widget in a [DragPage] in which a held thing can be put, in one place or in
/// one of several.
abstract interface class DragSpot implements DropTarget {
  /// Where the widget is.
  BuildContext get context;

  /// Whether it takes [thing] now.
  bool takes(DraggedThing thing);

  /// The keyboard brings [thing] here with [step].
  void enter(DraggedThing thing, DragStep step);

  /// The keyboard moves [thing] to another place in the widget. Returns false if
  /// there is none that way.
  bool step(DraggedThing thing, DragStep step);

  /// The name of the place that [step] leads to, from where [thing] is in the
  /// widget or, if it [enters], from outside. Null if there is none that way.
  String? labelAfter(DraggedThing thing, DragStep step, {required bool enters});

  /// [thing] isn't here any more: it has gone on, or was let go of.
  void leave(DraggedThing thing);

  /// The name of the place for a screen reader.
  String get placeLabel;

  /// Where the place is, in the view.
  Rect? get placeRect;

  /// Brings the place into view, for the keyboard.
  void reveal();

  /// Whether the widget scrolled as it looked for the place last; null if it
  /// leaves that to the page.
  bool? get hasScrolled;
}

/// A [DragSpot] in which a thing can become longer or shorter.
abstract interface class StretchSpot implements DragSpot {
  /// The keyboard moves only the end of [thing], or its start if that is all
  /// that moves. Returns false if it doesn't.
  bool stretch(DraggedThing thing, DragStep step);
}

/// Where [box] is in the view, or [rect] in it; null if it isn't laid out.
Rect? rectInView(RenderBox? box, [Rect? rect]) =>
    box != null && box.attached && box.hasSize
    ? MatrixUtils.transformRect(
        box.getTransformTo(null),
        rect ?? Offset.zero & box.size,
      )
    : null;

/// Brings [box] into view, if it is there.
void bringIntoView(RenderBox? box) {
  if (box != null && box.attached && box.hasSize) box.showOnScreen();
}

/// A widget in a [DragPage] that something is taken from.
abstract interface class DragSource {
  /// What is taken.
  Object get item;

  /// Where it is; null while it has no place.
  RenderBox? get box;

  /// What has the focus while the keyboard moves it.
  FocusNode get focusNode;

  /// Rebuilds the widget: it was taken, or is back.
  void changed();
}

/// Carries things from the [sources] of a page to its [spots]. A [State] has one,
/// shows it in a [DragPageLayer] and disposes it.
///
/// It says when something is taken, goes to another spot or is let go of.
class DragPage extends ChangeNotifier implements DropTarget {
  /// The page of [state].
  DragPage(this.state, {required TickerProvider vsync}) {
    dragging = Dragging(state, vsync: vsync, targetAt: (_) => this);
  }

  /// The widget that has the page.
  final State state;

  /// What picks the things up and carries them.
  late final Dragging dragging;

  /// Where things are taken from.
  final Set<DragSource> sources = {};

  /// Where things can be put.
  final Set<DragSpot> spots = {};

  /// What goes along if one of it is taken.
  Iterable<Object> selected = const [];

  /// Where the held thing is.
  DragSpot? get spot => _spot;
  DragSpot? _spot;

  /// The name of the place where the last thing was put; null if it was put
  /// back.
  String? get placedAt => _placedAt;
  String? _placedAt;

  // What scrolls in the page, by what a pointer hits of it.
  final Map<RenderObject, ScrollableState> _lists = {};
  EdgeScroll? _edge;
  bool _isGone = false;

  @override
  void dispose() {
    _isGone = true;
    _edge?.stop();
    dragging.dispose();
    super.dispose();
  }

  void _tell() {
    if (!_isGone) notifyListeners();
  }

  /// What is taken with [item].
  List<T> takenWith<T extends Object>(T item) => selected.contains(item)
      ? List.unmodifiable(selected.whereType<T>())
      : List.unmodifiable([item]);

  /// Whether [item] is held.
  bool holds(Object item) => dragging.held?.items.contains(item) ?? false;

  /// Rebuilds the sources of [items].
  void changed(List<Object> items) {
    for (final source in [...sources]) {
      if (items.contains(source.item)) source.changed();
    }
  }

  /// Where [item] is taken from, and is brought back to.
  DragSource? sourceOf(Object item) {
    for (final source in sources) {
      if (source.item == item && source.box != null) return source;
    }
    return null;
  }

  /// Takes a [spot] out of the page.
  void removeSpot(DragSpot spot) {
    spots.remove(spot);
    if (identical(_spot, spot)) _spot = null;
  }

  // -- With a pointer ----------------------------------------------------

  /// Takes [thing] with a pointer, as [Dragging.takeAt].
  Drag takeAt(
    DraggedThing thing, {
    required Offset corner,
    required Offset pointer,
  }) {
    final drag = dragging.takeAt(thing, corner: corner, pointer: pointer);
    _tell();
    return drag;
  }

  @override
  void aim(DraggedThing thing, double seconds) {
    final at = thing.pointer, path = _pathAt(at);
    final isOver = _rectOf(state.context)?.contains(at) ?? false;
    final spot =
        (isOver ? _spotIn(path, thing) : null) ??
        // A tree that is a page of its own ends with its last row.
        switch (thing) {
          final NearSpot near => near.spotNear(at),
          _ => null,
        };
    _go(thing, spot);
    spot?.aim(thing, seconds);
    _scrollAt(at, switch (spot?.hasScrolled) {
      null => path,
      true => const [],
      // Nothing left to scroll in it: what is round it goes on.
      false => [...path.skipWhile((object) => !_isOf(object, spot!)).skip(1)],
    });
  }

  static bool _isOf(RenderObject object, DragSpot spot) =>
      object is RenderMetaData && identical(object.metaData, spot);

  // What lies under [at], the innermost first. Past the edge of the page it is
  // what lies at the edge, so that a list there scrolls on.
  List<RenderObject> _pathAt(Offset at) {
    final page = _rectOf(state.context);
    if (page == null || page.isEmpty) return const [];
    final inside = Offset(
      at.dx.clamp(page.left, math.max(page.left, page.right - .5)),
      at.dy.clamp(page.top, math.max(page.top, page.bottom - .5)),
    );
    final result = HitTestResult();
    WidgetsBinding.instance.hitTestInView(
      result,
      inside,
      View.of(state.context).viewId,
    );
    return [
      for (final entry in result.path)
        if (entry.target case final RenderObject object) object,
    ];
  }

  // The innermost one that takes it.
  DragSpot? _spotIn(List<RenderObject> path, DraggedThing thing) {
    for (final object in path) {
      if (object case RenderMetaData(:final DragSpot metaData)
          when spots.contains(metaData) && metaData.takes(thing)) {
        return metaData;
      }
    }
    return null;
  }

  /// Hears of a list in the page.
  bool heard(ScrollMetricsNotification notification) {
    final list = Scrollable.maybeOf(notification.context),
        object = notification.context.findRenderObject();
    _lists.removeWhere((object, list) => !list.mounted || !object.attached);
    if (list != null && object != null) _lists[object] = list;
    return false;
  }

  /// Something in the page has scrolled under the pointer.
  bool scrolled(ScrollUpdateNotification notification) {
    if (dragging.follows) dragging.follow();
    return false;
  }

  /// Whether something under the pointer scrolls by itself along [axis] now.
  bool scrollsAlong(Axis axis) => switch (_edge) {
    final edge? => edge.goes && edge.list.position.axis == axis,
    null => false,
  };

  // Of the lists under the pointer the innermost that still goes on scrolls.
  void _scrollAt(Offset at, List<RenderObject> path) {
    for (final object in path) {
      final list = _lists[object];
      if (list == null || !list.mounted) continue;
      final edge = switch (_edge) {
        final edge? when identical(edge.list, list) => edge,
        _ => EdgeScroll(
          list,
          pull: EdgePull.carries,
          held: () => dragging.follows,
          onScrolled: dragging.follow,
        ),
      };
      edge.follow(at);
      if (!edge.goes) continue;
      if (!identical(edge, _edge)) _edge?.stop();
      _edge = edge;
      return;
    }
    _edge?.stop();
    _edge = null;
  }

  // -- With keys and a screen reader -------------------------------------

  /// Takes [thing] with the keyboard. [label] is what a screen reader calls it;
  /// it is in [at], if that has a place for it from the start. [said] is what
  /// happens to it, if it isn't picked up.
  void take(
    DraggedThing thing, {
    required String label,
    DragSpot? at,
    String? said,
  }) {
    _placedAt = null;
    _spot = at;
    dragging.take(thing);
    _lookAround(thing);
    _tell();
    final words = RawWidgetsLocalizations.of(state.context);
    dragging.say(
      [
        said ?? words.boardPickedUpLabel,
        if (thing.items.length > 1)
          words.selectedRowCountTitle(thing.items.length)
        else
          label,
        if (at != null) at.placeLabel,
      ].join(words.listSeparator),
    );
  }

  /// A key for [held], which the keyboard holds.
  KeyEventResult key(DraggedThing held, KeyEvent event) {
    final keys = HardwareKeyboard.instance;
    if (event is KeyUpEvent ||
        event.logicalKey == LogicalKeyboardKey.tab ||
        keys.isControlPressed ||
        keys.isMetaPressed) {
      return KeyEventResult.ignored;
    }
    final stretches = keys.isShiftPressed;
    switch (event.logicalKey) {
      case LogicalKeyboardKey.space ||
          LogicalKeyboardKey.enter ||
          LogicalKeyboardKey.numpadEnter:
        // A key held down doesn't take it and put it down again.
        if (event is KeyDownEvent) dragging.put(held, commit: true);
      case LogicalKeyboardKey.escape:
        dragging.put(held, commit: false);
      case LogicalKeyboardKey.arrowUp:
        carry(DragStep.up, stretches: stretches);
      case LogicalKeyboardKey.arrowDown:
        carry(DragStep.down, stretches: stretches);
      case LogicalKeyboardKey.arrowLeft:
        carry(DragStep.left, stretches: stretches);
      case LogicalKeyboardKey.arrowRight:
        carry(DragStep.right, stretches: stretches);
    }
    return KeyEventResult.handled;
  }

  /// Brings what the keyboard holds to the next place with [step], if there is
  /// one. If it [stretches], the thing stays and becomes longer or shorter.
  void carry(DragStep step, {bool stretches = false}) {
    final held = dragging.held;
    if (held == null || held.landing) return;
    if (stretches) {
      final isLonger = switch (_spot) {
        final StretchSpot spot => spot.stretch(held, step),
        _ => false,
      };
      if (!isLonger) return;
    } else if (!(_spot?.step(held, step) ?? false)) {
      final to = _spotBeside(held, step);
      if (to == null) return;
      _go(held, to);
      to.enter(held, step);
    }
    held.changed();
    _lookAround(held);
    dragging.say(_spot!.placeLabel);
    WidgetsBinding.instance
      ..addPostFrameCallback((_) {
        if (_isGone || !identical(dragging.held, held)) return;
        _spot?.reveal();
      })
      ..ensureVisualUpdate();
  }

  /// The names of the places before and behind that of what the keyboard holds;
  /// null where there is none, and until they are found.
  (String?, String?) get around => _around;
  (String?, String?) _around = (null, null);

  // Finds them once everything is laid out, for a screen reader.
  void _lookAround(DraggedThing held) {
    _around = (null, null);
    if (!WidgetsBinding.instance.semanticsEnabled) return;
    WidgetsBinding.instance
      ..addPostFrameCallback((_) {
        if (_isGone || !identical(dragging.held, held) || held.landing) return;
        final found = (_labelAfter(DragStep.last), _labelAfter(DragStep.next));
        if (found == _around) return;
        _around = found;
        held.changed();
      })
      ..ensureVisualUpdate();
  }

  String? _labelAfter(DragStep step) {
    final held = dragging.held;
    if (held == null) return null;
    return _spot?.labelAfter(held, step, enters: false) ??
        _spotBeside(held, step)?.labelAfter(held, step, enters: true);
  }

  // The nearest spot on that side, or the next in reading order.
  DragSpot? _spotBeside(DraggedThing held, DragStep step) {
    final now = _spot;
    final here =
        now?.placeRect ?? rectInView(sourceOf(held.taken ?? held)?.box);
    final places = <(DragSpot, Rect)>[
      for (final spot in spots)
        if (!identical(spot, now) && spot.takes(held))
          if (_rectOf(spot.context) case final rect?) (spot, rect),
    ];
    if (places.isEmpty) return null;
    if (step == DragStep.next || step == DragStep.last) {
      final isNext = step == DragStep.next;
      final rtl = Directionality.of(state.context) == TextDirection.rtl;
      int inOrder(Rect a, Rect b) => a.top != b.top
          ? a.top.compareTo(b.top)
          : rtl
          ? b.right.compareTo(a.right)
          : a.left.compareTo(b.left);
      places.sort((a, b) => inOrder(a.$2, b.$2));
      if (now == null || here == null) {
        return (isNext ? places.first : places.last).$1;
      }
      final on = places.where(
        (place) =>
            isNext ? inOrder(place.$2, here) >= 0 : inOrder(place.$2, here) < 0,
      );
      return on.isEmpty ? null : (isNext ? on.first : on.last).$1;
    }
    if (here == null) return places.first.$1;
    (DragSpot, Rect)? nearest;
    var least = double.infinity;
    for (final place in places) {
      final there = place.$2;
      final off = there.center - here.center;
      final (ahead, aside) = switch (step) {
        DragStep.up => (-off.dy, _gapX(here, there)),
        DragStep.down => (off.dy, _gapX(here, there)),
        DragStep.left => (-off.dx, _gapY(here, there)),
        _ => (off.dx, _gapY(here, there)),
      };
      if (ahead <= .5) continue;
      // What lies right ahead comes before what is nearer but to the side.
      // Of two beside each other it is the one that is more level with it.
      final level = switch (step) {
        DragStep.up || DragStep.down => off.dx.abs(),
        _ => off.dy.abs(),
      };
      final far = ahead + aside * 1000 + level / 100;
      if (far < least) {
        least = far;
        nearest = place;
      }
    }
    return nearest?.$1;
  }

  static double _gapX(Rect a, Rect b) =>
      math.max(0, math.max(a.left - b.right, b.left - a.right));

  static double _gapY(Rect a, Rect b) =>
      math.max(0, math.max(a.top - b.bottom, b.top - a.bottom));

  // -- Putting down ------------------------------------------------------

  void _go(DraggedThing thing, DragSpot? to) {
    final from = _spot;
    if (identical(from, to)) return;
    _spot = to;
    from?.leave(thing);
    if (to != null) RawHaptics.of(state.context).selectionChanged?.call();
    _tell();
  }

  @override
  bool put(DraggedThing thing) {
    final spot = _spot;
    final place = spot?.placeLabel;
    final isPut = spot != null && spot.takes(thing) && spot.put(thing);
    _placedAt = isPut ? place : null;
    end(thing);
    return isPut;
  }

  /// [thing] isn't held any more.
  void end(DraggedThing thing) {
    _edge?.stop();
    _edge = null;
    final spot = _spot;
    _spot = null;
    spot?.leave(thing);
    _tell();
  }

  static Rect? _rectOf(BuildContext context) => context.mounted
      ? rectInView(switch (context.findRenderObject()) {
          final RenderBox box => box,
          _ => null,
        })
      : null;
}

/// How a thing goes back, where nobody says how.
const RawMotion dragGoesBack = RawMotion.timed(
  duration: Duration(milliseconds: 220),
  curve: Curves.easeOutCubic,
);

/// A thing that can go to a spot beside which it is held, if there is no other.
abstract interface class NearSpot {
  /// The spot for the pointer at [at]; null if that is too far from it.
  DragSpot? spotNear(Offset at);
}

/// What goes along with the pointer in place of the thing itself: a smaller
/// [child] is held where the pointer held the thing.
class HeldWhere extends StatelessWidget {
  /// Places [child] in the room of what [dragging] carries.
  const HeldWhere({super.key, required this.dragging, required this.child});

  /// What carries the thing.
  final Dragging dragging;

  /// What goes along.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final held = dragging.held;
    final box = held?.size ?? Size.zero, grab = held?.grab ?? Offset.zero;
    return Align(
      alignment: FractionalOffset(
        box.width > 0 ? grab.dx / box.width : 0,
        box.height > 0 ? grab.dy / box.height : 0,
      ),
      child: child,
    );
  }
}

/// What goes along at its own size, and no wider than 240 while the pointer isn't
/// over the widget it comes from: a folder under it is seen.
///
/// The pointer stays on what it holds.
class HeldNarrower extends StatelessWidget {
  /// Shows [child], the copy of [held], in its room.
  const HeldNarrower({
    super.key,
    required this.held,
    required this.page,
    required this.isInside,
    this.constraints,
    this.isStepped = false,
    required this.child,
  });

  /// The thing.
  final DraggedThing held;

  /// The page that carries it. Without one it keeps its size.
  final DragPage? page;

  /// Whether the pointer is over the widget that it comes from.
  final ValueGetter<bool> isInside;

  /// What the height of [child] follows. Null keeps the thing's own, and lets it
  /// grow while it is narrower.
  final BoxConstraints? constraints;

  /// Whether the width changes at once, for a design on a grid.
  final bool isStepped;

  /// What goes along.
  final Widget child;

  static const double _narrow = 240;

  Widget _wide(double width, Widget child) {
    final Size(width: whole, :height) = held.size;
    final room =
        constraints ??
        BoxConstraints(
          minHeight: height,
          maxHeight: width < whole ? double.infinity : height,
        );
    return OverflowBox(
      minWidth: width,
      maxWidth: width,
      minHeight: room.minHeight,
      maxHeight: room.maxHeight,
      alignment: FractionalOffset(whole > 0 ? held.grab.dx / whole : 0, 0),
      child: child,
    );
  }

  @override
  Widget build(BuildContext context) {
    final page = this.page, whole = held.size.width;
    if (page == null || whole <= _narrow) return _wide(whole, child);
    return ListenableBuilder(
      listenable: page,
      builder: (context, child) => TweenAnimationBuilder(
        tween: Tween(end: held.landing || isInside() ? whole : _narrow),
        duration: !isStepped && RawMotionScope.of(context) == RawMotionMode.full
            ? const Duration(milliseconds: 150)
            : Duration.zero,
        curve: Curves.easeOut,
        builder: (context, width, child) => _wide(width, child!),
        child: child,
      ),
      child: child,
    );
  }
}

/// How long something rests on what is closed until that opens.
const Duration dragOpensAfter = Duration(milliseconds: 500);

const _altEnter = SingleActivator(LogicalKeyboardKey.enter, alt: true);

/// Whether [event] takes a thing where Space does something else: Alt+Enter, on a
/// Mac Option+Return.
bool takesWithAltEnter(KeyEvent event) {
  final keys = HardwareKeyboard.instance;
  return event is KeyDownEvent &&
      (event.logicalKey == LogicalKeyboardKey.enter ||
          event.logicalKey == LogicalKeyboardKey.numpadEnter) &&
      keys.isAltPressed &&
      !keys.isControlPressed &&
      !keys.isMetaPressed &&
      !keys.isShiftPressed;
}

/// The name of those keys.
///
/// A screen reader says it, so Enter has its name and not its sign.
String altEnterLabel(BuildContext context) => [
  ...rawShortcutKeys(context, _altEnter, appleSymbols: false)..removeLast(),
  RawWidgetsLocalizations.of(context).keyboardKeyEnter,
].join('+');

/// What a screen reader can do with a thing: [actions], and while the keyboard
/// holds it in [page] go on to the next place and back.
class HeldSemantics extends StatelessWidget {
  /// The actions of [child]. [page] is null while it isn't held.
  const HeldSemantics({
    super.key,
    required this.page,
    required this.actions,
    required this.child,
  });

  /// The page that carries the thing.
  final DragPage? page;

  /// Its other actions.
  final Map<CustomSemanticsAction, VoidCallback> actions;

  /// The thing.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final page = this.page, held = page?.dragging.held;
    String? now, next, last;
    if (page != null) {
      // Flutter wants all three or none of them.
      String orHeld(String? place) => place == null || place.isEmpty
          ? RawWidgetsLocalizations.of(context).boardPickedUpLabel
          : place;
      now = orHeld(page.spot?.placeLabel);
      next = page.around.$2 ?? now;
      last = page.around.$1 ?? now;
    }
    return Semantics(
      customSemanticsActions: actions,
      value: now,
      increasedValue: next,
      decreasedValue: last,
      onIncrease: page == null ? null : () => page.carry(DragStep.next),
      onDecrease: page == null ? null : () => page.carry(DragStep.last),
      onDismiss: held == null
          ? null
          : () => page!.dragging.put(held, commit: false),
      child: child,
    );
  }
}

/// Shows [child] with what is carried over it, and tells it of [page].
class DragPageLayer extends StatelessWidget {
  /// The layer of [page].
  const DragPageLayer({
    super.key,
    required this.page,
    this.useRootOverlay = false,
    required this.child,
  });

  /// The page.
  final DragPage page;

  /// Whether what is carried is in the root overlay and not in the nearest one.
  final bool useRootOverlay;

  /// What the page shows.
  final Widget child;

  @override
  Widget build(BuildContext context) => DragPageScope(
    page: page,
    child: NotificationListener<ScrollMetricsNotification>(
      onNotification: page.heard,
      child: NotificationListener<ScrollUpdateNotification>(
        onNotification: page.scrolled,
        child: DragLayer(
          dragging: page.dragging,
          useRootOverlay: useRootOverlay,
          child: child,
        ),
      ),
    ),
  );
}

/// Tells what is in it of the nearest [page].
class DragPageScope extends InheritedWidget {
  /// Tells [child] of [page].
  const DragPageScope({super.key, required this.page, required super.child});

  /// The page.
  final DragPage page;

  /// The page round [context]; null without one.
  static DragPage? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<DragPageScope>()?.page;

  @override
  bool updateShouldNotify(DragPageScope old) => !identical(page, old.page);
}
