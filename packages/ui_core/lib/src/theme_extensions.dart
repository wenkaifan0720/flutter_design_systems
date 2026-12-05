/// A design system's own theme tokens beside the ones ui_core names, kept
/// by type on its theme and lerped with it: `ThemeData.extensions`' twin,
/// without Material.
library;

import 'package:flutter/foundation.dart';

/// A design system's or an app's own tokens on a design system's theme (a
/// glow colour, a grain), found by their type: `ThemeExtension`'s twin,
/// without Material.
///
/// A design system's theme takes a list of them (`extensions:`) and keeps
/// them in a [RawThemeExtensions];
/// `LookTheme.of(context).extensions.get<Brand>()` reads one back. When the
/// theme lerps, each lerps with the one of its type.
///
/// ```dart
/// class BrandGlow extends RawThemeExtension<BrandGlow> {
///   const BrandGlow({required this.glow});
///
///   final Color glow;
///
///   @override
///   BrandGlow copyWith({Color? glow}) => BrandGlow(glow: glow ?? this.glow);
///
///   @override
///   BrandGlow lerp(BrandGlow? other, double t) => other == null
///       ? this
///       : BrandGlow(glow: Color.lerp(glow, other.glow, t)!);
/// }
///
/// final extensions = RawThemeExtensions(const [
///   BrandGlow(glow: Color(0xFF00E5FF)),
/// ]);
/// final glow = extensions.get<BrandGlow>()?.glow;
/// ```
///
/// {@category Styles & themes}
abstract class RawThemeExtension<T extends RawThemeExtension<T>> {
  /// Abstract const constructor, so subclasses can be const.
  const RawThemeExtension();

  /// The key it is kept under: its own type, [T].
  Object get type => T;

  /// This with the given fields changed (each subclass names its own).
  RawThemeExtension<T> copyWith();

  /// Between this and [other] (null: this, as a theme without one holds
  /// none to move toward).
  RawThemeExtension<T> lerp(covariant RawThemeExtension<T>? other, double t);
}

/// A design system theme's [RawThemeExtension]s, one of each type: the
/// later of two of one type wins, as in `ThemeData`. [RawThemeExtension]
/// shows one held and read back.
///
/// {@category Styles & themes}
@immutable
class RawThemeExtensions with Diagnosticable {
  /// Holds [extensions], the later of two of one type winning.
  RawThemeExtensions([
    Iterable<RawThemeExtension<dynamic>> extensions = const [],
  ]) : _byType = Map.unmodifiable({
         for (final extension in extensions) extension.type: extension,
       });

  const RawThemeExtensions._(this._byType);

  /// A set that holds no extensions, for a theme without any.
  static const RawThemeExtensions empty = RawThemeExtensions._({});

  final Map<Object, RawThemeExtension<dynamic>> _byType;

  /// The one of type [T], or null.
  T? get<T>() => _byType[T] as T?;

  /// Every one, in the order first given.
  Iterable<RawThemeExtension<dynamic>> get values => _byType.values;

  /// Whether it holds none.
  bool get isEmpty => _byType.isEmpty;

  /// These with [other]'s over them, type by type.
  RawThemeExtensions merge(RawThemeExtensions? other) {
    if (other == null || other.isEmpty) return this;
    if (isEmpty) return other;
    return RawThemeExtensions._(
      Map.unmodifiable({..._byType, ...other._byType}),
    );
  }

  /// Between [a] and [b], as `ThemeData.lerp` does: each of [a]'s lerps
  /// toward [b]'s of its type (or toward none), and [b]'s that [a] lacks are
  /// kept as they are.
  static RawThemeExtensions lerp(
    RawThemeExtensions a,
    RawThemeExtensions b,
    double t,
  ) {
    if (identical(a, b)) return a;
    return RawThemeExtensions._(
      Map.unmodifiable({
        for (final MapEntry(:key, :value) in a._byType.entries)
          key: value.lerp(b._byType[key], t),
        for (final MapEntry(:key, :value) in b._byType.entries)
          if (!a._byType.containsKey(key)) key: value,
      }),
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is RawThemeExtensions && mapEquals(other._byType, _byType);

  @override
  int get hashCode => Object.hashAllUnordered(_byType.values);

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      IterableProperty<RawThemeExtension<dynamic>>(
        'extensions',
        _byType.values,
        defaultValue: const <RawThemeExtension<dynamic>>[],
      ),
    );
  }
}
