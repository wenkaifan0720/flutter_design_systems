// A page's top bar keeps to the page's column with its margins, as
// Carbon's header spans its container: its keys flush with its ends (48
// square, `.cds--header__action`), the page's margin past the content's
// edges, left to right and right to left; on a phone the column is the
// screen. The footer: fixed at the window's foot on a phone; from 600 wide
// its keys stand at the column's end right under a short body, as a form's
// Save follows its fields, and at the window's foot under a body taller
// than the window. It had stood at the window's foot at every width, far
// under a short form.
import 'package:material_ui/material_ui.dart' show MaterialApp;
import 'package:flutter_test/flutter_test.dart';
import 'package:carbon_ui/carbon_ui.dart';

Future<void> _page(
  WidgetTester tester, {
  required double width,
  double height = 900,
  TextDirection direction = TextDirection.ltr,
  bool long = false,
}) async {
  tester.view
    ..physicalSize = Size(width, height)
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      debugShowCheckedModeBanner: false,
      builder: (context, child) => CarbonHost(child: child!),
      home: Directionality(
        textDirection: direction,
        child: CarbonScreen(
          topBar: CarbonAppBar(
            title: const Text('Piranesi'),
            onBack: () {},
            actions: [
              CarbonIconButton(
                icon: const Icon(CarbonIcons.edit),
                semanticLabel: 'Edit',
                onPressed: () {},
              ),
            ],
          ),
          footer: CarbonButton.primary(
            onPressed: () {},
            child: const Text('Save'),
          ),
          body: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const CarbonTextField(labelText: 'Title'),
              if (long)
                for (var i = 0; i < 40; i++) Text('A line of the notes $i'),
            ],
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

Rect _field(WidgetTester tester) => tester.getRect(
  find
      .descendant(
        of: find.byType(CarbonTextField),
        matching: find.byType(CarbonFrame),
      )
      .first,
);

void main() {
  for (final width in [390.0, 1440.0]) {
    for (final direction in TextDirection.values) {
      testWidgets(
        'at ${width.round()}, ${direction.name}: the bar keeps to the '
        "page's column",
        (tester) async {
          await _page(tester, width: width, direction: direction);
          final rtl = direction == TextDirection.rtl;
          final field = _field(tester);
          Rect key(IconData icon) => tester.getRect(
            find
                .ancestor(
                  of: find.byIcon(icon),
                  matching: find.byType(CarbonIconButton),
                )
                .first,
          );
          final edit = key(CarbonIcons.edit);
          final back = key(CarbonIcons.arrowLeft);
          final margin = CarbonSpacing.pageMargin(width);
          expect(edit.size, const Size.square(48));
          // The keys stand flush with the bar's ends: the page's margin past
          // the field's box.
          expect(
            rtl ? edit.left : edit.right,
            moreOrLessEquals(
              rtl ? field.left - margin : field.right + margin,
              epsilon: 2,
            ),
            reason: 'Edit at $edit, the field at $field',
          );
          expect(
            rtl ? back.right : back.left,
            moreOrLessEquals(
              rtl ? field.right + margin : field.left - margin,
              epsilon: 2,
            ),
          );
        },
      );
    }
  }

  testWidgets("on a phone the footer stands at the window's foot", (
    tester,
  ) async {
    await _page(tester, width: 390, height: 844);
    final save = tester.getRect(find.text('Save'));
    expect(844 - save.bottom, lessThan(CarbonSpacing.spacing07 + 8));
  });

  for (final direction in TextDirection.values) {
    testWidgets('at 1440, ${direction.name}: the footer follows a short body, '
        "at the column's end", (tester) async {
      await _page(tester, width: 1440, direction: direction);
      final rtl = direction == TextDirection.rtl;
      final field = _field(tester);
      final key = tester.getRect(
        find
            .ancestor(of: find.text('Save'), matching: find.byType(CarbonFrame))
            .first,
      );
      expect(key.top, greaterThan(field.bottom));
      expect(
        key.top - field.bottom,
        lessThanOrEqualTo(
          CarbonSpacing.spacing07 + CarbonSpacing.spacing05 + 4,
        ),
        reason: 'Save stands ${key.top - field.bottom} under the field',
      );
      expect(
        rtl ? key.left : key.right,
        moreOrLessEquals(rtl ? field.left : field.right, epsilon: 0.5),
      );
    });
  }

  testWidgets("at 1440 the footer stands at the window's foot under a body "
      'taller than the window', (tester) async {
    await _page(tester, width: 1440, long: true);
    final save = tester.getRect(find.text('Save'));
    expect(900 - save.bottom, lessThan(CarbonSpacing.spacing07 + 8));
  });
}
