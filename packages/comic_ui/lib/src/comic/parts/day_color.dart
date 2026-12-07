import 'package:flutter/painting.dart';

import '../theme.dart';

/// The share of the text's colour a day the calendar doesn't offer is printed with: a tint, as a printer screens a plate
/// back. Over the screen every disabled day takes, it lands near 35%: as far from the days that can be chosen as
/// Material's disabled day (its colour at 38%), or farther. Printed in the second colour and screened, it stood near them.
const double comicUnofferedDayTint = .4;

/// The colour of a day the calendar doesn't offer ([comicUnofferedDayTint]): the text's colour as a tint over whatever the
/// day stands on, so it keeps its distance from the chosen days on any background, in light and dark mode.
Color comicUnofferedDayColor(ComicColors colors) =>
    colors.text.withValues(alpha: comicUnofferedDayTint);
