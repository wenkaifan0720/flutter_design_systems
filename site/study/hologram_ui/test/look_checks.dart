import 'package:flutter_test/flutter_test.dart';
import 'package:hologram_ui/hologram_ui.dart';
import 'package:stint_hologram/stint_hologram.dart';
import 'package:stint_core/stint_core.dart';

import '../../stint_core/test/support/ends.dart';
import '../../stint_core/test/support/screen.dart';

// What is Hologram's own on the pages: a pane's outline is what is planned, and
// the light in it rises as far as the work on it goes.
void main() {
  const w = StintWords();
  final studio = StudioTester(
    (launch, repository) =>
        StintHologram(launch: launch, repository: repository),
    loadFonts: hologramLoadFonts,
  );

  /// How far the light has risen in the pane [words] stand on, from 0 to 1 and
  /// past it, and its tone.
  (double, HologramTone?) light(WidgetTester tester, Finder words) {
    Finder named(String name) =>
        find.byWidgetPredicate((widget) => '${widget.runtimeType}' == name);
    final pane = find.ancestor(of: words, matching: named('_Pane')).first;
    final dynamic found = tester.widget(
      find.descendant(of: pane, matching: named('_Light')).first,
    );
    return (found.done as double, found.tone as HologramTone?);
  }

  checkEnds(studio, design: 'hologram_ui');
  checkFacesAtEnds(studio);
  checkBoard(studio);
  checkNewProject(studio);
  checkOpenRow(studio);
  checkOneSize(studio);
  checkPicks(studio);
  checkPanels(studio);

  testWidgets("a row's words stand on the page's edges in every density", (
    tester,
  ) async {
    final ends = <(double, double)>{};
    for (final density in ['comfortable', 'compact']) {
      await studio.open(tester, 'page=chats&density=$density', width: 1024);
      ends.add((
        tester.getRect(drawn('Noor Haddad').last).left,
        tester.getRect(drawn('Thu 17:45').last).right,
      ));
    }
    expect(ends, hasLength(1));
  });

  testWidgets('a task fills with light as its work is done', (tester) async {
    await studio.open(tester, 'page=tasks', width: 1440);
    expect(light(tester, drawn('Send the materials list').first).$1, 0);
    final (half, tone) = light(tester, drawn('Edit the walking route').first);
    expect(half, inExclusiveRange(0, 1));
    expect(tone, isNull);
    expect(light(tester, drawn('Print attendance sheets').first).$1, 1);
  });

  testWidgets(
    'on the head-up display the work is a line, in two past the plan',
    (tester) async {
      Finder named(String name) =>
          find.byWidgetPredicate((widget) => '${widget.runtimeType}' == name);
      Finder strokes(Finder words) => find.descendant(
        of: find.descendant(
          of: find.ancestor(of: words, matching: named('_Pane')).first,
          matching: named('_Course'),
        ),
        matching: find.byType(ColoredBox),
      );
      await studio.open(tester, 'page=tasks&preset=head_up', width: 1440);
      expect(named('_Light'), findsNothing);
      final [plan, work] = [
        for (final line in strokes(drawn('Edit the walking route')).evaluate())
          line.size!,
      ];
      expect(
        tester.getRect(drawn('Edit the walking route').first).left,
        tester
            .getRect(
              find
                  .ancestor(
                    of: drawn('Edit the walking route').first,
                    matching: named('_Pane'),
                  )
                  .first,
            )
            .left,
      );
      expect(plan.height, lessThan(work.height));
      expect(work.width, inExclusiveRange(0, plan.width));

      await studio.open(tester, 'page=today&preset=head_up', width: 1440);
      final [all, planned, over] = [
        for (final line in strokes(drawn(w.switchTask)).evaluate())
          tester.getRect(find.byElementPredicate((e) => e == line)),
      ];
      expect(planned.left, all.left);
      expect(over.left, greaterThan(planned.right));
      expect(over.right, moreOrLessEquals(all.right));
      expect(over.height, greaterThan(planned.height));
    },
  );

  testWidgets("the names in a tray have no brackets in the tray's own", (
    tester,
  ) async {
    Iterable<HologramSurface> names() => tester
        .widgetList<HologramSurface>(
          find.descendant(
            of: find.byWidgetPredicate((w) => '${w.runtimeType}' == '_Tabs'),
            matching: find.byType(HologramSurface),
          ),
        )
        .where((surface) => surface.kind == HologramSurfaceKind.segment);
    await studio.open(tester, 'page=chat&id=tally&preset=head_up');
    expect(names(), hasLength(2));
    for (final name in names()) {
      expect(name.light?.outline, 1);
      expect(name.light?.edge, 0);
    }
    // Where the tray's frame is whole the names have the look's own light.
    await studio.open(tester, 'page=chat&id=tally');
    expect(names(), hasLength(2));
    expect(names().map((name) => name.light), everyElement(isNull));
  });

  testWidgets('of an agent at work the pictures it has done are lit', (
    tester,
  ) async {
    await studio.open(tester, 'page=today', width: 1440, height: 2400);
    final (done, _) = light(tester, drawn('Describe the pictures').last);
    expect(done * 36, moreOrLessEquals((done * 36).roundToDouble()));
    expect(done, inExclusiveRange(.5, 1));
  });

  testWidgets("the light leaves Maya's timer when it is stopped", (
    tester,
  ) async {
    await studio.open(tester, 'page=today', width: 1440);
    // The estimate is past: it is full.
    expect(light(tester, drawn(w.switchTask).first).$1, greaterThan(1));
    await press(tester, w.stopTimer);
    expect(light(tester, drawn(w.switchTask).first).$1, 0);
  });

  testWidgets("a project's pane is its budget", (tester) async {
    await studio.open(tester, 'page=projects', width: 1440);
    final (guide, calm) = light(tester, drawn('Riverside Nature Trust').first);
    expect(guide, moreOrLessEquals(478 / 680, epsilon: .01));
    expect(calm, isNull);
    final (over, danger) = light(tester, drawn('Fieldwork Studio').first);
    expect(over, greaterThan(1));
    expect(danger, HologramTone.danger);
  });
}
