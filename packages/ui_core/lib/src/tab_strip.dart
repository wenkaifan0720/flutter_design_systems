/// Tabs that open, close and move ([RawTabStrip]).
library;

import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import 'drag_area.dart';
import 'internal/announce.dart';
import 'internal/drag_page.dart';
import 'internal/dragged_tab.dart';
import 'internal/page_in_use.dart';
import 'internal/strip_home.dart';
import 'internal/tab_bar_semantics.dart';
import 'localizations.dart';
import 'motion.dart';
import 'pressable.dart';
import 'roving_focus.dart';
import 'tabs.dart' show RawTabBar;

/// What [RawTabStrip.tabBuilder] gets to draw a tab.
///
/// {@category Navigation & shell}
@immutable
class RawTabStripDetails {
  const RawTabStripDetails._({
    required this.states,
    required this.index,
    required this.count,
    required this.isFeedback,
    required this.canClose,
    required this._close,
  });

  /// The tab's states, with [WidgetState.selected] for the selected one and
  /// [WidgetState.dragged] in its place while it is dragged.
  final Set<WidgetState> states;

  /// The place of the tab, from 0.
  final int index;

  /// The number of tabs.
  final int count;

  /// Whether this is what goes along with the pointer while the tab is dragged,
  /// such as to give it a shadow.
  final bool isFeedback;

  /// Whether it can be closed, and so needs a close button.
  final bool canClose;

  final Widget Function(RawButtonBuilder builder, Widget? child) _close;

  /// The button that closes the tab, drawn by [builder] for its own states.
  ///
  /// Tab doesn't reach it, and a screen reader has an action of the tab for it.
  Widget buildClose(RawButtonBuilder builder, {Widget? child}) =>
      _close(builder, child);
}

/// Draws one of the two buttons that scroll a [RawTabStrip], the one to the
/// first tabs if [toStart]. It is disabled while nothing is left that way.
///
/// {@category Navigation & shell}
typedef RawTabStripScrollButtonBuilder = Widget Function(
  BuildContext context,
  bool toStart,
  Set<WidgetState> states,
);

/// A row of [tabs] that open, close and move, such as the documents of an app.
/// For the sections of one page, use a [RawTabBar].
///
/// It shows only the tabs: build what [selected] shows yourself. A tab is a
/// [RawDraggable] with the tab as its data, so in a [RawDragArea] it can go to
/// any target of its type. The shortcuts of [onChanged], [onClose] and [onAdd] work
/// anywhere on the page, for the row nearest to the focus. A browser keeps them
/// for itself.
///
/// ```dart
/// RawTabStrip<String>(
///   tabs: open,
///   selected: shown,
///   labelOf: (id) => titles[id]!,
///   onChanged: (id) => setState(() => shown = id),
///   onClose: (id, next) => setState(() {
///     open.remove(id);
///     shown = next;
///   }),
///   onReorder: (from, to) =>
///       setState(() => open.insert(to, open.removeAt(from))),
///   tabBuilder: (context, id, details) => Row(
///     children: [
///       Expanded(child: Text(titles[id]!)),
///       details.buildClose((context, states, _) => const Text('×')),
///     ],
///   ),
/// )
/// ```
///
/// {@category Navigation & shell}
class RawTabStrip<T extends Object> extends StatefulWidget {
  /// A row of [tabs].
  const RawTabStrip({
    super.key,
    required this.tabs,
    required this.selected,
    required this.labelOf,
    required this.tabBuilder,
    this.onChanged,
    this.onClose,
    this.canClose,
    this.onReorder,
    this.canDrag,
    this.onAccept,
    this.onWillAccept,
    this.onAdd,
    this.minTabWidth = 100,
    this.maxTabWidth = 240,
    this.equalWidths = true,
    this.padding = EdgeInsets.zero,
    this.trailing,
    this.scrollButtonBuilder,
    this.controller,
    this.motion = _defaultMotion,
    this.mouseCursor,
    this.semanticLabel,
    this.semanticActionsOf,
    this.panelIdOf,
  }) : assert(minTabWidth <= maxTabWidth, 'minTabWidth is over maxTabWidth');

  /// The tabs in order, each different from the others. Use something that stays
  /// the same while the tab is open, such as the id of a document.
  final List<T> tabs;

  /// The selected tab; null for none.
  final T? selected;

  /// The name of a tab for a screen reader.
  final String Function(T tab) labelOf;

  /// Builds a tab, as wide as its place.
  final Widget Function(BuildContext context, T tab, RawTabStripDetails details)
  tabBuilder;

  /// Called with the tab the user selects, also if it is selected already; null
  /// disables the tabs. Ctrl+Tab and Ctrl+Shift+Tab select the next and the
  /// previous one.
  final ValueChanged<T>? onChanged;

  /// Called when the user closes `tab`, with its button, the middle button of the
  /// mouse, Delete, or Ctrl+W for the selected one (Command+W on a Mac). Null if
  /// none can be closed.
  ///
  /// Take it out of your list and select `next`: the tab that is selected now or,
  /// if that is the one to close, its neighbour. It is null when none is left. To
  /// keep the tab, such as after asking, do nothing.
  final void Function(T tab, T? next)? onClose;

  /// Whether a tab can be closed; null allows it for all.
  final bool Function(T tab)? canClose;

  /// Called when the user has moved a tab in the row, by dragging or with
  /// Alt+Shift and an arrow key. Remove it at `from`, then insert it at `to`.
  /// Null if they stay in their order.
  final void Function(int from, int to)? onReorder;

  /// Whether a tab can be dragged, in the row and out of it. Null allows it for all
  /// with [onReorder] or in a [RawDragArea].
  final bool Function(T tab)? canDrag;

