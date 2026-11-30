// The example, Shelf, is the small app an adopter copies, and it works end
// to end: a row opens its book's page (pushed with SketchPageRoute), and
// removing a book asks first and Undo brings it back where it stood; the
// form says what is missing and saves; the date field takes its day back;
// the inks in Settings are one choice of two, each with its swatches, and
// the chosen ink colours the app. The gallery has its own entry point,
// lib/gallery.dart; the Example tab on pub.dev had shown the gallery's
// router.
import 'package:flutter_test/flutter_test.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:sketch_ui/sketch_ui.dart';
import 'package:sketch_ui_example/main.dart';

Future<void> _open(WidgetTester tester, double width) async {
  tester.view
    ..physicalSize = Size(width, 900)
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(const ShelfApp());
  await tester.pumpAndSettle();
}

void main() {
  for (final width in [390.0, 1440.0]) {
    testWidgets('at ${width.round()} a book opens on its page; removing it '
        'asks first and Undo brings it back', (tester) async {
      await _open(tester, width);
      expect(find.text('4 books'), findsOneWidget);
      await tester.tap(find.text('Piranesi'));
      await tester.pumpAndSettle();
      expect(find.text('Susanna Clarke'), findsOneWidget);
      expect(find.text('Started Sep 2, 2026'), findsOneWidget);

      final remove = find.widgetWithText(SketchButton, 'Remove');
      final confirm = find.descendant(
        of: find.byType(SketchDialog),
        matching: find.text('Remove'),
      );
      await tester.tap(remove);
      await tester.pumpAndSettle();
      expect(find.text('Remove “Piranesi”?'), findsOneWidget);
      await tester.tap(find.text('Keep it'));
      await tester.pumpAndSettle();
      expect(find.text('Susanna Clarke'), findsOneWidget);

      await tester.tap(remove);
      await tester.pumpAndSettle();
      await tester.tap(confirm);
      await tester.pumpAndSettle();
      expect(find.text('3 books'), findsOneWidget);
      expect(find.text('Removed “Piranesi”'), findsOneWidget);
      await tester.tap(find.text('Undo'));
      await tester.pumpAndSettle();
      expect(find.text('4 books'), findsOneWidget);
      // Back where it stood: second.
      final rows = tester
          .widgetList<SketchListTile>(find.byType(SketchListTile))
          .map((t) => (t.title as Text).data)
          .toList();
      expect(rows[1], 'Piranesi');
    });
  }

  testWidgets('the form says what is missing, then saves', (tester) async {
    await _open(tester, 390);
    await tester.tap(find.text('Add'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save book'));
    await tester.pumpAndSettle();
    expect(find.text('Enter a title to save the book'), findsOneWidget);

    await tester.enterText(find.byType(EditableText).first, 'Emma');
    await tester.pump();
    // A day chosen, then taken back with the calendar's Clear key.
    await tester.tap(find.byIcon(LucideIcons.calendar));
    await tester.pumpAndSettle();
    await tester.tap(find.text('15'));
    await tester.pumpAndSettle();
    expect(find.text('Not started'), findsNothing);
    await tester.tap(find.byIcon(LucideIcons.calendar));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Clear'));
    await tester.pumpAndSettle();
    expect(find.text('Not started'), findsOneWidget);

    await tester.tap(find.text('Save book'));
    await tester.pumpAndSettle();
    expect(find.text('5 books'), findsOneWidget);
    expect(find.text('Emma'), findsOneWidget);
  });

  testWidgets('the inks are one choice of two, each with its swatches; the '
      'chosen one colours the app', (tester) async {
    final handle = tester.ensureSemantics();
    await _open(tester, 390);
    await tester.tap(find.text('Settings'));
    await tester.pumpAndSettle();
    final palettes = [for (final ink in shelfInks) ink.palette];
    expect(palettes.map((p) => p.label), ['Blue', 'Teal']);
    for (final palette in palettes) {
      expect(
        tester.getSemantics(find.bySemanticsLabel(palette.label)),
        isSemantics(
          label: palette.label,
          isInMutuallyExclusiveGroup: true,
          hasCheckedState: true,
          isChecked: palette == palettes.first,
        ),
      );
      final row = find
          .ancestor(of: find.text(palette.label), matching: find.byType(Row))
          .first;
      // Three swatches, each a pencil circle, after the ink's name.
      expect(
        find.descendant(of: row, matching: find.byType(SketchFrame)),
        findsAtLeastNWidgets(4),
      );
    }
    await tester.tap(find.text('Teal'));
    await tester.pumpAndSettle();
    final accent = SketchTheme.of(tester.element(find.text('Ink')))
        .colors
        .accent;
    final brightness = SketchTheme.of(tester.element(find.text('Ink')))
        .colors
        .brightness;
    final teal = shelfInks.last;
    expect(
      accent,
      (brightness == Brightness.light ? teal.day : teal.night).colors.accent,
    );
    handle.dispose();
  });
}
