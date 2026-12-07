/// The text colours of a chart's series, for a chart built from Carbon's parts.
library;

import 'package:flutter/widgets.dart';

import '../theme.dart';

// Carbon's 14-colour categorical palette (carbondesignsystem.com, Data
// visualization > Color palettes), by day (White, Gray 10) and by night
// (Gray 90, Gray 100), each colour from `@carbon/colors`.
const _day = [
  Color(0xFF6929C4), // purple 70
  Color(0xFF1192E8), // cyan 50
  Color(0xFF005D5D), // teal 70
  Color(0xFF9F1853), // magenta 70
  Color(0xFFFA4D56), // red 50
  Color(0xFF520408), // red 90
  Color(0xFF198038), // green 60
  Color(0xFF002D9C), // blue 80
  Color(0xFFEE5396), // magenta 50
  Color(0xFFB28600), // yellow 50
  Color(0xFF009D9A), // teal 50
  Color(0xFF012749), // cyan 90
  Color(0xFF8A3800), // orange 70
  Color(0xFFA56EFF), // purple 50
];
const _night = [
  Color(0xFF8A3FFC), // purple 60
  Color(0xFF33B1FF), // cyan 40
  Color(0xFF007D79), // teal 60
  Color(0xFFFF7EB6), // magenta 40
  Color(0xFFFA4D56), // red 50
  Color(0xFFFFF1F1), // red 10
  Color(0xFF6FDC8C), // green 30
  Color(0xFF4589FF), // blue 50
  Color(0xFFD02670), // magenta 60
  Color(0xFFD2A106), // yellow 40
  Color(0xFF08BDBA), // teal 40
  Color(0xFFBAE6FF), // cyan 20
  Color(0xFFBA4E00), // orange 60
  Color(0xFFD4BBFF), // purple 30
];

/// The text colour of series [index]: Carbon's categorical palette in order, its
/// day colours on a light theme and its night colours on a dark one.
Color carbonSeriesColor(CarbonColors c, int index) {
  final tones = c.brightness == Brightness.light ? _day : _night;
  return tones[index % tones.length];
}
