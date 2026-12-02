// The testing recipe the README gives: a list tile is tapped by the tile (its words take no taps of their own), a
// button by its type and words, and neumorphicLoadFonts() loads the look's faces in a widget test too.
import 'package:flutter_test/flutter_test.dart';
import 'package:neumorphism_ui/neumorphism_ui.dart';

import 'support.dart' show neumorphicApp;

void main() {
  setUpAll(neumorphicLoadFonts);

  testWidgets('a tile and a button are tapped as the README says', (t) async {
    var opened = 0, saved = 0;
    await t.pumpWidget(
      neumorphicApp(
        Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            NeumorphicListTile(
              title: const Text('Stoner'),
              subtitle: const Text('John Williams'),
              trailing: const NeumorphicStatus(
                label: Text('Reading'),
                live: true,
              ),
              action: NeumorphicIconButton(
                const Icon(NeumorphicGlyphs.trash2),
                semanticLabel: 'Delete Stoner',
                onPressed: () {},
              ),
              onPressed: () => opened++,
            ),
            NeumorphicButton.filled(
              onPressed: () => saved++,
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );
    await t.pumpAndSettle();
    expect(find.text('Stoner').hitTestable(), findsNothing);
    await t.tap(find.widgetWithText(NeumorphicListTile, 'Stoner'));
    await t.tap(find.widgetWithText(NeumorphicButton, 'Save'));
    await t.pumpAndSettle();
    expect((opened, saved), (1, 1));
  });

  testWidgets('the look\'s faces are loaded: words measure as on a device', (
    t,
  ) async {
    await t.pumpWidget(neumorphicApp(const Center(child: Text('Middlemarch'))));
    // The test font draws every letter as a square one em wide: 11 letters at 14 would be 154.
    expect(t.getSize(find.text('Middlemarch')).width, lessThan(140));
  });
}
