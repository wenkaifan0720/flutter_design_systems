import 'package:flutter/gestures.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';
import 'package:ui_core/ui_core.dart' show RawPlatformScope;

import 'scene.dart';

// With a Mac's sizes the rows on a list's card are a form's: 38 high, and their switch the small one.
void main() {
  SceneBinding.instance;
  const view = Size(400, 300);

  Future<void> show(WidgetTester t, Widget part, {bool mac = true}) async {
    await ready(t, size: view);
    t.view
      ..devicePixelRatio = 2
      ..physicalSize = view * 2;
    await t.pumpWidget(
      MediaQuery(
        data: const MediaQueryData(size: view, devicePixelRatio: 2),
        child: Directionality(
          textDirection: TextDirection.ltr,
          child: GlassScope(
            child: ColoredBox(
              color: const Color(0xFFFFFFFF),
              child: Align(
                alignment: Alignment.topCenter,
                child: RawPlatformScope(
                  platform: mac ? TargetPlatform.macOS : TargetPlatform.iOS,
                  child: part,
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await t.pumpAndSettle();
  }

  Widget reminders({bool on = true, ValueChanged<bool>? onChanged}) =>
      GlassListRow(
        title: const Text('Reminders'),
        trailing: GlassSwitch(value: on, onChanged: onChanged ?? (_) {}),
      );

  testWidgets('a row on a card is a form\'s, on a Mac only', (t) async {
    final section = GlassListSection(
      margin: EdgeInsets.zero,
      children: [
        const GlassListRow(title: Text('Theme')),
        reminders(),
        const GlassTextField(
          hintText: 'Name',
          fieldStyle: GlassTextFieldStyle.plain,
        ),
      ],
    );
    await show(t, section);
    for (var i = 0; i < 2; i++) {
      expect(t.getSize(find.byType(GlassListRow).at(i)).height, 38);
    }
    expect(t.getSize(find.byType(GlassTextField)).height, 38);
    await show(t, section, mac: false);
    expect(t.getSize(find.byType(GlassListRow).first).height, 52);
    expect(t.getSize(find.byType(GlassSwitch)).width, closeTo(63, .01));
  });

  testWidgets('in a column, and in a table on a card, rows stay 32', (t) async {
    await show(
      t,
      GlassListSection.column(margin: EdgeInsets.zero, children: [reminders()]),
    );
    expect(t.getSize(find.byType(GlassListRow)).height, 32);
    expect(t.getSize(find.byType(GlassSwitch)).width, closeTo(54, .01));
    await show(
      t,
      const GlassListSection(
        margin: EdgeInsets.zero,
        children: [
          GlassTable(
            columns: [GlassTableColumn(label: Text('Name'))],
            rows: [
              GlassTableRow(cells: [Text('One')]),
            ],
          ),
        ],
      ),
    );
    // Its header is 28, the card's room over and under it as before.
    expect(t.getSize(find.byType(GlassTable)).height, 28 + 32);
  });

  testWidgets('a form\'s switch is small, and is clicked and pulled', (
    t,
  ) async {
    var on = true;
    await show(
      t,
      StatefulBuilder(
        builder: (context, set) => GlassListSection(
          margin: EdgeInsets.zero,
          children: [reminders(on: on, onChanged: (v) => set(() => on = v))],
        ),
      ),
    );
    final pane = t.getRect(find.byType(GlassSwitch));
    expect(pane.width, closeTo(36, .01));
    // Its track and its knob, two pixels a point.
    final seen = await see(t);
    final y = pane.center.dy * 2;
    bool knob(double x) => seen.colour(Offset(x, y)).every((v) => v >= 200);
    bool blue(double x) =>
        seen.colour(Offset(x, y))[2] - seen.colour(Offset(x, y))[0] > 120;
    var left = pane.center.dx * 2 + 8, right = left;
    while (knob(left - 1)) {
      left--;
    }
    while (knob(right + 1)) {
      right++;
    }
    expect((right - left + 1) / 2, closeTo(21, .8), reason: 'the knob');
    expect(pane.right - (right + 1) / 2, closeTo(1.5, .8), reason: 'its end');
    expect(blue(pane.left * 2 + 8), isTrue, reason: 'on, in the accent');

    // A little over it is still on it.
    await t.tapAt(
      pane.center - const Offset(0, 11),
      kind: PointerDeviceKind.mouse,
    );
    await t.pumpAndSettle();
    expect(on, isFalse);
    final pointer = await t.startGesture(
      pane.centerLeft + const Offset(10, 0),
      kind: PointerDeviceKind.mouse,
    );
    for (var i = 0; i < 6; i++) {
      await pointer.moveBy(const Offset(2, 0));
      await t.pump(const Duration(milliseconds: 16));
    }
    await pointer.up();
    await t.pumpAndSettle();
    expect(on, isTrue, reason: 'pulled over by its way of 12');
  });
}
