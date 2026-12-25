import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../internal/pixel_snap.dart';
import '../theme.dart';

/// DM Sans' capitals over its em (its OS/2 `sCapHeight` over `unitsPerEm`):
/// the surface every control's label is set in.
const double frostedSansCap = .700;

/// Bricolage Grotesque's: the display style of the titles.
const double frostedDisplayCap = .660;

/// [label], one line of words on a surface, drawn with its capitals on its
/// box's middle (ui_core's RawCapCenter), by the cap height of the surface
/// its style names: the theme's typefaces ([FrostedThemeData.typeface],
/// [FrostedThemeData.displayTypeface]) give theirs through the
/// RawTypefaceScope the theme sets, an app's own scope below wins, and a
/// typeface neither names takes DM Sans' measure. A line box centred on a typeface
/// leaves the capitals up to three device pixels off its middle; the box
/// still centres as before. Plumbing of the components: an icon is never
/// wrapped, nor page code.
Widget frostedCapCentred(Text label) =>
    RawCapCenter(capHeightFactor: frostedSansCap, child: label);

/// [label] cap-centred as [frostedCapCentred], its text painted on the
/// device-pixel grid (`FrostedPixelSnap`): the 12 px words of a filter chip
/// or a segment, so their stems keep pixels of full text colour where a screen does
/// not darken stems.
Widget frostedCapCentredSnapped(Text label) => RawCapCenter(
  capHeightFactor: frostedSansCap,
  child: FrostedPixelSnap(child: RawWholeLetters(child: label)),
);

/// [field], a one-line field with no decoration of its own, its typed
/// text and its hint drawn with their capitals on its box's middle, by the
/// cap height of the surface [style] names (as [frostedCapCentred] finds it);
/// the caret, the selection and taps
/// move with them. A field beside a button then holds their capitals on one
/// line. A field of more than one line is returned as it is.
Widget frostedCapCentredEntry(
  TextStyle style,
  Widget field, {
  bool one = true,
}) => one ? RawCapCenter(capHeightFactor: frostedSansCap, child: field) : field;

/// [height] grown by the line its text in [style] gain as the reader's text
/// grows: the same at 1x, and at 200% a pill, a plate or a keycap is as much
/// taller as its line is, so the text never fill it to the rim or lose their
/// foot. Plumbing of the components.
double frostedGrownHeight(
  BuildContext context,
  double height,
  TextStyle style,
) {
  final size = style.fontSize ?? 14;
  final scaled = MediaQuery.textScalerOf(context).scale(size);
  if (scaled <= size) return height;
  return height + (scaled - size) * (style.height ?? 1.25);
}

/// How tall a field of one line stands at the theme's density: a control's
/// height, taller by what its words' line gains as the reader's text grows.
double frostedFieldHeight(BuildContext context) {
  final t = context.frostedTheme;
  return frostedGrownHeight(
    context,
    t.controlHeights.atDensity(t.density).medium,
    t.textTheme.bodyLarge.line(19.2),
  );
}
