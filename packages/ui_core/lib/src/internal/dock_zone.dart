/// Where the tab of a panel can be put in a RawDockView, beside the rows of tabs.
/// Inside ui_core; not exported.
library;

import 'dart:async';

import 'package:flutter/widgets.dart';

import '../dock_layout.dart';
import '../haptics.dart';
import 'drag_page.dart';
import 'dragging.dart';

/// The tab of the panel [id] of a [view], as it is dragged.
@immutable
class DockTab {
  /// The tab of [id] in [view].
  const DockTab(this.view, this.id);

  /// The view it is from, and stays in.
  final DockPlaces view;

  /// The panel.
  final String id;

  @override
  bool operator ==(Object other) =>
      other is DockTab && identical(other.view, view) && other.id == id;

  @override
  int get hashCode => Object.hash(identityHashCode(view), id);

  @override
  String toString() => 'DockTab($id)';
}

/// A place for a panel: behind the last tab of a group, with a side beside that
/// group, or without a group at that edge of all of them. The groups count in
/// reading order.
typedef DockPlace = ({int? group, RawDockSide? side});

/// A view that has such places.
abstract interface class DockPlaces {
  /// Whether [panel] can go to [place]: it has the room there, and isn't there
  /// already.
  bool canGo(String panel, DockPlace place);

  /// Shows that [panel] would go to [place]; null shows nothing any more.
  void show(String panel, DockPlace? place);

  /// Brings [panel] to [place].
  void bring(String panel, DockPlace place);

  /// The name of [place] for [panel], for a screen reader.
  String nameOf(String panel, DockPlace place);
}

/// What a [DockZone] is over.
enum DockZoneKind {
  /// A panel, or a group without one: a tab in the middle, a side near its edges.
  panel,

  /// The tabs of a group. Beside them it is the place behind the last one.
  tabs,

  /// The tabs of a closed side. The arrow keys have no row to go along there.
  closedTabs,

  /// An edge of everything.
  edge,
}

/// Places for tabs of [view], over [child].
class DockZone extends StatefulWidget {
  /// A zone of [kind].
  const DockZone({
    super.key,
    required this.view,
    required this.kind,
    this.group,
    this.side,
    this.isShown = true,
    required this.child,
  });

  /// The view that has the places.
  final DockPlaces view;

  /// What it is over.
  final DockZoneKind kind;

  /// The group; null at an edge.
  final int? group;

  /// The edge.
  final RawDockSide? side;

  /// Whether it can be seen. Behind another tab there is no place.
  final bool isShown;

  /// What is under it.
  final Widget child;

  @override
  State<DockZone> createState() => _DockZoneState();
}

