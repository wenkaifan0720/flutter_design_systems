/// Panels that people arrange: in groups with tabs, side by side.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import 'dock_layout.dart';
import 'drag_area.dart';
import 'internal/announce.dart';
import 'internal/divider_grip.dart';
import 'internal/dock_frame.dart';
import 'internal/dock_zone.dart';
import 'internal/drag_page.dart';
import 'internal/dragged_tab.dart';
import 'internal/key_owner.dart';
import 'internal/panes.dart';
import 'internal/strip_home.dart';
import 'internal/tab_bar_semantics.dart';
import 'localizations.dart';
import 'motion.dart';
import 'pressable.dart' show RawButtonBuilder;
import 'roving_focus.dart';
import 'split_view.dart' show RawDividerBuilder;
import 'tab_strip.dart';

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
    this.movable = true,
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

  /// Whether people can move it to another place.
  final bool movable;

  /// The smallest size it has while there is room for that.
  final double minWidth, minHeight;

  /// Builds the content, which fills the panel. What it reads from the widgets
  /// above it is from those round the [RawDockView], not from its group.
  final WidgetBuilder builder;
}

/// What a [RawDockTabBuilder] gets to draw a tab.
///
/// {@category Layout}
@immutable
class RawDockTabDetails {
  const RawDockTabDetails._({
    required this.states,
    required this.axis,
    this.isFeedback = false,
    this.canMove = false,
    this.canClose = false,
    this._close,
  });

  /// The tab's states, with [WidgetState.selected] for the one that is shown and
  /// [WidgetState.dragged] in its place while it is dragged.
  final Set<WidgetState> states;

  /// The direction of the tabs. [Axis.vertical] is a side that is closed, which has
  /// only a strip with its tabs.
  final Axis axis;

  /// Whether this is what goes along with the pointer while the tab is dragged,
  /// such as to give it a shadow.
  final bool isFeedback;

  /// Whether people can drag it now, which a grip or the cursor can show. In a
  /// narrow window they can't.
  final bool canMove;

  /// Whether it needs a close button. At a closed side it has none, and keys and a
  /// screen reader do without one everywhere.
  final bool canClose;

  final Widget Function(RawButtonBuilder builder, Widget? child)? _close;

  /// The button that closes the panel, drawn by [builder] for its own states.
  ///
  /// Tab doesn't reach it, and a screen reader has an action of the tab for it.
  Widget buildClose(RawButtonBuilder builder, {Widget? child}) =>
      _close?.call(builder, child) ?? const SizedBox.shrink();
}

/// Builds the tab of [panel]. In a row it is as wide as what you build, within the
/// limits of the [RawDockView], and narrower for a moment as the tabs change: let
/// its text shrink.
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

