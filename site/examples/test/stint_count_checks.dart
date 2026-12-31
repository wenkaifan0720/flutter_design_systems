// An agent that describes pictures has one more every other second. What says how many
// hears of it, wherever that stands, and the page round it is not built again.

import 'package:design_system_examples/generated/studies.dart' as studies;
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stint_core/stint_core.dart';
import 'package:stint_core/studio.dart';

import 'looks.dart';

const _task = 'ST-141', _w = StintWords();

/// Which of [counts] the page says, "28 of 36" or in a sentence.
Set<int> _said(WidgetTester tester, List<int> counts) => {
  for (final words in tester.allWidgets.whereType<RichText>())
    for (final count in counts)
      if (words.text.toPlainText() case final text
          when text.contains(_w.countOf(count, 36)) ||
              text.contains(_w.pictureOf(count, 36)))
        count,
};

void main() {
  const phone = Size(402, 3000), window = Size(1400, 2400);
  void stays(StudioHost host) {}
  final places = <(String, Size, StintLaunch, void Function(StudioHost))>[
    ('Today', phone, const StintLaunch(), stays),
    ('Today on a wide window', window, const StintLaunch(), stays),
    ('the board', window, const StintLaunch(place: Place.tasks), stays),
    (
      'the list',
      window,
      const StintLaunch(place: Place.tasks, arrangement: Arrangement.list),
      stays,
    ),
    (
      'the task',
      phone,
      const StintLaunch(place: Place.tasks),
      (host) => host.open(host.c.data.tasks.firstWhere((t) => t.id == _task)),
    ),
    (
      "its project's tasks",
      phone,
      const StintLaunch(place: Place.projects),
      (host) {
        host.roomViews['guide'] = RoomView.tasks;
        host.openRoom('guide');
      },
    ),
  ];
  for (final look in looks) {
    for (final (name, size, launch, opens) in places) {
      testWidgets('$look, $name: one more picture is said, and the page is not '
          'built again', (tester) async {
        tester.view
          ..physicalSize = size
          ..devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        final app = await tester.runAsync(
          () => studies.openStudy(look, launch),
        );
        await tester.pumpWidget(app!);
        for (var i = 0; i < 10; i++) {
          await tester.pump(const Duration(milliseconds: 100));
        }
        final scope = tester.widget<StudioScope>(
          find.byType(StudioScope).first,
        );
        final crew = scope.notifier!;
        opens(scope.host.currentState!);
        for (var i = 0; i < 10; i++) {
          await tester.pump(const Duration(milliseconds: 100));
        }
        int done() => crew.atWork.firstWhere((now) => now.task == _task).done!;
        final before = done(), said = _said(tester, [before]);

        // What reads the crew and is built again, but for what says the count.
        final built = <String>{};
        debugOnRebuildDirtyWidget = (element, _) {
          final from = element
              .getElementForInheritedWidgetOfExactType<StudioScope>();
          // ignore: invalid_use_of_protected_member
          if (from != null && element.doesDependOnInheritedElement(from)) {
            var says = element.widget is SaysHowFar;
            element.visitAncestorElements((at) {
              says = says || at.widget is SaysHowFar;
              return !says;
            });
            // Retro Desktop's clock says its figures in the reader's language.
            final name = '${element.widget.runtimeType}';
            if (!says && name != '_Digits') built.add(name);
          }
        };
        try {
          while (done() == before) {
            await tester.pump(const Duration(milliseconds: 100));
          }
        } finally {
          debugOnRebuildDirtyWidget = null;
        }
        await tester.pump(const Duration(milliseconds: 100));
        expect(said, isNotEmpty, reason: 'It stands on this page.');
        expect(_said(tester, [before, before + 1]), {
          for (final count in said) count + 1,
        });
        expect(built, isEmpty);
        await tester.pumpWidget(const SizedBox());
        await tester.pump(const Duration(seconds: 1));
      });
    }

    testWidgets('$look: the page takes another language at once', (
      tester,
    ) async {
      tester.view
        ..physicalSize = const Size(402, 3000)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final app = await tester.runAsync(
        () => studies.openStudy(look, const StintLaunch()),
      );
      await tester.pumpWidget(app!);
      // Every agent is done by then: nothing else builds the page again.
      for (var i = 0; i < 40; i++) {
        await tester.pump(const Duration(seconds: 1));
      }
      final crew = tester
          .widget<StudioScope>(find.byType(StudioScope).first)
          .notifier!;
      final task = crew.c.todayTasks.first;
      bool says(String words) => tester.allWidgets.whereType<RichText>().any(
        (text) => text.text.toPlainText().contains(words),
      );
      final before = crew.c.words.text(task.title);
      expect(says(before), isTrue);
      crew.c.settings.update(() => crew.c.settings.language = StintLanguage.es);
      for (var i = 0; i < 5; i++) {
        await tester.pump(const Duration(milliseconds: 150));
      }
      expect(says(before), isFalse);
      expect(says(crew.c.words.text(task.title)), isTrue);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 1));
    });
  }
}
