// Keycap: a colourway's swatch, for the choice that picks one.

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'cap.dart';
import 'theme.dart';

/// A colourway (a [RawNamedPalette]: its keys as swatches, in light and dark
/// mode) as a settings choice draws it beside the colourway's name: a
/// key's square, its corners a key's, banded in the colourway's keys (the
/// accent, the modifier, the alpha) as they show in light or dark mode, the
/// accent at the reading start.
///
/// It is edged in the theme's supporting text colour ([KeycapColors.textMuted], the
/// text colour of the text beside it), so it keeps its edge on every background it
/// stands on (the case, a well, a page, a panel), in light and dark mode,
/// whatever its own colours: a pale alpha on a pale page, a dark modifier on
/// a dark case. It takes the size of an icon where it stands (the ambient
/// [IconTheme], else 24), so it goes in a list row's `leading` or wherever
/// an icon goes. The name beside it says which colourway it is: the swatch
/// itself is left out of the semantics tree unless given a [semanticLabel].
///
/// ```dart
/// KeycapListGroup(
///   header: const Text('Colourway'),
///   children: [
///     for (final option in colourways) // the app's, Keycap's own first
///       KeycapListTile(
///         leading: KeycapPaletteSwatch(option),
///         title: Text(option.label),
///         selected: option.id == palette.id,
///         onTap: () => setState(() => palette = option),
///       ),
///   ],
/// )
/// ```
class KeycapPaletteSwatch extends StatelessWidget {
  /// The swatch of [palette].
  const KeycapPaletteSwatch(
    this.palette, {
    this.size,
    this.brightness,
    this.semanticLabel,
    this.style,
    super.key,
  });

  /// Overrides, over [KeycapThemeData.paletteSwatchStyle]: [RawStyle.sideColor]
  /// the border's colour, [RawStyle.side] its width.
  ///
  /// Reads only `edge`, `side`, `shape`, `borderRadius`, `corners`,
  /// `minimumSize`, `maximumSize`, `fixedSize` and `iconSize`.
  final KeycapStyle? style;

  /// The colourway it draws.
  final RawNamedPalette palette;

  /// Its side; null takes the ambient [IconTheme]'s size, else 24.
  final double? size;

  /// Which of the colourway's colours it shows; null is the theme's
  /// brightness.
  final Brightness? brightness;

  /// What a screen reader hears; null leaves the swatch out of the semantics
  /// tree, for the name beside it says which colourway it is.
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final theme = KeycapTheme.of(context);
    final c = theme.colors;
    final layered = RawStyleOf([style, theme.paletteSwatchStyle], const {});
    final face = keycapControlSize(
      layered,
      Size.square(size ?? layered.iconSize ?? IconTheme.of(context).size ?? 24),
    );
    final side = face.shortestSide;
    final corner = BorderRadius.circular(side / 4);
    final colours = palette.swatchesFor(brightness ?? c.brightness);
    final rim = BorderSide(
      color: layered.sideColor ?? layered.side?.color ?? c.textMuted,
      width: layered.side?.width ?? 1,
    );
    final outline = keycapStyledOutline(theme, layered, RawCorner.small);
    final strips = Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final colour in colours)
          Expanded(child: ColoredBox(color: colour)),
      ],
    );
    final swatch = SizedBox.fromSize(
      size: face,
      child: DecoratedBox(
        position: DecorationPosition.foreground,
        decoration: outline == null
            ? BoxDecoration(
                borderRadius: corner,
                border: Border.all(color: rim.color, width: rim.width),
              )
            : ShapeDecoration(shape: outline.copyWith(side: rim)),
        child: outline == null
            ? ClipRRect(borderRadius: corner, child: strips)
            : ClipPath(
                clipper: ShapeBorderClipper(
                  shape: outline,
                  textDirection: Directionality.of(context),
                ),
                child: strips,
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
