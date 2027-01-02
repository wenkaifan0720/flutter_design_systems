import 'package:windows_95_ui/windows_95_ui.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'app.dart';

void main() {
  useWholePixels();

  const half9 = RawTimeOfDay(hour: 9, minute: 30);

  Widget kept(RawTimeOfDay? first, {String? labelText}) => app(
    Kept<RawTimeOfDay?>(
      first,
      width: 74,
      (value, change) =>
          Win95TimeField(value: value, onChanged: change, labelText: labelText),
    ),
  );
  Rect field(WidgetTester tester) =>
      tester.getRect(find.byType(Win95TimeField));
  Offset up(WidgetTester tester) =>
      field(tester).topRight + const Offset(-9, 5);
  Offset down(WidgetTester tester) =>
      field(tester).bottomRight + const Offset(-9, -5);
  Future<void> click(WidgetTester tester, Offset at) async {
    await tester.tapAt(at, kind: PointerDeviceKind.mouse);
    await tester.pump();
  }

  testWidgets('its buttons change the part with the focus', (tester) async {
    await tester.pumpWidget(kept(half9));
    await click(tester, up(tester));
    expect(valueOf<RawTimeOfDay?>(tester), half9.replacing(hour: 10));
    await click(tester, tester.getCenter(find.text('30')));
    await click(tester, down(tester));
    await click(tester, down(tester));
    expect(
      valueOf<RawTimeOfDay?>(tester),
      const RawTimeOfDay(hour: 10, minute: 28),
    );
    await click(tester, tester.getCenter(find.text('AM')));
    await click(tester, up(tester));
    expect(
      valueOf<RawTimeOfDay?>(tester),
      const RawTimeOfDay(hour: 22, minute: 28),
    );
    expect(find.text('PM'), findsOneWidget);
    // The keys go on from there.
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await tester.pump();
    expect(valueOf<RawTimeOfDay?>(tester)!.hour, 10);
  }, variant: desktop);

  testWidgets('a part begins again after its last value', (tester) async {
    await tester.pumpWidget(kept(const RawTimeOfDay(hour: 23, minute: 59)));
    await click(tester, up(tester));
    expect(valueOf<RawTimeOfDay?>(tester)!.hour, 0);
    await click(tester, tester.getCenter(find.text('59')));
    await click(tester, up(tester));
    expect(
      valueOf<RawTimeOfDay?>(tester),
      const RawTimeOfDay(hour: 0, minute: 0),
    );
  }, variant: desktop);

  testWidgets('a held button goes on until it is let go', (tester) async {
    await tester.pumpWidget(kept(half9));
    final press = await tester.startGesture(
      up(tester),
      kind: PointerDeviceKind.mouse,
    );
    await tester.pump(const Duration(milliseconds: 150));
    expect(valueOf<RawTimeOfDay?>(tester)!.hour, 10);
    for (var i = 0; i < 6; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(valueOf<RawTimeOfDay?>(tester)!.hour, 12);
    await press.up();
    await tester.pump(const Duration(seconds: 1));
    expect(valueOf<RawTimeOfDay?>(tester)!.hour, 12);
  }, variant: desktop);

  testWidgets('an empty field starts at noon', (tester) async {
    await tester.pumpWidget(kept(null));
    await click(tester, up(tester));
    expect(
      valueOf<RawTimeOfDay?>(tester),
      const RawTimeOfDay(hour: 12, minute: 0),
    );
  }, variant: desktop);

  testWidgets('its access key goes to the hour', (tester) async {
    await tester.pumpWidget(
      app(
        Win95Window(
          title: const Text('Window'),
          child: Column(
            children: [
              Win95Button(onPressed: () {}, child: const Text('Before')),
              Win95TimeField(
                value: half9,
                onChanged: (_) {},
                labelText: '&Start:',
              ),
            ],
          ),
        ),
      ),
    );
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.sendKeyDownEvent(LogicalKeyboardKey.altLeft);
    await tester.sendKeyEvent(LogicalKeyboardKey.keyS);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.altLeft);
    await tester.pump();
    final hour = tester.element(find.text('9'));
    expect(Focus.of(hour).hasPrimaryFocus, isTrue);
  }, variant: desktop);

  testWidgets('without onChanged nothing changes it', (tester) async {
    await tester.pumpWidget(
      app(
        const SizedBox(
          width: 74,
          child: Win95TimeField(value: half9, onChanged: null),
        ),
      ),
    );
    await click(tester, up(tester));
    expect(find.text('9'), findsOneWidget);
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    final hour = tester.element(find.text('9'));
    expect(Focus.of(hour).hasFocus, isFalse);
  }, variant: desktop);
}
