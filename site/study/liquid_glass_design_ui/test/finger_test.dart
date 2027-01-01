import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';
import 'package:stint_core/stint_core.dart';

import 'support/stint.dart';

/// What a finger does in Stint as in Apple's apps: hold, carry, pull a page back, and where a key's panel comes from.
void main() {
  setUpAll(loadFaces);
  const w = StintWords();
  const phone = Size(402, 874), pad = Size(834, 1194);

  Future<void> open(WidgetTester tester, String link, Size size) async {
    tester.view
      ..physicalSize = size
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final launch = StintLaunch.fromUri(Uri.parse('https://stint.example/?$link'));
    await tester.pumpWidget(stintPlain(launch, launch.createRepository()..latency = Duration.zero));
    for (var i = 0; i < 4; i++) {
      await tester.pump(const Duration(milliseconds: 400));
    }
  }

  Future<void> wait(WidgetTester tester, int ms) async {
    for (var i = 0; i < ms ~/ 50; i++) {
      await tester.pump(const Duration(milliseconds: 50));
    }
  }

  Future<void> close(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
  }

  testWidgets('the filters come as a sheet on a phone, out of their key on an iPad', (tester) async {
    for (final (size, panel) in [(phone, false), (pad, true)]) {
      await open(tester, 'page=tasks', size);
      expect(find.byType(GlassPopover).evaluate().isNotEmpty, panel);
      final key = tester.getRect(find.bySemanticsLabel(w.filters).hitTestable().first);
      await tester.tapAt(key.center);
      await wait(tester, 1000);
      // Only a sheet is changed on Apply.
      expect(find.bySemanticsLabel(w.apply).evaluate().isEmpty && find.text(w.apply).evaluate().isEmpty, panel);
      await close(tester);
    }
  });

  testWidgets("a tap beside a page's name takes what it scrolls to the top", (tester) async {
    for (final link in ['page=time', 'page=tasks', 'page=detail', 'page=project']) {
      await open(tester, link, phone);
      final list = tester
          .stateList<ScrollableState>(find.byType(Scrollable).hitTestable())
          .firstWhere((list) => list.axisDirection == AxisDirection.down && list.position.maxScrollExtent > 100)
          .position;
      list.jumpTo(100);
      await wait(tester, 400);
      await tester.tapAt(const Offset(160, 24));
      await wait(tester, 1200);
      expect(list.pixels, 0, reason: link);
      await close(tester);
    }
  }, variant: TargetPlatformVariant.only(TargetPlatform.iOS));

  testWidgets('a tap on the status bar leads to how a talk began', (tester) async {
    tester.view
      ..padding = const FakeViewPadding(top: 62, bottom: 34)
      ..viewPadding = const FakeViewPadding(top: 62, bottom: 34);
    await open(tester, 'page=project', phone);
    final talk = tester
        .stateList<ScrollableState>(find.byType(Scrollable).hitTestable())
        .firstWhere((list) => list.axisDirection == AxisDirection.down && list.position.maxScrollExtent > 100)
        .position;
    // At rest at its end.
    await wait(tester, 1000);
    expect(talk.pixels, talk.maxScrollExtent);
    tester.simulateStatusBarTap();
    await wait(tester, 1200);
    expect(talk.pixels, 0);
    await close(tester);
  }, variant: TargetPlatformVariant.only(TargetPlatform.iOS));

  testWidgets('a held task offers its menu, and is carried on to a stage', (tester) async {
    await open(tester, 'page=tasks', phone);
    const name = 'Hang the courtyard signs';
    final at = tester.getCenter(find.text(name).first);
    final finger = await tester.startGesture(at);
    await wait(tester, 1000);
    expect(find.text(w.delete), findsOneWidget);
    for (var i = 0; i < 6; i++) {
      await finger.moveBy(const Offset(0, -6));
      await tester.pump(const Duration(milliseconds: 16));
    }
    await wait(tester, 700);
    expect(find.text(w.delete), findsNothing);
    // The stages are places to let go of it now.
    await finger.moveTo(tester.getCenter(find.text('Done').first));
    await wait(tester, 200);
    await finger.up();
    await wait(tester, 1500);
    expect(find.text(name), findsNothing);
    await close(tester);
  });

  testWidgets('a task held in the list of an iPad offers its menu and stays shut, and on a Mac a right click does', (tester) async {
    for (final (size, kind) in [(pad, PointerDeviceKind.touch), (const Size(1440, 900), PointerDeviceKind.mouse)]) {
      await open(tester, 'page=tasks&layout=list', size);
      expect(find.byType(GlassContextMenu), findsWidgets);
      final row = tester.getCenter(find.text('Edit the walking route').first);
      final finger = await tester.startGesture(row, kind: kind, buttons: kind == PointerDeviceKind.mouse ? kSecondaryButton : kPrimaryButton);
      await wait(tester, 1000);
      await finger.up();
      await wait(tester, 700);
      expect(find.text(w.delete), findsOneWidget);
      expect(find.text(w.details), findsNothing, reason: 'the task stays shut');
      await tester.tapAt(Offset(size.width / 2, size.height - 6), kind: kind);
      await wait(tester, 1000);
      expect(find.text(w.delete), findsNothing);
      await close(tester);
    }
  });

  testWidgets('a held message offers its words', (tester) async {
    final copied = <String>[];
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
      if (call.method == 'Clipboard.setData') copied.add((call.arguments as Map)['text'] as String);
      return null;
    });
    addTearDown(() => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, null));
    await open(tester, 'page=chat', phone);
    final bubble = find.byType(GlassChatBubble).hitTestable().last;
    final said = tester.widget<GlassChatBubble>(bubble).text;
    final finger = await tester.startGesture(tester.getCenter(bubble));
    await wait(tester, 1000);
    await finger.up();
    await wait(tester, 500);
    await tester.tap(find.text('Copy').hitTestable());
    await wait(tester, 1000);
    expect(copied, [said]);
    await close(tester);
  });

  for (final size in [phone, pad]) {
    testWidgets('a chat goes back under a finger from its middle, ${size.width}', (tester) async {
      await open(tester, 'page=chats', size);
      await tester.tap(find.byType(GlassListRow).first);
      await wait(tester, 1000);
      expect(find.byType(GlassChatBubble), findsWidgets);
      final finger = await tester.startGesture(Offset(120, size.height / 3));
      for (var i = 0; i < 25; i++) {
        await finger.moveBy(const Offset(10, 0));
        await tester.pump(const Duration(milliseconds: 16));
      }
      await wait(tester, 400);
      await finger.up();
      await wait(tester, 1500);
      expect(find.byType(GlassChatBubble), findsNothing);
      await close(tester);
    });
  }
}
