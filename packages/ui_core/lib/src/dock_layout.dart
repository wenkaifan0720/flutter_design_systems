/// Where the panels of a window are, for a `RawDockView`.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart' show Axis;

/// A side of a group of panels, or of all of them.
///
/// {@category Layout}
enum RawDockSide {
  /// The left, or the right in right-to-left text.
  start(Axis.horizontal),

  /// The top.
  top(Axis.vertical),

  /// The right, or the left in right-to-left text.
  end(Axis.horizontal),

  /// The bottom.
  bottom(Axis.vertical);

  const RawDockSide(this.axis);

  /// The axis of a split that has something at this side.
  final Axis axis;
}

/// An area of a [RawDockLayout]: a [RawDockGroup] of panels, or a [RawDockSplit]
/// into more areas.
///
/// {@category Layout}
@immutable
sealed class RawDockNode {
  const RawDockNode({this.extent, this.flex = 1})
    : assert(extent == null || extent >= 0),
      assert(flex > 0);

  /// Its width in a split from side to side, or its height in one from top to
  /// bottom, which it keeps when the window grows. Null shares what the others
  /// leave, by [flex].
  final double? extent;

  /// How much it gets of the room that the areas without an [extent] share.
  final double flex;

  // It with another size.
  RawDockNode _sized(double? extent, double flex);

  Map<String, Object?> _toJson();

  Map<String, Object?> get _sizeToJson => {
    'extent': ?extent,
    if (extent == null && flex != 1) 'flex': flex,
  };
}

/// Areas of a [RawDockLayout] side by side, or one below the other, with a divider
/// between.
///
/// {@category Layout}
class RawDockSplit extends RawDockNode {
  /// The [children] along [axis].
  const RawDockSplit({
    this.axis = Axis.horizontal,
    required this.children,
    super.extent,
    super.flex,
  });

  /// Whether the areas are side by side ([Axis.horizontal]) or one below the
  /// other.
  final Axis axis;

  /// The areas, from the start or from the top.
  final List<RawDockNode> children;

  @override
  RawDockSplit _sized(double? extent, double flex) =>
      RawDockSplit(axis: axis, children: children, extent: extent, flex: flex);

  @override
  Map<String, Object?> _toJson() => {
    'axis': axis.name,
    'children': [for (final child in children) child._toJson()],
    ..._sizeToJson,
  };

  @override
  bool operator ==(Object other) =>
      other is RawDockSplit &&
      other.axis == axis &&
      other.extent == extent &&
      other.flex == flex &&
      listEquals(other.children, children);

  @override
  int get hashCode => Object.hash(axis, extent, flex, Object.hashAll(children));

  @override
  String toString() => 'RawDockSplit(${axis.name}, $children)';
}

/// Panels of a [RawDockLayout] in one place, one of them shown and each with its
/// tab.
///
/// {@category Layout}
class RawDockGroup extends RawDockNode {
  /// A group of the panels with the ids [panels].
  const RawDockGroup(
    this.panels, {
    this.id,
    this.selected,
    this.expanded = true,
    super.extent,
    super.flex,
  });

  /// The ids of the panels, in the order of their tabs.
  final List<String> panels;

  /// A name to find the group by ([RawDockLayout.put]), other than any panel's.
  /// A group with one stays when its last panel goes; one without goes too.
  final String? id;

  /// The panel that is shown. Null, or one that isn't in [panels], shows the
  /// first.
  final String? selected;

  /// Whether the group is open. One that is closed shows only its tabs, and
  /// keeps its size for when it opens.
  final bool expanded;

  String? get _shown =>
      panels.contains(selected) ? selected : panels.firstOrNull;

  RawDockGroup _with({
    List<String>? panels,
    String? selected,
    bool? expanded,
  }) => RawDockGroup(
    panels ?? this.panels,
    id: id,
    selected: selected ?? _shown,
    expanded: expanded ?? this.expanded,
    extent: extent,
    flex: flex,
  );

  // It without [panel]. The next tab is shown then, or the one before.
  RawDockGroup _without(String panel) {
    final at = panels.indexOf(panel);
    if (at < 0) return this;
    final left = [...panels]..removeAt(at);
    return _with(
      panels: left,
      selected: panel != _shown || left.isEmpty
          ? null
          : left[math.min(at, left.length - 1)],
    );
  }

  @override
  RawDockGroup _sized(double? extent, double flex) => RawDockGroup(
    panels,
    id: id,
    selected: selected,
    expanded: expanded,
    extent: extent,
    flex: flex,
  );

  @override
  Map<String, Object?> _toJson() => {
    'panels': panels,
    'id': ?id,
    'selected': ?_shown,
    if (!expanded) 'expanded': false,
    ..._sizeToJson,
  };

  @override
  bool operator ==(Object other) =>
      other is RawDockGroup &&
      listEquals(other.panels, panels) &&
      other.id == id &&
      other._shown == _shown &&
      other.expanded == expanded &&
      other.extent == extent &&
      other.flex == flex;

  @override
  int get hashCode =>
      Object.hash(Object.hashAll(panels), id, _shown, expanded, extent, flex);

