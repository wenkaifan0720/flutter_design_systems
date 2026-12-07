// The example app, as a reader copies it: the shelf pushes a book's page and
// its dialog removes the book; the form checks its fields on Save, the first
// wrong one focused each time, adds the book and clears; settings turn the
// appearance and the lacquer, each lacquer's swatches at its row's end. At a
// phone's width the places are the bar, at a tablet's the rail, at a desk's
// the side column under its header.
// ignore_for_file: avoid_relative_lib_imports
import 'package:flutter_test/flutter_test.dart';
import 'package:lacquer_ui/lacquer_ui.dart';
import 'package:ui_core/ui_core.dart';

import '../example/lib/main.dart';
import 'law_support.dart';

/// Words as Lacquer sets them, whatever their case.
Finder words(String text) => find.byWidgetPredicate(
  (w) =>
      w is RichText &&
      w.text.toPlainText().trim().toLowerCase() == text.toLowerCase(),
);

Future<void> openApp(WidgetTester tester, double width) async {
  window(tester, width);
  await tester.pumpWidget(const ShelfApp());
  await settle(tester);
}

Future<void> go(WidgetTester tester, String place) async {
  await tester.tap(words(place).last);
  await settle(tester);
}

bool focusedOn(WidgetTester tester, String label) {
  final field = find.ancestor(
    of: words(label),
    matching: find.byType(LacquerTextField),
  );
  return tester
      .widget<EditableText>(
        find.descendant(of: field, matching: find.byType(EditableText)),
      )
      .focusNode
      .hasPrimaryFocus;
}

void main() {
  setUpAll(loadLacquerFonts);

  for (final (width, mode) in const [
    (390.0, RawNavigationMode.bar),
    (800.0, RawNavigationMode.rail),
    (1440.0, RawNavigationMode.sidebar),
  ]) {
    testWidgets('at $width the places are the ${mode.name}, and a book opens '
        'and goes', (tester) async {
      await openApp(tester, width);
      expect(LacquerScaffold.modeFor(width), mode);
      expect(
        words('Shelf'),
        mode == RawNavigationMode.sidebar ? findsOneWidget : findsNothing,
      );
      expect(words('Middlemarch'), findsOneWidget);
      await tester.tap(words('Piranesi'));
      await settle(tester);
      // The day as the app's language writes it: English, month first.
      expect(words('Oct 2, 2026'), findsOneWidget);
      await tester.tap(words('Remove from the shelf'));
      await settle(tester);
      expect(find.byType(LacquerDialog), findsOneWidget);
      await tester.tap(words('Keep'));
      await settle(tester);
      expect(find.byType(LacquerDialog), findsNothing);
      await tester.tap(words('Remove from the shelf'));
      await settle(tester);
      await tester.tap(words('Remove'));
      await settle(tester);
      expect(words('Piranesi'), findsNothing);
      expect(words('Middlemarch'), findsOneWidget);
    });
  }

  testWidgets('the form focuses the first wrong field on every failed save, '
      'then adds the book and clears', (tester) async {
    await openApp(tester, 390);
    await go(tester, 'Add');
    for (var attempt = 1; attempt <= 2; attempt++) {
      await tester.tap(words('Save'));
      await settle(tester);
      expect(words('Give the book a title.'), findsOneWidget);
      expect(focusedOn(tester, 'Title'), isTrue, reason: 'save $attempt');
    }
    await tester.enterText(
      find.descendant(
        of: find.ancestor(
          of: words('Title'),
          matching: find.byType(LacquerTextField),
        ),
        matching: find.byType(EditableText),
      ),
      'Orlando',
    );
    await tester.tap(words('Save'));
    await settle(tester);
    expect(words('Say who wrote it.'), findsOneWidget);
    expect(focusedOn(tester, 'Author'), isTrue);
    await tester.enterText(
      find.descendant(
        of: find.ancestor(
          of: words('Author'),
          matching: find.byType(LacquerTextField),
        ),
        matching: find.byType(EditableText),
      ),
      'Virginia Woolf',
    );
    await tester.tap(words('Finished'));
    await tester.tap(words('Save'));
    await settle(tester);
    expect(words('Added Orlando'), findsOneWidget);
    expect(words('Say who wrote it.'), findsNothing);
    await go(tester, 'Books');
    expect(words('Orlando'), findsOneWidget);
    expect(words('Read'), findsNWidgets(2));
  });

  testWidgets('settings turn the appearance and the lacquer, swatches at each '
      'row\'s end', (tester) async {
    await openApp(tester, 390);
    await go(tester, 'Settings');
    expect(
      find.byType(LacquerPaletteSwatch),
      findsNWidgets(shelfPalettes.length),
    );
    final group = tester.getRect(
      find.byType(LacquerRadioGroup<RawNamedPalette>),
    );
    for (final e in find.byType(LacquerPaletteSwatch).evaluate()) {
      final box = e.renderObject! as RenderBox;
      final right = box.localToGlobal(Offset(box.size.width, 0)).dx;
      expect(right, moreOrLessEquals(group.right, epsilon: 0.5));
    }
    LacquerColors colors() =>
        LacquerTheme.of(tester.element(find.byType(LacquerPaletteSwatch).first))
            .colors;
    await tester.tap(words('Night'));
    await settle(tester);
    final night = colors();
    expect(night.brightness, Brightness.dark);
    await tester.tap(words('Day'));
    await settle(tester);
    final day = colors();
    expect(day.brightness, Brightness.light);
    expect(day.background, isNot(night.background));
    final second = shelfPalettes[1];
    await tester.tap(words(second.label));
    await settle(tester);
    expect(
      LacquerTheme.of(tester.element(find.byType(LacquerPaletteSwatch).first))
          .colors
          .background,
      LacquerThemeData.fromPalette(second, Brightness.light).colors.background,
    );
  });
}