/// Panels side by side, in groups with tabs, that people arrange as in an editor.
///
/// The [layout] says where each panel is. A panel keeps its state wherever it
/// goes: what is typed, how far it is scrolled, a video that plays.
///
/// People drag a tab to other tabs, to a side of a panel, which it splits, or to an
/// edge. Alt+Enter, on a Mac Option+Return, takes it with the keyboard, and the
/// arrow keys bring it to a place. A press on the selected tab closes a side to its
/// tabs. In a narrow window all panels are tabs of one group.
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
///   targetBuilder: (context) => const ColoredBox(color: Color(0x332266FF)),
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
    required this.targetBuilder,
    this.trailingBuilder,
    this.barBuilder,
    this.emptyBuilder,
    this.minTabWidth = 64,
    this.maxTabWidth = 240,
    this.dividerThickness = 1,
    this.hitExtent = 12,
    this.step = 0.02,
  }) : assert(minTabWidth <= maxTabWidth, 'minTabWidth is over maxTabWidth'),
       assert(dividerThickness >= 0 && hitExtent >= 0),
       assert(step > 0);

  /// Where the panels are.
  final RawDockLayout layout;

  /// Called with the next layout when people select, close, move or resize
  /// something, once at the end of a drag. Null disables all of it.
  ///
  /// The [RawDockLayout.panels] of both say which panels people close. To ask
  /// first whether to save one, use the next layout only after the answer:
  ///
  /// ```dart
  /// final closed = layout.panels.difference(next.panels);
  /// if (closed.any(unsaved.contains) && !await askToSave(closed)) return;
  /// setState(() => layout = next);
  /// ```
  final ValueChanged<RawDockLayout>? onChanged;

  /// Gives the panel for an id in [layout]. Null is one that is gone: it isn't
  /// shown, and keeps its place in [layout].
  final RawDockPanel? Function(String id) panelOf;

  /// Builds a tab.
  final RawDockTabBuilder tabBuilder;

  /// Builds a divider, which is [dividerThickness] thick and as long as the
  /// areas beside it.
  final RawDividerBuilder dividerBuilder;

  /// Builds what shows where a tab goes that is dragged over a panel, as large as the
  /// panel will be there. Between tabs a gap opens.
  final WidgetBuilder targetBuilder;

  /// Builds what stands right after the last tab of a group, such as a button for a
  /// new one. It stays in sight while the tabs scroll. Return null for a group that
  /// has none. A side that is closed to a column of tabs doesn't show it.
  ///
  /// In a narrow window the one group has the [RawDockGroup.id] of the first group
  /// with one.
  final Widget? Function(BuildContext context, RawDockGroup group)?
  trailingBuilder;

  /// Builds the bar round the tabs of a group; null is the tabs alone.
  final RawDockBarBuilder? barBuilder;

  /// Fills a group that has an id and no panel; null leaves it empty.
  final Widget Function(BuildContext context, RawDockGroup group)? emptyBuilder;

  /// The least and the greatest width of a tab in a row.
  final double minTabWidth, maxTabWidth;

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
      ..add(
        ObjectFlagProperty<WidgetBuilder>.has('targetBuilder', targetBuilder),
      )
      ..add(
        ObjectFlagProperty<
          Widget? Function(BuildContext context, RawDockGroup group)
        >.has('trailingBuilder', trailingBuilder),
      )
      ..add(ObjectFlagProperty<RawDockBarBuilder>.has('barBuilder', barBuilder))
      ..add(
        ObjectFlagProperty<
          Widget Function(BuildContext context, RawDockGroup group)
        >.has('emptyBuilder', emptyBuilder),
      )
      ..add(DoubleProperty('minTabWidth', minTabWidth, defaultValue: 64))
      ..add(DoubleProperty('maxTabWidth', maxTabWidth, defaultValue: 240))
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

