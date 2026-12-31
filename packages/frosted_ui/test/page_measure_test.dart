// A page held to a measure (FrostedScaffold.maxWidth): the bar's title and
// actions, the body and the footer's acts keep to one column, in the middle of
// the window or of the room beside an app shell's sidebar, in either direction;
// without a measure the page spans its box.
import 'package:flutter_test/flutter_test.dart';
import 'package:frosted_ui/frosted_parts.dart' show FrostedFootSlab;
import 'package:frosted_ui/frosted_ui.dart';

FrostedScaffold _page(double? maxWidth, {Widget? footer}) => FrostedScaffold(
  maxWidth: maxWidth,
  topBar: FrostedAppBar(
    title: const Text('New book'),
    actions: [
      FrostedIconButton(
        const Icon(FrostedGlyphs.more),
        semanticLabel: 'More',
        onPressed: () {},
      ),
    ],
  ),
  body: const FrostedTextField(labelText: 'Title'),
  // The acts at the footer's end, as a desktop form sets them.
  footer:
      footer ??
      Row(
        mainAxisAlignment: MainAxisAlignment.end,
        spacing: 12,
        children: [
          FrostedButton.glass(onPressed: () {}, child: const Text('Cancel')),
          FrostedButton(onPressed: () {}, child: const Text('Save')),
        ],
      ),
);

Future<void> _pump(
  WidgetTester t, {
  double? maxWidth,
  double width = 1440,
  bool shell = false,
  TextDirection direction = TextDirection.ltr,
}) async {
  t.view.physicalSize = Size(width, 900);
  t.view.devicePixelRatio = 1;
  addTearDown(t.view.reset);
  await t.pumpWidget(
    FrostedApp(
      debugShowCheckedModeBanner: false,
      home: Directionality(
        textDirection: direction,
        child: shell
            ? FrostedAppShell(
                destinations: const [
                  FrostedNavItem(Icon(FrostedGlyphs.house), Text('Books')),
                  FrostedNavItem(Icon(FrostedGlyphs.add), Text('Add')),
                ],
                branches: [
                  (context) => _page(maxWidth),
                  (context) => _page(maxWidth),
                ],
              )
            : _page(maxWidth),
      ),
    ),
  );
  await t.pumpAndSettle();
  expect(t.takeException(), isNull);
}

void main() {
  // The desktop's gutter, inside the measure on either side.
  const gutter = 32.0;
  const measure = 720.0;

  for (final direction in TextDirection.values) {
    final ltr = direction == TextDirection.ltr;
    // How far [box] stands from the window's start and from its end.
    (double, double) roomRound(WidgetTester t, Rect box) {
      final width = t.view.physicalSize.width;
      return ltr
          ? (box.left, width - box.right)
          : (width - box.right, box.left);
    }

    void expectOneColumn(WidgetTester t) {
      final field = t.getRect(find.byType(FrostedTextField));
      final title = t.getRect(find.text('New book'));
      final more = t.getRect(find.byType(FrostedIconButton));
      final slab = t.getRect(find.byType(FrostedFootSlab));
      final save = t.getRect(find.widgetWithText(FrostedButton, 'Save'));
      expect(field.width, measure - gutter * 2);
      expect(slab.left, field.left);
      expect(slab.right, field.right);
      const inset = FrostedChromeMetrics.footSlabInset;
      if (ltr) {
        expect(title.left, moreOrLessEquals(field.left, epsilon: 1));
        expect(more.right, moreOrLessEquals(field.right, epsilon: 1));
        expect(save.right, moreOrLessEquals(field.right - inset, epsilon: 1));
      } else {
        expect(title.right, moreOrLessEquals(field.right, epsilon: 1));
        expect(more.left, moreOrLessEquals(field.left, epsilon: 1));
        expect(save.left, moreOrLessEquals(field.left + inset, epsilon: 1));
      }
    }

    testWidgets('a page alone stands in the middle, its bar, body and footer '
        'one column (${direction.name})', (t) async {
      for (final width in [1440.0, 2200.0]) {
        await _pump(t, maxWidth: measure, width: width, direction: direction);
        expectOneColumn(t);
        final field = t.getRect(find.byType(FrostedTextField));
        final (start, end) = roomRound(t, field);
        expect(start, (width - measure) / 2 + gutter);
        expect(end, start);
      }
      // An odd pixel goes to the end: the column stands on whole ones.
      await _pump(t, maxWidth: measure, width: 1441, direction: direction);
      final (start, end) = roomRound(
        t,
        t.getRect(find.byType(FrostedTextField)),
      );
      expect((start, end), (392, 393));
    });

    testWidgets('beside the sidebar it stands in the middle of the room there '
        '(${direction.name})', (t) async {
      for (final width in [1440.0, 1920.0, 2560.0]) {
        await _pump(
          t,
          maxWidth: measure,
          width: width,
          shell: true,
          direction: direction,
        );
        expectOneColumn(t);
        final (start, end) = roomRound(
          t,
          t.getRect(find.byType(FrostedTextField)),
        );
        // A page with no measure starts and ends where the room does.
        await _pump(t, width: width, shell: true, direction: direction);
        final (from, to) = roomRound(
          t,
          t.getRect(find.byType(FrostedTextField)),
        );
        expect(start - from, greaterThan(0));
        expect(start - from, moreOrLessEquals(end - to, epsilon: 1));
      }
    });
  }

  testWidgets('two buttons in a row are as far from both edges of the footer, '
      'or clearly at its end', (t) async {
    t.view.physicalSize = const Size(1920, 900);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    for (var width = 680.0; width <= 1200; width += 20) {
      await t.pumpWidget(
        FrostedApp(
          debugShowCheckedModeBanner: false,
          home: _page(
            width,
            footer: FrostedButtonRow(
              children: [
                FrostedButton.glass(
                  onPressed: () {},
                  child: const Text('Cancel'),
                ),
                FrostedButton(onPressed: () {}, child: const Text('Save')),
              ],
            ),
          ),
        ),
      );
      await t.pumpAndSettle();
      final slab = t.getRect(find.byType(FrostedFootSlab));
      final cancel = t.getRect(find.widgetWithText(FrostedButton, 'Cancel'));
      final save = t.getRect(find.widgetWithText(FrostedButton, 'Save'));
      const inset = FrostedChromeMetrics.footSlabInset;
      expect(slab.right - save.right, inset, reason: 'at $width');
      expect(
        cancel.left - slab.left,
        anyOf(inset, greaterThan(150)),
        reason: 'at $width',
      );
      expect(cancel.width, save.width);
      expect(save.width, lessThanOrEqualTo(400));
    }
  });

  testWidgets('on a phone the measure changes nothing', (t) async {
    await _pump(t, width: 402);
    final field = t.getRect(find.byType(FrostedTextField));
    await _pump(t, maxWidth: measure, width: 402);
    expect(t.getRect(find.byType(FrostedTextField)), field);
  });

  testWidgets('without a measure the page spans its box', (t) async {
    await _pump(t);
    final field = t.getRect(find.byType(FrostedTextField));
    expect(field.right, greaterThan(1200));
  });
}
