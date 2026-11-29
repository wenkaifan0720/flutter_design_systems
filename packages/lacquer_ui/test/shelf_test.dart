// The Library's shelf tabs, its rows and a book's details
// follow one selection: a tap or an arrow on a tab changes the rows, and a
// Wishlist book's details say Wishlist.
// ignore_for_file: avoid_relative_lib_imports
import 'package:flutter/services.dart';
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

  for (final width in const [390.0, 1440.0]) {
    testWidgets(
      'shelf tabs drive the rows and the details at ${width.toInt()}',
      (tester) async {
        window(tester, width);
        await tester.pumpWidget(_folio());
        await settle(tester);
        expect(
          find.text('Mrs Dalloway'),
          findsOneWidget,
          reason: 'Reading rows at first',
        );
        expect(find.text('Vile Bodies'), findsNothing);
        await tester.tap(find.text('Wishlist').first);
        await settle(tester);
        expect(
          find.text('Vile Bodies'),
          findsOneWidget,
          reason: 'a tap shows the Wishlist rows',
        );
        expect(find.text('The Glass Key'), findsOneWidget);
        expect(
          find.text('Mrs Dalloway'),
          findsNothing,
          reason: 'and only them',
        );
        // An arrow to the tab before it: Finished.
        FocusManager.instance.highlightStrategy =
            FocusHighlightStrategy.alwaysTraditional;
        addTearDown(
          () => FocusManager.instance.highlightStrategy =
              FocusHighlightStrategy.automatic,
        );
        Focus.of(tester.element(find.text('Wishlist').first)).requestFocus();
        await tester.pump();
        await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
        await settle(tester);
        expect(
          find.text('Orlando'),
          findsOneWidget,
          reason: 'an arrow shows the Finished rows',
        );
        expect(find.text('Vile Bodies'), findsNothing);
        // Back to Wishlist, and into a book.
        await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
        await settle(tester);
        await tester.tap(find.text('Vile Bodies'));
        await settle(tester, 90);
        expect(find.text('Shelf'), findsOneWidget);
        final shelfRow = find.ancestor(
          of: find.text('Shelf'),
          matching: find.byType(LacquerListTile),
        );
        expect(
          find.descendant(of: shelfRow, matching: find.text('Wishlist')),
          findsOneWidget,
          reason: 'its details say Wishlist',
        );
        expect(
          find.descendant(of: shelfRow, matching: find.text('Reading')),
          findsNothing,
        );
      },
    );
  }
}
