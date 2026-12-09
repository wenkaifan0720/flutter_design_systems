// What a part paints, and how far a state moves it from rest, measured as the
// state audit measured it: the share of pixels whose strongest channel moved
// more than 24 levels, and the largest move of any channel.
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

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

/// How far [now] stands from [rest]: [strong] the percentage of pixels whose
/// strongest channel moved more than 24 levels, [most] the largest move.
({double strong, int most}) paintedChange(Uint8List rest, Uint8List now) {
  expect(now.length, rest.length, reason: 'the part changed size');
  var strong = 0;
  var most = 0;
  for (var i = 0; i < rest.length; i += 4) {
    var move = 0;
    for (var k = 0; k < 3; k++) {
      final d = (rest[i + k] - now[i + k]).abs();
      if (d > move) move = d;
    }
    if (move > 24) strong++;
    if (move > most) most = move;
  }
  return (strong: 100 * strong / (rest.length / 4), most: most);
}

/// Whether a change reads at a glance: a strong move over 2% of the part, or
/// a sharp one (90 levels) over 0.3% of it.
bool paintedReads(({double strong, int most}) change) =>
    change.strong >= 2 || (change.most >= 90 && change.strong >= 0.3);

/// A matcher for [paintedChange]: the state reads at a glance.
final Matcher readsAtAGlance = predicate<({double strong, int most})>(
  paintedReads,
  'reads at a glance (2% of the part moved 25 levels, or 0.3% moved 90)',
);
