/// [AppliancePaletteSwatch], a small picture of a palette.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'material.dart';
import 'theme.dart';

/// A small picture of a palette, to choose one in the settings: a piece of
/// plastic in its second colour, with a light in its first. A palette of one
/// colour shows it on Appliance's own plastic, as a theme made from it.
///
/// It is as large as an icon, so it can stand after the label in an
/// `ApplianceRadioGroup` (`secondaryOf`), before that of an `ApplianceMenuRow`
/// or in an `ApplianceSegment`. A screen reader skips it, unless it has a
/// [semanticLabel].
///
/// ```dart
/// ApplianceRadioGroup<RawNamedPalette>(
///   options: const [
///     ApplianceThemeData.defaultPalette,
///     RawNamedPalette(
///       id: 'sea',
///       label: 'Sea',
///       swatches: [Color(0xFF1F6FA8), Color(0xFFE3EEF6)],
///       darkSwatches: [Color(0xFF5AA7E0), Color(0xFF14212B)],
///     ),
///   ],
///   value: palette,
///   labelOf: (palette) => palette.label,
///   secondaryOf: AppliancePaletteSwatch.new,
///   onChanged: (value) => setState(() => palette = value),
/// )
/// ```
class AppliancePaletteSwatch extends StatelessWidget {
  /// A picture of [palette].
  const AppliancePaletteSwatch(
    this.palette, {
    super.key,
    this.size,
    this.brightness,
    this.semanticLabel,
  });

  /// The palette: its first colour is the accent colour, and its second one the
  /// plastic, as in [ApplianceThemeData.fromPalette].
  final RawNamedPalette palette;

  /// The width and height; null uses the size of icons there, or 24.
  final double? size;

  /// Whether it shows the colours of light or dark mode; null follows the
  /// theme.
  final Brightness? brightness;

  /// The name for a screen reader; null when a label beside it says it.
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final theme = ApplianceTheme.of(context);
    final c = theme.colors;
    final side = size ?? IconTheme.of(context).size ?? 24;
    final shown = brightness ?? theme.brightness;
    final swatches = palette.swatchesFor(shown);
    final own = shown == Brightness.dark
        ? ApplianceColors.dark
        : ApplianceColors.light;
    final face = SizedBox.square(
      dimension: side,
      child: CustomPaint(
        painter: _ChipPainter(
          plastic: swatches.length > 1 ? swatches[1] : own.housingTop,
          seam: c.seamShade,
          highlight: c.highlight,
          // A raised part's shade, a little stronger in dark mode, where the
          // housing is dark.
          shade: c.shade.withValues(
            alpha: c.brightness == Brightness.dark ? 0.55 : 0.22,
          ),
          radius: math.min(theme.radiusSmallKey, side / 4),
        ),
        child: Center(
          // A pill or a bar keeps within the chip.
          child: ApplianceLamp(
            lit: true,
            color: swatches.first,
            size: applianceLampFit(
              theme.lamp.form,
              (side * 0.42).roundToDouble(),
              side - 2 * ApplianceSpacing.tight,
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
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null));
  }
}

/// Draws the piece of plastic.
class _ChipPainter extends CustomPainter {
  const _ChipPainter({
    required this.plastic,
    required this.seam,
    required this.highlight,
    required this.shade,
    required this.radius,
  });

  final Color plastic;
  final Color seam;
  final Color highlight;
  final Color shade;
  final double radius;

  @override
  void paint(Canvas canvas, Size size) {
    // Inset a pixel at the foot for the shade, so it stays inside the box.
    final body = Rect.fromLTWH(0.5, 0.5, size.width - 1, size.height - 1.5);
    final chip = RRect.fromRectAndRadius(body, Radius.circular(radius));
    canvas
      ..drawRRect(chip.shift(const Offset(0, 1)), Paint()..color = shade)
      ..drawRRect(chip, Paint()..color = plastic)
      ..save()
      ..clipRRect(RawClipRRect.outlineOf(chip))
      ..drawLine(
        Offset(body.left, body.top + 1),
        Offset(body.right, body.top + 1),
        Paint()
          ..color = highlight
          ..strokeWidth = 1,
      )
      ..restore()
      ..drawRRect(
        chip,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1
          ..color = seam,
      );
  }

  @override
  bool shouldRepaint(_ChipPainter old) =>
      old.plastic != plastic ||
      old.seam != seam ||
      old.highlight != highlight ||
      old.shade != shade ||
      old.radius != radius;
}
