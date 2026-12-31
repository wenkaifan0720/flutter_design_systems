// Tab goes through every place of Stint and comes round, and what has the focus
// is in view. In Neumorphism it stayed on the board's first card for good, in
// Brutalism it went to a plan at the page's top and the page didn't follow.

import 'package:design_system_examples/generated/studies.dart' as studies;
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stint_core/stint_core.dart';
import 'package:ui_core_test/ui_core_test.dart';

import 'looks.dart';

// All of them, for whoever looks for a fault in one.
final pages = {
  'Today': const StintLaunch(),
  'the board': const StintLaunch(place: Place.tasks),
  'the list of tasks': const StintLaunch(
    place: Place.tasks,
    arrangement: Arrangement.list,
  ),
  'a task': const StintLaunch(place: Place.tasks, detail: true),
  'Projects': const StintLaunch(place: Place.projects),
  'Time': const StintLaunch(place: Place.time),
  'a chat': const StintLaunch(place: Place.chats, detail: true),
};

// Today and the board in every design system, and two of the others in turn:
// each is gone through in a dozen of them.
Iterable<MapEntry<String, StintLaunch>> _pagesOf(int look) {
  final all = pages.entries.toList();
  final others = all.sublist(2);
  return [
    ...all.take(2),
    for (final i in [2 * look, 2 * look + 1]) others[i % others.length],
  ];
}

void main() {
  for (final look in looks) {
    for (final MapEntry(key: name, value: launch) in _pagesOf(
      allLooks.indexOf(look),
    )) {
      testWidgets('$look: Tab goes round $name', (tester) async {
        tester.view
          ..physicalSize = const Size(1440, 900)
          ..devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        final app = await tester.runAsync(
          () => studies.openStudy(look, launch),
        );
        await tester.pumpWidget(app!);
        for (var i = 0; i < 6; i++) {
          await tester.pump(const Duration(milliseconds: 400));
        }
        expect(
          await tester.runDesignCheck(DesignTabRoundCheck(label: look)),
          hasNoDesignProblems,
        );
        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pump(const Duration(seconds: 1));
      });
    }
  }
}