class _RawDockViewState extends State<RawDockView> implements DockPlaces {
  // As it is shown: while a divider is dragged it is ahead of the widget's.
  late final ValueNotifier<RawDockLayout> _shown = ValueNotifier(widget.layout);
  final ValueNotifier<DockPlan> _plan = ValueNotifier(DockPlan.empty);
  // The panel with the focus.
  final ValueNotifier<String?> _focused = ValueNotifier(null);
  final ValueNotifier<Axis?> _resizing = ValueNotifier(null);
  // Where the tab goes that is dragged over a panel.
  final ValueNotifier<Rect?> _target = ValueNotifier(null);
  // The area that carries the tabs: the app's round the view, or its own.
  DragPage? _page;
  Size _size = Size.zero;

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
    SemanticsBinding.instance.addSemanticsEnabledListener(_semanticsChanged);
  }

  // A tab has what a screen reader can do with it only while there is one.
  void _semanticsChanged() => setState(() {});

  void _planned(DockPlan plan) {
    _plan.value = plan;
    // Where a tab can go depends on the room.
    if (SemanticsBinding.instance.semanticsEnabled && _resizing.value == null) {
      setState(() {});
    }
  }

  @override
  void didUpdateWidget(RawDockView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.layout.front != oldWidget.layout.front) _front = null;
    _readPanels();
  }

  @override
  void dispose() {
    SemanticsBinding.instance.removeSemanticsEnabledListener(_semanticsChanged);
    _shown.dispose();
    _plan.dispose();
    _focused.dispose();
    _resizing.dispose();
    _target.dispose();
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
      for (final own in widget.layout.root.groups())
        if (own.isOpen) dockShown(own.group, _least),
    ].where(_panels.containsKey).firstOrNull;
    return RawDockLayout(
      RawDockGroup(
        [
          for (final id in widget.layout.panels)
            if (_panels.containsKey(id)) id,
        ],
        // Where RawDockLayout.put opens a new one.
        id: widget.layout.root
            .groups()
            .map((own) => own.group.id)
            .nonNulls
            .firstOrNull,
        selected: front,
      ),
    );
  }

  bool _isTooNarrow(double width) {
    final root = widget.layout.root;
    final seen = root.groups().where((own) => own.group.isSeen(_least));
    if (seen.length < 2) return false;
    final least = root.leastAlong(
      Axis.horizontal,
      _least,
      gap: widget.dividerThickness,
    );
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

  void _press(String panel) {
    final layout = widget.layout;
    final (:group, around: _, :isOpen) = layout.root.groups().firstWhere(
      (own) => own.group.panels.contains(panel),
    );
    if (_isNarrow) {
      if (_front != null) setState(() => _front = null);
      // One of a closed group is only in front: that stays closed.
      _change(
        isOpen
            ? layout.select(panel)
            : RawDockLayout(layout.root, front: panel),
      );
      return;
    }
    final isShown = isOpen && dockShown(group, _least) == panel;
    _change(
      isShown && layout.root.isInSide(panel)
          ? layout.collapse(panel)
          : layout.select(panel),
    );
  }

  // Enter on a divider: closes the side next to it, or opens it again.
  void _toggle(DockGap gap) {
    if (dockToggled(widget.layout, gap, _least) case final next?) _change(next);
  }

  // A double click on a divider: two that share the room have as much each.
  void _even(DockGap gap) {
    final moves = gap.moves;
    if (moves == null) return;
    final areas = dockAreas(widget.layout.root, gap.path);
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

  // -- Moving a panel ----------------------------------------------------

  // The groups as the layout has them, which a narrow window hasn't.
  RawDockGroup _groupAt(int index) => widget.layout.root.groups()[index].group;

  // Something that finds [group] in the layout again without [panel].
  String? _nameIn(RawDockGroup group, String panel) =>
      group.panels.where((id) => id != panel).firstOrNull ?? group.id;

  // [index] counts the tabs that are seen, without the one of [panel].
  void _putTab(String panel, RawDockGroup group, int index) {
    final others = [...group.panels.where((id) => id != panel)];
    final next = others.where(_panels.containsKey).elementAtOrNull(index);
    _change(
      widget.layout.put(
        panel,
        near: _nameIn(group, panel),
        index: next == null ? others.length : others.indexOf(next),
      ),
    );
  }

  bool _canMove(String panel) =>
      widget.onChanged != null &&
      !_isNarrow &&
      (_panels[panel]?.movable ?? false);

  // The layout with [panel] at [place]. Null if that changes nothing, or if there
  // isn't the room for it.
  RawDockLayout? _brought(String panel, DockPlace place) {
    if (!_canMove(panel)) return null;
    final layout = widget.layout;
    final (:group, :side) = place;
    final gap = widget.dividerThickness;
    final bar = _plan.value.areas.nonNulls.fold<double>(
      0,
      (most, area) => area.isOpen ? math.max(most, area.bar.height) : most,
    );
    final RawDockLayout next;
    if (group == null) {
      next = layout.put(
        panel,
        side: side,
        extent: _extentAt(side!, panel, bar),
      );
    } else {
      final to = _groupAt(group), near = _nameIn(to, panel);
      if (near == null) return null;
      if (side == null) {
        if (to.panels.contains(panel)) return null;
        next = layout.put(panel, near: near, index: to.panels.length);
      } else {
        // Both fit in the room of the one.
        final room = _plan.value.areas.elementAtOrNull(group)?.rect.size;
        if (room == null) return null;
        final rest = {..._least}..remove(panel);
        final own = _least[panel]!, other = dockLeast(to, rest);
        final fits = side.axis == Axis.horizontal
            ? own.width + gap + other.width <= room.width
            : own.height + gap + other.height + 2 * bar <= room.height;
        if (!fits) return null;
        next = layout.put(panel, near: near, side: side);
      }
    }
    if (next.root == layout.root) return null;
    for (final (way, room) in [
      (Axis.horizontal, _size.width),
      (Axis.vertical, _size.height),
    ]) {
      double least(RawDockLayout layout) =>
          layout.root.leastAlong(way, _least, gap: gap, bar: bar);
      if (least(next) > math.max(room, least(layout))) return null;
    }
    return next;
  }

  // How large [panel] becomes at an edge: a side as large as it is, and another one
  // a quarter.
  double _extentAt(RawDockSide side, String panel, double bar) {
    final own = widget.layout.root.groups().firstWhere(
      (own) => own.group.panels.contains(panel),
    );
    if (own.around == side.axis && own.group.extent != null) {
      return own.group.extent!;
    }
    final least = _least[panel]!;
    return side.axis == Axis.horizontal
        ? math.max(least.width, _size.width / 4)
        : math.max(least.height + bar, _size.height / 4);
  }

  @override
  bool canGo(String panel, DockPlace place) => _brought(panel, place) != null;

  @override
  void bring(String panel, DockPlace place) {
    if (_brought(panel, place) case final next?) _change(next);
  }

  @override
  void show(String panel, DockPlace? place) {
    if (!mounted) return;
    _target.value = place == null ? null : _rectOf(panel, place);
  }

  Rect? _rectOf(String panel, DockPlace place) {
    final (:group, :side) = place;
    final area = group == null
        ? null
        : _plan.value.areas.elementAtOrNull(group);
    if (group != null && area == null) return null;
    if (side == null) return area!.isOpen ? area.body : area.bar;
    final all = area?.rect ?? Offset.zero & _size;
    final isRow = side.axis == Axis.horizontal;
    final extent = area != null
        ? (isRow ? all.width : all.height) / 2
        : _extentAt(side, panel, 0);
    final isLeft =
        (side == RawDockSide.start) ==
        (Directionality.of(context) == TextDirection.ltr);
    return switch (side) {
      RawDockSide.top => Rect.fromLTWH(all.left, all.top, all.width, extent),
      RawDockSide.bottom => Rect.fromLTRB(
        all.left,
        all.bottom - extent,
        all.right,
        all.bottom,
      ),
      _ when isLeft => Rect.fromLTWH(all.left, all.top, extent, all.height),
      _ => Rect.fromLTRB(all.right - extent, all.top, all.right, all.bottom),
    };
  }

  // What people call [group]: the panel in front, or for that one another.
  String _labelOf(RawDockGroup group, {String? except}) {
    final shown = dockShown(group, _least);
    final name = shown != except
        ? shown
        : group.panels
                  .where((id) => id != except && _panels.containsKey(id))
                  .firstOrNull ??
              shown;
    return _panels[name]?.label ?? group.id ?? '';
  }

  @override
  String nameOf(String panel, DockPlace place) {
    final words = RawWidgetsLocalizations.of(context);
    final (:group, :side) = place;
    final isLeft =
        (side == RawDockSide.start) ==
        (Directionality.of(context) == TextDirection.ltr);
    if (group == null) {
      return side == RawDockSide.bottom
          ? words.dockBottomEdgeLabel
          : isLeft
          ? words.dockLeftEdgeLabel
          : words.dockRightEdgeLabel;
    }
    final to = _groupAt(group), name = _labelOf(to, except: panel);
    final count = to.panels.where(_panels.containsKey).length + 1;
    return switch (side) {
      null => [
        name,
        words.tabLabel(tabIndex: count, tabCount: count),
      ].join(words.listSeparator),
      RawDockSide.top => words.dockAboveLabel(name),
      RawDockSide.bottom => words.dockBelowLabel(name),
      _ when isLeft => words.dockLeftOfLabel(name),
      _ => words.dockRightOfLabel(name),
    };
  }

  // What a screen reader can do with the tab of [panel] at once.
  Map<CustomSemanticsAction, VoidCallback> _movesOf(String panel) {
    if (!SemanticsBinding.instance.semanticsEnabled || !_canMove(panel)) {
      return const {};
    }
    final words = RawWidgetsLocalizations.of(context);
    final places = <DockPlace, String>{};
    for (final (i, own) in widget.layout.root.groups().indexed) {
      if (own.group.panels.contains(panel)) {
        for (final side in const [RawDockSide.end, RawDockSide.bottom]) {
          final place = (group: i, side: side);
          places[place] = nameOf(panel, place);
        }
      } else if (own.group.isSeen(_least)) {
        places[(group: i, side: null)] = words.boardMoveToLabel(
          _labelOf(own.group),
        );
      }
    }
    return {
      for (final MapEntry(key: place, value: label) in places.entries)
        if (canGo(panel, place))
          CustomSemanticsAction(label: label): () => _moveAtOnce(panel, place),
    };
  }

  void _moveAtOnce(String panel, DockPlace place) {
    final words = RawWidgetsLocalizations.of(context);
    final said = [
      words.boardPutDownLabel,
      nameOf(panel, place),
    ].join(words.listSeparator);
    bring(panel, place);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _page?.sourceOf(DockTab(this, panel))?.focusNode.requestFocus();
      rawAnnounce(context, said);
    }, debugLabel: 'RawDockView.moved');
  }

  // -- Building ----------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    final page = DragPageScope.maybeOf(context);
    final view = Builder(
      builder: (context) {
        _page = DragPageScope.maybeOf(context);
        return _view(context);
      },
    );
    return page == null ? RawDragArea(child: view) : view;
  }

  Widget _view(BuildContext context) {
    final direction = Directionality.of(context);
    final focus = FocusTraversalGroup.maybeOf(context)?.requestFocusCallback;
    Widget? built;
    return PaneCycle(
      child: FocusTraversalGroup(
        policy: OrderedTraversalPolicy(requestFocusCallback: focus),
        child: LayoutBuilder(
          builder: (context, box) {
            _size = box.biggest;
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
    final places = _placed([for (final own in groups) own.group]);
    // Which group a panel is in, and whether it is the one that is shown.
    final homes = <String, (int, bool)>{};
    for (final (i, (:group, around: _, :isOpen)) in groups.indexed) {
      final front = isOpen ? dockShown(group, _least) : null;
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
            onPlan: _planned,
            children: [
              for (final id in _order)
                if (homes[id] case (final group, final isShown))
                  DockChild(
                    key: ValueKey(id),
                    slot: (panel: id),
                    child: _Panel(
                      panel: _panels[id]!,
                      identifier: _idOf(id),
                      view: this,
                      group: group,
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
              for (final (i, (:group, around: _, isOpen: _)) in groups.indexed)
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
                        child: DockZone(
                          view: this,
                          kind: DockZoneKind.panel,
                          group: i,
                          child: Builder(
                            builder: (context) =>
                                widget.emptyBuilder?.call(context, group) ??
                                const SizedBox.expand(),
                          ),
                        ),
                      ),
                    ),
                  ),
              for (final (i, own) in groups.indexed)
                DockChild(
                  key: places[i].key,
                  slot: (bar: i),
                  child: _ordered(i * 1.0, _bar(own, i, places[i], focus)),
                ),
              for (final (i, (axis, group)) in layout.root.gaps(_least).indexed)
                DockChild(
                  key: ValueKey(i),
                  slot: (divider: i),
                  child: _ordered(group + 0.5, _divider(i, axis)),
                ),
              // The top is where tabs are.
              if (!_isNarrow && widget.onChanged != null)
                for (final side in const [
                  RawDockSide.start,
                  RawDockSide.end,
                  RawDockSide.bottom,
                ])
                  DockChild(
                    key: ValueKey(side),
                    slot: (edge: side),
                    child: DockZone(
                      view: this,
                      kind: DockZoneKind.edge,
                      side: side,
                      child: const SizedBox.expand(),
                    ),
                  ),
            ],
          ),
        ),
        Positioned.fill(
          child: IgnorePointer(
            child: ExcludeSemantics(
              child: ValueListenableBuilder(
                valueListenable: _target,
                builder: (context, rect, _) => Stack(
                  children: [
                    if (rect != null)
                      AnimatedPositioned.fromRect(
                        rect: rect,
                        duration:
                            RawMotionScope.of(context) == RawMotionMode.full
                            ? const Duration(milliseconds: 120)
                            : Duration.zero,
                        curve: Curves.easeOut,
                        child: widget.targetBuilder(context),
                      ),
                  ],
                ),
              ),
            ),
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
    DockGroup own,
    int index,
    _Place place,
    TraversalRequestFocusCallback? focus,
  ) {
    final (:group, :around, :isOpen) = own;
    final axis = !isOpen && around == Axis.horizontal
        ? Axis.vertical
        : Axis.horizontal;
    final ids = [...group.panels.where(_panels.containsKey)];
    Widget bar = const SizedBox.shrink();
    if (ids.isNotEmpty) {
      bar = axis == Axis.vertical
          ? _closedTabs(ids)
          : Builder(
              builder: (context) => _tabs(
                group,
                ids,
                isOpen: isOpen,
                trailing: widget.trailingBuilder?.call(context, group),
              ),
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
        child: Focus(
          focusNode: place.hub,
          includeSemantics: false,
          child: StripHome(
            home: place.hub,
            child: DockZone(
              view: this,
              kind: axis == Axis.vertical
                  ? DockZoneKind.closedTabs
                  : DockZoneKind.tabs,
              group: index,
              isShown: ids.isNotEmpty,
              child: bar,
            ),
          ),
        ),
      ),
    );
  }

  Widget _tabs(
    RawDockGroup group,
    List<String> ids, {
    required bool isOpen,
    required Widget? trailing,
  }) {
    final canChange = widget.onChanged != null;
    final canMove = canChange && !_isNarrow;
    final shown = isOpen ? dockShown(group, _least) : null;
    return RawTabStrip<DockTab>(
      tabs: [for (final id in ids) DockTab(this, id)],
      selected: shown == null ? null : DockTab(this, shown),
      labelOf: (tab) => _panels[tab.id]?.label ?? '',
      semanticLabel: _labelOf(group),
      onChanged: canChange ? (tab) => _press(tab.id) : null,
      onClose: canChange
          ? (tab, _) => _change(widget.layout.remove(tab.id))
          : null,
      canClose: (tab) => _panels[tab.id]?.closable ?? false,
      canDrag: (tab) => _canMove(tab.id),
      onReorder: canMove ? (from, to) => _putTab(ids[from], group, to) : null,
      onAccept: canMove
          ? (drag, index) => _putTab(drag.taken.id, group, index)
          : null,
      onWillAccept: (drag) => identical(drag.taken.view, this),
      equalWidths: false,
      minTabWidth: widget.minTabWidth,
      maxTabWidth: widget.maxTabWidth,
      trailing: trailing,
      panelIdOf: (tab) => _idOf(tab.id),
      semanticActionsOf: (tab) => _movesOf(tab.id),
      tabBuilder: (context, tab, details) => _face(
        context,
        tab.id,
        RawDockTabDetails._(
          states: details.states,
          axis: Axis.horizontal,
          isFeedback: details.isFeedback,
          canMove: _canMove(tab.id),
          canClose: details.canClose,
          close: (builder, child) => details.buildClose(builder, child: child),
        ),
      ),
    );
  }

  // One that has gone while it is dragged leaves nothing.
  Widget _face(BuildContext context, String id, RawDockTabDetails details) =>
      switch (_panels[id]) {
        final panel? => widget.tabBuilder(context, panel, details),
        null => const SizedBox.shrink(),
      };

  Widget _closedTabs(List<String> ids) {
    final canChange = widget.onChanged != null;
    return _ClosedTabs(
      tabs: [for (final id in ids) DockTab(this, id)],
      labelOf: (id) => _panels[id]?.label ?? '',
      onPressed: canChange ? _press : null,
      onClose: canChange ? (id) => _change(widget.layout.remove(id)) : null,
      canClose: (id) => _panels[id]?.closable ?? false,
      canMove: _canMove,
      actionsOf: _movesOf,
      builder: (context, id, states, {required isFeedback}) => _face(
        context,
        id,
        RawDockTabDetails._(
          states: states,
          axis: Axis.vertical,
          isFeedback: isFeedback,
          canMove: _canMove(id),
        ),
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
    required this.view,
    required this.group,
    required this.isShown,
    required this.order,
    required this.hub,
    required this.onFocusChange,
  });

  final RawDockPanel panel;
  final String identifier;
  final DockPlaces view;
  final int group;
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
          child: StripHome(
            home: widget.hub,
            child: DockZone(
              view: widget.view,
              kind: DockZoneKind.panel,
              group: widget.group,
              isShown: widget.isShown,
              child: _child,
            ),
          ),
        ),
      ),
    );
  }
}

