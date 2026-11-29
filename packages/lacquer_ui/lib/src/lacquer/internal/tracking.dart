// A part's tracking: none right to left, where Arabic's letters join.
import 'package:flutter/widgets.dart';

/// [spacing] left to right; none right to left, where a script's letters
/// (Arabic's) join and tracking would pull them apart.
double lacquerTracking(BuildContext context, double spacing) =>
    Directionality.maybeOf(context) == TextDirection.rtl ? 0 : spacing;
