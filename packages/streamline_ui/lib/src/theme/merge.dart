// How a part relates to the surface it stands on: set into its enamel in a seat, as the look draws it on a card, a
// dialog or a bar, or in a bezel of its own as on the page. An app can choose otherwise, per part or subtree with a
// scope, and per kind of part in the theme.
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import '../parts/common.dart' show StreamlineSeat;
import 'theme.dart';

/// How a part relates to the surface it stands on ([StreamlineSeat]): on a card, a dialog or a bar, a part sits in a
/// seat cut in its enamel; on the page, in a bezel of its own.
///
/// Set for everything below with a [StreamlineMergeScope] (around one part, for that part), or for every part of a
/// kind in the theme ([StreamlineThemeData.merges]). The nearest wins: the scope's, then the theme's. Every part
/// merges by default.
///
/// ```dart
/// StreamlineCard(
///   child: StreamlineMergeScope(
///     merge: StreamlineMerge.separate,
///     child: StreamlineButton(onPressed: () {}, child: const Text('Bezelled')),
///   ),
/// )
/// ```
///
/// {@category Theme}
enum StreamlineMerge {
  /// Sits in a seat cut in the surface's enamel, as the look draws a part on a card, a dialog or a bar.
  merge,

  /// Stands in a bezel of its own, as on the page, whatever holds it.
  separate;

  /// How a part of [kind] relates to the surface it stands on: [own], when given; else that of the nearest
  /// [StreamlineMergeScope] above [context]; else the theme's for [kind] ([StreamlineThemeData.merges]).
  ///
  /// [context] depends on the scope and the theme, so the part builds again when either changes.
  static StreamlineMerge resolve(
    BuildContext context, {
    StreamlineMerge? own,
    Type? kind,
  }) {
    if (own != null) return own;
    final scope = context
        .dependOnInheritedWidgetOfExactType<StreamlineMergeScope>();
    return scope?.merge ?? StreamlineTheme.of(context).merges.of(kind);
  }
}

/// The theme's defaults for how parts relate to the surface they stand on: [fallback] for every part, and [byKind]
/// for the kinds of part that differ (their widget types).
///
/// ```dart
/// StreamlineThemeData.day().copyWith(
///   merges: const StreamlineMerges(
///     byKind: {StreamlineButton: StreamlineMerge.separate},
///   ),
/// )
/// ```
///
/// {@category Theme}
@immutable
class StreamlineMerges with Diagnosticable {
  /// Defaults of [fallback], with [byKind] for the kinds that differ.
  const StreamlineMerges({
    this.fallback = StreamlineMerge.merge,
    this.byKind = const {},
  });

  /// How a part of a kind not in [byKind] relates to the surface it stands on.
  final StreamlineMerge fallback;

  /// How a part of each of these kinds (its widget type) relates to the surface it stands on.
  final Map<Type, StreamlineMerge> byKind;

  /// The default for a part of [kind]: its entry in [byKind], else [fallback].
  StreamlineMerge of(Type? kind) => byKind[kind] ?? fallback;

  /// This with the given fields changed.
  StreamlineMerges copyWith({
    StreamlineMerge? fallback,
    Map<Type, StreamlineMerge>? byKind,
  }) => StreamlineMerges(
    fallback: fallback ?? this.fallback,
    byKind: byKind ?? this.byKind,
  );

  @override
  bool operator ==(Object other) =>
      other is StreamlineMerges &&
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
        EnumProperty<StreamlineMerge>(
          'fallback',
          fallback,
          defaultValue: StreamlineMerge.merge,
        ),
      )
      ..add(
        DiagnosticsProperty<Map<Type, StreamlineMerge>>(
          'byKind',
          byKind,
          defaultValue: const <Type, StreamlineMerge>{},
        ),
      );
  }
}

/// Sets how every part below relates to the surface it stands on: around one part, for that part; around a section,
/// for all of it. The theme's default ([StreamlineThemeData.merges]) gives way to it.
///
/// ```dart
/// StreamlineMergeScope(
///   merge: StreamlineMerge.separate,
///   child: StreamlineCard(child: const StreamlineSlider(value: 0.4)),
/// )
/// ```
///
/// {@category Theme}
class StreamlineMergeScope extends InheritedTheme {
  /// Sets [merge] for [child].
  const StreamlineMergeScope({
    super.key,
    required this.merge,
    required super.child,
  });

  /// How the parts below relate to the surface they stand on.
  final StreamlineMerge merge;

  @override
  Widget wrap(BuildContext context, Widget child) =>
      StreamlineMergeScope(merge: merge, child: child);

  @override
  bool updateShouldNotify(StreamlineMergeScope oldWidget) =>
      merge != oldWidget.merge;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(EnumProperty<StreamlineMerge>('merge', merge));
  }
}
