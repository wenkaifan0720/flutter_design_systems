/// Panels that people arrange: in groups with tabs, side by side.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import 'dock_layout.dart';
import 'internal/divider_grip.dart';
import 'internal/dock_frame.dart';
import 'internal/key_owner.dart';
import 'internal/panes.dart';
import 'internal/tab_bar_semantics.dart';
import 'localizations.dart';
import 'pressable.dart';
import 'roving_focus.dart';
import 'split_view.dart' show RawDividerBuilder;

/// A panel of a [RawDockView].
///
/// Behind another tab it keeps its state, but isn't laid out, and its animations
/// stand still. `TickerMode.valuesOf(context).enabled` is false in it then, so one
/// with something large, such as a video, can let go of it. One that was never
/// shown isn't built.
///
/// {@category Layout}
@immutable
class RawDockPanel {
  /// A panel called [label].
  const RawDockPanel({
    required this.label,
    this.icon,
    this.closable = false,
    this.minWidth = 160,
    this.minHeight = 96,
    required this.builder,
  }) : assert(minWidth >= 0 && minHeight >= 0);

  /// The name on its tab and for a screen reader.
  final String label;

  /// The icon for its tab.
  final Widget? icon;

  /// Whether people can close it.
  final bool closable;

  /// The smallest size it has while there is room for that.
  final double minWidth, minHeight;

  /// Builds the content, which fills the panel. What it reads from the widgets
  /// above it is from those round the [RawDockView], not from its group.
  final WidgetBuilder builder;
}

/// How a [RawDockTabBuilder] draws a tab.
///
/// {@category Layout}
@immutable
class RawDockTabDetails {
  /// The details of a tab.
  const RawDockTabDetails({
    required this.states,
    required this.axis,
    this.onClose,
  });

  /// The states: selected, hovered, pressed, focused.
  final Set<WidgetState> states;

  /// The direction of the tabs. [Axis.vertical] is a group at a side that is
  /// closed, which has only a strip with its tabs.
  final Axis axis;

  /// Closes the panel, for a button on the tab; null if it can't be closed. Keys
  /// and a screen reader do without that button.
  final VoidCallback? onClose;
}

/// Builds the tab of [panel].
///
/// {@category Layout}
typedef RawDockTabBuilder = Widget Function(
  BuildContext context,
  RawDockPanel panel,
  RawDockTabDetails details,
);

/// Builds what is round the [tabs] of [group]: a background, or a button behind
/// them. In a closed group at a side they are along [Axis.vertical].
///
/// {@category Layout}
typedef RawDockBarBuilder = Widget Function(
  BuildContext context,
  RawDockGroup group,
  Axis axis,
  Widget tabs,
);

/// Panels side by side, in groups with tabs, whose sizes people change and which
/// they close to their tabs, as in an editor.
///
/// The [layout] says where each panel is. A panel keeps its state wherever it
/// goes: what is typed, how far it is scrolled, a video that plays.
///
/// Dividers move by a drag and by the arrow keys. A press on the selected tab
/// closes a group with an extent to its tabs, as Enter on the divider does. F6
/// goes from group to group. If the window is too narrow for the smallest sizes,
/// all panels are tabs of one group, and the [layout] stays as it is.
///
/// ```dart
/// RawDockView(
///   layout: layout,
///   onChanged: (next) => setState(() => layout = next),
///   panelOf: (id) => RawDockPanel(
///     label: id,
///     closable: true,
///     builder: (context) => Center(child: Text(id)),
///   ),
///   tabBuilder: (context, panel, details) => Text(panel.label),
///   dividerBuilder: (context, states, axis) =>
///       const ColoredBox(color: Color(0xFFDDDDDD)),
/// )
/// ```
///
/// {@category Layout}
class RawDockView extends StatefulWidget {
  /// The panels as [layout] has them.
  const RawDockView({
    super.key,
    required this.layout,
    required this.onChanged,
    required this.panelOf,
    required this.tabBuilder,
    required this.dividerBuilder,
    this.barBuilder,
    this.emptyBuilder,
    this.dividerThickness = 1,
    this.hitExtent = 12,
    this.step = 0.02,
  }) : assert(dividerThickness >= 0 && hitExtent >= 0),
       assert(step > 0);

  /// Where the panels are.
  final RawDockLayout layout;

  /// Called with the next layout when people select, close or resize something,
  /// once at the end of a drag. Null disables all of it.
  ///
  /// To ask something before a panel closes, such as whether to save it, compare
  /// the [RawDockLayout.panels] of both, and use the new one after the answer.
  final ValueChanged<RawDockLayout>? onChanged;

