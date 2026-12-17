import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import '../theme/theme.dart';

/// How a part relates to the piece of plastic it lies in (a card, a dialog,
/// a sheet, a menu, a bar).
///
/// Set on a part (its `merge`), for everything below with a
/// [PolariscopeMergeScope], or for every part of a kind in the theme
/// ([PolariscopeThemeData.merges]). A part given bands of its own is always a
/// piece of its own.
///
/// ```dart
/// PolariscopeCard(
///   child: PolariscopeButton(
///     merge: PolariscopeMerge.separate,
///     onPressed: () {},
///     child: const Text('Open'),
///   ),
/// )
/// ```
///
/// {@category Theme}
enum PolariscopeMerge {
  /// Cut from the piece it lies in: the part shows the piece's bands at its
  /// place, running on across its outline, and a press on it loads the
  /// piece. A filled part (ink, a body of dye) takes the piece's flow at its
  /// own strength, so it keeps its colour wherever it lies.
  merge,

  /// A piece of its own laid on it: the part shows bands of its own, and
  /// the parts inside it are cut from it.
  separate;

  /// How a part of [kind] relates to the piece it lies in: [own], the part's
  /// own setting, when it has one; else that of the nearest
  /// [PolariscopeMergeScope] above [context]; else the theme's for [kind]
  /// ([PolariscopeThemeData.merges]).
  ///
  /// [context] depends on the scope and the theme, so the part builds again
  /// when either changes.
  static PolariscopeMerge resolve(
    BuildContext context, {
    PolariscopeMerge? own,
    Object? kind,
  }) {
    if (own != null) return own;
    final scope = context
        .dependOnInheritedWidgetOfExactType<PolariscopeMergeScope>();
    return scope?.merge ?? PolariscopeTheme.of(context).merges.of(kind);
  }
}

/// The theme's defaults for how parts relate to the piece they lie in:
/// [fallback] for every kind of part, and [byKind] for kinds that differ.
///
/// A kind is a part's widget type (`PolariscopeCard`, `PolariscopeButton`,
/// `PolariscopeTextField`...).
///
/// ```dart
/// PolariscopeThemeData.day().copyWith(
///   merges: const PolariscopeMerges(
///     byKind: {PolariscopeCard: PolariscopeMerge.separate},
///   ),
/// )
/// ```
///
/// {@category Theme}
@immutable
class PolariscopeMerges with Diagnosticable {
  /// Defaults of [fallback], with [byKind] for the kinds that differ.
  const PolariscopeMerges({
    this.fallback = PolariscopeMerge.merge,
    this.byKind = const {},
  });

  /// How a part of a kind not in [byKind] relates to its piece.
  final PolariscopeMerge fallback;

  /// How a part of each of these kinds relates to its piece.
  final Map<Object, PolariscopeMerge> byKind;

  /// The default for a part of [kind]: its entry in [byKind], else
  /// [fallback].
  PolariscopeMerge of(Object? kind) => byKind[kind] ?? fallback;

  /// This with the given fields changed.
  PolariscopeMerges copyWith({
    PolariscopeMerge? fallback,
    Map<Object, PolariscopeMerge>? byKind,
  }) => PolariscopeMerges(
    fallback: fallback ?? this.fallback,
    byKind: byKind ?? this.byKind,
  );

  @override
  bool operator ==(Object other) =>
      other is PolariscopeMerges &&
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
    properties.add(EnumProperty<PolariscopeMerge>('fallback', fallback));
    properties.add(
      DiagnosticsProperty<Map<Object, PolariscopeMerge>>(
        'byKind',
        byKind,
        defaultValue: const <Object, PolariscopeMerge>{},
      ),
    );
  }
}

/// Sets how every part below relates to the piece it lies in, where the
/// part has no setting of its own: [PolariscopeMerge.separate] for a toolbar
/// whose keys each keep bands of their own, say. The theme's default
/// ([PolariscopeThemeData.merges]) gives way to it. For a dialog, a sheet
/// or a menu, which open above the page, set the theme's default.
///
/// ```dart
/// PolariscopeMergeScope(
///   merge: PolariscopeMerge.separate,
///   child: PolariscopeCard(
///     child: PolariscopeButton(onPressed: () {}, child: const Text('Open')),
///   ),
/// )
/// ```
///
/// {@category Theme}
class PolariscopeMergeScope extends InheritedTheme {
  /// Sets [merge] for [child].
  const PolariscopeMergeScope({
    super.key,
    required this.merge,
    required super.child,
  });

  /// How the parts below relate to the piece they lie in.
  final PolariscopeMerge merge;

  @override
  Widget wrap(BuildContext context, Widget child) =>
      PolariscopeMergeScope(merge: merge, child: child);

  @override
  bool updateShouldNotify(PolariscopeMergeScope oldWidget) =>
      merge != oldWidget.merge;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(EnumProperty<PolariscopeMerge>('merge', merge));
  }
}
