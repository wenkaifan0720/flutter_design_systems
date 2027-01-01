/// Lays out the panels of a RawDockLayout. Not exported.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

import '../backdrop_blur.dart' show RawPaintsNothing;
import '../dock_layout.dart';

/// A child of a [DockFrame] that is a panel.
typedef DockPanelSlot = ({String panel});

/// A child of a [DockFrame] that is the tabs of a group: a row over its panel, or
/// what is left of it while it is closed. The groups count in reading order.
typedef DockBarSlot = ({int bar});

/// A child of a [DockFrame] that fills a group without a panel.
typedef DockEmptySlot = ({int empty});

/// A child of a [DockFrame] that is a divider, over the gap it is for. They count
/// in reading order, those of a split before those in its areas.
typedef DockDividerSlot = ({int divider});

/// A child of a [DockFrame] over what is near an edge of it all, where a panel can
/// go to that side. It isn't over tabs.
typedef DockEdgeSlot = ({RawDockSide edge});

/// A group of a layout and where it is.
@immutable
class DockArea {
  /// The [group], laid out.
  const DockArea(
    this.group, {
    required this.isOpen,
    required this.bar,
    required this.body,
  });

  /// The group.
  final RawDockGroup group;

  /// Whether it shows a panel, and not only its tabs.
  final bool isOpen;

  /// Its tabs, and its panel: empty while it is closed.
  final Rect bar, body;

  /// All of it.
  Rect get rect => body.isEmpty
      ? bar
      : bar.isEmpty
      ? body
      : bar.expandToInclude(body);

  @override
  bool operator ==(Object other) =>
      other is DockArea &&
      other.group == group &&
      other.isOpen == isOpen &&
      other.bar == bar &&
      other.body == body;

  @override
  int get hashCode => Object.hash(group, bar, body);
}

/// The gap between two areas of a split.
@immutable
class DockGap {
  /// The gap between the areas [index] and [next] of the split at [path].
  const DockGap(
    this.path,
    this.index,
    this.next, {
    required this.axis,
    required this.rect,
    required this.sizes,
    required this.least,
  });

  /// The way to the split: the index of an area in each split on it.
  final List<int> path;

  /// The areas beside the gap. One between them is of panels that are gone.
  final int index, next;

  /// The axis of the split.
  final Axis axis;

  /// Where the gap is.
  final Rect rect;

  /// How large the areas of the split are; null for one that is closed or gone.
  final List<double?> sizes;

  /// How small they get.
  final List<double> least;

  /// The areas that the divider makes larger and smaller: the nearest open ones.
  /// Null if there is none at one side.
  (int, int)? get moves {
    final before = sizes.lastIndexWhere((size) => size != null, index);
    final after = sizes.indexWhere((size) => size != null, next);
    return before < 0 || after < 0 ? null : (before, after);
  }

  @override
  bool operator ==(Object other) =>
      other is DockGap &&
      listEquals(other.path, path) &&
      other.index == index &&
      other.next == next &&
      other.axis == axis &&
      other.rect == rect &&
      listEquals(other.sizes, sizes) &&
      listEquals(other.least, least);

  @override
  int get hashCode => Object.hash(Object.hashAll(path), index, axis, rect);
}

/// Where everything of a layout is.
@immutable
class DockPlan {
  /// The groups and the gaps.
  const DockPlan(this.areas, this.gaps);

  /// Nothing yet.
  static const empty = DockPlan([], []);

  /// The groups in reading order; null for one whose panels are gone.
  final List<DockArea?> areas;

  /// The gaps, in the order of their dividers.
  final List<DockGap> gaps;

  @override
  bool operator ==(Object other) =>
      other is DockPlan &&
      listEquals(other.areas, areas) &&
      listEquals(other.gaps, gaps);

  @override
  int get hashCode => Object.hash(Object.hashAll(areas), Object.hashAll(gaps));
}

/// An area in a split: how large it wants to be, its smallest size, and what is
/// left of it where even that doesn't fit. One that is closed is as large as its
/// tabs, and one that is held shrinks last.
typedef DockWish = ({
  double? extent,
  double flex,
  double least,
  double floor,
  bool isClosed,
  bool isHeld,
});

