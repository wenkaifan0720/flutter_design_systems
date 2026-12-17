// How a part relates to the clay it stands on: keeping to it, as the look draws it, or standing as it does on the
// background. Clay's parts keep to a slab in three places: a row's plate and an open swipe row's actions keep
// concentric with a group's slab (ClaySlabCorner), and a disclosure in a ClayDisclosureGroup stands on the group's slab
// rather than one of its own. An app can choose otherwise, per part or subtree with a scope, and per kind in the theme.
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import 'collections.dart' show ClaySwipeRow;
import 'display.dart' show ClayDisclosure, ClayDisclosureGroup;
import 'lists.dart' show ClayGroup, ClayListTile;
import 'shared/corners.dart' show ClaySlabCorner;
import 'theme.dart';

/// How a part relates to the slab it stands on (a [ClayGroup]'s, a [ClayDisclosureGroup]'s or an app's own
/// [ClaySlabCorner]).
///
/// Set for everything below with a [ClayMergeScope] (around one part, for that part), or for every part of a kind in
/// the theme ([ClayThemeData.merges]). The nearest wins: the scope's, then the theme's. Every part merges by default.
///
/// Three parts keep to a slab: a [ClayListTile]'s plate and a [ClaySwipeRow]'s actions keep their corners concentric
/// with the slab's, and a [ClayDisclosure] in a [ClayDisclosureGroup] stands on the group's slab.
///
/// ```dart
/// ClayGroup(
///   children: [
///     ClayMergeScope(
///       merge: ClayMerge.separate,
///       child: ClayListTile(title: Text('Its own corners'), onTap: () {}),
///     ),
///   ],
/// )
/// ```
enum ClayMerge {
  /// Keeps to the slab it stands on, as the look draws it: a row's plate and a swipe row's actions concentric with
  /// the slab's corners, a disclosure in a group on the group's slab.
  merge,

  /// Stands as it does on the background, whatever holds it: a row's plate and a swipe row's actions in Clay's own
  /// corners, a disclosure in a group on a slab of its own.
  separate;

  /// How a part of [kind] relates to the slab it stands on: [own], when given; else that of the nearest
  /// [ClayMergeScope] above [context]; else the theme's for [kind] ([ClayThemeData.merges]).
  ///
  /// [context] depends on the scope and the theme, so the part builds again when either changes.
  static ClayMerge resolve(BuildContext context, {ClayMerge? own, Type? kind}) {
    if (own != null) return own;
    final scope = context.dependOnInheritedWidgetOfExactType<ClayMergeScope>();
    return scope?.merge ?? ClayTheme.of(context).merges.of(kind);
  }
}

/// The theme's defaults for how parts relate to the slab they stand on: [fallback] for every part, and [byKind] for
/// the kinds of part that differ ([ClayListTile], [ClaySwipeRow], [ClayDisclosure]).
///
/// ```dart
/// ClayThemeData.clay(Brightness.light).copyWith(
///   merges: const ClayMerges(byKind: {ClayDisclosure: ClayMerge.separate}),
/// )
/// ```
@immutable
class ClayMerges with Diagnosticable {
  /// Defaults of [fallback], with [byKind] for the kinds that differ.
  const ClayMerges({this.fallback = ClayMerge.merge, this.byKind = const {}});

  /// How a part of a kind not in [byKind] relates to the slab it stands on.
  final ClayMerge fallback;

  /// How a part of each of these kinds (its widget type) relates to the slab it stands on.
  final Map<Type, ClayMerge> byKind;

  /// The default for a part of [kind]: its entry in [byKind], else [fallback].
  ClayMerge of(Type? kind) => byKind[kind] ?? fallback;

  /// This with the given fields changed.
  ClayMerges copyWith({ClayMerge? fallback, Map<Type, ClayMerge>? byKind}) =>
      ClayMerges(
        fallback: fallback ?? this.fallback,
        byKind: byKind ?? this.byKind,
      );

  @override
  bool operator ==(Object other) =>
      other is ClayMerges &&
      other.fallback == fallback &&
      mapEquals(other.byKind, byKind);

  @override
  int get hashCode => Object.hash(
    fallback,
    Object.hashAllUnordered([
      for (final MapEntry(:key, :value) in byKind.entries)
        Object.hash(key, value),
    ]),
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        EnumProperty<ClayMerge>(
          'fallback',
          fallback,
          defaultValue: ClayMerge.merge,
        ),
      )
      ..add(
        DiagnosticsProperty<Map<Type, ClayMerge>>(
          'byKind',
          byKind,
          defaultValue: const <Type, ClayMerge>{},
        ),
      );
  }
}

/// Sets how every part below relates to the slab it stands on: around one part, for that part; around a section, for
/// all of it. The theme's default ([ClayThemeData.merges]) gives way to it.
///
/// ```dart
/// ClayDisclosureGroup(
///   children: [
///     ClayMergeScope(
///       merge: ClayMerge.separate,
///       child: ClayDisclosure(title: Text('On its own slab'), child: Text('…')),
///     ),
///   ],
/// )
/// ```
class ClayMergeScope extends InheritedTheme {
  /// Sets [merge] for [child].
  const ClayMergeScope({super.key, required this.merge, required super.child});

  /// How the parts below relate to the slab they stand on.
  final ClayMerge merge;

  @override
  Widget wrap(BuildContext context, Widget child) =>
      ClayMergeScope(merge: merge, child: child);

  @override
  bool updateShouldNotify(ClayMergeScope oldWidget) => merge != oldWidget.merge;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(EnumProperty<ClayMerge>('merge', merge));
  }
}
