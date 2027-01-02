import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stint_core/src/page_turn.dart' show PlaceOfPage;
import 'package:stint_core/stint_core.dart';
import 'package:stint_core/studio.dart' show TaskRow, Writing;
import 'package:ui_core/ui_core.dart' show RawListSelection;

import 'screen.dart';

/// Goes from page to page by keys, each way there is: from a list, from the ways
/// to the places, through Search, out of a question over the page, with a new
/// chat, and with the tour.
///
/// The focus is on the new page then, and Tab goes to a control in it. No button
/// beside the page has it: Space would press it, unseen. Back gives it to the row
/// that led there. A list beside the page that chooses as the arrows go through it
/// keeps it, whatever page comes.
void checkLandings(StudioTester studio) {
  const w = StintWords();

  FocusNode focus() => FocusManager.instance.primaryFocus!;
  String at() {
    final node = focus();
    return '${node.toStringShort()} in ${node.context?.widget}';
  }

  Place? pageOf(FocusNode node) =>
      node.context?.findAncestorWidgetOfExactType<PlaceOfPage>()?.place;

  // What takes the focus where [control] is: the smallest that holds its middle.
  FocusNode? nodeAt(SemanticsNode control) {
    final middle = placeOf(control).center;
    double area(FocusNode node) => node.rect.width * node.rect.height;
    FocusNode? found;
    for (final node
        in FocusManager.instance.rootScope.descendants
            .where((node) => node is! FocusScopeNode)
            .where((node) => node.canRequestFocus && !node.skipTraversal)) {
      if (node.context?.mounted != true) continue;
      if (!node.rect.contains(middle)) continue;
      if (found == null || area(node) < area(found)) found = node;
    }
    return found;
  }

  // Whether the arrows choose from where the focus is, beside the page.
  bool walks() {
    var walks = false;
    focus().context?.visitAncestorElements((at) {
      if (at.widget case RawListSelection(:final arrowsSelect)) {
        walks = arrowsSelect;
        return false;
      }
      return true;
    });
    return walks && pageOf(focus()) == null;
  }

  // Enter on the control [label] of the page, or of what is [beside] it. One that
  // has no focus of its own is pressed: a tab of Cupertino's bar, an answer in its
  // alert, a row of the list beside a page of Liquid Glass. So is a row of a list
  // that the arrows choose from: nobody gets to it before it is chosen.
  Future<FocusNode?> enter(
    WidgetTester tester,
    Pattern label, {
    bool beside = false,
  }) async {
    final all = control(label).evaluate();
    expect(all, isNotEmpty, reason: '$label in\n${words(tester)}');
    for (final control in all) {
      final node = nodeAt(control);
      if (node == null || (pageOf(node) == null) != beside) continue;
      node.requestFocus();
      await tester.pump();
      expect(focus(), node, reason: '$label');
      walks()
          ? tester.semantics.tap(
              find.semantics.byPredicate((c) => c == control),
            )
          : await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await settle(tester);
      return node;
    }
    // The way to a place has the name of a page's tab, too.
    final page = tester.getRect(find.byType(PlaceOfPage).last);
    final found = all.where((c) => page.contains(placeOf(c).center) != beside);
    tester.semantics.tap(
      find.semantics.byPredicate((c) => c == (found.lastOrNull ?? all.last)),
    );
    await settle(tester);
    return null;
  }

  Future<void> landed(WidgetTester tester, Place place, String way) async {
    final node = focus();
    expect(pageOf(node), place, reason: '$way: the focus is on ${at()}');
    // Else it is in a field that the page begins with.
    if (node is! FocusScopeNode) return;
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await settle(tester, 100);
    expect(focus(), isNot(isA<FocusScopeNode>()), reason: '$way, then Tab');
    expect(pageOf(focus()), place, reason: '$way, then Tab: ${at()}');
  }

  Place? shown(WidgetTester tester) =>
      tester.widget<PlaceOfPage>(find.byType(PlaceOfPage).first).place;

  // Goes to [place] by what stands beside the page.
  Future<void> goTo(WidgetTester tester, Place place, String way) async {
    // A menu's name may begin with a place's.
    final name = RegExp('^${RegExp.escape(w.nameOf(place))}\\b');
    await enter(tester, name, beside: true);
    if (!walks()) return landed(tester, place, way);
    // A Mac's sidebar: to the next page with an arrow, and back.
    final row = focus();
    expect(shown(tester), place, reason: way);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await settle(tester);
    expect(walks(), isTrue, reason: '$way, then Down: ${at()}');
    expect(shown(tester), isNot(place), reason: '$way, then Down');
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp);
    await settle(tester);
    expect(focus(), row, reason: '$way, then Down and Up: ${at()}');
    expect(shown(tester), place, reason: '$way, then Down and Up');
  }

  testWidgets('Page Down and Home scroll a page that nobody has touched', (
    tester,
  ) async {
    await mouseOn(tester, 1440);
    await studio.open(tester, 'page=time', width: 1440, height: 560);
    ScrollPosition? page() {
      final lists =
          tester
              .stateList<ScrollableState>(
                find.descendant(
                  of: find.byType(PlaceOfPage).last,
                  matching: find.byType(Scrollable),
                ),
              )
              .where((list) => list.position.axis == Axis.vertical)
              .where((list) => list.position.maxScrollExtent > 0)
              .toList()
            ..sort(
              (a, b) => b.context.size!.width.compareTo(a.context.size!.width),
            );
      return lists.firstOrNull?.position;
    }

    final list = page();
    // One screen is enough for the week in a terminal.
    if (list == null) return;
    await tester.sendKeyEvent(LogicalKeyboardKey.pageDown);
    await settle(tester);
    expect(list.pixels, greaterThan(0));
    await tester.sendKeyEvent(LogicalKeyboardKey.home);
    await settle(tester);
    expect(list.pixels, 0);
  });

  testWidgets('the keyboard goes along to the next page in a window', (
    tester,
  ) async {
    await mouseOn(tester, 1440);
    await studio.open(tester, 'page=projects', width: 1440, height: 1200);
    // The timer's button had it before.
    await enter(tester, starting('Trail signs'));
    await landed(tester, Place.projects, 'a project in the list of all');
    await goTo(tester, Place.tasks, 'a place');
    await enter(tester, starting('Print attendance sheets'));
    await landed(tester, Place.tasks, 'a task');
    await goTo(tester, Place.time, 'a place from a task');

    await shortcut(tester, LogicalKeyboardKey.keyK);
    await settle(tester);
    await tester.enterText(find.byType(EditableText).last, 'Field guide');
    await settle(tester);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await settle(tester);
    if (focus() is! FocusScopeNode && pageOf(focus()) == null) {
      // The field of Liquid Glass hears Enter from the system's keyboard.
      await tester.testTextInput.receiveAction(TextInputAction.search);
      await settle(tester);
    }
    await landed(tester, Place.projects, 'a project from Search');

    await enter(tester, starting(w.nameOf(Place.tasks)), beside: true);
    await enter(tester, starting(w.newTask));
    // Liquid Glass writes it on a sheet, which no question lies over.
    if (pageOf(focus()) == null) return;
    await tester.enterText(find.byType(EditableText).first, 'Order the ink');
    await settle(tester);
    await enter(tester, starting(w.nameOf(Place.today)), beside: true);
    await enter(tester, w.discard, beside: true);
    const way = 'a place after a question';
    // The row that led here has the focus again.
    walks()
        ? expect(shown(tester), Place.today, reason: way)
        : await landed(tester, Place.today, way);
  }, variant: deviceAt(1440));

  testWidgets('the keyboard goes along to the next page of a phone, and back', (
    tester,
  ) async {
    await studio.open(tester, 'page=projects', height: 2400);
    final row = await enter(tester, starting('Trail signs'));
    await landed(tester, Place.projects, 'a project');
    await enter(tester, starting(w.back));
    expect(focus(), row, reason: 'back from a project: ${at()}');
    await enter(tester, starting(w.nameOf(Place.today)), beside: true);
    await landed(tester, Place.today, 'a tab');
  });

  testWidgets('the keyboard stays on its task as agents finish others', (
    tester,
  ) async {
    await mouseOn(tester, 1440);
    await studio.open(
      tester,
      'page=tasks&layout=list&status=done',
      width: 1440,
      height: 1200,
    );
    FocusNode? row() =>
        nodeAt(control(starting('Return the sample boards')).evaluate().last);
    final node = row()!..requestFocus();
    await tester.pump();
    expect(words(tester), isNot(contains('Add up November')));
    // The sum is done after 24 seconds, and comes over the others.
    await letWork(tester);
    await letWork(tester);
    expect(words(tester), contains('Add up November'));
    expect(focus(), node, reason: at());
    expect(row(), node);
  }, variant: deviceAt(1440));

  testWidgets('a task goes from the list of all to the list of its day', (
    tester,
  ) async {
    await mouseOn(tester, 1440);
    await studio.open(
      tester,
      'page=tasks&layout=list',
      width: 1440,
      height: 2400,
    );
    final rows = find.byType(TaskRow);
    final c = tester.widget<TaskRow>(rows.first).host.c;
    for (final sort in [TaskSort.title, TaskSort.due]) {
      c.filter((filters) => filters.sort = sort);
      await settle(tester);
      expect(
        [for (final row in tester.widgetList<TaskRow>(rows)) row.task.id],
        unorderedEquals([for (final task in c.visible) task.id]),
        reason: sort.name,
      );
    }
  }, variant: deviceAt(1440));

  testWidgets('a new chat keeps the keyboard, and the tour gives it to Today', (
    tester,
  ) async {
    await studio.open(tester, 'page=chat&id=new', height: 1000);
    final field = find.descendant(
      of: find.byType(Writing),
      matching: find.byType(EditableText),
    );
    await tester.enterText(field, '@Tally How much this week?');
    await settle(tester);
    await press(tester, starting(w.send));
    await letWork(tester);
    expect(
      focus().context?.findAncestorWidgetOfExactType<EditableText>(),
      isNotNull,
      reason: at(),
    );
    expect(pageOf(focus()), Place.chats);

    await tester.pumpWidget(const SizedBox());
    await studio.open(tester, 'page=settings', height: 1800);
    await press(tester, w.takeTour);
    for (var i = 1; i < w.tourSteps.length; i++) {
      await press(tester, 'Next');
    }
    await press(tester, 'Done');
    await landed(tester, Place.today, 'the tour');
  });
}
