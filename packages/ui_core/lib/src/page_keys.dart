/// Scrolling a page with the keyboard.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import 'internal/key_owner.dart';
import 'internal/page_in_use.dart';
import 'internal/surface_focus.dart';
import 'motion.dart';

/// Lets Page Up, Page Down, Home and End scroll the page when nothing with the
/// focus uses them. In a browser Space and the arrow keys do too, and on iOS
/// the arrow keys while nothing has the focus. On macOS and iOS Command with Up
/// or Down goes to the top or the end, as in Safari.
///
/// They scroll the list that the user pressed, scrolled or focused last, else
/// the largest one, and nothing under a dialog, a sheet or a menu.
/// `RawAdaptiveShell` and `RawStatusBarScrollToTop` do this by themselves. Put
/// `RawPageKeys(enabled: false)` round an app to turn it off.
///
/// ```dart
/// RawPageKeys(
///   child: ListView.builder(
///     itemCount: 50,
///     itemBuilder: (context, index) => Text('Row $index'),
///   ),
/// )
/// ```
///
/// {@category Overlays & routes}
class RawPageKeys extends StatefulWidget {
  /// Scrolls the page in [child] with the keyboard.
  const RawPageKeys({super.key, this.enabled = true, required this.child});

  /// Whether the keyboard scrolls the page. False turns it off for every page
  /// in [child].
  final bool enabled;

  /// The page.
  final Widget child;

  /// Whether the app runs in a browser. A test can set it.
  @visibleForTesting
  static bool onWeb = kIsWeb;

  @override
  State<RawPageKeys> createState() => _RawPageKeysState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      FlagProperty('enabled', value: enabled, ifFalse: 'disabled'),
    );
  }
}

class _RawPageKeysState extends State<RawPageKeys> {
  @override
  void initState() {
    super.initState();
    _Keys.add(this);
  }

  @override
  void dispose() {
    _Keys.remove(this);
    super.dispose();
  }

  // Whether the user is on this page: nothing covers it, no other tab is shown
  // instead of it, and no RawPageKeys round it is off.
  bool get _isInFront =>
      mounted &&
      !_isOff &&
      TickerMode.getValuesNotifier(context).value.enabled &&
      isInFront(context);

  bool get _isOff => !widget.enabled || (_outer?._isOff ?? false);

  late final _PageScroll _action = _PageScroll(this);

  _RawPageKeysState? get _outer =>
      context.findAncestorStateOfType<_RawPageKeysState>();

  @override
  Widget build(BuildContext context) =>
      Actions(actions: {ScrollIntent: _action}, child: widget.child);
}

// Scrolls for a key that Flutter's own shortcuts turn into a [ScrollIntent],
// which they do while a control has the focus. Flutter's action takes the
// nearest list, also one that has nothing to scroll.
class _PageScroll extends ScrollAction {
  _PageScroll(this.page);

  final _RawPageKeysState page;

  bool _isFlutters(ScrollIntent intent) =>
      axisDirectionToAxis(intent.direction) == Axis.horizontal || page._isOff;

  @override
  bool isEnabled(ScrollIntent intent, [BuildContext? context]) =>
      _isFlutters(intent)
      ? super.isEnabled(intent, context)
      : _Keys.target(intent.direction) != null;

  @override
  void invoke(ScrollIntent intent, [BuildContext? context]) {
    if (_isFlutters(intent)) {
      super.invoke(intent, context);
    } else if (_Keys.target(intent.direction) case final list?) {
      _Keys.isToEnds
          ? _Keys._toEnd(list, intent.direction)
          : _Keys.step(list, intent);
    }
  }
}

// What a key does.
typedef _Move = ({AxisDirection way, bool page, bool toEnd});

// Hears the keys for all pages of the app.
abstract final class _Keys {
  static final List<_RawPageKeysState> _pages = [];

  static void add(_RawPageKeysState page) {
    if (_pages.isEmpty) {
      FocusManager.instance
        ..addEarlyKeyEventHandler(_early)
        ..addLateKeyEventHandler(_late)
        ..addListener(_focusMoved);
      GestureBinding.instance.pointerRouter.addGlobalRoute(_pointer);
    }
    _pages.add(page);
  }