/// How large the areas of a split are in [room].
///
/// Those with an extent get it, as far as the others keep their least size. Where
/// not even the least sizes fit, all shrink alike.
List<double> dockSizes(double room, List<DockWish> wishes) {
  final sizes = [for (final wish in wishes) wish.floor];
  final open = [
    for (var i = 0; i < wishes.length; i++)
      if (!wishes[i].isClosed) i,
  ];
  if (open.isEmpty) return sizes;
  double sum(Iterable<int> which, double Function(int i) of) =>
      which.fold(0, (sum, i) => sum + of(i));
  double leastOf(int i) => wishes[i].least;
  final left = math.max<double>(
    0,
    room - wishes.fold(0, (sum, w) => w.isClosed ? sum + w.floor : sum),
  );

  if (sum(open, leastOf) >= left) {
    final floors = sum(open, (i) => wishes[i].floor);
    if (floors >= left) {
      for (final i in open) {
        sizes[i] = floors == 0 ? 0 : wishes[i].floor * left / floors;
      }
      return sizes;
    }
    var spare = left - floors;
    double more(int i) => wishes[i].least - wishes[i].floor;
    for (final some in [
      open.where((i) => wishes[i].isHeld),
      open.where((i) => !wishes[i].isHeld),
    ]) {
      final wanted = sum(some, more);
      if (wanted <= 0) continue;
      final given = math.min(spare, wanted);
      for (final i in some) {
        sizes[i] += more(i) * given / wanted;
      }
      spare -= given;
    }
    return sizes;
  }

  var shared = open.where((i) => wishes[i].extent == null).toList();
  // With nothing that grows, all do.
  final all = shared.isEmpty;
  if (all) shared = open;
  double flexOf(int i) => all ? math.max(1, wishes[i].extent!) : wishes[i].flex;
  final kept = [
    for (final i in open)
      if (!shared.contains(i)) i,
  ];
  for (final i in kept) {
    sizes[i] = math.max(wishes[i].extent!, wishes[i].least);
  }
  final wanted = sum(kept, (i) => sizes[i]);
  final over = wanted - (left - sum(shared, leastOf));
  if (over > 0) {
    final give = wanted - sum(kept, leastOf);
    for (final i in kept) {
      sizes[i] -= over * (sizes[i] - wishes[i].least) / give;
    }
  }
  var rest = left - sum(kept, (i) => sizes[i]);
  // Those that would get too little have their least size, the others share on.
  for (var sharing = shared; sharing.isNotEmpty;) {
    final flex = sum(sharing, flexOf);
    final small = [
      for (final i in sharing)
        if (rest * flexOf(i) / flex < wishes[i].least) i,
    ];
    if (small.isEmpty) {
      for (final i in sharing) {
        sizes[i] = rest * flexOf(i) / flex;
      }
      break;
    }
    for (final i in small) {
      rest -= sizes[i] = wishes[i].least;
    }
    sharing = [
      for (final i in sharing)
        if (!small.contains(i)) i,
    ];
  }
  return sizes;
}

/// A group of a layout, the axis of the split it is in, and whether it is open. In
/// a side that is closed as a whole none is, and the axis is that of the split
/// round the side.
typedef DockGroup = ({RawDockGroup group, Axis? around, bool isOpen});

/// What is to know of a layout before anything is laid out. `least` is the
/// smallest size of each panel that the app has.
extension DockNodes on RawDockNode {
  /// Whether anything of it is to be seen. Panels that are gone take no room.
  bool isSeen(Map<String, Size> least) => switch (this) {
    RawDockGroup(:final id, :final panels) =>
      id != null || panels.any(least.containsKey),
    RawDockSplit(:final children) => children.any((c) => c.isSeen(least)),
  };

  /// The groups in reading order.
  List<DockGroup> groups([Axis? around, bool isOpen = true]) {
    final opens = isOpen && (expanded || around == null);
    return switch (this) {
      final RawDockGroup group => [
        (group: group, around: around, isOpen: opens),
      ],
      RawDockSplit(:final axis, :final children) => [
        for (final child in children)
          ...child.groups(opens ? axis : around, opens),
      ],
    };
  }

