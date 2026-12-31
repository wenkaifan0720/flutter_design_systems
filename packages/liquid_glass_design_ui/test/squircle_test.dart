import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' show PictureRecorder;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/src/squircle.dart';

// Points along [path], and the way it goes at each.
List<(Offset, Offset)> _along(Path path, double every) => [
  for (final metric in path.computeMetrics())
    for (var i = 0; i * every < metric.length; i++)
      if (metric.getTangentForOffset(i * every) case final at?)
        (at.position, at.vector),
];

// How far the farthest point of [path] is from [other].
double _apart(Path path, Path other) {
  final line = [for (final (at, _) in _along(other, .2)) at];
  var most = 0.0;
  for (final (at, _) in _along(path, 1)) {
    var least = double.infinity;
    for (var i = 0; i < line.length; i++) {
      final a = line[i], way = line[(i + 1) % line.length] - a, to = at - a;
      final long = way.distanceSquared,
          t = long == 0
              ? 0.0
              : ((to.dx * way.dx + to.dy * way.dy) / long).clamp(0.0, 1.0);
      least = math.min(least, (way * t - to).distanceSquared);
    }
    most = math.max(most, least);
  }
  return math.sqrt(most);
}

// The points written to it, with as many digits as Skia keeps.
class _Points implements Path {
  final points = <Offset>[];
  final _kept = Float32List(1);

  double _short(double x) => (_kept..[0] = x)[0];

  @override
  void moveTo(double x, double y) => points.add(Offset(_short(x), _short(y)));

  @override
  void lineTo(double x, double y) => moveTo(x, y);

  @override
  void quadraticBezierTo(double x1, double y1, double x2, double y2) => this
    ..moveTo(x1, y1)
    ..moveTo(x2, y2);

  @override
  void close() => points.add(points.first);

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);

  /// Skia's own test, in its digits (`SkPathPriv::ComputeConvexity`): it neither turns back nor changes its mind about left and right, or up and
  /// down, more than three times.
  bool get turnsOneWay {
    final ways = <Offset>[];
    for (var i = 1; i < points.length; i++) {
      final way = points[i] - points[i - 1];
      if (way != Offset.zero) ways.add(Offset(_short(way.dx), _short(way.dy)));
    }
    int changes(double Function(Offset) of) => [
      for (var i = 0; i < ways.length; i++)
        if (i == 0 || of(ways[i]) < 0 != of(ways[i - 1]) < 0) i,
    ].length;
    if (changes((way) => way.dx) > 3 || changes((way) => way.dy) > 3) {
      return false;
    }
    var last = ways.first;
    double? turned;
    for (final way in [...ways.skip(1), ways.first]) {
      final turn = _short(_short(last.dx * way.dy) - _short(last.dy * way.dx));
      if (turn == 0) continue;
      if ((turned ??= turn.sign) != turn.sign) return false;
      last = way;
    }
    return true;
  }
}

// Keeps the box drawn on it.
class _Boxes implements Canvas {
  late RSuperellipse drawn;

  @override
  void drawRSuperellipse(RSuperellipse box, Paint paint) => drawn = box;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

// A round box well inside.
class _Inset extends CustomClipper<RSuperellipse> {
  const _Inset();

  @override
  RSuperellipse getClip(Size size) => RSuperellipse.fromRectAndRadius(
    (Offset.zero & size).deflate(12),
    const Radius.circular(30),
  );

  @override
  bool shouldReclip(_Inset old) => false;
}

// Counts how often it is asked for its box.
class _Asked extends CustomClipper<RSuperellipse> {
  _Asked(this.corner, {this.anew = false}) : super(reclip: corner);

  final ValueNotifier<double> corner;
  final bool anew;
  static var times = 0;

  @override
  RSuperellipse getClip(Size size) {
    times++;
    return RSuperellipse.fromRectAndRadius(
      Offset.zero & size,
      Radius.circular(corner.value),
    );
  }

  @override
  bool shouldReclip(_Asked old) => anew;
}

class _Moves extends CustomPainter {
  _Moves(this.at) : super(repaint: at);

  final ValueNotifier<int> at;

  @override
  void paint(Canvas canvas, Size size) => canvas.drawRect(
    Offset.zero & size,
    Paint()..color = const Color(0xFF0000FF),
  );

