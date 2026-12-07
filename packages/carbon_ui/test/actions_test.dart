// What each grouped action does: the button group, the toggles, the split
// button, the link and the key cap; and what a mouse over a key shows.
import 'package:flutter/gestures.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:carbon_ui/carbon_ui.dart';

import 'support/host.dart';

void _none() {}

Future<void> _hover(WidgetTester tester, Finder over) async {
  // A desktop's focus mode, where a pointer over a choice marks it (a
  // test's own default is a phone's, which shows no hover on a toggle).
  FocusManager.instance.highlightStrategy =
      FocusHighlightStrategy.alwaysTraditional;
  addTearDown(
    () => FocusManager.instance.highlightStrategy =
        FocusHighlightStrategy.automatic,
  );
  final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
  addTearDown(mouse.removePointer);
  await mouse.addPointer(location: Offset.zero);
  await mouse.moveTo(tester.getCenter(over));
  await tester.pumpAndSettle();
}

void main() {
  // A key under a mouse looks it: the main key's ink deepens toward its
  // hover ink. (Carbon's selected content-switcher segment keeps its look.)
  group('under a mouse', () {
    testWidgets('the main key deepens its ink', (tester) async {
      await pumpCarbon(
        tester,
        const CarbonButton.primary(onPressed: _none, child: Text('Save')),
      );
      Color? fill() => tester
          .widget<CarbonFrame>(
            find
                .descendant(
                  of: find.byType(CarbonButton),
                  matching: find.byType(CarbonFrame),
                )
                .first,
          )
          .decoration
          .fill;
      final c = CarbonTheme.of(tester.element(find.text('Save'))).colors;
      expect(fill(), c.interactive);
      await _hover(tester, find.text('Save'));
      expect(fill(), c.buttonPrimaryHover);
    });
  });

  testWidgets('a button group runs the button pressed', (tester) async {
    final pressed = <String>[];
    await pumpCarbon(
      tester,
      CarbonButtonGroup(
        items: [
          for (final label in const ['Cover', 'Spine', 'Notes'])
            CarbonButtonGroupItem(
              label: label,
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
    await pumpCarbon(
      tester,
      CarbonButtonGroup(
        iconsOnly: true,
        items: [
          CarbonButtonGroupItem(
            label: 'Bookmark',
            icon: const CarbonIcon(CarbonIcons.bookmark),
            onPressed: () => marked++,
          ),
        ],
      ),
    );
    expect(find.byIcon(CarbonIcons.bookmark), findsOneWidget);
    await tester.tap(find.bySemanticsLabel('Bookmark'));
    expect(marked, 1);
  });

  testWidgets('a toggle group turns each on and off on its own', (
    tester,
  ) async {
    var on = <String>{'bold'};
    await pumpCarbon(
      tester,
      StatefulBuilder(
        builder: (context, set) => CarbonSegmentedButton<String>(
          semanticLabel: 'Style',
          multiSelectionEnabled: true,
          emptySelectionAllowed: true,
          expand: false,
          selected: on,
          onSelectionChanged: (next) => set(() => on = next),
          segments: const [
            CarbonSegment(value: 'bold', label: 'Bold'),
            CarbonSegment(value: 'italic', label: 'Italic'),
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

  testWidgets('a single-choice group keeps one on', (tester) async {
    var on = <String>{'start'};
    await pumpCarbon(
      tester,
      StatefulBuilder(
        builder: (context, set) => CarbonSegmentedButton<String>(
          semanticLabel: 'Alignment',
          selected: on,
          onSelectionChanged: (next) => set(() => on = next),
          segments: const [
            CarbonSegment(value: 'start', label: 'Start'),
            CarbonSegment(value: 'end', label: 'End'),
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
    await pumpCarbon(
      tester,
      CarbonSplitButton(
        label: const Text('Save'),
        menuLabel: 'More ways to save',
        onPressed: () => ran.add('save'),
        actions: [
          CarbonSplitAction(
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
    await pumpCarbon(
      tester,
      Column(
        children: [
          CarbonLink(const Text('Reading terms'), onPressed: () => followed++),
          const CarbonLink(Text('Privacy'), onPressed: null),
        ],
      ),
    );
    await tester.tap(find.bySemanticsLabel('Reading terms'));
    expect(followed, 1);
    await tester.tap(find.bySemanticsLabel('Privacy'), warnIfMissed: false);
    expect(followed, 1);
  });

  testWidgets('a key cap prints its key and says its name', (tester) async {
    await pumpCarbon(
      tester,
      const Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          CarbonKbd(Text('⌘')),
          CarbonKbd(Text('⇧'), semanticLabel: 'Shift'),
        ],
      ),
    );
    expect(find.text('⌘'), findsOneWidget);
    expect(find.bySemanticsLabel('Shift'), findsOneWidget);
  });
}
