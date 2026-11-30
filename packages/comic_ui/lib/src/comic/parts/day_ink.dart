import 'package:flutter/painting.dart';

import '../theme.dart';

/// The share of the words' ink a day the calendar doesn't offer is printed with: a tint, as a printer screens a plate
/// back. Over the screen every disabled day takes, it lands near 35%: as far from the days that can be chosen as
/// Material's disabled day (its ink at 38%), or farther. Printed in the second ink and screened, it stood near them.
const double comicUnofferedDayTint = .4;

/// The ink of a day the calendar doesn't offer ([comicUnofferedDayTint]): the words' ink as a tint over whatever the
/// day stands on, so it keeps its distance from the chosen days on any ground, by day and by night.
Color comicUnofferedDayInk(ComicColors colors) =>
    colors.text.withValues(alpha: comicUnofferedDayTint);
