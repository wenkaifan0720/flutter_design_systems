// The example, Shelf, as an adopter would use it, at a phone's width and a
// desktop's: a book opens over the list (beside it on a wide window) while the
// three places stay in reach of a screen reader, the form checks its fields
// before it saves, deleting asks first, and settings change the appearance
// and the palette, each palette's colours beside its name.
import 'package:appliance_ui/appliance_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core_test/ui_core_test.dart';

// The example app is the adopter's copy, tested where it stands.
// ignore: avoid_relative_lib_imports
import '../example/lib/main.dart';

const _look = 'Appliance';

Future<void> _app(WidgetTester tester, double width) async {
  tester.view
    ..physicalSize = Size(width, 900)
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final app = ShelfApp();
  addTearDown(app.library.dispose);
  await tester.pumpWidget(app);
  await tester.pumpAndSettle();
}

Future<void> _tap(WidgetTester tester, Finder target) async {
  await tester.ensureVisible(target);
  await tester.pumpAndSettle();
  await tester.tap(target);
  await tester.pumpAndSettle();
}

Finder _button(String label) => find.byWidgetPredicate(
  (w) => w is ApplianceIconButton && w.semanticLabel == label,
);

// Whether a book stands open beside the list, as on a wide window.
bool _beside() => find
    .byWidgetPredicate((w) => w is BookForm && w.beside)
    .evaluate()
    .isNotEmpty;

// Lets a toast run out, so no timer outlives the test.
Future<void> _toastsDone(WidgetTester tester) async {
  await tester.pump(const Duration(seconds: 10));
  await tester.pumpAndSettle();
}

void main() {
  setUpAll(applianceLoadFonts);

  for (final width in const [390.0, 800.0, 1440.0]) {
    final at = '(${width.toInt()})';

    testWidgets('a book opens over the list; the places stay in reach $at', (
      tester,
    ) async {
      await _app(tester, width);
      expect(find.text('Middlemarch'), findsOneWidget);
      const DesignControlNodesCheck(label: _look)
          .check(tester.element(find.byType(BooksPage)))
          .verify();
      await _tap(tester, find.text('Middlemarch'));
      // Beside the list its author stands in a field too.
      final beside = _beside();
      expect(
        find.text('George Eliot'),
        beside ? findsNWidgets(2) : findsOneWidget,
      );
      if (width < 600) {
        // On a phone the key strip steps away for a pushed page, and back
        // brings it again.
        expect(find.text('Settings').hitTestable(), findsNothing);
        await Navigator.of(tester.element(find.byType(BookPage))).maybePop();
        await tester.pumpAndSettle();
        expect(find.text('Settings').hitTestable(), findsOneWidget);
      } else {
        // On the desktop the rail or the side panel stays, in reach of a
        // screen reader.
        const DesignNavigationCheck(label: _look)
            .check(
              tester.element(find.byType(ShelfApp)),
              destinations: ['Books', 'Reading', 'Settings'],
            )
            .verify();
        if (!beside) {
          await Navigator.of(tester.element(find.byType(BookPage))).maybePop();
          await tester.pumpAndSettle();
        }
      }
      expect(find.byType(BookPage), findsNothing);
      if (!beside) expect(find.text('Middlemarch'), findsOneWidget);
    });

    testWidgets('the form checks its fields, then saves $at', (tester) async {
      await _app(tester, width);
      await _tap(tester, _button('Add a book').first);
      await _tap(tester, find.text('Save'));
      expect(find.text('Enter the title'), findsOneWidget);
      final form = tester.element(find.byType(BookForm));
      const DesignFieldSemanticsCheck(label: _look).check(form).verify();
      const DesignControlNodesCheck(label: _look).check(form).verify();
      await tester.enterText(find.byType(EditableText).at(0), 'Circe');
      await tester.enterText(
        find.byType(EditableText).at(1),
        'Madeline Miller',
      );
      await _tap(tester, find.text('Save').first);
      expect(
        find.byWidgetPredicate((w) => w is BookForm && !w.beside),
        findsNothing,
      );
      expect(find.text('Circe'), findsOneWidget);
      expect(find.text('Saved "Circe"'), findsOneWidget);
      await _toastsDone(tester);
    });

    testWidgets('deleting a book asks first $at', (tester) async {
      await _app(tester, width);
      // A wide window has the first book open beside the list, its Delete in
      // the book's bar; narrower ones push the book's page.
      final beside = _beside();
      if (!beside) await _tap(tester, find.text('Stoner'));
      Finder delete() => beside ? _button('Delete') : find.text('Delete');
      await _tap(tester, delete());
      expect(find.text('Delete "Stoner"?'), findsOneWidget);
      await _tap(tester, find.text('Keep'));
      expect(
        find.text('John Williams'),
        beside ? findsNWidgets(2) : findsOneWidget,
      );
      await _tap(tester, delete());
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
      // The rail shows the places' glyphs; each is named.
      await _tap(tester, find.bySemanticsLabel(RegExp('^Settings')).first);
      ApplianceThemeData theme() =>
          ApplianceTheme.of(tester.element(find.byType(SettingsPage)));
      final second = shelfPalettes[1];
      await _tap(tester, find.text('Dark'));
      expect(theme().brightness, Brightness.dark);
      await _tap(tester, find.text(second.label));
      expect(
        theme().colors.signal,
        ApplianceThemeData.fromPalette(second, Brightness.dark).colors.signal,
      );
      expect(theme().brightness, Brightness.dark);
      await _tap(tester, find.text('Light'));
      expect(theme().brightness, Brightness.light);
    });

    testWidgets('each palette shows its finish sample beside its name $at', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await _app(tester, width);
      await _tap(tester, find.bySemanticsLabel(RegExp('^Settings')).first);
      for (final dark in [false, true]) {
        if (dark) await _tap(tester, find.text('Dark'));
        final brightness = dark ? Brightness.dark : Brightness.light;
        for (final palette in shelfPalettes) {
          final swatches = find.byWidgetPredicate(
            (w) => w is AppliancePaletteSwatch && w.palette == palette,
          );
          expect(swatches, findsOneWidget, reason: palette.label);
          // Its plastic is the chip, its signal the lamp lit in it, as they
          // show in the brightness on screen.
          final colours = palette.swatchesFor(brightness);
          expect(
            find
                .descendant(of: swatches, matching: find.byType(CustomPaint))
                .first,
            paints
              ..rrect()
              ..rrect(color: colours.last),
            reason: '${palette.label} ${brightness.name}',
          );
          expect(
            tester
                .widget<ApplianceLamp>(
                  find.descendant(
                    of: swatches,
                    matching: find.byType(ApplianceLamp),
                  ),
                )
                .color,
            colours.first,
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
      semantics.dispose();
    });
  }
}
