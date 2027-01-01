// Several tasks are chosen: a right click on one of them opens one menu for all
// of them, and one on another task is about that one alone and leaves them chosen.
import 'package:design_system_examples/generated/studies.dart' as studies;
import 'package:flutter/gestures.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stint_core/stint_core.dart';
import 'package:stint_core/studio.dart';

import 'looks.dart';

Future<void> _rest(WidgetTester tester) async {
  for (var i = 0; i < 4; i++) {
    await tester.pump(const Duration(milliseconds: 400));
  }
}

/// What says [words] on the page, in capitals too.
Finder _saying(String words) => find.byWidgetPredicate(
  (w) =>
      w is RichText &&
      w.text.toPlainText().trim().toLowerCase() == words.toLowerCase(),
);

void main() {
  for (final look in looks) {
    testWidgets('$look: a right click on a chosen task is about all of them', (
      tester,
    ) async {
      tester.view
        ..physicalSize = const Size(1440, 900)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final app = await tester.runAsync(
        () => studies.openStudy(
          look,
          const StintLaunch(place: Place.tasks, arrangement: Arrangement.list),
        ),
      );
      await tester.pumpWidget(app!);
      await _rest(tester);
      final host = tester
          .widget<StudioScope>(find.byType(StudioScope).first)
          .host
          .currentState!;
      final c = host.c, w = host.w;
      final [one, two, three, four, ...] = c.visible;
      Future<void> rightClick(Task task) async {
        await tester.tap(
          _saying(w.text(task.title)).first,
          buttons: kSecondaryMouseButton,
          kind: PointerDeviceKind.mouse,
        );
        await _rest(tester);
      }

      Future<void> done() async {
        await tester.tap(
          _saying(w.complete).last,
          kind: PointerDeviceKind.mouse,
        );
        await _rest(tester);
      }

      bool isDone(Task task) =>
          c.data.tasks.firstWhere((t) => t.id == task.id).done;

      c.pickOnly({one.id, two.id});
      await _rest(tester);

      // On another one: that one alone.
      final before = _saying(w.complete).evaluate().length;
      await rightClick(three);
      expect(
        _saying(w.complete).evaluate().length,
        greaterThan(before),
        reason: 'a menu on a task that is not chosen',
      );
      expect(_saying(w.selectSeveral), findsNothing);
      await done();
      expect([one, two, three].map(isDone), [false, false, true]);
      expect(c.selecting, isTrue);
      expect(c.selected, {one.id, two.id});

      // On one of them: both.
      await rightClick(two);
      expect(
        _saying(w.complete).evaluate().length,
        greaterThan(before),
        reason: 'a menu on a chosen task',
      );
      await done();
      expect([one, two, four].map(isDone), [true, true, false]);
      expect(c.selecting, isFalse);

      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(const Duration(seconds: 6));
    });
  }
}
