// The example, Shelf, is the small app an adopter copies, and it works end
// to end: on a phone a row opens its book's page (pushed with
// CarbonPageRoute), on a desktop the open book stands beside the list, and
// removing a book asks first and Undo brings it back where it stood; the
// form says what is missing and saves; the date field takes its day back;
// the inks in Settings are one choice of two, each with its swatches, and
// the chosen ink colours the app. The gallery has its own entry point,
// lib/gallery.dart; the Example tab on pub.dev had shown the gallery's
// router.
import 'package:flutter_test/flutter_test.dart';
import 'package:carbon_ui/carbon_ui.dart';
import 'package:carbon_ui_example/main.dart';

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
    // From 720 wide the open book stands beside the list (the first, until
    // a row is chosen); on a phone a row pushes the book's page.
    final split = width >= 720;
    final shownTwice = split ? findsNWidgets(2) : findsOneWidget;
    testWidgets(
      'at ${width.round()} a book opens ${split ? 'beside the list' : 'on its page'}; '
      'removing it asks first and Undo brings it back',
      (tester) async {
        await _open(tester, width);
        expect(find.text('13 books'), findsOneWidget);
        if (split) expect(find.text('Started Oct 2, 2026'), findsOneWidget);
        await tester.tap(find.text('Stoner'));
        await tester.pumpAndSettle();
        expect(find.text('John Williams'), shownTwice);
        expect(find.text('Started Sep 2, 2026'), findsOneWidget);

        final remove = find.widgetWithText(CarbonButton, 'Remove');
        final confirm = find.descendant(
          of: find.byType(CarbonDialog),
          matching: find.text('Remove'),
        );
        await tester.tap(remove);
        await tester.pumpAndSettle();
        expect(find.text('Remove “Stoner”?'), findsOneWidget);
        await tester.tap(find.text('Keep it'));
        await tester.pumpAndSettle();
        expect(find.text('John Williams'), shownTwice);

        await tester.tap(remove);
        await tester.pumpAndSettle();
        await tester.tap(confirm);
        await tester.pumpAndSettle();
        expect(find.text('12 books'), findsOneWidget);
        expect(find.text('Removed “Stoner”'), findsOneWidget);
        // Beside the list, the first book takes the removed one's place.
        if (split) expect(find.text('Started Oct 2, 2026'), findsOneWidget);
        await tester.tap(find.text('Undo'));
        await tester.pumpAndSettle();
        expect(find.text('13 books'), findsOneWidget);
        // Back where it stood: sixth.
        final rows = tester
            .widgetList<CarbonListTile>(find.byType(CarbonListTile))
            .map((t) => (t.title as Text).data)
            .toList();
        expect(rows[5], 'Stoner');
      },
    );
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
    await tester.tap(find.byIcon(CarbonIcons.calendar));
    await tester.pumpAndSettle();
    await tester.tap(find.text('15'));
    await tester.pumpAndSettle();
    expect(find.text('Not started'), findsNothing);
    await tester.tap(find.byIcon(CarbonIcons.calendar));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Clear'));
    await tester.pumpAndSettle();
    expect(find.text('Not started'), findsOneWidget);

    await tester.tap(find.text('Save book'));
    await tester.pumpAndSettle();
    expect(find.text('14 books'), findsOneWidget);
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
        find.descendant(of: row, matching: find.byType(CarbonFrame)),
        findsAtLeastNWidgets(4),
      );
    }
    await tester.tap(find.text('Teal'));
    await tester.pumpAndSettle();
    final accent = CarbonTheme.of(tester.element(find.text('Ink')))
        .colors
        .interactive;
    final brightness = CarbonTheme.of(tester.element(find.text('Ink')))
        .colors
        .brightness;
    final teal = shelfInks.last;
    expect(
      accent,
      (brightness == Brightness.light ? teal.day : teal.night)
          .colors
          .interactive,
    );
    handle.dispose();
  });
}