  /// Called when something from elsewhere is put in the row, such as a tab of
  /// another one. Take [RawDrag.taken] out there and insert it at `index` here.
  /// Null takes nothing from elsewhere.
  final void Function(RawDrag<T> drag, int index)? onAccept;

  /// Whether something from elsewhere can come in, such as only a tab of the same
  /// window. Null takes each one with data of the type [T].
  final bool Function(RawDrag<T> drag)? onWillAccept;

  /// Opens a new tab, for Ctrl+T (Command+T on a Mac). Its button is yours to
  /// draw, in [trailing].
  final VoidCallback? onAdd;

  /// The least width of a tab. Where that is too wide for all, the row scrolls.
  final double minTabWidth;

  /// The greatest width of a tab.
  final double maxTabWidth;

  /// Whether the tabs share the width. After one is closed with the mouse they keep
  /// theirs until the mouse leaves the row, so that the next close button is under
  /// it. When false, each tab is as wide as what is in it.
  final bool equalWidths;

  /// The space round the tabs, inside what scrolls.
  final EdgeInsetsGeometry padding;

  /// Shown after the last tab, such as a button for a new one. It stays in sight
  /// while the tabs scroll.
  ///
  /// What is left of the width after it stays empty. Something dropped there goes
  /// after the last tab, and a press goes to what is behind, such as a title bar.
  final Widget? trailing;

  /// Draws the two buttons at the ends of the row while it scrolls; null for none.
  /// Held down, they scroll on.
  final RawTabStripScrollButtonBuilder? scrollButtonBuilder;

  /// The scroll controller, which you dispose; null creates one.
  final ScrollController? controller;

  /// How the tabs go to their places as one opens, closes or moves.
  final RawMotion motion;

  /// The cursor over a tab; a [WidgetStateMouseCursor] can differ by state. Null
  /// uses the click cursor.
  final MouseCursor? mouseCursor;

  /// The name of the row for a screen reader.
  final String? semanticLabel;

  /// More that a screen reader can do with a tab, beside closing and moving it.
  final Map<CustomSemanticsAction, VoidCallback> Function(T tab)?
  semanticActionsOf;

  /// The `identifier` of the [Semantics] round what a tab shows. It tells a screen reader
  /// that they belong together.
  final String Function(T tab)? panelIdOf;

  @override
  State<RawTabStrip<T>> createState() => _RawTabStripState<T>();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IterableProperty<T>('tabs', tabs))
      ..add(DiagnosticsProperty<T>('selected', selected))
      ..add(ObjectFlagProperty.has('labelOf', labelOf))
      ..add(ObjectFlagProperty.has('tabBuilder', tabBuilder))
      ..add(ObjectFlagProperty.has('onChanged', onChanged))
      ..add(ObjectFlagProperty.has('onClose', onClose))
      ..add(ObjectFlagProperty.has('canClose', canClose))
      ..add(ObjectFlagProperty.has('onReorder', onReorder))
      ..add(ObjectFlagProperty.has('canDrag', canDrag))
      ..add(ObjectFlagProperty.has('onAccept', onAccept))
      ..add(ObjectFlagProperty.has('onWillAccept', onWillAccept))
      ..add(ObjectFlagProperty.has('onAdd', onAdd))
      ..add(ObjectFlagProperty.has('scrollButtonBuilder', scrollButtonBuilder))
      ..add(ObjectFlagProperty.has('semanticActionsOf', semanticActionsOf))
      ..add(ObjectFlagProperty.has('panelIdOf', panelIdOf))
      ..add(DoubleProperty('minTabWidth', minTabWidth, defaultValue: 100))
      ..add(DoubleProperty('maxTabWidth', maxTabWidth, defaultValue: 240))
      ..add(
        FlagProperty(
          'equalWidths',
          value: equalWidths,
          ifFalse: 'equalWidths: false',
          defaultValue: true,
        ),
      )
      ..add(
        DiagnosticsProperty<EdgeInsetsGeometry>(
          'padding',
          padding,
          defaultValue: EdgeInsets.zero,
        ),
      )
      ..add(
        DiagnosticsProperty<ScrollController>(
          'controller',
          controller,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<RawMotion>(
          'motion',
          motion,
          defaultValue: _defaultMotion,
        ),
      )
      ..add(
        DiagnosticsProperty<MouseCursor>(
          'mouseCursor',
          mouseCursor,
          defaultValue: null,
        ),
      )
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null));
  }
}

const _defaultMotion = RawMotion.timed(
  duration: Duration(milliseconds: 200),
  curve: Curves.easeOutCubic,
);

