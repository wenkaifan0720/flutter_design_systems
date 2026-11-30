// Sketch draws by hand: every line wanders, every circle is one stroke
// carried past its start, Lucide's icons are redrawn from their strokes, and
// none of it shimmers. SketchEffects.plain is the ruler.
import 'package:flutter/gestures.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:sketch_ui/sketch_parts.dart';

import 'support/host.dart';
import 'support/pixels.dart';

// The points along [path], every [step] px.
List<Offset> _along(Path path, {double step = 2}) => [
  for (final m in path.computeMetrics())
    for (var d = 0.0; d <= m.length; d += step)
      m.getTangentForOffset(d)!.position,
];

double _farthestFrom(Path path, double y) =>
    _along(path).map((p) => (p.dy - y).abs()).reduce((a, b) => a > b ? a : b);

Future<List<int>> _shot(WidgetTester tester, GlobalKey key) async =>
    (await Shot.of(tester, key)).bytes.buffer.asUint8List().toList();

SketchThemeData _fx(SketchEffects effects) =>
    SketchThemeData.light().copyWith(effects: effects);

void main() {
  group('the pencil', () {
    test('a long line wanders; at wobble 0 it is ruled', () {
      final hand = Path();
      SketchPencil.stroke(
        hand,
        SketchRandom(3),
        const Offset(0, 50),
        const Offset(400, 50),
        SketchMetrics.maxWobble,
        0,
      );
      expect(_farthestFrom(hand, 50), greaterThan(0.8));
      expect(
        _farthestFrom(hand, 50),
        lessThanOrEqualTo(SketchMetrics.maxWobble * 1.6),
      );
      final ruled = Path();
      SketchPencil.stroke(
        ruled,
        SketchRandom(3),
        const Offset(0, 50),
        const Offset(400, 50),
        0,
        0,
      );
      expect(_farthestFrom(ruled, 50), lessThan(1e-6));
    });

    test('the same stream draws the same line, and moves on as it did', () {
      Path draw(SketchRandom r) {
        final p = Path();
        SketchPencil.stroke(p, r, Offset.zero, const Offset(300, 0), 2, 1);
        SketchPencil.stroke(
          p,
          r,
          const Offset(300, 0),
          const Offset(300, 200),
          2,
          1,
        );
        return p;
      }

      final a = _along(draw(SketchRandom(9)));
      final b = _along(draw(SketchRandom(9)));
      expect(a, b);
    });

    test('a circle is one stroke run past its start, its fill off it', () {
      const oval = Rect.fromLTWH(0, 0, 40, 40);
      final hand = SketchPencil.circle(5, oval, wobble: 1.2);
      final turn = hand.computeMetrics().fold<double>(
        0,
        (s, m) => s + m.length,
      );
      expect(
        turn,
        greaterThan(40 * 3.14159 * 1.02),
        reason: 'runs on past its start',
      );
      final ends = _along(hand);
      expect(
        (ends.first - ends.last).distance,
        greaterThan(0.05),
        reason: 'never quite closes',
      );
      final disc = SketchPencil.disc(5, oval, wobble: 1.2).getBounds();
      expect(disc, isNot(oval));
      expect(disc.center.dx, closeTo(20, 1.2));
      expect(
        SketchPencil.circle(5, oval, wobble: 1.2),
        same(hand),
        reason: 'kept per seed and size',
      );
    });

    test('at wobble 0 a circle is true', () {
      const oval = Rect.fromLTWH(0, 0, 40, 40);
      final ruled = SketchPencil.circle(5, oval, wobble: 0);
      expect(ruled.getBounds(), oval);
      for (final p in _along(ruled)) {
        expect((p - oval.center).distance, closeTo(20, 0.05));
      }
      expect(SketchPencil.disc(5, oval, wobble: 0).getBounds(), oval);
    });

    test('a circle from a start angle begins there', () {
      const oval = Rect.fromLTWH(0, 0, 40, 40);
      for (final wobble in [0.0, 1.0]) {
        final first = _along(
          SketchPencil.circle(1, oval, wobble: wobble, start: -1.5707963),
        ).first;
        expect(first.dx, closeTo(20, 1.5));
        expect(first.dy, closeTo(0, 1.5));
      }
    });
  });

  group('no shimmer', () {
    testWidgets(
      'a field, a divider and a bar draw the same lines on a rebuild and a hover',
      (tester) async {
        final key = GlobalKey();
        Widget page() => RepaintBoundary(
          key: key,
          child: const SizedBox(
            width: 320,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                SketchTextField(hintText: 'Title'),
                SizedBox(height: 12),
                SketchDivider(seed: 2),
                SizedBox(height: 12),
                SketchProgressBar(value: 0.4),
              ],
            ),
          ),
        );
        await pumpSketch(tester, page());
        final first = await _shot(tester, key);
        await pumpSketch(tester, page());
        expect(await _shot(tester, key), first, reason: 'a rebuild');
        final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
        await mouse.addPointer(
          location: tester.getCenter(find.byType(SketchDivider)),
        );
        await tester.pumpAndSettle();
        expect(await _shot(tester, key), first, reason: 'a pointer over it');
        await mouse.removePointer();
      },
    );
  });

  group('SketchIcon', () {
    test(
      'every SketchIcons glyph is drawn by hand, and Lucide\'s Dir names too',
      () {
        expect(SketchIcons.all, hasLength(greaterThanOrEqualTo(100)));
        for (final e in SketchIcons.all.entries) {
          expect(SketchIcon.drawsByHand(e.value), isTrue, reason: e.key);
        }
        expect(SketchIcon.drawsByHand(LucideIcons.chevronLeftDir), isTrue);
        expect(
          SketchIcon.drawsByHand(
            const IconData(0xe000, fontFamily: 'MaterialIcons'),
          ),
          isFalse,
        );
        expect(
          SketchIcon.drawsByHand(LucideIcons.zap),
          isFalse,
          reason: 'not in the set',
        );
      },
    );

    testWidgets(
      'one drawn by hand paints strokes; any other icon draws as given',
      (tester) async {
        await pumpSketch(
          tester,
          const Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              SketchIcon(SketchIcons.calendar, semanticLabel: 'Pick a date'),
              SketchIcon(LucideIcons.zap),
            ],
          ),
        );
        final hand = find.byIcon(SketchIcons.calendar);
        expect(hand, findsOneWidget, reason: 'an Icon to a finder');
        expect(
          find.descendant(of: hand, matching: find.byType(RichText)),
          findsNothing,
        );
        expect(
          find.descendant(of: hand, matching: find.byType(CustomPaint)),
          findsOneWidget,
        );
        expect(
          find.descendant(
            of: find.byIcon(LucideIcons.zap),
            matching: find.byType(RichText),
          ),
          findsOneWidget,
        );
        expect(find.bySemanticsLabel('Pick a date'), findsOneWidget);
        final side = tester.getSize(hand);
        expect(side.width, side.height);
        expect(side.width, greaterThan(0));
      },
    );

    testWidgets('a Dir icon turns right to left; a plain one keeps its way', (
      tester,
    ) async {
      final key = GlobalKey();
      Future<List<int>> shot(IconData icon, TextDirection d) async {
        await pumpSketch(
          tester,
          RepaintBoundary(key: key, child: SketchIcon(icon, size: 32)),
          direction: d,
        );
        return _shot(tester, key);
      }

      expect(
        await shot(LucideIcons.arrowLeftDir, TextDirection.ltr),
        isNot(await shot(LucideIcons.arrowLeftDir, TextDirection.rtl)),
      );
      expect(
        await shot(SketchIcons.arrowLeft, TextDirection.ltr),
        await shot(SketchIcons.arrowLeft, TextDirection.rtl),
      );
    });

    testWidgets("plain draws Lucide's exact outline, full the hand's", (
      tester,
    ) async {
      final key = GlobalKey();
      Future<List<int>> shot(SketchEffects fx) async {
        await pumpSketch(
          tester,
          RepaintBoundary(
            key: key,
            child: const SketchIcon(SketchIcons.search, size: 48),
          ),
          theme: _fx(fx),
        );
        return _shot(tester, key);
      }

      final plain = await shot(SketchEffects.plain);
      final full = await shot(SketchEffects.full);
      expect(full, isNot(plain));
      expect(
        await shot(SketchEffects.full),
        full,
        reason: 'the same lines again',
      );
    });
  });
}
