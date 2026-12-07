/// A palette's swatch, for the choice that picks a palette.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'component_themes.dart';
import 'parts/part_style.dart';
import 'theme.dart';

/// A palette (a [RawNamedPalette]: its primary and its surface, in light and
/// dark mode) as a settings choice draws it beside the palette's name: Material's round
/// colour option, the palette's primary as a disc inside a ring of its
/// surface, as they show in light or dark mode.
///
/// It is edged in the theme's `outline` role, so it keeps its edge on every
/// background it stands on (a page, a menu, a selected row), in light and dark mode,
/// whatever its own colours. It takes the size of an icon where it stands
/// (the ambient [IconTheme]: 24 in a radio row or a list row), so it goes in
/// a row's leading place: an `ExpressiveRadioOption`'s or an
/// `ExpressiveListTile`'s `leading`. The name beside it says which palette
/// it is: the swatch itself is left out of the semantics tree unless given a
/// [semanticLabel].
///
/// ```dart
/// ExpressiveRadioGroup<String>(
///   semanticLabel: 'Colour',
///   value: paletteId,
///   options: [
///     for (final palette in palettes) // the app's, Baseline first
///       ExpressiveRadioOption(
///         value: palette.id,
///         label: Text(palette.label),
///         leading: ExpressivePaletteSwatch(palette),
///       ),
///   ],
///   onChanged: (id) => setState(() => paletteId = id),
/// )
/// ```
class ExpressivePaletteSwatch extends StatelessWidget {
  /// [palette]'s swatch, [size] across.
  const ExpressivePaletteSwatch(
    this.palette, {
    this.size,
    this.brightness,
    this.semanticLabel,
    this.style,
    super.key,
  });

  /// Visual overrides: the edge's colour (outline).
  ///
  /// Reads only `outline` and `iconSize`.
  final ExpressiveComponentThemeData? style;

  /// The palette it shows: its first swatch (its primary) fills the disc,
  /// the rest share the ring round it, in order from the top.
  final RawNamedPalette palette;

  /// Its width and height; null takes the ambient [IconTheme]'s size, 24
  /// when none is set.
  final double? size;

  /// Whether it shows the palette in light or dark mode; null follows the
  /// theme in scope.
  final Brightness? brightness;

  /// What a screen reader says for it alone; null leaves it out, for the
  /// label beside it says it.
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final theme = context.expressiveTheme;
    final own = ExpressivePartStyle(
      const ExpressiveComponentThemeData(),
      style,
    );
    // Its size, else a style's glyph size, else the ambient icon size.
    final side = size ?? own.iconSize ?? IconTheme.of(context).size ?? 24;
    final swatches = palette.swatchesFor(brightness ?? theme.brightness);
    final face = CustomPaint(
      size: Size.square(side),
      painter: _SwatchPainter(
        swatches: swatches,
        edge: own.outline ?? theme.colors.outline,
        clockwise: Directionality.maybeOf(context) != TextDirection.rtl,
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
        DiagnosticsProperty<ExpressiveComponentThemeData?>(
          'style',
          style,
          defaultValue: null,
        ),
      );
  }
}

/// The disc, the ring of the other swatches and the outline round both.
class _SwatchPainter extends CustomPainter {
  const _SwatchPainter({
    required this.swatches,
    required this.edge,
    required this.clockwise,
  });

  final List<Color> swatches;
  final Color edge;
  final bool clockwise;

  /// The outline's width.
  static const double edgeWidth = 1;

  @override
  void paint(Canvas canvas, Size size) {
    final centre = size.center(Offset.zero);
    final outer = size.shortestSide / 2;
    final fill = Paint()..isAntiAlias = true;
    final ring = swatches.skip(1).toList(growable: false);
    if (ring.isEmpty) {
      canvas.drawCircle(centre, outer, fill..color = swatches.first);
    } else {
      // The ring is a fifth of the swatch across, the disc the rest.
      final rect = Rect.fromCircle(center: centre, radius: outer);
      final sweep = 2 * math.pi / ring.length;
      for (var i = 0; i < ring.length; i++) {
        final start = -math.pi / 2 + (clockwise ? i : -i - 1) * sweep;
        canvas.drawArc(rect, start, sweep, true, fill..color = ring[i]);
      }
      canvas.drawCircle(centre, outer * 0.6, fill..color = swatches.first);
    }
    canvas.drawCircle(
      centre,
      outer - edgeWidth / 2,
      Paint()
        ..isAntiAlias = true
        ..style = PaintingStyle.stroke
        ..strokeWidth = edgeWidth
        ..color = edge,
    );
  }

  @override
  bool shouldRepaint(_SwatchPainter old) =>
      !listEquals(old.swatches, swatches) ||
      old.edge != edge ||
      old.clockwise != clockwise;
}