  @override
  bool shouldRepaint(_Moves old) => old.at != at;
}

class _Past extends CustomPainter {
  const _Past();

  @override
  void paint(Canvas canvas, Size size) => canvas.drawRect(
    (Offset.zero & size).inflate(9),
    Paint()..color = const Color(0xFF0000FF),
  );

  @override
  bool shouldRepaint(_Past old) => false;
}

// Blue, with a hole in the middle through all that it is painted on.
class _Clears extends CustomPainter {
  const _Clears();

  @override
  void paint(Canvas canvas, Size size) => canvas
    ..drawRect(Offset.zero & size, Paint()..color = const Color(0xFF0000FF))
    ..drawRect(
      (Offset.zero & size).deflate(36),
      Paint()..blendMode = BlendMode.clear,
    );

  @override
  bool shouldRepaint(_Clears old) => false;
}

RSuperellipse _box(double wide, double high, double corner) =>
    RSuperellipse.fromRectAndRadius(
      Rect.fromLTWH(0, 0, wide, high),
      Radius.circular(corner),
    );

void main() {
  final own = Squircle.own, round = Squircle.round;
  void browser() {
    Squircle.own = true;
    Squircle.round = true;
  }

  tearDown(() {
    Squircle.own = own;
    Squircle.round = round;
  });

  // A button, a field, a card, a menu, a sheet and a page, and corners of their own.
  final boxes = {
    'a small mark': _box(18, 18, 5),
    'a button': _box(120, 44, 12),
    'a capsule': _box(180, 50, 25),
    'a circle': _box(44, 44, 22),
    'a card': _box(361, 140, 26),
    'a menu': _box(250, 308, 34),
    'a sheet': _box(386, 640, 38),
    'a page': _box(402, 874, 62),
    'corners of their own': RSuperellipse.fromLTRBAndCorners(
      0,
      0,
      220,
      120,
      topLeft: const Radius.circular(40),
      topRight: const Radius.circular(12),
      bottomLeft: const Radius.circular(4),
    ),
    'oval corners': RSuperellipse.fromRectAndRadius(
      const Rect.fromLTWH(0, 0, 200, 90),
      const Radius.elliptical(40, 24),
    ),
  };

  for (final MapEntry(key: name, value: box) in boxes.entries) {
    test('squircle: $name has the outline Flutter gives it', () {
      browser();
      final flutters = Path()..addRSuperellipse(box), it = Squircle.path(box);
      expect(_apart(it, flutters), lessThan(.06));
      expect(_apart(flutters, it), lessThan(.06));
      final a = it.getBounds(), b = flutters.getBounds();
      for (final (x, y) in [
        (a.left, b.left),
        (a.top, b.top),
        (a.right, b.right),
        (a.bottom, b.bottom),
      ]) {
        expect(x, moreOrLessEquals(y, epsilon: .06));
      }
    });

    // Skia fills an outline on the graphics chip only if it does.
    test('squircle: $name turns one way all along', () {
      browser();
      final ways = [
        for (final (_, way) in _along(Squircle.path(box), .05)) way,
      ];
      var turned = 0.0;
      for (var i = 0; i < ways.length; i++) {
        final a = ways[i], b = ways[(i + 1) % ways.length];
        final turn = math.atan2(
          a.dx * b.dy - a.dy * b.dx,
          a.dx * b.dx + a.dy * b.dy,
        );
        expect(turn, greaterThan(-1e-4), reason: 'at point $i');
        turned += turn;
      }
      expect(turned, moreOrLessEquals(2 * math.pi, epsilon: .02));
    });
  }

  // As a page's or a sheet's do that comes to the screen's sides.
  test(
    'squircle: Skia finds it turns one way while corners shrink to none',
    () {
      final chance = math.Random(3);
      double some(double least, double most) =>
          least + (most - least) * chance.nextDouble();
      for (var i = 0; i < 20000; i++) {
        final corner = math.pow(10, some(-4, 1.7)).toDouble(),
            foot = i.isEven ? corner : corner * some(0, 1);
        final box = RSuperellipse.fromLTRBAndCorners(
          some(0, 400),
          some(0, 900),
          some(520, 1400),
          some(1020, 2000),
          topLeft: Radius.circular(corner),
          topRight: Radius.circular(corner),
          bottomLeft: Radius.circular(foot),
          bottomRight: Radius.circular(foot),
        );
        final it = _Points();
        Squircle.outline(box, it);
        expect(it.turnsOneWay, isTrue, reason: '$box');
      }
      for (final corner in [.05, .2, .4, .49, .51]) {
        final box = _box(361, 140, corner);
        expect(
          _apart(Squircle.outline(box), Path()..addRSuperellipse(box)),
          lessThan(.06),
          reason: '$corner',
        );
      }
    },
  );

  test('squircle: what is cut comes little past the corner', () {
    for (final (wide, high, corner) in [
      (361.0, 140.0, 26.0),
      (386.0, 640.0, 38.0),
      (402.0, 874.0, 62.0),
    ]) {
      final box = _box(wide, high, corner);
      browser();
      final cut = _apart(
        Path()..addRRect(Squircle.rounded(box)),
        Path()..addRSuperellipse(box),
      );
      expect(cut, lessThan(corner / 60 + .06), reason: '$corner');
    }
  });

  test('squircle: apps for phones and desktops have Flutter\'s own', () {
    expect((Squircle.own, Squircle.round), (false, false));
    const box = Rect.fromLTWH(0, 0, 200, 90);
    const corners = BorderRadius.all(Radius.circular(20));
    final flutters = const RoundedSuperellipseBorder(borderRadius: corners)
        .getOuterPath(box);
    final it = const GlassRoundedSuperellipseBorder(borderRadius: corners)
        .getOuterPath(box);
    expect(_apart(it, flutters), 0);
    expect(_apart(Squircle.path(corners.toRSuperellipse(box)), flutters), 0);
  });

  test('squircle: a border stays one as it changes', () {
    const a = GlassRoundedSuperellipseBorder(
          side: BorderSide(),
          borderRadius: BorderRadius.all(Radius.circular(8)),
        ),
        b = GlassRoundedSuperellipseBorder(
          borderRadius: BorderRadius.all(Radius.circular(20)),
        );
    expect(ShapeBorder.lerp(a, b, .5), isA<GlassRoundedSuperellipseBorder>());
    expect(a.scale(2), isA<GlassRoundedSuperellipseBorder>());
    expect(
      a.copyWith(side: BorderSide.none),
      isA<GlassRoundedSuperellipseBorder>(),
    );
    expect(
      a.copyWith(side: BorderSide.none).borderRadius,
      const BorderRadius.all(Radius.circular(8)),
    );
  });

  test('squircle: a shape an app gives is drawn as one, others stay', () {
    const theirs = RoundedSuperellipseBorder(
      borderRadius: BorderRadius.all(Radius.circular(8)),
    );
    expect(Squircle.border(theirs), isA<GlassRoundedSuperellipseBorder>());
    expect(
      (Squircle.border(theirs) as GlassRoundedSuperellipseBorder).borderRadius,
      theirs.borderRadius,
    );
    const other = StadiumBorder();
    expect(Squircle.border(other), same(other));
  });

  // How full each pixel is, of 255. Skia tells quarters of a pixel apart along a flat edge, so one may change by that much though the outline is but
  // a twentieth of a point off.
  Future<List<int>> filled(void Function(Canvas canvas) draw) async {
    final rec = PictureRecorder();
    draw(Canvas(rec));
    final picture = rec.endRecording(),
        image = await picture.toImage(200, 120),
        data = (await image.toByteData())!.buffer.asUint8List();
    image.dispose();
    picture.dispose();
    return [for (var i = 3; i < data.length; i += 4) data[i]];
  }

  test('squircle: it paints and cuts what Flutter\'s outline does', () async {
    browser();
    final box = _box(200, 120, 26),
        flutters = Path()..addRSuperellipse(box),
        ink = Paint()..color = const Color(0xFFCC3366);
    (int, int) off(List<int> a, List<int> b) {
      var most = 0, many = 0;
      for (var i = 0; i < a.length; i++) {
        final d = (a[i] - b[i]).abs();
        most = math.max(most, d);
        if (d > 20) many++;
      }
      return (most, many);
    }

    final it = await filled((c) => c.drawPath(flutters, ink));
    final (most, many) = off(
      it,
      await filled((c) => Squircle.draw(c, box, ink)),
    );
    expect(most, lessThan(70));
    expect(many, lessThan(40));
    // What is cut comes past the middle of a corner, by less than half a point.
    final (further, more) = off(
      it,
      await filled((c) {
        Squircle.cut(c, box);
        c.drawPaint(ink);
      }),
    );
    expect(further, lessThan(130));
    expect(more, lessThan(8 * 26));
  });

  // What a widget shows on a red ground, 200 by 120.
  Future<Uint8List> shown(WidgetTester t, Widget it, [GlobalKey? kept]) async {
    final ground = kept ?? GlobalKey();
    t.view
      ..physicalSize = const Size(200, 120)
      ..devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await t.pumpWidget(
      RepaintBoundary(
        key: ground,
        child: ColoredBox(
          color: const Color(0xFFFF0000),
          child: Directionality(
            textDirection: TextDirection.ltr,
            child: Align(alignment: Alignment.topLeft, child: it),
          ),
        ),
      ),
    );
    final of =
        ground.currentContext!.findRenderObject()! as RenderRepaintBoundary;
    return (await t.runAsync(() async {
      final image = await of.toImage(), data = await image.toByteData();
      image.dispose();
      return data!.buffer.asUint8List();
    }))!;
  }

  // Corners too large for their box, on every side, on one alone, and one beside none; and some without a height or a width, which are square.
  const odd = {
    'all round': BorderRadius.all(Radius.circular(80)),
    'at the top': BorderRadius.vertical(top: Radius.circular(80)),
    'at the foot': BorderRadius.vertical(bottom: Radius.circular(80)),
    'most at the top': BorderRadius.vertical(
      top: Radius.circular(80),
      bottom: Radius.circular(20),
    ),
    'at the left': BorderRadius.horizontal(left: Radius.circular(150)),
    'without a height, one': BorderRadius.only(
      topLeft: Radius.circular(12),
      topRight: Radius.circular(12),
      bottomLeft: Radius.elliptical(12, 0),
      bottomRight: Radius.circular(12),
    ),
    'without a height, two': BorderRadius.vertical(
      top: Radius.circular(12),
      bottom: Radius.elliptical(12, 0),
    ),
    // As a corner that springs back past none: Flutter takes it as none.
    'below none': BorderRadius.vertical(
      top: Radius.circular(-5),
      bottom: Radius.circular(12),
    ),
    'without a width': BorderRadius.horizontal(
      left: Radius.elliptical(0, 12),
      right: Radius.circular(12),
    ),
  };
  for (final MapEntry(key: name, value: corners) in odd.entries) {
    testWidgets(
      'squircle: corners too large or flat, $name, are cut as Flutter\'s',
      (t) async {
        browser();
        const card = SizedBox(
          width: 200,
          height: 40,
          child: ColoredBox(color: Color(0xFF0000FF)),
        );
        final mine = await shown(
          t,
          GlassClipRSuperellipse(borderRadius: corners, child: card),
        );
        final flutters = await shown(
          t,
          ClipRRect(borderRadius: corners, child: card),
        );
        var most = 0;
        for (var i = 0; i < mine.length; i++) {
          most = math.max(most, (mine[i] - flutters[i]).abs());
        }
        // Of 255: it is cut in two steps, each of which smooths the edge.
        expect(most, lessThan(32));
      },
    );
  }

  testWidgets('squircle: with a clipper of its own it takes a tap where '
      'Flutter\'s does', (t) async {
    browser();
    final taken = <List<Offset>>[];
    for (final make in [GlassClipRSuperellipse.new, ClipRSuperellipse.new]) {
      final got = <Offset>[];
      await t.pumpWidget(
        Align(
          alignment: Alignment.topLeft,
          child: make(
            clipper: const _Inset(),
            child: Listener(
              behavior: HitTestBehavior.opaque,
              onPointerDown: (e) => got.add(e.position),
              child: const SizedBox(width: 100, height: 100),
            ),
          ),
        ),
      );
      for (var x = 2.0; x < 100; x += 6) {
        for (var y = 2.0; y < 100; y += 6) {
          await t.tapAt(Offset(x, y));
        }
      }
      taken.add(got);
    }
    expect(taken.first, taken.last);
    expect(taken.last, contains(const Offset(14, 14)));
    expect(taken.last, isNot(contains(const Offset(8, 8))));
  });

  testWidgets('squircle: a clipper is asked for its box when Flutter\'s is', (
    t,
  ) async {
    browser();
    final asked = <List<int>>[], shows = <List<List<int>>>[];
    for (final make in [GlassClipRSuperellipse.new, ClipRSuperellipse.new]) {
      _Asked.times = 0;
      final tree = GlobalKey();
      final times = <int>[], pictures = <List<int>>[];
      final moves = ValueNotifier(0), corner = ValueNotifier(20.0);
      Future<void> step(_Asked clipper, [double width = 80]) async {
        pictures.add(
          await shown(
            t,
            SizedBox(
              width: width,
              height: 80,
              child: make(
                clipper: clipper,
                child: CustomPaint(painter: _Moves(moves)),
              ),
            ),
            tree,
          ),
        );
        times.add(_Asked.times);
      }

      final one = _Asked(corner);
      await step(one);
      // Built again, painted again and touched.
      await step(one);
      moves.value++;
      await step(one);
      await t.tapAt(const Offset(40, 40));
      await t.tapAt(const Offset(2, 2));
      await step(one);
      // Another that says it cuts the same, though it doesn't; then one that says it cuts anew.
      corner.value = 40;
      await step(one);
      await step(_Asked(ValueNotifier(5)));
      await step(_Asked(ValueNotifier(5), anew: true));
      // Another size, and the same once more.
      await step(_Asked(ValueNotifier(5)), 60);
      await step(_Asked(ValueNotifier(5)), 60);
      asked.add(times);
      shows.add(pictures);
    }
    expect(asked.first, asked.last);
    for (var i = 0; i < shows.first.length; i++) {
      final a = shows.first[i], b = shows.last[i];
      var most = 0;
      for (var k = 0; k < a.length; k++) {
        most = math.max(most, (a[k] - b[k]).abs());
      }
      expect(most, lessThan(64), reason: 'step $i');
    }
  });

  testWidgets('squircle: two square ends given differently cut as one box', (
    t,
  ) async {
    browser();
    for (final corners in const [
      BorderRadius.vertical(top: Radius.elliptical(0, 12)),
      BorderRadius.vertical(
        top: Radius.elliptical(12, 0),
        bottom: Radius.elliptical(0, 5),
      ),
      BorderRadius.horizontal(right: Radius.elliptical(12, 0)),
      BorderRadius.horizontal(
        left: Radius.elliptical(12, 0),
        right: Radius.circular(9),
      ),
    ]) {
      // It paints past its box on every side.
      const past = Center(
        child: SizedBox(
          width: 100,
          height: 50,
          child: CustomPaint(painter: _Past(), size: Size(100, 50)),
        ),
      );
      Widget at(Widget Function(Widget child) cut) => SizedBox(
        width: 180,
        height: 100,
        child: Center(
          child: SizedBox(width: 100, height: 50, child: cut(past)),
        ),
      );
      final mine = await shown(
        t,
        at((it) => GlassClipRSuperellipse(borderRadius: corners, child: it)),
      );
      final flutters = await shown(
        t,
        at((it) => ClipRRect(borderRadius: corners, child: it)),
      );
      for (var i = 0; i < mine.length; i++) {
        expect((mine[i] - flutters[i]).abs(), lessThan(32), reason: '$corners');
      }
    }
  });

  test('squircle: corners too small to be seen are square, each of them', () {
    browser();
    const box = Rect.fromLTWH(0, 0, 90, 40);
    expect(
      Squircle.edge(
        RRect.fromRectAndRadius(box, const Radius.circular(1 / 512)),
      ).isRect,
      isTrue,
    );
  });

  // As a small box is with a thick border, and one that shrinks to nothing. The middle of such a line has its sides the wrong way round.
  testWidgets('squircle: a line thicker than its box is drawn as Flutter\'s', (
    t,
  ) async {
    browser();
    await t.runAsync(() async {
      for (final (size, align) in const [
        (Size(16, 16), -1.0),
        (Size(10, 40), -1.0),
        (Size(60, 14), -1.0),
        (Size(0, 20), 0.0),
        (Size.zero, -1.0),
      ]) {
        for (final corners in [
          BorderRadius.circular(20),
          const BorderRadius.vertical(top: Radius.circular(9)),
        ]) {
          final side = BorderSide(
                width: 24,
                color: const Color(0xFF0000FF),
                strokeAlign: align,
              ),
              box = const Offset(60, 40) & size;
          final [mine, flutters] = [
            for (final it in [
              GlassRoundedSuperellipseBorder(side: side, borderRadius: corners),
              RoundedSuperellipseBorder(side: side, borderRadius: corners),
            ])
              await filled((c) {
                it.paint(c, box);
                c
                  ..translate(0, 1)
                  ..drawPath(it.getInnerPath(box), Paint());
                // A shadow drawn in from the box by more than that has.
                it.paintInterior(
                  c,
                  box.deflate(40),
                  Paint()
                    ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2),
                );
              }),
          ];
          expect(mine, flutters, reason: '$size, $corners');
        }
      }
    });
  });

