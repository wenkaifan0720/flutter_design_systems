// The paint helpers: a design system's own style slots (RawStyleSlot), glyphs
// drawn as characters (RawGlyphs.text), a corner style per corner
// (RawCornerStyles), dashed borders (RawDashedBorder), lit edges (RawLitEdge)
// and patterns (RawPattern, RawPatternDecoration). The pixel goldens are
// character maps: each pixel the key of its nearest colour.
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';

// Paints [paint] on white, one pixel a logical pixel, and reads it back as
// one string a row: each pixel the key of the nearest colour in [keys]
// ('.' for white).
Future<List<String>> pixelMap(
  WidgetTester tester,
  Size size,
  void Function(Canvas canvas) paint,
  Map<String, Color> keys,
) async {
  final data = (await tester.runAsync(() async {
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder)
      ..drawColor(const Color(0xFFFFFFFF), BlendMode.src);
    paint(canvas);
    final picture = recorder.endRecording();
    final image = await picture.toImage(
      size.width.toInt(),
      size.height.toInt(),
    );
    final bytes = await image.toByteData();
    image.dispose();
    picture.dispose();
    return bytes!;
  }))!;
  final all = {'.': const Color(0xFFFFFFFF), ...keys};
  final w = size.width.toInt(), h = size.height.toInt();
  return [
    for (var y = 0; y < h; y++)
      [
        for (var x = 0; x < w; x++)
          () {
            final i = (y * w + x) * 4;
            final r = data.getUint8(i), g = data.getUint8(i + 1);
            final b = data.getUint8(i + 2);
            String? best;
            var least = 1 << 30;
            for (final MapEntry(:key, :value) in all.entries) {
              final dr = r - (value.r * 255).round();
              final dg = g - (value.g * 255).round();
              final db = b - (value.b * 255).round();
              final d = dr * dr + dg * dg + db * db;
              if (d < least) {
                least = d;
                best = key;
              }
            }
            return best!;
          }(),
      ].join(),
  ];
}

const _ink = Color(0xFF000000);
const _hi = Color(0xFFFF0000);
const _sh = Color(0xFF0000FF);

double _blend(double a, double b, double t) => a + (b - a) * t;

const _relief = RawStyleSlot<double>('test.relief', lerp: _blend);
const _plate = RawStyleSlot<String>('test.plate');

RawStyle _with(Map<RawStyleSlot<Object?>, WidgetStateProperty<Object?>> s) =>
    RawStyle(slots: s);

const _corners = RawCornerBorder(
  styles: RawCornerStyles(
    topStart: RawCornerStyle.bevel,
    topEnd: RawCornerStyle.notch,
    bottomEnd: RawCornerStyle.step,
  ),
  borderRadius: BorderRadius.all(Radius.circular(6)),
);

