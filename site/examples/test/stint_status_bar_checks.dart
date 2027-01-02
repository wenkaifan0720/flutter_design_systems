// A tap on an iPhone's or an iPad's status bar leads to the top of the page one
// sees: of each place, and of a task and a project opened in theirs, which come in
// over the place's list in a navigator of their own. Of the panes beside each
// other on an iPad it is the one under the middle of the window's top edge.

import 'package:design_system_examples/generated/studies.dart' as studies;
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stint_core/stint_core.dart';

import 'package:ui_core/ui_core.dart' show RawBoard;

import 'looks.dart';

const _pages = {
  'Today': StintLaunch(),
  'Tasks': StintLaunch(place: Place.tasks),
  'Projects': StintLaunch(place: Place.projects),
  'Time': StintLaunch(place: Place.time),
  'Chats': StintLaunch(place: Place.chats),
  'Settings': StintLaunch(place: Place.settings),
  'a task': StintLaunch(place: Place.tasks, detail: true),
  'a project': StintLaunch(place: Place.projects, project: 'guide'),
};

/// The first list under the middle of the window's top edge, if it has somewhere
/// to go.
ScrollPosition? _list(WidgetTester tester) => tester
    .stateList<ScrollableState>(find.byType(Scrollable))
    .where((list) {
      // A field's words scroll too, and so does a column of a board.
      if (list.context.findAncestorWidgetOfExactType<EditableText>() != null ||
          list.context.findAncestorWidgetOfExactType<RawBoard<Task>>() !=
              null) {
        return false;
      }
      final box = list.context.findRenderObject()! as RenderBox;
      final left = box.localToGlobal(Offset.zero).dx;
      final middle = tester.view.physicalSize.width / 2;
      return left < middle && left + box.size.width > middle;
    })
    .map((list) => list.position)
    .where(
      (at) =>
          at.axis == Axis.vertical &&
          at.hasContentDimensions &&
          at.maxScrollExtent > 60,
    )
    .firstOrNull;

Future<void> _rest(WidgetTester tester) async {
  for (var i = 0; i < 4; i++) {
    await tester.pump(const Duration(milliseconds: 400));
  }
}

void main() {
  for (final look in looks) {
    for (final (device, window, bar) in [
      // Low enough that most pages scroll.
      ('an iPhone', const Size(402, 700), 59.0),
      ('an iPad', const Size(834, 1112), 24.0),
    ]) {
      testWidgets("$look: a tap on $device's status bar leads to the top", (
        tester,
      ) async {
        final room = FakeViewPadding(top: bar, bottom: bar / 2);
        tester.view
          ..physicalSize = window
          ..devicePixelRatio = 1
          ..padding = room
          ..viewPadding = room;
        addTearDown(tester.view.reset);
        final scrolled = <String>[], stayed = <String>[];
        for (final MapEntry(key: page, value: launch) in _pages.entries) {
          final app = await tester.runAsync(
            () => studies.openStudy(look, launch),
          );
          await tester.pumpWidget(app!);
          await _rest(tester);
          expect(tester.takeException(), isNull, reason: page);
          if (_list(tester) case final list?) {
            scrolled.add(page);
            list.jumpTo(60);
            await tester.pump();
            tester.simulateStatusBarTap();
            await _rest(tester);
            if (list.pixels != 0) stayed.add(page);
          }
          await tester.pumpWidget(const SizedBox.shrink());
          await tester.pump(const Duration(seconds: 1));
        }
        expect(stayed, isEmpty, reason: 'These stay where they are.');
        // A list of projects or of chats may have room for all it holds, and on an
        // iPad the tasks are on a board and other pages have room too, as Today has
        // with Mac OS 9's low rows.
        expect(
          scrolled,
          containsAll([
            for (final page in _pages.keys)
              if (device == 'an iPad'
                  ? {
                      if (look != 'mac_os_9') 'Today',
                      'a task',
                      'a project',
                    }.contains(page)
                  : page != 'Projects' && page != 'Chats')
                page,
          ]),
        );
      }, variant: TargetPlatformVariant.only(TargetPlatform.iOS));
    }
  }
}
