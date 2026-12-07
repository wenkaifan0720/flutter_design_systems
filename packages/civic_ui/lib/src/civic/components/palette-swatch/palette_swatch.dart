import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../../theme.dart';

/// A palette ([CivicThemeData.defaultPalette] or an app's own [RawNamedPalette]) as a
/// settings choice draws it beside the palette's name: a disc of its action
/// colour, as it shows in light or dark mode, ringed in the theme's border
/// colour. A palette of several colours shares the disc between them, the
/// first from the top.
///
/// The ring is the field edge's colour, so a disc close to the page's colour
/// still shows its round, in light and dark mode. It takes the size of an icon
/// where it stands (the ambient [IconTheme], 24 when none is set), so it
/// goes where an icon goes: a [CivicRadio]'s `leading`, a menu row's
/// `leading` or a segment's `icon`. The name beside it says which palette
/// it is: the swatch itself is left out of the semantics tree unless given
/// a [semanticLabel].
///
/// ```dart
/// CivicRadioGroup<String>(
///   labelText: 'Colour',
///   groupValue: saved,
///   onChanged: choose,
///   children: [
///     for (final palette in palettes)
///       CivicRadio(
///         value: palette.id,
///         labelText: palette.label,
///         leading: CivicPaletteSwatch(palette),
///       ),
///   ],
/// )
/// ```
class CivicPaletteSwatch extends StatelessWidget {
  /// [palette]'s swatch, [size] across.
  const CivicPaletteSwatch(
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
    final t = context.civicTheme;
    final side = size ?? IconTheme.of(context).size ?? 24;
    final face = CustomPaint(
      size: Size.square(side),
      painter: _Disc(
        colours: palette.swatchesFor(brightness ?? t.brightness),
        ring: t.border,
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

class _Disc extends CustomPainter {
  const _Disc({required this.colours, required this.ring});

  final List<Color> colours;
  final Color ring;

  @override
  void paint(Canvas canvas, Size size) {
    final disc = Offset.zero & size;
    final sweep = 2 * math.pi / math.max(colours.length, 1);
    for (final (i, colour) in colours.indexed) {
      canvas.drawArc(
        disc,
        -math.pi / 2 + i * sweep,
        sweep,
        true,
        Paint()..color = colour,
      );
    }
    canvas.drawCircle(
      disc.center,
      size.shortestSide / 2 - 0.5,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1
        ..color = ring,
    );
  }

  @override
  bool shouldRepaint(_Disc old) =>
      !listEquals(old.colours, colours) || old.ring != ring;
}
