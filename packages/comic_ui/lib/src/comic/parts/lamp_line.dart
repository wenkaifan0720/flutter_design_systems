import 'package:flutter/painting.dart';

import '../theme.dart';

/// The line laid over the outer edge of a lamp's colour contour (a chosen day, a wheel's chosen row) in dark mode.
///
/// A lamp keeps its colour contour, which reads on its yellow. On the night page the colour is lost against the background, so a
/// hairline of the night line is laid over the contour's outer edge, and the lamp's edge reads on the page as well. By
/// day the colour reads on both, and nothing is laid.
BorderSide comicLampNightLine(ComicColors colors) =>
    colors.dark ? BorderSide(color: colors.nightLine) : BorderSide.none;
