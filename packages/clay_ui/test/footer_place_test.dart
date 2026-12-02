// ClayScreen's footer, the page's one coral key, by the window's width. On a
// phone it takes the page's width at the page's foot, in the thumb's reach,
// as its docs say: it had kept the width of its words at the foot's start,
// loosened by the Align round it. From 600 wide it keeps its own width at
// the start of the page's column, right under the body while the body is
// shorter than the window, and at the window's foot once the body is
// taller: at 1440 a short form's "Save book" had stood about 300 px under
// its last field, fixed to the window's foot.
import 'package:clay_ui/clay_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' show MaterialApp;

Finder _face(Finder of) =>
    find.descendant(of: of, matching: find.byType(ClaySurface)).first;

Future<void> _pump(
  WidgetTester tester, {
  required Size size,
  required TextDirection direction,
  int fields = 2,
  bool scroll = true,
  double? maxWidth,
}) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = size;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      builder: (context, app) => ClayTheme(
        data: ClayThemeData.clay(Brightness.light),
        child: Directionality(textDirection: direction, child: app!),
      ),
      home: ClayScreen(
        maxWidth: maxWidth,
        scroll: scroll,
        topBar: const ClayTopBar(title: Text('Add a book')),
        footer: ClayButton.filled(
          onPressed: () {},
          child: const Text('Save book'),
        ),
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: ClaySpacing.large,
          children: [
            for (var i = 0; i < fields; i++)
              ClayTextField(key: ValueKey(i), labelText: 'Field $i'),
          ],
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

Rect _key(WidgetTester tester) =>
    tester.getRect(_face(find.byType(ClayButton)));

Rect _field(WidgetTester tester, int i) =>
    tester.getRect(_face(find.byKey(ValueKey(i))));

void main() {
  for (final direction in TextDirection.values) {
    final d = direction.name;
    for (final fields in [2, 30]) {
      testWidgets('at 390 the footer key takes the page\'s width at its foot '
          '($fields fields, $d)', (tester) async {
        await _pump(
          tester,
          size: const Size(390, 844),
          direction: direction,
          fields: fields,
        );
        final key = _key(tester);
        final margin = ClaySpacing.pageMargin(390);
        expect(
          key.left,
          moreOrLessEquals(margin, epsilon: 0.5),
          reason: '$key',
        );
        expect(
          key.right,
          moreOrLessEquals(390 - margin, epsilon: 0.5),
          reason: '$key',
        );
        expect(
          key.bottom,
          moreOrLessEquals(844 - ClaySpacing.medium, epsilon: 0.5),
          reason: 'the key ($key) is not at the page\'s foot',
        );
      });
    }

    for (final width in [768.0, 1440.0]) {
      testWidgets('at ${width.round()} the footer key stands right under a '
          'short body, at its start ($d)', (tester) async {
        await _pump(tester, size: Size(width, 900), direction: direction);
        final key = _key(tester);
        final last = _field(tester, 1);
        final rtl = direction == TextDirection.rtl;
        expect(
          key.top - last.bottom,
          lessThanOrEqualTo(ClaySpacing.huge),
          reason: 'the key ($key) stands far under the last field ($last)',
        );
        expect(key.top, greaterThan(last.bottom));
        expect(
          rtl ? key.right : key.left,
          moreOrLessEquals(rtl ? last.right : last.left, epsilon: 0.5),
          reason: 'the key ($key) does not start under the body ($last)',
        );
        expect(key.width, lessThan(last.width / 2));
      });

      testWidgets('at ${width.round()} the footer key stands at the window\'s '
          'foot under a body taller than the window ($d)', (tester) async {
        await _pump(
          tester,
          size: Size(width, 900),
          direction: direction,
          fields: 30,
        );
        final key = _key(tester);
        expect(
          key.bottom,
          moreOrLessEquals(900 - ClaySpacing.medium, epsilon: 0.5),
          reason: 'the key ($key) is not at the window\'s foot',
        );
      });
    }

    testWidgets('at 1440 with scroll false the body takes the height left and '
        'the key stands at the foot ($d)', (tester) async {
      await _pump(
        tester,
        size: const Size(1440, 900),
        direction: direction,
        scroll: false,
      );
      expect(
        _key(tester).bottom,
        moreOrLessEquals(900 - ClaySpacing.medium, epsilon: 0.5),
      );
    });

    testWidgets('at 1440 on a reading column the key stands under the short '
        'form at its start ($d)', (tester) async {
      await _pump(
        tester,
        size: const Size(1440, 900),
        direction: direction,
        maxWidth: ClayMetrics.readingWidth,
      );
      final key = _key(tester);
      final last = _field(tester, 1);
      final rtl = direction == TextDirection.rtl;
      expect(
        last.width,
        moreOrLessEquals(ClayMetrics.readingWidth, epsilon: 0.5),
      );
      expect(key.top - last.bottom, lessThanOrEqualTo(ClaySpacing.huge));
      expect(
        rtl ? key.right : key.left,
        moreOrLessEquals(rtl ? last.right : last.left, epsilon: 0.5),
      );
    });
  }
}