  /// Whether [panel] is in an area with an extent: a side, which closes to its
  /// tabs. The others share the room, and one of them closed would leave a hole.
  bool isInSide(String panel) => switch (this) {
    RawDockGroup() => false,
    RawDockSplit(:final children) => children.any(
      (child) =>
          child.groups().any((own) => own.group.panels.contains(panel)) &&
          (child.extent != null || child.isInSide(panel)),
    ),
  };

  /// The axis of each gap, and the index of the group before it. A split's own
  /// come before those in its areas.
  List<(Axis, int)> gaps(
    Map<String, Size> least, [
    int first = 0,
    bool isRoot = true,
  ]) {
    final node = this;
    if (node is! RawDockSplit || !isRoot && !expanded) return const [];
    final own = <(Axis, int)>[], inner = <(Axis, int)>[];
    var isFirst = true;
    for (final child in node.children) {
      if (child.isSeen(least)) {
        if (!isFirst) own.add((node.axis, first - 1));
        isFirst = false;
        inner.addAll(child.gaps(least, first, false));
      }
      first += child.groups().length;
    }
    return [...own, ...inner];
  }

  /// How wide or high it is at least, along [way], with a [gap] between two areas
  /// and tabs [bar] high. What is closed counts for nothing.
  double leastAlong(
    Axis way,
    Map<String, Size> least, {
    required double gap,
    double bar = 0,
    bool isRoot = true,
  }) {
    if (!isRoot && !expanded) return 0;
    switch (this) {
      case final RawDockGroup group:
        final Size(:width, :height) = dockLeast(group, least);
        return way == Axis.horizontal ? width : height + bar;
      case RawDockSplit(:final axis, :final children):
        final sizes = [
          for (final child in children)
            if (child.isSeen(least))
              child.leastAlong(way, least, gap: gap, bar: bar, isRoot: false),
        ];
        if (sizes.isEmpty) return 0;
        return axis == way
            ? sizes.fold(gap * (sizes.length - 1), (a, b) => a + b)
            : sizes.reduce(math.max);
    }
  }
}

/// The smallest size of a group, without its tabs: that of its largest panel, so
/// that another tab changes nothing.
Size dockLeast(RawDockGroup group, Map<String, Size> least) {
  var size = Size.zero;
  for (final panel in group.panels) {
    final own = least[panel] ?? Size.zero;
    size = Size(
      math.max(size.width, own.width),
      math.max(size.height, own.height),
    );
  }
  return size;
}

/// The panel that [group] shows of those in [least]: the selected one, or the
/// first.
String? dockShown(RawDockGroup group, Map<String, Size> least) {
  if (group.selected case final selected?
      when group.panels.contains(selected) && least.containsKey(selected)) {
    return selected;
  }
  return group.panels.where(least.containsKey).firstOrNull;
}

/// The [layout] with the divider in [gap] moved, so that the area it makes larger
/// is [size] large.
///
/// An area with an extent gets another one. Those that share the room share it in
/// another way.
RawDockLayout dockResized(RawDockLayout layout, DockGap gap, double size) {
  final (before, after) = gap.moves!;
  final sizes = [...gap.sizes];
  sizes[after] = sizes[before]! + sizes[after]! - size;
  sizes[before] = size;

  List<RawDockNode> resized(List<RawDockNode> areas) {
    final sharing = [
      for (final (i, area) in areas.indexed)
        if (sizes[i] != null && area.extent == null) i,
    ];
    final room = sharing.fold<double>(0, (sum, i) => sum + sizes[i]!);
    final flex = sharing.fold<double>(0, (sum, i) => sum + areas[i].flex);
    return [
      for (final (i, area) in areas.indexed)
        if (sizes[i] case final size?)
          if (area.extent == null)
            _copied(
              area,
              flex: room == 0 ? area.flex : math.max(0.001, size * flex / room),
            )
          else if (sharing.isEmpty || i == before || i == after)
            _copied(area, extent: size)
          else
            area
        else
          area,
    ];
  }

  return RawDockLayout(
    _changedAt(layout.root, gap.path, resized),
    front: layout.front,
  );
}

