// The border prototype's proofs: every frame's and every trim's brass
// marks hold 3:1 on the fill they sit on, in every lacquer by night and by
// day; the words on a card, a dialog and a sheet keep 4.5:1 against the
// brightest pixel round them, frame and all; and a small part's trim stays
// in a band at its rim, clear of where its words stand.
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lacquer_ui/lacquer_ui.dart';
// ignore: implementation_imports
import 'package:lacquer_ui/src/lacquer/internal/border.dart';
// ignore: implementation_imports
import 'package:lacquer_ui/src/lacquer/internal/paint.dart';

double _contrast(Color a, Color b) {
  final x = a.computeLuminance(), y = b.computeLuminance();
  return (x > y ? x + 0.05 : y + 0.05) / (x > y ? y + 0.05 : x + 0.05);
}

Color _brass(LacquerColors c, double t) {
  final s = brassStops(c);
  if (t <= s[1]) {
    return Color.lerp(c.metalLight, c.metal, (t - s[0]) / (s[1] - s[0]))!;
  }
  return Color.lerp(c.metal, c.metalDark, (t - s[1]) / (s[2] - s[1]))!;
}

const _clear = Color(0x00000000);

// How far in from its part's own outline a point lies: a rectangle's edges,
// a row's top and bottom, a disc's rim, a capsule's rim.
int _depth(TrimShape shape, double x, double y, int w, int h) {
  switch (shape) {
    case TrimShape.rules:
      return math.min(y, h - y).floor();
    case TrimShape.circle:
      final rad = math.min(w, h) / 2;
      return (rad - (Offset(x, y) - Offset(w / 2, h / 2)).distance).floor();
    case TrimShape.capsule:
      final rad = h / 2;
      final cx = x.clamp(rad, w - rad);
      return (rad - (Offset(x, y) - Offset(cx, rad)).distance).floor();
    case _:
      return [x, y, w - x, h - y].reduce(math.min).floor();
  }
}

Widget _words(List<String> lines) => Column(
  crossAxisAlignment: CrossAxisAlignment.start,
  mainAxisSize: MainAxisSize.min,
  children: [
    for (final l in lines)
      Padding(
        padding: const EdgeInsets.only(bottom: 6),
        child: Text(l, style: const TextStyle(color: _clear, fontSize: 16)),
      ),
  ],
);

