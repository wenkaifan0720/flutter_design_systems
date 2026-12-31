import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

import 'scene.dart';

// A context menu on a Mac opens as the right button comes down, or the left one with Control, as AppKit's: held and moved on to a row, letting
// go there chooses it.
void main() {
  late List<String> did;
  setUp(() => did = []);

  Widget thing(String name, {Widget? inside}) => GlassContextMenu(
    items: [
      for (final verb in ['Copy', 'Move'])
        GlassMenuItem(
          label: '$verb $name',
          onPressed: () => did.add('$verb $name'),
        ),
    ],
    child: GestureDetector(
      onTap: () => did.add('tap $name'),
      child: Container(
        width: inside == null ? 120 : 260,
        height: inside == null ? 80 : 200,
        color: const Color(0xFFDDDDDD),
        alignment: Alignment.topLeft,
        child: inside ?? Text(name),
      ),
    ),
  );

  Future<void> show(WidgetTester t, Widget child) async {
    await ready(t, size: const Size(700, 500));
    await t.pumpWidget(
      GlassApp(
        debugShowCheckedModeBanner: false,
        home: GlassSizes.desktop(
          child: Align(alignment: Alignment.topLeft, child: child),
        ),
      ),
    );
    await t.pump();
  }

  const at = Offset(60, 50);
  Future<TestGesture> press(
    WidgetTester t, {
    Offset at = at,
    bool control = false,
  }) async {
    if (control) await t.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
    final mouse = await t.startGesture(
      at,
      kind: PointerDeviceKind.mouse,
      buttons: control ? kPrimaryButton : kSecondaryButton,
    );
    if (control) {
      addTearDown(() => t.sendKeyUpEvent(LogicalKeyboardKey.controlLeft));
    }
    await t.pump();
    await t.pump(const Duration(milliseconds: 100));
    return mouse;
  }

  final mac = TargetPlatformVariant.only(TargetPlatform.macOS);

  for (final control in [false, true]) {
    final how = control ? 'the left button with Control' : 'the right button';
    testWidgets('$how opens it as it comes down, and it stays', (t) async {
      await show(t, thing('one'));
      final mouse = await press(t, control: control);
      expect(find.text('Copy one'), findsOne);
      expect(
        t.getTopLeft(find.text('Copy one')),
        within(distance: 40, from: at),
      );
      await mouse.up();
      await t.pumpAndSettle();
      expect(find.text('Copy one'), findsOne);
      expect(did, isEmpty, reason: 'nothing under it is clicked');
    }, variant: mac);

    testWidgets('$how held chooses the row it is let go on', (t) async {
      await show(t, thing('one'));
      final mouse = await press(t, control: control);
      await mouse.moveTo(t.getCenter(find.text('Move one')));
      await t.pump();
      await mouse.up();
      await t.pumpAndSettle();
      expect(did, ['Move one']);
      expect(find.text('Copy one'), findsNothing);
    }, variant: mac);
  }

  testWidgets('let go beside the menu it closes', (t) async {
    await show(t, thing('one'));
    final mouse = await press(t);
    await mouse.moveTo(const Offset(600, 400));
    await t.pump();
    await mouse.up();
    await t.pumpAndSettle();
    expect(find.text('Copy one'), findsNothing);
    expect(did, isEmpty);
  }, variant: mac);

  testWidgets('of two, one in the other, the inner opens', (t) async {
    await show(t, thing('outer', inside: thing('inner')));
    final mouse = await press(t);
    await mouse.up();
    await t.pumpAndSettle();
    expect(find.text('Copy inner'), findsOne);
    expect(find.text('Copy outer'), findsNothing);
  }, variant: mac);

  testWidgets('on Windows it opens as the right button is let go, and Control '
      'with a click is a click', (t) async {
    await show(t, thing('one'));
    final mouse = await press(t);
    expect(find.text('Copy one'), findsNothing);
    await mouse.up();
    await t.pumpAndSettle();
    expect(find.text('Copy one'), findsOne);
    await t.sendKeyEvent(LogicalKeyboardKey.escape);
    await t.pumpAndSettle();
    await (await press(t, control: true)).up();
    await t.pumpAndSettle();
    expect(find.text('Copy one'), findsNothing);
    expect(did, ['tap one']);
  }, variant: TargetPlatformVariant.only(TargetPlatform.windows));
}
