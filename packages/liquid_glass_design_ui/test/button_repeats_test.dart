import 'dart:ui' show PointerDeviceKind;

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

// GlassButton(repeats: true) against SwiftUI's button with buttonRepeatBehavior(.enabled) (iPhone, iOS 27.2, by the app's own clock).
void main() {
  late int pressed;
  late StateSetter set;
  var on = true;
  setUp(() {
    pressed = 0;
    on = true;
  });

  Widget app({
    bool repeats = true,
    bool scrolls = false,
    Widget Function(VoidCallback? press, bool repeats)? button,
  }) => GlassApp(
    debugShowCheckedModeBanner: false,
    home: StatefulBuilder(
      builder: (context, setState) {
        set = setState;
        final press = on ? () => setState(() => pressed++) : null;
        final it =
            button?.call(press, repeats) ??
            GlassButton(
              onPressed: press,
              repeats: repeats,
              child: const Text('More'),
            );
        return scrolls
            ? ListView(
                children: [
                  Center(child: it),
                  const SizedBox(height: 2000),
                ],
              )
            : Center(child: it);
      },
    ),
  );

  // How often it has acted after each of [marks], in milliseconds from now.
  Future<List<int>> after(WidgetTester t, List<int> marks) async {
    final all = <int>[];
    var at = 0;
    for (final mark in marks) {
      await t.pump(Duration(milliseconds: mark - at));
      at = mark;
      all.add(pressed);
    }
    return all;
  }

  final more = find.text('More');

  for (final kind in [PointerDeviceKind.touch, PointerDeviceKind.mouse]) {
    testWidgets("held by a ${kind.name} it acts at Apple's pace", (t) async {
      await t.pumpWidget(app());
      final hand = await t.startGesture(t.getCenter(more), kind: kind);
      expect(
        await after(t, [490, 510, 1010, 1510, 2010, 2510, 2590, 2610, 2710]),
        [0, 1, 2, 3, 4, 5, 5, 6, 7],
      );
      expect(await after(t, [1300, 1350, 1400, 1450]), [20, 21, 22, 23]);
      await hand.up();
      await t.pump(const Duration(seconds: 2));
      expect(pressed, 23, reason: 'let go, it adds nothing');
      await t.tap(more, kind: kind);
      await t.pump(const Duration(seconds: 2));
      expect(pressed, 24, reason: 'a tap after it');
    });
  }

  testWidgets(
    'a tap acts once as it is let go, and so does a screen reader\'s',
    (t) async {
      final reader = t.ensureSemantics();
      await t.pumpWidget(app());
      final hand = await t.startGesture(t.getCenter(more));
      await t.pump(const Duration(milliseconds: 300));
      expect(pressed, 0);
      await hand.up();
      await t.pump(const Duration(seconds: 2));
      expect(pressed, 1);
      t.semantics.tap(find.semantics.byLabel('More'));
      await t.pump(const Duration(seconds: 2));
      expect(pressed, 2);
      reader.dispose();
    },
  );

  testWidgets(
    'a stepper held by a finger goes six steps slowly, then as fast',
    (t) async {
      await t.pumpWidget(
        GlassApp(
          home: StatefulBuilder(
            builder: (context, setState) => Center(
              child: GlassStepper(
                value: pressed.toDouble(),
                max: 1000,
                semanticLabel: 'Copies',
                onChanged: (to) => setState(() => pressed = to.round()),
              ),
            ),
          ),
        ),
      );
      final box = t.getRect(find.byType(GlassStepper));
      final hand = await t.startGesture(
        box.centerRight - Offset(box.width / 6, 0),
      );
      expect(await after(t, [510, 2510, 2990, 3010, 3090, 3110]), [
        1,
        5,
        5,
        6,
        6,
        7,
      ]);
      expect(await after(t, [1300, 1350, 1400]), [20, 21, 22]);
      await hand.up();
      await t.pump(const Duration(seconds: 1));
      expect(pressed, 22);
    },
  );

  testWidgets('slid off it stops, and back on it begins anew', (t) async {
    await t.pumpWidget(app());
    final hand = await t.startGesture(t.getCenter(more));
    expect(await after(t, [1100]), [2]);
    await hand.moveBy(const Offset(0, 200));
    expect(await after(t, [2000]), [2]);
    await hand.moveBy(const Offset(0, -200));
    expect(await after(t, [490, 510, 1010]), [2, 3, 4]);
    await hand.moveBy(const Offset(0, 200));
    await hand.up();
    await t.pump(const Duration(seconds: 2));
    expect(pressed, 4);
  });

  testWidgets(
    'in a page that scrolls the finger that scrolls it does nothing',
    (t) async {
      await t.pumpWidget(app(scrolls: true));
      final hand = await t.startGesture(t.getCenter(more));
      await t.pump(const Duration(milliseconds: 40));
      await hand.moveBy(const Offset(0, -30));
      await hand.moveBy(const Offset(0, -30));
      await t.pump(const Duration(seconds: 3));
      expect(pressed, 0);
      await hand.up();
      await t.pumpAndSettle();
      expect(pressed, 0);
      // A finger that rests holds it there too, as long after it came down.
      await t.drag(find.byType(ListView), const Offset(0, 300));
      await t.pumpAndSettle();
      final still = await t.startGesture(t.getCenter(more));
      expect(await after(t, [490, 510, 1010]), [0, 1, 2]);
      await still.up();
      await t.pump(const Duration(seconds: 1));
      expect(pressed, 2);
    },
  );

  testWidgets('Space and Enter hold it too, whatever pace the keyboard has', (
    t,
  ) async {
    await t.pumpWidget(app());
    await t.sendKeyEvent(LogicalKeyboardKey.tab);
    await t.pump();
    for (final key in [LogicalKeyboardKey.space, LogicalKeyboardKey.enter]) {
      pressed = 0;
      await t.sendKeyDownEvent(key);
      expect(pressed, 1, reason: 'at once');
      for (var i = 0; i < 9; i++) {
        await t.pump(const Duration(milliseconds: 50));
        await t.sendKeyRepeatEvent(key);
      }
      expect(pressed, 1, reason: '${key.keyLabel}: .45 s');
      expect(await after(t, [60, 560, 1060, 1560, 2060, 2160]), [
        2,
        3,
        4,
        5,
        6,
        7,
      ]);
      await t.sendKeyUpEvent(key);
      await t.pump(const Duration(seconds: 1));
      expect(pressed, 7);
      await t.sendKeyEvent(key);
      await t.pump(const Duration(seconds: 1));
      expect(pressed, 8);
    }
  });

  testWidgets('off while it is held, or gone, it stops', (t) async {
    await t.pumpWidget(app());
    final hand = await t.startGesture(t.getCenter(more));
    expect(await after(t, [1100]), [2]);
    set(() => on = false);
    await t.pump();
    expect(await after(t, [2000]), [2]);
    set(() => on = true);
    await hand.up();
    await t.pump(const Duration(seconds: 1));
    final again = await t.startGesture(t.getCenter(more));
    expect(await after(t, [600]), [3]);
    await t.pumpWidget(const SizedBox());
    await t.pump(const Duration(seconds: 1));
    expect(pressed, 3);
    await again.up();
  });

  testWidgets('every kind of button can, and none does unasked', (t) async {
    const sign = SizedBox.square(dimension: 20);
    final kinds = <Widget Function(VoidCallback? press, bool repeats)>[
      (press, repeats) => GlassButton(
        onPressed: press,
        repeats: repeats,
        child: const Text('More'),
      ),
      (press, repeats) => GlassButton.round(
        onPressed: press,
        repeats: repeats,
        semanticLabel: 'More',
        icon: sign,
      ),
      (press, repeats) => GlassButton.plain(
        onPressed: press,
        repeats: repeats,
        child: const Text('More'),
      ),
      (press, repeats) => Glass(
        child: GlassButton.onGlass(
          onPressed: press,
          repeats: repeats,
          semanticLabel: 'More',
          icon: sign,
        ),
      ),
    ];
    for (final button in kinds) {
      for (final repeats in [true, false]) {
        pressed = 0;
        await t.pumpWidget(app(button: button, repeats: repeats));
        final hand = await t.startGesture(
          t.getCenter(find.byType(GlassButton)),
        );
        expect(await after(t, [1100]), [repeats ? 2 : 0]);
        await hand.up();
        await t.pump(const Duration(seconds: 1));
        expect(pressed, repeats ? 2 : 1);
      }
    }
  });
}