  /// Gives the panel for an id in [layout]. Null is one that is gone: it isn't
  /// shown, and keeps its place in [layout].
  final RawDockPanel? Function(String id) panelOf;

  /// Builds a tab.
  final RawDockTabBuilder tabBuilder;

  /// Builds a divider, which is [dividerThickness] thick and as long as the
  /// areas beside it.
  final RawDividerBuilder dividerBuilder;

  /// Builds the bar round the tabs of a group; null is the tabs alone.
  final RawDockBarBuilder? barBuilder;

  /// Fills a group that has an id and no panel; null leaves it empty.
  final Widget Function(BuildContext context, RawDockGroup group)? emptyBuilder;

  /// The thickness of the dividers.
  final double dividerThickness;

  /// The thickness of the area where a divider can be grabbed.
  final double hitExtent;

  /// How much an arrow key moves a divider, as a share of the areas beside it.
  final double step;

  @override
  State<RawDockView> createState() => _RawDockViewState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<RawDockLayout>('layout', layout))
      ..add(
        ObjectFlagProperty<ValueChanged<RawDockLayout>>.has(
          'onChanged',
          onChanged,
        ),
      )
      ..add(
        ObjectFlagProperty<RawDockPanel? Function(String id)>.has(
          'panelOf',
          panelOf,
        ),
      )
      ..add(ObjectFlagProperty<RawDockTabBuilder>.has('tabBuilder', tabBuilder))
      ..add(
        ObjectFlagProperty<RawDividerBuilder>.has(
          'dividerBuilder',
          dividerBuilder,
        ),
      )
      ..add(ObjectFlagProperty<RawDockBarBuilder>.has('barBuilder', barBuilder))
      ..add(
        ObjectFlagProperty<
          Widget Function(BuildContext context, RawDockGroup group)
        >.has('emptyBuilder', emptyBuilder),
      )
      ..add(
        DoubleProperty('dividerThickness', dividerThickness, defaultValue: 1),
      )
      ..add(DoubleProperty('hitExtent', hitExtent, defaultValue: 12))
      ..add(DoubleProperty('step', step, defaultValue: 0.02));
  }
}

// What stays of a group while its panels change: its key, and the node that holds
// the focus nodes of its tabs and its panels.
class _Place {
  final Key key = UniqueKey();
  final FocusNode hub = FocusNode(
    debugLabel: 'RawDockGroup',
    canRequestFocus: false,
    skipTraversal: true,
  );
}

class _RawDockViewState extends State<RawDockView> {
  // As it is shown: while a divider is dragged it is ahead of the widget's.
  late final ValueNotifier<RawDockLayout> _shown = ValueNotifier(widget.layout);
  final ValueNotifier<DockPlan> _plan = ValueNotifier(DockPlan.empty);
  // The panel with the focus.
  final ValueNotifier<String?> _focused = ValueNotifier(null);
  final ValueNotifier<Axis?> _resizing = ValueNotifier(null);

  Map<String, RawDockPanel> _panels = const {};
  Map<String, Size> _least = const {};
  // The ids in the order in which they came, which a move doesn't change.
  List<String> _order = const [];
  Map<_Place, RawDockGroup> _places = {};

  bool _isNarrow = false;
  // The one in front in a narrow window, if it isn't the layout's: the one with
  // the focus as the window became narrow.
  String? _front;

  // The room there has to be to spare before a narrow window counts as wide
  // again, so that it doesn't change to and fro at the limit.
  static const double _slack = 24;

  @override
  void initState() {
    super.initState();
    _readPanels();
  }