// The tabs of a group at a side that is closed, one below the other. None of them is
// selected, and a press on one opens the side.
class _ClosedTabs extends StatefulWidget {
  const _ClosedTabs({
    required this.tabs,
    required this.labelOf,
    required this.onPressed,
    required this.onClose,
    required this.canClose,
    required this.canMove,
    required this.actionsOf,
    required this.builder,
  });

  final List<DockTab> tabs;
  final String Function(String id) labelOf;
  final ValueChanged<String>? onPressed, onClose;
  final bool Function(String id) canClose, canMove;
  final Map<CustomSemanticsAction, VoidCallback> Function(String id) actionsOf;
  final Widget Function(
    BuildContext context,
    String id,
    Set<WidgetState> states, {
    required bool isFeedback,
  })
  builder;

  @override
  State<_ClosedTabs> createState() => _ClosedTabsState();
}

class _ClosedTabsState extends State<_ClosedTabs> {
  final Map<String, FocusNode> _nodes = {};

  @override
  void didUpdateWidget(_ClosedTabs oldWidget) {
    super.didUpdateWidget(oldWidget);
    final ids = {for (final tab in widget.tabs) tab.id};
    final gone = [..._nodes.keys.where((id) => !ids.contains(id))];
    if (gone.isEmpty) return;
    final nodes = [for (final id in gone) _nodes.remove(id)!];
    WidgetsBinding.instance.addPostFrameCallback((_) {
      for (final node in nodes) {
        node.dispose();
      }
    }, debugLabel: 'RawDockView.dispose');
  }

