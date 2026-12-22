import 'package:flutter/widgets.dart';

/// The room a phone keeps between the sides of its screen and the cards, bar buttons and large titles on it: 16 points on a screen under 414
/// points wide, as an iPhone 17's of 402, and 20 from there on, as an iPhone Air's of 420 and an iPhone 17 Pro Max's of 440.
double sideMargin(BuildContext context) =>
    (MediaQuery.maybeSizeOf(context)?.width ?? 440) < 414 ? 16 : 20;