void main() {
  group('RawStyleSlot', () {
    test('a look slot rides through layered, merge, copyWith and freeze', () {
      const pressed = WidgetStateProperty<double?>.fromMap({
        WidgetState.pressed: 4,
        WidgetState.any: 1,
      });
      final instance = _with({_relief: pressed});
      final themed = _with({
        _relief: const WidgetStatePropertyAll(9.0),
        _plate: const WidgetStatePropertyAll('steel'),
      });
      final layered = RawStyle.layered([instance, themed]);
      final at = RawStyleOf([layered], const {WidgetState.pressed});
      expect(at.slot(_relief), 4);
      expect(RawStyleOf([layered], const {}).slot(_relief), 1);
      expect(at.slot(_plate), 'steel', reason: 'falls through key by key');
      expect(RawStyleOf([instance, themed], const {}).slot(_plate), 'steel');
      expect(const RawStyleOf([RawStyle()], {}).slot(_relief), isNull);

      final merged = instance.merge(themed);
      expect(merged.slots[_relief], same(pressed), reason: 'this wins');
      expect(merged.slots.keys, containsAll([_relief, _plate]));
      expect(
        instance
            .copyWith(backgroundColor: const WidgetStatePropertyAll(_ink))
            .slots,
        instance.slots,
      );
      expect(instance.copyWith(slots: const {}).slots, isEmpty);

      final frozen = RawStyleOf(
        [layered],
        const {WidgetState.pressed},
      ).freeze();
      expect(frozen.slots[_relief]!.resolve(const {}), 4);
      expect(frozen.slots[_plate]!.resolve(const {}), 'steel');
    });

    test('lerp blends by the key, state by state; a key without one '
        'switches at the middle', () {
      final a = _with({
        _relief: const WidgetStatePropertyAll(0.0),
        _plate: const WidgetStatePropertyAll('steel'),
      });
      final b = _with({
        _relief: const WidgetStateProperty<double?>.fromMap({
          WidgetState.pressed: 8,
          WidgetState.any: 4,
        }),
        _plate: const WidgetStatePropertyAll('brass'),
      });
      final mid = RawStyle.lerp(a, b, .25)!;
      expect(mid.slots[_relief]!.resolve(const {}), 1);
      expect(mid.slots[_relief]!.resolve(const {WidgetState.pressed}), 2);
      expect(mid.slots[_plate]!.resolve(const {}), 'steel');
      expect(
        RawStyle.lerp(a, b, .75)!.slots[_plate]!.resolve(const {}),
        'brass',
      );
      // On one side only, it switches at the middle.
      final one = RawStyle.lerp(a, const RawStyle(), .4)!;
      expect(one.slots[_relief]!.resolve(const {}), 0);
      expect(
        RawStyle.lerp(
          a,
          const RawStyle(),
          .6,
        )!.slots[_relief]!.resolve(const {}),
        isNull,
      );
    });

    test('keys are equal only to themselves; styles compare their slots', () {
      expect(const RawStyleSlot<double>('test.relief'), isNot(equals(_relief)));
      final one = _with({_plate: const WidgetStatePropertyAll('steel')});
      final same = _with({_plate: const WidgetStatePropertyAll('steel')});
      expect(one, same);
      expect(one.hashCode, same.hashCode);
      expect(one, isNot(const RawStyle()));
      expect(one.isEmpty, isFalse);
      expect(const RawStyle().isEmpty, isTrue);
      expect(
        one.toDiagnosticsNode().toStringDeep(),
        contains('slots: test.plate'),
      );
      expect('$_relief', 'RawStyleSlot<double>(test.relief)');
    });
  });

  group('RawGlyphs.text', () {
    Widget host(Widget child, {TextDirection dir = TextDirection.ltr}) =>
        Directionality(
          textDirection: dir,
          child: IconTheme(
            data: const IconThemeData(size: 20, color: Color(0xFF336699)),
            child: Center(child: child),
          ),
        );
    final glyphs = RawGlyphs.text(const {
      RawGlyph.close: 'x',
      RawGlyph.chevronEnd: '>',
    }, style: const TextStyle(fontWeight: FontWeight.w700));

    testWidgets('a role is its characters at the icon size and colour, in '
        'the given style, out of the semantics tree', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        host(Builder(builder: (c) => glyphs.build(c, RawGlyph.close))),
      );
      final text = tester.widget<Text>(find.text('x'));
      expect(text.style!.fontSize, 20);
      expect(text.style!.color, const Color(0xFF336699));
      expect(text.style!.fontWeight, FontWeight.w700);
      expect(tester.getSize(find.byType(SizedBox).first), const Size(20, 20));
      expect(find.bySemanticsLabel('x'), findsNothing);
      handle.dispose();
    });

    testWidgets('a directional role is laid out left to right and mirrored '
        'once right to left', (tester) async {
      await tester.pumpWidget(
        host(
          Builder(builder: (c) => glyphs.build(c, RawGlyph.chevronEnd)),
          dir: TextDirection.rtl,
        ),
      );
      final text = find.text('>');
      expect(
        Directionality.of(tester.element(text)),
        TextDirection.ltr,
        reason: 'the engine does not mirror the bracket too',
      );
      expect(
        find.ancestor(of: text, matching: find.byType(Transform)),
        findsOneWidget,
      );
    });

    test('merges with other sets and compares by its characters', () {
      final again = RawGlyphs.text(const {
        RawGlyph.close: 'x',
        RawGlyph.chevronEnd: '>',
      }, style: const TextStyle(fontWeight: FontWeight.w700));
      expect(glyphs, again);
      expect(glyphs.hashCode, again.hashCode);
      expect(glyphs, isNot(RawGlyphs.text(const {RawGlyph.close: 'X'})));
      final merged = glyphs.merge(
        const RawGlyphs.icons({RawGlyph.close: IconData(0xe16a)}),
      );
      expect(merged.has(RawGlyph.chevronEnd), isTrue);
      expect(merged.roles, hasLength(2));
    });
  });

  group('RawCornerStyles', () {
    testWidgets('each corner takes its own style, start and end mirrored '
        'right to left', (tester) async {
      Future<List<String>> draw(TextDirection d) => pixelMap(
        tester,
        const Size(22, 16),
        (c) => c.drawPath(
          _corners.getOuterPath(
            const Rect.fromLTWH(1, 1, 20, 14),
            textDirection: d,
          ),
          Paint()..color = _ink,
        ),
        // The chamfer cuts its pixels exactly in half: a lighter key than the
        // ink counts them in.
        {'#': const Color(0xFF202020)},
      );
      // A chamfer at the top start, a notch at the top end, a stair at the
      // bottom end, the border's round at the bottom start.
      expect(await draw(TextDirection.ltr), [
        '......................',
        '......#########.......',
        '.....##########.......',
        '....###########.......',
        '...############.......',
        '..#############.......',
        '.##############.......',
        '.####################.',
        '.####################.',
        '.#################....',
        '.#################....',
        '..################....',
        '..#############.......',
        '...############.......',
        '.....##########.......',
        '......................',
      ]);
      expect(await draw(TextDirection.rtl), [
        '......................',
        '.......#########......',
        '.......##########.....',
        '.......###########....',
        '.......############...',
        '.......#############..',
        '.......##############.',
        '.####################.',
        '.####################.',
        '....#################.',
        '....#################.',
        '....################..',
        '.......#############..',
        '.......############...',
        '.......##########.....',
        '......................',
      ]);
    }, tags: 'goldens');

    test('a uniform border draws as 1.x: styles of the border\'s own style '
        'change nothing', () {
      const plain = RawCornerBorder(
        style: RawCornerStyle.bevel,
        borderRadius: BorderRadius.all(Radius.circular(8)),
      );
      const same = RawCornerBorder(
        style: RawCornerStyle.bevel,
        styles: RawCornerStyles(topStart: RawCornerStyle.bevel),
        borderRadius: BorderRadius.all(Radius.circular(8)),
      );
      const box = Rect.fromLTWH(0, 0, 80, 40);
      final a = plain.getOuterPath(box, textDirection: TextDirection.ltr);
      final b = same.getOuterPath(box, textDirection: TextDirection.ltr);
      for (final p in [
        const Offset(1, 1),
        const Offset(3, 3),
        const Offset(40, 1),
        const Offset(79, 39),
        const Offset(5, 5),
      ]) {
        expect(b.contains(p), a.contains(p), reason: '$p');
      }
    });

    test('lerps corner by corner, and lands on each end', () {
      const to = RawCornerBorder(
        borderRadius: BorderRadius.all(Radius.circular(6)),
      );
      expect(ShapeBorder.lerp(_corners, to, 0), same(_corners));
      expect(ShapeBorder.lerp(_corners, to, 1), same(to));
      final mid = ShapeBorder.lerp(_corners, to, .5)! as RawCornerBorder;
      const box = Rect.fromLTWH(0, 0, 40, 30);
      // How much of a corner's 6 px square each fills, by its points.
      int filled(RawCornerBorder b, Rect square) {
        final path = b.getOuterPath(box, textDirection: TextDirection.ltr);
        var n = 0;
        for (var y = square.top + .25; y < square.bottom; y += .5) {
          for (var x = square.left + .25; x < square.right; x += .5) {
            if (path.contains(Offset(x, y))) n++;
          }
        }
        return n;
      }

      // The top end goes from a notch (empty) to a round corner (most of
      // it), half way between at the middle.
      const topEnd = Rect.fromLTWH(34, 0, 6, 6);
      expect(filled(_corners, topEnd), 0);
      expect(filled(mid, topEnd), greaterThan(0));
      expect(filled(mid, topEnd), lessThan(filled(to, topEnd)));
      // The bottom start, round at both ends, does not move.
      const bottomStart = Rect.fromLTWH(0, 24, 6, 6);
      expect(filled(mid, bottomStart), filled(to, bottomStart));
      expect(mid.styles, isNotNull);
      expect(mid, isNot(_corners));
    });

    test('compares, copies and says its styles', () {
      expect(
        _corners,
        const RawCornerBorder(
          styles: RawCornerStyles(
            topStart: RawCornerStyle.bevel,
            topEnd: RawCornerStyle.notch,
            bottomEnd: RawCornerStyle.step,
          ),
          borderRadius: BorderRadius.all(Radius.circular(6)),
        ),
      );
      expect(
        _corners,
        isNot(_corners.copyWith(styles: const RawCornerStyles())),
      );
      expect(
        _corners.copyWith(side: const BorderSide()).styles,
        _corners.styles,
      );
      expect(_corners.scale(2).styles, _corners.styles);
      expect(_corners.inset(const EdgeInsets.all(1)).styles, _corners.styles);
      expect('$_corners', contains('topStart: bevel'));
      expect(const RawCornerStyles().isEmpty, isTrue);
    });

    test('start and end corners that differ need a text direction', () {
      expect(
        () => _corners.getOuterPath(const Rect.fromLTWH(0, 0, 40, 30)),
        throwsAssertionError,
      );
      const symmetric = RawCornerBorder(
        styles: RawCornerStyles(
          bottomStart: RawCornerStyle.notch,
          bottomEnd: RawCornerStyle.notch,
        ),
        borderRadius: BorderRadius.all(Radius.circular(6)),
      );
      expect(
        symmetric.getOuterPath(const Rect.fromLTWH(0, 0, 40, 30)),
        isA<Path>(),
      );
    });
  });

  group('RawDashedBorder', () {
    const dashed = RawDashedBorder(
      border: RoundedRectangleBorder(side: BorderSide(width: 2)),
      dashes: [4, 2],
    );

    testWidgets('dashes the side where the solid side would draw', (
      tester,
    ) async {
      expect(
        await pixelMap(
          tester,
          const Size(22, 12),
          (c) => dashed.paint(c, const Rect.fromLTWH(1, 1, 20, 10)),
          {'#': _ink},
        ),
        [
          '......................',
          '.###..####..####..###.',
          '.###..####..####..###.',
          '.##................##.',
          '......................',
          '......................',
          '.##................##.',
          '.##................##.',
          '.##................##.',
          '.#####..####..####.##.',
          '..####..####..####....',
          '......................',
        ],
      );
    }, tags: 'goldens');

    test('lays out, fills and clips as its border', () {
      const border = RoundedRectangleBorder(
        side: BorderSide(width: 3),
        borderRadius: BorderRadius.all(Radius.circular(8)),
      );
      const d = RawDashedBorder(border: border);
      const box = Rect.fromLTWH(0, 0, 60, 30);
      expect(d.side, border.side);
      expect(d.dimensions, border.dimensions);
      expect(
        d.getOuterPath(box).getBounds(),
        border.getOuterPath(box).getBounds(),
      );
      expect(
        d.getInnerPath(box).getBounds(),
        border.getInnerPath(box).getBounds(),
      );
      expect(d.copyWith(side: const BorderSide(width: 2)).side.width, 2);
      expect((d.scale(2) as RawDashedBorder).dashes, [8, 8]);
      expect(d, const RawDashedBorder(border: border));
      expect(d, isNot(const RawDashedBorder(border: border, dashes: [2, 2])));
    });

    test('lerps between dashes, and opens its gaps from a solid border', () {
      const a = RawDashedBorder(border: RoundedRectangleBorder());
      const b = RawDashedBorder(
        border: RoundedRectangleBorder(),
        dashes: [8, 2],
      );
      expect((ShapeBorder.lerp(a, b, .5)! as RawDashedBorder).dashes, [6, 3]);
      final from =
          ShapeBorder.lerp(const RoundedRectangleBorder(), a, .25)!
              as RawDashedBorder;
      expect(from.dashes, [4, 1]);
      final to =
          ShapeBorder.lerp(a, const RoundedRectangleBorder(), .5)!
              as RawDashedBorder;
      expect(to.dashes, [4, 2]);
      // An odd count repeats: [3] is [3, 3].
      const odd = RawDashedBorder(
        border: RoundedRectangleBorder(),
        dashes: [3],
      );
      expect((ShapeBorder.lerp(odd, a, .5)! as RawDashedBorder).dashes, [
        3.5,
        3.5,
      ]);
    });
  });

  group('RawLitEdge', () {
    const lit = RawLitEdge(highlight: _hi, shade: _sh, width: 2);

    testWidgets('lights the edge facing the light, from the start', (
      tester,
    ) async {
      Future<List<String>> draw(TextDirection d) => pixelMap(
        tester,
        const Size(14, 14),
        (c) => lit.paint(
          c,
          const Rect.fromLTWH(1, 1, 12, 12),
          const RoundedRectangleBorder(),
          textDirection: d,
        ),
        {'h': _hi, 's': _sh},
      );
      expect(await draw(TextDirection.ltr), [
        '..............',
        '.hhhhhhhhhhhs.',
        '.hhhhhhhhhhss.',
        '.hh........ss.',
        '.hh........ss.',
        '.hh........ss.',
        '.hh........ss.',
        '.hh........ss.',
        '.hh........ss.',
        '.hh........ss.',
        '.hh........ss.',
        '.hsssssssssss.',
        '.ssssssssssss.',
        '..............',
      ]);
      expect(await draw(TextDirection.rtl), [
        '..............',
        '.shhhhhhhhhhh.',
        '.sshhhhhhhhhh.',
        '.ss........hh.',
        '.ss........hh.',
        '.ss........hh.',
        '.ss........hh.',
        '.ss........hh.',
        '.ss........hh.',
        '.ss........hh.',
        '.ss........hh.',
        '.sssssssssssh.',
        '.sssssssssssh.',
        '..............',
      ]);
    }, tags: 'goldens');

    testWidgets('a spread blends the crossing; 0 draws the hard line', (
      tester,
    ) async {
      Future<List<String>> draw(RawLitEdge edge) => pixelMap(
        tester,
        const Size(14, 14),
        (c) => edge.paint(
          c,
          const Rect.fromLTWH(1, 1, 12, 12),
          const RoundedRectangleBorder(),
          textDirection: TextDirection.ltr,
        ),
        {'h': _hi, 's': _sh, 'm': const Color(0xFF800080)},
      );
      expect(
        await draw(
          // ignore: avoid_redundant_argument_values, 0 given as an app would
          const RawLitEdge(highlight: _hi, shade: _sh, width: 2, spread: 0),
        ),
        await draw(lit),
      );
      // Blended the whole way across: the crossing's purple reaches from
      // the lit corner's side to the shaded one's.
      expect(
        await draw(
          const RawLitEdge(highlight: _hi, shade: _sh, width: 2, spread: 1),
        ),
        [
          '..............',
          '.hhhhhmmmmmmm.',
          '.hhhhhmmmmmmm.',
          '.hh........mm.',
          '.hh........mm.',
          '.hm........mm.',
          '.hm........mm.',
          '.mm........mm.',
          '.mm........ss.',
          '.mm........ss.',
          '.mm........ss.',
          '.mmmmmmmmssss.',
          '.mmmmmmssssss.',
          '..............',
        ],
      );
      // Over half the way: a band of purple across the middle.
      expect(
        await draw(
          const RawLitEdge(highlight: _hi, shade: _sh, width: 2, spread: .5),
        ),
        [
          '..............',
          '.hhhhhhhhmmmm.',
          '.hhhhhhhhmmmm.',
          '.hh........mm.',
          '.hh........ms.',
          '.hh........ms.',
          '.hh........ss.',
          '.hh........ss.',
          '.hh........ss.',
          '.mm........ss.',
          '.mm........ss.',
          '.mmmmmsssssss.',
          '.mmmsssssssss.',
          '..............',
        ],
      );
    }, tags: 'goldens');

    test('lerps, fades in from nothing, and compares', () {
      const b = RawLitEdge(highlight: _sh, shade: _hi, width: 4, inside: false);
      final mid = RawLitEdge.lerp(lit, b, .5)!;
      expect(mid.width, 3);
      expect(mid.inside, isFalse);
      expect(RawLitEdge.lerp(null, lit, .5)!.highlight.a, closeTo(.5, .01));
      expect(RawLitEdge.lerp(null, null, .5), isNull);
      expect(lit, const RawLitEdge(highlight: _hi, shade: _sh, width: 2));
      expect(lit, isNot(b));
      expect(b.toDiagnosticsNode().toStringDeep(), contains('outside'));
      const soft = RawLitEdge(highlight: _hi, shade: _sh, width: 2, spread: 1);
      expect(RawLitEdge.lerp(lit, soft, .25)!.spread, .25);
      expect(RawLitEdge.lerp(null, soft, .5)!.spread, 1);
      expect(soft, isNot(lit));
      expect(soft.hashCode, isNot(lit.hashCode));
      expect(soft.toDiagnosticsNode().toStringDeep(), contains('spread: 1.0'));
      expect(lit.toDiagnosticsNode().toStringDeep(), isNot(contains('spread')));
    });
  });

  group('RawPattern', () {
    Future<List<String>> draw(WidgetTester tester, RawPatternKind kind) =>
        pixelMap(
          tester,
          const Size(14, 10),
          (c) => RawPattern(
            kind: kind,
            color: _ink,
            pitch: 4,
            angle: 0,
            weight: 2,
          ).paint(c, Path()..addRect(const Rect.fromLTWH(1, 1, 12, 8))),
          {'#': _ink},
        );

    testWidgets('lines, a crosshatch and dots on a grid from the area\'s '
        'corner', (tester) async {
      expect(await draw(tester, RawPatternKind.lines), [
        '..............',
        '.############.',
        '..............',
        '..............',
        '.############.',
        '.############.',
        '..............',
        '..............',
        '.############.',
        '..............',
      ]);
      expect(await draw(tester, RawPatternKind.crosshatch), [
        '..............',
        '.############.',
        '.#..##..##..#.',
        '.#..##..##..#.',
        '.############.',
        '.############.',
        '.#..##..##..#.',
        '.#..##..##..#.',
        '.############.',
        '..............',
      ]);
      expect(await draw(tester, RawPatternKind.dots), [
        '..............',
        '.#..##..##..#.',
        '..............',
        '..............',
        '.#..##..##..#.',
        '.#..##..##..#.',
        '..............',
        '..............',
        '.#..##..##..#.',
        '..............',
      ]);
    }, tags: 'goldens');

    testWidgets('runs at its angle, clipped to any outline', (tester) async {
      const diagonal = RawPattern(
        kind: RawPatternKind.lines,
        color: _ink,
        weight: 2,
      );
      expect(
        await pixelMap(
          tester,
          const Size(16, 16),
          (c) => diagonal.paint(
            c,
            Path()..addOval(const Rect.fromLTWH(1, 1, 14, 14)),
          ),
          {'#': _ink},
        ),
        [
          '................',
          '.........##.....',
          '..........##....',
          '...##......##...',
          '...###......##..',
          '....###.....##..',
          '.....###.....##.',
          '......###.......',
          '.......###......',
          '.##.....###.....',
          '.##......###....',
          '..##......###...',
          '...##......##...',
          '....##..........',
          '.....##.........',
          '................',
        ],
      );
    }, tags: 'goldens');

    test('lerps and compares', () {
      const a = RawPattern(kind: RawPatternKind.lines, color: _ink);
      const b = RawPattern(
        kind: RawPatternKind.dots,
        color: _ink,
        pitch: 10,
        angle: 0,
        weight: 3,
      );
      final mid = RawPattern.lerp(a, b, .5)!;
      expect(mid.pitch, 8);
      expect(mid.weight, 2);
      expect(mid.angle, closeTo(math.pi / 8, 1e-9));
      expect(mid.kind, RawPatternKind.dots);
      expect(RawPattern.lerp(a, b, .4)!.kind, RawPatternKind.lines);
      expect(RawPattern.lerp(null, a, 0)!.color.a, 0);
      expect(a, const RawPattern(kind: RawPatternKind.lines, color: _ink));
      expect(
        a.hashCode,
        const RawPattern(kind: RawPatternKind.lines, color: _ink).hashCode,
      );
    });
  });

  group('RawPatternDecoration', () {
    const decoration = RawPatternDecoration(
      pattern: RawPattern(kind: RawPatternKind.dots, color: _ink, weight: 2),
      shape: CircleBorder(side: BorderSide(width: 3)),
      color: Color(0xFFFFE066),
    );

    test('lays out as its shape and takes taps inside it only', () {
      expect(decoration.padding, const EdgeInsets.all(3));
      expect(
        decoration.hitTest(const Size(40, 40), const Offset(20, 20)),
        isTrue,
      );
      expect(
        decoration.hitTest(const Size(40, 40), const Offset(1, 1)),
        isFalse,
      );
      expect(
        decoration
            .getClipPath(const Rect.fromLTWH(0, 0, 40, 40), TextDirection.ltr)
            .contains(const Offset(1, 1)),
        isFalse,
      );
    });

    testWidgets('fills, patterns and strokes its shape in a box', (
      tester,
    ) async {
      await tester.pumpWidget(
        const Center(
          child: DecoratedBox(
            decoration: decoration,
            child: SizedBox(width: 40, height: 40),
          ),
        ),
      );
      expect(
        find.byType(DecoratedBox),
        paints
          ..path(color: const Color(0xFFFFE066))
          ..circle(color: _ink),
      );
    });

    test('lerps with another, and compares', () {
      const b = RawPatternDecoration(
        pattern: RawPattern(kind: RawPatternKind.dots, color: _ink, weight: 4),
        shape: CircleBorder(side: BorderSide(width: 3)),
        color: Color(0xFFFFE066),
      );
      final mid = Decoration.lerp(decoration, b, .5)! as RawPatternDecoration;
      expect(mid.pattern.weight, 3);
      expect(decoration, isNot(b));
      expect(
        decoration,
        const RawPatternDecoration(
          pattern: RawPattern(
            kind: RawPatternKind.dots,
            color: _ink,
            weight: 2,
          ),
          shape: CircleBorder(side: BorderSide(width: 3)),
          color: Color(0xFFFFE066),
        ),
      );
    });
  });
}
