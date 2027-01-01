import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoIcons;
import 'package:flutter/gestures.dart' show PointerDeviceKind, kPrimaryButton, kSecondaryMouseButton;
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';
import 'package:stint_core/stint_core.dart';

import 'support/stint.dart';

/// Several tasks picked along the circles at the rows' start, as in Mail on an iPhone and an iPad.
void main() {
  setUpAll(loadFaces);
  const w = StintWords();
  const phone = Size(402, 874), pad = Size(834, 1194);

  Future<void> wait(WidgetTester tester, int ms) async {
    for (var i = 0; i < ms ~/ 50; i++) {
      await tester.pump(const Duration(milliseconds: 50));
    }
  }

  Future<void> open(WidgetTester tester, String link, Size size) async {
    tester.view
      ..physicalSize = size
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final launch = StintLaunch.fromUri(Uri.parse('https://stint.example/?$link'));
    await tester.pumpWidget(stintPlain(launch, launch.createRepository()..latency = Duration.zero));
    await wait(tester, 1600);
  }

  Future<void> close(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
  }

  // The rows in sight from the top: their words, and where they are.
  List<(String, Rect)> rows(WidgetTester tester) => [
    for (final row in find.byType(GlassListRow).hitTestable().evaluate())
      if ((row.widget as GlassListRow).title case Text(:final data?)) (data, tester.getRect(find.byElementPredicate((e) => e == row))),
  ]..sort((a, b) => a.$2.top.compareTo(b.$2.top));

  Future<void> begin(WidgetTester tester, String name) async {
    final finger = await tester.startGesture(tester.getCenter(find.text(name).first));
    await wait(tester, 1000);
    await finger.up();
    await wait(tester, 400);
    await tester.tap(find.text(w.selectSeveral));
    await wait(tester, 1200);
  }

  for (final (device, link, size) in [('a phone', 'page=tasks', phone), ('an iPad', 'page=tasks&layout=list', pad)]) {
    testWidgets('on $device a finger along the circles picks the tasks it comes to, and back again lets them go', (tester) async {
      await open(tester, link, size);
      final before = rows(tester);
      final first = before.first.$1, words = tester.getTopLeft(find.text(first).first).dx;
      await begin(tester, first);
      expect(find.text(w.selected(1)), findsOneWidget);
      expect(tester.getTopLeft(find.text(first).first).dx, isNot(words), reason: 'the words make room for the circle');

      final now = rows(tester);
      final x = now.first.$2.left + 24;
      final finger = await tester.startGesture(Offset(x, now[1].$2.center.dy));
      for (var y = now[1].$2.center.dy; y < now[3].$2.center.dy; y += 8) {
        await finger.moveTo(Offset(x, y));
        await tester.pump(const Duration(milliseconds: 16));
      }
      await finger.moveTo(Offset(x, now[3].$2.center.dy));
      await wait(tester, 100);
      expect(find.text(w.selected(4)), findsOneWidget);
      await finger.moveTo(Offset(x, now[2].$2.center.dy));
      await wait(tester, 100);
      expect(find.text(w.selected(3)), findsOneWidget);
      await finger.up();
      await wait(tester, 400);

      // A tap on its words turns a row over; nothing opens.
      await tester.tap(find.text(first).first);
      await wait(tester, 400);
      expect(find.text(w.selected(2)), findsOneWidget);

      await tester.tap(find.bySemanticsLabel(w.stopSelecting).first);
      await wait(tester, 1200);
      expect(find.text(w.selected(2)), findsNothing);
      expect(tester.getTopLeft(find.text(first).first).dx, words);
      await close(tester);
    });

    testWidgets('on $device two fingers drawn over the rows begin it', (tester) async {
      await open(tester, link, size);
      final at = rows(tester);
      final x = at.first.$2.center.dx;
      final one = await tester.startGesture(Offset(x - 40, at[0].$2.center.dy), pointer: 7);
      final two = await tester.startGesture(Offset(x + 40, at[0].$2.center.dy), pointer: 8);
      await tester.pump(const Duration(milliseconds: 16));
      for (var y = at[0].$2.center.dy; y < at[2].$2.center.dy; y += 8) {
        await one.moveTo(Offset(x - 40, y));
        await two.moveTo(Offset(x + 40, y));
        await tester.pump(const Duration(milliseconds: 16));
      }
      await wait(tester, 200);
      await one.up();
      await two.up();
      await wait(tester, 800);
      expect(find.bySemanticsLabel(w.stopSelecting), findsWidgets);
      expect(find.text(w.selected(0)), findsNothing);
      await close(tester);
    });
  }

  testWidgets('on an iPad a tap opens a task beside the list as before, and on a phone over it', (tester) async {
    for (final (link, size) in [('page=tasks', phone), ('page=tasks&layout=list', const Size(1194, 834))]) {
      await open(tester, link, size);
      await tester.tap(find.text(rows(tester).first.$1).first);
      await wait(tester, 1200);
      expect(find.bySemanticsLabel(w.stopSelecting), findsNothing);
      expect(find.text(w.selected(1)), findsNothing);
      expect(find.text(w.details).evaluate().isNotEmpty || find.bySemanticsLabel(w.details).evaluate().isNotEmpty, isTrue);
      await close(tester);
    }
  });

  testWidgets("on a Mac a chosen row's sign is white on the accent, and grey as the row is while another app is in use", (tester) async {
    addTearDown(() => tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed));
    await open(tester, 'page=tasks&layout=list', const Size(1440, 900));
    final name = rows(tester).first.$1;
    await tester.tap(find.text(name).first, kind: PointerDeviceKind.mouse);
    await wait(tester, 1200);
    // On the row, not in it.
    Color sign() {
      final row = tester.getRect(find.byWidgetPredicate((w) => w is GlassListRow && w.selected));
      return IconTheme.of(
        find.byIcon(CupertinoIcons.ellipsis).evaluate().firstWhere((e) => row.contains(tester.getCenter(find.byElementPredicate((it) => it == e)))),
      ).color!;
    }

    const white = Color(0xFFFFFFFF);
    expect(sign(), white);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    await wait(tester, 400);
    expect(sign(), isNot(white));
    await close(tester);
  }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));

  testWidgets('on a Mac Shift or Command and a click mark several tasks, without circles, until Escape or a click alone', (tester) async {
    await open(tester, 'page=tasks&layout=list', const Size(1440, 900));
    final names = [for (final (name, _) in rows(tester)) name], left = tester.getTopLeft(find.text(names[0]).first).dx;
    Future<void> click(String name, {LogicalKeyboardKey? held, int buttons = kPrimaryButton}) async {
      if (held != null) await tester.sendKeyDownEvent(held);
      await tester.tap(find.text(name).first, kind: PointerDeviceKind.mouse, buttons: buttons);
      if (held != null) await tester.sendKeyUpEvent(held);
      await wait(tester, 1200);
    }

    List<int> marked() {
      expect(find.bySemanticsLabel(w.stopSelecting), findsNothing);
      expect(tester.getTopLeft(find.text(names[0]).first).dx, left, reason: 'no room for a circle');
      return [
        for (final row in tester.widgetList<GlassListRow>(find.byType(GlassListRow)))
          if (row.selected) names.indexOf((row.title as Text).data!),
      ];
    }

    await click(names[0]);
    expect(marked(), [0]);
    final task = find.text(w.stage).hitTestable();
    expect(task, findsOneWidget);
    await click(names[2], held: LogicalKeyboardKey.shiftLeft);
    expect(marked(), [0, 1, 2]);
    // The page beside them says how many, in the place of the one that is open.
    expect(find.text(w.tasksSelected(3)), findsOneWidget);
    expect(task, findsNothing);
    await click(names[4], held: LogicalKeyboardKey.metaLeft);
    expect(marked(), [0, 1, 2, 4]);
    await click(names[1], held: LogicalKeyboardKey.metaLeft);
    expect(marked(), [0, 2, 4]);

    // Their menu is about all of them and says so.
    await click(names[2], buttons: kSecondaryMouseButton);
    expect(find.text(w.selected(3)), findsOneWidget);
    expect(find.text(w.selectSeveral), findsNothing);
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await wait(tester, 800);
    expect(marked(), [0, 2, 4]);

    // Another one's is about that one, and leaves them marked.
    await click(names[3], buttons: kSecondaryMouseButton);
    expect(find.text(w.selected(3)), findsNothing);
    expect(find.text(w.selectSeveral), findsNothing);
    await tester.tap(find.text(w.complete).last);
    await wait(tester, 1200);
    expect(marked(), [0, 2, 4]);
    expect(find.text(names[3]), findsNothing);

    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await wait(tester, 800);
    expect(marked(), [0], reason: 'the one that is open');
    expect(find.text(w.tasksSelected(3)), findsNothing);
    expect(task, findsOneWidget);
    await click(names[4], held: LogicalKeyboardKey.shiftLeft);
    expect(marked(), [0, 1, 2, 4]);
    await click(names[1]);
    expect(marked(), [1]);

    // For somebody without these keys: with circles, by the menu.
    await click(names[1], buttons: kSecondaryMouseButton);
    await tester.tap(find.text(w.selectSeveral));
    await wait(tester, 1200);
    expect(find.text(w.selected(1)), findsOneWidget);
    expect(tester.getTopLeft(find.text(names[0]).first).dx, isNot(left));
    await click(names[2]);
    expect(find.text(w.selected(2)), findsOneWidget);
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await wait(tester, 1200);
    expect(marked(), [1]);
    await close(tester);
  }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));
}