class _RawTabStripState<T extends Object> extends State<RawTabStrip<T>>
    with SingleTickerProviderStateMixin {
  // The tabs as they were last: an app may change its list and not give a new one.
  late List<T> _before;
  final _nodes = <T, FocusNode>{};
  final _row = GlobalKey();
  ScrollController? _own;

  // 1 once every tab is in its place.
  late final AnimationController _glide = AnimationController(
    vsync: this,
    value: 1,
    upperBound: double.infinity,
  );
  // Raised as the tabs, their order or the width they keep change, and what it was
  // raised for: then they glide.
  int _order = 0;
  List<T>? _shown;
  int? _gap;

  // The width of a tab, and the one they keep until the mouse leaves the row.
  double _width = 0;
  double? _kept;
  bool _isHovered = false;

  // Whether the tabs need more than the room, as far as their own widths say.
  bool _isOver = false;
  bool _scrolls = false;
  // Whether something is left at the start and at the end.
  final _left = ValueNotifier((false, false));

  ScrollController get _scroll =>
      widget.controller ?? (_own ??= ScrollController());

  _RenderTabRow? get _tabs => switch (_row.currentContext?.findRenderObject()) {
    final _RenderTabRow row when row.hasSize => row,
    _ => null,
  };

  @override
  void initState() {
    super.initState();
    _before = [...widget.tabs];
    _StripKeys.add(this);
  }

  @override
  void didUpdateWidget(RawTabStrip<T> old) {
    super.didUpdateWidget(old);
    final before = _before, tabs = _before = [...widget.tabs];
    final gone = [
      for (final tab in before)
        if (!tabs.contains(tab)) tab,
    ];
    if (gone.isNotEmpty) {
      _closed(gone, before);
    } else if (tabs.length > before.length) {
      // The width was kept for those that were there.
      _kept = null;
    }
    if (widget.selected != old.selected || tabs.length > before.length) {
      _revealSoon();
    }
  }

  @override
  void dispose() {
    _StripKeys.remove(this);
    _hold?.cancel();
    for (final node in _nodes.values) {
      node.dispose();
    }
    _glide.dispose();
    _left.dispose();
    _own?.dispose();
    super.dispose();
  }

  FocusNode _node(T tab) => _nodes.putIfAbsent(
    tab,
    () =>
        FocusNode(debugLabel: 'RawTabStrip ${widget.labelOf(tab)}')
          ..addListener(_focusMoved),
  );

  void _focusMoved() {
    if (_nodes.values.any((node) => node.hasFocus)) _StripKeys.used(this);
  }

  // [gone] aren't among the tabs any more, which were [before].
  void _closed(List<T> gone, List<T> before) {
    if (_isHovered && widget.equalWidths && widget.tabs.isNotEmpty) {
      // The next close button comes under the mouse. Behind the last tab there is
      // none: the others fill the row up to it.
      final wasLast = gone.contains(before.last);
      _kept = wasLast
          ? math.min(
              (_width * before.length / widget.tabs.length).floorToDouble(),
              widget.maxTabWidth,
            )
          : _width;
    }
    for (final tab in gone) {
      final node = _nodes.remove(tab);
      if (node == null) continue;
      final hadFocus = node.hasPrimaryFocus;
      final at = math.min(before.indexOf(tab), widget.tabs.length - 1);
      final next = at < 0 ? null : widget.tabs[at];
      WidgetsBinding.instance.addPostFrameCallback((_) {
        node.dispose();
        if (!hadFocus || !mounted) return;
        // It may be in another row now.
        (_page?.sourceOf(tab)?.focusNode ?? _nodes[next])?.requestFocus();
      });
    }
  }

  // -- What the user does ------------------------------------------------

  bool _canClose(T tab) =>
      widget.onClose != null && (widget.canClose?.call(tab) ?? true);

  bool _canDrag(T tab, {required bool isInArea}) =>
      (widget.onReorder != null || isInArea) &&
      (widget.canDrag?.call(tab) ?? true);

  void _close(T tab) {
    final tabs = widget.tabs, at = tabs.indexOf(tab);
    if (at < 0 || !_canClose(tab)) return;
    final next = tab != widget.selected
        ? widget.selected
        : at + 1 < tabs.length
        ? tabs[at + 1]
        : at > 0
        ? tabs[at - 1]
        : null;
    widget.onClose!(tab, next);
  }

  // Goes [by] tabs on from the selected one, round the ends.
  bool _step(int by) {
    final tabs = widget.tabs, choose = widget.onChanged;
    if (choose == null || tabs.isEmpty) return false;
    final now = switch (widget.selected) {
      final selected? => tabs.indexOf(selected),
      null => -1,
    };
    if (now < 0) {
      choose(by > 0 ? tabs.first : tabs.last);
    } else if (tabs.length > 1) {
      choose(tabs[(now + by) % tabs.length]);
    }
    return true;
  }

  void _move(T tab, int by) {
    final from = widget.tabs.indexOf(tab), to = from + by;
    final reorder = widget.onReorder;
    if (reorder == null ||
        !(widget.canDrag?.call(tab) ?? true) ||
        to < 0 ||
        to >= widget.tabs.length) {
      return;
    }
    reorder(from, to);
    rawAnnounce(
      context,
      RawWidgetsLocalizations.of(context).reorderableListMovedMessage(
        widget.labelOf(tab),
        to + 1,
        widget.tabs.length,
      ),
    );
    _revealSoon(tab: tab);
  }

  // A key for the tab that has the focus.
  KeyEventResult _key(T tab, KeyEvent event) {
    if (event is KeyUpEvent || !(_nodes[tab]?.hasPrimaryFocus ?? false)) {
      return KeyEventResult.ignored;
    }
    final keys = HardwareKeyboard.instance, key = event.logicalKey;
    if (keys.isControlPressed || keys.isMetaPressed) {
      return KeyEventResult.ignored;
    }
    final isHeld = keys.isAltPressed && keys.isShiftPressed;
    // The key for it on a Mac is Backspace.
    if ((key == LogicalKeyboardKey.delete ||
            key == LogicalKeyboardKey.backspace) &&
        !keys.isAltPressed &&
        !keys.isShiftPressed &&
        _canClose(tab)) {
      if (event is KeyDownEvent) _close(tab);
      return KeyEventResult.handled;
    }
    if (isHeld &&
        widget.onReorder != null &&
        (key == LogicalKeyboardKey.arrowLeft ||
            key == LogicalKeyboardKey.arrowRight)) {
      final isOn =
          (key == LogicalKeyboardKey.arrowRight) ==
          (Directionality.of(context) == TextDirection.ltr);
      _move(tab, isOn ? 1 : -1);
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  // -- Scrolling ---------------------------------------------------------

  void _revealSoon({T? tab, bool jump = false}) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final to = tab ?? widget.selected;
      if (to != null) _reveal(to, jump: jump);
    });
  }

  // Scrolls the least way that shows all of [tab]. Without buttons to scroll with, a
  // little of the next one shows too, so that people see that there are more.
  void _reveal(T tab, {bool jump = false}) {
    final at = _shown?.indexOf(tab) ?? -1, rect = _tabs?.placeOf(at);
    if (rect == null || !_scroll.hasClients) return;
    final spare = _scroll.position.viewportDimension - rect.width;
    final more = widget.scrollButtonBuilder == null
        ? (spare / 2).clamp(0.0, 24.0)
        : 0.0;
    _scrollTo(rect.start - more, rect.start + rect.width + more, jump: jump);
  }

  // Shows what is from [start] to [end], both from the start of the first tab.
  void _scrollTo(double start, double end, {bool jump = false}) {
    final position = _scroll.position;
    final space = widget.padding.resolve(Directionality.of(context));
    final before = Directionality.of(context) == TextDirection.ltr
        ? space.left
        : space.right;
    final after = space.horizontal - before;
    final least = end + before + after - position.viewportDimension;
    final to = position.pixels
        .clamp(math.min(least, start), start)
        .clamp(position.minScrollExtent, position.maxScrollExtent)
        .toDouble();
    if ((to - position.pixels).abs() < .5) return;
    _go(to, jump: jump);
  }

  void _go(double to, {bool jump = false, Curve curve = Curves.easeOutCubic}) {
    final position = _scroll.position;
    position.moveTo(
      to.clamp(position.minScrollExtent, position.maxScrollExtent),
      duration: jump || rawReduceMotionOf(context)
          ? null
          : Duration(milliseconds: curve == Curves.linear ? 100 : 200),
      curve: curve,
    );
  }

  // A button at an end: each step goes half the least tab on.
  Timer? _hold;
  double? _goal;

  void _heldButton(bool toStart, Set<WidgetState> states) {
    if (!states.contains(WidgetState.pressed)) {
      _hold?.cancel();
      _hold = _goal = null;
      return;
    }
    if (_hold != null || !_scroll.hasClients) return;
    void step([Timer? _]) {
      final position = _scroll.position;
      final to = (_goal ?? position.pixels) + (toStart ? -50 : 50);
      _goal = to.clamp(position.minScrollExtent, position.maxScrollExtent);
      _go(_goal!, curve: Curves.linear);
    }

    step();
    _hold = Timer.periodic(const Duration(milliseconds: 100), step);
  }

  // A wheel goes up and down, and the row has only the other way to go.
  void _wheel(PointerSignalEvent event) {
    if (event is! PointerScrollEvent || !_scroll.hasClients) return;
    final Offset(:dx, :dy) = event.scrollDelta;
    final position = _scroll.position;
    if (dx != 0 ||
        dy == 0 ||
        event.kind != PointerDeviceKind.mouse ||
        (dy < 0
            ? position.pixels <= position.minScrollExtent
            : position.pixels >= position.maxScrollExtent)) {
      return;
    }
    GestureBinding.instance.pointerSignalResolver.register(event, (event) {
      position.pointerScroll(dy);
      (event as PointerScrollEvent).respond(allowPlatformDefault: false);
    });
  }

  bool _measured(ScrollMetricsNotification notification) {
    final metrics = notification.metrics;
    _look(metrics);
    if (!widget.equalWidths && metrics.axis == Axis.horizontal) {
      final isOver = (_tabs?.total ?? 0) > _room + .5;
      if (isOver != _isOver) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (!mounted) return;
          setState(() => _isOver = isOver);
          _revealSoon(jump: true);
        });
      }
    }
    return false;
  }

  bool _look(ScrollMetrics metrics) {
    _left.value = (
      metrics.pixels > metrics.minScrollExtent + .5,
      metrics.pixels < metrics.maxScrollExtent - .5,
    );
    return false;
  }

  // -- Moving ------------------------------------------------------------

  bool _isOwn(RawDrag<T> drag) => widget.tabs.contains(drag.taken);

  // Where a thing would stand whose start is at [start], among the other tabs.
  int _nearest(List<double> others, double start) {
    var at = 0.0, nearest = 0, least = start.abs();
    for (final (i, width) in others.indexed) {
      at += width;
      final away = (start - at).abs();
      if (away < least) {
        least = away;
        nearest = i + 1;
      }
    }
    return nearest;
  }

  int? _placeAt(RawDrag<T> drag, Offset at) {
    final row = _tabs;
    if (row == null) return null;
    final from = at - (_isOwn(drag) ? drag.grab : Offset.zero);
    final start = Directionality.of(context) == TextDirection.ltr
        ? from.dx
        : row.size.width - from.dx;
    return _nearest([
      for (final (i, tab) in (_shown ?? widget.tabs).indexed)
        if (tab != drag.taken) row.placeOf(i)!.width,
    ], start);
  }

  int? _nextPlace(RawDrag<T> drag, int? from, AxisDirection way) {
    final own = widget.tabs.indexOf(drag.taken), isOwn = own >= 0;
    final last = widget.tabs.length - (isOwn ? 1 : 0);
    final isLtr = Directionality.of(context) == TextDirection.ltr;
    final by = switch (way) {
      AxisDirection.right => isLtr ? 1 : -1,
      AxisDirection.left => isLtr ? -1 : 1,
      _ => 0,
    };
    if (from == null && !isOwn) return by > 0 ? 0 : last;
    if (by == 0) return null;
    final to = (from ?? own) + by;
    return to < 0 || to > last ? null : to;
  }

  Rect? _rectOf(int place) {
    final row = _tabs, rect = row?.placeOf(place);
    if (row == null || rect == null) return null;
    final left = Directionality.of(context) == TextDirection.ltr
        ? rect.start
        : row.size.width - rect.start - rect.width;
    return Rect.fromLTWH(left, 0, rect.width, row.size.height);
  }

  void _put(RawDrag<T> drag, int place) {
    final from = widget.tabs.indexOf(drag.taken);
    if (from < 0) {
      widget.onAccept?.call(drag, place);
    } else if (from != place) {
      widget.onReorder?.call(from, place);
    }
  }

  // -- Building ----------------------------------------------------------

  double _room = double.infinity;
  // The area round the row; null if it has its own.
  DragPage? _page;
  final _dropped = GlobalKey();
  late final _rest = DragSpotRoom(_dropped);

  @override
  Widget build(BuildContext context) {
    _page = DragPageScope.maybeOf(context);
    final isInArea = _page != null;
    final strip = MetaData(
      metaData: _rest,
      behavior: HitTestBehavior.translucent,
      child: Align(
        alignment: AlignmentDirectional.bottomStart,
        heightFactor: 1,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Flexible(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  _room = constraints.maxWidth;
                  return _strip(context, isInArea: isInArea);
                },
              ),
            ),
            ?widget.trailing,
          ],
        ),
      ),
    );
    return isInArea ? strip : RawDragArea(child: strip);
  }

  Widget _strip(BuildContext context, {required bool isInArea}) {
    final tabs = widget.tabs, buttons = widget.scrollButtonBuilder;
    final space = widget.padding.horizontal;
    final wasScrolling = _scrolls;
    _scrolls = widget.equalWidths
        ? tabs.length * (_kept ?? widget.minTabWidth) + space > _room
        : _isOver;
    if (_scrolls && !wasScrolling) _revealSoon(jump: true);
    Widget row = NotificationListener<ScrollMetricsNotification>(
      onNotification: _measured,
      child: NotificationListener<ScrollUpdateNotification>(
        onNotification: (notification) => _look(notification.metrics),
        child: ScrollConfiguration(
          behavior: ScrollConfiguration.of(context).copyWith(scrollbars: false),
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            controller: _scroll,
            padding: widget.padding,
            child: _places(isInArea: isInArea),
          ),
        ),
      ),
    );
    row = Listener(onPointerSignal: _wheel, child: row);
    return MouseRegion(
      onEnter: (_) => _isHovered = true,
      onExit: (_) {
        _isHovered = false;
        if (_kept != null) setState(() => _kept = null);
      },
      child: Listener(
        behavior: HitTestBehavior.translucent,
        onPointerDown: (_) => _StripKeys.used(this),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            if (_scrolls && buttons != null) _button(buttons, toStart: true),
            Flexible(key: const ValueKey('tabs'), child: row),
            if (_scrolls && buttons != null) _button(buttons, toStart: false),
          ],
        ),
      ),
    );
  }

  Widget _button(
    RawTabStripScrollButtonBuilder build, {
    required bool toStart,
  }) => ExcludeSemantics(
    // A screen reader scrolls by going on to the next tab.
    key: ValueKey(toStart),
    child: ExcludeFocus(
      child: ValueListenableBuilder(
        valueListenable: _left,
        builder: (context, left, _) => RawButton(
          enableFeedback: false,
          onPressed: (toStart ? left.$1 : left.$2) ? () {} : null,
          onStatesChanged: (states) => _heldButton(toStart, states),
          builder: (context, states, _) => build(context, toStart, states),
        ),
      ),
    ),
  );

  Widget _places({required bool isInArea}) => RawDragPlaces<T, int>(
    key: _dropped,
    label: widget.semanticLabel ?? '',
    placeAt: _placeAt,
    nextPlace: _nextPlace,
    rectOf: _rectOf,
    placeLabel: (place) => RawWidgetsLocalizations.of(context).tabLabel(
      tabIndex: place + 1,
      tabCount: math.max(widget.tabs.length, place + 1),
    ),
    onWillAccept: (drag) => _isOwn(drag)
        ? widget.onReorder != null
        : widget.onAccept != null && (widget.onWillAccept?.call(drag) ?? true),
    onAccept: _put,
    builder: (context, drag, place) {
      final isOwn = drag != null && _isOwn(drag);
      final tabs = [...widget.tabs];
      if (isOwn && place != null) {
        tabs
          ..remove(drag.taken)
          ..insert(place, drag.taken);
      }
      return _line(
        context,
        tabs,
        gap: drag != null && !isOwn ? place : null,
        isInArea: isInArea,
      );
    },
  );

  Widget _line(
    BuildContext context,
    List<T> tabs, {
    required int? gap,
    required bool isInArea,
  }) {
    final count = tabs.length + (gap == null ? 0 : 1);
    final kept = _kept;
    _width =
        kept ??
        (_room.isFinite && count > 0
                ? (_room - widget.padding.horizontal) / count
                : widget.maxTabWidth)
            .clamp(widget.minTabWidth, widget.maxTabWidth)
            .floorToDouble();
    _glideIfMoved(tabs, gap, kept);
    final selected = widget.selected;
    return TabBarSemantics(
      label: widget.semanticLabel,
      textDirection: Directionality.of(context),
      child: RawRovingFocusGroup(
        orientation: Axis.horizontal,
        child: _TabRow(
          key: _row,
          width: widget.equalWidths ? _width : null,
          least: widget.minTabWidth,
          most: widget.maxTabWidth,
          gap: gap,
          front: selected == null ? -1 : tabs.indexOf(selected),
          order: _order,
          growsAtOnce: _scrolls,
          glide: _glide,
          textDirection: Directionality.of(context),
          children: [
            for (final (i, tab) in tabs.indexed)
              _StripTab<T>(
                key: ValueKey(tab),
                strip: this,
                tab: tab,
                index: i,
                canDrag: _canDrag(tab, isInArea: isInArea),
              ),
          ],
        ),
      ),
    );
  }

  double? _keptBefore;

  void _glideIfMoved(List<T> tabs, int? gap, double? kept) {
    final before = _shown;
    final isSame =
        listEquals(before, tabs) && gap == _gap && kept == _keptBefore;
    _shown = tabs;
    _gap = gap;
    _keptBefore = kept;
    if (isSame || before == null) return;
    _order++;
    _glide
      ..stop()
      ..value = 0;
    widget.motion.drive(
      _glide,
      1,
      mode: RawMotionScope.of(context) == RawMotionMode.full
          ? RawMotionMode.full
          : RawMotionMode.off,
    );
  }
}

