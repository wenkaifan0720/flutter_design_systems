import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

import 'scene.dart';

// A mouse on an iPad, as iPadOS 27.2 takes one: mostly as a finger, where a Mac's does something of its own.
void main() {
  SceneBinding.instance;
  const size = Size(834, 1194);
  final pad = TargetPlatformVariant.only(TargetPlatform.iOS),
      mac = TargetPlatformVariant.only(TargetPlatform.macOS);

  Widget page(Widget child) => GlassApp(
    debugShowCheckedModeBanner: false,
    home: ColoredBox(color: const Color(0xFFF2F2F7), child: child),
  );

  Future<TestGesture> press(WidgetTester t, Offset at) async {
    final mouse = await t.startGesture(at, kind: PointerDeviceKind.mouse);
    await t.pump(const Duration(milliseconds: 300));
    return mouse;
  }

  Future<void> to(WidgetTester t, TestGesture mouse, Offset at) async {
    await mouse.moveTo(at);
    await t.pump(const Duration(milliseconds: 60));
    await mouse.up();
    await t.pumpAndSettle();
  }

  for (final desk in [false, true]) {
    final on = desk ? 'with a Mac\'s sizes' : 'on an iPad';
    testWidgets(
      '${desk ? 'no answer is chosen by sliding' : 'the answer a mouse is let go on is chosen'} $on',
      (t) async {
        await ready(t, size: size);
        final told = <String>[];
        await t.pumpWidget(
          page(
            Center(
              child: Builder(
                builder: (context) => GlassButton(
                  onPressed: () => showGlassAlert(
                    context,
                    title: 'Keep it?',
                    actions: [
                      GlassAlertAction(
                        label: 'Cancel',
                        cancel: true,
                        onPressed: () => told.add('Cancel'),
                      ),
                      GlassAlertAction(
                        label: 'Keep',
                        onPressed: () => told.add('Keep'),
                      ),
                    ],
                  ),
                  child: const Text('Ask'),
                ),
              ),
            ),
          ),
        );
        await t.pumpAndSettle();
        await t.tap(find.text('Ask'));
        await t.pumpAndSettle();
        final mouse = await press(t, t.getCenter(find.text('Keep')));
        await to(t, mouse, t.getCenter(find.text('Cancel')));
        expect(told, desk ? isEmpty : ['Cancel']);
      },
      variant: desk ? mac : pad,
    );

    testWidgets('how far off a button a mouse still presses it $on', (t) async {
      await ready(t, size: size);
      var pressed = 0;
      await t.pumpWidget(
        page(
          Center(
            child: GlassButton(
              onPressed: () => pressed++,
              child: const Text('Send'),
            ),
          ),
        ),
      );
      final button = t.getRect(find.byType(GlassButton));
      await to(
        t,
        await press(t, button.center),
        button.bottomCenter + const Offset(0, 20),
      );
      expect(pressed, desk ? 0 : 1);
      await to(
        t,
        await press(t, button.center),
        button.bottomCenter + const Offset(0, 35),
      );
      expect(pressed, desk ? 0 : 1);
    }, variant: desk ? mac : pad);
  }

  testWidgets('a click on the line of a slider moves nothing on an iPad', (
    t,
  ) async {
    await ready(t, size: size);
    var value = .2;
    await t.pumpWidget(
      page(
        Center(
          child: SizedBox(
            width: 400,
            child: StatefulBuilder(
              builder: (context, set) => GlassSlider(
                value: value,
                onChanged: (to) => set(() => value = to),
              ),
            ),
          ),
        ),
      ),
    );
    final line = t.getRect(find.byType(GlassSlider));
    Offset at(double share) =>
        Offset(line.left + line.width * share, line.center.dy);
    await to(t, await press(t, at(.7)), at(.7));
    expect(value, .2);
    await to(t, await press(t, at(.7)), at(.9));
    expect(value, .2);
    await to(t, await press(t, at(.22)), at(.6));
    expect(value, closeTo(.6, .05));
  }, variant: pad);

  testWidgets('a wheel beside a popover scrolls the page and closes it', (
    t,
  ) async {
    await ready(t, size: size);
    final scroll = ScrollController();
    addTearDown(scroll.dispose);
    var open = true;
    await t.pumpWidget(
      page(
        StatefulBuilder(
          builder: (context, set) => ListView(
            controller: scroll,
            children: [
              Align(
                alignment: Alignment.topLeft,
                child: GlassPopover(
                  open: open,
                  onOpenChanged: (to) => set(() => open = to),
                  content: (context) => const SizedBox(width: 200, height: 120),
                  child: GlassButton(
                    onPressed: () {},
                    child: const Text('Filter'),
                  ),
                ),
              ),
              const SizedBox(height: 3000),
            ],
          ),
        ),
      ),
    );
    await t.pumpAndSettle();
    final wheel = TestPointer(9, PointerDeviceKind.mouse);
    await t.sendEventToBinding(wheel.hover(const Offset(400, 1000)));
    await t.sendEventToBinding(wheel.scroll(const Offset(0, 60)));
    await t.pumpAndSettle();
    expect(open, isFalse);
    expect(scroll.offset, 60);
  }, variant: pad);

  testWidgets('two fingers on a trackpad beside a popover do as well', (
    t,
  ) async {
    await ready(t, size: size);
    final scroll = ScrollController();
    addTearDown(scroll.dispose);
    var open = true;
    await t.pumpWidget(
      page(
        StatefulBuilder(
          builder: (context, set) => ListView(
            controller: scroll,
            children: [
              Align(
                alignment: Alignment.topLeft,
                child: GlassPopover(
                  open: open,
                  onOpenChanged: (to) => set(() => open = to),
                  content: (context) => const SizedBox(width: 200, height: 120),
                  child: GlassButton(
                    onPressed: () {},
                    child: const Text('Filter'),
                  ),
                ),
              ),
              const SizedBox(height: 3000),
            ],
          ),
        ),
      ),
    );
    await t.pumpAndSettle();
    final fingers = await t.createGesture(kind: PointerDeviceKind.trackpad);
    const at = Offset(400, 1000);
    await fingers.panZoomStart(at);
    for (var i = 1; i <= 8; i++) {
      await fingers.panZoomUpdate(at, pan: Offset(0, -10.0 * i));
      await t.pump(const Duration(milliseconds: 16));
    }
    await fingers.panZoomEnd();
    await t.pumpAndSettle();
    expect(open, isFalse);
    expect(scroll.offset, greaterThan(40));
  }, variant: pad);
}
