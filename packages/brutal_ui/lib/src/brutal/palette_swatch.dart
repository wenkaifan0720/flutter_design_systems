/// A palette's swatch, for the choice that picks a palette.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'theme.dart';

/// A palette ([BrutalThemeData.defaultPalette] or an app's own [RawNamedPalette]) as a
/// settings choice draws it beside the palette's name: its colours as flat
/// stripes side by side in one square (the signal, the lead block, the
/// page), ruled round in the text colour of the text beside it, as they show in light mode
/// or in dark mode.
///
/// Its rule takes the ambient [IconTheme]'s colour, the text colour a glyph in its
/// place would have: text colour on a page, a menu or a segment, paper on a chosen
/// (coloured) row. So it keeps its edge on every background in light and dark mode,
/// however close its page stripe is to that background. It takes the size of an
/// icon where it stands (the ambient [IconTheme]: a list tile's or a menu
/// row's leading slot, a segment's icon), so it goes where an icon goes. The
/// name beside it says which palette it is: the swatch itself is left out of
/// the semantics tree unless given a [semanticLabel].
///
/// ```dart
/// BrutalListTile(leading: BrutalPaletteSwatch(palette), title: palette.label, selected: palette.id == chosen.id, onTap: () => choose(palette))
/// ```
class BrutalPaletteSwatch extends StatelessWidget {
  /// [palette]'s swatch, [size] across.
  const BrutalPaletteSwatch(
    this.palette, {
    super.key,
    this.size,
    this.brightness,
    this.semanticLabel,
  });

  /// The palette it shows, its swatches as stripes in order from the start.
  final RawNamedPalette palette;

  /// Its width and height; null takes the ambient [IconTheme]'s size, 24
  /// when none is set.
  final double? size;

  /// Whether it shows the palette in light or dark mode; null follows the theme
  /// in scope.
  final Brightness? brightness;

  /// What a screen reader says for it alone; null leaves it out, for the
  /// name beside it says it.
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final theme = BrutalTheme.of(context);
    final glyph = IconTheme.of(context);
    final side = size ?? glyph.size ?? 24;
    final colours = palette.swatchesFor(brightness ?? theme.colors.brightness);
    // The look's one rule at an icon's 24, thinning in step on a smaller
    // square so the stripes stay wide enough to read at a segment's 18.
    final rule = side < 24 ? theme.borderWidth * side / 24 : theme.borderWidth;
    final face = SizedBox.square(
      dimension: side,
      child: DecoratedBox(
        position: DecorationPosition.foreground,
        decoration: BoxDecoration(
          border: Border.all(
            color: glyph.color ?? theme.colors.foreground,
            width: rule,
          ),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final colour in colours)
              Expanded(child: ColoredBox(color: colour)),
          ],
        ),
      ),
    );
    final label = semanticLabel;
    return label == null
        ? ExcludeSemantics(child: face)
        : Semantics(
            label: label,
            image: true,
            child: ExcludeSemantics(child: face),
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
