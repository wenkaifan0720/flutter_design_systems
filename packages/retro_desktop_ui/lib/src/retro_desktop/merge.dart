// How a part relates to what holds it: keeping to it as the look draws it, or standing as it does alone. Retro Desktop
// draws a window inside a window inactive, rows with their group's inner corners, and bare media meeting a card's
// corners. An app can choose otherwise, per part or subtree with a scope, and per kind in the theme.
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import 'theme.dart';

/// How a part relates to what holds it: the window it stands in ([RetroDesktopWindowScope]), the surface whose inner
/// outline it meets ([RetroDesktopInnerOutline]).
///
/// Set for everything below with a [RetroDesktopMergeScope] (around one part, for that part), or for every part of a
/// kind in the theme ([RetroDesktopThemeData.merges]). The nearest wins: the scope's, then the theme's. Every part
/// merges by default.
///
/// Three kinds adapt: a [RetroDesktopWindow] inside another window's body is drawn inactive, a [RetroDesktopListTile]
/// and a [RetroDesktopTaskRow] take their group's inner corners on its first and last rows, and a bare
/// [RetroDesktopMedia] meets a card's top corners.
///
/// ```dart
/// RetroDesktopMergeScope(
///   merge: RetroDesktopMerge.separate,
///   child: RetroDesktopListTile(title: const Text('Square on its own')),
/// )
/// ```
///
/// {@category Theme}
enum RetroDesktopMerge {
  /// Keeps to what holds it, as the look draws it: a window in a window inactive, a row concentric with its group,
  /// bare media with its card.
  merge,

  /// Stands as it does alone, whatever holds it: a window active as its own scope says, a row and media square.
  separate;

  /// How a part of [kind] relates to what holds it: [own], when given; else that of the nearest
  /// [RetroDesktopMergeScope] above [context]; else the theme's for [kind] ([RetroDesktopThemeData.merges]).
  ///
  /// [context] depends on the scope and the theme, so the part builds again when either changes.
  static RetroDesktopMerge resolve(
    BuildContext context, {
    RetroDesktopMerge? own,
    Type? kind,
  }) {
    if (own != null) return own;
    final scope = context
        .dependOnInheritedWidgetOfExactType<RetroDesktopMergeScope>();
    return scope?.merge ?? RetroDesktopTheme.of(context).merges.of(kind);
  }
}

/// The theme's defaults for how parts relate to what holds them: [fallback] for every part, and [byKind] for the
/// kinds of part that differ ([RetroDesktopWindow], [RetroDesktopListTile], [RetroDesktopTaskRow],
/// [RetroDesktopMedia]).
///
/// ```dart
/// RetroDesktopThemeData.classic().copyWith(
///   merges: const RetroDesktopMerges(byKind: {RetroDesktopWindow: RetroDesktopMerge.separate}),
/// )
/// ```
///
/// {@category Theme}
@immutable
class RetroDesktopMerges with Diagnosticable {
  /// Defaults of [fallback], with [byKind] for the kinds that differ.
  const RetroDesktopMerges({
    this.fallback = RetroDesktopMerge.merge,
    this.byKind = const {},
  });

  /// How a part of a kind not in [byKind] relates to what holds it.
  final RetroDesktopMerge fallback;

  /// How a part of each of these kinds (its widget type) relates to what holds it.
  final Map<Type, RetroDesktopMerge> byKind;

  /// The default for a part of [kind]: its entry in [byKind], else [fallback].
  RetroDesktopMerge of(Type? kind) => byKind[kind] ?? fallback;

  /// This with the given fields changed.
  RetroDesktopMerges copyWith({
    RetroDesktopMerge? fallback,
    Map<Type, RetroDesktopMerge>? byKind,
  }) => RetroDesktopMerges(
    fallback: fallback ?? this.fallback,
    byKind: byKind ?? this.byKind,
  );

  @override
  bool operator ==(Object other) =>
      other is RetroDesktopMerges &&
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
        EnumProperty<RetroDesktopMerge>(
          'fallback',
          fallback,
          defaultValue: RetroDesktopMerge.merge,
        ),
      )
      ..add(
        DiagnosticsProperty<Map<Type, RetroDesktopMerge>>(
          'byKind',
          byKind,
          defaultValue: const <Type, RetroDesktopMerge>{},
        ),
      );
  }
}

/// Sets how every part below relates to what holds it: around one part, for that part; around a section, for
/// all of it. The theme's default ([RetroDesktopThemeData.merges]) gives way to it.
///
/// ```dart
/// RetroDesktopMergeScope(
///   merge: RetroDesktopMerge.separate,
///   child: RetroDesktopListTile(title: const Text('Square on its own')),
/// )
/// ```
///
/// {@category Theme}
class RetroDesktopMergeScope extends InheritedTheme {
  /// Sets [merge] for [child].
  const RetroDesktopMergeScope({
    super.key,
    required this.merge,
    required super.child,
  });

  /// How the parts below relate to what holds them.
  final RetroDesktopMerge merge;

  @override
  Widget wrap(BuildContext context, Widget child) =>
      RetroDesktopMergeScope(merge: merge, child: child);

  @override
  bool updateShouldNotify(RetroDesktopMergeScope oldWidget) =>
      merge != oldWidget.merge;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(EnumProperty<RetroDesktopMerge>('merge', merge));
  }
}
