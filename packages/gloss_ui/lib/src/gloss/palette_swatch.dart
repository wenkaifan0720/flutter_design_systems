// Gloss: a palette's swatch, for the choice that picks a palette.

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import 'package:ui_core/ui_core.dart';

import 'parts/corners.dart';

import 'surface.dart';
import 'theme.dart';

/// A palette (a [RawNamedPalette]: its gel and its page as swatches, in light
/// and dark mode) as a settings choice draws it beside the palette's name: the
/// gel as a glazed bead set in a dish of the page, as they show in light mode or in
/// dark mode.
///
/// The dish is ringed in the theme's quieter text colour ([GlossColors.textSecondary],
/// the text colour of the text beside it), so the swatch keeps its edge on every
/// background it stands on (the page, a well, a pearl key, a menu's porcelain),
/// in light and dark mode, whatever its own colours: a pale page on a pale
/// background, a dark one on a dark background. It takes the size of an icon where it
/// stands (the ambient [IconTheme], else 24), so it goes where an icon goes
/// or after a radio's words (`GlossRadioGroup.trailingOf`). The name beside
/// it says which palette it is: the swatch itself is left out of the
/// semantics tree unless given a [semanticLabel].
///
/// ```dart
/// GlossRadioGroup<RawNamedPalette>(
///   options: palettes, // the app's, Gloss's own jade first
///   groupValue: palette,
///   labelOf: (palette) => palette.label,
///   trailingOf: (palette) => GlossPaletteSwatch(palette),
///   onChanged: (next) => setState(() => palette = next),
/// )
/// ```
class GlossPaletteSwatch extends StatelessWidget {
  /// Builds the swatch style from Flutter values.
  static final styleFrom = glossStyleFrom;

  /// This swatch’s style, over [GlossThemeData.paletteSwatchStyle].
  ///
  /// Reads only `fill`, `edge`, `side`, `shape`, `borderRadius`, `corners`,
  /// `padding`, `minimumSize`, `maximumSize`, `fixedSize`, `iconSize`, `depth`
  /// and `shadows`.
  final GlossStyle? style;

  /// The swatch of [palette].
  const GlossPaletteSwatch(
    this.palette, {
    this.size,
    this.style,
    this.brightness,
    this.semanticLabel,
    super.key,
  });

  /// The palette it draws: its first swatch is the gel, its second the page.
  final RawNamedPalette palette;

  /// Its side; null takes the ambient [IconTheme]'s size, else 24.
  final double? size;

  /// Which of the palette's colours it shows; null is the theme's brightness.
  final Brightness? brightness;

  /// What a screen reader hears; null leaves the swatch out of the semantics
  /// tree, for the name beside it says which palette it is.
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final theme = GlossTheme.of(context);
    final c = theme.colors;
    final layers = RawStyleOf([style, theme.paletteSwatchStyle], const {});
    final direction = Directionality.of(context);
    final side = size ?? layers.iconSize ?? IconTheme.of(context).size ?? 24;
    final colours = palette.swatchesFor(brightness ?? c.brightness);
    final gel = colours.isEmpty ? c.jade : colours.first;
    final page = colours.length > 1 ? colours[1] : c.page;
    final hsl = HSLColor.fromColor(gel);
    final extent = glossBodySize(layers, Size.square(side));
    final padding =
        layers.padding(direction) ?? EdgeInsets.all(extent.shortestSide * .2);
    final radius = glossCornersOf(theme, layers, RawCorner.full, direction);
    final outer =
        glossShapeStyle(layers).shape ??
        (radius == null
            ? const CircleBorder()
            : RoundedRectangleBorder(borderRadius: radius));
    final bead = GlossSurfaceDecoration.gel(c)
        .glazed(gel)
        .copyWith(
          edge: hsl
              .withLightness((hsl.lightness - 0.12).clamp(0.0, 1.0))
              .toColor(),
          glow: Color.lerp(
            gel,
            const Color(0xFFFFFFFF),
            0.5,
          )!.withValues(alpha: 0.4),
          lift: .5,
          corners: glossCornersInset(radius, padding.left),
          shape: glossInsetMould(glossMould(layers, theme), padding.left),
          depth: layers.depth,
          shadows: layers.shadows,
        );
    final swatch = SizedBox.fromSize(
      size: extent,
      child: DecoratedBox(
        decoration: ShapeDecoration(
          color: layers.backgroundColor ?? page,
          shape: outer.copyWith(
            side:
                layers.side ??
                BorderSide(color: layers.sideColor ?? c.textSecondary),
          ),
        ),
        child: Padding(
          padding: padding,
          child: GlossSurface(decoration: bead),
        ),
      ),
    );
    final label = semanticLabel;
    if (label == null) return ExcludeSemantics(child: swatch);
    return Semantics(label: label, image: true, child: swatch);
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<RawNamedPalette>('palette', palette))
      ..add(DoubleProperty('size', size, defaultValue: null))
      ..add(
        EnumProperty<Brightness>('brightness', brightness, defaultValue: null),
      )
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null));
  }
}
