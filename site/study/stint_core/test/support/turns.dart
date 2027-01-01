import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stint_core/stint_core.dart';
import 'package:stint_core/studio.dart';

import 'screen.dart';
import 'shares.dart';
import 'words_on.dart';

// A figure on the page goes on by itself.
String _said(String words) => words.replaceAll(RegExp(r'\d'), '#');

/// Every word on the page, with the list it scrolls in.
typedef PageWords = List<(String, RenderObject?)>;

PageWords pageWords(WidgetTester tester, {bool all = false}) => [
  for (final MapEntry(key: said, value: things) in wordsOn(
    tester,
    all: all,
  ).entries)
    for (final (_, _, list) in things) (_said(said), list),
];

/// The words in [frames] that are neither of the page [before] nor of the one
/// [after]. A list that grows with its page has more rows ready: those are its
/// own.
Set<String> wordsBetween(
  PageWords before,
  List<PageWords> frames,
  PageWords after,
) {
  final own = {
    for (final (said, list) in [...before, ...after]) ...[said, ?list],
  };
  return {
    for (final frame in frames)
      for (final (said, list) in frame)
        if (!own.contains(said) && !own.contains(list)) said,
  };
}

/// From one page to the next there is no third: a task, a chat or a project opened
/// from any page, closed again, and a place chosen while one is open. A talk opened
/// on Today leads back there, with a task of its own closed before, too. In every
/// frame only the page one leaves and the page one goes to are drawn, and one of
/// them always is. On a computer, a tablet and a phone, with the board and with the
/// list.
///
/// [unless] holds what a look does otherwise on purpose: a piece of the line that
/// says it, and the reason.
void checkTurns(StudioTester studio, {Map<String, String> unless = const {}}) {
  for (final (width, height) in [
    (1440.0, 1000.0),
    (834.0, 1194.0),
    (402.0, 874.0),
  ]) {
    for (final layout in Arrangement.values) {
      if (width < 600 && layout == Arrangement.list) continue;
      testWidgets('between two pages there is no third at '
          '${width.round()}, ${layout.name}', (tester) async {
        final faults = <String>{};
        await mouseOn(tester, width);
        StudioHost host() => tester
            .widget<StudioScope>(find.byType(StudioScope).first)
            .host
            .currentState!;
        Task task(int i) => host().c.openTasks
            .where((task) => task.project == 'guide')
            .elementAt(i);

        Future<void> go(String way, void Function() press) async {
          final before = pageWords(tester, all: true);
          press();
          final frames = <PageWords>[];
          for (final frame in framesOfAChange) {
            await tester.pump(frame);
            frames.add(pageWords(tester));
          }
          await settle(tester);
          final after = pageWords(tester, all: true);
          final between = wordsBetween(before, frames, after);
          void found(String fault) {
            final whole = '$way: $fault';
            if (!unless.keys.any(whole.contains)) faults.add(whole);
          }

          if (between.isNotEmpty) {
            found(between.take(4).map((said) => '"$said"').join(', '));
          }
          if (frames.any((frame) => frame.isEmpty)) {
            found('a page with nothing');
          }
        }

        void shows(String way, Place place, {bool opened = false}) {
          final now = host();
          if (now.c.place != place || now.opened != opened) {
            faults.add(
              '$way leads to ${now.c.place.name}, '
              '${now.opened ? 'something' : 'nothing'} open',
            );
          }
        }

        Future<void> start(String page) => studio.open(
          tester,
          'page=$page&layout=${layout.name}',
          width: width,
          height: height,
        );

        // The list of the tasks stands only on their page: the ways that don't
        // lead over it are the same with the board.
        if (layout == Arrangement.list) {
          await start('project&id=guide');
          host().roomViews['guide'] = RoomView.tasks;
          await go(
            'a project to a task',
            () => host().open(task(0), from: 'guide'),
          );
          await go(
            'a task of a project to Tasks',
            () => host().go(Place.tasks),
          );
          shows('A task of a project to Tasks', Place.tasks);
          await go('Tasks to a task', () => host().open(task(0)));
          await go('a task to another', () => host().open(task(1)));
          await go('a task out', () => host().leaveTask());
          await go('Tasks to a chat', () => host().openTalk('quill'));
          await go('a chat to Tasks', () => host().go(Place.tasks));
          expect(faults, isEmpty, reason: faults.join('\n'));
          return;
        }
        for (final (name, page) in [
          ('Today', 'today'),
          ('a chat', 'chat&id=quill'),
          ('the time', 'time'),
        ]) {
          await start(page);
          await go('$name to a task', () => host().open(task(0)));
          if (page == 'today') {
            await go('a task to another', () => host().open(task(1)));
          }
          await go('$name to a task and out', () => host().leaveTask());
        }
        var first = true;
        for (final (name, leave, place, opened)
            in <(String, void Function(), Place, bool)>[
              ('back', () => host().leaveTask(), Place.projects, true),
              ('Today', () => host().go(Place.today), Place.today, false),
              ('Tasks', () => host().go(Place.tasks), Place.tasks, false),
              (
                'Projects',
                () => host().go(Place.projects),
                Place.projects,
                false,
              ),
              ('a chat', () => host().openTalk('quill'), Place.chats, true),
              (
                'a project',
                () => host().openRoom('studio'),
                Place.projects,
                true,
              ),
            ]) {
          await start('project&id=guide');
          host().roomViews['guide'] = RoomView.tasks;
          if (first) {
            await go(
              'a project to a task',
              () => host().open(task(0), from: 'guide'),
            );
          } else {
            host().open(task(0), from: 'guide');
            await settle(tester, 900, 300);
          }
          first = false;
          await go('a task of a project to $name', leave);
          shows('A task of a project to $name', place, opened: opened);
        }
        await start('today');
        await go('Today to a chat', () => host().openTalk('quill'));
        await go('a chat to another', () => host().openTalk('noor'));
        await go('a chat to a project', () => host().openRoom('guide'));
        await go('a project to another', () => host().openRoom('studio'));
        await go('a project to a chat', () => host().openTalk('quill'));
        await go('a chat to Tasks', () => host().go(Place.tasks));
        await go('Tasks to a project', () => host().openRoom('guide'));
        await go('a project to Chats', () => host().go(Place.chats));
        await go('Chats to an agent', () => host().showAgent('pin'));
        await go('an agent to Today', () => host().go(Place.today));
        // A talk leads back to where it was opened: to Today, or to its own list.
        await start('today');
        await go('Today to a talk', () => host().openRoom('guide'));
        await go(
          'a talk to its task',
          () => host().open(task(0), from: 'guide'),
        );
        await go('a task back to its talk', () => host().leaveTask());
        shows('A task back to its talk', Place.projects, opened: true);
        await go('a talk back to Today', () => host().leaveTalk());
        shows('A talk back', Place.today);
        await go('Today to Chats', () => host().go(Place.chats));
        await go('Chats to a chat', () => host().openTalk('quill'));
        await go('a chat back to Chats', () => host().leaveTalk());
        shows('A chat back', Place.chats);
        await go('Chats to Today', () => host().go(Place.today));
        await go('Today to a chat', () => host().openTalk('quill'));
        await go('a chat back to Today', () => host().leaveTalk());
        shows('A chat of Today back', Place.today);
        expect(faults, isEmpty, reason: faults.join('\n'));
      }, variant: deviceAt(width));
    }
  }
}

