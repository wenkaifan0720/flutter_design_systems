import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../grid/grid.dart';
import '../grid/motion.dart';
import '../icons/icons.dart';
import 'colors.dart';
import 'text_theme.dart';

/// Pixel's theme: its [colors], its [textTheme], how much decoration shows
/// ([effects]), its frame rate ([motion]) and the glyphs ui_core's parts
/// draw ([glyphs]).
///
/// The art grid is Pixel's own and not a setting: an art pixel is
/// [PixelGrid.defaultArtPixel] logical pixels.
///
/// ```dart
/// PixelApp(
///   theme: PixelThemeData.day(),
///   darkTheme: PixelThemeData.night(),
///   home: const Today(),
/// )
/// ```
///
/// {@category Theme}
@immutable
class PixelThemeData with Diagnosticable {
  /// A theme of the given parts; Pixel's own by day where one is null.
  PixelThemeData({
    PixelColors? colors,
    PixelTextTheme? textTheme,
    this.effects = PixelEffects.full,
    this.motion = PixelMotion.standard,
    RawGlyphs? glyphs,
  }) : colors = colors ?? PixelColors.day(),
       textTheme = textTheme ?? PixelTextTheme.standard(),
       glyphs = glyphs ?? pixelGlyphs,
       _reference = null;

  PixelThemeData._resolved(PixelThemeData reference, this.textTheme)
    : colors = reference.colors,
      effects = reference.effects,
      motion = reference.motion,
      glyphs = reference.glyphs,
      _reference = reference;

  /// Pixel by day: indigo ink on parchment.
  factory PixelThemeData.day({PixelEffects effects = PixelEffects.full}) =>
      PixelThemeData(colors: PixelColors.day(), effects: effects);

  /// Pixel by night: pale ink on a deep blue night.
  factory PixelThemeData.night({PixelEffects effects = PixelEffects.full}) =>
      PixelThemeData(colors: PixelColors.night(), effects: effects);

  /// A theme from a few colours, as [PixelColors.from] makes them.
  factory PixelThemeData.from({
    required Brightness brightness,
    required Color fill,
    Color? onFill,
    Color? background,
    Color? surface,
    Color? edge,
    Color? text,
    Color? focus,
    PixelEffects effects = PixelEffects.full,
  }) => PixelThemeData(
    colors: PixelColors.from(
      brightness: brightness,
      fill: fill,
      onFill: onFill,
      background: background,
      surface: surface,
      edge: edge,
      text: text,
      focus: focus,
    ),
    effects: effects,
  );

  /// Pixel's palette as a picker shows it.
  static const RawNamedPalette defaultPalette = RawNamedPalette(
    id: 'twilight',
    label: 'Twilight',
    swatches: [Color(0xFF4660E6), Color(0xFFFBF6E8), Color(0xFF33265A)],
    darkSwatches: [Color(0xFFFFCC3D), Color(0xFF262F78), Color(0xFF0E1030)],
  );

  /// The palette.
  final PixelColors colors;

  /// The type. From [PixelTheme.of] it is made for the view (sized on the
  /// device's pixels and the reader's text size).
  final PixelTextTheme textTheme;

  /// How much decoration shows.
  final PixelEffects effects;

  /// The frame rate.
  final PixelMotion motion;

  /// The glyphs ui_core's parts draw.
  final RawGlyphs glyphs;

  final PixelThemeData? _reference;

  /// Whether it is a day or a night theme.
  Brightness get brightness => colors.brightness;

  /// The theme as given, before [PixelTheme.of] made its type for the view.
  PixelThemeData get reference => _reference ?? this;

  /// A copy with the given parts.
  PixelThemeData copyWith({
    PixelColors? colors,
    PixelTextTheme? textTheme,
    PixelEffects? effects,
    PixelMotion? motion,
    RawGlyphs? glyphs,
  }) => PixelThemeData(
    colors: colors ?? this.colors,
    textTheme: textTheme ?? reference.textTheme,
    effects: effects ?? this.effects,
    motion: motion ?? this.motion,
    glyphs: glyphs ?? this.glyphs,
  );

  /// [a] until half way, then [b]: a theme changes in one step.
  static PixelThemeData lerp(PixelThemeData a, PixelThemeData b, double t) =>
      t < 0.5 ? a : b;

  @override
  bool operator ==(Object other) =>
      other is PixelThemeData &&
      other.colors == colors &&
      other.textTheme == textTheme &&
      other.effects == effects &&
      other.motion == motion &&
      other.glyphs == glyphs;

