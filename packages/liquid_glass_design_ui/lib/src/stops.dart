import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';

/// How many stops a gradient has in a browser, at least.
const gradientStops = 13;

/// [colors] at [stops], or evenly, with more between them, each on the line between its neighbours: the same picture.
///
/// A browser compiles a program for each of a few lengths of a gradient (two stops, three, up to nine, up to seventeen), and does it as somebody
/// first meets one. With thirteen, as the light of a touch has, all take the same. Elsewhere they stay as they are, as fewer are less work.
({List<Color> colors, List<double>? stops}) spreadStops(
  List<Color> colors, [
  List<double>? stops,
]) => kIsWeb ? moreStops(colors, stops) : (colors: colors, stops: stops);

/// A [LinearGradient] with [spreadStops].
LinearGradient spreadGradient({
  required List<Color> colors,
  List<double>? stops,
  AlignmentGeometry begin = Alignment.centerLeft,
  AlignmentGeometry end = Alignment.centerRight,
}) {
  final spread = spreadStops(colors, stops);
  return LinearGradient(
    begin: begin,
    end: end,
    colors: spread.colors,
    stops: spread.stops,
  );
}

/// As [spreadStops], in every build.
@visibleForTesting
({List<Color> colors, List<double> stops}) moreStops(
  List<Color> colors, [
  List<double>? stops,
]) {
  final to = [...colors],
      at =
          stops?.toList() ??
          [for (var i = 0; i < colors.length; i++) i / (colors.length - 1)];
  while (to.length < gradientStops) {
    var widest = 0;
    for (var i = 1; i < at.length - 1; i++) {
      if (at[i + 1] - at[i] > at[widest + 1] - at[widest]) widest = i;
    }
    at.insert(widest + 1, (at[widest] + at[widest + 1]) / 2);
    to.insert(widest + 1, Color.lerp(to[widest], to[widest + 1], .5)!);
  }
  return (colors: to, stops: at);
}
