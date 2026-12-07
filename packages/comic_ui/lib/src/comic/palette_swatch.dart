// A palette's swatch: its colours side by side in an inked square, by day or by night.
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'theme.dart';

/// One palette's swatch: its colours as they print in light or dark mode, side by side in a square with the theme's small
/// corner, ruled in [ComicColors.nightLine], the contour in light mode and the light line in dark mode, so the square keeps its edge
/// on the newsprint and on the night page. It takes an icon's size where it stands, so it goes in a [ComicRadio]'s `leading`, a menu
/// row's or a list tile's `leading` or a segment's `icon`; a screen reader hears the name beside it, not the swatch.
///
/// ```dart
/// ComicRadioGroup<String>(labelText: 'Palette', options: [for (final palette in [ComicThemeData.defaultPalette, ...ownPalettes]) ComicRadio(palette.id, palette.label, leading: ComicPaletteSwatch(palette))], groupValue: saved, onChanged: choose)
/// ```
class ComicPaletteSwatch extends StatelessWidget {
  /// [palette]'s swatch, [size] across.
  const ComicPaletteSwatch(
    this.palette, {
    super.key,
    this.size,
    this.brightness,
    this.semanticLabel,
  });

  /// The palette it shows: [ComicThemeData.defaultPalette] or an app's own.
  final RawNamedPalette palette;

  /// Its width and height; null takes the ambient [IconTheme]'s size, 24 where there is none.
  final double? size;

  /// Which issue's colours it shows; null shows the theme's own.
  final Brightness? brightness;

  /// What a screen reader hears; null keeps the swatch silent beside the name it stands with.
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final t = ComicTheme.of(context);
    final side = size ?? IconTheme.of(context).size ?? 24;
    final colors = palette.swatchesFor(brightness ?? t.brightness);
    // Inked as a part is, at the theme's small corner; the line that reads on a night page as on the day's.
    final shape = t.shapes.small.copyWith(
      side: BorderSide(color: t.colors.nightLine, width: t.borderWidth(2)),
    );
    final swatch = SizedBox.square(
      dimension: side,
      child: DecoratedBox(
        position: DecorationPosition.foreground,
        decoration: ShapeDecoration(shape: shape),
        child: ClipPath(
          clipper: ShapeBorderClipper(
            shape: shape,
            textDirection: Directionality.of(context),
          ),
          // Colours have no reading direction: a palette's stripes stand in one order in every language.
          child: Row(
            textDirection: TextDirection.ltr,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final color in colors)
                Expanded(child: ColoredBox(color: color)),
            ],
          ),
        ),
      ),
    );
    final label = semanticLabel;
    if (label == null) return ExcludeSemantics(child: swatch);
    return Semantics(
      label: label,
      image: true,
      excludeSemantics: true,
      child: swatch,
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('palette', palette.id))
      ..add(DoubleProperty('size', size, defaultValue: null))
      ..add(
        EnumProperty<Brightness>('brightness', brightness, defaultValue: null),
      )
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null));
  }
}
