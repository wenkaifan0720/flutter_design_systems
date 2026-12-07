// What each grouped action does: the button group, the toggles, the split
// button, the link and the key cap; and what a mouse over a key shows.
import 'package:flutter/gestures.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sketch_ui/sketch_parts.dart' show SketchHandHighlight;
import 'package:sketch_ui/sketch_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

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
  // pressed ink, and a chosen segment takes the pointer's wash over its tint.
  group('under a mouse', () {
    testWidgets('the main key deepens its ink', (tester) async {
      await pumpSketch(
        tester,
        const SketchButton.primary(onPressed: _none, child: Text('Save')),
      );
      Color? fill() => tester
          .widget<SketchFrame>(
            find
                .descendant(
                  of: find.byType(SketchButton),
                  matching: find.byType(SketchFrame),
                )
                .first,
          )
          .decoration
          .fill;
      final c = SketchTheme.of(tester.element(find.text('Save'))).colors;
      expect(fill(), c.accent);
      await _hover(tester, find.text('Save'));
      expect(fill(), c.accentHovered);
    });

    testWidgets('a chosen segment takes the wash over its tint', (
      tester,
    ) async {
      await pumpSketch(
        tester,
        SketchSegmentedButton<String>(
          segments: const [
            SketchSegment(value: 'week', label: 'Week'),
            SketchSegment(value: 'month', label: 'Month'),
          ],
          selected: const {'week'},
          onSelectionChanged: (_) {},
        ),
      );
      Color? tint() => tester
          .widget<SketchHandHighlight>(
            find
                .ancestor(
                  of: find.text('Week'),
                  matching: find.byType(SketchHandHighlight),
                )
                .first,
          )
          .color;
      final rest = tint();
      await _hover(tester, find.text('Week'));
      expect(tint(), isNot(rest));
    });
  });

  testWidgets('a button group runs the button pressed', (tester) async {
    final pressed = <String>[];
    await pumpSketch(
      tester,
      SketchButtonGroup(
        items: [
          for (final label in const ['Cover', 'Spine', 'Notes'])
            SketchButtonGroupItem(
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
    await pumpSketch(
      tester,
      SketchButtonGroup(
        iconsOnly: true,
        items: [
          SketchButtonGroupItem(
            label: 'Bookmark',
            icon: const SketchIcon(LucideIcons.bookmark),
            onPressed: () => marked++,
          ),
        ],
      ),
    );
    expect(find.byIcon(LucideIcons.bookmark), findsOneWidget);
    await tester.tap(find.bySemanticsLabel('Bookmark'));
    expect(marked, 1);
  });

  testWidgets('a toggle group turns each on and off on its own', (
    tester,
  ) async {
    var on = <String>{'bold'};
    await pumpSketch(
      tester,
      StatefulBuilder(
        builder: (context, set) => SketchSegmentedButton<String>(
          semanticLabel: 'Style',
          multiSelectionEnabled: true,
          emptySelectionAllowed: true,
          expand: false,
          selected: on,
          onSelectionChanged: (next) => set(() => on = next),
          segments: const [
            SketchSegment(value: 'bold', label: 'Bold'),
            SketchSegment(value: 'italic', label: 'Italic'),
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
    await pumpSketch(
      tester,
      StatefulBuilder(
        builder: (context, set) => SketchSegmentedButton<String>(
          semanticLabel: 'Alignment',
          selected: on,
          onSelectionChanged: (next) => set(() => on = next),
          segments: const [
            SketchSegment(value: 'start', label: 'Start'),
            SketchSegment(value: 'end', label: 'End'),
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
    await pumpSketch(
      tester,
      SketchSplitButton(
        label: const Text('Save'),
        menuLabel: 'More ways to save',
        onPressed: () => ran.add('save'),
        actions: [
          SketchSplitAction(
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
    await pumpSketch(
      tester,
      Column(
        children: [
          SketchLink(const Text('Reading terms'), onPressed: () => followed++),
          const SketchLink(Text('Privacy'), onPressed: null),
        ],
      ),
    );
    await tester.tap(find.bySemanticsLabel('Reading terms'));
    expect(followed, 1);
    await tester.tap(find.bySemanticsLabel('Privacy'), warnIfMissed: false);
    expect(followed, 1);
  });

  testWidgets('a key cap prints its key and says its name', (tester) async {
    await pumpSketch(
      tester,
      const Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          SketchKbd(Text('⌘')),
          SketchKbd(Text('⇧'), semanticLabel: 'Shift'),
        ],
      ),
    );
    expect(find.text('⌘'), findsOneWidget);
    expect(find.bySemanticsLabel('Shift'), findsOneWidget);
  });
}
