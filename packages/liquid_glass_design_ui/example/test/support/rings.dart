import 'dart:io';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/src/ring.dart' show Ring;

/// Tabs through all that is on the screen of [window]'s size, until it comes back to where it was, and says what is wrong with the keyboard's ring
/// at each stop: the sides on which it is cut off or covered, or that there is none. [name] says where a stop is. Stops whose name starts with one
/// of [covered] may have something over their ring, and those with one of [own] show the keyboard in a way of their own.
///
/// With `--dart-define=SHOTS=<folder>` it leaves a picture of each fault there.
Future<({int rings, List<String> faults})> walkRings(
  WidgetTester t, {
  required Size window,
  required Color accent,
  required String Function(Element stop) name,
  List<String> covered = const [],
  List<String> own = const [],
}) async {
  final faults = <String>[], met = <Element>{};
  var rings = 0;
  for (;;) {
    await t.sendKeyEvent(LogicalKeyboardKey.tab);
    // A ring that a part shows a frame later still has its .28 s to come.
    for (var n = 0; n < 6; n++) {
      await t.pump(const Duration(milliseconds: 100));
    }
    final at = FocusManager.instance.primaryFocus?.context as Element?;
    if (at == null || !met.add(at)) return (rings: rings, faults: faults);
    final shown = find
        .byWidgetPredicate((w) => w is Ring && w.shown)
        .evaluate()
        .toList();
    for (final ring in shown) {
      final hidden = await _hidden(t, ring, accent, window);
      if (hidden == null) continue;
      rings++;
      if (hidden.isNotEmpty && !covered.any(name(ring).startsWith)) {
        faults.add('${name(ring)}: hidden at $hidden, stop ${met.length}');
      }
    }
    if (shown.isEmpty && !own.any(name(at).startsWith)) {
      faults.add('${name(at)}: no ring, stop ${met.length}');
      if (at.renderObject case final RenderBox box) {
        await t.runAsync(() => _keep(t, _rectOf(box, Offset.zero & box.size)));
      }
    }
  }
}

// The sides on which the ring [e] doesn't show the accent where it runs: none where it is whole, null where it has no outline.
Future<String?> _hidden(
  WidgetTester t,
  Element e,
  Color accent,
  Size window,
) async {
  final ring = e.widget as Ring, box = e.renderObject! as RenderBox;
  final toWindow = box.getTransformTo(null),
      drawn = toWindow.getMaxScaleOnAxis();
  final path = switch (ring.outline) {
    final outline? => outline(box.size, round: true),
    null => ring.shape.path((Offset.zero & box.size).deflate(ring.lap / drawn)),
  };
  if (path == null) return null;
  final spots = <(Offset, String)>[], middle = path.getBounds().center;
  for (final m in path.computeMetrics()) {
    for (var i = 0; i < 24; i++) {
      final at = m.getTangentForOffset(m.length * (i + .5) / 24)!;
      final side = Offset(-at.vector.dy, at.vector.dx),
          from = at.position - middle;
      final out = side.dx * from.dx + side.dy * from.dy < 0 ? -side : side;
      // Near its inner and its outer edge.
      for (final far in const [1.9, 2.85]) {
        spots.add((
          MatrixUtils.transformPoint(toWindow, at.position + out * far / drawn),
          out.dx.abs() > out.dy.abs()
              ? (out.dx < 0 ? 'left' : 'right')
              : (out.dy < 0 ? 'top' : 'bottom'),
        ));
      }
    }
  }
  final sides = <String, List<String>>{};
  final where = _rectOf(box, path.getBounds());
  await t.runAsync(() async {
    // Only what is round it, for the time a picture of the whole window takes.
    final from = where.inflate(8).intersect(Offset.zero & window).topLeft;
    final near = Offset(from.dx.floorToDouble(), from.dy.floorToDouble());
    final picture = await _picture(
      t,
      Rect.fromPoints(near, where.inflate(8).bottomRight),
    );
    final bytes = (await picture.toByteData(
      format: ui.ImageByteFormat.rawStraightRgba,
    ))!;
    for (final (spot, side) in spots) {
      final x = ((spot.dx - near.dx) * _dpr).floor(),
          y = ((spot.dy - near.dy) * _dpr).floor();
      var off = 255.0, there = 'past the window';
      if ((Offset.zero & window).contains(spot)) {
        final i = (y * picture.width + x) * 4;
        off = [
          for (final (n, level) in [accent.r, accent.g, accent.b].indexed)
            (bytes.getUint8(i + n) - level * 255).abs(),
        ].reduce(math.max);
        there = [for (var n = 0; n < 3; n++) bytes.getUint8(i + n)].join('/');
      }
      if (off > 100) (sides[side] ??= []).add(there);
    }
    picture.dispose();
    if (sides.isNotEmpty) await _keep(t, where);
  });
  return [
    for (final MapEntry(:key, :value) in sides.entries)
      '$key (${value.length} of 48: ${value.first})',
  ].join(', ');
}

const _dpr = 2.0;

// A part of the window as it is on the screen, at a pixel ratio of 2.
Future<ui.Image> _picture(WidgetTester t, Rect part) =>
    (t.binding.renderViews.first.debugLayer! as OffsetLayer).toImage(
      part.topLeft * _dpr & part.size * _dpr,
    );

Rect _rectOf(RenderBox box, Rect part) =>
    MatrixUtils.transformRect(box.getTransformTo(null), part);

const _shots = String.fromEnvironment('SHOTS');
int _shot = 0;

Future<void> _keep(WidgetTester t, Rect at) async {
  if (_shots.isEmpty) return;
  final picture = await _picture(
    t,
    Rect.fromCenter(center: at.center, width: 240, height: 100),
  );
  final png = await picture.toByteData(format: ui.ImageByteFormat.png);
  picture.dispose();
  File('$_shots/${_shot++}.png').writeAsBytesSync(png!.buffer.asUint8List());
}