// One tab: what is dragged, pressed and closed.
class _StripTab<T extends Object> extends StatefulWidget {
  const _StripTab({
    super.key,
    required this.strip,
    required this.tab,
    required this.index,
    required this.canDrag,
  });

  final _RawTabStripState<T> strip;
  final T tab;
  final int index;
  final bool canDrag;

  @override
  State<_StripTab<T>> createState() => _StripTabState<T>();
}

class _StripTabState<T extends Object> extends State<_StripTab<T>> {
  // Whether the pointer that goes down now is on the close button, and whether
  // the last one was: then the tab isn't pressed.
  bool _isOnClose = false, _wasOnClose = false;
  // The pointer whose middle button is down.
  int? _middle;
  // What goes along with the pointer, as drawn last.
  Widget? _carried;

  _RawTabStripState<T> get _strip => widget.strip;
  RawTabStrip<T> get _row => _strip.widget;

  void _down(PointerDownEvent event) {
    _wasOnClose = _isOnClose;
    _isOnClose = false;
    _middle = event.buttons == kMiddleMouseButton ? event.pointer : null;
  }

  void _up(PointerUpEvent event) {
    if (event.pointer != _middle) return;
    _middle = null;
    final box = context.findRenderObject();
    if (box is RenderBox &&
        box.size.contains(box.globalToLocal(event.position))) {
      _strip._close(widget.tab);
    }
  }