class _DockZoneState extends State<DockZone> implements DragSpot {
  DragPage? _page;
  DockPlace? _place;
  // The panel that is here.
  String? _panel;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final page = DragPageScope.maybeOf(context);
    if (identical(page, _page)) return;
    _page?.removeSpot(this);
    _page = page?..spots.add(this);
  }

  @override
  void didUpdateWidget(DockZone oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Another place may lie under a pointer that rests.
    final dragging = _page?.dragging;
    if (_panel != null && dragging != null && dragging.follows) {
      dragging.follow();
    }
  }

  @override
  void dispose() {
    _page?.removeSpot(this);
    if (_panel case final panel?) {
      final view = widget.view;
      // The view is being built.
      scheduleMicrotask(() => view.show(panel, null));
    }
    super.dispose();
  }

  RenderBox? get _box => switch (mounted ? context.findRenderObject() : null) {
    final RenderBox box when box.attached && box.hasSize => box,
    _ => null,
  };

  String? _panelOf(DraggedThing thing) => switch (thing.taken) {
    final DockTab tab when identical(tab.view, widget.view) => tab.id,
    _ => null,
  };

  // The places in reading order.
  List<DockPlace> get _all => switch (widget.kind) {
    DockZoneKind.panel => [
      for (final side in const [
        RawDockSide.top,
        RawDockSide.start,
        null,
        RawDockSide.end,
        RawDockSide.bottom,
      ])
        _at(side),
    ],
    DockZoneKind.tabs || DockZoneKind.closedTabs => [_at(null)],
    DockZoneKind.edge => [(group: null, side: widget.side)],
  };

  DockPlace _at(RawDockSide? side) => (group: widget.group, side: side);

  @override
  bool takes(DraggedThing thing) {
    final panel = _panelOf(thing);
    if (panel == null || !widget.isShown) return false;
    if (thing.byKeys) {
      if (widget.kind == DockZoneKind.tabs) return false;
    } else if (thing case final NearSpot near
        when near.spotNear(thing.pointer) != null) {
      // A little beside its own row it still has its place there.
      return false;
    }
    return _all.any((place) => widget.view.canGo(panel, place));
  }

  void _go(String panel, DockPlace? place) {
    final isNew = panel != _panel;
    if (!isNew && place == _place) return;
    // The page says that it has come here.
    if (!isNew && place != null) {
      RawHaptics.of(context).selectionChanged?.call();
    }
    _panel = panel;
    _place = place;
    widget.view.show(panel, place);
  }

  @override
  void leave(DraggedThing thing) {
    final panel = _panel;
    _place = _panel = null;
    if (panel != null) widget.view.show(panel, null);
  }

  @override
  bool put(DraggedThing thing) {
    final (panel, place) = (_panel, _place);
    if (panel == null || place == null || !widget.view.canGo(panel, place)) {
      return false;
    }
    widget.view.bring(panel, place);
    return true;
  }

  // -- With a pointer ----------------------------------------------------

  // How near an edge of a panel the place is that side of it, as a share.
  static const double _reach = 0.25;

  @override
  void aim(DraggedThing thing, double seconds) {
    final box = _box, panel = _panelOf(thing);
    if (box == null || panel == null) return;
    final Offset(:dx, :dy) = box.globalToLocal(thing.pointer);
    final Size(:width, :height) = box.size;
    final (left, right) = _leftAndRight;
    final sides = [
      if (widget.kind == DockZoneKind.panel)
        for (final (side, away) in [
          (RawDockSide.top, dy / height),
          (left, dx / width),
          (right, 1 - dx / width),
          (RawDockSide.bottom, 1 - dy / height),
        ])
          if (away < _reach) (side, away),
    ]..sort((a, b) => a.$2.compareTo(b.$2));
    _go(
      panel,
      [
        for (final (side, _) in sides) _at(side),
        if (widget.kind == DockZoneKind.panel) _at(null) else ..._all,
      ].where((place) => widget.view.canGo(panel, place)).firstOrNull,
    );
  }

  (RawDockSide, RawDockSide) get _leftAndRight =>
      Directionality.of(context) == TextDirection.ltr
      ? (RawDockSide.start, RawDockSide.end)
      : (RawDockSide.end, RawDockSide.start);

  // Nothing in a panel scrolls for a tab over it.
  @override
  bool get hasScrolled => true;

  // -- With keys and a screen reader -------------------------------------

  // The places that [step] leads to, the nearest first. [from] is null for a tab
  // that comes from elsewhere.
  Iterable<DockPlace> _ahead(DockPlace? from, DragStep step) {
    final all = _all;
    final isOn = step == DragStep.next, isBack = step == DragStep.last;
    if (isOn || isBack) {
      final inOrder = isOn ? all : [...all.reversed];
      return from == null ? inOrder : inOrder.skip(inOrder.indexOf(from) + 1);
    }
    if (widget.kind != DockZoneKind.panel) return from == null ? all : const [];
    final (left, right) = _leftAndRight;
    final (way, back) = switch (step) {
      DragStep.up => (RawDockSide.top, RawDockSide.bottom),
      DragStep.down => (RawDockSide.bottom, RawDockSide.top),
      DragStep.left => (left, right),
      _ => (right, left),
    };
    if (from == null) return {_at(back), _at(null), _at(way), ...all};
    if (from.side == way) return const [];
    return [if (from.side == back) _at(null), _at(way)];
  }

  DockPlace? _next(DraggedThing thing, DockPlace? from, DragStep step) {
    final panel = _panelOf(thing);
    if (panel == null) return null;
    return _ahead(
      from,
      step,
    ).where((place) => widget.view.canGo(panel, place)).firstOrNull;
  }

  @override
  void enter(DraggedThing thing, DragStep step) {
    final panel = _panelOf(thing);
    if (panel != null) _go(panel, _next(thing, null, step));
  }

  @override
  bool step(DraggedThing thing, DragStep step) {
    final from = _place, panel = _panel;
    if (from == null || panel == null) return false;
    final to = _next(thing, from, step);
    if (to == null) return false;
    _go(panel, to);
    return true;
  }

  @override
  String? labelAfter(
    DraggedThing thing,
    DragStep step, {
    required bool enters,
  }) {
    final panel = _panelOf(thing);
    final to = _next(thing, enters ? null : _place, step);
    return panel == null || to == null ? null : widget.view.nameOf(panel, to);
  }

  @override
  String get placeLabel => switch ((_panel, _place)) {
    (final panel?, final place?) => widget.view.nameOf(panel, place),
    _ => '',
  };

  // Where a pointer is for that place, without the corners: from there the next
  // one is straight on.
  @override
  Rect? get placeRect {
    final box = _box, place = _place;
    if (box == null || place == null) return null;
    final Size(:width, :height) = box.size;
    final x = width * _reach, y = height * _reach;
    final (left, _) = _leftAndRight;
    return rectInView(
      box,
      widget.kind != DockZoneKind.panel
          ? null
          : switch (place.side) {
              null => Rect.fromLTRB(x, y, width - x, height - y),
              RawDockSide.top => Rect.fromLTRB(x, 0, width - x, y),
              RawDockSide.bottom => Rect.fromLTRB(
                x,
                height - y,
                width - x,
                height,
              ),
              final side when side == left => Rect.fromLTRB(
                0,
                y,
                x,
                height - y,
              ),
              _ => Rect.fromLTRB(width - x, y, width, height - y),
            },
    );
  }

  @override
  void reveal() {}

  @override
  Widget build(BuildContext context) => MetaData(
    metaData: this,
    behavior: HitTestBehavior.translucent,
    child: widget.child,
  );
}
