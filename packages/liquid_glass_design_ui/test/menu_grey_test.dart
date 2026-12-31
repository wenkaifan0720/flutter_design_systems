import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

import 'scene.dart';

// The small grey words of a menu, a second line and a heading, are a step from the glass under them. While the menu opens they are drawn apart
// from it, and have the same grey there: they don't change once it is open.
void main() {
  SceneBinding.instance;

  const key = Key('button'), size = Size(402, 400);
  void nothing() {}
  final items = [
    GlassMenuItem(label: 'Rename', onPressed: nothing),
    GlassMenuItem(label: 'Move', subtitle: 'second', onPressed: nothing),
    const GlassMenuItem.heading('heading'),
    GlassMenuItem(label: 'Copy', onPressed: nothing),
  ];
  final from = <String, Widget>{
    'a button': Align(
      alignment: const Alignment(0, -.8),
      child: GlassMenu(
        semanticLabel: 'More',
        items: items,
        child: const SizedBox.square(key: key, dimension: 44),
      ),
    ),
    "a bar's title": Align(
      alignment: Alignment.topCenter,
      child: GlassNavigationBar(
        title: const Text('Title', key: key),
        titleMenu: items,
      ),
    ),
  };

  for (final MapEntry(key: name, value: child) in from.entries) {
    for (final (look, dark, strong, dense) in [
      ('the light', false, false, false),
      ('the dark', true, false, false),
      ('the light with more contrast', false, true, false),
      ('the dark with more contrast', true, true, false),
      ('the light with less transparency', false, false, true),
      ('the dark with less transparency', true, false, true),
    ]) {
      testWidgets('opened from $name in $look its grey words keep their grey', (
        t,
      ) async {
        await ready(t, size: size);
        await t.pumpWidget(
          GlassApp(
            home: MediaQuery(
              data: MediaQueryData(
                size: size,
                highContrast: strong,
                platformBrightness: dark ? Brightness.dark : Brightness.light,
              ),
              child: GlassScope(
                reduceTransparency: dense,
                child: ColoredBox(
                  color: dark
                      ? const Color(0xFF000000)
                      : const Color(0xFFFFFFFF),
                  child: child,
                ),
              ),
            ),
          ),
        );
        await t.pump(const Duration(seconds: 1));
        await t.tap(find.byKey(key));

        // Inside the second letter: they are squares in a test's font.
        double ink(Seen seen, String word) {
          final at = t.getRect(find.text(word)),
              letter = at.width / word.length;
          return seen.at(at.centerLeft + Offset(1.5 * letter, 0));
        }

        // From .4 s on they are all there; the menu is at rest after .8 s.
        final film = <String, List<double>>{'second': [], 'heading': []};
        for (final frames in [24, 4, 4, 4, 4, 4, 4, 4, 60]) {
          final seen = await seeLast(t, frames);
          film.forEach((word, inks) => inks.add(ink(seen, word)));
        }
        film.forEach((word, inks) {
          for (final (i, one) in inks.indexed) {
            expect(
              one,
              moreOrLessEquals(inks.last, epsilon: 5),
              reason: '$word, picture $i of ${inks.map((l) => l.round())}',
            );
          }
        });
      });
    }
  }
}
