import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stint_core/stint_core.dart';
import 'package:stint_core/studio.dart';

import 'screen.dart';

/// What a computer's mouse and keys do: a right click on a task or a chat opens its
/// menu at the pointer, and the key for Undo takes back what a notice offers to.
void checkMenus(StudioTester studio) {
  const w = StintWords();
  const height = 900.0;
  final mac = TargetPlatformVariant.only(TargetPlatform.macOS);

  Future<StintRepository> open(
    WidgetTester tester,
    String page, [
    double width = 1440,
  ]) => studio.open(tester, page, width: width, height: height);

  Future<void> rightClick(WidgetTester tester, Offset at) async {
    await tester.tapAt(
      at,
      buttons: kSecondaryButton,
      kind: PointerDeviceKind.mouse,
    );
    await settle(tester);
  }

  // Where the parts [found] stand that are seen as a whole.
  List<Rect> seen(Finder found) => [
    for (final part in found.evaluate())
      if ((_placeOf(Scrollable.of(part).context), _placeOf(part))
          case (final list, final place)
          when list.expandToInclude(place) == list)
        place,
  ];

  testWidgets(
    'a right click on a task or a chat opens its menu at the pointer, '
    'in the window',
    (tester) async {
      final task = <Pattern>[
        RegExp('^(${w.complete}|${w.reopen})\$'),
        w.move,
        w.delete,
        w.selectSeveral,
      ];
      for (final (page, width, parts, choices) in [
        ('page=tasks&layout=list', 1440.0, find.byType(TaskRow), task),
        ('page=tasks', 1440.0, find.byType(TaskCard), task),
        // In a wider window the chats are in the list beside the page.
        (
          'page=chats',
          834.0,
          find.ancestor(
            of: find.byType(TalkFace),
            matching: find.byType(MenuAtPointer),
          ),
          <Pattern>[w.deleteChat],
        ),
      ]) {
        await open(tester, page, width);
        final places = seen(parts);
        // A look may have a list of chats of its own.
        if (page == 'page=chats' && places.isEmpty) continue;
        expect(places, isNotEmpty, reason: page);
        final low = places.reduce((a, b) => b.bottom > a.bottom ? b : a);
        final far = places.reduce((a, b) => b.right > a.right ? b : a);
        for (final at in {
          places.first.centerLeft + const Offset(6, 0),
          low.centerLeft + const Offset(6, 0),
          far.centerRight - const Offset(6, 0),
        }) {
          await rightClick(tester, at);
          final menu = [for (final choice in choices) _choice(choice, at)]
              .reduce((a, b) => a.expandToInclude(b));
          final reason = 'the menu $menu of $at, $page';
          expect(menu.left, greaterThanOrEqualTo(0), reason: reason);
          expect(menu.right, lessThanOrEqualTo(width), reason: reason);
          expect(menu.top, greaterThanOrEqualTo(0), reason: reason);
          expect(menu.bottom, lessThanOrEqualTo(height), reason: reason);
          // It begins at the pointer, and ends there where it has no room.
          if (at.dx < width - 360) {
            expect(menu.left, closeTo(at.dx, 24), reason: reason);
          } else {
            expect(menu.right, greaterThan(at.dx - 24), reason: reason);
          }
          // A chat's menu may have more than what is looked for.
          final near = choices.length > 1 ? 32 : 80;
          expect(
            at.dy,
            inInclusiveRange(menu.top - near, menu.bottom + near),
            reason: reason,
          );
          await tester.sendKeyEvent(LogicalKeyboardKey.escape);
          await settle(tester);
        }
      }
    },
    variant: mac,
  );

  testWidgets('the key for Undo does what the button on a notice does', (
    tester,
  ) async {
    final kept = await open(tester, 'page=tasks&layout=list');
    if (find.byType(StudioKeys).evaluate().isEmpty) {
      return markTestSkipped('This edition hears its keys itself.');
    }
    final row = find.byType(TaskRow).first;
    final task = tester.widget<TaskRow>(row).task;
    bool there() => kept.snapshot.tasks.any((t) => t.id == task.id);
    await rightClick(tester, tester.getCenter(row));
    await press(tester, w.delete);
    expect(there(), isFalse);
    expect(control(w.undo), findsOneWidget);
    await shortcut(tester, LogicalKeyboardKey.keyZ);
    await settle(tester);
    expect(there(), isTrue);
    expect(control(w.undo), findsNothing);
  }, variant: mac);

  testWidgets('the task that Undo brings back has the focus', (tester) async {
    for (final (page, parts) in [
      ('page=tasks&layout=list', find.byType(TaskRow)),
      ('page=tasks', find.byType(TaskCard)),
    ]) {
      await open(tester, page);
      final part = parts.first;
      final id = _taskIn(part.evaluate().single);
      await rightClick(tester, tester.getCenter(part));
      await press(tester, w.delete);
      expect(parts.evaluate().map(_taskIn), isNot(contains(id)));
      await tester.tapAt(
        placeOf(control(w.undo).evaluate().last).center,
        kind: PointerDeviceKind.mouse,
      );
      await settle(tester);
      final back = parts.evaluate().firstWhere((one) => _taskIn(one) == id);
      final focus = FocusManager.instance.primaryFocus!;
      // The control is the row's own, or the frame round a card.
      final own = focus.context!.findRenderObject()! as RenderBox,
          drawn = back.renderObject! as RenderBox;
      final place = own.localToGlobal(Offset.zero) & own.size;
      expect(
        place.contains(drawn.localToGlobal(drawn.size.center(Offset.zero))) &&
            place.height < 2 * drawn.size.height + 40,
        isTrue,
        reason: '$page: ${focus.debugLabel} at $place has the focus',
      );
    }
  }, variant: mac);
}

// The ID of the task that [part] shows.
String _taskIn(Element part) => switch (part.widget) {
  TaskRow(:final task) || TaskCard(:final task) => task.id,
  _ => fail('No task in ${part.widget}'),
};

// Where a choice of the menu that is open stands: it is read last.
Rect _choice(Pattern choice, Offset at) {
  final found = control(choice);
  expect(found, findsAtLeast(1), reason: '$choice at $at');
  return placeOf(found.evaluate().last);
}

Rect _placeOf(BuildContext part) {
  final box = part.findRenderObject()! as RenderBox;
  return box.localToGlobal(Offset.zero) & box.size;
}