  @override
  String toString() =>
      'RawDockGroup(${[?id, panels.join(', ')].join(': ')}'
      '${expanded ? '' : ', closed'})';
}

/// Where the panels of a window are: which of them are open, in which groups, and
/// how large these are.
///
/// Your app keeps it and gives it to a `RawDockView`, which returns a new one when
/// people move, close or resize something. Each method returns a new one too, so
/// that the last one is there to go back to. Two with the same content are equal.
///
/// A panel is a text of your app's, such as 'comments' or the id of a document,
/// and is in it once at most.
///
/// ```dart
/// const layout = RawDockLayout(
///   RawDockSplit(
///     children: [
///       RawDockGroup(['files'], extent: 240),
///       RawDockGroup(['readme'], id: 'middle'),
///     ],
///   ),
/// );
/// final opened = layout.put('licence', near: 'middle');
/// final saved = jsonEncode(opened);
/// ```
///
/// {@category Layout}
@immutable
class RawDockLayout {
  /// The panels as [root] has them.
  const RawDockLayout(this.root, {this.front});

  /// The layout that [toJson] wrote. What it doesn't know it passes over, and it
  /// throws a [FormatException] if [json] is no layout at all.
  factory RawDockLayout.fromJson(Map<String, Object?> json) {
    final root = _read(json['root'], {});
    if (root == null) throw FormatException('No layout of panels', json);
    return const RawDockLayout(RawDockGroup([]))
        ._to(root, switch (json['front']) {
          final String front => front,
          _ => null,
        });
  }

  /// All of it: one group, or a split.
  final RawDockNode root;

  /// The panel that was opened or selected last. A window that is too narrow for
  /// more than one group shows this one; null is the first.
  final String? front;

  /// The ids of the panels that are open, in reading order, with those behind
  /// another tab or in a closed group.
  Set<String> get panels => {for (final group in _groups) ...group.panels};

  /// The group in which [panel] is; null if it isn't open.
  RawDockGroup? groupOf(String panel) {
    for (final group in _groups) {
      if (group.panels.contains(panel)) return group;
    }
    return null;
  }

  Iterable<RawDockGroup> get _groups => _groupsIn(root);

  // The group that has the panel [name], or that is called so.
  RawDockGroup? _find(String? name) {
    if (name == null) return null;
    final group = groupOf(name);
    if (group != null) return group;
    for (final group in _groups) {
      if (group.id == name) return group;
    }
    return null;
  }

  /// Opens [panel], or moves it if it is open, and shows it.
  ///
  /// [near] is a panel or the [RawDockGroup.id] of a group. Without a [side] the
  /// panel becomes a tab there: behind that panel, last in that group, or at
  /// [index], counted without the panel itself. With a [side] it gets an area
  /// of its own beside that group, or without [near] at the edge of all of them,
  /// [extent] wide or high; null shares the room.
  ///
  /// A [near] that isn't open counts as none. Without both, the panel goes to the
  /// first group with an id, or to the first of all.
  RawDockLayout put(
    String panel, {
    String? near,
    RawDockSide? side,
    int? index,
    double? extent,
  }) {
    final beside = _find(near);
    if (side != null) return _split(panel, beside, side, extent);
    final to =
        beside ??
        groupOf(panel) ??
        _groups.where((group) => group.id != null).firstOrNull ??
        _groups.first;
    final others = [
      for (final other in to.panels)
        if (other != panel) other,
    ];
    final behind = near == null ? -1 : others.indexOf(near),
        was = to.panels.indexOf(panel);
    final at = switch (index) {
      final index? => index.clamp(0, others.length),
      null when behind >= 0 => behind + 1,
      null when was >= 0 => was,
      null => others.length,
    };
    return _changed(
      (group) => identical(group, to)
          ? group._with(
              panels: [...others.take(at), panel, ...others.skip(at)],
              selected: panel,
              expanded: true,
            )
          : group._without(panel),
      front: panel,
    );
  }

  RawDockLayout _split(
    String panel,
    RawDockGroup? beside,
    RawDockSide side,
    double? extent,
  ) {
    final part = RawDockGroup([panel], extent: extent);
    final isFirst = side == RawDockSide.start || side == RawDockSide.top;
    RawDockSplit split(RawDockNode rest, double? extent, double flex) =>
        RawDockSplit(
          axis: side.axis,
          children: isFirst ? [part, rest] : [rest, part],
          extent: extent,
          flex: flex,
        );
    // Alone there, it has all of the room already.
    bool isAlone(Iterable<RawDockGroup> groups) =>
        groups.every((g) => g.id == null && g.panels.every((p) => p == panel));
    if (isAlone(beside == null ? _groups : [beside])) return select(panel);
    if (beside == null) {
      final rest = _mapped(root, (group) => group._without(panel));
      return _to(split(rest._sized(null, 3), null, 1), panel);
    }
    return _changed((group) {
      final rest = group._without(panel);
      return identical(group, beside)
          ? split(rest._sized(null, 1), group.extent, group.flex)
          : rest;
    }, front: panel);
  }

