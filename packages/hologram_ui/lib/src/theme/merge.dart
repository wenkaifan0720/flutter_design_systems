// How a part relates to the piece of light it is built in: building with it as its route materialises it, as the
// look draws it, or standing built on its own. Hologram builds two parts with their route: a dialog's panel and the
// command palette's window rise from their emitter as the route opens (HologramMaterialize). An app can choose
// otherwise, per part or subtree with a scope, and per kind in the theme.
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import 'theme.dart';

/// How a part relates to the piece of light it is built in ([HologramMaterialize]): a dialog's or a palette's route
/// materialises it from its emitter as it opens.
///
/// Set for everything below with a [HologramMergeScope] (around one part, for that part), or for every part of a
/// kind in the theme ([HologramThemeData.merges]). The nearest wins: the scope's, then the theme's. Every part merges
/// by default.
///
/// Two parts build with their route: a [HologramDialog]'s panel and a [HologramCommandPalette]'s window.
///
/// ```dart
/// showHologramDialog<void>(
///   context: context,
///   builder: (context) => HologramMergeScope(
///     merge: HologramMerge.separate,
///     child: HologramDialog(title: const Text('Saved')),
///   ),
/// )
/// ```
///
/// {@category Material}
enum HologramMerge {
  /// Builds with the piece it is in, as the look draws it: its plane rises from the emitter as the route opens.
  merge,

  /// Stands built on its own whatever its route does: its plane whole from the first frame.
  separate;

  /// How a part of [kind] relates to the piece it is built in: [own], when given; else that of the nearest
  /// [HologramMergeScope] above [context]; else the theme's for [kind] ([HologramThemeData.merges]).
  ///
  /// [context] depends on the scope and the theme, so the part builds again when either changes.
  static HologramMerge resolve(
    BuildContext context, {
    HologramMerge? own,
    Type? kind,
  }) {
    if (own != null) return own;
    final scope = context
        .dependOnInheritedWidgetOfExactType<HologramMergeScope>();
    return scope?.merge ?? HologramTheme.of(context).merges.of(kind);
  }
}

/// The theme's defaults for how parts relate to the piece they are built in: [fallback] for every part, and [byKind]
/// for the kinds of part that differ ([HologramDialog], [HologramCommandPalette]).
///
/// ```dart
/// HologramThemeData.night().copyWith(
///   merges: const HologramMerges(byKind: {HologramDialog: HologramMerge.separate}),
/// )
/// ```
///
/// {@category Material}
@immutable
class HologramMerges with Diagnosticable {
  /// Defaults of [fallback], with [byKind] for the kinds that differ.
  const HologramMerges({
    this.fallback = HologramMerge.merge,
    this.byKind = const {},
  });

  /// How a part of a kind not in [byKind] relates to the piece it is built in.
  final HologramMerge fallback;

  /// How a part of each of these kinds (its widget type) relates to the piece it is built in.
  final Map<Type, HologramMerge> byKind;

  /// The default for a part of [kind]: its entry in [byKind], else [fallback].
  HologramMerge of(Type? kind) => byKind[kind] ?? fallback;

  /// This with the given fields changed.
  HologramMerges copyWith({
    HologramMerge? fallback,
    Map<Type, HologramMerge>? byKind,
  }) => HologramMerges(
    fallback: fallback ?? this.fallback,
    byKind: byKind ?? this.byKind,
  );

  @override
  bool operator ==(Object other) =>
      other is HologramMerges &&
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
        EnumProperty<HologramMerge>(
          'fallback',
          fallback,
          defaultValue: HologramMerge.merge,
        ),
      )
      ..add(
        DiagnosticsProperty<Map<Type, HologramMerge>>(
          'byKind',
          byKind,
          defaultValue: const <Type, HologramMerge>{},
        ),
      );
  }
}

/// Sets how every part below relates to the piece it is built in: around one part, for that part; around a section, for
/// all of it. The theme's default ([HologramThemeData.merges]) gives way to it.
///
/// ```dart
/// HologramMergeScope(
///   merge: HologramMerge.separate,
///   child: HologramDialog(title: const Text('Saved')),
/// )
/// ```
///
/// {@category Material}
class HologramMergeScope extends InheritedTheme {
  /// Sets [merge] for [child].
  const HologramMergeScope({
    super.key,
    required this.merge,
    required super.child,
  });

  /// How the parts below relate to the piece they are built in.
  final HologramMerge merge;

  @override
  Widget wrap(BuildContext context, Widget child) =>
      HologramMergeScope(merge: merge, child: child);

  @override
  bool updateShouldNotify(HologramMergeScope oldWidget) =>
      merge != oldWidget.merge;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(EnumProperty<HologramMerge>('merge', merge));
  }
}
