import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

import 'scene.dart';

// The search at the end of a Mac's bar as the window gets narrower: it gives way down to 160 points, then it is a button, as AppKit's and
// SwiftUI's are (macOS 27.3), and a click opens that to a field.
void main() {
  const none = SizedBox.square(dimension: 16);
  final opened = <bool>[];

  Future<void> show(
    WidgetTester t,
    double wide, {
    int buttons = 2,
    TextDirection way = TextDirection.ltr,
  }) async {
    await ready(t, size: Size(wide, 500));
    await t.pumpWidget(
      GlassApp(
        device: GlassDevice.desktop,
        builder: (context, app) =>
            Directionality(textDirection: way, child: app!),
        home: GlassBarRoom(
          bar: GlassNavigationBar(
            title: const Text('Trees'),
            trailing: [
              if (buttons > 0)
                GlassButtonGroup(
                  key: const Key('buttons'),
                  items: [
                    for (var i = 0; i < buttons; i++)
                      GlassBarItem(
                        icon: none,
                        semanticLabel: 'Key $i',
                        onPressed: () {},
                      ),
                  ],
                ),
              GlassToolbarSearch(onOpenChanged: opened.add),
            ],
          ),
          builder: (context, top) => const SizedBox.expand(),
        ),
      ),
    );
    await t.pumpAndSettle();
  }

  final search = find.byType(GlassToolbarSearch);
  bool writes(WidgetTester t) => t
      .state<EditableTextState>(find.byType(EditableText))
      .widget
      .focusNode
      .hasFocus;

  setUp(opened.clear);

  for (final way in TextDirection.values) {
    testWidgets(
      'it gives way to what is beside it, then is a button, ${way.name}',
      (t) async {
        await show(t, 900, way: way);
        expect(t.getSize(search).width, 240);
        var was = 240.0, button = false;
        for (var wide = 880.0; wide >= 320; wide -= 20) {
          await show(t, wide, way: way);
          final now = t.getSize(search).width,
              buttons = t.getRect(find.byKey(const Key('buttons'))),
              at = t.getRect(search);
          expect(now, lessThanOrEqualTo(was));
          expect(now, anyOf(36, greaterThanOrEqualTo(160)), reason: '$wide');
          expect(
            way == TextDirection.ltr
                ? at.left - buttons.right
                : buttons.left - at.right,
            moreOrLessEquals(8, epsilon: .01),
          );
          expect(
            way == TextDirection.ltr ? wide - at.right : at.left,
            10,
            reason: '$wide',
          );
          button = now == 36;
          was = now;
        }
        expect(button, isTrue);
        expect(t.takeException(), isNull);
      },
    );
  }

  testWidgets(
    'a click opens the button to a field; empty, it ends by a click elsewhere or Escape',
    (t) async {
      await show(t, 330, buttons: 0);
      expect(t.getSize(search).width, 36);
      Future<void> click(Offset at) async {
        await t.tapAt(at, kind: PointerDeviceKind.mouse);
        await t.pumpAndSettle();
      }

      await click(t.getCenter(search));
      expect(t.getSize(search).width, 240);
      expect(writes(t), isTrue);
      expect(opened, [true]);
      await click(const Offset(100, 400));
      expect(t.getSize(search).width, 36);
      expect(opened, [true, false]);
      await click(t.getCenter(search));
      await t.sendKeyEvent(LogicalKeyboardKey.escape);
      await t.pumpAndSettle();
      expect(t.getSize(search).width, 36);
      // With words it stays.
      await click(t.getCenter(search));
      await t.enterText(find.byType(EditableText), 'elm');
      await click(const Offset(100, 400));
      expect(t.getSize(search).width, 240);
    },
  );
}