  @override
  void didUpdateWidget(RawDockView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.layout.front != oldWidget.layout.front) _front = null;
    _readPanels();
  }

  @override
  void dispose() {
    _shown.dispose();
    _plan.dispose();
    _focused.dispose();
    _resizing.dispose();
    for (final place in _places.keys) {
      place.hub.dispose();
    }
    super.dispose();
  }

  void _readPanels() {
    _panels = {for (final id in widget.layout.panels) id: ?widget.panelOf(id)};
    _least = {
      for (final MapEntry(key: id, value: panel) in _panels.entries)
        id: Size(panel.minWidth, panel.minHeight),
    };
    _order = [
      ..._order.where(_panels.containsKey),
      ..._panels.keys.where((id) => !_order.contains(id)),
    ];
  }

  void _change(RawDockLayout next) {
    if (next != widget.layout) widget.onChanged?.call(next);
  }

  // The layout, or in a narrow window all panels in one group.
  RawDockLayout _arranged() {
    if (!_isNarrow) return widget.layout;
    final front = [
      _front,
      widget.layout.front,
      for (final (group, _) in widget.layout.root.groups())
        if (group.expanded) dockShown(group, _least),
    ].where(_panels.containsKey).firstOrNull;
    return RawDockLayout(
      RawDockGroup([
        for (final id in widget.layout.panels)
          if (_panels.containsKey(id)) id,
      ], selected: front),
    );
  }

  bool _isTooNarrow(double width) {
    final root = widget.layout.root;
    final seen = root.groups().where((group) => group.$1.isSeen(_least));
    if (seen.length < 2) return false;
    final least = root.leastWidth(_least, gap: widget.dividerThickness);
    return width < least + (_isNarrow ? _slack : 0);
  }

  // Finds the place that each of [groups] had before.
  List<_Place> _placed(List<RawDockGroup> groups) {
    final free = {..._places};
    final places = [
      for (final group in groups)
        free.entries
                .where(
                  (old) => group.id != null
                      ? old.value.id == group.id
                      : old.value.id == null &&
                            old.value.panels.any(group.panels.contains),
                )
                .map((old) => old.key)
                .take(1)
                .map((place) {
                  free.remove(place);
                  return place;
                })
                .firstOrNull ??
            _Place(),
    ];
    _places = {for (final (i, place) in places.indexed) place: groups[i]};
    if (free.isNotEmpty) {
      // The focus nodes of its panels go to another one in this frame.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        for (final place in free.keys) {
          place.hub.dispose();
        }
      }, debugLabel: 'RawDockView.dispose');
    }
    return places;
  }

  String _idOf(String panel) => 'RawDockView ${shortHash(this)} $panel';

  // A group with an extent is a side, which closes to its tabs. The others share
  // the room, and one of them closed would leave a hole.
  bool _closes(RawDockGroup group, Axis? axis) =>
      axis != null && group.extent != null;

  void _press(String panel) {
    final layout = widget.layout;
    final (group, axis) = layout.root.groups().firstWhere(
      (group) => group.$1.panels.contains(panel),
    );
    if (_isNarrow) {
      if (_front != null) setState(() => _front = null);
      // One of a closed group is only in front: that stays closed.
      _change(
        group.expanded
            ? layout.select(panel)
            : RawDockLayout(layout.root, front: panel),
      );
      return;
    }
    final isOpen = group.expanded && dockShown(group, _least) == panel;
    _change(
      isOpen && _closes(group, axis)
          ? layout.collapse(panel)
          : layout.select(panel),
    );
  }

  // Enter on a divider: closes the side next to it, or opens it again.
  void _toggle(DockGap gap) {
    var node = widget.layout.root;
    for (final i in gap.path) {
      node = (node as RawDockSplit).children[i];
    }
    final areas = (node as RawDockSplit).children;
    for (final area in [areas[gap.index], areas[gap.next]]) {
      if (area is! RawDockGroup || !_closes(area, gap.axis)) continue;
      final panel = dockShown(area, _least);
      if (panel == null) continue;
      _change(
        area.expanded
            ? widget.layout.collapse(panel)
            : widget.layout.select(panel),
      );
      return;
    }
  }

  // A double click on a divider: two that share the room have as much each.
  void _even(DockGap gap) {
    final moves = gap.moves;
    if (moves == null) return;
    var node = widget.layout.root;
    for (final i in gap.path) {
      node = (node as RawDockSplit).children[i];
    }
    final areas = (node as RawDockSplit).children;
    final (before, after) = moves;
    if (areas[before].extent != null || areas[after].extent != null) return;
    final half = (gap.sizes[before]! + gap.sizes[after]!) / 2;
    _change(dockResized(widget.layout, gap, half));
  }

  void _dragging(Axis axis, {required bool isDragging}) {
    _resizing.value = isDragging ? axis : null;
    if (isDragging) return;
    _change(_shown.value);
    // An app that doesn't take it has the old one still.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && _resizing.value == null) _shown.value = _arranged();
    }, debugLabel: 'RawDockView.settle');
    WidgetsBinding.instance.ensureVisualUpdate();
  }

  @override
  Widget build(BuildContext context) {
    final direction = Directionality.of(context);
    final focus = FocusTraversalGroup.maybeOf(context)?.requestFocusCallback;
    Widget? built;
    return PaneCycle(
      child: FocusTraversalGroup(
        policy: OrderedTraversalPolicy(requestFocusCallback: focus),
        child: LayoutBuilder(
          builder: (context, box) {
            final isNarrow = _isTooNarrow(box.maxWidth);
            if (isNarrow != _isNarrow) {
              _isNarrow = isNarrow;
              // What has the focus stays to be seen.
              _front = isNarrow ? _focused.value : null;
              built = null;
            }
            return built ??= _frame(direction, focus);
          },
        ),
      ),
    );
  }

  Widget _frame(TextDirection direction, TraversalRequestFocusCallback? focus) {
    final layout = _arranged();
    if (_resizing.value == null) _shown.value = layout;
    final groups = layout.root.groups();
    final places = _placed([for (final (group, _) in groups) group]);
    // Which group a panel is in, and whether it is the one that is shown.
    final homes = <String, (int, bool)>{};
    for (final (i, (group, axis)) in groups.indexed) {
      final front = axis == null || group.expanded
          ? dockShown(group, _least)
          : null;
      for (final panel in group.panels) {
        homes[panel] = (i, panel == front);
      }
    }
    return Stack(
      children: [
        Positioned.fill(
          child: DockFrame(
            layout: _shown,
            held: _focused,
            least: _least,
            gap: widget.dividerThickness,
            hitExtent: widget.hitExtent,
            textDirection: direction,
            onPlan: (plan) => _plan.value = plan,
            children: [
              for (final id in _order)
                if (homes[id] case (final group, final isShown))
                  DockChild(
                    key: ValueKey(id),
                    slot: (panel: id),
                    child: _Panel(
                      panel: _panels[id]!,
                      identifier: _idOf(id),
                      isShown: isShown,
                      order: group + 0.25,
                      hub: places[group].hub,
                      onFocusChange: (hasFocus) {
                        if (hasFocus) {
                          _focused.value = id;
                        } else if (_focused.value == id) {
                          _focused.value = null;
                        }
                      },
                    ),
                  ),
              for (final (i, (group, _)) in groups.indexed)
                if (dockShown(group, _least) == null)
                  DockChild(
                    key: ValueKey((empty: places[i].key)),
                    slot: (empty: i),
                    child: _ordered(
                      i + 0.25,
                      Focus(
                        parentNode: places[i].hub,
                        canRequestFocus: false,
                        skipTraversal: true,
                        includeSemantics: false,
                        child: Builder(
                          builder: (context) =>
                              widget.emptyBuilder?.call(context, group) ??
                              const SizedBox.shrink(),
                        ),
                      ),
                    ),
                  ),
              for (final (i, (group, axis)) in groups.indexed)
                DockChild(
                  key: places[i].key,
                  slot: (bar: i),
                  child: _ordered(i * 1.0, _bar(group, axis, places[i], focus)),
                ),
              for (final (i, (axis, group)) in layout.root.gaps(_least).indexed)
                DockChild(
                  key: ValueKey(i),
                  slot: (divider: i),
                  child: _ordered(group + 0.5, _divider(i, axis)),
                ),
            ],
          ),
        ),
        // While a divider is dragged, its cursor over everything: a quick hand is
        // past the divider until a frame brings it.
        Positioned.fill(
          child: ValueListenableBuilder(
            valueListenable: _resizing,
            builder: (context, axis, _) => MouseRegion(
              opaque: false,
              cursor: axis == null
                  ? MouseCursor.defer
                  : DividerGrip.cursorOf(axis),
            ),
          ),
        ),
      ],
    );
  }

  // For the keys and a screen reader: a group's tabs, its panel, the divider after
  // it, and then the next group.
  Widget _ordered(double order, Widget child) => FocusTraversalOrder(
    order: NumericFocusOrder(order),
    child: Semantics(
      container: true,
      explicitChildNodes: true,
      sortKey: OrdinalSortKey(order),
      child: child,
    ),
  );

  Widget _bar(
    RawDockGroup group,
    Axis? around,
    _Place place,
    TraversalRequestFocusCallback? focus,
  ) {
    final isOpen = group.expanded || around == null;
    final axis = !isOpen && around == Axis.horizontal
        ? Axis.vertical
        : Axis.horizontal;
    final canChange = widget.onChanged != null;
    final ids = [...group.panels.where(_panels.containsKey)];
    Widget bar = const SizedBox.shrink();
    if (ids.isNotEmpty) {
      bar = _Tabs(
        ids: ids,
        panels: _panels,
        selected: isOpen ? dockShown(group, _least) : null,
        axis: axis,
        identifierOf: _idOf,
        onPressed: canChange ? _press : null,
        onClose: canChange
            ? (panel) => _change(widget.layout.remove(panel))
            : null,
        builder: widget.tabBuilder,
      );
      if (widget.barBuilder case final builder?) {
        final tabs = bar;
        bar = Builder(
          builder: (context) => builder(context, group, axis, tabs),
        );
      }
    }
    return FocusTraversalGroup(
      policy: ReadingOrderTraversalPolicy(requestFocusCallback: focus),
      child: Pane(
        debugLabel: 'RawDockGroup',
        child: Focus(focusNode: place.hub, includeSemantics: false, child: bar),
      ),
    );
  }

  Widget _divider(int index, Axis axis) => ValueListenableBuilder(
    valueListenable: _plan,
    builder: (context, plan, _) {
      final gap = plan.gaps.elementAtOrNull(index);
      if (widget.onChanged == null || gap == null) {
        final isRow = axis == Axis.horizontal;
        return Center(
          child: SizedBox(
            width: isRow ? widget.dividerThickness : double.infinity,
            height: isRow ? double.infinity : widget.dividerThickness,
            child: _line(context, const {}, axis),
          ),
        );
      }
      var (run, value, min, max) = (0.0, 0.0, 0.0, 0.0);
      if (gap.moves case (final before, final after)?) {
        run = gap.sizes[before]! + gap.sizes[after]!;
        if (run > 0) {
          value = gap.sizes[before]! / run;
          min = math.min(value, gap.least[before] / run);
          max = math.max(value, 1 - gap.least[after] / run);
        }
      }
      RawDockLayout moved(double value) =>
          dockResized(_shown.value, gap, value * run);
      return DividerGrip(
        value: value,
        min: min,
        max: max,
        run: run,
        axis: axis,
        thickness: widget.dividerThickness,
        step: widget.step,
        semanticLabel: RawWidgetsLocalizations.of(context).splitViewHandleLabel,
        onDrag: (value) => _shown.value = moved(value),
        onStep: (value) => run == 0 ? null : _change(moved(value)),
        onEnter: () => _toggle(gap),
        onDoubleClick: () => _even(gap),
        onDragging: (isDragging) => _dragging(axis, isDragging: isDragging),
        builder: _line,
      );
    },
  );

  // As long as the gap, and not as its content.
  Widget _line(BuildContext context, Set<WidgetState> states, Axis axis) =>
      SizedBox.expand(child: widget.dividerBuilder(context, states, axis));
}