/// The [layout] after Enter on the divider in [gap]: the side next to it closed to
/// its tabs, or open again as it was. Null if there is no side next to it.
RawDockLayout? dockToggled(
  RawDockLayout layout,
  DockGap gap,
  Map<String, Size> least,
) {
  final areas = dockAreas(layout.root, gap.path);
  for (final i in [gap.index, gap.next]) {
    final side = areas[i], groups = side.groups();
    if (side.extent == null) continue;
    final isOpening = !side.expanded;
    final front = isOpening
        ? [
            ...groups.where((own) => own.isOpen),
            ...groups,
          ].map((own) => dockShown(own.group, least)).nonNulls.firstOrNull
        : groups.any((own) => own.group.panels.contains(layout.front))
        ? null
        : layout.front;
    return RawDockLayout(
      _changedAt(layout.root, gap.path, (areas) {
        return [...areas]..[i] = _copied(side, expanded: isOpening);
      }),
      front: front,
    );
  }
  return null;
}

/// The areas of the split at [path] in [root].
List<RawDockNode> dockAreas(RawDockNode root, List<int> path) {
  var split = root as RawDockSplit;
  for (final i in path) {
    split = split.children[i] as RawDockSplit;
  }
  return split.children;
}

// [node] with other areas in the split at [path].
RawDockNode _changedAt(
  RawDockNode node,
  List<int> path,
  List<RawDockNode> Function(List<RawDockNode> areas) change,
) {
  final split = node as RawDockSplit, areas = split.children;
  return _copied(
    split,
    children: path.isEmpty
        ? change(areas)
        : [
            for (final (i, area) in areas.indexed)
              i == path.first
                  ? _changedAt(area, path.sublist(1), change)
                  : area,
          ],
  );
}

RawDockNode _copied(
  RawDockNode node, {
  double? extent,
  double? flex,
  bool? expanded,
  List<RawDockNode>? children,
}) => switch (node) {
  final RawDockGroup group => RawDockGroup(
    group.panels,
    id: group.id,
    selected: group.selected,
    expanded: expanded ?? group.expanded,
    extent: extent ?? group.extent,
    flex: flex ?? group.flex,
  ),
  final RawDockSplit split => RawDockSplit(
    axis: split.axis,
    children: children ?? split.children,
    expanded: expanded ?? split.expanded,
    extent: extent ?? split.extent,
    flex: flex ?? split.flex,
  ),
};

/// Shows the panels in its children where a layout has them.
///
/// All panels are its children for as long as they are open, whether they can be
/// seen or not, and in the same order. So one that moves keeps its state. Those
/// behind another tab or in a closed group aren't laid out.
class DockFrame extends MultiChildRenderObjectWidget {
  /// Each of [children] is a [DockChild].
  const DockFrame({
    super.key,
    required this.layout,
    required this.held,
    required this.least,
    required this.gap,
    required this.hitExtent,
    required this.textDirection,
    required this.onPlan,
    required super.children,
  });

  /// The layout. As it changes, only the panels are laid out anew, and nothing is
  /// built.
  final ValueListenable<RawDockLayout> layout;

  /// The panel with the focus. Its group shrinks last, as the keyboard comes up.
  final ValueListenable<String?> held;

  /// The smallest size of each panel. One that isn't in it is gone.
  final Map<String, Size> least;

  /// The room between two areas, and how large the divider over it is.
  final double gap, hitExtent;

  /// The direction of a split from side to side.
  final TextDirection textDirection;

  /// Called after a frame in which something has another place.
  final ValueChanged<DockPlan> onPlan;

  @override
  MultiChildRenderObjectElement createElement() => _DockFrameElement(this);

  @override
  RenderDockFrame createRenderObject(BuildContext context) =>
      RenderDockFrame._(layout, held).._set(this);

  @override
  void updateRenderObject(BuildContext context, RenderDockFrame renderObject) =>
      renderObject
        ..arrangement = layout
        ..held = held
        .._set(this);
}

// Widget tests see only what is shown, as in an Offstage.
class _DockFrameElement extends MultiChildRenderObjectElement {
  _DockFrameElement(DockFrame super.widget);

