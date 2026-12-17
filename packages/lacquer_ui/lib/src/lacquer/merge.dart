// How a part relates to the frame it stands in: stepping its own ornament and outline down for the frame's, as the
// look draws it, or wearing them whole as on the page. Lacquer's parts step down in three places: a button inside a
// frame keeps its filet and leaves the corner hardware to the frame, a card inside a frame takes one string, and a row
// inside a group's outline draws none of its own. An app can choose otherwise, per part or subtree with a scope, and
// per kind in the theme.
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import 'theme.dart';

/// How a part relates to the frame it stands in (a [LacquerGroundScope] of
/// [LacquerGround.framed], a [LacquerNest]).
///
/// Set for everything below with a [LacquerMergeScope] (around one part, for that part), or for every part of a kind
/// in the theme ([LacquerThemeData.merges]). The nearest wins: the scope's, then the theme's. Every part merges by
/// default.
///
/// Three parts step down in a frame: a [LacquerButton] keeps its filet and leaves the corner hardware to the frame, a
/// [LacquerCard] takes one string for its frame, and a [LacquerListTile] inside a group's outline draws none of its
/// own.
///
/// ```dart
/// LacquerCard(
///   child: LacquerMergeScope(
///     merge: LacquerMerge.separate,
///     child: LacquerButton(onPressed: () {}, child: const Text('Whole ornament')),
///   ),
/// )
/// ```
enum LacquerMerge {
  /// Steps its ornament and outline down for the frame's, as the look draws it in a frame.
  merge,

  /// Wears its ornament and outline whole, as on the page, whatever holds it.
  separate;

  /// How a part of [kind] relates to the frame it stands in: [own], when given; else that of the nearest
  /// [LacquerMergeScope] above [context]; else the theme's for [kind] ([LacquerThemeData.merges]).
  ///
  /// [context] depends on the scope and the theme, so the part builds again when either changes.
  static LacquerMerge resolve(
    BuildContext context, {
    LacquerMerge? own,
    Type? kind,
  }) {
    if (own != null) return own;
    final scope = context
        .dependOnInheritedWidgetOfExactType<LacquerMergeScope>();
    return scope?.merge ?? LacquerTheme.of(context).merges.of(kind);
  }
}

/// The theme's defaults for how parts relate to the frame they stand in: [fallback] for every part, and [byKind] for
/// the kinds of part that differ ([LacquerButton], [LacquerCard], [LacquerListTile]).
///
/// ```dart
/// LacquerThemeData.light().copyWith(
///   merges: const LacquerMerges(byKind: {LacquerButton: LacquerMerge.separate}),
/// )
/// ```
@immutable
class LacquerMerges with Diagnosticable {
  /// Defaults of [fallback], with [byKind] for the kinds that differ.
  const LacquerMerges({
    this.fallback = LacquerMerge.merge,
    this.byKind = const {},
  });

  /// How a part of a kind not in [byKind] relates to the frame it stands in.
  final LacquerMerge fallback;

  /// How a part of each of these kinds (its widget type) relates to the frame it stands in.
  final Map<Type, LacquerMerge> byKind;

  /// The default for a part of [kind]: its entry in [byKind], else [fallback].
  LacquerMerge of(Type? kind) => byKind[kind] ?? fallback;

  /// This with the given fields changed.
  LacquerMerges copyWith({
    LacquerMerge? fallback,
    Map<Type, LacquerMerge>? byKind,
  }) => LacquerMerges(
    fallback: fallback ?? this.fallback,
    byKind: byKind ?? this.byKind,
  );

  @override
  bool operator ==(Object other) =>
      other is LacquerMerges &&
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
        EnumProperty<LacquerMerge>(
          'fallback',
          fallback,
          defaultValue: LacquerMerge.merge,
        ),
      )
      ..add(
        DiagnosticsProperty<Map<Type, LacquerMerge>>(
          'byKind',
          byKind,
          defaultValue: const <Type, LacquerMerge>{},
        ),
      );
  }
}

/// Sets how every part below relates to the frame it stands in: around one part, for that part; around a section, for
/// all of it. The theme's default ([LacquerThemeData.merges]) gives way to it.
///
/// ```dart
/// LacquerMergeScope(
///   merge: LacquerMerge.separate,
///   child: LacquerCard(child: Text('A card that keeps its own frame')),
/// )
/// ```
class LacquerMergeScope extends InheritedTheme {
  /// Sets [merge] for [child].
  const LacquerMergeScope({
    super.key,
    required this.merge,
    required super.child,
  });

  /// How the parts below relate to the frame they stand in.
  final LacquerMerge merge;

  @override
  Widget wrap(BuildContext context, Widget child) =>
      LacquerMergeScope(merge: merge, child: child);

  @override
  bool updateShouldNotify(LacquerMergeScope oldWidget) =>
      merge != oldWidget.merge;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(EnumProperty<LacquerMerge>('merge', merge));
  }
}
