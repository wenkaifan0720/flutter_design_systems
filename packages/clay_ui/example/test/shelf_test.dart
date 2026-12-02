// Shelf, the example app, works end to end: a book opens on its own page on
// a phone and beside the list on a desk, deleting it asks first and Undo brings it back where it
// stood, saving the form without a title says so at the field, and a palette
// chosen in Settings colours the app. The palettes (Clay's and two of
// Shelf's own) are a radio group, one choice of three to a screen reader; at the
// end of a phone page its last line stands clear of the dock's fade.
import 'package:clay_ui/clay_ui.dart';
import 'package:clay_ui_example/main.dart';
import 'package:flutter_test/flutter_test.dart';

Future<Shelf> _open(WidgetTester tester, double width) async {
  tester.view
    ..physicalSize = Size(width, 900)
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final shelf = Shelf.sample();
  await tester.pumpWidget(ShelfApp(shelf: shelf));
  await tester.pumpAndSettle();
  return shelf;
}

void main() {
  setUpAll(clayLoadFonts);

  testWidgets(
    'on a phone a book opens its own page; Undo brings a deleted one back',
    (tester) async {
      final shelf = await _open(tester, 390);
      await tester.tap(find.text('Beloved'));
      await tester.pumpAndSettle();
      expect(find.text('Toni Morrison'), findsOneWidget);

      await tester.tap(find.text('Delete book'));
      await tester.pumpAndSettle();
      expect(find.text('Delete “Beloved”?'), findsOneWidget);
      await tester.tap(find.text('Delete book').last);
      await tester.pumpAndSettle();
      expect(shelf.byId('4'), isNull);
      expect(find.text('Deleted “Beloved”'), findsOneWidget);
      await tester.tap(find.text('Undo'));
      await tester.pumpAndSettle();
      expect(shelf.books.map((b) => b.id), [
        for (var i = 1; i <= 13; i++) '$i',
      ]);
    },
  );

  testWidgets(
    'on a desk the open book stands beside the list and the sidebar; Cancel '
    'puts its answers back, Save keeps the change',
    (tester) async {
      final shelf = await _open(tester, 1440);
      Finder field(String text) => find.byWidgetPredicate(
        (w) => w is EditableText && w.controller.text == text,
      );
      expect(find.byType(ClaySidebar), findsOneWidget);
      expect(field('George Eliot'), findsOneWidget);
      await tester.tap(find.text('Beloved'));
      await tester.pumpAndSettle();
      Future<void> press(String label) async {
        await tester.ensureVisible(find.text(label));
        await tester.pumpAndSettle();
        await tester.tap(find.text(label));
        await tester.pumpAndSettle();
      }

      await tester.enterText(field('Toni Morrison'), 'Chloe Wofford');
      await tester.pump();
      await press('Cancel');
      expect(field('Toni Morrison'), findsOneWidget);
      await tester.enterText(field('Toni Morrison'), 'Chloe Wofford');
      await press('Save changes');
      expect(shelf.byId('4')!.author, 'Chloe Wofford');
      // The toast's time runs out, so no timer is left.
      await tester.pump(const Duration(seconds: 30));
      await tester.pumpAndSettle();
    },
  );

  testWidgets('keeping a book leaves it where it is', (tester) async {
    final shelf = await _open(tester, 390);
    await tester.tap(find.text('Beloved'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete book'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Keep it'));
    await tester.pumpAndSettle();
    expect(shelf.byId('4'), isNotNull);
    expect(find.text('Toni Morrison'), findsOneWidget);
  });

  testWidgets('a form saved without a title says so at the field', (
    tester,
  ) async {
    final shelf = await _open(tester, 390);
    await tester.tap(find.text('Add'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save book'));
    await tester.pumpAndSettle();
    expect(find.text('Enter the book’s title'), findsOneWidget);
    expect(shelf.books, hasLength(13));

    await tester.enterText(find.byType(EditableText).first, 'Emma');
    await tester.pump();
    expect(find.text('Enter the book’s title'), findsNothing);
    await tester.tap(find.text('Save book'));
    await tester.pumpAndSettle();
    expect(shelf.books.first.title, 'Emma');
    expect(shelf.books.first.started, isNull);
    // Back on Books, with the new book at the top.
    expect(find.text('14 books'), findsOneWidget);
  });

  testWidgets('a palette chosen in Settings colours the app', (tester) async {
    final shelf = await _open(tester, 390);
    await tester.tap(find.text('Settings'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Teal'));
    await tester.pumpAndSettle();
    expect(shelf.palette.id, 'teal');
    final accent = ClayTheme.of(tester.element(find.text('Colour')))
        .colors
        .accent;
    expect(
      accent,
      ClayThemeData.fromPalette(
        shelfPalettes[1],
        Brightness.light,
      ).colors.accent,
    );
  });
  testWidgets('the palettes in Settings are one choice of three', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    final shelf = await _open(tester, 390);
    await tester.tap(find.text('Settings'));
    await tester.pumpAndSettle();
    expect(shelfPalettes, hasLength(3));
    for (final palette in shelfPalettes) {
      expect(
        tester.getSemantics(find.bySemanticsLabel(palette.label)),
        isSemantics(
          label: palette.label,
          isInMutuallyExclusiveGroup: true,
          hasCheckedState: true,
          isChecked: palette.id == shelf.palette.id,
          hasTapAction: true,
          hasFocusAction: true,
          isFocusable: true,
          hasEnabledState: true,
          isEnabled: true,
        ),
        reason: '${palette.label} is not a radio of the group',
      );
    }
    handle.dispose();
  });

  testWidgets("at a phone page's end its last line stands clear of the "
      "dock's fade", (tester) async {
    await _open(tester, 390);
    // A short phone, so the page scrolls.
    tester.view.physicalSize = const Size(390, 640);
    await tester.tap(find.text('Settings'));
    await tester.pumpAndSettle();
    final page = find
        .descendant(
          of: find.ancestor(
            of: find.text('Colour'),
            matching: find.byType(ClayScreen),
          ),
          matching: find.byType(Scrollable),
        )
        .first;
    final position = tester.state<ScrollableState>(page).position;
    expect(position.maxScrollExtent, greaterThan(0));
    position.jumpTo(position.maxScrollExtent);
    await tester.pumpAndSettle();
    final last = tester
        .widgetList(find.descendant(of: page, matching: find.byType(RichText)))
        .map((line) => tester.getRect(find.byWidget(line)).bottom)
        .reduce((a, b) => a > b ? a : b);
    final fade =
        tester.getRect(find.byType(ClayNavigationBar)).top - ClaySpacing.large;
    expect(
      last,
      lessThanOrEqualTo(fade),
      reason: 'the last line ends at $last, in the fade from $fade',
    );
  });

  testWidgets("the reading goal's slider says a count of books", (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    final shelf = await _open(tester, 390);
    await tester.tap(find.text('Settings'));
    await tester.pumpAndSettle();
    expect(
      tester.getSemantics(find.bySemanticsLabel('Books to finish this year')),
      isSemantics(isSlider: true, value: '${shelf.goal} books'),
    );
    handle.dispose();
  });

  for (final width in [390.0, 1440.0]) {
    testWidgets("at ${width.round()} Settings' labels start at their controls' "
        'edge', (tester) async {
      await _open(tester, width);
      await tester.tap(find.text('Settings'));
      await tester.pumpAndSettle();
      final fields = find.byType(ClayFormField);
      expect(fields, findsWidgets);
      for (final field in fields.evaluate()) {
        final words = tester.widget<ClayFormField>(find.byWidget(field.widget));
        final label = tester.getRect(
          find.descendant(
            of: find.byWidget(field.widget),
            matching: find.text(words.labelText!),
          ),
        );
        final control = tester.getRect(
          find
              .descendant(
                of: find.byWidget(field.widget),
                matching: find.byWidgetPredicate(
                  (w) =>
                      w is ClaySegmentedButton ||
                      w is ClayRadioGroup ||
                      w is ClaySlider,
                ),
              )
              .first,
        );
        expect(
          label.left,
          moreOrLessEquals(control.left, epsilon: 0.5),
          reason:
              '"${words.labelText}" starts at ${label.left}, its control '
              'at ${control.left}',
        );
      }
    });
  }

  testWidgets("the form's Save key stands across a phone's foot", (
    tester,
  ) async {
    await _open(tester, 390);
    await tester.tap(find.text('Add'));
    await tester.pumpAndSettle();
    final key = tester.getRect(
      find
          .ancestor(
            of: find.text('Save book'),
            matching: find.byType(ClaySurface),
          )
          .first,
    );
    final margin = ClaySpacing.pageMargin(390);
    expect(key.left, moreOrLessEquals(margin, epsilon: 0.5));
    expect(key.right, moreOrLessEquals(390 - margin, epsilon: 0.5));
  });

  testWidgets("at 1440 the form's Save key stands right under its fields, at "
      'their start', (tester) async {
    await _open(tester, 1440);
    await tester.tap(find.text('Add'));
    await tester.pumpAndSettle();
    final key = tester.getRect(
      find
          .ancestor(
            of: find.text('Save book'),
            matching: find.byType(ClaySurface),
          )
          .first,
    );
    final date = tester.getRect(find.byType(ClayDatePicker));
    expect(key.top, greaterThan(date.bottom));
    expect(key.top - date.bottom, lessThanOrEqualTo(ClaySpacing.huge));
    expect(key.left, moreOrLessEquals(date.left, epsilon: 0.5));
  });
}
