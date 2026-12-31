import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';
import 'package:liquid_glass_design_ui/src/glass.dart'
    show GlassShare, GlassShared;

import 'scene.dart';

// Glass of which there is another share than of what lies on it.
void main() {
  SceneBinding.instance;
  setUpAll(loadGlass);
  const size = Size(390, 844);

  // What the page is darkened by, 5 points under a pane of glass 200 by 160 with toned words on it.
  Future<int> shade(
    WidgetTester t, {
    double words = 1,
    double shadow = 1,
  }) async {
    await t.pumpWidget(
      GlassApp(
        home: ColoredBox(
          color: const Color(0xFFFFFFFF),
          child: Center(
            child: GlassShared(
              share: words == 1 ? null : (glass: 1, words: words),
              shadow: shadow,
              child: const Glass(
                shape: GlassShape.rounded(30),
                child: SizedBox(
                  width: 200,
                  height: 160,
                  child: Center(
                    child: DefaultGlassTextTone(
                      tone: GlassTextTone.secondary,
                      child: Text('Words'),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await t.pumpAndSettle();
    final seen = await see(t);
    return 255 - seen.rgba[4 * (seen.width * (422 + 80 + 5) + 195)];
  }

  testWidgets(
    'glass whose words fade is drawn once: its shadow stays as dark',
    (t) async {
      await ready(t, size: size);
      final whole = await shade(t);
      expect(whole, greaterThan(8));
      expect(await shade(t, words: .5), closeTo(whole, 1));
    },
  );

  testWidgets(
    'toned words keep their step from glass that goes with them, only sooner',
    (t) async {
      await ready(t, size: size);
      // How much darker the middle of a letter is than the glass beside it.
      Future<int> step(GlassShare? share) async {
        await t.pumpWidget(
          GlassApp(
            home: ColoredBox(
              color: const Color(0xFFFFFFFF),
              child: Center(
                child: GlassShared(
                  share: share,
                  child: const Glass(
                    shape: GlassShape.rounded(30),
                    child: SizedBox(
                      width: 200,
                      height: 160,
                      child: Center(
                        child: DefaultGlassTextTone(
                          tone: GlassTextTone.secondary,
                          child: Text(
                            'XX',
                            style: TextStyle(
                              fontFamily: 'FlutterTest',
                              fontSize: 40,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
        await t.pumpAndSettle();
        final seen = await see(t);
        int at(int x) => seen.rgba[4 * (seen.width * 422 + x)];
        return at(120) - at(175);
      }

      final whole = await step(null);
      expect(whole, greaterThan(90));
      expect(await step((glass: .93, words: .97)), closeTo(whole, 6));
    },
  );

  testWidgets('it can cast no shadow meanwhile', (t) async {
    await ready(t, size: size);
    expect(await shade(t, words: .9, shadow: 0), 0);
  });
}