  Widget _closeButton(RawButtonBuilder builder, Widget? child) => Listener(
    // Before the tab hears of it.
    onPointerDown: (_) => _isOnClose = _wasOnClose = true,
    child: ExcludeFocus(
      child: RawButton(
        excludeSemantics: true,
        onPressed: () => _strip._close(widget.tab),
        builder: builder,
        child: child,
      ),
    ),
  );

  Widget _face(BuildContext context, Set<WidgetState> states) {
    final isFeedback = DraggedTab.maybeOf(context) == null;
    final tab = widget.tab, count = _row.tabs.length;
    if (isFeedback && !_row.tabs.contains(tab)) {
      // It still glides to its place in another row, and the app knows it as a
      // tab of that one.
      return _carried ?? const SizedBox.shrink();
    }
    final details = RawTabStripDetails._(
      states: {
        // The press is for the button in it.
        ...states.difference({if (_wasOnClose) WidgetState.pressed}),
        if (tab == _row.selected) WidgetState.selected,
      },
      index: widget.index,
      count: count,
      isFeedback: isFeedback,
      canClose: _strip._canClose(tab),
      close: isFeedback
          ? (builder, child) =>
                Builder(builder: (context) => builder(context, const {}, child))
          : _closeButton,
    );
    final words = RawWidgetsLocalizations.of(context);
    final face = _row.tabBuilder(context, tab, details);
    if (isFeedback) return _carried = face;
    return Semantics(
      label:
          '${_row.labelOf(tab)}\n'
          '${words.tabLabel(tabIndex: widget.index + 1, tabCount: count)}',
      controlsNodes: switch (_row.panelIdOf) {
        final idOf? => {idOf(tab)},
        null => null,
      },
      child: ExcludeSemantics(child: face),
    );
  }