  @override
  void debugVisitOnstageChildren(ElementVisitor visitor) {
    final shown = (renderObject as RenderDockFrame)._shown;
    for (final child in children) {
      if (shown.contains(child.renderObject)) visitor(child);
    }
  }
}

/// Says what its child is in a [DockFrame].
class DockChild extends ParentDataWidget<DockChildData> {
  /// The child for [slot]: a [DockPanelSlot], [DockBarSlot], [DockDividerSlot] or
  /// another one of those above.
  const DockChild({super.key, required this.slot, required super.child});

  /// What it is.
  final Object slot;

  @override
  void applyParentData(RenderObject renderObject) {
    final data = renderObject.parentData! as DockChildData;
    if (data.slot == slot) return;
    data.slot = slot;
    renderObject.parent?.markNeedsLayout();
  }

  @override
  Type get debugTypicalAncestorWidgetClass => DockFrame;
}

/// The place of a child of a [DockFrame].
class DockChildData extends ContainerBoxParentData<RenderBox> {
  /// See [DockChild.slot].
  Object? slot;
}

/// The render object of a [DockFrame].
class RenderDockFrame extends RenderBox
    with
        ContainerRenderObjectMixin<RenderBox, DockChildData>,
        RenderBoxContainerDefaultsMixin<RenderBox, DockChildData>
    implements RawPaintsNothing {
  RenderDockFrame._(this._arrangement, this._held);

  ValueListenable<RawDockLayout> _arrangement;

  /// See [DockFrame.layout].
  set arrangement(ValueListenable<RawDockLayout> value) {
    if (value == _arrangement) return;
    if (attached) _arrangement.removeListener(markNeedsLayout);
    _arrangement = value;
    if (attached) _arrangement.addListener(markNeedsLayout);
    markNeedsLayout();
  }

  ValueListenable<String?> _held;

  /// See [DockFrame.held].
  set held(ValueListenable<String?> value) {
    if (value == _held) return;
    if (attached) _held.removeListener(markNeedsLayout);
    _held = value;
    if (attached) _held.addListener(markNeedsLayout);
    markNeedsLayout();
  }

  Map<String, Size> _least = const {};
  double _gap = 0, _hitExtent = 0;
  TextDirection _direction = TextDirection.ltr;
  late ValueChanged<DockPlan> _onPlan;

  void _set(DockFrame widget) {
    _onPlan = widget.onPlan;
    if (mapEquals(widget.least, _least) &&
        widget.gap == _gap &&
        widget.hitExtent == _hitExtent &&
        widget.textDirection == _direction) {
      return;
    }
    _least = widget.least;
    _gap = widget.gap;
    _hitExtent = widget.hitExtent;
    _direction = widget.textDirection;
    markNeedsLayout();
  }

  /// Where everything is.
  DockPlan get plan => _plan;
  DockPlan _plan = DockPlan.empty;

  // The children that have a place.
  final Set<RenderBox> _shown = {};

  // The place of each panel that is larger than that, as it has its least size.
  final Map<RenderObject, Rect> _cut = {};

  // How high the tabs of each group are, or how wide in a closed one at a side.
  // They are known only when the tabs are laid out, so the last ones count first.
  final List<double> _bars = [];

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    _arrangement.addListener(markNeedsLayout);
    _held.addListener(markNeedsLayout);
  }

  @override
  void detach() {
    _arrangement.removeListener(markNeedsLayout);
    _held.removeListener(markNeedsLayout);
    super.detach();
  }

  @override
  void setupParentData(RenderBox child) {
    if (child.parentData is! DockChildData) child.parentData = DockChildData();
  }

  @override
  Size computeDryLayout(BoxConstraints constraints) => constraints.biggest;

  @override
  void performLayout() {
    assert(
      constraints.hasBoundedWidth && constraints.hasBoundedHeight,
      'Panels that dock fill the room they have, which needs an end: put them in '
      'an Expanded or a SizedBox, and not in a scroll view.',
    );
    size = constraints.biggest;
    final children = <Object?, RenderBox>{};
    for (var child = firstChild; child != null; child = childAfter(child)) {
      children[(child.parentData! as DockChildData).slot] = child;
    }
    _shown.clear();
    _cut.clear();
    var pass = _Pass(this, children);
    for (var i = 0; !pass.run() && i < 3; i++) {
      pass = _Pass(this, children);
    }

    void show(Object slot, Rect rect, [Size least = Size.zero]) {
      final child = children[slot];
      if (child == null) return;
      final size = Size(
        math.max(rect.width, least.width),
        math.max(rect.height, least.height),
      );
      // One without room is laid out too: the focus can go to it, and then it
      // gets some.
      child.layout(BoxConstraints.tight(size));
      if (rect.isEmpty) return;
      (child.parentData! as DockChildData).offset =
          _direction == TextDirection.ltr
          ? rect.topLeft
          : Offset(rect.right - size.width, rect.top);
      if (size != rect.size) _cut[child] = rect;
      _shown.add(child);
    }

    for (final (i, area) in pass.areas.indexed) {
      if (area == null) continue;
      final bar = children[(bar: i)];
      if (bar != null && !area.bar.isEmpty) {
        (bar.parentData! as DockChildData).offset = area.bar.topLeft;
        _shown.add(bar);
      }
      if (!area.isOpen) continue;
      if (dockShown(area.group, _least) case final panel?) {
        show((panel: panel), area.body, _least[panel]!);
      } else {
        show((empty: i), area.body);
      }
    }
    for (final (i, gap) in pass.gaps.indexed) {
      final more = math.max<double>(0, _hitExtent - _gap) / 2;
      show(
        (divider: i),
        gap.axis == Axis.horizontal
            ? Rect.fromLTRB(
                gap.rect.left - more,
                gap.rect.top,
                gap.rect.right + more,
                gap.rect.bottom,
              )
            : Rect.fromLTRB(
                gap.rect.left,
                gap.rect.top - more,
                gap.rect.right,
                gap.rect.bottom + more,
              ),
      );
    }

    for (final side in RawDockSide.values) {
      final isAcross = side.axis == Axis.horizontal;
      final reach = math.min<double>(
        24,
        (isAcross ? size.width : size.height) / 8,
      );
      final isFirst = side == RawDockSide.start || side == RawDockSide.top;
      show(
        (edge: side),
        pass._placed(
          isAcross
              ? Rect.fromLTWH(
                  isFirst ? 0 : size.width - reach,
                  0,
                  reach,
                  size.height,
                )
              : Rect.fromLTWH(
                  0,
                  isFirst ? 0 : size.height - reach,
                  size.width,
                  reach,
                ),
        ),
      );
    }

    final plan = DockPlan(pass.areas, pass.gaps);
    if (plan == _plan) return;
    _plan = plan;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (attached) _onPlan(_plan);
    }, debugLabel: 'DockFrame.onPlan');
  }

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) {
    for (var child = lastChild; child != null; child = childBefore(child)) {
      if (!_shown.contains(child)) continue;
      if (_cut[child] case final cut? when !cut.contains(position)) continue;
      if ((child.parentData! as DockChildData).slot is DockEdgeSlot &&
          _plan.areas.any((area) => area?.bar.contains(position) ?? false)) {
        continue;
      }
      final box = child;
      final isHit = result.addWithPaintOffset(
        offset: (box.parentData! as DockChildData).offset,
        position: position,
        hitTest: (result, at) => box.hitTest(result, position: at),
      );
      if (isHit) return true;
    }
    return false;
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    for (var child = firstChild; child != null; child = childAfter(child)) {
      if (!_shown.contains(child)) continue;
      final box = child, at = (child.parentData! as DockChildData).offset;
      if (_cut[child] case final cut?) {
        context.pushClipRect(
          needsCompositing,
          offset,
          cut,
          (context, offset) => context.paintChild(box, offset + at),
        );
      } else {
        context.paintChild(box, offset + at);
      }
    }
  }

  @override
  Rect? describeApproximatePaintClip(RenderObject child) => _cut[child];

  @override
  void visitChildrenForSemantics(RenderObjectVisitor visitor) {
    for (var child = firstChild; child != null; child = childAfter(child)) {
      if (_shown.contains(child)) visitor(child);
    }
  }
}

