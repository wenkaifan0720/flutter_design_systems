import 'dart:io';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart'
    show GlassSidebar;
import 'package:liquid_glass_design_ui/src/ring.dart' show Ring;

/// Tabs through all that is on the screen of [window]'s size, until it comes back to where it was, and says what is wrong with the keyboard's ring
/// at each stop: the sides on which it is cut off or covered, or that there is none. [name] says where a stop is. Stops whose name starts with one
/// of [covered] may have something over their ring, and those with one of [own] show the keyboard in a way of their own.
///
/// A row that is chosen may have no ring, as in a Mac's lists: then it is in the accent while the keyboard is on it, or on a heading of the same
/// sidebar, and only then.
///
/// It can go a part of the way: on from a stop that [from] is true of, and as far as the first one that [until] is true of, or the page's first.
/// Parts that begin where others end go all the way round together. With [once] it looks at the first stop of each [name] alone, for a look whose
/// parts lie as they do in one that is gone through whole.
///
/// With `--dart-define=SHOTS=<folder>` it leaves a picture of each fault there.
Future<({int rings, List<String> faults})> walkRings(
  WidgetTester t, {
  required Size window,
  required Color accent,
  required String Function(Element stop) name,
  List<String> covered = const [],
  List<String> own = const [],
  bool Function(Element stop)? from,
  bool Function(Element stop)? until,
  bool once = false,
}) async {
  final faults = <String>[], met = <Element>{};
  final names = <String>{};
  var rings = 0;
  // The chosen row without a ring that the keyboard was on last.
  (Element, String)? left;
  if (from != null) {
    final focus = FocusManager.instance;
    await t.sendKeyEvent(LogicalKeyboardKey.tab);
    met.add(focus.primaryFocus!.context! as Element);
    focus.rootScope.traversalDescendants
        .firstWhere((node) => from(node.context! as Element))
        .requestFocus();
    await t.pump();
  }
  // What moves starts in one frame, stands still in the next and is there in the third. Building one takes a tenth of a second.
  Future<void> pass(List<int> frames) async {
    for (final ms in frames) {
      await t.pump(Duration(milliseconds: ms));
    }
  }

  // The rings that are shown, and where each is hidden, if it has an outline.
  Future<List<(Element, String?)>> look() async => [
    for (final ring
        in find
            .byWidgetPredicate((w) => w is Ring && w.shown)
            .evaluate()
            .toList())
      (ring, await _hidden(t, ring, accent, window)),
  ];

  for (;;) {
    await t.sendKeyEvent(LogicalKeyboardKey.tab);
    final at = FocusManager.instance.primaryFocus?.context as Element?;
    final seen = once && at != null && !names.add(name(at));
    if (left == null && seen) {
      if (!met.add(at)) return (rings: rings, faults: faults);
      if (until != null && until(at)) return (rings: rings, faults: faults);
      continue;
    }
    // A field brings up a keyboard, and the page scrolls along with it step by step.
    final types = at?.findAncestorWidgetOfExactType<EditableText>() != null;
    await pass(
      types ? const [100, 100, 100, 100, 100, 100] : const [16, 16, 560],
    );
    if (left case (final row, final where)
        when at == null || !_inOneSidebar(row, at)) {
      if (row.mounted && await _inAccent(t, row, accent, window)) {
        faults.add('$where: in the accent without the keyboard too');
      }
      left = null;
    }
    if (at == null || !met.add(at)) return (rings: rings, faults: faults);
    var shown = await look();
    if (shown.isEmpty || shown.any((ring) => ring.$2?.isNotEmpty ?? false)) {
      // A ring that a part shows a frame later still has its .28 s to come.
      await pass(const [16, 400]);
      shown = await look();
    }
    for (final (ring, hidden) in shown) {
      if (hidden == null) continue;
      rings++;
      if (hidden.isNotEmpty && !covered.any(name(ring).startsWith)) {
        faults.add('${name(ring)}: hidden at $hidden, stop ${met.length}');
      }
    }
    if (shown.isEmpty && !own.any(name(at).startsWith)) {
      final where = '${name(at)}, stop ${met.length}';
      if (_isChosen(at) && await _inAccent(t, at, accent, window)) {
        left = (at, where);
        continue;
      }
      faults.add('$where: no ring');
      if (at.renderObject case final RenderBox box) {
        await t.runAsync(() => _keep(t, _rectOf(box, Offset.zero & box.size)));
      }
    }
    if (until != null && until(at)) return (rings: rings, faults: faults);
  }
}

// Whether a screen reader hears of the row at [stop] that it is chosen.
bool _isChosen(Element stop) {
  bool? chosen;
  stop.visitAncestorElements((a) {
    if (a.widget case Semantics(:final properties)) {
      chosen = properties.selected;
    }
    return chosen == null;
  });
  return chosen ?? false;
}

// Whether [row] and [stop] lie in the same sidebar.
bool _inOneSidebar(Element row, Element stop) {
  Element? sidebar(Element of) {
    Element? found;
    of.visitAncestorElements((a) {
      if (a.widget is GlassSidebar) found = a;
      return found == null;
    });
    return found;
  }

  final its = row.mounted ? sidebar(row) : null;
  return its != null && its == sidebar(stop);
}

// Whether at least half of the row at [stop] is in the accent.
Future<bool> _inAccent(
  WidgetTester t,
  Element stop,
  Color accent,
  Size window,
) async {
  final box = stop.renderObject! as RenderBox;
  final seen = _rectOf(
    box,
    Offset.zero & box.size,
  ).intersect(Offset.zero & window);
  if (seen.isEmpty) return false;
  var lit = 0, all = 0;
  await t.runAsync(() async {
    final picture = await _picture(t, seen);
    final bytes = (await picture.toByteData(
      format: ui.ImageByteFormat.rawStraightRgba,
    ))!;
    all = bytes.lengthInBytes ~/ 4;
    for (var i = 0; i < all; i++) {
      if (_off(bytes, i * 4, accent) <= 100) lit++;
    }
    picture.dispose();
  });
  return 2 * lit >= all;
}

// How far the pixel at [i] is from [color], in the channel that is furthest.
double _off(ByteData bytes, int i, Color color) => [
  for (final (n, level) in [color.r, color.g, color.b].indexed)
    (bytes.getUint8(i + n) - level * 255).abs(),
].reduce(math.max);

// The sides on which the ring [e] doesn't show the accent where it runs: none where it is whole, null where it has no outline.
Future<String?> _hidden(
  WidgetTester t,
  Element e,
  Color accent,
  Size window,
) async {
  final ring = e.widget as Ring, box = e.renderObject! as RenderBox;
  // How large it is drawn, across: a matrix's greatest scale is at least the 1 of its depth.
  final toWindow = box.getTransformTo(null),
      drawn = math.sqrt(
        math.pow(toWindow.entry(0, 0), 2) + math.pow(toWindow.entry(1, 0), 2),
      );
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
        off = _off(bytes, i, accent);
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
