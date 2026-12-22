import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';
import 'package:liquid_glass_design_ui/src/glass.dart' show GlassPane;
import 'package:liquid_glass_design_ui/src/change.dart' show lookOf;
import 'package:liquid_glass_design_ui/src/tone.dart' show GlassWords;

import 'scene.dart';

// Secondary and tertiary words on glass are a step from the glass under them, each channel on its own and stopping at 0 and 255, measured on
// SwiftUI's .secondary and .tertiary over 18 flat pages and three photographs. With more contrast both are 137
// and 117, past Apple's, so that words hold 4.5:1 on every plain glass.
const _steps = {
  (false, false): (-102, -76),
  (true, false): (77, 51),
  (false, true): (-137, -137),
  (true, true): (117, 117),
};

// WCAG 2's contrast of two greys, in levels of 255.
double _contrast(int a, int b) {
  double lin(int v) => v / 255 <= .04045
      ? v / 255 / 12.92
      : math.pow((v / 255 + .055) / 1.055, 2.4).toDouble();
  final (x, y) = (lin(a), lin(b));
  return (math.max(x, y) + .05) / (math.min(x, y) + .05);
}

void main() {
  SceneBinding.instance;

  test('with more contrast, words on any plain glass hold 4.5:1', () {
    for (final dark in [false, true]) {
      for (final step in [_steps[(dark, true)]!.$1, _steps[(dark, true)]!.$2]) {
        // Light glass of every grey from 200 to 255, dark glass of every grey from 0 to 70.
        for (var glass = dark ? 0 : 200; glass <= (dark ? 70 : 255); glass++) {
          final words = (glass + step).abs().clamp(0, 255);
          expect(
            _contrast(glass, words),
            greaterThanOrEqualTo(4.5),
            reason: '${dark ? 'dark' : 'light'} glass $glass, step $step',
          );
        }
      }
    }
  });

  // Words in Ahem, whose letters are solid squares: the middle of the first one is all word.
  Future<
    ({
      List<int> glass,
      List<int> second,
      List<int> third,
      List<int> page,
      List<int> offSecond,
    })
  >
  words(
    WidgetTester t, {
    required bool dark,
    bool contrast = false,
    bool dense = false,
    int page = 0xFF808080,
    double opacity = 1,
    bool boundary = false,
    Offset? press,
  }) async {
    await ready(t, size: const Size(440, 480));
    await t.pumpWidget(
      MediaQuery(
        data: MediaQueryData(
          size: const Size(440, 480),
          highContrast: contrast,
          platformBrightness: dark ? Brightness.dark : Brightness.light,
        ),
        child: Directionality(
          textDirection: TextDirection.ltr,
          child: GlassScope(
            reduceTransparency: dense,
            child: Stack(
              children: [
                Positioned.fill(child: ColoredBox(color: Color(page))),
                Positioned(
                  left: 40,
                  top: 60,
                  width: 360,
                  height: 220,
                  child: Glass(
                    shape: const GlassShape.rounded(34),
                    touch: press == null ? null : const GlassTouch(),
                    child: Padding(
                      padding: const EdgeInsets.all(30),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          DefaultGlassTextTone(
                            tone: GlassTextTone.secondary,
                            opacity: opacity,
                            child: boundary
                                ? const RepaintBoundary(
                                    child: Text(
                                      'XXXX',
                                      style: TextStyle(fontSize: 40),
                                    ),
                                  )
                                : const Text(
                                    'XXXX',
                                    style: TextStyle(fontSize: 40),
                                  ),
                          ),
                          const SizedBox(height: 20),
                          DefaultGlassTextTone(
                            tone: GlassTextTone.tertiary,
                            opacity: opacity,
                            child: const Text(
                              'XXXX',
                              style: TextStyle(fontSize: 40),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const Positioned(
                  left: 40,
                  top: 320,
                  child: DefaultGlassTextTone(
                    tone: GlassTextTone.secondary,
                    child: Text('XXXX', style: TextStyle(fontSize: 40)),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    await t.pumpAndSettle();
    final finger = press == null ? null : await t.startGesture(press);
    if (finger != null) {
      await t.pump();
      await t.pump(const Duration(milliseconds: 300));
    }
    final s = await see(t, Duration.zero);
    await finger?.up();
    await t.pumpAndSettle();
    List<int> at(int x, int y) {
      final i = (y * s.width + x) * 4;
      return [s.rgba[i], s.rgba[i + 1], s.rgba[i + 2]];
    }

    // Under a touch's light the glass changes from place to place: it is read just above the words then.
    return (
      glass: press == null ? at(370, 170) : at(90, 86),
      second: at(90, 110),
      third: at(90, 170),
      page: at(20, 400),
      offSecond: at(60, 340),
    );
  }

  void expectStep(List<int> words, List<int> glass, int step, String what) {
    for (var c = 0; c < 3; c++) {
      expect(
        words[c],
        closeTo((glass[c] + step).clamp(0, 255), 1),
        reason: '$what, channel $c: glass $glass, words $words',
      );
    }
  }

  for (final dark in [false, true]) {
    final look = dark ? 'dark' : 'light';
    testWidgets(
      'secondary and tertiary words are a step from the glass, $look',
      (t) async {
        for (final page in const [
          0xFF808080,
          0xFF2E4A7A,
          0xFFFFFFFF,
          0xFF7A2E2E,
        ]) {
          final w = await words(t, dark: dark, page: page);
          expectStep(
            w.second,
            w.glass,
            _steps[(dark, false)]!.$1,
            'secondary on ${page.toRadixString(16)}',
          );
          expectStep(
            w.third,
            w.glass,
            _steps[(dark, false)]!.$2,
            'tertiary on ${page.toRadixString(16)}',
          );
        }
      },
    );

    testWidgets('with more contrast the step is larger, $look', (t) async {
      for (final page in const [0xFF808080, 0xFF2E4A7A]) {
        final w = await words(t, dark: dark, contrast: true, page: page);
        expectStep(
          w.second,
          w.glass,
          _steps[(dark, true)]!.$1,
          'secondary on ${page.toRadixString(16)}',
        );
        expectStep(
          w.third,
          w.glass,
          _steps[(dark, true)]!.$2,
          'tertiary on ${page.toRadixString(16)}',
        );
      }
    });

    testWidgets('with reduced transparency the step is the usual one, $look', (
      t,
    ) async {
      for (final page in const [0xFF808080, 0xFF2E4A7A]) {
        final w = await words(t, dark: dark, dense: true, page: page);
        expectStep(
          w.second,
          w.glass,
          _steps[(dark, false)]!.$1,
          'secondary on ${page.toRadixString(16)}',
        );
        expectStep(
          w.third,
          w.glass,
          _steps[(dark, false)]!.$2,
          'tertiary on ${page.toRadixString(16)}',
        );
      }
    });

    testWidgets(
      'faded by its opacity, a tone takes that share of its step, $look',
      (t) async {
        final w = await words(t, dark: dark, opacity: .5);
        expectStep(
          w.second,
          w.glass,
          (_steps[(dark, false)]!.$1 / 2).round(),
          'secondary at half',
        );
        expectStep(
          w.third,
          w.glass,
          (_steps[(dark, false)]!.$2 / 2).round(),
          'tertiary at half',
        );
      },
    );

    testWidgets('under a repaint boundary a tone is the same, $look', (
      t,
    ) async {
      final w = await words(t, dark: dark, boundary: true);
      expectStep(w.second, w.glass, _steps[(dark, false)]!.$1, 'secondary');
    });

    testWidgets(
      'under the light of a touch toned words stay a step from the glass, $look',
      (t) async {
        final w = await words(t, dark: dark, press: const Offset(150, 120));
        expectStep(w.second, w.glass, _steps[(dark, false)]!.$1, 'secondary');
      },
    );

    testWidgets('off glass a tone is the plain grey label, $look', (t) async {
      final w = await words(t, dark: dark);
      // #3C3C43 at 60 % over the page, or #EBEBF5 at 60 % in the dark.
      final label = dark ? const [235, 235, 245] : const [60, 60, 67];
      for (var c = 0; c < 3; c++) {
        expect(
          w.offSecond[c],
          closeTo(.6 * label[c] + .4 * w.page[c], 1.5),
          reason: 'channel $c',
        );
      }
    });
  }

  testWidgets(
    "a search field's placeholder stays a step from the glass under a finger",
    (t) async {
      await ready(t, size: const Size(440, 200));
      await t.pumpWidget(
        stage(
          const Center(child: SizedBox(width: 400, child: GlassSearchField())),
        ),
      );
      await t.pumpAndSettle();
      final words = t.getRect(find.text('Search')),
          field = t.getRect(find.byType(GlassSearchField));
      final finger = await t.startGesture(
        Offset(field.right - 40, field.center.dy),
      );
      await t.pump();
      await t.pump(const Duration(milliseconds: 150));
      final s = await see(t, Duration.zero);
      await finger.cancel();
      await t.pumpAndSettle();
      List<int> at(double x, double y) {
        final i = (y.round() * s.width + x.round()) * 4;
        return [s.rgba[i], s.rgba[i + 1], s.rgba[i + 2]];
      }

      // The light changes along the field: the last letter is read against the glass just past it.
      final y = words.center.dy,
          word = at(words.right - words.height / 2, y),
          glass = at(words.right + 4, y);
      for (var c = 0; c < 3; c++) {
        expect(
          word[c],
          closeTo(glass[c] - 102, 2),
          reason: 'channel $c: glass $glass, words $word',
        );
      }
    },
  );

  testWidgets(
    'where a glass fades its words apart from itself, toned words stay a step from it',
    (t) async {
      for (final dark in [false, true]) {
        await ready(t, size: const Size(440, 480));
        await t.pumpWidget(
          MediaQuery(
            data: MediaQueryData(
              size: const Size(440, 480),
              platformBrightness: dark ? Brightness.dark : Brightness.light,
            ),
            child: Directionality(
              textDirection: TextDirection.ltr,
              child: GlassScope(
                child: Stack(
                  children: [
                    const Positioned.fill(
                      child: ColoredBox(color: Color(0xFF2E4A7A)),
                    ),
                    Positioned(
                      left: 40,
                      top: 60,
                      width: 360,
                      height: 220,
                      child: Builder(
                        builder: (context) => GlassPane(
                          look: lookOf(context, GlassKind.regular, null),
                          shape: const GlassShape.rounded(34),
                          dpr: 1,
                          share: (glass: 1, words: .5),
                          child: const GlassWords(
                            child: Padding(
                              padding: EdgeInsets.all(30),
                              child: Align(
                                alignment: Alignment.topLeft,
                                child: DefaultGlassTextTone(
                                  tone: GlassTextTone.secondary,
                                  child: Text(
                                    'XXXX',
                                    style: TextStyle(fontSize: 40),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
        await t.pumpAndSettle();
        final s = await see(t, Duration.zero);
        List<int> at(int x, int y) {
          final i = (y * s.width + x) * 4;
          return [s.rgba[i], s.rgba[i + 1], s.rgba[i + 2]];
        }

        expectStep(
          at(90, 110),
          at(370, 170),
          (_steps[(dark, false)]!.$1 / 2).round(),
          dark ? 'dark' : 'light',
        );
      }
    },
  );
}