// A panel in its place. While it can't be seen it isn't built anew.
class _Panel extends StatefulWidget {
  const _Panel({
    required this.panel,
    required this.identifier,
    required this.isShown,
    required this.order,
    required this.hub,
    required this.onFocusChange,
  });

  final RawDockPanel panel;
  final String identifier;
  final bool isShown;
  final double order;
  final FocusNode hub;
  final ValueChanged<bool> onFocusChange;

  @override
  State<_Panel> createState() => _PanelState();
}

class _PanelState extends State<_Panel> {
  RawDockPanel? _panel;
  Widget _child = const SizedBox.shrink();

  @override
  Widget build(BuildContext context) {
    final panel = widget.panel;
    if (widget.isShown && !identical(panel, _panel)) {
      _panel = panel;
      _child = Builder(builder: panel.builder);
    }
    return Semantics(
      container: true,
      explicitChildNodes: true,
      role: SemanticsRole.tabPanel,
      identifier: widget.identifier,
      sortKey: OrdinalSortKey(widget.order),
      child: TickerMode(
        enabled: widget.isShown,
        child: Focus(
          parentNode: widget.hub,
          canRequestFocus: false,
          skipTraversal: true,
          descendantsAreFocusable: widget.isShown,
          includeSemantics: false,
          onFocusChange: widget.onFocusChange,
          child: _child,
        ),
      ),
    );
  }
}