  @override
  void dispose() {
    for (final node in _nodes.values) {
      node.dispose();
    }
    super.dispose();
  }

  bool _canClose(String id) => widget.onClose != null && widget.canClose(id);

  void _close(int index) {
    final tabs = widget.tabs;
    final next =
        tabs.elementAtOrNull(index + 1) ?? tabs.elementAtOrNull(index - 1);
    final hadFocus = _nodes[tabs[index].id]?.hasPrimaryFocus ?? false;
    widget.onClose!(tabs[index].id);
    if (!hadFocus || next == null) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && !widget.tabs.contains(tabs[index])) {
        _nodes[next.id]?.requestFocus();
      }
    }, debugLabel: 'RawDockView.focus');
  }

  KeyEventResult _key(int index, KeyEvent event) {
    final id = widget.tabs[index].id;
    final isDelete =
        event.logicalKey == LogicalKeyboardKey.delete ||
        event.logicalKey == LogicalKeyboardKey.backspace;
    if (event is! KeyDownEvent ||
        !isDelete ||
        isShortcutHeld ||
        !_canClose(id) ||
        !(_nodes[id]?.hasPrimaryFocus ?? false)) {
      return KeyEventResult.ignored;
    }
    _close(index);
    return KeyEventResult.handled;
  }

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    child: TabBarSemantics(
      label: null,
      textDirection: Directionality.of(context),
      child: RawRovingFocusGroup(
        orientation: Axis.vertical,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final (i, tab) in widget.tabs.indexed) _tab(context, i, tab),
          ],
        ),
      ),
    ),
  );

  Widget _tab(BuildContext context, int i, DockTab tab) {
    final words = RawWidgetsLocalizations.of(context);
    final id = tab.id, press = widget.onPressed;
    final node = _nodes[id] ??= FocusNode(debugLabel: 'RawDockTab $id');
    return Focus(
      key: ValueKey(id),
      canRequestFocus: false,
      skipTraversal: true,
      includeSemantics: false,
      onKeyEvent: (_, event) => _key(i, event),
      child: RawRovingFocusItem(
        focusNode: node,
        enabled: press != null,
        order: i,
        child: DraggedTab(
          selected: false,
          enabled: press != null,
          canMove: widget.canMove(id),
          startsDrag: (_) => true,
          actions: {
            if (_canClose(id))
              CustomSemanticsAction(label: words.closeButtonLabel): () =>
                  _close(i),
            ...widget.actionsOf(id),
          },
          child: RawDraggable<DockTab>(
            data: tab,
            label: widget.labelOf(id),
            focusNode: node,
            onPressed: press == null ? null : () => press(id),
            builder: (context, states) => Semantics(
              label:
                  '${widget.labelOf(id)}\n'
                  '${words.tabLabel(tabIndex: i + 1, tabCount: widget.tabs.length)}',
              child: ExcludeSemantics(
                child: widget.builder(
                  context,
                  id,
                  states,
                  isFeedback: DraggedTab.maybeOf(context) == null,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
