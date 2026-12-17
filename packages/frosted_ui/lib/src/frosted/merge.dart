// How a part relates to the glass it stands on: raised a step on it as the look draws it, or standing as on the page,
// its glass reading what is behind it itself. Frosted's glass on glass is raised a step (FrostedGlass), and a lesser
// button on glass is shaded into it with no shadow of its own (FrostedButton). An app can choose otherwise, per part
// or subtree with a scope, and per kind in the theme.
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import 'theme.dart';

/// How a part relates to the glass it stands on ([FrostedOnGlass]): a card, a sheet, a dialog, a bar or an app's own
/// host that says it is glass.
///
/// Set it on a glass face ([FrostedGlass.merge]), for everything below with a [FrostedMergeScope] (around one part,
/// for that part), or for every part of a kind in the theme ([FrostedThemeData.merges]). The nearest wins: the
/// face's own, then the scope's, then the theme's. Every part merges by default.
///
/// Two kinds adapt: a [FrostedGlass] face on glass is raised a step (the recipe's raised tint, no blur of its own, no
/// shadow of the recipe's), and a [FrostedButton]'s capsule on glass is shaded into it with no shadow of its own.
/// A button's kind governs its capsule's glass too.
///
/// ```dart
/// FrostedCard(
///   child: FrostedMergeScope(
///     merge: FrostedMerge.separate,
///     child: FrostedButton(onPressed: () {}, child: const Text('Share')),
///   ),
/// )
/// ```
///
/// {@category Theme}
enum FrostedMerge {
  /// Raised a step on the glass it stands on, as the look draws it: glass takes the raised tint over the glass
  /// below rather than blurring a second time; a button's capsule is shaded into it, casting no shadow.
  merge,

  /// Stands as it does on the page, whatever glass holds it: its glass blurs what is behind it itself, with the
  /// recipe's tint and shadows; a button's capsule is the page's raised glass with its shadow.
  separate;

  /// How a part of [kind] relates to the glass it stands on: [own], when given; else that of the nearest
  /// [FrostedMergeScope] above [context]; else the theme's for [kind] ([FrostedThemeData.merges]).
  ///
  /// [context] depends on the scope and the theme, so the part builds again when either changes.
  static FrostedMerge resolve(
    BuildContext context, {
    FrostedMerge? own,
    Type? kind,
  }) {
    if (own != null) return own;
    final scope = context
        .dependOnInheritedWidgetOfExactType<FrostedMergeScope>();
    return scope?.merge ?? FrostedTheme.of(context).merges.of(kind);
  }
}

/// The theme's defaults for how parts relate to the glass they stand on: [fallback] for every part, and [byKind]
/// for the kinds of part that differ ([FrostedGlass], [FrostedButton]).
///
/// ```dart
/// FrostedThemeData.opal().copyWith(
///   merges: const FrostedMerges(byKind: {FrostedButton: FrostedMerge.separate}),
/// )
/// ```
///
/// {@category Theme}
@immutable
class FrostedMerges with Diagnosticable {
  /// Defaults of [fallback], with [byKind] for the kinds that differ.
  const FrostedMerges({
    this.fallback = FrostedMerge.merge,
    this.byKind = const {},
  });

  /// How a part of a kind not in [byKind] relates to the glass it stands on.
  final FrostedMerge fallback;

  /// How a part of each of these kinds (its widget type) relates to the glass it stands on.
  final Map<Type, FrostedMerge> byKind;

  /// The default for a part of [kind]: its entry in [byKind], else [fallback].
  FrostedMerge of(Type? kind) => byKind[kind] ?? fallback;

  /// This with the given fields changed.
  FrostedMerges copyWith({
    FrostedMerge? fallback,
    Map<Type, FrostedMerge>? byKind,
  }) => FrostedMerges(
    fallback: fallback ?? this.fallback,
    byKind: byKind ?? this.byKind,
  );

  @override
  bool operator ==(Object other) =>
      other is FrostedMerges &&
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
        EnumProperty<FrostedMerge>(
          'fallback',
          fallback,
          defaultValue: FrostedMerge.merge,
        ),
      )
      ..add(
        DiagnosticsProperty<Map<Type, FrostedMerge>>(
          'byKind',
          byKind,
          defaultValue: const <Type, FrostedMerge>{},
        ),
      );
  }
}

/// Sets how every part below relates to the glass it stands on: around one part, for that part; around a section, for
/// all of it. The theme's default ([FrostedThemeData.merges]) gives way to it.
///
/// ```dart
/// FrostedCard(
///   child: FrostedMergeScope(
///     merge: FrostedMerge.separate,
///     child: FrostedButton(onPressed: () {}, child: const Text('Share')),
///   ),
/// )
/// ```
///
/// {@category Theme}
class FrostedMergeScope extends InheritedTheme {
  /// Sets [merge] for [child].
  const FrostedMergeScope({
    super.key,
    required this.merge,
    required super.child,
  });

  /// How the parts below relate to the glass they stand on.
  final FrostedMerge merge;

  @override
  Widget wrap(BuildContext context, Widget child) =>
      FrostedMergeScope(merge: merge, child: child);

  @override
  bool updateShouldNotify(FrostedMergeScope oldWidget) =>
      merge != oldWidget.merge;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(EnumProperty<FrostedMerge>('merge', merge));
  }
}