// The tabs of a group, in a row, or one below the other at a side that is closed.
class _Tabs extends StatefulWidget {
  const _Tabs({
    required this.ids,
    required this.panels,
    required this.selected,
    required this.axis,
    required this.identifierOf,
    required this.onPressed,
    required this.onClose,
    required this.builder,
  });

  final List<String> ids;
  final Map<String, RawDockPanel> panels;
  final String? selected;
  final Axis axis;
  final String Function(String id) identifierOf;
  final ValueChanged<String>? onPressed, onClose;
  final RawDockTabBuilder builder;

  @override
  State<_Tabs> createState() => _TabsState();
}

class _TabsState extends State<_Tabs> {
  final Map<String, FocusNode> _nodes = {};

  @override
  void didUpdateWidget(_Tabs oldWidget) {
    super.didUpdateWidget(oldWidget);
    final gone = [
      for (final id in _nodes.keys)
        if (!widget.ids.contains(id)) id,
    ];
    if (gone.isNotEmpty) {
      final nodes = [for (final id in gone) _nodes.remove(id)!];
      WidgetsBinding.instance.addPostFrameCallback((_) {
        for (final node in nodes) {
          node.dispose();
        }
      }, debugLabel: 'RawDockView.dispose');
    }
    if (widget.selected != oldWidget.selected ||
        widget.axis != oldWidget.axis) {
      WidgetsBinding.instance.addPostFrameCallback(
        (_) => _reveal(widget.selected),
        debugLabel: 'RawDockView.reveal',
      );
    }
  }