  // A child that clears what is under it clears its own layer alone, if it has one.
  testWidgets('squircle: what is cut has a layer of its own where one asks', (
    t,
  ) async {
    browser();
    for (final corners in [
      BorderRadius.zero,
      BorderRadius.circular(20),
      const BorderRadius.vertical(top: Radius.circular(20)),
      const BorderRadius.vertical(bottom: Radius.circular(20)),
      const BorderRadius.horizontal(right: Radius.circular(20)),
    ]) {
      for (final how in Clip.values) {
        const child = CustomPaint(painter: _Clears(), size: Size(120, 100));
        final mine = await shown(
          t,
          GlassClipRSuperellipse(
            borderRadius: corners,
            clipBehavior: how,
            child: child,
          ),
        );
        final flutters = await shown(
          t,
          ClipRSuperellipse(
            borderRadius: corners,
            clipBehavior: how,
            child: child,
          ),
        );
        for (final (x, y) in [(60, 50), (60, 20), (30, 50), (160, 60)]) {
          final i = (y * 200 + x) * 4;
          expect(
            mine.sublist(i, i + 4),
            flutters.sublist(i, i + 4),
            reason: '$corners, $how, at $x, $y',
          );
        }
      }
    }
  });

  // Skia has a shader for the blur of a box with round corners.
  test('squircle: in a browser its shadow is that of a round box', () async {
    const corners = BorderRadius.all(Radius.circular(26)),
        it = GlassRoundedSuperellipseBorder(borderRadius: corners),
        its = RoundedSuperellipseBorder(borderRadius: corners),
        box = Rect.fromLTWH(30, 20, 140, 80);
    final shadow = Paint()
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5);
    void cast(Canvas canvas) => it.paintInterior(canvas, box, shadow);
    expect(
      await filled(cast),
      await filled((c) => its.paintInterior(c, box, shadow)),
    );
    final flutters = await filled(
      (c) => c.drawPath(its.getOuterPath(box), shadow),
    );
    browser();
    expect(
      cast,
      paints..rrect(rrect: corners.toRRect(box), hasMaskFilter: true),
    );
    final mine = await filled(cast);
    var most = 0;
    for (var i = 0; i < mine.length; i++) {
      most = math.max(most, (mine[i] - flutters[i]).abs());
    }
    // Of 255, for a shadow that is black.
    expect(most, lessThan(10));
  });

  // On its way to a circle or an oval and back, turned round before it is there, and between two that are on their way.
  const some = BorderRadius.only(
        topLeft: Radius.circular(26),
        topRight: Radius.circular(8),
        bottomRight: Radius.circular(40),
      ),
      line = BorderSide(width: 6, color: Color(0xFF3366CC), strokeAlign: .5);
  Map<String, ShapeBorder> onTheWay(
    RoundedSuperellipseBorder Function({
      BorderSide side,
      BorderRadiusGeometry? borderRadius,
    })
    make,
  ) {
    final it = make(side: line, borderRadius: some),
        other = make(borderRadius: const BorderRadius.all(Radius.circular(12)));
    ShapeBorder at(ShapeBorder a, ShapeBorder b, double t) =>
        ShapeBorder.lerp(a, b, t)!;
    return {
      for (final oval in [0.0, .4]) ...{
        for (final t in [.05, .3, .6, 1.0]) ...{
          '$t to $oval': at(it, CircleBorder(eccentricity: oval), t),
          '$t from $oval': at(CircleBorder(eccentricity: oval), it, t),
        },
        'back, $oval': at(
          at(it, CircleBorder(eccentricity: oval), .6),
          other,
          .4,
        ),
        'on, $oval': at(
          at(it, CircleBorder(eccentricity: oval), .3),
          CircleBorder(side: line, eccentricity: oval),
          .4,
        ),
        'between, $oval': at(
          at(it, CircleBorder(eccentricity: oval), .3),
          at(CircleBorder(eccentricity: oval), other, .3),
          .7,
        ),
        // Turned on its way to another oval, whose share it has at once.
        'turned, $oval': at(
          at(it, CircleBorder(eccentricity: oval), .3),
          CircleBorder(eccentricity: 1 - oval),
          .4,
        ),
        // As one that comes out of nothing, or goes there.
        'scaled, $oval': at(
          it,
          CircleBorder(eccentricity: oval),
          .25,
        ).scale(.8),
      },
    };
  }

  test('squircle: a border turns into a circle as Flutter\'s does', () async {
    final mine = onTheWay(GlassRoundedSuperellipseBorder.new),
        flutters = onTheWay(RoundedSuperellipseBorder.new);
    for (final box in const [
      Rect.fromLTWH(20, 15, 150, 80),
      Rect.fromLTWH(60, 10, 70, 100),
      Rect.fromLTWH(50, 10, 90, 90),
    ]) {
      for (final MapEntry(key: name, value: it) in mine.entries) {
        final its = flutters[name]!, reason = '$name in $box';
        Future<List<int>> of(ShapeBorder border) => filled(
          (c) => border
            ..paintInterior(c, box, Paint()..color = const Color(0x66CC3366))
            ..paint(c, box),
        );
        // In an app for a phone or a desktop to the last bit.
        expect(await of(it), await of(its), reason: reason);
        // Along a side whose corners almost meet the outline is straight for longer than Flutter's, by less than its first curve's depth.
        browser();
        final path = it.getOuterPath(box), theirs = its.getOuterPath(box);
        expect(_apart(path, theirs), lessThan(.1), reason: reason);
        expect(_apart(theirs, path), lessThan(.1), reason: reason);
        Squircle.own = Squircle.round = false;
      }
    }
  });

  // Flutter's own comes in twice as far while it turns into a circle.
  test('squircle: a line keeps its width on the way to a circle', () {
    const box = Rect.fromLTWH(20, 15, 150, 80);
    for (final align in [BorderSide.strokeAlignInside, .5]) {
      final line = BorderSide(width: 6, strokeAlign: align),
          from = GlassRoundedSuperellipseBorder(side: line, borderRadius: some),
          to = CircleBorder(side: line);
      for (final (t, its) in <(double, ShapeBorder)>[(1e-9, from), (1, to)]) {
        final it = ShapeBorder.lerp(from, to, t)!;
        expect(
          _apart(it.getInnerPath(box), its.getInnerPath(box)),
          lessThan(.1),
          reason: '$align at $t',
        );
      }
    }
  });

  test('squircle: Skia finds it turns one way on the way to a circle', () {
    for (final oval in [0.0, .4, 1.0]) {
      for (var i = 0; i <= 200; i++) {
        final it = ShapeBorder.lerp(
          const GlassRoundedSuperellipseBorder(
            borderRadius: BorderRadius.all(Radius.circular(3)),
          ),
          CircleBorder(eccentricity: oval),
          i / 200,
        )!;
        // The box that Flutter would draw, which is ours too.
        final canvas = _Boxes(), points = _Points();
        it.paintInterior(
          canvas,
          const Rect.fromLTWH(41.3, 87.9, 361, 140),
          Paint(),
        );
        Squircle.outline(canvas.drawn, points);
        expect(points.turnsOneWay, isTrue, reason: '$i of 200, $oval');
      }
    }
  });
}
