import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';
import 'package:stint_core/stint_core.dart';
import 'package:stint_liquid_glass_design/stint_liquid_glass_design.dart';

import '../../../../packages/liquid_glass_design_ui/test/roboto.dart';

// On a desktop: the order in which Tab goes through a page, one ring at a time, and a ring that covers no word.
void main() {
  final mac = TargetPlatformVariant.only(TargetPlatform.macOS), w = StintWords(StintLanguage.en);

  Future<void> open(WidgetTester t, String query) async {
    t.view
      ..physicalSize = const Size(1440, 900)
      ..devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await t.runAsync(() => loadRoboto('Roboto'));
    final launch = StintLaunch.fromUri(Uri.parse('https://stint.example/?page=$query'));
    final settings = StintSettings(launch);
    addTearDown(settings.dispose);
    await t.pumpWidget(
      StintLiquidGlassDesign(
        launch: launch.sharing(settings),
        repository: StintRepository(clock: () => studyMorning),
      ),
    );
    await t.pumpAndSettle();
  }

  // The rings that show.
  List<Rect> rings(WidgetTester t) => [
    for (final e in find.byWidgetPredicate((x) => x is GlassFocusRing && x.shown).evaluate())
      MatrixUtils.transformRect((e.renderObject! as RenderBox).getTransformTo(null), Offset.zero & (e.renderObject! as RenderBox).size),
  ];

  for (final query in ['today', 'project']) {
    testWidgets('Tab goes down one column, then the next: $query', (t) async {
      await open(t, query);
      final right = <bool>[];
      final seen = <FocusNode>{};
      for (var i = 0; i < 80; i++) {
        await t.sendKeyEvent(LogicalKeyboardKey.tab);
        await t.pumpAndSettle();
        final node = FocusManager.instance.primaryFocus!;
        if (!seen.add(node)) break;
        // The columns lie under the bar, and the second starts here.
        final at = node.rect;
        if (at.left > 232 && at.top > 70) right.add(at.left > 990);
      }
      expect(right.where((r) => r), isNotEmpty);
      expect(right.where((r) => !r), isNotEmpty);
      expect(right, [...right.where((r) => !r), ...right.where((r) => r)]);
    }, variant: mac);
  }

  testWidgets("a row gives the ring up to its circle", (t) async {
    await open(t, 'tasks');
    final row = find.byKey(const ValueKey('mac-task-1'));
    final any = row.evaluate().isEmpty ? find.byWidgetPredicate((x) => '${x.key}'.contains('mac-task-')).first : row;
    var onRow = false, onCircle = false;
    for (var i = 0; i < 40 && !onCircle; i++) {
      await t.sendKeyEvent(LogicalKeyboardKey.tab);
      await t.pumpAndSettle();
      final at = t.getRect(any), here = FocusManager.instance.primaryFocus!.rect;
      if (!at.contains(here.center)) continue;
      if (here.width > 200) {
        onRow = true;
        expect(rings(t), hasLength(1));
      } else {
        onCircle = true;
        expect(rings(t), isEmpty);
      }
    }
    expect((onRow, onCircle), (true, true));
  }, variant: mac);

  testWidgets('the rows of the table are one stop for Tab, and the arrows go through them', (t) async {
    await open(t, 'tasks');
    final rows = find.byWidgetPredicate((x) => x is Semantics && '${x.key}'.contains('mac-task-'), skipOffstage: false), count = rows.evaluate().length;
    Future<void> press(LogicalKeyboardKey key, {bool back = false}) async {
      if (back) await t.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
      await t.sendKeyEvent(key);
      if (back) await t.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
      await t.pumpAndSettle();
    }

    // The row whose ring shows, the whole of it in sight; none when the keyboard is elsewhere.
    int? row() {
      for (var i = 0; i < count; i++) {
        final it = rows.at(i);
        if (find.descendant(of: it, matching: find.byWidgetPredicate((x) => x is GlassFocusRing && x.shown, skipOffstage: false), skipOffstage: false).evaluate().isEmpty) continue;
        final at = t.getRect(it);
        expect(at.top, greaterThan(90));
        expect(at.bottom, lessThanOrEqualTo(900));
        return i;
      }
      return null;
    }

    bool inside() => FocusManager.instance.primaryFocus!.context!.findAncestorWidgetOfExactType<ListView>() != null;
    Future<void> tabIn() async {
      for (var i = 0; i < 40 && row() == null; i++) {
        await press(LogicalKeyboardKey.tab);
      }
    }

    await tabIn();
    expect(row(), 0);
    await press(LogicalKeyboardKey.arrowUp);
    expect(row(), 0);
    for (var i = 1; i < count; i++) {
      await press(LogicalKeyboardKey.arrowDown);
      expect(row(), i);
    }
    await press(LogicalKeyboardKey.arrowDown);
    expect(row(), count - 1);
    await press(LogicalKeyboardKey.home);
    expect(row(), 0);
    await press(LogicalKeyboardKey.end);
    expect(row(), count - 1);
    await press(LogicalKeyboardKey.arrowUp);
    expect(row(), count - 2);

    // Its circle, then out of the table; back in at the row it left.
    await press(LogicalKeyboardKey.tab);
    expect((row(), inside()), (null, true));
    await press(LogicalKeyboardKey.tab);
    expect(inside(), isFalse);
    await press(LogicalKeyboardKey.tab, back: true);
    expect((row(), inside()), (null, true));
    await press(LogicalKeyboardKey.tab, back: true);
    expect(row(), count - 2);
    await press(LogicalKeyboardKey.tab, back: true);
    expect(inside(), isFalse);

    // Enter opens the task; back in the table, its row is still the stop.
    await press(LogicalKeyboardKey.tab);
    await press(LogicalKeyboardKey.enter);
    expect(find.text(w.taskDetail), findsWidgets);
    await t.tap(find.bySemanticsLabel(w.back));
    await t.pumpAndSettle();
    await tabIn();
    expect(row(), count - 2);
  }, variant: mac);

  testWidgets("the ring of a table's heading lies clear of its words", (t) async {
    await open(t, 'tasks');
    final heading = find.text(taskHeading(w, 'project')).first;
    for (var i = 0; i < 40; i++) {
      await t.sendKeyEvent(LogicalKeyboardKey.tab);
      await t.pumpAndSettle();
      if (rings(t) case [final ring] when ring.contains(t.getCenter(heading))) {
        final shown = t.widget<GlassFocusRing>(find.byWidgetPredicate((x) => x is GlassFocusRing && x.shown));
        // Round the edge, which the words may touch, and not within it.
        expect(shown.inside, isFalse);
        return;
      }
    }
    fail('Tab reached no heading');
  }, variant: mac);

  testWidgets('the tiles of the week are on one line and as high as each other', (t) async {
    await open(t, 'today');
    expect(t.getSize(find.text('15h 45m')).height, lessThan(30));
    final plates = [
      for (final words in [w.openTasks, w.hoursThisWeek]) t.getRect(find.ancestor(of: find.text(words), matching: find.byType(DecoratedBox)).first),
    ];
    expect(plates.first.height, plates.last.height);
  }, variant: mac);
}
