// A reorderable list's "Move up" and "Move down" from 480 wide: beside an
// item's words while they leave the words room for their longest word,
// under the words when they don't (German at 150%, Arabic at 200%), so
// nothing overflows. In English at the usual size they stand beside.
import 'package:civic_ui/civic_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core_test/ui_core_test.dart';

/// Shows [part] on a page [width] wide, in [locale], its words at [text] times their size.
Future<void> _show(
  WidgetTester tester,
  Widget part, {
  double width = 390,
  double text = 2,
  Locale locale = const Locale('ar'),
}) async {
  tester.view
    ..physicalSize = Size(width, 1600)
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  tester.platformDispatcher.textScaleFactorTestValue = text;
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
  await tester.pumpWidget(
    CivicApp(
      locale: locale,
      supportedLocales: const [Locale('en'), Locale('ar'), Locale('de')],
      home: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: part,
      ),
    ),
  );
  await tester.pumpAndSettle();
}

Widget _list() => CivicReorderableList<String>(
  items: const ['Proof of address', 'Passport'],
  labelOf: (d) => d,
  onReorder: (from, to) {},
);

void main() {
  for (final (locale, text) in const [
    (Locale('de'), 1.5),
    (Locale('ar'), 2.0),
  ]) {
    for (final width in const [600.0, 800.0]) {
      testWidgets('the moves go under the words at ${width.toInt()}, '
          '${locale.languageCode}, ${(text * 100).toInt()}%', (tester) async {
        await _show(tester, _list(), width: width, text: text, locale: locale);
        expect(tester.takeException(), isNull);
        const DesignOverflowCheck(label: 'Civic')
            .check(tester.element(find.byType(CivicReorderableList<String>)))
            .verify();
        final words = tester.getRect(find.text('Passport'));
        final link = tester.getRect(
          find.descendant(
            of: find.byType(CivicLink).last,
            matching: find.byType(RichText),
          ),
        );
        expect(link.top, greaterThanOrEqualTo(words.bottom));
      });
    }
  }

  testWidgets('the moves stand beside the words in English at 600', (
    tester,
  ) async {
    await _show(
      tester,
      _list(),
      width: 600,
      text: 1,
      locale: const Locale('en'),
    );
    expect(tester.takeException(), isNull);
    final words = tester.getRect(find.text('Passport'));
    final down = tester.getRect(find.text('Move down').last);
    expect(down.top, lessThan(words.bottom));
    expect(down.left, greaterThan(words.left));
  });
}
