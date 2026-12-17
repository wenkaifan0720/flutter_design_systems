// How a surface relates to the surface it stands in: moulded from it, as the look draws it, or moulded on its own. The
// nesting table (NeumorphicSurface.resolve) is the look's: a part on a part is a step, a well in a well its floor, a
// slab in a slab a part. An app can choose otherwise, per surface, per subtree and per level in the theme.
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import 'frames.dart';
import 'theme.dart';

/// How a surface relates to the surface it stands in ([NeumorphicHolder]): a button on a card, a well in a well, a card
/// on a card.
///
/// Set on a surface (its `merge`), for everything below with a [NeumorphicMergeScope], or for every surface of a
/// level in the theme ([NeumorphicThemeData.merges]). The nearest wins: the surface's own, then the scope's, then the
/// theme's. Every surface merges by default.
///
/// ```dart
/// NeumorphicWell(
///   child: NeumorphicWell(
///     merge: NeumorphicMerge.separate,
///     child: Text('A well inside a well'),
///   ),
/// )
/// ```
enum NeumorphicMerge {
  /// Moulded from what it stands in, as the look draws it ([NeumorphicSurface.resolve]): a part on a part is a step, a
  /// well in a well is the well's floor with one engraved edge, a slab on a slab is a part with no second big shadow.
  merge,

  /// Moulded on its own, as it is on the wall, whatever holds it: a well in a well is a second inset, a part on a part a
  /// second raise, a slab on a slab a second slab.
  separate;

  /// How a surface of [level] relates to what it stands in: [own], the surface's own setting, when it has one; else
  /// that of the nearest [NeumorphicMergeScope] above [context]; else the theme's for [level]
  /// ([NeumorphicThemeData.merges]).
  ///
  /// [context] depends on the scope and the theme, so the surface builds again when either changes.
  static NeumorphicMerge resolve(
    BuildContext context, {
    NeumorphicMerge? own,
    NeumorphicSurfaceLevel? level,
  }) {
    if (own != null) return own;
    final scope = context
        .dependOnInheritedWidgetOfExactType<NeumorphicMergeScope>();
    return scope?.merge ?? NeumorphicTheme.of(context).merges.of(level);
  }
}

/// The theme's defaults for how surfaces relate to what they stand in: [fallback] for every level, and [byLevel] for
/// the levels that differ.
///
/// ```dart
/// NeumorphicThemeData.porcelain().copyWith(
///   merges: const NeumorphicMerges(
///     byLevel: {NeumorphicSurfaceLevel.well: NeumorphicMerge.separate},
///   ),
/// )
/// ```
@immutable
class NeumorphicMerges with Diagnosticable {
  /// Defaults of [fallback], with [byLevel] for the levels that differ.
  const NeumorphicMerges({
    this.fallback = NeumorphicMerge.merge,
    this.byLevel = const {},
  });

  /// How a surface of a level not in [byLevel] relates to what it stands in.
  final NeumorphicMerge fallback;

  /// How a surface of each of these levels relates to what it stands in.
  final Map<NeumorphicSurfaceLevel, NeumorphicMerge> byLevel;

  /// The default for a surface of [level]: its entry in [byLevel], else [fallback].
  NeumorphicMerge of(NeumorphicSurfaceLevel? level) =>
      byLevel[level] ?? fallback;

  /// This with the given fields changed.
  NeumorphicMerges copyWith({
    NeumorphicMerge? fallback,
    Map<NeumorphicSurfaceLevel, NeumorphicMerge>? byLevel,
  }) => NeumorphicMerges(
    fallback: fallback ?? this.fallback,
    byLevel: byLevel ?? this.byLevel,
  );

  @override
  bool operator ==(Object other) =>
      other is NeumorphicMerges &&
      other.fallback == fallback &&
      mapEquals(other.byLevel, byLevel);

  @override
  int get hashCode => Object.hash(
    fallback,
    Object.hashAllUnordered([
      for (final MapEntry(:key, :value) in byLevel.entries)
        Object.hash(key, value),
    ]),
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        EnumProperty<NeumorphicMerge>(
          'fallback',
          fallback,
          defaultValue: NeumorphicMerge.merge,
        ),
      )
      ..add(
        DiagnosticsProperty<Map<NeumorphicSurfaceLevel, NeumorphicMerge>>(
          'byLevel',
          byLevel,
          defaultValue: const <NeumorphicSurfaceLevel, NeumorphicMerge>{},
        ),
      );
  }
}

/// Sets how every surface below relates to what it stands in, where the surface has no setting of its own: around one
/// part, for that part; around a section, for all of it. The theme's default ([NeumorphicThemeData.merges]) gives way
/// to it. It travels into the dialogs, sheets and menus opened from below it.
///
/// ```dart
/// NeumorphicMergeScope(
///   merge: NeumorphicMerge.separate,
///   child: NeumorphicCard(
///     children: [NeumorphicButton(onPressed: () {}, child: Text('Open'))],
///   ),
/// )
/// ```
class NeumorphicMergeScope extends InheritedTheme {
  /// Sets [merge] for [child].
  const NeumorphicMergeScope({
    super.key,
    required this.merge,
    required super.child,
  });

  /// How the surfaces below relate to what they stand in.
  final NeumorphicMerge merge;

  @override
  Widget wrap(BuildContext context, Widget child) =>
      NeumorphicMergeScope(merge: merge, child: child);

  @override
  bool updateShouldNotify(NeumorphicMergeScope oldWidget) =>
      merge != oldWidget.merge;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(EnumProperty<NeumorphicMerge>('merge', merge));
  }
}
