// The print's own options (ComicThemeData.pen, screen, print and focusForm; a balloon's form, a burst's points and
// lettering's contour and slant): each a value with copyWith, lerp and ==, Comic's own the default, and each drawn on
// a few parts by day and by night in the option sheets (test/goldens/options).
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter_test/flutter_test.dart';
import 'package:comic_ui/comic_ui.dart';

import 'gallery_support.dart' show loadBundledFonts;
import 'support.dart' show loadComicFonts;

ComicThemeData _own(Brightness mode) => ComicThemeData(brightness: mode);

/// One row of the sheet: its name and the theme its parts wear.
typedef _Row = (String, ComicThemeData Function(ComicThemeData own));

Widget _sheet(
  Brightness mode,
  List<_Row> rows,
  List<Widget> Function(BuildContext context) parts,
) => ComicApp(
  debugShowCheckedModeBanner: false,
  theme: _own(Brightness.light),
  darkTheme: _own(Brightness.dark),
  brightness: mode,
  home: Builder(
    builder: (context) {
      final own = ComicTheme.of(context);
      return ColoredBox(
        color: own.colors.background,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (final (name, theme) in rows)
                Padding(
                  padding: const EdgeInsets.only(bottom: 18),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(
                        width: 150,
                        child: Text(name, style: own.type.label),
                      ),
                      Expanded(
                        child: ComicTheme(
                          data: theme(own),
                          child: Builder(
                            builder: (context) => Wrap(
                              spacing: 20,
                              runSpacing: 12,
                              crossAxisAlignment: WrapCrossAlignment.center,
                              children: parts(context),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      );
    },
  ),
);

Future<void> _shot(
  WidgetTester tester,
  String name,
  Brightness mode,
  Widget sheet, {
  double height = 640,
  Future<void> Function()? before,
}) async {
  tester.view.physicalSize = Size(2000, height * 2);
  tester.view.devicePixelRatio = 2;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(sheet);
  await before?.call();
  await tester.pumpAndSettle();
  expect(tester.takeException(), isNull);
  await expectLater(
    find.byType(WidgetsApp).first,
    matchesGoldenFile('goldens/options/${name}_${mode.name}.png'),
  );
}

final bool _noGoldens =
    !autoUpdateGoldenFiles && !Directory('test/goldens/options').existsSync();

void main() {
  setUpAll(() async {
    await loadComicFonts();
    await loadBundledFonts();
  });

  group('the options are values', () {
    test("Comic's own are the defaults", () {
      final t = ComicThemeData();
      expect(t.pen, ComicPen.technical);
      expect(t.screen, const ComicDots());
      expect(t.print, const ComicPrint());
      expect(t.focusForm, ComicFocusForm.pop);
      expect(t.stroke, 2.5);
      expect(t.depth, 1);
    });

    test('a pen sets the weight and a print the depth', () {
      final t = ComicThemeData(
        pen: const ComicPen(kind: ComicPenKind.brush, weight: 3.5),
        print: const ComicPrint(depth: 1.4),
      );
      expect(t.stroke, 3.5);
      expect(t.depth, 1.4);
      expect(t.borderWidth(), 3.5);
      expect(t.copyWith(), t);
      expect(t.copyWith().hashCode, t.hashCode);
      expect(t, isNot(ComicThemeData()));
    });

    test('copyWith, lerp and == on each option', () {
      const a = ComicPen(weight: 2);
      const b = ComicPen(kind: ComicPenKind.nib, weight: 4, seed: 3);
      expect(a.copyWith(), a);
      expect(a.copyWith(kind: ComicPenKind.nib, weight: 4, seed: 3), b);
      expect(ComicPen.lerp(a, b, .5).weight, 3);
      expect(ComicPen.lerp(a, b, .25).kind, ComicPenKind.technical);
      expect(ComicPen.lerp(a, b, .75).kind, ComicPenKind.nib);

      const dots = ComicDots(), fine = ComicDots(pitch: 5, radius: 1.2);
      final mid = ComicScreen.lerp(dots, fine, .5) as ComicDots;
      expect(mid.pitch, 7);
      expect(mid.radius, closeTo(1.7, 1e-9));
      expect(ComicScreen.lerp(dots, ComicScreen.flat, .75), ComicScreen.flat);
      expect(const ComicLines(), const ComicLines());
      expect(const ComicCrosshatch(pitch: 5), isNot(const ComicCrosshatch()));

      const p = ComicPrint();
      const q = ComicPrint(
        toward: AlignmentDirectional.bottomStart,
        depth: 2,
        misregister: Offset(2, -2),
      );
      expect(p.copyWith(depth: 2).depth, 2);
      final half = ComicPrint.lerp(p, q, .5);
      expect(half.toward, AlignmentDirectional.bottomCenter);
      expect(half.misregister, const Offset(1, -1));

      final own = ComicThemeData();
      final other = own.copyWith(
        pen: b,
        screen: fine,
        print: q,
        focusForm: ComicFocusForm.ring,
      );
      expect(ComicThemeData.lerp(own, other, 0), same(own));
      expect(ComicThemeData.lerp(own, other, 1), same(other));
      final between = ComicThemeData.lerp(own, other, .6);
      expect(between.focusForm, ComicFocusForm.ring);
      expect(between.pen.kind, ComicPenKind.nib);
    });

    test('a print falls toward the end, mirrored right to left', () {
      const print = ComicPrint();
      expect(print.step(3, TextDirection.ltr), const Offset(3, 3));
      expect(print.step(3, TextDirection.rtl), const Offset(-3, 3));
      const up = ComicPrint(toward: AlignmentDirectional.topStart);
      expect(up.step(2, TextDirection.ltr), const Offset(-2, -2));
    });

    test('every pen inks closed and open paths, any screen any box', () {
      final recorder = ui.PictureRecorder();
      final canvas = Canvas(recorder);
      final box = Path()
        ..addRRect(RRect.fromLTRBR(0, 0, 120, 60, const Radius.circular(12)));
      final line = Path()
        ..moveTo(0, 0)
        ..lineTo(80, 30);
      for (final kind in ComicPenKind.values) {
        final pen = ComicPen(kind: kind, seed: 2);
        pen.paintPath(canvas, box, const Color(0xff000000), 3);
        pen.paintPath(canvas, line, const Color(0x80000000), 3);
        pen.paintPath(canvas, Path(), const Color(0xff000000), 3);
      }
      for (final screen in const <ComicScreen>[
        ComicDots(),
        ComicLines(),
        ComicCrosshatch(),
        ComicStipple(),
        ComicScreen.flat,
      ]) {
        screen.paint(
          canvas,
          const Rect.fromLTWH(0, 0, 90, 40),
          const Color(0xff336699),
          dpr: 2,
        );
        screen.paint(canvas, Rect.zero, const Color(0xff336699));
      }
      recorder.endRecording().dispose();
    });

    test('a balloon border holds its body and its tail', () {
      for (final form in ComicBalloonForm.values) {
        for (final tail in ComicTail.values) {
          for (final direction in TextDirection.values) {
            final border = ComicBalloonBorder(
              form: form,
              tail: tail,
              side: const BorderSide(width: 2.5),
            );
            const rect = Rect.fromLTWH(0, 0, 220, 110);
            final path = border.getOuterPath(rect, textDirection: direction);
            final body = border.dimensions.resolve(direction).deflateRect(rect);
            expect(
              path.contains(body.center),
              isTrue,
              reason: '${form.name} ${tail.name}',
            );
            expect(border.copyWith(), border);
            expect(
              ShapeBorder.lerp(border, border.copyWith(radius: 8), .5),
              isA<ComicBalloonBorder>(),
            );
          }
        }
      }
    });
  });

  group('the options on parts', () {
    testWidgets('a misregistered print and a brush pen leave a part whole', (
      tester,
    ) async {
      await tester.pumpWidget(
        _sheet(
          Brightness.light,
          [
            (
              'pulp',
              (own) => own.copyWith(
                pen: ComicPen.brush,
                print: const ComicPrint(
                  misregister: Offset(1.5, -1),
                  depth: 1.4,
                ),
              ),
            ),
          ],
          (context) => [
            ComicButton.filled(onPressed: () {}, child: const Text('Save')),
            ComicChip(const Text('Weekly'), onPressed: () {}),
          ],
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      await tester.tap(find.text('SAVE'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });

    testWidgets('a ring focus does not lift the part', (tester) async {
      final node = FocusNode();
      addTearDown(node.dispose);
      final strategy = FocusManager.instance.highlightStrategy;
      addTearDown(() => FocusManager.instance.highlightStrategy = strategy);
      await tester.pumpWidget(
        _sheet(
          Brightness.light,
          [('ring', (own) => own.copyWith(focusForm: ComicFocusForm.ring))],
          (context) => [
            ComicButton(
              onPressed: () {},
              focusNode: node,
              child: const Text('Save'),
            ),
          ],
        ),
      );
      final at = tester.getTopLeft(find.text('SAVE'));
      FocusManager.instance.highlightStrategy =
          FocusHighlightStrategy.alwaysTraditional;
      node.requestFocus();
      await tester.pumpAndSettle();
      expect(tester.getTopLeft(find.text('SAVE')), at);
      expect(tester.takeException(), isNull);
    });
  });

  for (final mode in Brightness.values) {
    testWidgets(
      '${mode.name}: pens',
      (tester) async {
        await _shot(
          tester,
          'pens',
          mode,
          _sheet(
            mode,
            [
              for (final kind in ComicPenKind.values)
                (
                  kind.name,
                  (own) => own.copyWith(
                    pen: ComicPen(
                      kind: kind,
                      weight: kind == ComicPenKind.technical ? null : 3,
                    ),
                  ),
                ),
            ],
            (context) => [
              ComicButton(onPressed: () {}, child: const Text('Save')),
              const SizedBox(
                width: 200,
                child: ComicPanel(compact: true, child: Text('A panel')),
              ),
              const ComicBalloon(
                Text('Back in five.'),
                reserveTailSpace: false,
                tail: ComicTail.none,
              ),
            ],
          ),
          height: 470,
        );
      },
      tags: const ['goldens'],
      skip: _noGoldens,
    );

    testWidgets(
      '${mode.name}: screens',
      (tester) async {
        await _shot(
          tester,
          'screens',
          mode,
          _sheet(
            mode,
            [
              for (final (name, screen) in const <(String, ComicScreen)>[
                ('dots', ComicDots()),
                ('fine dots', ComicDots(pitch: 5, radius: 1.2)),
                ('lines', ComicLines()),
                ('crosshatch', ComicCrosshatch()),
                ('stipple', ComicStipple()),
                ('flat', ComicScreen.flat),
              ])
                (name, (own) => own.copyWith(screen: screen)),
            ],
            (context) => [
              SizedBox(
                width: 160,
                height: 54,
                child: ComicBenDay(
                  color: ComicTheme.of(context).colors.dotTint,
                ),
              ),
              const SizedBox(width: 220, child: ComicBar(value: 4, of: 6)),
              const ComicSparkline(
                semanticLabel: 'Sales',
                values: [3, 5, 4, 8, 6, 9, 7, 11],
                width: 180,
                height: 54,
              ),
            ],
          ),
          height: 600,
        );
      },
      tags: const ['goldens'],
      skip: _noGoldens,
    );

    testWidgets(
      '${mode.name}: prints',
      (tester) async {
        await _shot(
          tester,
          'prints',
          mode,
          _sheet(
            mode,
            [
              ("Comic's own", (own) => own),
              (
                'deep, to the start',
                (own) => own.copyWith(
                  print: const ComicPrint(
                    depth: 1.6,
                    toward: AlignmentDirectional.bottomStart,
                  ),
                ),
              ),
              (
                'red plate, slip',
                (own) => own.copyWith(
                  print: ComicPrint(
                    plate: own.colors.drama,
                    misregister: const Offset(1.5, -1),
                  ),
                ),
              ),
              (
                'no plate',
                (own) => own.copyWith(print: const ComicPrint(depth: 0)),
              ),
            ],
            (context) => [
              ComicButton.filled(onPressed: () {}, child: const Text('Send')),
              ComicButton(onPressed: () {}, child: const Text('Save')),
              const SizedBox(
                width: 200,
                child: ComicPanel(compact: true, child: Text('A panel')),
              ),
            ],
          ),
          height: 420,
        );
      },
      tags: const ['goldens'],
      skip: _noGoldens,
    );

    for (final form in ComicFocusForm.values) {
      for (final (i, part) in const ['button', 'field', 'chip'].indexed) {
        testWidgets(
          '${mode.name}: focus ${form.name} on a $part',
          (tester) async {
            final nodes = [for (var n = 0; n < 3; n++) FocusNode()];
            for (final n in nodes) {
              addTearDown(n.dispose);
            }
            final strategy = FocusManager.instance.highlightStrategy;
            addTearDown(
              () => FocusManager.instance.highlightStrategy = strategy,
            );
            await _shot(
              tester,
              'focus_${form.name}_$part',
              mode,
              _sheet(
                mode,
                [(form.name, (own) => own.copyWith(focusForm: form))],
                (context) => [
                  ComicButton(
                    onPressed: () {},
                    focusNode: nodes[0],
                    child: const Text('Save'),
                  ),
                  SizedBox(
                    width: 220,
                    child: ComicTextField(
                      hintText: 'Title',
                      focusNode: nodes[1],
                    ),
                  ),
                  ComicChip(
                    const Text('Weekly'),
                    onPressed: () {},
                    focusNode: nodes[2],
                  ),
                ],
              ),
              height: 110,
              before: () async {
                FocusManager.instance.highlightStrategy =
                    FocusHighlightStrategy.alwaysTraditional;
                nodes[i].requestFocus();
                await tester.pumpAndSettle();
              },
            );
          },
          tags: const ['goldens'],
          skip: _noGoldens,
        );
      }
    }

    testWidgets(
      '${mode.name}: balloons, bursts and lettering',
      (tester) async {
        await _shot(
          tester,
          'balloons',
          mode,
          _sheet(
            mode,
            [('forms', (own) => own)],
            (context) => [
              for (final form in ComicBalloonForm.values)
                ComicBalloon(Text('A ${form.name} balloon.'), form: form),
              const SizedBox(
                width: 150,
                height: 130,
                child: ComicBurst(number: '12', spikiness: .12),
              ),
              const SizedBox(
                width: 150,
                height: 130,
                child: ComicBurst(number: '12'),
              ),
              const SizedBox(
                width: 150,
                height: 130,
                child: ComicBurst(number: '12', points: 20, spikiness: .5),
              ),
              ComicLettering(
                'Kapow!',
                size: 44,
                fill: ComicTheme.of(context).colors.caption,
                style: ComicLetteringStyle.sfx,
              ),
              ComicLettering(
                'Kapow!',
                size: 44,
                fill: ComicTheme.of(context).colors.caption,
                style: ComicLetteringStyle.sfx,
                outline: BorderSide(
                  width: 3.5,
                  color: ComicTheme.of(context).colors.drama,
                ),
                slant: .22,
              ),
            ],
          ),
          height: 520,
        );
      },
      tags: const ['goldens'],
      skip: _noGoldens,
    );
  }
}