  @override
  Widget build(BuildContext context) {
    final tab = widget.tab, choose = _row.onChanged;
    final node = _strip._node(tab), selected = tab == _row.selected;
    return Focus(
      canRequestFocus: false,
      skipTraversal: true,
      includeSemantics: false,
      onKeyEvent: (_, event) => _strip._key(tab, event),
      child: RawRovingFocusItem(
        focusNode: node,
        enabled: choose != null,
        selected: selected,
        order: widget.index,
        onMovedTo: () => _strip._reveal(tab),
        child: DraggedTab(
          selected: selected,
          enabled: choose != null,
          canMove: widget.canDrag,
          startsDrag: (_) => !_isOnClose,
          mouseCursor: _row.mouseCursor,
          actions: {
            if (_strip._canClose(tab))
              CustomSemanticsAction(
                label: RawWidgetsLocalizations.of(context).closeButtonLabel,
              ): () =>
                  _strip._close(tab),
            ...?_row.semanticActionsOf?.call(tab),
          },
          child: Listener(
            onPointerDown: _down,
            onPointerUp: _up,
            child: RawDraggable<T>(
              data: tab,
              label: _row.labelOf(tab),
              focusNode: node,
              onPressed: choose == null ? null : () => choose(tab),
              builder: _face,
            ),
          ),
        ),
      ),
    );
  }
}

// -- Where the tabs are ----------------------------------------------------

