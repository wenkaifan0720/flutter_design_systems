import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../helpers/styled.dart';
import '../component_themes.dart';
import '../theme.dart';

/// A palette an app offers (a [RawNamedPalette]: its name and its accent
/// and background in light and dark mode) as a palette choice shows it beside the palette's name: a tile of the
/// palette's background with its accent as a dot in the middle, as they show by
/// day or in dark mode.
///
/// The tile is edged in a hairline of [MinimalThemeData.mutedForeground],
/// the quiet text colour: 4:1 or more against every background a choice stands on (the
/// page, a card, the quiet fill, a well, a chosen row's overlay) in Minimal's
/// own palette and the docs site's five, in light and dark mode, so a background as pale or as dark as the page
/// still reads as a tile. [size] is its side, 16 by default (a row's glyph); it goes
/// where a glyph or a swatch goes: a [MinimalRadioOption]'s `secondary`, a
/// [MinimalChoiceRow]'s or a [MinimalListTile]'s `leading`. The name beside
/// it says which palette it is: the swatch is left out of the semantics tree
/// unless given a [semanticLabel].
///
/// ```dart
/// MinimalRadioGroup<RawNamedPalette>(
///   value: chosen,
///   onChanged: setPalette,
///   options: [
///     for (final palette in palettes)
///       MinimalRadioOption(
///         value: palette,
///         label: Text(palette.label),
///         secondary: MinimalPaletteSwatch(palette),
///       ),
///   ],
/// )
/// ```
class MinimalPaletteSwatch extends StatelessWidget {
  /// [palette]'s tile, [size] square.
  const MinimalPaletteSwatch(
    this.palette, {
    this.size,
    this.brightness,
    this.semanticLabel,
    this.style,
    super.key,
  });

  /// The palette it shows: its first swatch is the accent, its second (when
  /// it has one) the background; with one, the tile is the theme's background.
  final RawNamedPalette palette;

  /// Its width and height; null takes the style's size, else 16.
  final double? size;

  /// The tile's style, over `components.paletteSwatch`: `side` (or `edge`)
  /// its border, `shape`, `borderRadius` and `corners` its outline (a quarter
  /// of its side unless given), `shadows` and `depth` a lift, and
  /// `minimumSize`, `maximumSize` and `fixedSize` its size. The tile shows
  /// the palette's own colours and says no words: `fill`, `foreground`,
  /// `textStyle`, `padding`, `iconColor` and `iconSize` do not apply.
  final MinimalStyle? style;

  /// Whether it shows the palette in light or dark mode; null follows the theme
  /// in scope.
  final Brightness? brightness;

  /// What a screen reader says for it alone; null leaves it out, for the
  /// words beside it name the palette.
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final t = context.minimalTheme;
    final swatches = palette.swatchesFor(brightness ?? t.brightness);
    final so = RawStyleOf([style, t.components.paletteSwatch], const {});
    final size = this.size ?? so.boxSize(const Size.square(16)).shortestSide;
    final ground = swatches.length > 1 ? swatches[1] : t.background;
    final rim =
        so.side ??
        minimalLineSide(so.sideColor ?? t.mutedForeground, t.hairline);
    final lift = so.lift(t, null);
    final face = SizedBox.square(
      dimension: size,
      child: DecoratedBox(
        decoration: so.shaped
            ? minimalFrame(
                so.outline(t, RawCorner.small),
                fill: ground,
                side: rim,
                shadows: lift,
              )
            : BoxDecoration(
                color: ground,
                // A quarter of its side, as a small control's corner is of
                // its height: never round, which reads as a radio.
                borderRadius: BorderRadius.circular(size / 4),
                border: Border.fromBorderSide(rim),
                boxShadow: lift,
              ),
        child: Center(
          child: SizedBox.square(
            dimension: size / 2,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: swatches.first,
                shape: BoxShape.circle,
              ),
            ),
          ),
        ),
      ),
    );
    final label = semanticLabel;
    return label == null
        ? ExcludeSemantics(child: face)
        : Semantics(label: label, image: true, child: face);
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
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(
        DiagnosticsProperty<MinimalStyle>('style', style, defaultValue: null),
      );
  }
}
