import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

import 'scene.dart';

// A date, a time, a colour, a slider, a menu of values in a row of a list and a group of radio buttons on one page, by the mouse and the keys, with a
// Mac's sizes and an iPad's: what each does, side by side.
void main() {
  SceneBinding.instance;
  Future<Map<String, Object?>> tried(WidgetTester t, GlassDevice device) async {
    await ready(t, size: const Size(1100, 1000));
    var day = DateTime(2026, 11, 18, 9, 30),
        colour = const Color(0xFF0088FF),
        much = .5,
        sort = 'Date',
        size = 'Small';
    final told = <String>[];
    await t.pumpWidget(
      GlassApp(
        device: device,
        home: StatefulBuilder(
          builder: (context, set) => ListView(
            padding: const EdgeInsets.all(20),
            children: [
              Row(
                children: [
                  GlassDatePicker(
                    key: const Key('date'),
                    value: day,
                    onChanged: (v) => set(() => day = v),
                    firstDate: DateTime(2026, 11, 10),
                    lastDate: DateTime(2027, 12, 31),
                    semanticLabel: 'Date',
                  ),
                  const SizedBox(width: 20),
                  GlassDatePicker(
                    key: const Key('time'),
                    mode: GlassDatePickerMode.time,
                    value: day,
                    onChanged: (v) => set(() => day = v),
                    firstDate: DateTime(2026, 11, 10),
                    lastDate: DateTime(2027, 12, 31),
                    semanticLabel: 'Time',
                  ),
                  const SizedBox(width: 200),
                  GlassColorWell(
                    value: colour,
                    onChanged: (v) => set(() => colour = v),
                    title: 'Label',
                    semanticLabel: 'Colour',
                  ),
                ],
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: 300,
                child: GlassSlider(
                  value: much,
                  min: -1,
                  neutralValue: 0,
                  onChanged: (v) => set(() => much = v),
                  semanticLabel: 'Warmth',
                ),
              ),
              const SizedBox(height: 300),
              GlassListSection(
                children: [
                  GlassListRow(
                    title: const Text('Sort by'),
                    trailing: GlassMenuPicker<String>(
                      value: sort,
                      options: const ['Name', 'Date', 'Size'],
                      onChanged: (v) => set(() => sort = v),
                    ),
                  ),
                  GlassListRow(
                    title: const Text('Rows'),
                    onTap: () => told.add('rows'),
                  ),
                ],
              ),
              GlassRadioGroup<String>(
                groupValue: size,
                onChanged: (v) => set(() => size = v!),
                label: const Text('Icons'),
                children: const [
                  GlassRadio(value: 'Small', label: Text('Small')),
                  GlassRadio(value: 'Large', label: Text('Large')),
                ],
              ),
            ],
          ),
        ),
      ),
    );
    await t.pumpAndSettle();
    final got = <String, Object?>{};
    Future<void> key(LogicalKeyboardKey key) async {
      await t.sendKeyEvent(key);
      await t.pumpAndSettle();
    }

    final mouse = await t.createGesture(kind: PointerDeviceKind.mouse);
    await mouse.addPointer(location: const Offset(1, 990));
    Future<void> click(Offset at) async {
      await mouse.moveTo(at);
      await t.pump();
      await mouse.down(at);
      await t.pump(const Duration(milliseconds: 60));
      await mouse.up();
      await t.pumpAndSettle();
    }

    bool focused(String words) =>
        FocusManager.instance.primaryFocus?.context
            ?.findAncestorWidgetOfExactType<GlassRadio<String>>()
            ?.value ==
        words;
    bool shows(String words) => find.text(words).evaluate().isNotEmpty;
    await click(t.getCenter(find.byKey(const Key('date'))));
    got['a click on the date opens a calendar'] = find
        .byType(GlassCalendar)
        .evaluate()
        .isNotEmpty;
    await key(LogicalKeyboardKey.arrowUp);
    got['Up'] = '$day';
    await key(LogicalKeyboardKey.escape);
    got['Escape leaves it open'] = find
        .byType(GlassCalendar)
        .evaluate()
        .isNotEmpty;
    await click(t.getCenter(find.byKey(const Key('time'))));
    await key(LogicalKeyboardKey.arrowUp);
    got['a click on the time and Up'] = '$day';
    await key(LogicalKeyboardKey.escape);
    await click(const Offset(600, 980));
    await click(t.getCenter(find.byType(GlassColorWell)));
    got['a click on the colour well opens its picker'] = shows('Spectrum');
    await key(LogicalKeyboardKey.escape);
    got['Escape leaves that open'] = shows('Spectrum');
    await click(t.getCenter(find.text('Sort by')));
    got["a click on the row's words"] = find.text('Name').evaluate().length;
    await key(LogicalKeyboardKey.escape);
    await click(t.getCenter(find.text('Date')));
    got['a click on its value'] = find.text('Name').evaluate().length;
    await key(LogicalKeyboardKey.arrowUp);
    await key(LogicalKeyboardKey.enter);
    got['Up and Return'] = sort;
    await click(t.getCenter(find.text('Large')));
    got['a click on a radio button'] = size;
    for (var i = 0; i < 20 && !focused('Large'); i++) {
      await key(LogicalKeyboardKey.tab);
    }
    await key(LogicalKeyboardKey.arrowUp);
    got['Tab to the group, and Up'] = size;
    // Back to the colour well.
    for (
      var i = 0;
      i < 20 &&
          FocusManager.instance.primaryFocus?.context
                  ?.findAncestorWidgetOfExactType<GlassColorWell>() ==
              null;
      i++
    ) {
      await key(LogicalKeyboardKey.tab);
    }
    await key(LogicalKeyboardKey.space);
    got['Tab to the colour well, and Space'] = shows('Spectrum');
    await key(LogicalKeyboardKey.escape);

    final line = t.getRect(find.byType(GlassSlider));
    await mouse.moveTo(Offset(line.left + line.width * .75, line.center.dy));
    await mouse.down(Offset(line.left + line.width * .75, line.center.dy));
    final seen = <double>[];
    for (var x = .75; x > .3; x -= .05) {
      await mouse.moveTo(Offset(line.left + line.width * x, line.center.dy));
      await t.pump(const Duration(milliseconds: 16));
      seen.add(much);
    }
    await mouse.up();
    got['steps of the slider over its neutral value'] = {
      for (var i = 1; i < seen.length; i++)
        (seen[i - 1] - seen[i]).toStringAsFixed(1),
    };
    return got;
  }

  testWidgets(
    "with a Mac's sizes",
    variant: TargetPlatformVariant.only(TargetPlatform.macOS),
    (t) async => expect(await tried(t, GlassDevice.desktop), {
      // It is written part by part.
      'a click on the date opens a calendar': false,
      'Up': '2027-11-18 09:30:00.000',
      'Escape leaves it open': false,
      'a click on the time and Up': '2027-11-18 09:31:00.000',
      'a click on the colour well opens its picker': true,
      'Escape leaves that open': false,
      "a click on the row's words": 0,
      'a click on its value': 1,
      'Up and Return': 'Name',
      'a click on a radio button': 'Large',
      'Tab to the group, and Up': 'Small',
      'Tab to the colour well, and Space': true,
      'steps of the slider over its neutral value': {'0.1'},
    }),
  );

  testWidgets(
    "with an iPad's sizes",
    variant: TargetPlatformVariant.only(TargetPlatform.iOS),
    (t) async => expect(await tried(t, GlassDevice.mobile), {
      'a click on the date opens a calendar': true,
      'Up': '2026-11-18 09:30:00.000',
      'Escape leaves it open': false,
      'a click on the time and Up': '2026-11-18 09:30:00.000',
      'a click on the colour well opens its picker': true,
      'Escape leaves that open': false,
      "a click on the row's words": 0,
      'a click on its value': 1,
      'Up and Return': 'Size',
      'a click on a radio button': 'Large',
      'Tab to the group, and Up': 'Small',
      'Tab to the colour well, and Space': true,
      'steps of the slider over its neutral value': {'0.1'},
    }),
  );
}
