// What each grouped action does: the button group, the toggles, the split
// button, the link and the key cap.
import 'package:flutter_test/flutter_test.dart';
import 'package:lacquer_ui/lacquer_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import 'support/host.dart';

void main() {
  testWidgets('a button group runs the button pressed', (tester) async {
    final pressed = <String>[];
    await pumpLacquer(
      tester,
      LacquerButtonGroup(
        items: [
          for (final label in const ['Cover', 'Spine', 'Notes'])
            LacquerButtonGroupItem(
              label: Text(label),
              onPressed: () => pressed.add(label),
            ),
        ],
      ),
    );
    await tester.tap(find.bySemanticsLabel('Spine'));
    await tester.tap(find.bySemanticsLabel('Notes'));
    expect(pressed, ['Spine', 'Notes']);
  });

  testWidgets('an icon-only group names each button to a screen reader', (
    tester,
  ) async {
    var marked = 0;
    await pumpLacquer(
      tester,
      LacquerButtonGroup(
        iconsOnly: true,
        items: [
          LacquerButtonGroupItem(
            label: const Text('Bookmark'),
            icon: const Icon(LucideIcons.bookmark),
            onPressed: () => marked++,
          ),
        ],
      ),
    );
    expect(find.byIcon(LucideIcons.bookmark), findsOneWidget);
    await tester.tap(find.bySemanticsLabel('Bookmark'));
    expect(marked, 1);
  });

  testWidgets('toggles turn on and off on their own', (tester) async {
    var on = <String>{'bold'};
    await pumpLacquer(
      tester,
      StatefulBuilder(
        builder: (context, set) => LacquerToggleGroup<String>(
          semanticLabel: 'Style',
          selected: on,
          onSelectionChanged: (next) => set(() => on = next),
          toggles: const [
            LacquerToggle(value: 'bold', label: Text('Bold')),
            LacquerToggle(value: 'italic', label: Text('Italic')),
          ],
        ),
      ),
    );
    await tester.tap(find.bySemanticsLabel(RegExp('Italic')));
    await tester.pumpAndSettle();
    expect(on, {'bold', 'italic'});
    await tester.tap(find.bySemanticsLabel(RegExp('Bold')));
    await tester.pumpAndSettle();
    expect(on, {'italic'});
  });

  testWidgets('a single-choice toggle group keeps one on', (tester) async {
    var on = <String>{'start'};
    await pumpLacquer(
      tester,
      StatefulBuilder(
        builder: (context, set) => LacquerToggleGroup<String>(
          semanticLabel: 'Alignment',
          multiSelectionEnabled: false,
          emptySelectionAllowed: false,
          selected: on,
          onSelectionChanged: (next) => set(() => on = next),
          toggles: const [
            LacquerToggle(value: 'start', label: Text('Start')),
            LacquerToggle(value: 'end', label: Text('End')),
          ],
        ),
      ),
    );
    await tester.tap(find.bySemanticsLabel(RegExp('End')));
    await tester.pumpAndSettle();
    expect(on, {'end'});
    await tester.tap(find.bySemanticsLabel(RegExp('End')));
    await tester.pumpAndSettle();
    expect(on, {'end'});
  });

  testWidgets('a split button runs its main action, or one from its menu', (
    tester,
  ) async {
    final ran = <String>[];
    await pumpLacquer(
      tester,
      LacquerSplitButton(
        label: const Text('Save'),
        menuLabel: 'More ways to save',
        onPressed: () => ran.add('save'),
        actions: [
          LacquerSplitAction(
            label: 'Save a copy',
            onPressed: () => ran.add('copy'),
          ),
        ],
      ),
    );
    await tester.tap(find.bySemanticsLabel('Save'));
    await tester.pumpAndSettle();
    await tester.tap(find.bySemanticsLabel('More ways to save'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save a copy'));
    await tester.pumpAndSettle();
    expect(ran, ['save', 'copy']);
    expect(find.text('Save a copy'), findsNothing);
  });

  testWidgets('a link follows on a tap and is off without an action', (
    tester,
  ) async {
    var followed = 0;
    await pumpLacquer(
      tester,
      Column(
        children: [
          LacquerLink(const Text('Reading terms'), onPressed: () => followed++),
          const LacquerLink(Text('Privacy'), onPressed: null),
        ],
      ),
    );
    await tester.tap(find.bySemanticsLabel('Reading terms'));
    expect(followed, 1);
    await tester.tap(find.bySemanticsLabel('Privacy'), warnIfMissed: false);
    expect(followed, 1);
  });

  testWidgets('a key cap prints its key and says its name', (tester) async {
    await pumpLacquer(
      tester,
      const Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          LacquerKbd(Text('⌘')),
          LacquerKbd(Text('⇧'), semanticLabel: 'Shift'),
        ],
      ),
    );
    expect(find.text('⌘'), findsOneWidget);
    expect(find.bySemanticsLabel('Shift'), findsOneWidget);
  });
}
