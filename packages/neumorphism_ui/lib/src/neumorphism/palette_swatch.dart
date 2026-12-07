import 'dart:ui' show lerpDouble;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'theme.dart';
import 'component_themes.dart';
import 'styled.dart';
import 'helpers/moulded.dart';

/// A palette (ui_core's [RawNamedPalette]: an id, a label and its swatches)
/// as a palette choice shows it beside the palette's name: a round well
/// pressed into the palette's plaster, its pigment set in the middle as a
/// bead, as they show in light or dark mode.
///
/// The well is lit as every part is, from the top start of the reading
/// direction, and ringed in a hairline of [NeumorphicColors.quiet], the mark
/// that stands clear on every surface and well, so the plaster of a palette as
/// pale or as dark as the wall still reads as a well. [size] is its
/// diameter, 24 by default (a radio's mark); it goes in a [NeumorphicRadio]'s
/// `suffix` or a row's leading place. The name beside it says which palette
/// it is: the swatch is left out of the semantics tree unless given a
/// [semanticLabel].
///
/// ```dart
/// NeumorphicRadioGroup<String>(
///   semanticLabel: 'Palette',
///   value: paletteId,
///   onChanged: setPalette,
///   options: [
///     for (final palette in palettes)
///       NeumorphicRadio(
///         palette.id,
///         label: Text(palette.label),
///         suffix: NeumorphicPaletteSwatch(palette),
///       ),
///   ],
/// )
/// ```
class NeumorphicPaletteSwatch extends StatelessWidget {
  /// [palette]'s well, [size] across.
  const NeumorphicPaletteSwatch(
    this.palette, {
    this.size = 24,
    this.brightness,
    this.semanticLabel,
    super.key,
    this.style,
  });

  /// The palette it shows: its first swatch is the pigment, its second (when
  /// it has one) the plaster; with one, the well is the theme's wall.
  final RawNamedPalette palette;

  /// Its diameter.
  final double size;

  /// Whether it shows the palette in light or dark mode; null follows the theme
  /// in scope.
  final Brightness? brightness;

  /// What a screen reader says for it alone; null leaves it out, for the
  /// text beside it name the palette.
  final String? semanticLabel;

  /// The swatch's own style, over the theme's [NeumorphicThemeData.swatchStyle]: its size is the well's, its side's
  /// colour the well's ring.
  ///
  /// Reads only `side`, `minimumSize`, `maximumSize` and `fixedSize`.
  final NeumorphicStyle? style;
  @override
  Widget build(BuildContext context) {
    final t = NeumorphicTheme.of(context);
    final c = t.colors;
    final look = neumorphicStyleOf([
      style,
      t.swatchStyle,
    ], NeumorphicStatesScope.of(context));
    final well = neumorphicSizeOf(look, Size.square(size));
    final night = switch (brightness) {
      Brightness.dark => true,
      Brightness.light => false,
      null => c.dark,
    };
    final swatches = palette.swatchesFor(
      night ? Brightness.dark : Brightness.light,
    );
    // Its own size in a column that stretches, at the start of the line.
    final face = Align(
      alignment: AlignmentDirectional.topStart,
      widthFactor: 1,
      heightFactor: 1,
      child: SizedBox.fromSize(
        size: well,
        child: CustomPaint(
          painter: _Well(
            plaster: swatches.length > 1 ? swatches[1] : c.background,
            pigment: swatches.first,
            ring: look.side?.color ?? c.quiet,
            away: c.lit(const Offset(1, 1)),
            night: night,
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
    properties.add(
      DiagnosticsProperty<NeumorphicStyle>('style', style, defaultValue: null),
    );
    properties
      ..add(StringProperty('palette', palette.id))
      ..add(DoubleProperty('size', size, defaultValue: 24))
      ..add(
        EnumProperty<Brightness>('brightness', brightness, defaultValue: null),
      )
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null));
  }
}

/// A round well of [plaster] with a bead of [pigment], its shade on the
/// inner edge toward the light and its catch-light on the edge away from it
/// ([away] points away from the light), in a hairline [ring].
class _Well extends CustomPainter {
  const _Well({
    required this.plaster,
    required this.pigment,
    required this.ring,
    required this.away,
    required this.night,
  });

  final Color plaster, pigment, ring;
  final Offset away;
  final bool night;

  @override
  void paint(Canvas canvas, Size size) {
    final d = size.shortestSide;
    final centre = size.center(Offset.zero);
    final r = d / 2;
    final well = Path()..addOval(Rect.fromCircle(center: centre, radius: r));
    canvas.drawPath(well, Paint()..color = plaster);
    canvas.save();
    canvas.clipPath(well);
    // The wall round the well throws its shade on the inner edge nearest the
    // light, and the far edge catches the light.
    final band = lerpDouble(2, 5, (d - 16) / 32)!.clamp(2.0, 5.0);
    final shift = away * (band * .6);
    void edge(Offset by, Color color) => canvas.drawCircle(
      centre + by,
      r + band / 2,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = band
        ..color = color
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, band * .5),
    );
    edge(shift, Color.fromRGBO(0, 0, 0, night ? .5 : .2));
    edge(-shift, Color.fromRGBO(255, 255, 255, night ? .08 : .6));
    canvas.restore();
    canvas.drawCircle(centre, r * .38, Paint()..color = pigment);
    canvas.drawCircle(
      centre,
      r - .5,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1
        ..color = ring,
    );
  }

  @override
  bool shouldRepaint(_Well old) =>
      old.plaster != plaster ||
      old.pigment != pigment ||
      old.ring != ring ||
      old.away != away ||
      old.night != night;
}