  @override
  int get hashCode => Object.hash(colors, textTheme, effects, motion, glyphs);

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<PixelColors>('colors', colors))
      ..add(EnumProperty<PixelEffects>('effects', effects))
      ..add(DiagnosticsProperty<PixelMotion>('motion', motion));
  }
}

/// Gives a subtree Pixel's theme: its type made for the view's density, the
/// reader's text size and the locale, the art grid, the words' colour, and
/// ui_core's glyphs and selection colours.
///
/// The reader's text size is spent here, on the pixel ladder: below it the
/// text scaler is 1, and the theme's styles are already at their size.
///
/// {@category Theme}
class PixelTheme extends StatelessWidget {
  /// Gives [child] [data].
  const PixelTheme({super.key, required this.data, required this.child});

  /// The theme.
  final PixelThemeData data;

  /// The subtree.
  final Widget child;

  /// The theme in [context], its type made for the view; Pixel's by day when
  /// none is given.
  static PixelThemeData of(BuildContext context) =>
      context
          .dependOnInheritedWidgetOfExactType<_PixelThemeScope>()
          ?.resolved ??
      _fallback(context);

  static PixelThemeData _fallback(BuildContext context) {
    final base = PixelThemeData.day();
    return PixelThemeData._resolved(
      base,
      base.textTheme.resolve(
        PixelGrid.of(context),
        1,
        locale: Localizations.maybeLocaleOf(context),
      ),
    );
  }

  /// [glyph] as the theme in [context] draws it.
  static Widget glyph(BuildContext context, RawGlyph glyph) =>
      of(context).glyphs.build(context, glyph);

  /// The theme in [context] if one is given.
  static PixelThemeData? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_PixelThemeScope>()?.resolved;

  /// [child] with the type of the theme in [context] no larger than
  /// [maxScaleFactor] times its unscaled size, as
  /// `MediaQuery.withClampedTextScaling` does for other text: for parts that
  /// lose their use at large sizes, such as a navigation bar's labels
  /// (Material stops those at 1.3). Sizes stay whole pixels.
  static Widget withClampedTextScaling({
    Key? key,
    double maxScaleFactor = double.infinity,
    required Widget child,
  }) =>
      _ClampedTextScale(key: key, maxScaleFactor: maxScaleFactor, child: child);

  @override
  Widget build(BuildContext context) {
    // Below a Pixel theme the ambient text scaler is none (the ladder is
    // already scaled), so a theme inside another keeps the outer one's scale.
    final outer = context
        .dependOnInheritedWidgetOfExactType<_PixelThemeScope>();
    final media = MediaQuery.of(context);
    final scale = (outer?.scale ?? 1) * media.textScaler.scale(20) / 20;
    return _scoped(context, data.reference, scale, child);
  }

  static Widget _scoped(
    BuildContext context,
    PixelThemeData reference,
    double scale,
    Widget child,
  ) {
    final media = MediaQuery.of(context);
    final grid = PixelGrid(devicePixelRatio: media.devicePixelRatio);
    final locale = Localizations.maybeLocaleOf(context);
    final resolved = PixelThemeData._resolved(
      reference,
      reference.textTheme.resolve(grid, scale, locale: locale),
    );
    final colors = reference.colors;
    return _PixelThemeScope(
      resolved: resolved,
      scale: scale,
      child: PixelGridScope(
        grid: grid,
        child: MediaQuery(
          data: media.copyWith(textScaler: TextScaler.noScaling),
          child: IconTheme.merge(
            data: IconThemeData(color: colors.text, size: grid.art(12)),
            child: DefaultSelectionStyle(
              cursorColor: colors.text,
              selectionColor: colors.selection,
              child: DefaultTextStyle(
                style: resolved.textTheme.body.copyWith(color: colors.text),
                child: child,
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(DiagnosticsProperty<PixelThemeData>('data', data));
  }
}

class _PixelThemeScope extends InheritedWidget {
  const _PixelThemeScope({
    required this.resolved,
    required this.scale,
    required super.child,
  });

  final PixelThemeData resolved;

  // The text scale the ladder was resolved at.
  final double scale;

  @override
  bool updateShouldNotify(_PixelThemeScope oldWidget) =>
      oldWidget.resolved != resolved || oldWidget.scale != scale;
}

class _ClampedTextScale extends StatelessWidget {
  const _ClampedTextScale({
    super.key,
    required this.maxScaleFactor,
    required this.child,
  });

  final double maxScaleFactor;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final outer = context
        .dependOnInheritedWidgetOfExactType<_PixelThemeScope>();
    if (outer == null || outer.scale <= maxScaleFactor) return child;
    return PixelTheme._scoped(
      context,
      outer.resolved.reference,
      maxScaleFactor,
      child,
    );
  }
}
