/// Fluent 2's selected list item, as its mail and chat lists draw the item in
/// hand: under the row the subtle brand fill (`brandBackground2`, its hover
/// and pressed steps), at its leading edge the selection indicator (a 3 × 16
/// pill of `compoundBrandStroke`, the tab's and the nav item's), and the
/// check in the brand. The pointer over another row only steps the neutral
/// fill and the keyboard's focus is a ring round the whole row: neither
/// wears the brand fill or the pill, so neither reads as a second choice.
///
/// The look's own open lists on the web (a select's, a combobox's, a menu
/// with a choice) mark the chosen option as Fluent React's Option does, with
/// its check alone; Windows' lists wear this fill and pill. An app's own
/// list of items in hand can draw it with these.
library;

import 'package:flutter/widgets.dart';

import '../colors.dart';
import '../components/pressable/pressable.dart';

/// The fill under a list row in [press]: the brand's subtle fill while it is
/// [chosen], else the neutral fill under the pointer and the press
/// ([resting] at rest).
Color fluent2RowFill(
  Fluent2Colors c,
  Fluent2Press press, {
  required bool chosen,
  required Color resting,
}) => chosen && press != Fluent2Press.disabled
    ? press.pick(
        c.brandBackground2,
        c.brandBackground2Hover,
        c.brandBackground2Pressed,
        c.brandBackground2,
      )
    : press.pick(
        resting,
        c.neutralBackground1Hover,
        c.neutralBackground1Pressed,
        resting,
      );

/// The text colour of a chosen row's check in [press]: the brand's, out of use the
/// disabled text colour.
Color fluent2ChosenColor(Fluent2Colors c, Fluent2Press press) =>
    press == Fluent2Press.disabled
    ? c.neutralForegroundDisabled
    : c.compoundBrandForeground1;

/// The same as [fluent2ChosenColor].
@Deprecated(
  'Use fluent2ChosenColor. This was deprecated in fluent2_design_ui 4.1.0.',
)
Color fluent2ChosenInk(Fluent2Colors c, Fluent2Press press) =>
    fluent2ChosenColor(c, press);

/// [row] with the selection indicator at its leading edge while [chosen],
/// in [color] when given (Windows' accent), else the brand's stroke and out of
/// use the disabled text colour.
Widget fluent2ChosenRow({
  required Widget row,
  required bool chosen,
  required Fluent2Colors colors,
  required Fluent2Press press,
  Color? color,
  @Deprecated('Use color. This was deprecated in fluent2_design_ui 4.1.0.')
  Color? ink,
}) {
  color ??= ink;
  if (!chosen) return row;
  return Stack(
    children: [
      row,
      PositionedDirectional(
        start: 0,
        top: 0,
        bottom: 0,
        child: Center(
          child: Container(
            width: 3,
            height: 16,
            decoration: BoxDecoration(
              color:
                  color ??
                  (press == Fluent2Press.disabled
                      ? colors.neutralForegroundDisabled
                      : colors.compoundBrandStroke),
              borderRadius: BorderRadius.circular(1.5),
            ),
          ),
        ),
      ),
    ],
  );
}
