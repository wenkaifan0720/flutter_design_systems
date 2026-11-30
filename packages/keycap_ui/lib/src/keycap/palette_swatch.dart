// Keycap: a colourway's swatch, for the choice that picks one.

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'theme.dart';

/// A colourway (a [RawNamedPalette]: its keys as swatches, by day and by
/// night) as a settings choice draws it beside the colourway's name: a
/// key's square, its corners a key's, banded in the colourway's keys (the
/// accent, the modifier, the alpha) as they show by day or by night, the
/// accent at the reading start.
///
/// It is edged in the theme's supporting ink ([KeycapColors.inkMuted], the
/// ink of the words beside it), so it keeps its edge on every ground it
/// stands on (the case, a well, a page, a panel), by day and by night,
/// whatever its own colours: a pale alpha on a pale page, a dark modifier on
/// a dark case. It takes the size of an icon where it stands (the ambient
/// [IconTheme], else 24), so it goes in a list row's `leading` or wherever
/// an icon goes. The name beside it says which colourway it is: the swatch
/// itself is left out of the semantics tree unless given a [semanticLabel].
///
/// ```dart
/// KeycapListGroup(
///   header: 'Colourway',
///   children: [
///     for (final option in colourways) // the app's, Keycap's own first
///       KeycapListTile(
///         leading: KeycapPaletteSwatch(option),
///         title: option.label,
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
    super.key,
  });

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
    final c = KeycapTheme.of(context).colors;
    final side = size ?? IconTheme.of(context).size ?? 24;
    final corner = BorderRadius.circular(side / 4);
    final colours = palette.swatchesFor(brightness ?? c.brightness);
    final swatch = SizedBox.square(
      dimension: side,
      child: DecoratedBox(
        position: DecorationPosition.foreground,
        decoration: BoxDecoration(
          borderRadius: corner,
          border: Border.all(color: c.inkMuted),
        ),
        child: ClipRRect(
          borderRadius: corner,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final colour in colours)
                Expanded(child: ColoredBox(color: colour)),
            ],
          ),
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
