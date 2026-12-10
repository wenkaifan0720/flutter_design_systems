// What a part paints, and how far a state moves it from rest, measured as the
// state audit measured it: the share of pixels whose strongest channel moved
// more than 24 levels (strong) or more than 8 (any), and the largest move.
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

/// How far a state stands from rest: [strong] the percentage of pixels whose
/// strongest channel moved more than 24 levels, [any] more than 8, [most] the
/// largest move of any channel.
typedef PaintedChange = ({double strong, double any, int most});

/// The pixels of the repaint boundary [frame] finds, as RGBA.
Future<Uint8List> paintedPixels(WidgetTester tester, Finder frame) async {
  final boundary = tester.renderObject<RenderRepaintBoundary>(frame);
  return (await tester.runAsync(() async {
    final image = await boundary.toImage();
    final data = await image.toByteData(format: ui.ImageByteFormat.rawRgba);
    image.dispose();
    return data!.buffer.asUint8List();
  }))!;
}

/// How far [now] stands from [rest].
PaintedChange paintedChange(Uint8List rest, Uint8List now) {
  expect(now.length, rest.length, reason: 'the part changed size');
  var strong = 0;
  var any = 0;
  var most = 0;
  for (var i = 0; i < rest.length; i += 4) {
    var move = 0;
    for (var k = 0; k < 3; k++) {
      final d = (rest[i + k] - now[i + k]).abs();
      if (d > move) move = d;
    }
    if (move > 24) strong++;
    if (move > 8) any++;
    if (move > most) most = move;
  }
  final pixels = rest.length / 4;
  return (strong: 100 * strong / pixels, any: 100 * any / pixels, most: most);
}

/// Whether a change reads at a glance: a strong move over 2% of the part, or
/// a sharp one (90 levels) over 0.3% of it.
bool paintedReads(PaintedChange change) =>
    change.strong >= 2 || (change.most >= 90 && change.strong >= 0.3);

/// Whether a change shows: it reads at a glance, or it is a quiet move (10
/// levels or more) over 15% of the part, as a whole surface's tint is.
bool paintedShows(PaintedChange change) =>
    paintedReads(change) || (change.any >= 15 && change.most >= 10);

/// A matcher for [paintedChange]: the state reads at a glance.
final Matcher readsAtAGlance = predicate<PaintedChange>(
  paintedReads,
  'reads at a glance (2% of the part moved 25 levels, or 0.3% moved 90)',
);

/// A matcher for [paintedChange]: the state shows.
final Matcher showsOnThePart = predicate<PaintedChange>(
  paintedShows,
  'shows (reads at a glance, or 15% of the part moved 10 levels)',
);

/// The relative luminance of [r], [g], [b] (0-255), as WCAG measures it.
double paintedLuminance(int r, int g, int b) {
  double lin(int v) {
    final c = v / 255;
    return c <= 0.03928
        ? c / 12.92
        : math.pow((c + 0.055) / 1.055, 2.4) as double;
  }

  return 0.2126 * lin(r) + 0.7152 * lin(g) + 0.0722 * lin(b);
}

/// The contrast ratio of two luminances.
double paintedRatio(double a, double b) =>
    (math.max(a, b) + 0.05) / (math.min(a, b) + 0.05);

/// The share (percent) of [pixels] (RGBA) that stand at least [ratio] from
/// [ground]: a part's outline over its ground reads where this is above the
/// outline's own share of the frame (about 1% for a 1 px edge).
double paintedShareAt(Uint8List pixels, Color ground, double ratio) {
  final g = paintedLuminance(
    (ground.r * 255).round(),
    (ground.g * 255).round(),
    (ground.b * 255).round(),
  );
  var n = 0;
  for (var i = 0; i < pixels.length; i += 4) {
    final l = paintedLuminance(pixels[i], pixels[i + 1], pixels[i + 2]);
    if (paintedRatio(l, g) >= ratio) n++;
  }
  return 100 * n / (pixels.length / 4);
}