// One go at a layout, with the sizes of the tabs as they were.
class _Pass {
  _Pass(this.frame, this.children);

  final RenderDockFrame frame;
  final Map<Object?, RenderBox> children;
  final List<DockArea?> areas = [];
  final List<DockGap> gaps = [];
  bool _isRight = true;

  Map<String, Size> get _least => frame._least;

  // False if the tabs have other sizes than they had.
  bool run() {
    final root = frame._arrangement.value.root, rect = Offset.zero & frame.size;
    if (root is RawDockGroup || root.isSeen(_least)) {
      _arrange(root, rect, const [], null);
    } else {
      // Nothing is left of it: as one group without a panel.
      areas.add(
        DockArea(
          const RawDockGroup([]),
          isOpen: true,
          bar: Rect.zero,
          body: rect,
        ),
      );
    }
    return _isRight;
  }

  double _barOf(int group) =>
      group < frame._bars.length ? frame._bars[group] : 0;

  // The smallest size of [node] in a split along [axis], and what is left of it
  // where that doesn't fit. Its first group is the one at [first].
  (Size, Size) _measured(RawDockNode node, Axis axis, int first) {
    if (!node.expanded) {
      var bar = 0.0;
      for (var i = first; i < first + node.groups().length; i++) {
        bar = math.max(bar, _barOf(i));
      }
      final strip = axis == Axis.horizontal ? Size(bar, 0) : Size(0, bar);
      return (strip, strip);
    }
    switch (node) {
      case final RawDockGroup group:
        final bar = _barOf(first);
        final own = dockLeast(group, _least);
        return (Size(own.width, own.height + bar), Size(0, bar));
      case final RawDockSplit split:
        Size joined(Size a, Size b) => split.axis == Axis.horizontal
            ? Size(a.width + b.width, math.max(a.height, b.height))
            : Size(math.max(a.width, b.width), a.height + b.height);
        final gap = split.axis == Axis.horizontal
            ? Size(frame._gap, 0)
            : Size(0, frame._gap);
        var least = Size.zero, floor = Size.zero, isFirst = true;
        for (final child in split.children) {
          if (child.isSeen(_least)) {
            final own = _measured(child, split.axis, first);
            if (!isFirst) {
              (least, floor) = (joined(least, gap), joined(floor, gap));
            }
            (least, floor) = (joined(least, own.$1), joined(floor, own.$2));
            isFirst = false;
          }
          first += child.groups().length;
        }
        return (least, floor);
    }
  }

