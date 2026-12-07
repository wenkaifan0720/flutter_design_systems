/// A palette's swatch, for the choice that picks a palette.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import 'theme.dart';

/// One of an app's palettes (a [RawNamedPalette]) as a settings choice draws it beside the palette's name: one disc split
/// between the palette's colours, its act on top, as they show in light mode or in
/// dark mode.
///
/// It is ringed in the theme's quieter text colour ([FrostedColorScheme.textSecondary],
/// the text colour of the text beside it), so it keeps its edge on every background it
/// stands on (the canvas, a glass tile, a menu's pane), in light and dark mode,
/// whatever its own colours: a pale canvas on a pale page, a dark act on a
/// dark one. It takes the size of an icon where it stands (the ambient
/// [IconTheme], else 24), so it goes where an icon or a radio's
/// [FrostedRadio.suffix] goes. The name beside it says which palette it is:
/// the swatch itself is left out of the semantics tree unless given a
/// [semanticLabel].
///
/// ```dart
/// FrostedRadioGroup<String>(
///   labelText: 'Palette',
///   value: paletteId,
///   onChanged: (id) => setState(() => paletteId = id),
///   options: [
///     for (final palette in palettes)
///       FrostedRadio(
///         palette.id,
///         Text(palette.label),
///         suffix: FrostedPaletteSwatch(palette),
///       ),
///   ],
/// )
/// ```
class FrostedPaletteSwatch extends StatelessWidget {
  /// The swatch of [palette].
  const FrostedPaletteSwatch(
    this.palette, {
    this.size,
    this.brightness,
    this.semanticLabel,
    super.key,
  });

  /// The palette it draws.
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
    final t = context.frostedTheme;
    final side = size ?? IconTheme.of(context).size ?? 24;
    final swatch = CustomPaint(
      size: Size.square(side),
      painter: _SplitDisc(
        palette.swatchesFor(brightness ?? t.brightness),
        ring: t.colorScheme.textSecondary,
        rtl: Directionality.maybeOf(context) == TextDirection.rtl,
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

// One disc parted on the diagonal between the swatches, the first (the act)
// on the top, end side (top, start in RTL), in a hairline ring.
class _SplitDisc extends CustomPainter {
  const _SplitDisc(this.colors, {required this.ring, required this.rtl});

  final List<Color> colors;
  final Color ring;
  final bool rtl;

  @override
  void paint(Canvas canvas, Size size) {
    final disc = Offset.zero & size;
    if (rtl) {
      canvas
        ..save()
        ..translate(size.width, 0)
        ..scale(-1, 1);
    }
    if (colors.isNotEmpty) {
      final share = 2 * math.pi / colors.length;
      for (final (i, color) in colors.indexed) {
        canvas.drawArc(
          disc,
          -3 * math.pi / 4 + share * i,
          share,
          true,
          Paint()..color = color,
        );
      }
    }
    if (rtl) canvas.restore();
    canvas.drawCircle(
      disc.center,
      size.shortestSide / 2 - .5,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1
        ..color = ring,
    );
  }

  @override
  bool shouldRepaint(_SplitDisc old) =>
      !listEquals(old.colors, colors) || old.ring != ring || old.rtl != rtl;
}
