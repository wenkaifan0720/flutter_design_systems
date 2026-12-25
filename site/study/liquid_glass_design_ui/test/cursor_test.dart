import 'dart:ui' show Tristate;

import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';
import 'package:stint_core/stint_core.dart';
import 'package:stint_liquid_glass_design/stint_liquid_glass_design.dart';

// On a desktop the pointer says what a click does: the hand over what answers one, the I-beam over what is typed in, the arrow over the rest.
void main() {
  final w = StintWords(StintLanguage.en);

  Future<TestGesture> open(WidgetTester tester, String query) async {
    tester.view.devicePixelRatio = 1;
    // As high as every page is, so that nothing waits under an edge.
    tester.view.physicalSize = const Size(1440, 1700);
    addTearDown(tester.view.reset);
    final launch = StintLaunch.fromUri(Uri.parse('https://stint.example/?$query'));
    final settings = StintSettings(launch);
    addTearDown(settings.dispose);
    await tester.pumpWidget(
      StintLiquidGlassDesign(
        key: UniqueKey(),
        launch: launch.sharing(settings),
        repository: StintRepository(clock: () => studyMorning),
      ),
    );
    await tester.pumpAndSettle();
    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await mouse.addPointer(location: const Offset(1, 1699));
    addTearDown(mouse.removePointer);
    return mouse;
  }

  MouseCursor? cursor() => RendererBinding.instance.mouseTracker.debugDeviceActiveCursor(1);

  // Every part a reader can name, with where it is on the screen.
  List<(SemanticsData, Rect)> parts(WidgetTester tester) {
    final found = <(SemanticsData, Rect)>[];
    void look(SemanticsNode node, Matrix4 to) {
      final at = node.transform == null ? to : to.multiplied(node.transform!);
      final data = node.getSemanticsData();
      if (!data.flagsCollection.isHidden) found.add((data, MatrixUtils.transformRect(at, node.rect)));
      node.visitChildren((child) {
        look(child, at);
        return true;
      });
    }

    look(tester.binding.renderViews.first.owner!.semanticsOwner!.rootSemanticsNode!, Matrix4.identity());
    return found;
  }

  String named(SemanticsData d, Rect box) => '${d.label} ${d.value} $box';

  var seen = 0, hands = 0, carets = 0;

  // Rests the mouse on each part of what is shown; what it says there and should not.
  Future<List<String>> wrong(WidgetTester tester, TestGesture mouse, String where, {Set<String> before = const {}}) async {
    seen = hands = carets = 0;
    final all = parts(tester), said = <String>[];
    bool tapped(SemanticsData d) => d.hasAction(SemanticsAction.tap);
    final screen = Offset.zero & tester.view.physicalSize;
    for (final (data, box) in all) {
      if (box.isEmpty || !screen.contains(box.center)) continue;
      if (before.contains(named(data, box))) continue;
      // What lies round an open part closes it, and is no button.
      if (box == screen) continue;
      final off = data.flagsCollection.isEnabled == Tristate.isFalse, words = data.label.isEmpty ? data.value : data.label;
      if (!tapped(data) && words.isEmpty) continue;
      // Words of several parts read as one: anything may lie in their middle.
      if (!tapped(data) && words.contains('\n')) continue;
      // A chart or a slider is read by its values; nothing opens there.
      if (!tapped(data) && data.hasAction(SemanticsAction.increase)) continue;
      // A number to type in, such as a time's hour, is a part to click that goes up and down; the field round it is of its kind.
      bool typed(SemanticsData d) => tapped(d) && d.hasAction(SemanticsAction.increase);
      final field = data.flagsCollection.isTextField || typed(data) || (!tapped(data) && all.any((other) => typed(other.$1) && box.contains(other.$2.center) && box.height < 40));
      // What it stands in, for words that are no part of their own.
      final within = all.any((other) => tapped(other.$1) && other.$2.contains(box.center) && other.$2.width < 1300);
      final wanted = field
          ? SystemMouseCursors.text
          : off
          ? SystemMouseCursors.basic
          : tapped(data) || within
          ? SystemMouseCursors.click
          : SystemMouseCursors.basic;
      await mouse.moveTo(box.center);
      await tester.pump();
      final is_ = cursor();
      seen++;
      if (const bool.fromEnvironment('LIST')) {
        debugPrint('CURSOR   ${box.left.round()},${box.top.round()} ${box.width.round()}x${box.height.round()} "${words.replaceAll('\n', ' / ')}" ${is_?.debugDescription}');
      }
      if (is_ == SystemMouseCursors.click) hands++;
      if (is_ == SystemMouseCursors.text) carets++;
      if (is_ != wanted) said.add('$where: "${words.replaceAll('\n', ' / ')}" ${box.center.dx.round()},${box.center.dy.round()} has ${is_?.debugDescription}, not ${wanted.kind}');
    }
    return said;
  }

  for (final page in const ['today', 'tasks', 'projects', 'project', 'detail', 'comments', 'time', 'report', 'settings']) {
    testWidgets('the pointer over every part of $page', (tester) async {
      final mouse = await open(tester, page == 'project' ? 'page=projects' : 'page=$page');
      if (page == 'project') {
        await tester.tap(find.text('Field guide').first);
        await tester.pumpAndSettle();
      }
      final said = await wrong(tester, mouse, page);
      for (final line in said) {
        debugPrint('CURSOR $line');
      }
      debugPrint('CURSOR $page: $seen parts, $hands with a hand, $carets with the I-beam');
      expect(said, isEmpty);
      expect(hands, greaterThan(9), reason: 'the walk of $page meets its rows and keys');
    }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));
  }

  // What opens over a page, by the click that opens it.
  final opens = <String, (String, Finder Function())>{
    'the menu More': ('page=today', () => find.bySemanticsLabel(w.more)),
    'the menu of a project': ('page=detail', () => find.byType(GlassMenuPicker<String>)),
    'Filters': ('page=tasks', () => find.bySemanticsLabel(RegExp('^${w.filters}'))),
    'Switch task': ('page=today', () => find.text(w.switchTask)),
    'Add entry': ('page=time', () => find.bySemanticsLabel(w.addEntry)),
    'the commands': ('page=today', () => find.bySemanticsLabel(w.commands)),
    'Sign out': ('page=settings', () => find.text(w.signOut)),
  };
  for (final MapEntry(key: what, value: (page, opener)) in opens.entries) {
    testWidgets('the pointer over every part of $what', (tester) async {
      final mouse = await open(tester, page);
      final before = {for (final (data, box) in parts(tester)) named(data, box)};
      final at = tester.getCenter(opener().first);
      await mouse.moveTo(at);
      await mouse.down(at);
      await mouse.up();
      await tester.pumpAndSettle();
      final said = await wrong(tester, mouse, what, before: before);
      for (final line in said) {
        debugPrint('CURSOR $line');
      }
      debugPrint('CURSOR $what: $seen parts, $hands with a hand, $carets with the I-beam');
      expect(seen, greaterThan(1));
      expect(said, isEmpty);
    }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));
  }

  testWidgets('a handle has the open hand, and the closed one while it is held, wherever the pointer goes', (tester) async {
    final mouse = await open(tester, 'page=today');
    final handle = find.descendant(of: find.byKey(const ValueKey('today-plan')), matching: find.byType(ReorderableDragStartListener)).first;
    final at = tester.getCenter(handle);
    await mouse.moveTo(at);
    await tester.pump();
    expect(cursor(), SystemMouseCursors.grab);
    await mouse.down(at);
    await mouse.up();
    await tester.pumpAndSettle();
    expect(find.text(w.todaysPlan), findsOneWidget, reason: 'a press on the handle opens nothing');
    await mouse.down(at);
    await tester.pump();
    await mouse.moveBy(const Offset(0, 4));
    await tester.pump();
    expect(cursor(), SystemMouseCursors.grabbing);
    await mouse.moveBy(const Offset(-120, 50));
    await tester.pump(const Duration(milliseconds: 100));
    expect(cursor(), SystemMouseCursors.grabbing);
    await mouse.up();
    await tester.pumpAndSettle();
    await mouse.moveBy(const Offset(0, -300));
    await tester.pump();
    expect(cursor(), isNot(SystemMouseCursors.grabbing));
    expect(find.text(w.todaysPlan), findsOneWidget);
  }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));
}
