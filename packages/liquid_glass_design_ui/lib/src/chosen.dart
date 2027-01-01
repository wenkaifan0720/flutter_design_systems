import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart' show RawPalette;

import 'dim.dart' show greyed;
import 'glass.dart' show accentUnderWhite, pageAccent;
import 'sizes.dart';
import 'tone.dart' show GlassStep;
import 'tones.dart';

/// What lies under a button that is on, and what is on it; [lit] where the glass shines through (see [ChosenDisc]).
typedef ChosenMark = ({Color fill, Color ink, bool lit});

/// What a button on glass lies on when it is on, and what is on it: white on the accent; in the dark on an iPhone and an iPad, whose accent is
/// lighter then, the glass's own dark where that reads better, as Apple's icons are there. In a colour of its [own] the one of the two that
/// reads better. Off, a grey of the [plain] ink with a pale sign.
ChosenMark chosenMark(
  BuildContext context, {
  required Color plain,
  required double night,
  required double strong,
  required bool off,
  Color? own,
}) {
  const white = Color(0xFFFFFFFF), dark = Color(0xFF202020);
  final desk = GlassSizes.isDesktopOf(context);
  if (off) {
    final grey = desk ? .19 + (.135 - .19) * night : .31 + (.23 - .31) * night;
    return (
      fill: plain.withValues(alpha: grey),
      ink: white.withValues(alpha: .56),
      lit: false,
    );
  }
  if (own == null && desk) {
    return (
      fill: accentUnderWhite(context, night, strong),
      ink: white,
      lit: false,
    );
  }
  final fill = own ?? pageAccent(context).tones.at(night, strong);
  return (
    fill: own ?? greyed(context, fill),
    // Told from the accent itself, so that it stays as it is while an alert over the page greys it.
    ink:
        (own != null || night > .5) &&
            RawPalette.contrastRatio(dark, fill) >
                RawPalette.contrastRatio(white, fill)
        ? dark
        : white,
    lit: !desk,
  );
}

/// What a button that is on lies on, [there] of it: its place grown by [grow], in [color]. With a [night] from 0 to 1 the glass shines through
/// it, as through Apple's: in the light it is the colour itself over a white page and darker with the glass over a darker one, in the dark the
/// glass's light is added to it.
class ChosenDisc extends GlassStep {
  /// Paints it.
  const ChosenDisc(this.grow, this.color, this.night, this.there);

  /// How far it goes past the button's place.
  final EdgeInsets grow;

  /// Its colour.
  final Color color;

  /// From light (0) to dark mode (1) where the glass shines through it; else null.
  final double? night;

  /// How much of it there is.
  final double there;

  @override
  void paint(Canvas canvas, Size size) {
    final much = there * color.a, night = this.night;
    if (much <= 0) return;
    final path = ButtonCell.of(Offset.zero & size, grow);
    if (night == null) {
      return canvas.drawPath(
        path,
        Paint()..color = color.withValues(alpha: much),
      );
    }
    // The paler and the lighter the colour, the less of the glass it takes in the dark.
    final of =
        (1.06 -
                .344 *
                    (color.r * color.r + color.g * color.g + color.b * color.b))
            .clamp(0.0, 1.0);
    // Each channel is a share of the glass's, and a constant.
    ({double glass, double own}) law(double c) {
      final day = math.min(.4, c);
      return (
        glass: 1 - much + much * (day + (of - day) * night),
        own: much * (c - day * (1 - night)),
      );
    }

    final r = law(color.r), g = law(color.g), b = law(color.b);
    canvas
      ..drawPath(
        path,
        Paint()
          ..blendMode = BlendMode.modulate
          ..color = Color.from(
            alpha: 1,
            red: r.glass,
            green: g.glass,
            blue: b.glass,
          ),
      )
      ..drawPath(
        path,
        Paint()
          ..blendMode = BlendMode.plus
          ..color = Color.from(alpha: 1, red: r.own, green: g.own, blue: b.own),
      );
  }

  @override
  ChosenDisc at(double strength) =>
      ChosenDisc(grow, color, night, there * strength);

  @override
  bool shouldRepaint(ChosenDisc old) =>
      old.grow != grow ||
      old.color != color ||
      old.night != night ||
      old.there != there;
}

/// A capsule on a button's own place, grown by [grow]: by the glass's edge, it is the button's share of its group's glass.
class ButtonCell extends ShapeBorder {
  /// Creates it.
  const ButtonCell(this.grow);

  /// How far it goes past the button's place.
  final EdgeInsets grow;

  /// Its outline round [place].
  static Path of(Rect place, EdgeInsets grow) {
    final cell = grow.inflateRect(place);
    return Path()..addRRect(
      RRect.fromRectAndRadius(cell, Radius.circular(cell.shortestSide / 2)),
    );
  }

  @override
  EdgeInsetsGeometry get dimensions => EdgeInsets.zero;

  @override
  Path getInnerPath(Rect rect, {TextDirection? textDirection}) =>
      of(rect, grow);

  @override
  Path getOuterPath(Rect rect, {TextDirection? textDirection}) =>
      of(rect, grow);

  @override
  void paint(Canvas canvas, Rect rect, {TextDirection? textDirection}) {}

  @override
  ShapeBorder scale(double t) => ButtonCell(grow * t);

  @override
  bool operator ==(Object other) => other is ButtonCell && other.grow == grow;

  @override
  int get hashCode => grow.hashCode;
}
