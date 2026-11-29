// Motion. By day a primary press polishes toward brass and
// keeps its words 4.5:1; a page arrives at its place (the light moves
// across it, the page does not slide).
// ignore_for_file: avoid_relative_lib_imports
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lacquer_ui/lacquer_ui.dart';

import '../example/lib/kit_gallery/folio/folio.dart';
import 'law_support.dart';

Widget _folio({
  FolioPlace place = FolioPlace.library,
  FolioScene? scene,
  Brightness b = Brightness.light,
  TextDirection direction = TextDirection.ltr,
  String palette = 'noire',
}) => FolioApp(
  initialPlace: place,
  initialScene: scene,
  initialAppearance: b == Brightness.dark
      ? FolioAppearance.dark
      : FolioAppearance.light,
  initialDirection: direction,
  initialPalette: palette,
);

void main() {
  setUpAll(loadLacquerFonts);

  for (final p in LacquerThemeData.presets) {
    testWidgets('by day a primary press polishes toward brass in $p', (
      tester,
    ) async {
      window(tester, 400, 200);
      final theme = LacquerThemeData.preset(p, Brightness.light);
      await tester.pumpWidget(
        host(
          theme,
          Center(
            child: LacquerButton.primary(
              onPressed: () {},
              child: const Text('Save'),
            ),
          ),
        ),
      );
      await settle(tester);
      final button = find.byType(LacquerButton);
      final face = faceOf(tester, button) ?? rectOf(tester, button);
      final patch = Rect.fromLTWH(face.left + 6, face.center.dy - 3, 6, 6);
      final rest = meanIn(await shoot(tester), patch);
      final gesture = await tester.startGesture(face.center);
      await settle(tester, 20);
      final pressed = meanIn(await shoot(tester), patch);
      final words = paragraphOf(tester, find.text('SAVE')).text.style!.color!;
      await gesture.up();
      await settle(tester);
      final metal = theme.colors.metal;
      expect(
        deltaE(rest, pressed),
        greaterThanOrEqualTo(8),
        reason: 'the press shows ($rest to $pressed)',
      );
      expect(
        deltaE(pressed, metal),
        lessThan(deltaE(rest, metal) - 4),
        reason: 'toward brass',
      );
      expect(
        contrast(words, pressed),
        greaterThanOrEqualTo(4.5),
        reason: 'its words on the polish',
      );
    });
  }

  for (final b in Brightness.values) {
    testWidgets('a pushed page arrives in place by ${b.name}', (tester) async {
      window(tester, 390);
      await tester.pumpWidget(_folio(b: b));
      await settle(tester);
      await tester.tap(find.text('Mrs Dalloway'));
      // The first frame the book's page is built in.
      final shelf = find.text('Shelf');
      for (var i = 0; i < 20 && shelf.evaluate().isEmpty; i++) {
        await tester.pump(const Duration(milliseconds: 16));
      }
      expect(shelf, findsOneWidget, reason: 'the book\'s page is built');
      final first = tester.getRect(shelf);
      await tester.pump(const Duration(milliseconds: 100));
      final early = tester.getRect(shelf);
      await settle(tester, 90);
      final last = tester.getRect(shelf);
      expect(first, last, reason: 'in place from the first frame');
      expect(early, last, reason: 'and on the way');
    });
  }
}
