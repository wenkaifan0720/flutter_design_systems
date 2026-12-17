// The preview's own states (its design system loading, no such example, the
// design system not loaded) in the page's small grey, as the preview's bare
// app shows them: whole regular words with no underline, left to right in a
// right-to-left preview, on the page's night surface by night; Retry asks
// again.
import 'package:design_system_examples/preview_status.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// The preview's bare app with [status] in it, in [direction] when given.
Widget host(PreviewStatus status, {TextDirection? direction}) => MaterialApp(
  debugShowCheckedModeBanner: false,
  builder: direction == null
      ? null
      : (context, child) =>
            Directionality(textDirection: direction, child: child!),
  home: status,
);

RenderParagraph words(WidgetTester tester, String text) =>
    tester.renderObject<RenderParagraph>(find.text(text));

/// The colour the status lays under its words.
Color surface(WidgetTester tester) => tester
    .widget<ColoredBox>(
      find
          .descendant(
            of: find.byType(PreviewStatus),
            matching: find.byType(ColoredBox),
          )
          .first,
    )
    .color;

void expectPageWords(TextStyle style, Color ink) {
  expect(style.fontWeight, FontWeight.w400);
  expect(style.decoration ?? TextDecoration.none, TextDecoration.none);
  expect(style.fontSize, 13);
  expect(style.color, ink);
}

void main() {
  testWidgets('by day, regular words in the page grey on the white frame', (
    tester,
  ) async {
    await tester.pumpWidget(
      host(const PreviewStatus('Loading preview…', night: false)),
    );
    expectPageWords(
      words(tester, 'Loading preview…').text.style!,
      const Color(0xff5d6156),
    );
    expect(surface(tester).a, 0);
    expect(find.text('Retry'), findsNothing);
  });

  testWidgets('by night, light grey words on the page night surface', (
    tester,
  ) async {
    await tester.pumpWidget(
      host(const PreviewStatus('Example not found.', night: true)),
    );
    expectPageWords(
      words(tester, 'Example not found.').text.style!,
      const Color(0xffa9b1a0),
    );
    expect(surface(tester), const Color(0xff242925));
  });

  testWidgets('left to right and centred in a right-to-left preview', (
    tester,
  ) async {
    await tester.pumpWidget(
      host(
        const PreviewStatus('Loading preview…', night: false),
        direction: TextDirection.rtl,
      ),
    );
    final paragraph = words(tester, 'Loading preview…');
    expect(paragraph.textDirection, TextDirection.ltr);
    final centre = tester.getCenter(find.text('Loading preview…'));
    expect(
      centre.dx,
      closeTo(
        tester.view.physicalSize.width / tester.view.devicePixelRatio / 2,
        0.5,
      ),
    );
  });

  testWidgets('could not load: the same words, and Retry asks again', (
    tester,
  ) async {
    var asked = 0;
    await tester.pumpWidget(
      host(
        PreviewStatus(
          'The preview could not be loaded.',
          night: false,
          onRetry: () => asked++,
        ),
      ),
    );
    expectPageWords(
      words(tester, 'The preview could not be loaded.').text.style!,
      const Color(0xff5d6156),
    );
    final retry = words(tester, 'Retry').text.style!;
    expect(retry.fontWeight, FontWeight.w400);
    expect(retry.fontSize, 13);
    expect(retry.color, const Color(0xff3a5944));
    expect(retry.decoration, TextDecoration.underline);
    await tester.tap(find.text('Retry'));
    expect(asked, 1);
  });
}