class _TabRow extends MultiChildRenderObjectWidget {
  const _TabRow({
    super.key,
    required this.width,
    required this.least,
    required this.most,
    required this.gap,
    required this.front,
    required this.order,
    required this.growsAtOnce,
    required this.glide,
    required this.textDirection,
    required super.children,
  });

  // The width of each tab; null for their own, from [least] to [most].
  final double? width;
  final double least, most;
  // Before which tab there is room for one from elsewhere.
  final int? gap;
  // The tab drawn over the others, or -1.
  final int front;
  // Raised where the tabs glide from where they are drawn now.
  final int order;
  final bool growsAtOnce;
  final Animation<double> glide;
  final TextDirection textDirection;

  @override
  _RenderTabRow createRenderObject(BuildContext context) => _RenderTabRow(this);

  @override
  void updateRenderObject(BuildContext context, _RenderTabRow renderObject) =>
      renderObject.widget = this;
}

// A place in the row, from its start.
typedef _Place = ({double start, double width});

class _TabParentData extends ContainerBoxParentData<RenderBox> {
  // Where the tab belongs, where it came from, and where it is drawn.
  _Place? place, from, drawn;
  // It has just opened: it is as wide as it will be, and its room grows.
  bool isNew = false;
}

class _RenderTabRow extends RenderBox
    with
        ContainerRenderObjectMixin<RenderBox, _TabParentData>,
        RenderBoxContainerDefaultsMixin<RenderBox, _TabParentData> {
  _RenderTabRow(this._widget) : _order = _widget.order;

  _TabRow _widget;
  set widget(_TabRow value) {
    if (attached && value.glide != _widget.glide) {
      _widget.glide.removeListener(markNeedsLayout);
      value.glide.addListener(markNeedsLayout);
    }
    _widget = value;
    markNeedsLayout();
  }

  int _order;
  // The width of all tabs in their places, before the last change, and as drawn.
  double total = 0;
  double _fromTotal = 0, _drawnTotal = 0;
  List<_Place> _places = const [];
  _Place? _gap;

  _Place? placeOf(int i) => i >= 0 && i < _places.length
      ? _places[i]
      // Behind the last one.
      : i == _places.length
      ? _gap
      : null;

  @override
  void setupParentData(RenderBox child) {
    if (child.parentData is! _TabParentData) {
      child.parentData = _TabParentData();
    }
  }

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    _widget.glide.addListener(markNeedsLayout);
  }

  @override
  void detach() {
    _widget.glide.removeListener(markNeedsLayout);
    super.detach();
  }

  List<RenderBox> get _tabs => getChildrenAsList();

  double _widthOf(RenderBox tab) =>
      _widget.width ??
      tab
          .getMaxIntrinsicWidth(double.infinity)
          .clamp(_widget.least, _widget.most)
          .ceilToDouble();

  double get _gapWidth => _widget.width ?? _widget.least;

  @override
  double computeMinIntrinsicWidth(double height) =>
      computeMaxIntrinsicWidth(height);

  @override
  double computeMaxIntrinsicWidth(double height) =>
      _tabs.fold(0, (sum, tab) => sum + _widthOf(tab));

  double _tallest(double Function(RenderBox tab) heightOf) =>
      _tabs.fold(0, (most, tab) => math.max(most, heightOf(tab)));

  @override
  double computeMinIntrinsicHeight(double width) =>
      _tallest((tab) => tab.getMinIntrinsicHeight(_widthOf(tab)));

  @override
  double computeMaxIntrinsicHeight(double width) =>
      _tallest((tab) => tab.getMaxIntrinsicHeight(_widthOf(tab)));

  BoxConstraints _inner(BoxConstraints constraints, double width) =>
      BoxConstraints(
        minWidth: width,
        maxWidth: width,
        minHeight: constraints.minHeight,
        maxHeight: constraints.maxHeight,
      );

  @override
  Size computeDryLayout(BoxConstraints constraints) {
    final widths = [for (final tab in _tabs) _widthOf(tab)];
    final height = _tallest(
      (tab) => tab.getDryLayout(_inner(constraints, _widthOf(tab))).height,
    );
    return constraints.constrain(
      Size(
        widths.fold(_widget.gap == null ? 0.0 : _gapWidth, (a, b) => a + b),
        height,
      ),
    );
  }

  static _Place _between(_Place a, _Place b, double t) => (
    start: a.start + (b.start - a.start) * t,
    width: math.max(0, a.width + (b.width - a.width) * t),
  );

  @override
  void performLayout() {
    final tabs = _tabs;
    final isChanged = _order != _widget.order;
    _order = _widget.order;
    if (isChanged) _fromTotal = _drawnTotal;
    // Where each belongs.
    _gap = null;
    var at = 0.0;
    final places = <_Place>[];
    for (final (i, tab) in tabs.indexed) {
      if (i == _widget.gap) {
        _gap = (start: at, width: _gapWidth);
        at += _gapWidth;
      }
      final place = (start: at, width: _widthOf(tab));
      places.add(place);
      at += place.width;
    }
    if (_widget.gap == tabs.length) {
      _gap = (start: at, width: _gapWidth);
      at += _gapWidth;
    }
    _places = places;
    total = at;
    final t = _widget.glide.value;
    var height = 0.0, before = (start: 0.0, width: 0.0);
    for (final (i, tab) in tabs.indexed) {
      final data = tab.parentData! as _TabParentData;
      data.place = places[i];
      if (data.drawn == null) {
        data
          ..isNew = true
          ..from = (start: before.start + before.width, width: 0);
      } else if (isChanged) {
        data
          ..isNew = false
          ..from = data.drawn;
      }
      if (t == 1) data.isNew = false;
      before = data.from!;
      final drawn = data.drawn = t == 1
          ? places[i]
          : _between(data.from!, places[i], t);
      tab.layout(
        _inner(constraints, data.isNew ? places[i].width : drawn.width),
        parentUsesSize: true,
      );
      height = math.max(height, tab.size.height);
    }
    _drawnTotal = t == 1 || (_widget.growsAtOnce && total > _fromTotal)
        ? total
        : math.max(0, _fromTotal + (total - _fromTotal) * t);
    size = constraints.constrain(Size(_drawnTotal, height));
    for (final tab in tabs) {
      final data = tab.parentData! as _TabParentData, drawn = data.drawn!;
      data.offset = Offset(
        _widget.textDirection == TextDirection.ltr
            ? drawn.start
            : size.width - drawn.start - tab.size.width,
        0,
      );
    }
  }

  // The tabs in the order they are drawn in, the front one last.
  Iterable<RenderBox> get _drawnOrder sync* {
    final tabs = _tabs, front = _widget.front;
    for (final (i, tab) in tabs.indexed) {
      if (i != front) yield tab;
    }
    if (front >= 0 && front < tabs.length) yield tabs[front];
  }

  Rect? _clipOf(RenderBox tab) {
    final data = tab.parentData! as _TabParentData;
    if (!data.isNew) return null;
    final width = data.drawn!.width;
    return _widget.textDirection == TextDirection.ltr
        ? Rect.fromLTWH(0, 0, width, tab.size.height)
        : Rect.fromLTWH(tab.size.width - width, 0, width, tab.size.height);
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    for (final tab in _drawnOrder) {
      final at = offset + (tab.parentData! as _TabParentData).offset;
      if (_clipOf(tab) case final clip?) {
        context.pushClipRect(
          needsCompositing,
          at,
          clip,
          (context, offset) => context.paintChild(tab, offset),
        );
      } else {
        context.paintChild(tab, at);
      }
    }
  }

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) {
    for (final tab in _drawnOrder.toList().reversed) {
      final isHit = result.addWithPaintOffset(
        offset: (tab.parentData! as _TabParentData).offset,
        position: position,
        hitTest: (result, position) =>
            (_clipOf(tab)?.contains(position) ?? true) &&
            tab.hitTest(result, position: position),
      );
      if (isHit) return true;
    }
    return false;
  }
}

