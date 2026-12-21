// A date range field writes its span as Flutter's Material range picker does:
// a year the two days share once, none in the current year; and in Arabic, in
// Pixel's wide letters, the span stays on one line in a phone's field.
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pixel_art_ui/pixel_art_ui.dart';
import 'package:ui_core/ui_core.dart';

final _today = DateTime(2026, 12, 21);

Future<void> _field(
  WidgetTester tester,
  PixelDateRange span, {
  Locale locale = const Locale('en'),
}) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = const Size(390, 844);
  addTearDown(tester.view.reset);
  tester.platformDispatcher
    ..localeTestValue = locale
    ..localesTestValue = [locale];
  addTearDown(tester.platformDispatcher.clearLocaleTestValue);
  addTearDown(tester.platformDispatcher.clearLocalesTestValue);
  await tester.pumpWidget(
    PixelApp(
      debugShowCheckedModeBanner: false,
      supportedLocales: RawWidgetsLocalizations.supportedLocales,
      home: Padding(
        padding: const EdgeInsets.all(16),
        child: Align(
          alignment: AlignmentDirectional.topStart,
          child: PixelDateRangePicker(
            labelText: 'Dates',
            value: span,
            currentDate: _today,
            firstDate: DateTime(2026),
            lastDate: DateTime(2027, 12, 31),
            onChanged: (_) {},
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

RenderParagraph _spanOf(WidgetTester tester) => tester.renderObject(
  find.byWidgetPredicate(
    (w) => w is RichText && w.text.toPlainText().contains('–'),
  ),
);

void main() {
  setUpAll(pixelLoadFonts);

  testWidgets('a span in the current year has no year', (tester) async {
    await _field(
      tester,
      PixelDateRange(start: DateTime(2026, 9, 7), end: DateTime(2026, 12, 18)),
    );
    expect(_spanOf(tester).text.toPlainText(), 'Sep 7 – Dec 18');
  });

  testWidgets('a span in another year writes it once', (tester) async {
    await _field(
      tester,
      PixelDateRange(start: DateTime(2027, 3, 1), end: DateTime(2027, 4, 2)),
    );
    expect(_spanOf(tester).text.toPlainText(), 'Mar 1 – Apr 2, 2027');
  });

  testWidgets('a span across two years writes both', (tester) async {
    await _field(
      tester,
      PixelDateRange(start: DateTime(2026, 12, 28), end: DateTime(2027, 1, 3)),
    );
    expect(_spanOf(tester).text.toPlainText(), 'Dec 28, 2026 – Jan 3, 2027');
  });

  testWidgets('in Arabic the span stays on one line on a phone', (
    tester,
  ) async {
    await _field(
      tester,
      PixelDateRange(start: DateTime(2026, 9, 7), end: DateTime(2026, 12, 18)),
      locale: const Locale('ar'),
    );
    final span = _spanOf(tester);
    final one = TextPainter(
      text: span.text,
      textDirection: span.textDirection,
      textScaler: span.textScaler,
      maxLines: 1,
    )..layout();
    addTearDown(one.dispose);
    expect(span.size.height, one.height, reason: span.text.toPlainText());
  });
}