  static void remove(_RawPageKeysState page) {
    _pages.remove(page);
    if (_pages.isNotEmpty) return;
    FocusManager.instance
      ..removeEarlyKeyEventHandler(_early)
      ..removeLateKeyEventHandler(_late)
      ..removeListener(_focusMoved);
    GestureBinding.instance.pointerRouter.removeGlobalRoute(_pointer);
    _pressed = null;
    _held = null;
    _goal = null;
  }

  // Where a pointer pressed or scrolled last; null once the focus moved.
  static Offset? _pressed;

  static void _pointer(PointerEvent event) {
    if (event is PointerDownEvent ||
        event is PointerScrollEvent ||
        event is PointerPanZoomStartEvent) {
      _pressed = event.position;
    }
  }

  static void _focusMoved() {
    if (_focused != null) _pressed = null;
  }

  // What has the focus; null when it is on a page as a whole.
  static BuildContext? get _focused {
    final focus = FocusManager.instance.primaryFocus;
    return focus is FocusScopeNode ? null : focus?.context;
  }

  // Whether Command alone is held, with which an arrow goes to the top or the
  // end on macOS and iOS. Flutter's shortcut for it there is a step.
  static bool get isToEnds {
    final keys = HardwareKeyboard.instance;
    return (defaultTargetPlatform == TargetPlatform.macOS ||
            defaultTargetPlatform == TargetPlatform.iOS) &&
        keys.isMetaPressed &&
        !keys.isControlPressed &&
        !keys.isAltPressed &&
        !keys.isShiftPressed;
  }

  // The key whose repeats are the page's too.
  static LogicalKeyboardKey? _held;

  // While nothing has the focus, two keys must not get as far as Flutter's
  // shortcuts: on iOS an arrow, which moves the focus there, and any key when
  // several lists have the page's controller, as on a tablet with a sidebar.
  // Flutter's own [ScrollAction] throws then.
  static KeyEventResult _early(KeyEvent event) {
    if (_focused != null) return KeyEventResult.ignored;
    final isArrow =
        event.logicalKey == LogicalKeyboardKey.arrowDown ||
        event.logicalKey == LogicalKeyboardKey.arrowUp;
    final movesFocus =
        isArrow &&
        !RawPageKeys.onWeb &&
        defaultTargetPlatform == TargetPlatform.iOS;
    return movesFocus || _isControllerShared
        ? _scroll(event)
        : KeyEventResult.ignored;
  }

  static bool get _isControllerShared {
    final page = FocusManager.instance.primaryFocus?.context;
    final controller = page == null
        ? null
        : PrimaryScrollController.maybeOf(page);
    return controller != null && controller.positions.length > 1;
  }

  static KeyEventResult _late(KeyEvent event) => _scroll(event);

  static KeyEventResult _scroll(KeyEvent event) {
    final key = event.logicalKey;
    if (event is KeyUpEvent) {
      if (key == _held) _held = null;
      return KeyEventResult.ignored;
    }
    // A key held since it pressed a button scrolls nothing.
    if (event is KeyRepeatEvent && key != _held) return KeyEventResult.ignored;
    if (isTextFocused) return KeyEventResult.ignored;
    final move = isShortcutHeld ? _moveWithCommand(key) : _moveOf(key);
    if (move == null) return KeyEventResult.ignored;
    final list = target(move.way);
    if (list == null) return KeyEventResult.ignored;
    _held = key;
    move.toEnd
        ? _toEnd(list, move.way)
        : step(
            list,
            ScrollIntent(
              direction: move.way,
              type: move.page
                  ? ScrollIncrementType.page
                  : ScrollIncrementType.line,
            ),
          );
    return KeyEventResult.handled;
  }

  static _Move? _moveWithCommand(LogicalKeyboardKey key) => switch (key) {
    LogicalKeyboardKey.arrowDown when isToEnds => (
      way: AxisDirection.down,
      page: false,
      toEnd: true,
    ),
    LogicalKeyboardKey.arrowUp when isToEnds => (
      way: AxisDirection.up,
      page: false,
      toEnd: true,
    ),
    _ => null,
  };