// The lowest contrast between [ink] and any pixel within four of each of
// [lines]' boxes, the words themselves painted clear.
Future<double> _worstBesideWords(
  WidgetTester tester,
  Widget surface,
  LacquerThemeData theme,
  List<String> lines,
  Size size,
) async {
  const key = ValueKey('shot');
  await tester.pumpWidget(
    Directionality(
      textDirection: TextDirection.ltr,
      child: LacquerTheme(
        data: theme,
        child: Center(
          child: RepaintBoundary(
            key: key,
            child: ColoredBox(
              color: theme.colors.ground,
              child: SizedBox.fromSize(
                size: size,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: surface,
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );
  await tester.pump();
  final origin = tester.getTopLeft(find.byKey(key));
  final boundary = tester.renderObject<RenderRepaintBoundary>(find.byKey(key));
  final image = (await tester.runAsync(() => boundary.toImage()))!;
  final bytes = (await tester.runAsync(
    () => image.toByteData(format: ui.ImageByteFormat.rawRgba),
  ))!;
  final w = image.width, h = image.height;
  image.dispose();
  var worst = double.infinity;
  for (final l in lines) {
    final box = tester.getRect(find.text(l)).shift(-origin).inflate(4);
    for (
      var y = math.max(0, box.top.floor());
      y < math.min(h, box.bottom.ceil());
      y++
    ) {
      for (
        var x = math.max(0, box.left.floor());
        x < math.min(w, box.right.ceil());
        x++
      ) {
        final i = 4 * (y * w + x);
        final px = Color.fromARGB(
          255,
          bytes.getUint8(i),
          bytes.getUint8(i + 1),
          bytes.getUint8(i + 2),
        );
        worst = math.min(worst, _contrast(theme.colors.ink, px));
      }
    }
  }
  return worst;
}

void main() {
  final lines = ['Now reading', 'The Age of Innocence', '17 of 24 chapters'];

  for (final name in LacquerThemeData.presets) {
    for (final b in Brightness.values) {
      final c = LacquerColors.preset(name, b);
      test('frame and trim marks hold 3:1 in $name by ${b.name}', () {
        final pairs = <String, (Color, Color)>{
          'frame on a card': (c.metal, c.surface),
          'frame on a dialog or sheet': (c.metal, c.raised),
          'band under the title': (c.metal, c.ground),
          'speed lines cut in the tablet': (c.surface, c.metal),
          'button filet on lacquer': (c.metal, c.ground),
          'primary filet on brass (edge)': (c.inlayOnMetal, _brass(c, 0.1)),
          'primary filet on brass (middle)': (c.inlayOnMetal, _brass(c, 0.5)),
          'field équerres on the well': (c.metal, c.sunk),
          'chip pins at rest': (c.metal, c.ground),
          'chosen chip pins on brass': (c.inlayOnMetal, _brass(c, 0.15)),
          'chosen tab arch on lacquer': (c.lineOnLacquer, c.lacquer),
          'chosen segment pins on lacquer': (c.lineOnLacquer, c.lacquer),
          'radio ticks on the well': (c.metal, c.sunk),
          'switch clasp on ebony': (c.metal, c.ebony),
          'switch clasp on shagreen': (c.ebony, c.shagreen),
          'row rules on a list': (c.metal, c.surface),
          'menu and toast équerres': (c.metal, c.raised),
          'slider end-stops': (c.metal, c.ground),
        };
        final failed = <String>[];
        for (final MapEntry(key: what, value: (mark, fill)) in pairs.entries) {
          final r = _contrast(mark, fill);
          // ignore: avoid_print
          print('MARK $name ${b.name} $what ${r.toStringAsFixed(2)}');
          if (r < 3) failed.add('$what ${r.toStringAsFixed(2)}');
        }
        expect(failed, isEmpty, reason: '$name ${b.name}');
      });

      for (final frame in LacquerFrame.values) {
        final theme = LacquerThemeData.preset(
          name,
          b,
          ornament: LacquerOrnament.full.copyWith(frame: frame),
        );
        testWidgets(
          'words clear of the ${frame.name} frame in $name by ${b.name}',
          (tester) async {
            tester.view.physicalSize = const Size(800, 800);
            tester.view.devicePixelRatio = 1;
            addTearDown(tester.view.reset);
            final results = <String, double>{
              'card': await _worstBesideWords(
                tester,
                LacquerCard(child: _words(lines)),
                theme,
                lines,
                const Size(390, 220),
              ),
              'quiet card': await _worstBesideWords(
                tester,
                LacquerCard(
                  ornament: LacquerCardOrnament.quiet,
                  child: _words(lines),
                ),
                theme,
                lines,
                const Size(390, 220),
              ),
              'dialog': await _worstBesideWords(
                tester,
                LacquerPanel(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(28, 32, 28, 24),
                    child: _words(lines),
                  ),
                ),
                theme,
                lines,
                const Size(390, 240),
              ),
              'sheet': await _worstBesideWords(
                tester,
                LacquerPanel(
                  foot: false,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(28, 40, 28, 24),
                    child: _words(lines),
                  ),
                ),
                theme,
                lines,
                const Size(390, 240),
              ),
            };
            for (final MapEntry(key: what, value: r) in results.entries) {
              // ignore: avoid_print
              print(
                'WORDS ${frame.name} $name ${b.name} $what ${r.toStringAsFixed(2)}',
              );
              expect(r, greaterThanOrEqualTo(4.5), reason: what);
            }
          },
        );
      }
    }
  }

  // Each trim at the size its part has: its deepest mark stands no more
  // than seven in from the rim, so words, which stand further in, are
  // never under it.
  final parts = <(String, TrimShape, Size)>[
    ('button', TrimShape.filet, const Size(120, 40)),
    ('wide button', TrimShape.filet, const Size(320, 48)),
    ('field', TrimShape.brackets, const Size(320, 48)),
    ('checkbox', TrimShape.pins, const Size(22, 22)),
    ('menu', TrimShape.brackets, const Size(240, 160)),
    ('chip', TrimShape.pins, const Size(88, 32)),
    ('radio', TrimShape.circle, const Size(22, 22)),
    ('switch', TrimShape.capsule, const Size(52, 30)),
    ('row', TrimShape.rules, const Size(360, 56)),
    ('tab', TrimShape.arch, const Size(96, 34)),
  ];
  for (final level in LacquerTrim.values) {
    for (final (what, shape, size) in parts) {
      testWidgets('${level.name} trim on a $what keeps to its rim', (
        tester,
      ) async {
        final recorder = ui.PictureRecorder();
        paintTrim(
          Canvas(recorder),
          Offset.zero & size,
          level,
          const Color(0xFFFFFFFF),
          shape: shape,
        );
        final picture = recorder.endRecording();
        final image = picture.toImageSync(
          size.width.ceil(),
          size.height.ceil(),
        );
        picture.dispose();
        final bytes = (await tester.runAsync(
          () => image.toByteData(format: ui.ImageByteFormat.rawRgba),
        ))!;
        final w = image.width, h = image.height;
        image.dispose();
        var deepest = 0, marks = 0;
        for (var y = 0; y < h; y++) {
          for (var x = 0; x < w; x++) {
            if (bytes.getUint8(4 * (y * w + x) + 3) < 26) continue;
            marks++;
            final depth = _depth(shape, x + 0.5, y + 0.5, w, h);
            deepest = math.max(deepest, depth);
          }
        }
        // ignore: avoid_print
        print('TRIM ${level.name} $what deepest $deepest marks $marks');
        // None draws nothing; the others draw and keep to the rim.
        if (level == LacquerTrim.none) {
          expect(marks, 0);
        } else {
          expect(marks, greaterThan(0));
        }
        expect(deepest, lessThanOrEqualTo(7));
      });
    }
  }
}
