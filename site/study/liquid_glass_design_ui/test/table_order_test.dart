import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';
import 'package:stint_core/stint_core.dart';
import 'package:stint_liquid_glass_design/stint_liquid_glass_design.dart';

import '../../../../packages/liquid_glass_design_ui/test/roboto.dart';

// The headings of the Tasks table: from the start one says what the rows are sorted by, in its arrow and to a screen reader, and every press
// changes the rows.
void main() {
  final mac = TargetPlatformVariant.only(TargetPlatform.macOS), pad = TargetPlatformVariant.only(TargetPlatform.iOS);
  final w = StintWords(StintLanguage.en);

  Future<void> open(WidgetTester t, String query, {Size size = const Size(1440, 900)}) async {
    t.view
      ..physicalSize = size
      ..devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await t.runAsync(() => loadRoboto('Roboto'));
    final launch = StintLaunch.fromUri(Uri.parse('https://stint.example/?$query'));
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

  // What a screen reader hears of each heading's order.
  Map<String, String> orders(WidgetTester t) => {
    for (final id in taskColumnIds)
      if (t.getSemantics(find.text(taskHeading(w, id)).first).value case final value when value.isNotEmpty) id: value,
  };

  // The tasks from the top down.
  List<String> rows(WidgetTester t) => [for (final e in find.byWidgetPredicate((x) => '${x.key}'.contains('mac-task-')).evaluate()) '${e.widget.key}'];

  Future<void> press(WidgetTester t, String id) async {
    await t.tap(find.text(taskHeading(w, id)).first);
    await t.pumpAndSettle();
  }

  testWidgets('every press on a heading changes the rows, and it says how', (t) async {
    final reader = t.ensureSemantics();
    await open(t, 'page=tasks');
    expect(orders(t), {'due': 'sorted ascending'});
    var before = rows(t);
    for (final (id, says) in [
      ('due', {'due': 'sorted descending'}),
      ('due', {'due': 'sorted ascending'}),
      ('due', {'due': 'sorted descending'}),
      ('title', {'title': 'sorted ascending'}),
      ('title', {'title': 'sorted descending'}),
      ('title', {'due': 'sorted ascending'}),
    ]) {
      await press(t, id);
      expect(orders(t), says);
      expect(rows(t), isNot(before), reason: '$says');
      before = rows(t);
    }
    final heading = t.getSemantics(find.text(w.due).first).flagsCollection;
    expect((heading.isHeader, heading.isButton), (true, true));
    reader.dispose();
  }, variant: mac);

  testWidgets('done tasks go back from the latest', (t) async {
    final reader = t.ensureSemantics();
    await open(t, 'page=tasks&status=done');
    expect(orders(t), {'due': 'sorted descending'});
    var before = rows(t);
    for (final says in ['sorted ascending', 'sorted descending', 'sorted ascending']) {
      await press(t, 'due');
      expect(orders(t), {'due': says});
      expect(rows(t), isNot(before));
      before = rows(t);
    }
    reader.dispose();
  }, variant: mac);

  testWidgets("an iPad's table says it too", (t) async {
    await open(t, 'page=tasks&layout=table', size: const Size(1366, 1024));
    GlassTable table() => t.widget(find.byType(GlassTable));
    expect((table().sortColumnIndex, table().sortAscending), (3, true));
    await press(t, 'due');
    expect((table().sortColumnIndex, table().sortAscending), (3, false));
  }, variant: pad);
}
