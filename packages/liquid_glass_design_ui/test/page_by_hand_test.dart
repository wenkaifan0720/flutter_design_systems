import 'dart:async' show unawaited;

import 'package:flutter/gestures.dart'
    show PointerDeviceKind, PointerScrollEvent, kBackMouseButton;
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

import 'scene.dart';

// Buttons on a page that scrolls, pages over one another and an alert, by the mouse, the trackpad and the keys, with a Mac's sizes and an iPad's:
// what each does, side by side.
void main() {
  SceneBinding.instance;
  Future<Map<String, Object?>> tried(WidgetTester t, GlassDevice device) async {
    await ready(t, size: const Size(900, 700));
    final told = <String>[], scroll = ScrollController();
    addTearDown(scroll.dispose);
    await t.pumpWidget(
      GlassApp(
        device: device,
        home: GlassBarRoom(
          bar: GlassNavigationBar(
            controller: scroll,
            title: const Text('Plan'),
            trailing: [
              GlassButtonGroup(
                items: [
                  GlassBarItem(
                    label: const Text('Add'),
                    onPressed: () => told.add('Add'),
                  ),
                ],
              ),
            ],
          ),
          builder: (context, top) => ListView(
            controller: scroll,
            padding: EdgeInsets.only(top: top + 20, left: 20, right: 20),
            children: [
              for (var i = 0; i < 60; i++)
                Align(
                  alignment: Alignment.centerLeft,
                  heightFactor: 1.5,
                  child: GlassButton(
                    onPressed: () => told.add('$i'),
                    child: Text('Button $i'),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
    await t.pumpAndSettle();
    final got = <String, Object?>{};
    List<String> said() {
      final all = [...told];
      told.clear();
      return all;
    }

    Future<void> key(LogicalKeyboardKey key, [LogicalKeyboardKey? held]) async {
      if (held != null) await t.sendKeyDownEvent(held);
      await t.sendKeyEvent(key);
      if (held != null) await t.sendKeyUpEvent(held);
      await t.pumpAndSettle();
    }

    final mouse = await t.createGesture(kind: PointerDeviceKind.mouse);
    await mouse.addPointer(location: const Offset(700, 400));
    Future<void> click(Offset at) async {
      await mouse.moveTo(at);
      await t.pump();
      await mouse.down(at);
      await t.pump(const Duration(milliseconds: 50));
      await mouse.up();
      await t.pump();
    }

    // Thrown with two fingers, the page runs on; a click on what is under the pointer then.
    final pad = await t.createGesture(kind: PointerDeviceKind.trackpad);
    await pad.panZoomStart(const Offset(60, 400));
    for (var i = 1; i <= 8; i++) {
      await pad.panZoomUpdate(
        const Offset(60, 400),
        pan: Offset(0, -30.0 * i),
        timeStamp: Duration(milliseconds: 16 * i),
      );
      await t.pump(const Duration(milliseconds: 16));
    }
    await pad.panZoomEnd(timeStamp: const Duration(milliseconds: 130));
    for (var i = 0; i < 6; i++) {
      await t.pump(const Duration(milliseconds: 16));
    }
    final ran = scroll.offset;
    await t.pump(const Duration(milliseconds: 16));
    got['the page runs on'] = scroll.offset > ran;
    await click(const Offset(60, 400));
    got['a click on a button as it runs'] = said().length;
    await t.pumpAndSettle();
    await t.sendEventToBinding(
      const PointerScrollEvent(
        position: Offset(60, 400),
        scrollDelta: Offset(0, 300),
      ),
    );
    await t.pump(const Duration(milliseconds: 32));
    await click(const Offset(60, 400));
    got['and after a notch of a wheel'] = said().length;
    await t.pumpAndSettle();

    // Pages and an alert.
    final page = t.element(find.byType(ListView));
    Future<void> push({bool refuses = false}) async {
      unawaited(
        Navigator.of(page).push(
          GlassPageRoute<void>(
            builder: (context) => PopScope(
              canPop: !refuses,
              onPopInvokedWithResult: (went, _) => told.add('went $went'),
              child: const Center(child: Text('The next page')),
            ),
          ),
        ),
      );
      await t.pumpAndSettle();
    }

    bool next() => find.text('The next page').evaluate().isNotEmpty;
    await push();
    await key(LogicalKeyboardKey.escape);
    got['Escape on the next page leaves it'] = !next();
    final side = await t.startGesture(
      const Offset(450, 300),
      kind: PointerDeviceKind.mouse,
      buttons: kBackMouseButton,
    );
    await side.up();
    await t.pumpAndSettle();
    got["the mouse's back button leaves it"] = !next();
    if (next()) Navigator.of(page).pop();
    await t.pumpAndSettle();
    said();
    await push(refuses: true);
    unawaited(Navigator.of(page).maybePop());
    await t.pumpAndSettle();
    got['a page that refuses stays'] = '${next()}, ${said()}';
    Navigator.of(page).pop();
    await t.pumpAndSettle();
    said();

    unawaited(
      showGlassAlert(
        page,
        title: 'Save?',
        actions: [
          GlassAlertAction(label: 'Cancel', cancel: true, onPressed: () {}),
          GlassAlertAction(
            label: 'Save',
            isDefaultAction: true,
            onPressed: () => told.add('saved'),
          ),
        ],
      ),
    );
    await t.pumpAndSettle();
    await click(const Offset(20, 690));
    await t.pumpAndSettle();
    got['a click beside an alert leaves it'] = find
        .text('Save?')
        .evaluate()
        .isNotEmpty;
    await key(LogicalKeyboardKey.enter);
    got['Return in it'] = said();
    got['and it has gone'] = find.text('Save?').evaluate().isEmpty;
    return got;
  }

  testWidgets(
    "with a Mac's sizes",
    variant: TargetPlatformVariant.only(TargetPlatform.macOS),
    (t) async => expect(await tried(t, GlassDevice.desktop), {
      'the page runs on': true,
      'a click on a button as it runs': 1,
      'and after a notch of a wheel': 1,
      'Escape on the next page leaves it': false,
      "the mouse's back button leaves it": false,
      'a page that refuses stays': 'true, [went false]',
      'a click beside an alert leaves it': true,
      'Return in it': ['saved'],
      'and it has gone': true,
    }),
  );

  testWidgets(
    "with an iPad's sizes",
    variant: TargetPlatformVariant.only(TargetPlatform.iOS),
    (t) async => expect(await tried(t, GlassDevice.mobile), {
      'the page runs on': true,
      'a click on a button as it runs': 1,
      'and after a notch of a wheel': 1,
      'Escape on the next page leaves it': false,
      "the mouse's back button leaves it": false,
      'a page that refuses stays': 'true, [went false]',
      'a click beside an alert leaves it': true,
      'Return in it': ['saved'],
      'and it has gone': true,
    }),
  );
}
