// What the law tests share: Lacquer's faces loaded, a widget's pixels
// read back, colours measured. Every test reads only what the app shows,
// so each runs on the round's head and on the commit before it alike.
// ignore_for_file: avoid_relative_lib_imports
import 'dart:convert';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lacquer_ui/lacquer_ui.dart';

/// Loads Lacquer's faces (and Lucide's) from the font manifest.
Future<void> loadLacquerFonts() async {
  final manifest = json.decode(
    await rootBundle.loadString('FontManifest.json'),
  ) as List<dynamic>;
  for (final entry in manifest.cast<Map<String, dynamic>>()) {
    final family = entry['family'] as String;
    final loader = FontLoader(
      family.startsWith('packages/') ? family : lacquerRegisteredFamily(family),
    );
    for (final font
        in (entry['fonts'] as List<dynamic>).cast<Map<String, dynamic>>()) {
      loader.addFont(rootBundle.load(font['asset'] as String));
    }
    await loader.load();
  }
}

/// Sets the window to [width] by [height] at 1x for the test.
void window(WidgetTester tester, double width, [double? height]) {
  tester.view.physicalSize = Size(width, height ?? (width < 600 ? 844 : 900));
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

/// A picture of the render tree, read back.
class Shot {
  Shot(this.width, this.height, this.bytes);

  final int width;
  final int height;
  final ByteData bytes;

  /// The colour at ([x], [y]).
  Color at(int x, int y) {
    final i = (y * width + x) * 4;
    return Color.fromARGB(
      bytes.getUint8(i + 3),
      bytes.getUint8(i),
      bytes.getUint8(i + 1),
      bytes.getUint8(i + 2),
    );
  }

  /// The colour at [p], rounded to a pixel and kept inside.
  Color atOffset(Offset p) =>
      at(p.dx.floor().clamp(0, width - 1), p.dy.floor().clamp(0, height - 1));
}

/// The whole view's pixels (the root's layer, at 1x).
Future<Shot> shoot(WidgetTester tester) async {
  final layer = tester.binding.renderViews.first.debugLayer! as OffsetLayer;
  final size = tester.view.physicalSize;
  final image = (await tester.runAsync(
    () => layer.toImage(Offset.zero & size),
  ))!;
  final bytes = (await tester.runAsync(
    () => image.toByteData(format: ui.ImageByteFormat.rawRgba),
  ))!;
  final shot = Shot(image.width, image.height, bytes);
  image.dispose();
  return shot;
}

/// The WCAG contrast between [a] and [b].
double contrast(Color a, Color b) {
  final x = a.computeLuminance(), y = b.computeLuminance();
  return (x > y ? x + 0.05 : y + 0.05) / (x > y ? y + 0.05 : x + 0.05);
}

List<double> _lab(Color c) {
  double lin(double v) =>
      v <= 0.03928 ? v / 12.92 : math.pow((v + 0.055) / 1.055, 2.4) as double;
  final r = lin(c.r), g = lin(c.g), b = lin(c.b);
  final x = (r * 0.4124 + g * 0.3576 + b * 0.1805) / 0.95047;
  final y = r * 0.2126 + g * 0.7152 + b * 0.0722;
  final z = (r * 0.0193 + g * 0.1192 + b * 0.9505) / 1.08883;
  double f(double t) =>
      t > 0.008856 ? math.pow(t, 1 / 3) as double : 7.787 * t + 16 / 116;
  return [116 * f(y) - 16, 500 * (f(x) - f(y)), 200 * (f(y) - f(z))];
}

/// How far apart [a] and [b] are to the eye (CIE76).
double deltaE(Color a, Color b) {
  final p = _lab(a), q = _lab(b);
  return math.sqrt(
    math.pow(p[0] - q[0], 2) +
        math.pow(p[1] - q[1], 2) +
        math.pow(p[2] - q[2], 2),
  );
}

/// [c]'s hue in degrees, its saturation and its lightness (HSL).
(double, double, double) hsl(Color c) {
  final h = HSLColor.fromColor(c);
  return (h.hue, h.saturation, h.lightness);
}

/// Whether [c] reads as red: hue within 20 degrees of red, saturated.
bool isRed(Color c) {
  final (h, s, _) = hsl(c);
  return (h >= 340 || h <= 20) && s >= 0.45;
}

/// Whether [c] reads as warm brass: an amber hue, some saturation.
bool isBrass(Color c) {
  final (h, s, _) = hsl(c);
  return h >= 28 && h <= 52 && s >= 0.3;
}

/// The rect of [finder]'s first match.
Rect rectOf(WidgetTester tester, Finder finder) => tester.getRect(finder.first);

/// Every paragraph under [finder].
List<RenderParagraph> paragraphsIn(WidgetTester tester, Finder finder) => tester
    .renderObjectList<RenderParagraph>(
      find.descendant(of: finder, matching: find.byType(RichText)),
    )
    .toList();

/// Presses Tab [n] times, a frame after each.
Future<void> tab(WidgetTester tester, [int n = 1]) async {
  for (var i = 0; i < n; i++) {
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
  }
}

/// Lets springs settle (they never quite stop, so a fixed run of frames).
Future<void> settle(WidgetTester tester, [int frames = 60]) async {
  for (var i = 0; i < frames; i++) {
    await tester.pump(const Duration(milliseconds: 16));
  }
}

/// [child] on [theme]'s ground in a bare app: keys traverse, words are
/// localised, the direction is [direction].
Widget host(
  LacquerThemeData theme,
  Widget child, {
  TextDirection direction = TextDirection.ltr,
}) => WidgetsApp(
  color: theme.colors.ground,
  debugShowCheckedModeBanner: false,
  localizationsDelegates: const [
    RawWidgetsLocalizations.delegate,
    DefaultWidgetsLocalizations.delegate,
  ],
  supportedLocales: RawWidgetsLocalizations.supportedLocales,
  builder: (context, _) => Directionality(
    textDirection: direction,
    child: LacquerTheme(
      data: theme,
      // A scope that takes focus, as a route's does, so Tab has somewhere
      // to start.
      child: FocusScope(
        autofocus: true,
        child: ColoredBox(color: theme.colors.ground, child: child),
      ),
    ),
  ),
);

/// Each lacquer by night and by day.
Iterable<(String, Brightness)> get everyLacquer sync* {
  for (final p in LacquerThemeData.presets) {
    for (final b in Brightness.values) {
      yield (p, b);
    }
  }
}

/// The pixels that differ between [a] and [b] inside [area] (all of it when
/// null), as offsets.
List<(int, int)> changed(Shot a, Shot b, [Rect? area]) {
  final r =
      area ?? Rect.fromLTWH(0, 0, a.width.toDouble(), a.height.toDouble());
  final out = <(int, int)>[];
  for (
    var y = math.max(0, r.top.floor());
    y < math.min(a.height, r.bottom.ceil());
    y++
  ) {
    for (
      var x = math.max(0, r.left.floor());
      x < math.min(a.width, r.right.ceil());
      x++
    ) {
      if (a.at(x, y) != b.at(x, y)) out.add((x, y));
    }
  }
  return out;
}

/// The drawn face of the first tap target under [control] (its whole box
/// when it has none), in the view.
Rect? faceOf(WidgetTester tester, Finder control) {
  final pads = find.descendant(
    of: control,
    matching: find.byType(TapTargetPadding),
  );
  if (pads.evaluate().isEmpty) return null;
  final box = tester.renderObject<RenderBox>(pads.first);
  return RenderTapTargetPadding.faceRectOf(box)
      .shift(box.localToGlobal(Offset.zero));
}

/// The mean colour of [area] in [shot].
Color meanIn(Shot shot, Rect area) {
  var r = 0.0, g = 0.0, b = 0.0, n = 0;
  for (var y = area.top.floor(); y < area.bottom.ceil(); y++) {
    for (var x = area.left.floor(); x < area.right.ceil(); x++) {
      final c = shot.at(x, y);
      r += c.r;
      g += c.g;
      b += c.b;
      n++;
    }
  }
  return Color.from(alpha: 1, red: r / n, green: g / n, blue: b / n);
}

/// How many pixels of [area] are within [tolerance] of [colour].
int countNear(Shot shot, Rect area, Color colour, [double tolerance = 8]) {
  var n = 0;
  for (
    var y = math.max(0, area.top.floor());
    y < math.min(shot.height, area.bottom.ceil());
    y++
  ) {
    for (
      var x = math.max(0, area.left.floor());
      x < math.min(shot.width, area.right.ceil());
      x++
    ) {
      if (deltaE(shot.at(x, y), colour) < tolerance) n++;
    }
  }
  return n;
}

/// The paragraph that draws [words] (a Text with a semantics label puts a
/// semantics box above it).
RenderParagraph paragraphOf(WidgetTester tester, Finder words) =>
    tester.renderObject<RenderParagraph>(
      find
          .descendant(
            of: words,
            matching: find.byType(RichText),
            matchRoot: true,
          )
          .first,
    );
