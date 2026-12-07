/// A palette's swatch, for the choice that picks a palette.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'theme.dart';

/// One of an app's palettes (a [RawNamedPalette]) as a settings choice draws
/// it beside the palette's name: Fluent's colour
/// swatch, a tile of the palette's background at the control corner with its
/// brand colour as a disc on it, as they show in light or dark mode.
///
/// It is edged in the theme's accessible stroke (`neutralStrokeAccessible`,
/// [Fluent2ThemeData.edge], the stroke round the radio and the check box
/// beside it), so it keeps its edge on every background it stands on (the page,
/// a card, a menu, a selected row), in light and dark mode, whatever its own
/// colours. It takes the size of an icon where it stands (the ambient
/// [IconTheme], else 20, Fluent's menu and list icon), so it goes where an
/// icon or a radio's secondary goes. The name beside it says which palette it
/// is: the swatch itself is left out of the semantics tree unless given a
/// [semanticLabel].
///
/// ```dart
/// Fluent2RadioGroup<RawNamedPalette>(
///   label: Text('Palette'),
///   value: palette,
///   onChanged: (value) => setState(() => palette = value),
///   options: [
///     for (final palette in palettes)
///       Fluent2Radio(
///         palette,
///         Text(palette.label),
///         secondary: Fluent2PaletteSwatch(palette),
///       ),
///   ],
/// )
/// ```
class Fluent2PaletteSwatch extends StatelessWidget {
  /// The swatch of [palette].
  const Fluent2PaletteSwatch(
    this.palette, {
    this.size,
    this.brightness,
    this.semanticLabel,
    super.key,
  });

  /// The palette it draws.
  final RawNamedPalette palette;

  /// Its side; null takes the ambient [IconTheme]'s size, else 20.
  final double? size;

  /// Which of the palette's colours it shows; null is the theme's brightness.
  final Brightness? brightness;

  /// What a screen reader hears; null leaves the swatch out of the semantics
  /// tree, for the name beside it says which palette it is.
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final t = context.fluent2Theme;
    final side = size ?? IconTheme.of(context).size ?? 20;
    final swatches = palette.swatchesFor(brightness ?? t.brightness);
    final swatch = CustomPaint(
      size: Size.square(side),
      painter: _SwatchPainter(
        swatches,
        edge: t.edge,
        radius: t.radiusMedium,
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

// The palette's last swatch is its ground: the tile. The others stand on it
// as discs, in reading order; a palette of one colour is a tile of it.
class _SwatchPainter extends CustomPainter {
  const _SwatchPainter(
    this.swatches, {
    required this.edge,
    required this.radius,
    required this.rtl,
  });

  final List<Color> swatches;
  final Color edge;
  final double radius;
  final bool rtl;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final corner = math.min(radius, size.shortestSide / 2);
    final tile = RRect.fromRectAndRadius(rect, Radius.circular(corner));
    final ground = swatches.isEmpty ? edge : swatches.last;
    canvas.drawRRect(tile, Paint()..color = ground);
    final dots = swatches.length > 1
        ? swatches.sublist(0, swatches.length - 1)
        : const <Color>[];
    if (dots.isNotEmpty) {
      final n = dots.length;
      final d = n == 1 ? size.shortestSide * .5 : size.width / (n + 1.5);
      final gap = (size.width - n * d) / (n + 1);
      for (var i = 0; i < n; i++) {
        final at = rtl ? n - 1 - i : i;
        final x = gap + at * (d + gap) + d / 2;
        canvas.drawCircle(
          Offset(x, size.height / 2),
          d / 2,
          Paint()..color = dots[i],
        );
      }
    }
    canvas.drawRRect(
      tile.deflate(.5),
      Paint()
        ..color = edge
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1,
    );
  }

  @override
  bool shouldRepaint(_SwatchPainter old) =>
      !listEquals(old.swatches, swatches) ||
      old.edge != edge ||
      old.radius != radius ||
      old.rtl != rtl;
}