  // From the start side, as if text went from left to right.
  void _arrange(RawDockNode node, Rect rect, List<int> path, Axis? axis) {
    if (axis != null && !node.expanded) return _closed(node, rect, axis);
    switch (node) {
      case final RawDockGroup group:
        _group(group, rect);
      case final RawDockSplit split:
        _split(split, rect, path);
    }
  }

  // Remembers how thick the tabs of a group are.
  void _isAsThick(int index, double extent) {
    while (frame._bars.length <= index) {
      frame._bars.add(0);
    }
    if (frame._bars[index] == extent) return;
    frame._bars[index] = extent;
    _isRight = false;
  }

  void _group(RawDockGroup group, Rect rect) {
    final index = areas.length, bar = children[(bar: index)];
    bar?.layout(
      BoxConstraints(
        minWidth: rect.width,
        maxWidth: rect.width,
        maxHeight: frame.size.height,
      ),
      parentUsesSize: true,
    );
    final height = bar?.size.height ?? 0;
    _isAsThick(index, height);
    final top = rect.top + height;
    areas.add(
      DockArea(
        group,
        isOpen: true,
        bar: _placed(Rect.fromLTWH(rect.left, rect.top, rect.width, height)),
        body: rect.bottom > top
            ? _placed(Rect.fromLTRB(rect.left, top, rect.right, rect.bottom))
            : Rect.zero,
      ),
    );
  }