  static _Move? _moveOf(LogicalKeyboardKey key) {
    final web = RawPageKeys.onWeb;
    final arrows = web || defaultTargetPlatform == TargetPlatform.iOS;
    final shift = HardwareKeyboard.instance.isShiftPressed;
    if (web && key == LogicalKeyboardKey.space) {
      final way = shift ? AxisDirection.up : AxisDirection.down;
      return (way: way, page: true, toEnd: false);
    }
    if (shift) return null;
    return switch (key) {
      LogicalKeyboardKey.pageDown => (
        way: AxisDirection.down,
        page: true,
        toEnd: false,
      ),
      LogicalKeyboardKey.pageUp => (
        way: AxisDirection.up,
        page: true,
        toEnd: false,
      ),
      LogicalKeyboardKey.home => (
        way: AxisDirection.up,
        page: false,
        toEnd: true,
      ),
      LogicalKeyboardKey.end => (
        way: AxisDirection.down,
        page: false,
        toEnd: true,
      ),
      LogicalKeyboardKey.arrowDown when arrows => (
        way: AxisDirection.down,
        page: false,
        toEnd: false,
      ),
      LogicalKeyboardKey.arrowUp when arrows => (
        way: AxisDirection.up,
        page: false,
        toEnd: false,
      ),
      _ => null,
    };
  }

  // The list that a key to [way] scrolls, or null.
  static ScrollableState? target(AxisDirection way) {
    final focused = _focused;
    final holder = FocusManager.instance.primaryFocus?.context;
    final surface = holder == null ? null : RawSurfaceFocus.maybeOf(holder);
    if (surface != null) {
      // In a menu or a popover, only what is in it.
      return _firstThatMoves([
        for (final list in _listsRound(holder!))
          if (identical(RawSurfaceFocus.maybeOf(list.context), surface)) list,
      ], way);
    }
    final front = [
      for (final page in _pages)
        if (page._isInFront) page,
    ];
    if (front.isEmpty) return null;
    if (_pressed case final at?) {
      final under = [
        for (final page in front)
          if (!front.contains(page._outer))
            for (final list in _listsIn(page.context))
              if (_rectOf(list)?.contains(at) ?? false) list,
      ];
      // The innermost is the last one found.
      final found = [
        for (final list in under.reversed)
          if (_accepts(list)) list,
      ];
      if (found.isNotEmpty) return _firstThatMoves(found, way);
    } else if (focused != null) {
      final round = [
        for (final list in _listsRound(focused))
          if (_accepts(list)) list,
      ];
      if (round.isNotEmpty) return _firstThatMoves(round, way);
    }
    // The innermost pages count. One without a list, such as the strip of a
    // status bar in a page's bar, leaves the keys to the page round it, unless it
    // is larger than the list there.
    final empty = {
      for (final page in front)
        if (_listsIn(page.context).isEmpty) page,
    };
    final outer = {
      for (final page in front)
        if (!empty.contains(page)) page._outer,
    };
    final own = _largest([
      for (final page in front)
        if (!outer.contains(page)) ..._listsIn(page.context),
    ]);
    return own != null &&
            _moves(own, way) &&
            !empty.any((page) => _areaOf(page.context) > _areaOf(own.context))
        ? own
        : null;
  }

  static ScrollableState? _firstThatMoves(
    List<ScrollableState> lists,
    AxisDirection way,
  ) {
    for (final list in lists) {
      if (_accepts(list) && _moves(list, way)) return list;
    }
    return null;
  }

  // The lists round [context] that scroll up and down, the nearest first.
  static Iterable<ScrollableState> _listsRound(BuildContext context) sync* {
    var list = context.findAncestorStateOfType<ScrollableState>();
    while (list != null) {
      if (_isVertical(list)) yield list;
      list = list.context.findAncestorStateOfType<ScrollableState>();
    }
  }

