import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';
import 'package:liquid_glass_design_ui/src/mac_bezel.dart';
import 'package:liquid_glass_design_ui/src/step_pane.dart';

import 'scene.dart';

// A Mac draws its own stepper and pop-up button: AppKit's, measured in its drawing on macOS 27 over a white page and one of 30, 30, 30
// (doc/provenance.md). An iPhone's stay as they were.
void main() {
  SceneBinding.instance;
  const view = Size(600, 200);

  // [part] on a white page in the light and one of 30, 30, 30 in the dark, as a Mac or as an iPhone presents it, three pixels a point.
  Future<Seen> show(
    WidgetTester t,
    Widget part, {
    bool mac = true,
    Brightness brightness = Brightness.light,
    TextDirection direction = TextDirection.ltr,
    double scale = 1,
    bool contrast = false,
  }) async {
    await ready(t, size: view);
    t.view
      ..devicePixelRatio = 3
      ..physicalSize = view * 3;
    final dark = brightness == Brightness.dark;
    await t.pumpWidget(
      MediaQuery(
        data: MediaQueryData(
          size: view,
          devicePixelRatio: 3,
          platformBrightness: brightness,
          textScaler: TextScaler.linear(scale),
          highContrast: contrast,
        ),
        child: Directionality(
          textDirection: direction,
          child: GlassScope(
            child: Overlay(
              // A new one each time: an overlay reads its entries once.
              key: UniqueKey(),
              initialEntries: [
                OverlayEntry(
                  builder: (_) => ColoredBox(
                    color: dark
                        ? const Color(0xFF1E1E1E)
                        : const Color(0xFFFFFFFF),
                    child: Center(
                      child: mac
                          ? GlassSizes.desktop(child: part)
                          : GlassSizes.touch(child: part),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    await t.pumpAndSettle();
    return see(t);
  }

  // How bright [seen] is at [p], in points.
  int at(Seen seen, Offset p) => seen.colour(p * 3)[1];
  Matcher about(int v, [int by = 3]) => inInclusiveRange(v - by, v + by);

  Widget stepper({
    double value = 20,
    bool on = true,
    ValueChanged<double>? changed,
  }) => GlassStepper(
    value: value,
    min: 5,
    max: 60,
    semanticLabel: 'Weekly target',
    onChanged: on ? (changed ?? (_) {}) : null,
  );

  for (final brightness in Brightness.values) {
    final dark = brightness == Brightness.dark, mode = dark ? 'dark' : 'light';
    // AppKit's over the page: the ground 20 of 255 of the ink, held 43, off 10; the line 13.6 % over the ground; the arrows 85 % in the light and
    // 90 % in the dark, 25 % where they can't be used.
    final ground = dark ? 48 : 235,
        held = dark ? 68 : 212,
        off = dark ? 39 : 245,
        line = dark ? 76 : 203;

    testWidgets(
      'on a Mac a stepper is AppKit\'s: 20 by 24, its two arrows one over the other, $mode',
      (t) async {
        final seen = await show(t, stepper(), brightness: brightness);
        final box = t.getRect(find.byType(GlassStepper));
        expect(box.size, const Size(20, 24));
        final o = box.topLeft;
        expect(
          at(seen, o + const Offset(3, 3)),
          about(ground),
          reason: 'its ground',
        );
        expect(
          at(seen, o + const Offset(.2, .2)),
          about(dark ? 30 : 255),
          reason: 'its corner, round',
        );
        expect(
          at(seen, o + const Offset(10, 12)),
          about(line),
          reason: 'the line between its halves',
        );
        // The arrows' tips: the upper 4.375 from the top, the lower 3.75 from the bottom.
        for (final tip in [4.6, 24 - 4.0]) {
          final ink = at(seen, o + Offset(10, tip));
          expect(
            dark ? ink : 255 - ink,
            greaterThan(150),
            reason: 'an arrow at $tip',
          );
        }
      },
    );

    testWidgets(
      'on a Mac a held half takes its own grey and the line goes; in the dark it lightens, $mode',
      (t) async {
        await show(t, stepper(), brightness: brightness);
        final o = t.getRect(find.byType(GlassStepper)).topLeft;
        final hold = await t.startGesture(
          o + const Offset(10, 18),
          kind: PointerDeviceKind.mouse,
        );
        await t.pump(const Duration(milliseconds: 100));
        final seen = await see(t);
        expect(
          at(seen, o + const Offset(3, 21)),
          about(held),
          reason: 'the held half',
        );
        expect(
          at(seen, o + const Offset(3, 3)),
          about(ground),
          reason: 'the other half',
        );
        expect(
          at(seen, o + const Offset(10, 11.7)),
          about(ground),
          reason: 'no line while held',
        );
        if (dark) expect(held, greaterThan(ground));
        final ink = at(seen, o + const Offset(10, 20));
        expect(
          dark ? ink : 255 - ink,
          greaterThan(150),
          reason: 'its arrow stays',
        );
        await hold.up();
        await t.pumpAndSettle();
      },
    );

    testWidgets(
      'on a Mac a stepper that can\'t be used greys: a fainter ground and arrows at a quarter, $mode',
      (t) async {
        final seen = await show(t, stepper(on: false), brightness: brightness);
        final o = t.getRect(find.byType(GlassStepper)).topLeft;
        expect(
          at(seen, o + const Offset(3, 3)),
          about(off),
          reason: 'its ground',
        );
        final ink = at(seen, o + const Offset(10, 4.6));
        expect(
          ink,
          dark ? inInclusiveRange(80, 110) : inInclusiveRange(165, 200),
          reason: 'its arrow',
        );
      },
    );

    testWidgets('on a Mac the half at its end greys its arrow, $mode', (
      t,
    ) async {
      final seen = await show(t, stepper(value: 60), brightness: brightness);
      final o = t.getRect(find.byType(GlassStepper)).topLeft;
      final upper = at(seen, o + const Offset(10, 4.6)),
          lower = at(seen, o + const Offset(10, 20));
      expect(
        upper,
        dark ? inInclusiveRange(80, 115) : inInclusiveRange(165, 205),
        reason: 'the arrow that can go no further',
      );
      expect(dark ? lower : 255 - lower, greaterThan(150), reason: 'the other');
    });

    testWidgets('on a Mac a pop-up button is AppKit\'s: grey, 24 high, its corners 6, its words in the text colour and its chevrons '
        'at the end, $mode', (t) async {
      final seen = await show(
        t,
        GlassMenuPicker<String>(
          value: 'Field guide',
          options: const ['Field guide', 'Open studio', 'Workshop series'],
          onChanged: (_) {},
        ),
        brightness: brightness,
      );
      final box = t.getRect(find.byType(GlassMenuPicker<String>));
      expect(box.height, 24);
      expect(
        at(seen, box.topLeft + const Offset(3, 3)),
        about(ground),
        reason: 'its ground',
      );
      expect(
        at(seen, box.topLeft + const Offset(.2, .2)),
        about(dark ? 30 : 255),
        reason: 'its corner, round',
      );
      final words = t.widget<Text>(
        find.descendant(
          of: find.byType(GlassMenuPicker<String>),
          matching: find.text('Field guide'),
        ),
      );
      expect(words.style!.color!.toARGB32(), dark ? 0xD8FFFFFF : 0xD8000000);
      // The upper chevron's tip, 13.75 from the end.
      final ink = at(seen, Offset(box.right - 13.75, box.center.dy - 4));
      expect(dark ? ink : 255 - ink, greaterThan(120), reason: 'its chevrons');
    });

    testWidgets(
      'on a Mac a pop-up button held takes AppKit\'s held grey, and one that can\'t be used its faint one, $mode',
      (t) async {
        Widget picker(bool on) => GlassMenuPicker<String>(
          value: 'Field guide',
          options: const ['Field guide', 'Open studio'],
          onChanged: on ? (_) {} : null,
        );
        await show(t, picker(true), brightness: brightness);
        final box = t.getRect(find.byType(GlassMenuPicker<String>));
        final hold = await t.startGesture(box.centerLeft + const Offset(4, 0));
        await t.pump(const Duration(milliseconds: 50));
        expect(
          at(await see(t), box.topLeft + const Offset(3, 3)),
          about(held),
          reason: 'held',
        );
        await hold.cancel();
        await t.pumpAndSettle();
        final seen = await show(t, picker(false), brightness: brightness);
        expect(
          at(seen, box.topLeft + const Offset(3, 3)),
          about(off),
          reason: 'off',
        );
      },
    );
  }

  testWidgets(
    'on a Mac a pop-up button is as wide as its longest value, and as wide as the room an app gives it',
    (t) async {
      const options = ['Field guide', 'Open studio', 'Workshop series'];
      Widget picker() => GlassMenuPicker<String>(
        value: 'Field guide',
        options: options,
        onChanged: (_) {},
      );
      await show(t, picker());
      final style = t
          .widget<Text>(find.text('Workshop series', skipOffstage: false))
          .style!;
      final longest = (TextPainter(
        text: TextSpan(text: 'Workshop series', style: style),
        textDirection: TextDirection.ltr,
      )..layout()).width;
      // AppKit's: 12 before the words, 47.9 more than them in all.
      expect(
        t.getSize(find.byType(GlassMenuPicker<String>)).width,
        moreOrLessEquals(longest + 47.9, epsilon: .6),
      );
      final seen = await show(t, SizedBox(width: 220, child: picker()));
      final box = t.getRect(find.byType(GlassMenuPicker<String>));
      expect(box.width, 220);
      final ink = at(seen, Offset(box.right - 13.75, box.center.dy - 4));
      expect(255 - ink, greaterThan(120), reason: 'its chevrons at the end');
    },
  );

  testWidgets(
    'on a Mac a pop-up button opens its menu with the chosen row over it',
    (t) async {
      await show(
        t,
        GlassMenuPicker<String>(
          value: 'Open studio',
          options: const ['Field guide', 'Open studio', 'Workshop series'],
          onChanged: (_) {},
        ),
      );
      final button = t.getRect(find.byType(GlassMenuPicker<String>)),
          words = t.getRect(find.text('Open studio').first);
      await t.tap(
        find.byType(GlassMenuPicker<String>),
        kind: PointerDeviceKind.mouse,
      );
      await t.pumpAndSettle();
      final rows = find.text('Open studio');
      expect(rows, findsNWidgets(2));
      final row = t.getRect(rows.last);
      expect(row.center.dy, moreOrLessEquals(button.center.dy, epsilon: 2.5));
      // Apple's: the menu starts 24.5 before the button's words, its labels 31 in.
      expect(row.left - words.left, moreOrLessEquals(6.5, epsilon: 1.5));
    },
  );

  testWidgets(
    'in a list\'s row on a Mac a pop-up button is the value and a grey disc, as SwiftUI\'s form draws it',
    (t) async {
      final seen = await show(
        t,
        SizedBox(
          width: 300,
          height: 140,
          child: GlassList(
            children: [
              GlassListSection(
                children: [
                  GlassListRow(
                    title: const Text('Theme'),
                    trailing: GlassMenuPicker<String>(
                      value: 'System',
                      options: const ['System', 'Light', 'Dark'],
                      onChanged: (_) {},
                    ),
                  ),
                  GlassListRow(
                    title: const Text('Compact'),
                    trailing: GlassSwitch(value: false, onChanged: (_) {}),
                  ),
                ],
              ),
            ],
          ),
        ),
      );
      final picker = t.getRect(find.byType(GlassMenuPicker<String>)),
          turn = t.getRect(find.byType(GlassSwitch));
      expect(picker.height, 20);
      // The disc ends 3.5 further in than the switch.
      expect(picker.right, turn.right);
      final disc = Offset(picker.right - 3.5 - 10, picker.center.dy),
          row = at(seen, picker.centerLeft - const Offset(4, 0));
      expect(
        row - at(seen, disc + const Offset(7, 0)),
        inInclusiveRange(14, 26),
        reason: 'the disc, 20 of 255 over the row',
      );
      expect(
        at(seen, Offset(picker.right - 1.5, picker.center.dy)),
        row,
        reason: 'nothing past the disc',
      );
      final words = t.getRect(find.text('System').first);
      expect(
        at(seen, Offset(words.left - 2, picker.top + 2)),
        row,
        reason: 'no button ground under the value',
      );
    },
  );

  testWidgets(
    'right to left a Mac\'s pop-up button has its chevrons at its left end',
    (t) async {
      final seen = await show(
        t,
        GlassMenuPicker<String>(
          value: 'Field guide',
          options: const ['Field guide', 'Open studio'],
          onChanged: (_) {},
        ),
        direction: TextDirection.rtl,
      );
      final box = t.getRect(find.byType(GlassMenuPicker<String>)),
          words = t.getRect(find.text('Field guide').first);
      final ink = at(seen, Offset(box.left + 13.75, box.center.dy - 4));
      expect(255 - ink, greaterThan(120), reason: 'its chevrons');
      expect(box.right - words.right, moreOrLessEquals(12, epsilon: .5));
    },
  );

  testWidgets(
    'with large text a Mac\'s pop-up button grows to hold its words, and its stepper keeps AppKit\'s size',
    (t) async {
      await show(
        t,
        Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            GlassMenuPicker<String>(
              value: 'Field guide',
              options: const ['Field guide', 'Open studio'],
              onChanged: (_) {},
            ),
            stepper(),
          ],
        ),
        scale: 2,
      );
      expect(t.takeException(), isNull);
      final words = t.getRect(find.text('Field guide').first),
          box = t.getRect(find.byType(GlassMenuPicker<String>));
      expect(box.height, greaterThanOrEqualTo(words.height + 4));
      expect(t.getSize(find.byType(GlassStepper)), const Size(20, 24));
    },
  );

  testWidgets(
    'with more contrast a Mac\'s stepper and pop-up button take the stronger grey and black ink',
    (t) async {
      Future<int> groundOf(
        Widget part,
        Type type, {
        bool contrast = false,
      }) async {
        final seen = await show(t, part, contrast: contrast);
        return at(
          seen,
          t.getRect(find.byType(type)).topLeft + const Offset(3, 3),
        );
      }

      final picker = GlassMenuPicker<String>(
        value: 'Field guide',
        options: const ['Field guide'],
        onChanged: (_) {},
      );
      for (final (part, type) in [
        (stepper(), GlassStepper),
        (picker, picker.runtimeType),
      ]) {
        expect(
          await groundOf(part, type, contrast: true),
          lessThan(await groundOf(part, type) - 40),
        );
      }
      final seen = await show(t, stepper(), contrast: true);
      expect(
        at(
          seen,
          t.getRect(find.byType(GlassStepper)).topLeft + const Offset(10, 4.6),
        ),
        lessThan(40),
      );
    },
  );

  testWidgets(
    'a held half steps on: on an iPhone every half second, on a Mac as AppKit\'s; Up and Down step',
    (t) async {
      final steps = <bool, double>{};
      for (final mac in [false, true]) {
        var value = 20.0;
        final node = FocusNode();
        addTearDown(node.dispose);
        await show(
          t,
          StatefulBuilder(
            builder: (context, set) => GlassStepper(
              value: value,
              min: 5,
              max: 60,
              focusNode: node,
              onChanged: (v) => set(() => value = v),
            ),
          ),
          mac: mac,
        );
        final box = t.getRect(find.byType(GlassStepper));
        final up = mac
            ? box.topCenter + const Offset(0, 6)
            : box.centerRight - const Offset(10, 0);
        final hold = await t.startGesture(up, kind: PointerDeviceKind.mouse);
        for (var i = 0; i < 40; i++) {
          await t.pump(const Duration(milliseconds: 50));
        }
        await hold.up();
        await t.pumpAndSettle();
        steps[mac] = value - 20;
        final was = value;
        node.requestFocus();
        await t.pump();
        await t.sendKeyEvent(LogicalKeyboardKey.arrowUp);
        await t.pump();
        expect(value, was + 1, reason: mac ? 'a Mac' : 'an iPhone');
        await t.sendKeyEvent(LogicalKeyboardKey.arrowDown);
        await t.pump();
        await t.sendKeyEvent(LogicalKeyboardKey.arrowDown);
        await t.pump();
        expect(value, was - 1, reason: mac ? 'a Mac' : 'an iPhone');
      }
      expect(steps[false], 4);
      // AppKit's, measured: at once, after .5 s, then every .1 s.
      expect(steps[true], inInclusiveRange(15, 17));
    },
  );

  testWidgets(
    'on a Mac a mouse steps as it is pressed, the other way as it slides to the other half, and not off it',
    (t) async {
      var value = 20.0;
      await show(
        t,
        StatefulBuilder(
          builder: (context, set) => GlassStepper(
            value: value,
            min: 5,
            max: 60,
            onChanged: (v) => set(() => value = v),
          ),
        ),
      );
      final box = t.getRect(find.byType(GlassStepper)),
          up = box.topCenter + const Offset(0, 6),
          down = box.bottomCenter - const Offset(0, 6);
      Future<void> wait(int tenths) async {
        for (var i = 0; i < tenths * 2; i++) {
          await t.pump(const Duration(milliseconds: 50));
        }
      }

      final hold = await t.startGesture(up, kind: PointerDeviceKind.mouse);
      await t.pump();
      expect(value, 21, reason: 'at once');
      await wait(8);
      expect(value, inInclusiveRange(24, 25));
      final high = value;
      await hold.moveTo(down);
      await wait(8);
      expect(high - value, inInclusiveRange(7, 9), reason: 'no new wait');
      await hold.moveTo(down + const Offset(0, 80));
      await t.pump();
      final off = value;
      await wait(6);
      expect(value, off, reason: 'off it');
      await hold.up();
      await t.pumpAndSettle();
      expect(value, off, reason: 'let go');
      // A click steps once, and one at the end not at all.
      await t.tapAt(up, kind: PointerDeviceKind.mouse);
      await t.pumpAndSettle();
      expect(value, off + 1);
    },
  );

  testWidgets('a screen reader hears a Mac\'s stepper as an iPhone\'s', (
    t,
  ) async {
    final handle = t.ensureSemantics();
    SemanticsData heard(bool mac) =>
        t.getSemantics(find.byType(GlassStepper)).getSemanticsData();
    await show(t, stepper(), mac: false);
    final phone = heard(false);
    await show(t, stepper());
    final mac = heard(true);
    expect(mac.label, phone.label);
    expect(mac.value, phone.value);
    expect(mac.increasedValue, phone.increasedValue);
    expect(mac.decreasedValue, phone.decreasedValue);
    expect(mac.actions, phone.actions);
    expect(mac.flagsCollection, phone.flagsCollection);
    handle.dispose();
  });

  testWidgets('an iPhone\'s stepper keeps its two halves side by side', (
    t,
  ) async {
    await show(t, stepper(), mac: false);
    final size = t.getSize(find.byType(GlassStepper));
    expect(size.width, greaterThan(2 * size.height));
    expect(t.widget<StepPane>(find.byType(StepPane)).upright, isFalse);
  });

  testWidgets(
    'on a Mac a number field\'s stepper and a date picker\'s are the arrows one over the other',
    (t) async {
      var number = 3.0;
      await show(
        t,
        StatefulBuilder(
          builder: (context, set) => GlassNumberField(
            value: number,
            min: 0,
            max: 10,
            onChanged: (v) => set(() => number = v ?? 0),
          ),
        ),
      );
      var box = t.getRect(
        find.byWidgetPredicate(
          (w) => w is CustomPaint && w.painter is MacStepPainter,
        ),
      );
      expect(box.width, greaterThanOrEqualTo(20));
      expect(box.height, 24);
      await t.tapAt(Offset(box.right - 10, box.top + 6));
      await t.pumpAndSettle();
      expect(number, 4);
      await t.tapAt(Offset(box.right - 10, box.bottom - 6));
      await t.pumpAndSettle();
      expect(number, 3);

      var time = DateTime(2026, 12, 24, 9, 30);
      await show(
        t,
        StatefulBuilder(
          builder: (context, set) => GlassDatePicker(
            value: time,
            mode: GlassDatePickerMode.time,
            firstDate: DateTime(2026),
            lastDate: DateTime(2027),
            onChanged: (v) => set(() => time = v),
          ),
        ),
      );
      final pane = t.widget<StepPane>(find.byType(StepPane));
      expect(pane.upright, isTrue);
      box = t.getRect(find.byType(StepPane));
      expect(box.size, const Size(20, 24));
      await t.tapAt(box.topCenter + const Offset(0, 6));
      await t.pumpAndSettle();
      expect(time.hour, 10);
    },
  );
}