  @override
  void dispose() {
    for (final node in _nodes.values) {
      node.dispose();
    }
    super.dispose();
  }

  // Scrolls only as far as it has to.
  void _reveal(String? id) {
    final tab = _nodes[id]?.context;
    if (!mounted || tab == null) return;
    for (final policy in [
      ScrollPositionAlignmentPolicy.keepVisibleAtEnd,
      ScrollPositionAlignmentPolicy.keepVisibleAtStart,
    ]) {
      Scrollable.ensureVisible(tab, alignmentPolicy: policy);
    }
  }

  void _movedTo(String id) {
    _reveal(id);
    // In a closed group an arrow only goes to a tab, and doesn't open the group.
    if (widget.selected != null && widget.selected != id) {
      widget.onPressed?.call(id);
    }
  }

  KeyEventResult _key(String id, KeyEvent event) {
    final isDelete =
        event.logicalKey == LogicalKeyboardKey.delete ||
        event.logicalKey == LogicalKeyboardKey.backspace;
    if (event is! KeyDownEvent || !isDelete || isShortcutHeld) {
      return KeyEventResult.ignored;
    }
    if (!widget.panels[id]!.closable || widget.onClose == null) {
      return KeyEventResult.ignored;
    }
    widget.onClose!(id);
    // The focus goes on to the tab that is shown now.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && !widget.ids.contains(id)) {
        _nodes[widget.selected]?.requestFocus();
      }
    }, debugLabel: 'RawDockView.focus');
    return KeyEventResult.handled;
  }

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    scrollDirection: widget.axis,
    child: TabBarSemantics(
      label: null,
      textDirection: Directionality.of(context),
      child: RawRovingFocusGroup(
        orientation: widget.axis,
        child: Flex(
          direction: widget.axis,
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final (i, id) in widget.ids.indexed) _tab(context, i, id),
          ],
        ),
      ),
    ),
  );

  Widget _tab(BuildContext context, int i, String id) {
    final words = RawWidgetsLocalizations.of(context);
    final panel = widget.panels[id]!, isSelected = id == widget.selected;
    final press = widget.onPressed, close = widget.onClose;
    final onClose = panel.closable && close != null ? () => close(id) : null;
    final node = _nodes[id] ??= FocusNode(debugLabel: 'RawDockTab $id');
    return Focus(
      key: ValueKey(id),
      canRequestFocus: false,
      skipTraversal: true,
      includeSemantics: false,
      onKeyEvent: (_, event) => _key(id, event),
      child: RawRovingFocusItem(
        focusNode: node,
        enabled: press != null,
        selected: isSelected,
        order: i,
        onMovedTo: () => _movedTo(id),
        child: RawButton(
          focusNode: node,
          onPressed: press == null ? null : () => press(id),
          selected: isSelected,
          role: RawButtonRole.tab,
          builder: (context, states, _) => Semantics(
            label:
                '${panel.label}\n'
                '${words.tabLabel(tabIndex: i + 1, tabCount: widget.ids.length)}',
            controlsNodes: {widget.identifierOf(id)},
            customSemanticsActions: {
              CustomSemanticsAction(label: words.closeButtonLabel): ?onClose,
            },
            // A button that closes it is for a pointer: keys have Delete, and a
            // screen reader the action.
            child: ExcludeSemantics(
              child: ExcludeFocus(
                child: widget.builder(
                  context,
                  panel,
                  RawDockTabDetails(
                    states: states,
                    axis: widget.axis,
                    onClose: onClose,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
