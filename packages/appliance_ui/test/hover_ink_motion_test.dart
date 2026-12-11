// A row's title takes its surface's ink, eased with the face as the keys come
// to it, never switched in one frame. A pointer passing over leaves the ink
// as it is: an appliance answers a touch, not a hand over it.
import 'package:appliance_ui/appliance_ui.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

Future<TestGesture> _show(WidgetTester tester, Widget child) async {
  await tester.pumpWidget(
    ApplianceApp(
      brightness: Brightness.light,
      home: Align(
        alignment: Alignment.topLeft,
        child: SizedBox(width: 360, child: child),
      ),
    ),
  );
  final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
  await mouse.addPointer(location: const Offset(700, 500));
  addTearDown(mouse.removePointer);
  await tester.pumpAndSettle();
  return mouse;
}

// The colour at rest, a frame after [act], and settled.
Future<(Color, Color, Color)> _after(
  WidgetTester tester,
  Future<void> Function() act,
  Color Function() read,
) async {
  final rest = read();
  await act();
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 30));
  final mid = read();
  await tester.pumpAndSettle();
  return (rest, mid, read());
}

void main() {
  setUpAll(applianceLoadFonts);

  Color ink(WidgetTester tester) => tester
      .renderObject<RenderParagraph>(find.text('Booth'))
      .text
      .style!
      .color!;

  testWidgets("a row's title eases to its focus ink", (tester) async {
    await _show(
      tester,
      ApplianceListTile(title: const Text('Booth'), onTap: () {}),
    );
    final (rest, mid, lit) = await _after(
      tester,
      () => tester.sendKeyEvent(LogicalKeyboardKey.tab),
      () => ink(tester),
    );
    expect(lit, isNot(rest), reason: 'focus left the ink as it was');
    expect(mid, isNot(rest), reason: 'the ink waited past the first frame');
    expect(mid, isNot(lit), reason: 'the ink switched in one frame');
  }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));

  testWidgets("a pointer over a row leaves its title's ink as it is", (
    tester,
  ) async {
    final mouse = await _show(
      tester,
      ApplianceListTile(title: const Text('Booth'), onTap: () {}),
    );
    final (rest, mid, over) = await _after(
      tester,
      () => mouse.moveTo(tester.getCenter(find.text('Booth'))),
      () => ink(tester),
    );
    expect(mid, rest, reason: 'the ink moved under a pointer');
    expect(over, rest, reason: 'the row answered a pointer passing over it');
  }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));
}
