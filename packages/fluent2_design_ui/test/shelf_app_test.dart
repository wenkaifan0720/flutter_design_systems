// The example, Shelf, as an adopter would use it, at a phone's width and a
// desktop's: a book opens over the list while the three places stay in reach
// of a screen reader, the form checks its fields before it saves, deleting
// asks first, and settings change the appearance and the palette, each
// palette's colours beside its name.
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core_test/ui_core_test.dart';
import 'package:fluent2_design_ui/fluent2_design_ui.dart';

// The example app is the adopter's copy, tested where it stands.
// ignore: avoid_relative_lib_imports
import '../example/lib/main.dart';

const _look = 'Fluent 2';

Future<void> _app(WidgetTester tester, double width) async {
  tester.view
    ..physicalSize = Size(width, 900)
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(ShelfApp());
  await tester.pumpAndSettle();
}

Future<void> _tap(WidgetTester tester, Finder target) async {
  await tester.ensureVisible(target);
  await tester.pumpAndSettle();
  await tester.tap(target);
  await tester.pumpAndSettle();
}

Finder _button(String label) => find.byWidgetPredicate(
  (w) => w is Fluent2IconButton && w.semanticLabel == label,
);

// Lets a toast run out, so no timer outlives the test.
Future<void> _toastsDone(WidgetTester tester) async {
  await tester.pump(const Duration(seconds: 10));
  await tester.pumpAndSettle();
}

void main() {
  for (final width in const [390.0, 800.0, 1440.0]) {
    final at = '(${width.toInt()})';

    testWidgets('a book opens over the list; the places stay in reach $at', (
      tester,
    ) async {
      await _app(tester, width);
      expect(find.text('Middlemarch'), findsOneWidget);
      const DesignControlNodesCheck(look: _look)
          .check(tester.element(find.byType(BooksPage)))
          .verify();
      await _tap(tester, find.text('Middlemarch'));
      // From 720 wide the book opens beside the list, its author in the row
      // and in the form; on a phone it opens on a page of its own.
      final beside = find.byType(BookPage).evaluate().isEmpty;
      expect(
        find.text('George Eliot'),
        beside ? findsNWidgets(2) : findsOneWidget,
      );
      if (width < 640) {
        // On a phone the bar steps away for a pushed page, and back brings
        // it again.
        expect(find.text('Settings').hitTestable(), findsNothing);
        await Navigator.of(tester.element(find.byType(BookPage))).maybePop();
        await tester.pumpAndSettle();
        expect(find.text('Settings').hitTestable(), findsOneWidget);
      } else {
        // On the desktop the sidebar stays, in reach of a screen reader.
        const DesignNavigationCheck(look: _look)
            .check(
              tester.element(find.byType(ShelfApp)),
              destinations: ['Books', 'Reading', 'Settings'],
            )
            .verify();
      }
    });

    testWidgets('the form checks its fields, then saves $at', (tester) async {
      await _app(tester, width);
      await _tap(tester, _button('Add a book').first);
      await _tap(tester, find.text('Save'));
      expect(find.text('Enter the title'), findsOneWidget);
      final form = tester.element(find.byType(BookForm));
      const DesignFieldSemanticsCheck(look: _look).check(form).verify();
      const DesignControlNodesCheck(look: _look).check(form).verify();
      await tester.enterText(find.byType(EditableText).at(0), 'Wolf Hall');
      await tester.enterText(find.byType(EditableText).at(1), 'Hilary Mantel');
      await _tap(tester, find.text('Save'));
      expect(
        find.byWidgetPredicate((w) => w is BookForm && !w.beside),
        findsNothing,
        reason: 'the new book\'s page goes back',
      );
      expect(find.text('Wolf Hall'), findsOneWidget);
      expect(find.text('Saved "Wolf Hall"'), findsOneWidget);
      await _toastsDone(tester);
    });

    testWidgets('deleting a book asks first $at', (tester) async {
      await _app(tester, width);
      // From 720 wide the first book, Stoner, stands open beside the list and
      // its bar holds Delete; on a phone a row pushes the book's page, with
      // Delete in its footer.
      final beside = find
          .byWidgetPredicate((w) => w is BookForm && w.beside)
          .evaluate()
          .isNotEmpty;
      if (!beside) {
        // The first row is in view; scrolling it to the top would slide it
        // under the translucent bar.
        await tester.tap(find.text('Stoner'));
        await tester.pumpAndSettle();
      }
      final delete = beside ? _button('Delete') : find.text('Delete');
      await _tap(tester, delete);
      expect(find.text('Delete "Stoner"?'), findsOneWidget);
      await _tap(tester, find.text('Keep'));
      expect(find.text('John Williams'), findsWidgets);
      await _tap(tester, delete);
      await _tap(tester, find.text('Delete').last);
      expect(find.byType(BookPage), findsNothing);
      expect(find.text('Stoner'), findsNothing);
      expect(find.text('Deleted "Stoner"'), findsOneWidget);
      await _toastsDone(tester);
    });

    testWidgets('settings change the appearance and the palette $at', (
      tester,
    ) async {
      await _app(tester, width);
      // The rail at 800 shows the places' glyphs; each is named.
      await _tap(tester, find.bySemanticsLabel(RegExp('^Settings')).first);
      Fluent2ThemeData theme() =>
          tester.element(find.byType(SettingsPage)).fluent2Theme;
      await _tap(tester, find.text('Dark'));
      expect(theme().isDark, isTrue);
      await _tap(tester, find.text('Berry'));
      expect(theme().id, 'berry');
      expect(theme().isDark, isTrue);
      await _tap(tester, find.text('Light'));
      expect(theme().isDark, isFalse);
    });

    testWidgets('each palette shows its colours beside its name $at', (
      tester,
    ) async {
      await _app(tester, width);
      await _tap(tester, find.bySemanticsLabel(RegExp('^Settings')).first);
      for (final dark in [false, true]) {
        if (dark) await _tap(tester, find.text('Dark'));
        final brightness = dark ? Brightness.dark : Brightness.light;
        for (final palette in Fluent2ThemeData.palettes) {
          final swatches = find.byWidgetPredicate(
            (w) => w is PaletteSwatches && w.palette == palette,
          );
          expect(swatches, findsOneWidget, reason: palette.label);
          final dots = find.descendant(
            of: swatches,
            matching: find.byType(Container),
          );
          expect(
            [
              for (final dot in tester.widgetList<Container>(dots))
                (dot.decoration! as BoxDecoration).color,
            ],
            // The ground's tile, then the colours on it.
            [
              palette.swatchesFor(brightness).last,
              ...palette
                  .swatchesFor(brightness)
                  .take(palette.swatchesFor(brightness).length - 1),
            ],
            reason: '${palette.label} ${brightness.name}',
          );
          // Beside its name, on its line, after it.
          final name = tester.getRect(find.text(palette.label));
          final shown = tester.getRect(swatches);
          expect((shown.center.dy - name.center.dy).abs(), lessThan(2));
          expect(shown.left, greaterThan(name.right));
          expect(shown.left - name.right, lessThan(16));
          // A screen reader hears the name alone.
          expect(
            find.bySemanticsLabel(palette.label),
            findsOneWidget,
            reason: palette.label,
          );
        }
      }
    });
  }
}