  // A group, or a whole side, of which only the tabs are left: those of its groups
  // one behind the other, and the last ones have what is left of the room.
  void _closed(RawDockNode node, Rect rect, Axis axis) {
    final isStrip = axis == Axis.horizontal, groups = node.groups();
    final run = isStrip ? rect.height : rect.width;
    final seen = groups.where((own) => own.group.isSeen(_least)).length;
    BoxConstraints box(double least, double most, double across) => isStrip
        ? BoxConstraints(
            minHeight: least,
            maxHeight: most,
            minWidth: across,
            maxWidth: frame.size.width,
          )
        : BoxConstraints(
            minWidth: least,
            maxWidth: most,
            minHeight: across,
            maxHeight: frame.size.height,
          );
    var at = 0.0, thickness = 0.0, n = 0;
    final bars = <(RenderBox, double, double)>[];
    for (final (:group, around: _, isOpen: _) in groups) {
      final index = areas.length, bar = children[(bar: index)];
      if (bar == null || !group.isSeen(_least)) {
        areas.add(null);
        continue;
      }
      final left = math.max<double>(0, run - at), isLast = ++n == seen;
      bar.layout(
        box(isLast ? left : 0, isLast ? left : left / (seen - n + 1), 0),
        parentUsesSize: true,
      );
      final Size(:width, :height) = bar.size;
      final (long, thick) = isStrip ? (height, width) : (width, height);
      _isAsThick(index, thick);
      thickness = math.max(thickness, thick);
      bars.add((bar, long, thick));
      areas.add(
        DockArea(
          group,
          isOpen: false,
          bar: _placed(
            isStrip
                ? Rect.fromLTWH(rect.left, rect.top + at, rect.width, long)
                : Rect.fromLTWH(rect.left + at, rect.top, long, rect.height),
          ),
          body: Rect.zero,
        ),
      );
      at += long;
    }
    // All of a side are as thick as its thickest.
    for (final (bar, long, thick) in bars) {
      if (thick == thickness) continue;
      bar.layout(box(long, long, thickness), parentUsesSize: true);
    }
  }

  void _split(RawDockSplit split, Rect rect, List<int> path) {
    final isRow = split.axis == Axis.horizontal;
    final parts = split.children, gap = frame._gap, held = frame._held.value;
    final seen = <int>[], wishes = <DockWish>[];
    var first = areas.length;
    for (final (i, part) in parts.indexed) {
      final groups = part.groups();
      if (part.isSeen(_least)) {
        final (least, floor) = _measured(part, split.axis, first);
        seen.add(i);
        wishes.add((
          extent: part.extent,
          flex: part.flex,
          least: isRow ? least.width : least.height,
          floor: isRow ? floor.width : floor.height,
          isClosed: !part.expanded,
          isHeld:
              held != null &&
              groups.any((own) => own.group.panels.contains(held)),
        ));
      }
      first += groups.length;
    }
    final run = isRow ? rect.width : rect.height;
    final sizes = dockSizes(math.max(0, run - gap * (seen.length - 1)), wishes);
    final open = List<double?>.filled(parts.length, null);
    final least = List<double>.filled(parts.length, 0);
    for (final (n, i) in seen.indexed) {
      if (!wishes[n].isClosed) open[i] = sizes[n];
      least[i] = wishes[n].least;
    }

    final rects = <int, Rect>{};
    var at = isRow ? rect.left : rect.top;
    for (final (n, i) in seen.indexed) {
      if (n > 0) {
        gaps.add(
          DockGap(
            path,
            seen[n - 1],
            i,
            axis: split.axis,
            rect: _placed(
              isRow
                  ? Rect.fromLTWH(at, rect.top, gap, rect.height)
                  : Rect.fromLTWH(rect.left, at, rect.width, gap),
            ),
            sizes: open,
            least: least,
          ),
        );
        at += gap;
      }
      rects[i] = isRow
          ? Rect.fromLTWH(at, rect.top, sizes[n], rect.height)
          : Rect.fromLTWH(rect.left, at, rect.width, sizes[n]);
      at += sizes[n];
    }
    for (final (i, part) in parts.indexed) {
      if (rects[i] case final rect?) {
        _arrange(part, rect, [...path, i], split.axis);
      } else {
        areas.addAll([for (final _ in part.groups()) null]);
      }
    }
  }

  Rect _placed(Rect rect) => frame._direction == TextDirection.ltr
      ? rect
      : Rect.fromLTWH(
          frame.size.width - rect.right,
          rect.top,
          rect.width,
          rect.height,
        );
}
