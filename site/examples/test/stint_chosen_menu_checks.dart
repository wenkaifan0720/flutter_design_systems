// Several tasks are chosen: a right click on one of them, or a finger that stays on
// it, opens one menu for all of them, which says how many they are. On another task
// it is about that one alone and leaves them chosen.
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
    // What the menu of two calls marking them done: under a heading its name alone.
    String bothDone(StintWords w) =>
        look == 'liquid_glass' ? w.complete : w.toSeveral(w.complete, 2);

    testWidgets('$look: on a phone a chosen task is held for all of them', (
      tester,
    ) async {
      tester.view
        ..physicalSize = const Size(402, 874)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final app = await tester.runAsync(
        () => studies.openStudy(look, const StintLaunch(place: Place.tasks)),
      );
      await tester.pumpWidget(app!);
      await _rest(tester);
      final host = tester
          .widget<StudioScope>(find.byType(StudioScope).first)
          .host
          .currentState!;
      final c = host.c, w = host.w;
      // Two that one sees, from top to bottom.
      final [one, two, ...] = [
        for (final task in c.data.tasks)
          if (_saying(w.text(task.title)).evaluate().isNotEmpty) task,
      ];
      c.pickOnly({one.id, two.id});
      await _rest(tester);
      await tester.longPress(_saying(w.text(two.title)).first);
      await _rest(tester);
      expect(c.selected, {one.id, two.id}, reason: 'held, not pressed');
      if (look == 'liquid_glass') {
        expect(_saying(w.selected(2)), findsWidgets);
      }
      await tester.tap(_saying(bothDone(w)).last);
      await _rest(tester);
      expect(
        [
          for (final task in c.data.tasks)
            if (task.id == one.id || task.id == two.id) task.done,
        ],
        [true, true],
      );
      expect(c.selecting, isFalse);

      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(const Duration(seconds: 6));
    });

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

      Future<void> done([String? name]) async {
        await tester.tap(
          _saying(name ?? w.complete).last,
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
      await done(bothDone(w));
      expect([one, two, four].map(isDone), [true, true, false]);
      expect(c.selecting, isFalse);

      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(const Duration(seconds: 6));
    });
  }
}
