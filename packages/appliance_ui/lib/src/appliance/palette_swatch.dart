/// A palette's swatch, for the choice that picks a palette.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'material.dart';
import 'theme.dart';

/// Appliance's [ApplianceThemeData.defaultPalette] or an app's own [RawNamedPalette]
/// as a settings choice draws it beside the palette's name: a finish sample,
/// the small moulded chip a maker shows a colourway on. The chip is the
/// palette's plastic (its last swatch), raised and lit from the top like
/// every Appliance part, and its signal (its first) is the highlighted lamp set in
/// it, as they show in light or dark mode.
///
/// Its parting line and the shade it casts are the theme's
/// ([ApplianceColors.seamShade], [ApplianceColors.shade]), so it keeps its
/// edge on every background it stands on (the housing, a faceplate, a latched
/// row), in light and dark mode, however close its plastic is to that background.
/// It takes the size of an icon where it stands (the ambient [IconTheme]; 24
/// when none is set), so it goes where a glyph goes: after an
/// `ApplianceRadioGroup` option's words (`secondaryOf`), an
/// `ApplianceMenuRow`'s `leading` or an `ApplianceSegment`'s `icon`. The
/// name beside it says which palette it is: the swatch itself is left out of
/// the semantics tree unless given a [semanticLabel].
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
  /// [palette]'s swatch, [size] across.
  const AppliancePaletteSwatch(
    this.palette, {
    super.key,
    this.size,
    this.brightness,
    this.semanticLabel,
  });

  /// The palette it shows: its first swatch (the signal) lights the lamp, its
  /// last (the plastic) is the chip.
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
    final theme = ApplianceTheme.of(context);
    final c = theme.colors;
    final side = size ?? IconTheme.of(context).size ?? 24;
    final swatches = palette.swatchesFor(brightness ?? theme.brightness);
    final face = SizedBox.square(
      dimension: side,
      child: CustomPaint(
        painter: _ChipPainter(
          plastic: swatches.last,
          seam: c.seamShade,
          highlight: c.highlight,
          // A raised part's shade, a little stronger by night, where the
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

/// The chip: its shade a pixel below, its plastic, the highlight along its
/// top edge and the parting line round it.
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
      ..clipRRect(chip)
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
