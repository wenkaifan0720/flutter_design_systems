// How a part relates to what it stands on: moulded from its host, as the look draws it, or standing as on the housing.
// Appliance moulds a part from its host in two ways: a key on a panel sits in a recess moulded into it, and a fill in a
// group (a list group's row, a menu plate's row, a toolbar's key) keeps its corners concentric with the group's. An app
// can choose otherwise, per surface, per part or subtree with a scope, and per kind in the theme.
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import 'theme.dart';

/// How a part relates to what it stands on ([ApplianceGroundScope], [ApplianceNest]).
///
/// Set on a surface (its `merge`), for everything below with an [ApplianceMergeScope] (around one part, for that
/// part), or for every part of a kind in the theme ([ApplianceThemeData.merges]). The nearest wins: the surface's own,
/// then the scope's, then the theme's. Every part merges by default.
///
/// A key on a panel ([ApplianceGround.panel]) sits in a recess moulded into it, with no shade of its own; a row in an
/// [ApplianceListGroup], a row on a menu's plate and a key in a toolbar's strip keep their corners concentric with the
/// group's ([ApplianceNest]).
///
/// ```dart
/// AppliancePanel(
///   child: ApplianceMergeScope(
///     merge: ApplianceMerge.separate,
///     child: ApplianceButton(onPressed: () {}, child: const Text('Proud')),
///   ),
/// )
/// ```
enum ApplianceMerge {
  /// Moulded from its host, as the look draws it: a key on a panel in a recess, a fill in a group concentric with it.
  merge,

  /// Stands as on the housing, whatever holds it: a key on a panel stands proud and casts its own shade, a fill in a
  /// group keeps its own corners.
  separate;

  /// How a part of [kind] relates to what it stands on: [own], when given; else that of the nearest
  /// [ApplianceMergeScope] above [context]; else the theme's for [kind] ([ApplianceThemeData.merges]).
  ///
  /// [context] depends on the scope and the theme, so the part builds again when either changes.
  static ApplianceMerge resolve(
    BuildContext context, {
    ApplianceMerge? own,
    Type? kind,
  }) {
    if (own != null) return own;
    final scope = context
        .dependOnInheritedWidgetOfExactType<ApplianceMergeScope>();
    return scope?.merge ?? ApplianceTheme.of(context).merges.of(kind);
  }
}

/// The theme's defaults for how parts relate to what they stand on: [fallback] for every part, and [byKind] for
/// the kinds that differ: [ApplianceSurface] for every key on a panel, and [ApplianceListTile], [ApplianceMenuRow],
/// [ApplianceButton] and [ApplianceIconButton] for those fills in a group.
///
/// ```dart
/// ApplianceThemeData.light().copyWith(
///   merges: const ApplianceMerges(byKind: {ApplianceSurface: ApplianceMerge.separate}),
/// )
/// ```
@immutable
class ApplianceMerges with Diagnosticable {
  /// Defaults of [fallback], with [byKind] for the kinds that differ.
  const ApplianceMerges({
    this.fallback = ApplianceMerge.merge,
    this.byKind = const {},
  });

  /// How a part of a kind not in [byKind] relates to what it stands on.
  final ApplianceMerge fallback;

  /// How a part of each of these kinds (its widget type) relates to what it stands on.
  final Map<Type, ApplianceMerge> byKind;

  /// The default for a part of [kind]: its entry in [byKind], else [fallback].
  ApplianceMerge of(Type? kind) => byKind[kind] ?? fallback;

  /// This with the given fields changed.
  ApplianceMerges copyWith({
    ApplianceMerge? fallback,
    Map<Type, ApplianceMerge>? byKind,
  }) => ApplianceMerges(
    fallback: fallback ?? this.fallback,
    byKind: byKind ?? this.byKind,
  );

  @override
  bool operator ==(Object other) =>
      other is ApplianceMerges &&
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
        EnumProperty<ApplianceMerge>(
          'fallback',
          fallback,
          defaultValue: ApplianceMerge.merge,
        ),
      )
      ..add(
        DiagnosticsProperty<Map<Type, ApplianceMerge>>(
          'byKind',
          byKind,
          defaultValue: const <Type, ApplianceMerge>{},
        ),
      );
  }
}

/// Sets how every part below relates to what it stands on: around one part, for that part; around a section, for
/// all of it. The theme's default ([ApplianceThemeData.merges]) gives way to it.
///
/// ```dart
/// ApplianceMergeScope(
///   merge: ApplianceMerge.separate,
///   child: AppliancePanel(child: ApplianceButton(onPressed: () {}, child: const Text('Proud'))),
/// )
/// ```
class ApplianceMergeScope extends InheritedTheme {
  /// Sets [merge] for [child].
  const ApplianceMergeScope({
    super.key,
    required this.merge,
    required super.child,
  });

  /// How the parts below relate to what they stand on.
  final ApplianceMerge merge;

  @override
  Widget wrap(BuildContext context, Widget child) =>
      ApplianceMergeScope(merge: merge, child: child);

  @override
  bool updateShouldNotify(ApplianceMergeScope oldWidget) =>
      merge != oldWidget.merge;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(EnumProperty<ApplianceMerge>('merge', merge));
  }
}