/// Escape closes the task one has opened with the mouse, over the project it was
/// opened from, over the board and beside the list, and wherever the focus stands.
/// A menu on the page has the key first.
void checkEscape(StudioTester studio) {
  const w = StintWords();
  for (final (page, layout) in [
    ('project', Arrangement.board),
    ('tasks', Arrangement.board),
    ('tasks', Arrangement.list),
  ]) {
    testWidgets('Escape closes a task opened with the mouse from '
        '$page, ${layout.name}', (tester) async {
      await studio.open(
        tester,
        'page=${page == 'project' ? 'today' : page}&layout=${layout.name}',
        width: 1440,
        height: 1000,
      );
      StudioHost host() => tester
          .widget<StudioScope>(find.byType(StudioScope).first)
          .host
          .currentState!;
      StintController read() => host().c;
      Future<void> click(Pattern name) async {
        final found = control(name);
        expect(found, findsAtLeast(1), reason: '$name');
        await tester.tapAt(
          placeOf(found.evaluate().last).center,
          kind: PointerDeviceKind.mouse,
        );
        await settle(tester);
      }

      Future<void> escape() async {
        await tester.sendKeyEvent(LogicalKeyboardKey.escape);
        await settle(tester);
      }

      if (page == 'project') {
        host().roomViews['guide'] = RoomView.tasks;
        host().openRoom('guide');
        await settle(tester);
      }
      final from = read().place;
      final task =
          [
            for (final task in read().openTasks)
              // Some looks say its state first.
              if (task.project == 'guide')
                RegExp(RegExp.escape(w.text(task.title))),
          ].firstWhere(
            (name) => control(name).evaluate().any(
              (node) => const Rect.fromLTWH(
                300,
                0,
                1140,
                1000,
              ).contains(placeOf(node).center),
            ),
            orElse: () => fail('no task to press in\n${words(tester)}'),
          );
      await click(task);
      expect(read().draft, isNotNull);
      await escape();
      expect(read().draft, isNull);
      expect(read().place, from);
      // The key goes to what the focus is in, a place in the list at the side.
      await click(task);
      FocusManager.instance.primaryFocus?.unfocus();
      await tester.pump();
      await escape();
      expect(read().draft, isNull);
    }, variant: deviceAt(1440));
  }
}
