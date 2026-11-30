// The example app, Shelf, does what its pages say: on a phone a book opens its
// page, on a desk it stands open beside the list, a delete asks first and pops with the answer, the form
// says what is missing and saves what is there, and settings change the
// palette and the appearance, each palette shown by its colours.
import 'package:flutter_test/flutter_test.dart';
import 'package:frosted_ui_example/main.dart';
import 'package:frosted_ui/frosted_ui.dart';

Future<Library> _pump(WidgetTester t, {double width = 390}) async {
  t.view.physicalSize = Size(width, width < 600 ? 844 : 900);
  t.view.devicePixelRatio = 1;
  addTearDown(t.view.reset);
  final app = ShelfApp();
  await t.pumpWidget(app);
  await t.pumpAndSettle();
  expect(t.takeException(), isNull);
  return app.library;
}

void main() {
  testWidgets('on a phone a book opens its page; a delete asks first', (
    t,
  ) async {
    final library = await _pump(t);
    await t.tap(find.text('Middlemarch'));
    await t.pumpAndSettle();
    expect(find.text('George Eliot'), findsOneWidget);
    await t.tap(find.text('Delete'));
    await t.pumpAndSettle();
    expect(find.text('Delete "Middlemarch"?'), findsOneWidget);
    await t.tap(find.text('Keep'));
    await t.pumpAndSettle();
    expect(library.books.map((b) => b.title), contains('Middlemarch'));
    await t.tap(find.text('Delete'));
    await t.pumpAndSettle();
    await t.tap(find.text('Delete').last);
    await t.pumpAndSettle();
    expect(library.books.map((b) => b.title), isNot(contains('Middlemarch')));
    expect(find.text('Deleted "Middlemarch"'), findsOneWidget);
    expect(find.text('Stoner'), findsOneWidget);
  });

  testWidgets('on a desk the open book stands beside the list; Cancel puts '
      'its fields back, Save keeps the change', (t) async {
    final library = await _pump(t, width: 1440);
    Finder field(String text) => find.byWidgetPredicate(
      (w) => w is EditableText && w.controller.text == text,
    );
    // The first book stands open beside the list, the sidebar beside both.
    expect(field('John Williams'), findsOneWidget);
    expect(find.byType(FrostedWordmark), findsOneWidget);
    await t.tap(find.text('Middlemarch'));
    await t.pumpAndSettle();
    await t.enterText(field('George Eliot'), 'Mary Ann Evans');
    await t.pump();
    await t.tap(find.text('Cancel'));
    await t.pumpAndSettle();
    expect(field('George Eliot'), findsOneWidget);
    await t.enterText(field('George Eliot'), 'Mary Ann Evans');
    await t.tap(find.text('Save'));
    await t.pumpAndSettle();
    expect(
      library.books.firstWhere((b) => b.title == 'Middlemarch').author,
      'Mary Ann Evans',
    );
  });

  testWidgets('the form says what is missing, then saves', (t) async {
    final library = await _pump(t);
    await t.tap(find.bySemanticsLabel('Add a book'));
    await t.pumpAndSettle();
    await t.tap(find.text('Save'));
    await t.pumpAndSettle();
    expect(find.text('Enter the title'), findsOneWidget);
    await t.enterText(find.byType(EditableText).first, 'Wolf Hall');
    await t.tap(find.text('Save'));
    await t.pumpAndSettle();
    expect(library.books.last.title, 'Wolf Hall');
    expect(find.text('Wolf Hall'), findsOneWidget);
  });

  testWidgets('settings change the palette and the appearance', (t) async {
    final library = await _pump(t);
    await t.tap(find.text('Settings').last);
    await t.pumpAndSettle();
    await t.tap(find.text('Jade'));
    await t.pumpAndSettle();
    expect(library.palette.id, 'jade');
    expect(
      FrostedTheme.of(t.element(find.text('Jade'))).colorScheme.accent,
      shelfTheme(library.palette, Brightness.light).colorScheme.accent,
    );
    // Each palette shows its swatch beside its name, in its colours as they
    // show now.
    final swatches = find.byType(FrostedPaletteSwatch);
    expect([
      for (final s in t.widgetList<FrostedPaletteSwatch>(swatches)) s.palette,
    ], shelfPalettes);
    void paintsAll(Brightness b) {
      for (final (i, p) in shelfPalettes.indexed) {
        final colours = p.swatchesFor(b);
        expect(
          swatches.at(i),
          paints
            ..arc(color: colours.first)
            ..arc(color: colours.last),
        );
      }
    }

    paintsAll(Brightness.light);
    await t.tap(find.text('Dark'));
    await t.pumpAndSettle();
    expect(library.brightness, Brightness.dark);
    paintsAll(Brightness.dark);
    expect(
      FrostedTheme.of(t.element(find.text('Jade'))).brightness,
      Brightness.dark,
    );
  });
}
