import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../../theme.dart';

/// One of an app's palettes ([LedgerThemeData.defaultPalette], Ledger's own,
/// or a [RawNamedPalette] of the app's) as a palette choice draws it beside
/// the palette's name: a slip of the
/// palette's paper with its seal pressed in the middle, as they show in light mode
/// or by lamplight.
///
/// The slip is ruled round in the secondary text colour
/// ([LedgerThemeData.textSecondary]), 3:1 or more against every paper a
/// choice stands on (the page, the raised paper, a chosen or a hovered row,
/// the side bar) in every palette, in light and dark mode, so it keeps its
/// edge whatever its own paper, the page's own palette included. [size] is
/// its height, 20 by default (the line of a [LedgerRadio]'s text), the slip
/// 1.4 times as wide; it goes where a choice's mark goes: a [LedgerRadio]'s
/// `leading`, a [LedgerRow]'s. The text beside it name the palette: the
/// swatch is left out of the semantics tree unless given a [semanticLabel].
///
/// ```dart
/// RadioGroup<String>(
///   groupValue: paletteId,
///   onChanged: (id) => savePalette(id!),
///   child: Column(
///     children: [
///       for (final palette in palettes)
///         LedgerRadio<String>(
///           value: palette.id,
///           label: Text(palette.label),
///           leading: LedgerPaletteSwatch(palette),
///         ),
///     ],
///   ),
/// )
/// ```
class LedgerPaletteSwatch extends StatelessWidget {
  /// [palette]'s slip, [size] tall.
  const LedgerPaletteSwatch(
    this.palette, {
    this.size = 20,
    this.brightness,
    this.semanticLabel,
    super.key,
  });

  /// The palette it shows: its first swatch is the seal, its second (when it
  /// has one) the paper; with one, the slip is the theme's paper.
  final RawNamedPalette palette;

  /// Its height; the slip is 1.4 times as wide.
  final double size;

  /// Whether it shows the palette in light mode or by lamplight; null follows the
  /// theme in scope.
  final Brightness? brightness;

  /// What a screen reader says for it alone; null leaves it out, for the
  /// text beside it name the palette.
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final t = context.ledgerTheme;
    final swatches = palette.swatchesFor(brightness ?? t.brightness);
    final face = CustomPaint(
      size: Size(size * _ratio, size),
      painter: _SlipPainter(
        seal: swatches.first,
        paper: swatches.length > 1 ? swatches[1] : t.background,
        rule: t.textSecondary,
        corner: t.shapeScheme.corners.small,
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
      ..add(DoubleProperty('size', size, defaultValue: 20))
      ..add(
        EnumProperty<Brightness>('brightness', brightness, defaultValue: null),
      )
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null));
  }

  static const double _ratio = 1.4;
}

/// The slip: its paper ruled round, the seal's disc in a fine ring of its text colour
/// at the middle.
class _SlipPainter extends CustomPainter {
  const _SlipPainter({
    required this.seal,
    required this.paper,
    required this.rule,
    required this.corner,
  });

  final Color seal;
  final Color paper;
  final Color rule;
  final double corner;

  @override
  void paint(Canvas canvas, Size size) {
    final box = Offset.zero & size;
    final slip = RRect.fromRectAndRadius(
      box.deflate(_rule / 2),
      Radius.circular(corner),
    );
    canvas.drawRRect(slip, Paint()..color = paper);
    canvas.drawRRect(
      slip,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = _rule
        ..color = rule,
    );
    // The seal: a disc 0.5 of the slip's height across, in a ring of its ink
    // 0.72 across, as the seal's own fine ring stands round its wash.
    final centre = box.center;
    final h = size.height;
    canvas.drawCircle(centre, h * .25, Paint()..color = seal);
    canvas.drawCircle(
      centre,
      h * .36,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = _rule
        ..color = seal,
    );
  }

  @override
  bool shouldRepaint(_SlipPainter old) =>
      old.seal != seal ||
      old.paper != paper ||
      old.rule != rule ||
      old.corner != corner;

  static const double _rule = 1;
}