// -- The keys that work from anywhere on the page ------------------------------

abstract final class _StripKeys {
  // The one used last is at the end.
  static final List<_RawTabStripState> _strips = [];

  static void add(_RawTabStripState strip) {
    if (_strips.isEmpty) FocusManager.instance.addLateKeyEventHandler(_key);
    _strips.insert(0, strip);
  }

  static void remove(_RawTabStripState strip) {
    _strips.remove(strip);
    if (_strips.isEmpty) FocusManager.instance.removeLateKeyEventHandler(_key);
  }

  static void used(_RawTabStripState strip) {
    if (!identical(_strips.last, strip)) {
      _strips
        ..remove(strip)
        ..add(strip);
    }
  }

  // The one that shares the nearest widget with what has the focus, and of those
  // the one used last.
  static _RawTabStripState? get _nearest {
    final focused = FocusManager.instance.primaryFocus?.context;
    final around = <Element, int>{};
    final homes = <Object, int>{};
    if (focused is Element) {
      var depth = 0;
      around[focused] = 0;
      focused.visitAncestorElements((element) {
        around[element] = ++depth;
        if (element.widget case StripHome(:final home)) {
          homes.putIfAbsent(home, () => depth);
        }
        return true;
      });
    }
    _RawTabStripState? nearest;
    var least = double.maxFinite;
    for (final strip in _strips.reversed) {
      if (!strip.mounted ||
          !TickerMode.getValuesNotifier(strip.context).value.enabled ||
          !isInFront(strip.context)) {
        continue;
      }
      var away = double.maxFinite;
      strip.context.visitAncestorElements((element) {
        final depth = switch (element.widget) {
          StripHome(:final home) => homes[home] ?? around[element],
          _ => around[element],
        };
        if (depth != null) away = depth.toDouble();
        return depth == null;
      });
      if (nearest == null || away < least) {
        nearest = strip;
        least = away;
      }
    }
    return nearest;
  }

  static KeyEventResult _key(KeyEvent event) {
    if (event is KeyUpEvent) return KeyEventResult.ignored;
    final keys = HardwareKeyboard.instance, key = event.logicalKey;
    final control = keys.isControlPressed, command = keys.isMetaPressed;
    if (keys.isAltPressed || control == command) return KeyEventResult.ignored;
    final isApple = switch (defaultTargetPlatform) {
      TargetPlatform.iOS || TargetPlatform.macOS => true,
      _ => false,
    };
    final shift = keys.isShiftPressed;
    if (control && key == LogicalKeyboardKey.tab) {
      return _did(_nearest?._step(shift ? -1 : 1));
    }
    if (shift || control == isApple) return KeyEventResult.ignored;
    if (key == LogicalKeyboardKey.keyW ||
        key == LogicalKeyboardKey.f4 && control) {
      final strip = _nearest, selected = strip?.widget.selected;
      if (strip == null || selected == null || !strip._canClose(selected)) {
        return KeyEventResult.ignored;
      }
      // Held on, it doesn't close them all.
      if (event is KeyDownEvent) strip._close(selected);
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.keyT) {
      final add = _nearest?.widget.onAdd;
      if (add == null) return KeyEventResult.ignored;
      if (event is KeyDownEvent) add();
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  static KeyEventResult _did(bool? done) =>
      done ?? false ? KeyEventResult.handled : KeyEventResult.ignored;
}