  /// Closes [panel]. The tab behind it is shown then, or the one before.
  RawDockLayout remove(String panel) {
    final group = groupOf(panel);
    return group == null
        ? this
        : _changed(
            (group) => group._without(panel),
            front: front == panel ? group._without(panel)._shown : front,
          );
  }

  /// Shows [panel]: selects its tab, and opens its group if that is closed.
  RawDockLayout select(String panel) => _changed(
    (group) => group.panels.contains(panel)
        ? group._with(selected: panel, expanded: true)
        : group,
    front: panel,
  );

  /// Closes the group of [panel], or the one with that [RawDockGroup.id], to its
  /// tabs. [select] opens it again.
  RawDockLayout collapse(String panel) {
    final closed = _find(panel);
    return _changed(
      (group) =>
          identical(group, closed) ? group._with(expanded: false) : group,
      front: (closed?.panels.contains(front) ?? false) ? null : front,
    );
  }

  RawDockLayout _changed(
    RawDockNode Function(RawDockGroup group) change, {
    required String? front,
  }) => _to(_mapped(root, change), front);

  // The layout with [root] and [front], or this one if it is the same.
  RawDockLayout _to(RawDockNode root, String? front) {
    final tidy = _tidy(root) ?? const RawDockGroup([]);
    final isOpen = _groupsIn(tidy).any((group) => group.panels.contains(front));
    final to = RawDockLayout(tidy, front: isOpen ? front : null);
    return to == this ? this : to;
  }

  /// The layout as JSON, for `jsonEncode`.
  Map<String, Object?> toJson() => {
    'version': 1,
    'root': root._toJson(),
    'front': ?front,
  };

  @override
  bool operator ==(Object other) =>
      other is RawDockLayout && other.root == root && other.front == front;

  @override
  int get hashCode => Object.hash(root, front);

  @override
  String toString() => 'RawDockLayout($root, front: $front)';
}

Iterable<RawDockGroup> _groupsIn(RawDockNode node) => switch (node) {
  final RawDockGroup group => [group],
  RawDockSplit(:final children) => children.expand(_groupsIn),
};

RawDockNode _mapped(
  RawDockNode node,
  RawDockNode Function(RawDockGroup group) change,
) => switch (node) {
  final RawDockGroup group => change(group),
  final RawDockSplit split => RawDockSplit(
    axis: split.axis,
    children: [for (final child in split.children) _mapped(child, change)],
    extent: split.extent,
    flex: split.flex,
  ),
};

// [node] without groups that have nothing in them, splits of one area, and splits
// in one that goes the same way. Null if nothing is left.
RawDockNode? _tidy(RawDockNode node) {
  if (node is! RawDockSplit) {
    return node is RawDockGroup && node.panels.isEmpty && node.id == null
        ? null
        : node;
  }
  final parts = <RawDockNode>[];
  for (final child in node.children) {
    final part = _tidy(child);
    if (part is RawDockSplit && part.axis == node.axis) {
      parts.addAll(_partsOf(part));
    } else if (part != null) {
      parts.add(part);
    }
  }
  return switch (parts) {
    [] => null,
    [final only] => only._sized(node.extent, node.flex),
    _ => RawDockSplit(
      axis: node.axis,
      children: parts,
      extent: node.extent,
      flex: node.flex,
    ),
  };
}

// The parts of [split] as large as they are in it, for the split round it.
Iterable<RawDockNode> _partsOf(RawDockSplit split) {
  final parts = split.children, whole = split.extent;
  final shared = parts.fold<double>(
    0,
    (sum, part) => part.extent == null ? sum + part.flex : sum,
  );
  final room = whole == null
      ? 0.0
      : math.max<double>(
          0,
          parts.fold(whole, (left, part) => left - (part.extent ?? 0)),
        );
  return [
    for (final part in parts)
      if (part.extent != null)
        part
      else if (whole == null)
        part._sized(null, split.flex * part.flex / shared)
      else
        part._sized(room * part.flex / shared, 1),
  ];
}

// The part that [json] is, without the panels in [seen].
RawDockNode? _read(Object? json, Set<String> seen) {
  if (json is! Map<Object?, Object?>) return null;
  double? size(String name) => switch (json[name]) {
    final num size when size.isFinite && size > 0 => size.toDouble(),
    _ => null,
  };
  final extent = size('extent'), flex = size('flex') ?? 1;
  if (json['children'] case final List<Object?> parts) {
    return RawDockSplit(
      axis: json['axis'] == Axis.vertical.name
          ? Axis.vertical
          : Axis.horizontal,
      children: [for (final part in parts) ?_read(part, seen)],
      extent: extent,
      flex: flex,
    );
  }
  if (json['panels'] case final List<Object?> panels) {
    final id = json['id'], selected = json['selected'];
    return RawDockGroup(
      [
        for (final panel in panels.whereType<String>())
          if (seen.add(panel)) panel,
      ],
      id: id is String ? id : null,
      selected: selected is String ? selected : null,
      expanded: json['expanded'] != false,
      extent: extent,
      flex: flex,
    );
  }
  return null;
}
