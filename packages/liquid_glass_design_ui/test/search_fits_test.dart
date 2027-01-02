import 'package:flutter/gestures.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

import 'scene.dart';

void main() {
  final search = find.byType(GlassToolbarSearch);
  const title = 'Trees along the river in the valley';

  Widget page(
    GlassToolbarSearch field, {
    int buttons = 0,
    bool leading = false,
    bool titled = true,
  }) => GlassApp(
    device: GlassDevice.desktop,
    home: GlassBarRoom(
      bar: GlassNavigationBar(
        title: titled ? const Text(title) : null,
        leading: [
          if (leading)
            GlassButtonGroup(items: [GlassBarItem.back(onPressed: () {})]),
        ],
        trailing: [
          if (buttons > 0)
            GlassButtonGroup(
              items: [
                if (buttons == 1)
                  GlassBarItem(label: const Text('Filter'), onPressed: () {})
                else
                  for (var i = 0; i < buttons; i++)
                    GlassBarItem(
                      icon: const SizedBox.square(dimension: 16),
                      semanticLabel: 'Key $i',
                      onPressed: () {},
                    ),
              ],
            ),
          field,
        ],
      ),
      builder: (context, top) => const SizedBox.expand(),
    ),
  );

  Future<void> click(WidgetTester t) async {
    await t.tap(search, kind: PointerDeviceKind.mouse);
    await t.pump();
    for (var i = 0; i < 12; i++) {
      await t.pump(const Duration(milliseconds: 100));
    }
  }

  testWidgets('typing continues as the window narrows and widens', (t) async {
    final words = <String>[];
    await ready(t, size: const Size(800, 500));
    await t.pumpWidget(page(GlassToolbarSearch(onChanged: words.add)));
    await click(t);
    t.testTextInput.enterText('e');
    await t.pump();
    expect(words, ['e']);

    for (final (width, text) in [(330.0, 'el'), (800.0, 'elm')]) {
      t.view.physicalSize = Size(width, 500);
      await t.pump();
      await t.pump(const Duration(milliseconds: 100));
      t.testTextInput.enterText(text);
      await t.pump();
      expect(words.last, text);
    }
  });

  // With all the buttons out the field would have only 80 points.
  for (final (buttons, width, titled, beside) in [
    (6, 332.0, true, 'a row of buttons'),
    (1, 222.0, false, 'one button'),
  ]) {
    testWidgets(
      'the caret and the clear button fit when search opens beside $beside',
      (t) async {
        final words = <String>[];
        await ready(t, size: Size(width, 500));
        await t.pumpWidget(
          page(
            GlassToolbarSearch(onChanged: words.add),
            buttons: buttons,
            titled: titled,
          ),
        );
        await t.pump();
        expect(t.getSize(search).width, 36);
        await click(t);
        const text = 'A row of silver birches';
        t.testTextInput.enterText(text);
        await t.pump();
        await t.pump(const Duration(milliseconds: 16));
        await t.pump(const Duration(milliseconds: 300));
        expect(words, [text]);
        final glass = t.getRect(search),
            line = t
                .state<EditableTextState>(find.byType(EditableText))
                .renderEditable,
            caret = line.getLocalRectForCaret(
              const TextPosition(offset: text.length),
            ),
            cursor = line.localToGlobal(caret.center),
            clear = t.getCenter(find.bySemanticsLabel('Clear text'));
        if (buttons == 1) {
          expect(glass.width, 80);
        } else {
          expect(glass.width, greaterThanOrEqualTo(160));
        }
        expect(glass.contains(cursor), isTrue);
        expect(glass.contains(clear), isTrue);
        await t.tapAt(clear, kind: PointerDeviceKind.mouse);
        await t.pump();
        expect(words.last, isEmpty);
      },
    );
  }

  testWidgets('changing the width of the search resizes it in place', (
    t,
  ) async {
    await ready(t, size: const Size(800, 500));
    await t.pumpWidget(page(const GlassToolbarSearch()));
    await t.pump();
    expect(t.getSize(search).width, 240);
    await t.pumpWidget(page(const GlassToolbarSearch(width: 300)));
    await t.pump();
    expect(t.getSize(search).width, 300);
  });

  testWidgets('the title keeps 160 points as the search gives way', (t) async {
    await ready(t, size: const Size(350, 500));
    await t.pumpWidget(page(const GlassToolbarSearch()));
    expect(t.getSize(find.text(title)).width, greaterThanOrEqualTo(160));
    expect(t.getSize(search).width, 36);
    for (final (width, field) in [(358.0, 160.0), (380.0, 182.0)]) {
      t.view.physicalSize = Size(width, 500);
      await t.pump();
      expect(t.getSize(find.text(title)).width, 160);
      expect(t.getSize(search).width, field);
    }
  });

  testWidgets('the title keeps the gap after a leading button', (t) async {
    await ready(t, size: const Size(396, 500));
    await t.pumpWidget(page(const GlassToolbarSearch(), leading: true));
    expect(t.getSize(find.text(title)).width, 160);
    expect(t.getSize(search).width, 160);
  });

  testWidgets(
    'the title still fits beside the search button and the overflow menu',
    (t) async {
      await ready(t, size: const Size(582, 500));
      await t.pumpWidget(page(const GlassToolbarSearch(), buttons: 6));
      await t.pump();
      expect(t.getSize(search).width, 160);
      expect(find.bySemanticsLabel('More'), findsNothing);

      t.view.physicalSize = const Size(332, 500);
      await t.pump();
      await t.pump(const Duration(milliseconds: 100));
      expect(find.bySemanticsLabel('More'), findsOneWidget);
      expect(t.getSize(search).width, 36);
      expect(t.getSize(find.text(title)).width, greaterThanOrEqualTo(160));
      expect(find.text(title).hitTestable(), findsOneWidget);
    },
  );
}
