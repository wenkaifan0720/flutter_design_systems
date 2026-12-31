import 'package:clay_ui/clay_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stint_clay/stint_clay.dart';
import 'package:stint_core/stint_core.dart';

import '../../stint_core/test/support/ends.dart';
import '../../stint_core/test/support/screen.dart';

// What is Clay's own on the pages: what is still to do stands up, what is done
// is pressed flat, and the styles it can wear.
void main() {
  const w = StintWords();
  final studio = StudioTester(
    (launch, repository) => StintClay(launch: launch, repository: repository),
    loadFonts: clayLoadFonts,
  );

  /// How far the piece of clay under [words] stands up; below nothing it is
  /// pressed in.
  double standing(WidgetTester tester, String words) => tester
      .widget<AnimatedClaySurface>(
        find
            .ancestor(
              of: drawn(words).first,
              matching: find.byType(AnimatedClaySurface),
            )
            .first,
      )
      .decoration
      .elevation;

  checkEnds(studio, design: 'clay_ui');
  checkFacesAtEnds(studio);
  checkBoard(studio);
  checkNewProject(studio);
  checkOpenRow(studio);
  checkOneSize(studio);
  checkPicks(studio);

  testWidgets('a task of the plan is pressed flat when it is done, and comes '
      'up again', (tester) async {
    for (final width in [402.0, 1440.0]) {
      final kept = await studio.open(
        tester,
        'page=today',
        width: width,
        height: 3000,
      );
      final task = kept.snapshot.tasks.firstWhere(
        (task) => task.due == studyToday && !task.done,
      );
      final title = w.text(task.title);
      double stands() => tester
          .widget<AnimatedClaySurface>(
            find
                .descendant(
                  of: find.byKey(ValueKey('plan-${task.id}')),
                  matching: find.byType(AnimatedClaySurface),
                )
                .first,
          )
          .decoration
          .elevation;
      expect(stands(), greaterThan(0), reason: '$title at $width');
      await tester.tap(find.byKey(ValueKey('plan-${task.id}')));
      await settle(tester);
      expect(stands(), lessThan(0), reason: '$title at $width, done');
      await tester.tap(find.byKey(ValueKey('plan-${task.id}')));
      await settle(tester);
      expect(stands(), greaterThan(0), reason: '$title at $width, again');
    }
  });

  testWidgets(
    'the timer stands while it runs and lies flat when it is stopped',
    (tester) async {
      await studio.open(tester, 'page=today', width: 1440);
      expect(standing(tester, w.runningTimer), greaterThan(0));
      await press(tester, w.stopTimer);
      expect(standing(tester, w.stoppedTimer), lessThan(0));
      await press(tester, w.startTimer);
      expect(standing(tester, w.runningTimer), greaterThan(0));
    },
  );

  testWidgets('on the board only what is done lies flat', (tester) async {
    final kept = await studio.open(tester, 'page=tasks', width: 1440);
    final tasks = kept.snapshot.tasks;
    var flat = 0, up = 0;
    for (final task in tasks) {
      final title = w.text(task.title);
      if (drawn(title).evaluate().isEmpty) continue;
      if (task.done) {
        expect(standing(tester, title), lessThan(0), reason: title);
        flat++;
      } else {
        expect(standing(tester, title), greaterThan(0), reason: title);
        up++;
      }
    }
    expect(flat, greaterThan(3));
    expect(up, greaterThan(8));
  });
}
