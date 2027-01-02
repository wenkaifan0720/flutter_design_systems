import 'dart:async';

import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';
import 'package:ui_core/ui_core.dart' show RawLoop;

import 'scene.dart';

void main() {
  SceneBinding.instance;
  const ms = Duration(milliseconds: 1);

  testWidgets('A click reaches the button in sight as the page comes back', (
    t,
  ) async {
    await ready(t, size: const Size(900, 600));
    final nav = GlobalKey<NavigatorState>();
    final pressed = <String>[];
    await t.pumpWidget(
      GlassApp(
        device: GlassDevice.desktop,
        navigatorKey: nav,
        home: Center(
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (final name in ['One', 'Two'])
                SizedBox(
                  width: 100,
                  child: GlassButton(
                    onPressed: () => pressed.add(name),
                    child: Text(name),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
    final first = t.getRect(find.text('One'));
    unawaited(
      nav.currentState!.push(
        GlassPageRoute<void>(builder: (_) => const Text('Details')),
      ),
    );
    await t.pump();
    await t.pump(ms * 600);
    nav.currentState!.pop();
    await t.pump();
    await t.pump(ms * 100);
    final second = t.getCenter(find.text('Two'));
    expect(first.contains(second), isTrue);
    await t.tapAt(second, kind: PointerDeviceKind.mouse);
    await t.pump(ms * 600);
    expect(pressed, ['Two']);
  });

  for (final marked in [true, false]) {
    testWidgets(
      'Return ${marked ? 'chooses Delete as the default' : 'leaves Delete and Cancel alone'} in a confirmation dialog',
      (t) async {
        await ready(t, size: const Size(900, 600));
        final chosen = <String>[];
        var open = true;
        await t.pumpWidget(
          GlassApp(
            device: GlassDevice.desktop,
            home: StatefulBuilder(
              builder: (context, set) => GlassConfirmationDialog(
                open: open,
                onOpenChanged: (on) => set(() => open = on),
                title: 'Delete this photo?',
                actions: [
                  GlassAlertAction(
                    label: 'Delete',
                    isDestructiveAction: true,
                    isDefaultAction: marked,
                    onPressed: () => chosen.add('Delete'),
                  ),
                  GlassAlertAction(
                    label: 'Cancel',
                    cancel: true,
                    onPressed: () => chosen.add('Cancel'),
                  ),
                ],
                child: const Text('Photo'),
              ),
            ),
          ),
        );
        await t.pump();
        await t.pump(ms * 600);
        expect(find.text('Delete'), findsOneWidget);
        await t.sendKeyEvent(LogicalKeyboardKey.enter);
        await t.pump();
        await t.pump(ms * 600);
        expect(chosen, marked ? ['Delete'] : isEmpty);
      },
    );
  }

  final mac = TargetPlatformVariant.only(TargetPlatform.macOS);
  const at = Offset(450, 300);
  final refresh = GlobalKey<GlassRefreshControlState>();

  Future<void> page(
    WidgetTester t,
    Widget list,
    Future<void> Function() run, {
    GlassDevice device = GlassDevice.desktop,
  }) async {
    await ready(t, size: const Size(900, 600));
    await t.pumpWidget(
      GlassApp(
        device: device,
        home: GlassRefreshControl(key: refresh, onRefresh: run, child: list),
      ),
    );
    await t.pump();
  }

  Future<TestGesture> pull(WidgetTester t, double by) async {
    final hand = await t.createGesture(kind: PointerDeviceKind.trackpad);
    await hand.panZoomStart(at);
    for (var i = 1; i <= 20; i++) {
      await hand.panZoomUpdate(at, pan: Offset(0, by * i / 20));
      await t.pump(ms * 16);
    }
    return hand;
  }

  testWidgets('An immediate refresh runs only once per pull', (t) async {
    var runs = 0;
    await page(t, ListView(children: const [SizedBox(height: 1200)]), () async {
      runs++;
    });
    for (var i = 1; i <= 2; i++) {
      final hand = await pull(t, 800);
      expect(runs, i);
      await hand.panZoomEnd();
      await t.pump();
      await t.pump(ms * 600);
    }
  }, variant: mac);

  testWidgets(
    'The list comes to rest even if its physics change on the way up',
    (t) async {
      final list = ScrollController();
      addTearDown(list.dispose);
      final done = Completer<void>();
      late StateSetter change;
      ScrollPhysics? physics;
      await page(
        t,
        StatefulBuilder(
          builder: (context, set) {
            change = set;
            return ListView(
              controller: list,
              physics: physics,
              children: const [SizedBox(height: 1200)],
            );
          },
        ),
        () => done.future,
      );
      unawaited(refresh.currentState!.refresh());
      await t.pump();
      await t.pump(ms * 600);
      expect(list.offset, closeTo(-65, .1));
      done.complete();
      await t.pump();
      await t.pump();
      await t.pump(ms * 140);
      expect(list.offset, closeTo(-32.5, 3));
      final old = list.position;
      change(() => physics = const AlwaysScrollableScrollPhysics());
      await t.pump();
      expect(list.position, isNot(same(old)));
      await t.pump(ms * 400);
      expect(list.offset, 0);
      expect(list.position.isScrollingNotifier.value, isFalse);
    },
    variant: mac,
  );

  testWidgets(
    'Turning back past both ends of a short list gives no extra pull',
    (t) async {
      final list = ScrollController();
      addTearDown(list.dispose);
      var runs = 0;
      await page(
        t,
        ListView(
          controller: list,
          physics: const AlwaysScrollableScrollPhysics(),
        ),
        () async {
          runs++;
        },
      );
      final hand = await t.createGesture(kind: PointerDeviceKind.trackpad);
      await hand.panZoomStart(at);
      Future<void> to(double y) async {
        await hand.panZoomUpdate(at, pan: Offset(0, y));
        await t.pump(ms * 16);
      }

      await to(-20);
      await to(-40);
      expect(list.offset, closeTo(20 * .07, .01));
      await to(100);
      expect(runs, 0);
      expect(-list.offset, closeTo(69 + (120 - 69) * .07, .01));
      await hand.panZoomEnd();
      await t.pump();
      await t.pump(ms * 600);
    },
    variant: mac,
  );

  testWidgets('A reversed list shows its spinner in the gap at the bottom', (
    t,
  ) async {
    final list = ScrollController();
    addTearDown(list.dispose);
    final done = Completer<void>();
    await page(
      t,
      ListView(
        reverse: true,
        controller: list,
        children: const [SizedBox(height: 1200)],
      ),
      () => done.future,
    );
    final hand = await pull(t, -400);
    expect(-list.offset, inInclusiveRange(89, 94));
    final seen = await see(t);
    expect(seen.at(const Offset(450, 559)), lessThan(200));
    expect(seen.at(const Offset(450, 41)), greaterThan(250));
    await hand.panZoomUpdate(at, pan: const Offset(0, -800));
    await t.pump(ms * 16);
    expect(refresh.currentState!.refreshing, isTrue);
    await hand.panZoomEnd();
    await t.pump();
    await t.pump(ms * 50);
    await t.pump(ms * 600);
    expect(list.offset, closeTo(-65, .1));
    done.complete();
    await t.pump();
    await t.pump();
    await t.pump(ms * 300);
    expect(list.offset, 0);
  }, variant: mac);

  for (final pad in [true, false]) {
    testWidgets(
      'On a tablet ${pad ? 'two fingers' : 'a finger'} can pull a reversed list from the bottom',
      (t) async {
        final done = Completer<void>();
        await page(
          t,
          ListView(reverse: true, children: const [SizedBox(height: 1200)]),
          () => done.future,
          device: GlassDevice.mobile,
        );
        if (pad) {
          await (await pull(t, -400)).panZoomEnd();
        } else {
          final hand = await t.startGesture(const Offset(450, 500));
          for (var i = 0; i < 20; i++) {
            await hand.moveBy(const Offset(0, -20));
            await t.pump(ms * 16);
          }
          await hand.up();
        }
        expect(refresh.currentState!.refreshing, isTrue);
        done.complete();
        await t.pump();
        await t.pump(ms * 1200);
      },
      variant: mac,
    );
  }

  testWidgets(
    'A refresh that finishes before the list moves stops its spinner',
    (t) async {
      final list = ScrollController();
      addTearDown(list.dispose);
      await page(
        t,
        ListView(controller: list, children: const [SizedBox(height: 1200)]),
        () async {},
      );
      expect(RawLoop.anyMoves, isFalse);
      await refresh.currentState!.refresh();
      await t.pump();
      expect(list.offset, 0);
      expect(list.position.isScrollingNotifier.value, isFalse);
      expect(RawLoop.anyMoves, isFalse);
      await t.pump(ms * 16);
      expect(t.binding.transientCallbackCount, 0);
    },
    variant: mac,
  );

  testWidgets(
    'Shift and Left select text in a read-only field in a Mac alert',
    (t) async {
      await ready(t, size: const Size(900, 600));
      final words = TextEditingController(text: 'Maple');
      final focus = FocusNode();
      addTearDown(words.dispose);
      addTearDown(focus.dispose);
      await t.pumpWidget(
        const GlassApp(device: GlassDevice.desktop, home: Text('Trees')),
      );
      final answer = showGlassAlert(
        t.element(find.text('Trees')),
        title: 'Name',
        content: GlassTextField(
          readOnly: true,
          controller: words,
          focusNode: focus,
        ),
        actions: [
          GlassAlertAction(label: 'Done', value: true, onPressed: () {}),
        ],
      );
      await t.pump();
      await t.pump(ms * 600);
      focus.requestFocus();
      await t.pump();
      expect(focus.hasPrimaryFocus, isTrue);
      words.selection = TextSelection.collapsed(offset: words.text.length);
      await t.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
      await t.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
      await t.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
      await t.pump();
      expect(words.selection.textInside(words.text), 'e');
      await t.sendKeyEvent(LogicalKeyboardKey.enter);
      await t.pump();
      await t.pump(ms * 600);
      expect(find.byType(GlassAlert), findsNothing);
      expect(await answer, isTrue);
    },
    variant: mac,
  );
}