  // The lists in [page] that scroll up and down and are in sight, an outer one
  // before those in it. Not those in a text field or an open menu.
  static List<ScrollableState> _listsIn(BuildContext page) {
    final lists = <ScrollableState>[];
    final within = page.findRenderObject();
    if (within is! RenderBox || !within.hasSize) return lists;
    final room = within.localToGlobal(Offset.zero) & within.size;
    void visit(Element element) {
      switch (element.widget) {
        case Offstage(offstage: true) ||
            TickerMode(enabled: false) ||
            EditableText() ||
            RawSurfaceFocus():
          return;
      }
      if (element case StatefulElement(state: final ScrollableState list)
          when _isVertical(list)) {
        final rect = _rectOf(list);
        if (rect != null &&
            room.contains(rect.center) &&
            isInFront(list.context)) {
          lists.add(list);
        }
      }
      element.visitChildren(visit);
    }

    page.visitChildElements(visit);
    return lists;
  }

  // The largest of [lists]. One that has nothing to scroll gives way to those
  // in it. Null when two are about as large, such as the columns of a board.
  static ScrollableState? _largest(List<ScrollableState> lists) {
    final live = lists.where(_accepts).toSet();
    final within = {
      for (final list in lists) list: {..._listsRound(list.context)},
    };
    final apart = [
      for (final list in lists)
        if (live.contains(list)
            ? !within[list]!.any(live.contains)
            : !within[list]!.any(live.contains) &&
                  !live.any((inner) => within[inner]!.contains(list)))
          list,
    ];
    double areaOf(ScrollableState list) => _areaOf(list.context);
    apart.sort((a, b) => areaOf(b).compareTo(areaOf(a)));
    if (apart.isEmpty || !live.contains(apart.first)) return null;
    return apart.length > 1 && areaOf(apart[1]) > areaOf(apart.first) * 0.9
        ? null
        : apart.first;
  }

  static bool _isVertical(ScrollableState list) =>
      axisDirectionToAxis(list.axisDirection) == Axis.vertical;

  static Rect? _rectOf(ScrollableState list) {
    final box = list.context.findRenderObject();
    return box is RenderBox && box.attached && box.hasSize
        ? box.localToGlobal(Offset.zero) & box.size
        : null;
  }

  static double _areaOf(BuildContext context) {
    final box = context.findRenderObject();
    return box is RenderBox && box.hasSize
        ? box.size.width * box.size.height
        : 0;
  }

  // Whether a user can scroll [list] at all.
  static bool _accepts(ScrollableState list) {
    final position = list.position;
    return position.hasContentDimensions &&
        position.hasPixels &&
        position.maxScrollExtent > position.minScrollExtent &&
        (list.resolvedPhysics?.shouldAcceptUserOffset(position) ?? true);
  }

  static bool _moves(ScrollableState list, AxisDirection way) {
    final position = list.position;
    return list.axisDirection == way
        ? position.pixels < position.maxScrollExtent
        : position.pixels > position.minScrollExtent;
  }

  // Where the last key takes a list, for one pressed before it is there.
  static (ScrollPosition, double)? _goal;

  // Scrolls [list] on by a line or most of its height.
  static void step(ScrollableState list, ScrollIntent intent) {
    final position = list.position;
    final from = switch (_goal) {
      (final last, final to) when identical(last, position) => to,
      _ => position.pixels,
    };
    _go(
      list,
      from + ScrollAction.getDirectionalIncrement(list, intent),
      const Duration(milliseconds: 100),
    );
  }

  static void _toEnd(ScrollableState list, AxisDirection way) {
    double end() => list.axisDirection == way
        ? list.position.maxScrollExtent
        : list.position.minScrollExtent;
    // A list that builds its rows as they come only guesses where it ends.
    Future<void> go(int tries) async {
      final to = end();
      await _go(list, to, const Duration(milliseconds: 200));
      if (tries > 0 &&
          list.mounted &&
          list.position.pixels == to &&
          end() != to) {
        await go(tries - 1);
      }
    }

    go(5).ignore();
  }

  static Future<void> _go(
    ScrollableState list,
    double to,
    Duration time,
  ) async {
    final position = list.position;
    final goal = (
      position,
      to.clamp(position.minScrollExtent, position.maxScrollExtent),
    );
    _goal = goal;
    await position.moveTo(
      goal.$2,
      duration: rawReduceMotionOf(list.context) ? null : time,
      curve: Curves.easeInOut,
    );
    if (identical(_goal, goal)) _goal = null;
  }
}
