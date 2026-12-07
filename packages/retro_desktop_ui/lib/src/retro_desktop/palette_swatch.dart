/// [RetroDesktopPaletteSwatch]: a palette, drawn small beside its name.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart' show RawNamedPalette;

import 'parts/layout.dart' show retroDesktopOwnSize;
import 'theme.dart';

/// [RetroDesktopThemeData.defaultPalette] or an app's own [RawNamedPalette], as a settings choice draws it beside the
/// palette's name: a little desk in the palette's colours, as it shows in light or dark mode. The desk fills it, a
/// platinum window stands on it toward the trailing corner, its title bar in the highlight, all on whole pixels in
/// the look's 1-pixel outline. A palette's swatches are read as [RetroDesktopThemeData.defaultPalette]'s are: the desk,
/// the highlight, the platinum (a palette with fewer gives the desk for the highlight and the theme's platinum for
/// the window).
///
/// It takes the size of an icon where it stands (the ambient [IconTheme], 16 when none is set), so it goes where an
/// icon goes: a radio option's `leadingOf`, a menu row's or a list row's `leading`. The name beside it says which
/// palette it is: the swatch itself is left out of the semantics tree unless given a [semanticLabel].
///
/// ```dart
/// RetroDesktopPaletteSwatch(RetroDesktopThemeData.defaultPalette)
/// ```
class RetroDesktopPaletteSwatch extends StatelessWidget {
  /// [palette]'s swatch, [size] across.
  const RetroDesktopPaletteSwatch(
    this.palette, {
    super.key,
    this.size,
    this.brightness,
    this.semanticLabel,
  });

  /// The palette it shows.
  final RawNamedPalette palette;

  /// Its width and height; null takes the ambient [IconTheme]'s size, 16 when none is set.
  final double? size;

  /// Whether it shows the palette in light or dark mode; null follows the theme in scope.
  final Brightness? brightness;

  /// What a screen reader says for it alone; null leaves it out, for the name beside it says it.
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final colors = RetroDesktopTheme.of(context).colors;
    final side = (size ?? IconTheme.of(context).size ?? 16).roundToDouble();
    final swatches = palette.swatchesFor(brightness ?? colors.brightness);
    final desk = swatches.isEmpty ? colors.desktop : swatches.first;
    // An icon's square, standing on the middle of the room it is handed, as an icon's glyph does.
    final drawn = retroDesktopOwnSize(
      width: side,
      height: side,
      alignment: Alignment.center,
      child: CustomPaint(
        painter: _SwatchPainter(
          desk: desk,
          highlight: swatches.length > 1 ? swatches[1] : desk,
          platinum: swatches.length > 2 ? swatches[2] : colors.platinum,
          outline: colors.outline,
          rtl: Directionality.maybeOf(context) == TextDirection.rtl,
        ),
      ),
    );
    final label = semanticLabel;
    return label == null
        ? ExcludeSemantics(child: drawn)
        : Semantics(
            label: label,
            image: true,
            child: ExcludeSemantics(child: drawn),
          );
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

class _SwatchPainter extends CustomPainter {
  const _SwatchPainter({
    required this.desk,
    required this.highlight,
    required this.platinum,
    required this.outline,
    required this.rtl,
  });

  final Color desk, highlight, platinum, outline;
  final bool rtl;

  @override
  void paint(Canvas canvas, Size size) {
    final side = size.shortestSide;
    void fill(Rect r, Color c) => canvas.drawRect(r, Paint()..color = c);
    // The desk in the look's outline.
    fill(Offset.zero & Size.square(side), outline);
    fill(Rect.fromLTWH(1, 1, side - 2, side - 2), desk);
    // A window on the desk toward the trailing corner: its outline, its platinum, its title bar in the highlight.
    final inset = (side * .3).roundToDouble();
    final width = side - inset - 2;
    final left = rtl ? 2.0 : inset;
    final window = Rect.fromLTWH(left, inset, width, side - inset - 2);
    fill(window, outline);
    final face = window.deflate(1);
    fill(face, platinum);
    final bar = math.max(1.0, (face.height * .3).roundToDouble());
    fill(Rect.fromLTWH(face.left, face.top, face.width, bar), highlight);
  }

  @override
  bool shouldRepaint(_SwatchPainter old) =>
      desk != old.desk ||
      highlight != old.highlight ||
      platinum != old.platinum ||
      outline != old.outline ||
      rtl != old.rtl;
}
