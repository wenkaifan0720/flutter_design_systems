// What is this look's own: its sheets, its bar, and where things are heard and pressed.
import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';
import 'package:stint_core/stint_core.dart';
import 'package:stint_core/studio.dart';
import 'package:ui_core/ui_core.dart' show RawBoard;

import '../../stint_core/test/support/ends.dart';
import '../../stint_core/test/support/screen.dart';
import 'support/stint.dart';

void main() {
  const w = StintWords();
  // None of these looks at a picture; the first sheet is drawn with its glass all the same.
  final studio = StudioTester(stintPlain, loadFonts: loadFaces), drawn = StudioTester(stint, loadFonts: loadFaces);

  checkEnds(studio);
  checkFacesAtEnds(studio);
  checkBoard(studio);

  Future<void> sheet(WidgetTester tester, [StudioTester? on]) async {
    await (on ?? studio).open(tester, 'page=today');
    await press(tester, w.startNew);
    await press(tester, w.aProject);
    expect(words(tester), contains(w.createProject));
  }

  testWidgets('a sheet closes by a press beside it, once, and the page is as it was', (tester) async {
    await sheet(tester, drawn);
    await tester.tapAt(const Offset(200, 90));
    await settle(tester);
    expect(words(tester), isNot(contains(w.createProject)));
    expect(words(tester), contains(w.needsYou));
  });

  testWidgets('with the keyboard on it the running timer shows its ring', (tester) async {
    await studio.open(tester, 'page=tasks', width: 1440, height: 900);
    final rings = find.ancestor(of: find.text('Proof the studio map'), matching: find.byType(GlassFocusRing));
    bool shown() => tester.widgetList<GlassFocusRing>(rings).any((ring) => ring.shown);
    expect(rings, findsWidgets);
    expect(shown(), isFalse);
    for (var i = 0; i < 40 && !shown(); i++) {
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
    }
    expect(shown(), isTrue);
  }, variant: deviceAt(1440));

  testWidgets('under a task\'s comments everybody is named, and the field stands clear of the last one and of the card\'s edge', (tester) async {
    await studio.open(tester, 'page=detail', width: 1440, height: 2400);
    final field = tester.getRect(find.byType(GlassComposer)), last = tester.getRect(find.byType(GlassChatBubble).last);
    final card = tester.getRect(find.ancestor(of: find.byType(GlassComposer), matching: find.byType(GlassListSection)).first);
    expect(find.text('Noor Haddad'), findsWidgets);
    expect(find.descendant(of: find.byType(GlassListSection), matching: find.text('Sam Okafor')), findsWidgets);
    expect(field.top - last.bottom, greaterThanOrEqualTo(12));
    expect(card.bottom - field.bottom, greaterThanOrEqualTo(8));
  }, variant: deviceAt(1440));

  testWidgets('a sheet closes by Escape and by the system\'s way back', (tester) async {
    await sheet(tester);
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await settle(tester);
    expect(words(tester), isNot(contains(w.createProject)));
    await sheet(tester);
    await tester.binding.handlePopRoute();
    await settle(tester);
    expect(words(tester), isNot(contains(w.createProject)));
    expect(words(tester), contains(w.needsYou));
  });

  testWidgets('a new task is a sheet over the place it was begun from, its tick asleep until there is a title', (tester) async {
    final kept = await studio.open(tester, 'page=today');
    final before = kept.snapshot.tasks.length;
    await press(tester, w.startNew);
    await press(tester, w.aTask);
    expect(asleep(tester, w.createTask), isTrue);
    // Untouched it closes without a question, and Today is there as it was.
    await press(tester, w.cancel);
    expect(words(tester), isNot(contains(w.createTask)));
    expect(words(tester), contains(w.needsYou));
    await press(tester, w.startNew);
    await press(tester, w.aTask);
    await write(tester, w.title, 'Sort the plates');
    expect(asleep(tester, w.createTask), isFalse);
    await press(tester, w.createTask);
    expect(kept.snapshot.tasks, hasLength(before + 1));
    expect(words(tester), contains(w.needsYou));
    expect(words(tester), isNot(contains(w.createTask)));
  });

  // On a computer the tick did nothing, and a second button stood under the form.
  testWidgets('on a computer the tick of a new task is the only button for it, and makes it', (tester) async {
    for (final width in [834.0, 1440.0]) {
      final kept = await studio.open(tester, 'page=tasks', width: width);
      final before = kept.snapshot.tasks.length;
      await press(tester, w.newTask);
      await write(tester, w.title, 'Sort the plates');
      expect(control(w.createTask), findsOne, reason: 'at $width');
      await press(tester, w.createTask);
      expect(kept.snapshot.tasks, hasLength(before + 1), reason: 'at $width');
    }
  });

  testWidgets('one that says something asks before it goes, and is thrown away when told to', (tester) async {
    final kept = await studio.open(tester, 'page=tasks');
    final before = kept.snapshot.tasks.length;
    await press(tester, w.newTask);
    await write(tester, w.title, 'Sort the plates');
    await press(tester, w.cancel);
    expect(words(tester), contains(w.leaveMessage));
    await press(tester, w.discard);
    expect(words(tester), isNot(contains(w.createTask)));
    expect(kept.snapshot.tasks, hasLength(before));
  });

  testWidgets('the keys over every place have one order on one glass, search the last', (tester) async {
    for (final (page, first) in [('today', w.startNew), ('tasks', w.newTask), ('projects', w.newProject), ('chats', w.newChat), ('time', w.addEntry)]) {
      await studio.open(tester, 'page=$page');
      final keys = find.byType(GlassNavigationBar).evaluate().map((bar) => bar.widget as GlassNavigationBar).expand((bar) => bar.trailing).whereType<GlassButtonGroup>().toList();
      expect(keys, hasLength(1), reason: page);
      expect([for (final item in keys.single.items) item.semanticLabel], [first, w.searchOrAsk], reason: page);
    }
  });

  // The bar with the places, wherever it is.
  Element places(WidgetTester tester) => tester.element(find.byType(GlassTabBar).first);

  for (final width in [402.0, 834.0]) {
    testWidgets('the bar of the places is the same one on every page, at ${width.round()}', (tester) async {
      await studio.open(tester, 'page=today', width: width);
      final bar = places(tester);
      for (final place in [Place.tasks, Place.projects, Place.chats, Place.time, Place.today]) {
        await press(tester, RegExp('^${w.nameOf(place)}'));
        expect(places(tester), same(bar), reason: place.name);
      }
    });
  }

  for (final width in [402.0, 834.0]) {
    testWidgets('the place one is in, pressed again, brings its page to the top, at ${width.round()}', (tester) async {
      Future<void> again(Place place) async {
        await tester.tapAt(tester.getCenter(find.descendant(of: find.byType(GlassTabBar), matching: find.text(w.nameOf(place))).last));
        await settle(tester, 1500);
      }

      await studio.open(tester, 'page=today', width: width);
      final page = find.byType(Scrollable).first;
      await tester.drag(page, const Offset(0, -500));
      await settle(tester);
      final position = tester.state<ScrollableState>(page).position;
      expect(position.pixels, greaterThan(100));
      // A bar that has shrunk opens first.
      if (width < 600) await again(Place.today);
      await again(Place.today);
      expect(position.pixels, 0);
    });
  }

  testWidgets('a Mac shows the projects in columns, an iPad as a list', (tester) async {
    await studio.open(tester, 'page=projects', width: 1440, height: 900);
    expect(words(tester), allOf(contains(w.due), contains(w.people), contains(w.budget)));
    await press(tester, RegExp('Field guide.*Fieldwork', dotAll: true));
    expect(words(tester), contains(w.aboutIt));
    await studio.open(tester, 'page=projects', width: 834, height: 1194);
    expect(words(tester), isNot(contains(w.budget)));
  });

  testWidgets('a Mac sorts the projects and the team by a click on a title, again the other way round', (tester) async {
    GlassTable table([int i = 0]) => tester.widget(find.byType(GlassTable).at(i));
    List<LocalKey?> names([int i = 0]) => [for (final row in table(i).rows) row.key];
    Future<void> click(String title, [int i = 0]) async {
      await tester.tap(find.descendant(of: find.byType(GlassTable).at(i), matching: find.text(title)));
      await settle(tester);
    }

    await studio.open(tester, 'page=projects', width: 1440, height: 900);
    final before = names();
    expect(table().sortColumnIndex, isNull);
    await click(w.budget);
    final up = names();
    expect((table().sortColumnIndex, table().sortAscending), (4, true));
    expect(up, unorderedEquals(before));
    expect(up, isNot(before));
    await click(w.budget);
    expect(names(), up.reversed.toList());
    expect(table().columns[3].onSort, isNull, reason: 'faces have no order');
    await studio.open(tester, 'page=team', width: 1440, height: 900);
    final people = names();
    await click(w.thisWeek, 1);
    expect((table(1).sortColumnIndex, table(1).sortAscending), (3, true));
    expect(names(), people, reason: 'the people stay as they are');
    await click(w.thisWeek);
    expect((table().sortColumnIndex, table().sortAscending), (3, true));
  }, variant: deviceAt(1440));

  testWidgets('on an iPad an opened task hides the places and the timer, and closed it brings them back', (tester) async {
    await studio.open(tester, 'page=tasks', width: 834, height: 1194);
    expect(words(tester), contains(w.stopTimer));
    await press(tester, RegExp('^Send the materials list'));
    expect(words(tester), contains(w.taskDetail));
    expect(words(tester), isNot(contains(w.stopTimer)));
    expect(words(tester), isNot(contains(w.nameOf(Place.chats))));
    await press(tester, w.back);
    expect(words(tester), contains(w.stopTimer));
    expect(words(tester), contains(w.nameOf(Place.chats)));
  });

  testWidgets('a Mac\'s inspector goes and comes back with its key', (tester) async {
    await studio.open(tester, 'page=project&id=guide', width: 1440, height: 900);
    expect(words(tester), contains(w.aboutIt));
    await press(tester, w.details);
    expect(words(tester), isNot(contains(w.aboutIt)));
    await press(tester, w.details);
    expect(words(tester), contains(w.aboutIt));
  });

  testWidgets('on a Mac Return in the title makes the new task', (tester) async {
    final kept = await studio.open(tester, 'page=tasks', width: 1440, height: 900);
    final before = kept.snapshot.tasks.length;
    await press(tester, w.newTask);
    await write(tester, w.title, 'Sort the plates');
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await settle(tester);
    expect(kept.snapshot.tasks, hasLength(before + 1));
    expect(words(tester), isNot(contains(w.createTask)));
  });

  testWidgets('on a Mac the arrows go through the sidebar, whatever page comes', (tester) async {
    await studio.open(tester, 'page=today', width: 1440, height: 900);
    final side = find.byType(GlassSidebar<String>);
    String? chosen() => tester.widget<GlassSidebar<String>>(side).value;
    await tester.tap(find.descendant(of: side, matching: find.text(w.tasks)), kind: PointerDeviceKind.mouse);
    await settle(tester);
    final seen = [chosen()];
    for (final key in [LogicalKeyboardKey.arrowDown, LogicalKeyboardKey.arrowDown, LogicalKeyboardKey.arrowDown, LogicalKeyboardKey.arrowUp]) {
      await tester.sendKeyEvent(key);
      await settle(tester);
      seen.add(chosen());
    }
    expect(seen, ['tasks', 'time', startsWith('project:'), startsWith('project:'), startsWith('project:')]);
    expect(seen[4], seen[2]);
  }, variant: deviceAt(1440));

  testWidgets('what is written stays as the sidebar goes and comes back', (tester) async {
    await studio.open(tester, 'page=chat&id=quill', width: 1440, height: 900);
    await tester.enterText(find.byType(EditableText).last, 'Shorter, please');
    await press(tester, w.hideSidebar);
    expect(find.text('Shorter, please'), findsOneWidget);
    expect(words(tester), isNot(contains(w.allProjects)));
    await press(tester, w.showSidebar);
    expect(find.text('Shorter, please'), findsOneWidget);
    expect(words(tester), contains(w.allProjects));
  });

  for (final (width, height, lang) in [(834.0, 1194.0, 'en'), (834.0, 1194.0, 'ar')]) {
    testWidgets('the talk sign at a question\'s end hears a finger past the edge it ends on, at ${width.round()} in $lang', (tester) async {
      await studio.open(tester, 'page=today&lang=$lang', width: width, height: height);
      final w = StintWords(StintLanguage.values.byName(lang));
      final key = tester.getRect(find.bySemanticsLabel(RegExp('^${w.openTheTalkIn('')}')).first);
      expect(find.byType(EditableText), findsNothing);
      await tester.tapAt(lang == 'ar' ? key.centerLeft + const Offset(2, 0) : key.centerRight - const Offset(2, 0));
      await settle(tester);
      expect(find.byType(EditableText), findsWidgets);
    });
  }

  testWidgets('a talk opened from Today slides in over it, and Today keeps its place in the bar till it is gone', (tester) async {
    await studio.open(tester, 'page=today');
    final bar = find.byType(GlassTabBar), before = tester.getTopLeft(bar);
    int chosen() => tester.widget<GlassTabBar>(bar).index;
    expect(chosen(), Place.tabs.indexOf(Place.today));
    tester.semantics.tap(control(RegExp('^${w.openTheTalkIn('')}')).first);
    await tester.pump();
    var frames = 0;
    for (; bar.evaluate().isNotEmpty && frames < 60; frames++) {
      expect(chosen(), Place.tabs.indexOf(Place.today), reason: 'frame $frames');
      expect(tester.getTopLeft(bar).dy, before.dy, reason: 'frame $frames');
      await tester.pump(const Duration(milliseconds: 16));
    }
    expect(frames, greaterThan(5), reason: 'it comes in over the page');
    await settle(tester);
    await press(tester, w.back);
    expect(chosen(), Place.tabs.indexOf(Place.projects));
  });

  testWidgets('a task opened from a chat or a project leads back to it', (tester) async {
    for (final page in ['chat&id=quill', 'project&id=guide']) {
      await studio.open(tester, 'page=$page');
      final before = words(tester), host = tester.widget<StudioScope>(find.byType(StudioScope).first).host.currentState!;
      await host.open(host.c.openTasks.first);
      await settle(tester);
      expect(words(tester), isNot(before));
      host.leaveTask();
      await settle(tester);
      expect(words(tester), before, reason: page);
    }
  });

  testWidgets("on a Mac a project's tasks, their titles and their count begin on one line, and the faces end where the numbers do", (tester) async {
    await studio.open(tester, 'page=today', width: 1440);
    tester.widget<StudioScope>(find.byType(StudioScope).first).host.currentState!
      ..roomViews['guide'] = RoomView.tasks
      ..openRoom('guide');
    await settle(tester);
    final title = find.text(w.taskStage(Stage.needsYou)).last, side = tester.getRect(title);
    final number = find.byElementPredicate(
      (e) => e.renderObject is RenderParagraph && (e.renderObject! as RenderParagraph).text.toPlainText() == '2' && (tester.getRect(find.byElementPredicate((o) => o == e)).center.dy - side.center.dy).abs() < 4,
    );
    expect(tester.getRect(find.textContaining(w.openTaskCount(0).substring(2)).first).left, moreOrLessEquals(side.left, epsilon: 1));
    expect(tester.getRect(find.byType(GiveTo).first).right, moreOrLessEquals(tester.getRect(number.last).right, epsilon: 1));
  }, variant: deviceAt(1440));

  testWidgets('on a narrow phone a chat says how things stand, whole', (tester) async {
    for (final width in [360.0, 402.0]) {
      await studio.open(tester, 'page=chat&id=pin&lang=es', width: width);
      const w = StintWords(StintLanguage.es);
      final c = tester.widget<StudioScope>(find.byType(StudioScope).first).host.currentState!;
      final state = find.textContaining(w.agentState(c.crew.stateOf('pin')));
      final RenderParagraph text = tester.renderObject(find.descendant(of: state, matching: find.byType(RichText)).first);
      expect(text.didExceedMaxLines || text.size.width + .5 < text.getMaxIntrinsicWidth(double.infinity), isFalse, reason: '$width');
    }
  });

  testWidgets("a project's hours and its budget stand whole in a narrow window", (tester) async {
    for (final lang in ['en', 'es', 'ar', 'zh']) {
      await studio.open(tester, 'page=projects&lang=$lang', width: 1024, height: 768);
      final c = tester.widget<StudioScope>(find.byType(StudioScope).first).host.currentState!.c;
      for (final plan in c.data.plans.values) {
        final figures = find.text(c.words.hoursOfBudget(c.minutesOn(plan.project), plan.budget));
        final RenderParagraph text = tester.renderObject(find.descendant(of: figures, matching: find.byType(RichText)));
        expect(text.didExceedMaxLines || text.size.width + .5 < text.getMaxIntrinsicWidth(double.infinity), isFalse, reason: '$lang, ${plan.project}');
      }
    }
  }, variant: deviceAt(1024));

  // The bar goes from edge to edge, as a Mac's does; what stands under it is in the middle of the page, where the timer is.
  for (final width in [1440.0, 1920.0, 2560.0]) {
    testWidgets('what stands on a page has its middle under the timer at ${width.round()}', (tester) async {
      for (final page in [
        ...['today', 'tasks', 'tasks&layout=list', 'detail', 'projects', 'team', 'time', 'report', 'settings'],
        ...['project&id=guide', 'chat&id=quill', 'chat&id=noor', 'chat&id=new'],
      ]) {
        await studio.open(tester, 'page=$page', width: width, height: 1100);
        final timer = tester.getRect(find.ancestor(of: find.bySemanticsLabel(RegExp('^${w.runningTimer}')).first, matching: find.byType(Glass)).first);
        final cards = find.byWidgetPredicate((part) => part is GlassCard || part is GlassListSection || part is GlassTable || part is GlassComposer || part is RawBoard);
        final sides = find.byWidgetPredicate((part) => part is StintPane && part.kind == StintPaneKind.side);
        final inspected = find.descendant(of: sides, matching: cards).evaluate().toSet();
        final all = [
          for (final part in cards.evaluate())
            if (!inspected.contains(part))
              if (tester.getRect(find.byElementPredicate((e) => e == part)) case final box when box.top > timer.bottom) box,
        ];
        expect(all, isNotEmpty, reason: page);
        final whole = all.reduce((a, b) => a.expandToInclude(b));
        expect(whole.center.dx, moreOrLessEquals(timer.center.dx, epsilon: 4), reason: '$page: $whole, the timer $timer');
      }
    });
  }

  // The timer stands in the bar between the page's name and its keys.
  for (final (width, page) in [
    for (final width in [1024.0, 1100.0, 1210.0, 1440.0, 1920.0])
      for (final page in ['today', 'tasks', 'project&id=guide', 'chat&id=quill', 'detail', 'tasks&layout=list']) (width, page),
  ]) {
    testWidgets('the timer keeps off the name and the keys of $page at ${width.round()}', (tester) async {
      await studio.open(tester, 'page=$page', width: width, height: 900);
      if (page.endsWith('list')) await press(tester, RegExp('^Edit the walking route'));
      final timer = tester.getRect(find.ancestor(of: find.bySemanticsLabel(RegExp('^${w.runningTimer}')).first, matching: find.byType(Glass)).first).inflate(4);
      for (final bar in find.byType(GlassNavigationBar).evaluate()) {
        final said = find.descendant(of: find.byWidget(bar.widget), matching: find.byType(Text));
        final keys = find.descendant(of: find.byWidget(bar.widget), matching: find.byType(GlassButtonGroup));
        for (final part in [...said.evaluate(), ...keys.evaluate()]) {
          final rect = tester.getRect(find.byWidget(part.widget).first);
          expect(rect.overlaps(timer), isFalse, reason: '${part.widget} $rect, the timer $timer');
        }
      }
    });
  }
}
