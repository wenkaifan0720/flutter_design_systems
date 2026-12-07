import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'surface.dart';
import 'theme.dart';

/// [ClayThemeData.defaultPalette] or an app's own [RawNamedPalette], as a
/// settings choice draws it beside the palette's name: a ball of clay in the
/// palette's accent, as it shows in light or dark mode.
///
/// It is raised clay, as a key is: lit on its top and leading side, shaded on
/// its lower trailing side and casting its shadow, so it keeps its round on
/// the page's clay in light mode and, in dark mode, its lit edge stands apart from the
/// dark background in its own hue. It takes the size of an icon where it stands
/// (the ambient [IconTheme], 24 when none is set), so it goes where an icon
/// goes: a radio option's `leadingOf`, a menu row's or a list tile's
/// `leading`, or a segment's `icon`. The name beside it says which palette
/// it is: the swatch itself is left out of the semantics tree unless given a
/// [semanticLabel].
///
/// ```dart
/// ClayRadioGroup<RawNamedPalette>(
///   options: [ClayThemeData.defaultPalette, ...ownPalettes],
///   groupValue: palette,
///   labelOf: (p) => p.label,
///   leadingOf: ClayPaletteSwatch.new,
///   onChanged: choose,
/// )
/// ```
class ClayPaletteSwatch extends StatelessWidget {
  /// [palette]'s swatch, [size] across.
  const ClayPaletteSwatch(
    this.palette, {
    super.key,
    this.size,
    this.brightness,
    this.semanticLabel,
  });

  /// The palette it shows.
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
    final colors = ClayTheme.of(context).colors;
    final side = size ?? IconTheme.of(context).size ?? 24;
    final [accent, ...] = palette.swatchesFor(brightness ?? colors.brightness);
    final ball = SizedBox.square(
      dimension: side,
      child: ClaySurface(
        decoration: ClaySurfaceDecoration.raised(
          colors,
          color: accent,
          radius: side / 2,
        ),
      ),
    );
    final label = semanticLabel;
    return label == null
        ? ExcludeSemantics(child: ball)
        : Semantics(
            label: label,
            image: true,
            child: ExcludeSemantics(child: ball),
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
