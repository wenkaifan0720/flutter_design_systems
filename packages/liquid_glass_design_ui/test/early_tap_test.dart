import 'dart:ui' show SemanticsAction;

import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

// A second tap soon after the one that opened something. While nothing on it can be read it does nothing, and as a double tap's second one it
// closes no menu. What asks or floats, an alert, a question and a popover, takes no tap until it has come, as long as on an iPhone and an iPad.
const button = ValueKey('button');
const ms = Duration(milliseconds: 1);
// How long it takes to come, with a finger down a little before and after that.
const before = 460 - 16, after = 460 + 24;

void main() {
  final ran = <String>[];
  GlassMenuItem item(String name) =>
      GlassMenuItem(label: name, onPressed: () => ran.add(name));
  final items = [
    item('Delete'),
    item('Copy'),
    GlassMenuItem.submenu(
      label: 'Sort',
      items: [item('Name'), item('Date'), item('Size')],
    ),
    item('Share'),
  ];

  Widget opener(Widget Function(bool open, ValueChanged<bool> change) build) {
    var open = false;
    return StatefulBuilder(
      builder: (context, set) => build(open, (on) => set(() => open = on)),
    );
  }

  Widget plain(VoidCallback onTap) => Semantics(
    label: 'Ask',
    child: GestureDetector(
      key: button,
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: const SizedBox(width: 90, height: 44),
    ),
  );

  final answers = [
    GlassAlertAction(
      label: 'Delete',
      isDestructiveAction: true,
      onPressed: () => ran.add('Delete'),
    ),
    GlassAlertAction(
      label: 'Cancel',
      cancel: true,
      onPressed: () => ran.add('Cancel'),
    ),
  ];

  Widget menu() =>
      GlassMenu(key: button, items: items, child: const Text('More'));

  Widget picker() => GlassMenuPicker(
    key: button,
    value: 'Weekly',
    options: const ['Daily', 'Weekly', 'Monthly'],
    onChanged: ran.add,
  );

  Widget more() => SizedBox(
    width: 390,
    child: GlassNavigationBar(
      title: const Text('Notes'),
      trailing: [
        GlassButtonGroup(
          items: [
            GlassBarItem(
              icon: const SizedBox(width: 20),
              semanticLabel: 'Add',
              onPressed: () {},
            ),
          ],
          overflow: items,
        ),
      ],
    ),
  );

  Widget popover() => opener(
    (open, change) => GlassPopover(
      open: open,
      onOpenChanged: change,
      content: (context) => GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => ran.add('content'),
        child: const SizedBox(width: 240, height: 200, child: Text('Shown')),
      ),
      child: plain(() => change(true)),
    ),
  );

  Widget question() => opener(
    (open, change) => GlassConfirmationDialog(
      open: open,
      onOpenChanged: change,
      title: 'Delete it?',
      actions: answers,
      child: plain(() => change(true)),
    ),
  );

  Widget alert() => Builder(
    builder: (context) => plain(
      () => showGlassAlert(context, title: 'Delete it?', actions: answers),
    ),
  );

  Future<void> show(
    WidgetTester t,
    Widget child, {
    required bool tablet,
    bool still = false,
  }) async {
    ran.clear();
    t.view
      ..devicePixelRatio = 1
      ..physicalSize = tablet ? const Size(834, 1210) : const Size(402, 874);
    addTearDown(t.view.reset);
    t.platformDispatcher.accessibilityFeaturesTestValue =
        FakeAccessibilityFeatures(reduceMotion: still);
    addTearDown(t.platformDispatcher.clearAccessibilityFeaturesTestValue);
    await t.pumpWidget(const SizedBox());
    await t.pumpWidget(GlassApp(home: Center(child: child)));
    await t.pump(const Duration(seconds: 1));
  }

  Future<void> wait(WidgetTester t, int time) async {
    for (var i = 0; i < time; i += 8) {
      await t.pump(ms * 8);
    }
  }

  var pointer = 50;
  Future<void> tap(WidgetTester t, Offset at, PointerDeviceKind kind) async {
    final finger = await t.startGesture(at, kind: kind, pointer: ++pointer);
    await wait(t, 24);
    await finger.up();
    if (kind == PointerDeviceKind.mouse) await finger.removePointer();
  }

  // Where [name] comes to lie once what [at] opens is there.
  Future<Offset> placeOf(WidgetTester t, String name, Offset at) async {
    await t.tapAt(at);
    await t.pumpAndSettle();
    return t.getCenter(find.text(name).last);
  }

  for (final tablet in [false, true]) {
    final on = tablet ? 'an iPad' : 'an iPhone';
    final things = {
      'a menu': (menu, button, 'Copy'),
      'a picker': (picker, button, 'Daily'),
      "a bar's ···": (more, null, 'Copy'),
      'a popover': (popover, button, 'Shown'),
      'a question': (question, button, 'Delete'),
      'an alert': (alert, button, 'Delete'),
    };
    for (final MapEntry(key: what, value: (build, key, row))
        in things.entries) {
      for (final kind in [
        PointerDeviceKind.touch,
        PointerDeviceKind.mouse,
        PointerDeviceKind.stylus,
      ]) {
        testWidgets('on $on $what opens under two quick taps, ${kind.name}', (
          t,
        ) async {
          Offset asked() => key != null
              ? t.getCenter(find.byKey(key))
              : t.getTopRight(find.byType(GlassButtonGroup)) +
                    const Offset(-22, 22);
          await show(t, build(), tablet: tablet);
          final at = asked(), there = await placeOf(t, row, at);
          // Again on the button, and where a row comes to lie.
          for (final second in [at, there]) {
            for (final gap in [
              if (kind == PointerDeviceKind.touch) ...[16, 80],
              48,
            ]) {
              await show(t, build(), tablet: tablet);
              await tap(t, at, kind);
              await wait(t, gap);
              await tap(t, second, kind);
              await t.pumpAndSettle();
              expect(ran, isEmpty, reason: '$gap ms, $second');
              expect(find.text(row), findsWidgets, reason: '$gap ms, $second');
            }
          }
        });
      }
    }

    testWidgets('on $on a submenu opens under two quick taps', (t) async {
      for (final gap in [16, 48, 120, 200]) {
        await show(t, menu(), tablet: tablet);
        final at = await placeOf(t, 'Sort', t.getCenter(find.byKey(button)));
        await tap(t, at, PointerDeviceKind.touch);
        await wait(t, gap);
        await tap(t, at, PointerDeviceKind.touch);
        await t.pumpAndSettle();
        expect(ran, isEmpty, reason: '$gap ms');
        expect(find.text('Date'), findsOneWidget, reason: '$gap ms');
      }
    });

    testWidgets('on $on a context menu that was let go runs no row unseen', (
      t,
    ) async {
      Widget held() => GlassContextMenu(
        items: items,
        child: const SizedBox(key: button, width: 160, height: 90),
      );
      Future<Offset> hold() async {
        await show(t, held(), tablet: tablet);
        final at = t.getCenter(find.byKey(button)),
            finger = await t.startGesture(at);
        for (var i = 0; i < 200 && find.text('Copy').evaluate().isEmpty; i++) {
          await t.pump(ms * 8);
        }
        await finger.up();
        return at;
      }

      final at = await hold();
      await t.pumpAndSettle();
      final there = t.getCenter(find.text('Copy'));
      for (final second in [at, there]) {
        for (final gap in [0, 24, 48]) {
          await hold();
          await wait(t, gap);
          await tap(t, second, PointerDeviceKind.touch);
          await t.pumpAndSettle();
          expect(ran, isEmpty, reason: '$gap ms, $second');
          expect(find.text('Copy'), findsOneWidget, reason: '$gap ms');
        }
      }
    });

    testWidgets(
      'on $on a double tap neither closes what it opened nor answers it',
      (t) async {
        for (final (build, row) in [
          (menu, 'Copy'),
          (popover, 'Shown'),
          (question, 'Delete'),
          (alert, 'Delete'),
        ]) {
          for (final still in [false, true]) {
            await show(t, build(), tablet: tablet, still: still);
            final at = t.getCenter(find.byKey(button)),
                there = await placeOf(t, row, at);
            // On a menu's rows a tap counts by then.
            for (final second in [
              const Offset(8, 200),
              if (build == question || build == alert) there,
            ]) {
              await show(t, build(), tablet: tablet, still: still);
              await tap(t, at, PointerDeviceKind.touch);
              await wait(t, build == menu ? 280 : before);
              await tap(t, second, PointerDeviceKind.touch);
              await t.pumpAndSettle();
              expect(ran, isEmpty, reason: '$row, still $still, $second');
              expect(find.text(row), findsWidgets, reason: 'still $still');
            }
          }
        }
      },
    );

    testWidgets('on $on a tap counts soon after', (t) async {
      await show(t, menu(), tablet: tablet);
      final at = t.getCenter(find.byKey(button)),
          copy = await placeOf(t, 'Copy', at);
      await show(t, menu(), tablet: tablet);
      await tap(t, at, PointerDeviceKind.touch);
      await wait(t, 200);
      await tap(t, copy, PointerDeviceKind.touch);
      await t.pumpAndSettle();
      expect(ran, ['Copy']);

      for (final build in [menu, popover]) {
        await show(t, build(), tablet: tablet);
        await tap(t, at, PointerDeviceKind.touch);
        await wait(t, build == menu ? 324 : after);
        await tap(t, const Offset(8, 200), PointerDeviceKind.touch);
        await t.pumpAndSettle();
        expect(ran, isEmpty);
        expect(find.text('Copy'), findsNothing);
        expect(find.text('Shown'), findsNothing);
      }

      for (final build in [alert, question]) {
        await show(t, build(), tablet: tablet);
        final delete = await placeOf(t, 'Delete', at);
        await show(t, build(), tablet: tablet);
        await tap(t, at, PointerDeviceKind.touch);
        await wait(t, after);
        await tap(t, delete, PointerDeviceKind.touch);
        await t.pumpAndSettle();
        expect(ran, ['Delete']);
      }
    });

    testWidgets('on $on a screen reader and the keys wait for nothing', (
      t,
    ) async {
      final heard = t.ensureSemantics();
      // As soon as it can be heard.
      Future<void> told(String name) async {
        final node = find.semantics.byPredicate(
          (node) =>
              node.label == name &&
              node.getSemanticsData().hasAction(SemanticsAction.tap),
        );
        var time = 0;
        while (node.evaluate().isEmpty && time < 400) {
          await wait(t, 8);
          time += 8;
        }
        t.semantics.tap(node.last);
        await wait(t, 24);
      }

      Future<void> key(LogicalKeyboardKey key) async {
        await t.sendKeyEvent(key);
        await wait(t, 48);
      }

      for (final (build, opens, then, runs) in [
        (menu, 'More', ['Copy'], ['Copy']),
        (menu, 'More', ['Sort', 'Date'], ['Date']),
        // The heading of a phone's submenu goes back.
        if (!tablet) (menu, 'More', ['Sort', 'Sort'], <String>[]),
        (picker, 'Weekly', ['Daily'], ['Daily']),
        (question, 'Ask', ['Delete'], ['Delete']),
        (alert, 'Ask', ['Delete'], ['Delete']),
      ]) {
        await show(t, build(), tablet: tablet);
        await told(opens);
        for (final name in then) {
          await told(name);
        }
        await t.pumpAndSettle();
        expect(ran, runs, reason: '$opens, $then');
        expect(find.text('Date'), findsNothing, reason: '$opens, $then');
      }

      for (final (build, presses, runs) in [
        (menu, [LogicalKeyboardKey.enter], ['Delete']),
        (menu, [LogicalKeyboardKey.space], ['Delete']),
        (question, [LogicalKeyboardKey.enter], <String>[]),
        (alert, [LogicalKeyboardKey.escape], ['Cancel']),
      ]) {
        await show(t, build(), tablet: tablet);
        if (build == menu) {
          await t.sendKeyEvent(LogicalKeyboardKey.tab);
          await t.pump();
          await t.sendKeyEvent(LogicalKeyboardKey.enter);
          // As soon as the keyboard is on the first row.
          bool onRow() =>
              FocusManager.instance.primaryFocus?.context
                  ?.findAncestorWidgetOfExactType<GlassRow>() !=
              null;
          for (var time = 0; !onRow() && time < 100; time += 8) {
            await wait(t, 8);
          }
          expect(onRow(), isTrue);
        } else {
          await told('Ask');
        }
        for (final press in presses) {
          await key(press);
        }
        await t.pumpAndSettle();
        expect(ran, runs, reason: '$runs by $presses');
      }
      heard.dispose();
    });

    testWidgets('on $on a finger that came down too soon can go on to a row', (
      t,
    ) async {
      await show(t, menu(), tablet: tablet);
      final at = t.getCenter(find.byKey(button)),
          copy = await placeOf(t, 'Copy', at);
      await show(t, menu(), tablet: tablet);
      await tap(t, at, PointerDeviceKind.touch);
      await wait(t, 48);
      final finger = await t.startGesture(at, pointer: ++pointer);
      await wait(t, 300);
      for (var i = 1; i <= 10; i++) {
        await finger.moveTo(Offset.lerp(at, copy, i / 10)!);
        await t.pump(ms * 16);
      }
      await finger.up();
      await t.pumpAndSettle();
      expect(ran, ['Copy']);
      expect(find.text('Copy'), findsNothing);
    });
  }

  testWidgets("with a Mac's sizes an alert answers after a double tap's time", (
    t,
  ) async {
    Future<void> asked(int gap) async {
      ran.clear();
      await t.pumpWidget(const SizedBox());
      await t.pumpWidget(
        GlassApp(
          device: GlassDevice.desktop,
          home: Center(child: alert()),
        ),
      );
      await t.pump(const Duration(seconds: 1));
      final at = t.getCenter(find.byKey(button));
      await tap(t, at, PointerDeviceKind.mouse);
      await wait(t, gap);
    }

    await asked(1000);
    final there = t.getCenter(find.text('Delete'));
    for (final (gap, runs) in [
      (280, <String>[]),
      (324, ['Delete']),
    ]) {
      await asked(gap);
      await tap(t, there, PointerDeviceKind.mouse);
      await t.pumpAndSettle();
      expect(ran, runs, reason: '$gap ms');
    }
  });
}
