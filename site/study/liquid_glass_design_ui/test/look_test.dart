// What is this look's own: its sheets, its bar, and where things are heard and pressed.
import 'dart:math' as math;

import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoIcons;
import 'package:flutter/gestures.dart' show PointerDeviceKind, PointerScrollEvent;
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';
import 'package:liquid_glass_design_ui/src/lens.dart' show LensPane;
import 'package:stint_core/stint_core.dart';
import 'package:stint_core/studio.dart';
import 'package:ui_core/ui_core.dart' show RawBoard, RawToast;

import '../../stint_core/test/support/ends.dart';
import '../../stint_core/test/support/screen.dart';
import 'support/stint.dart';

void main() {
  const w = StintWords();
  // Few of these look at a picture or at the glass itself: those are drawn with it, and the first sheet all the same.
  final studio = StudioTester(stintPlain, loadFonts: loadFaces), drawn = StudioTester(stint, loadFonts: loadFaces);

  checkEnds(studio);
  checkFacesAtEnds(studio, card: find.byType(GlassListSection));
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
    await studio.open(tester, 'page=today', width: 1440, height: 900);
    final rings = find.ancestor(of: find.text('Proof the studio map').first, matching: find.byType(GlassFocusRing));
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

  testWidgets('on an iPad an opened task hides the places, and closed it brings them back', (tester) async {
    await studio.open(tester, 'page=tasks', width: 834, height: 1194);
    await press(tester, RegExp('^Send the materials list'));
    expect(words(tester), contains(w.taskDetail));
    expect(words(tester), isNot(contains(w.nameOf(Place.chats))));
    await press(tester, w.back);
    expect(words(tester), contains(w.nameOf(Place.chats)));
  });

  for (final width in [402.0, 834.0, 1440.0]) {
    testWidgets('the timer is on Today and on Time, and nowhere else, at ${width.round()}', (tester) async {
      for (final (page, there) in [('today', true), ('time', true), ('tasks', false), ('projects', false), ('project&id=guide', false), ('chat&id=quill', false), ('settings', false)]) {
        await studio.open(tester, 'page=$page', width: width, height: 1000);
        expect(words(tester).contains(w.stopTimer), there, reason: page);
      }
    }, variant: deviceAt(width));
  }

  testWidgets('a Mac\'s inspector goes and comes back with its key', (tester) async {
    await studio.open(tester, 'page=project&id=guide', width: 1440, height: 900);
    // Its name, which its sign has too.
    final title = find.text(w.aboutIt);
    expect(title, findsOneWidget);
    expect(words(tester), contains(w.editProject));
    // The sign stays where it is: pressed again it does the other thing.
    Offset sign() => tester.getCenter(find.byWidgetPredicate((widget) => widget is Icon && widget.icon?.codePoint == CupertinoIcons.sidebar_right.codePoint));
    final at = sign();
    await press(tester, w.aboutIt);
    expect(title, findsNothing);
    expect(words(tester), isNot(contains(w.editProject)));
    expect(sign(), offsetMoreOrLessEquals(at, epsilon: .5));
    await press(tester, w.aboutIt);
    expect(title, findsOneWidget);
    expect(sign(), offsetMoreOrLessEquals(at, epsilon: .5));
  });

  testWidgets('on a Mac the bar of the tasks switches, finds and narrows them down, in the order of its keys', (tester) async {
    await studio.open(tester, 'page=tasks', width: 1440, height: 900);
    final bar = find.byType(GlassNavigationBar);
    Finder inBar(Type type) => find.descendant(of: bar, matching: find.byType(type));
    expect(inBar(GlassSegmentedControl<Arrangement>), findsOneWidget);
    expect(find.byType(GlassSearchField), findsOneWidget);
    expect(inBar(GlassSearchField), findsOneWidget);
    // One search beside another says nothing.
    expect(words(tester), isNot(contains(w.searchOrAsk)));

    bool on(Finder part) => tester.getRect(part).inflate(2).contains(FocusManager.instance.primaryFocus!.rect.center);
    await tester.tap(inBar(EditableText));
    await settle(tester);
    expect(on(inBar(GlassSearchField)), isTrue);
    for (final part in [inBar(GlassButtonGroup).at(0), inBar(GlassButtonGroup).at(1)]) {
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await settle(tester);
      expect(on(part), isTrue);
    }

    await tester.enterText(inBar(EditableText), 'materials');
    await settle(tester);
    expect(find.text('Send the materials list'), findsOneWidget);
    expect(find.text('Hang the courtyard signs'), findsNothing);
    await tester.enterText(inBar(EditableText), '');
    await settle(tester);

    GlassBarItem filters() => tester.widget<GlassButtonGroup>(inBar(GlassButtonGroup).first).items.single;
    expect(filters().selected, isFalse);
    await press(tester, w.filters);
    expect(words(tester), contains(w.project));
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await settle(tester);

    await press(tester, w.arrangementName(Arrangement.list));
    expect(find.byType(RawBoard<Task>), findsNothing);
    expect(inBar(GlassSegmentedControl<Arrangement>), findsOneWidget);
    await studio.open(tester, 'page=tasks&layout=list&status=done', width: 1440, height: 900);
    expect(filters().selected, isTrue);
  }, variant: deviceAt(1440));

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
    // The key for a new one is in the bar, before the search, and no line stands over them.
    expect(find.textContaining(w.openTaskCount(0).substring(2)), findsNothing);
    final keys = tester.widgetList<GlassButtonGroup>(find.descendant(of: find.byType(GlassNavigationBar).first, matching: find.byType(GlassButtonGroup)));
    expect([for (final key in keys) for (final item in key.items) item.semanticLabel], [w.newTask, w.searchOrAsk]);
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

  // What stands in a page's bar: its name, its switch, and its keys.
  (Rect, Rect?, List<Rect>) barOf(WidgetTester tester) {
    final bar = find.byType(GlassNavigationBar).first;
    Iterable<Rect> rects(bool Function(Widget part) like) sync* {
      for (final part in find.descendant(of: bar, matching: find.byWidgetPredicate(like)).evaluate()) {
        yield tester.getRect(find.byElementPredicate((e) => e == part));
      }
    }

    final name = find.descendant(of: bar, matching: find.byWidgetPredicate((part) => part is Semantics && (part.properties.header ?? false)));
    return (
      tester.getRect(find.descendant(of: name, matching: find.byType(Text)).first),
      rects((part) => part is GlassSegmentedControl).firstOrNull,
      rects((part) => part is GlassButtonGroup || part is GlassSearchField).toList(),
    );
  }

  // A Mac's bar stands over its page: its name over where the page begins, its keys over where that ends, and its switch over the middle.
  for (final width in [1440.0, 1920.0, 2560.0]) {
    testWidgets('the bar stands over what is on the page at ${width.round()}', (tester) async {
      // The board takes a few points more on both sides, for the shadow of a card that is carried.
      for (final page in [
        ...['today', 'tasks', 'tasks&layout=list', 'detail', 'projects', 'team', 'time', 'report', 'settings'],
        ...['project&id=guide', 'chat&id=quill', 'chat&id=noor', 'chat&id=new'],
      ]) {
        await studio.open(tester, 'page=$page', width: width, height: 1100);
        final (name, middle, keys) = barOf(tester);
        final cards = find.byWidgetPredicate((part) => part is GlassCard || part is GlassListSection || part is GlassTable || part is GlassComposer || part is RawBoard);
        final sides = find.byWidgetPredicate((part) => part is StintPane && part.kind == StintPaneKind.side);
        final inspected = find.descendant(of: sides, matching: cards).evaluate().toSet();
        final all = [
          for (final part in cards.evaluate())
            if (!inspected.contains(part))
              if (tester.getRect(find.byElementPredicate((e) => e == part)) case final box when box.top > name.bottom) box,
        ];
        expect(all, isNotEmpty, reason: page);
        final whole = all.reduce((a, b) => a.expandToInclude(b));
        expect(name.left, moreOrLessEquals(whole.left, epsilon: page == 'tasks' ? 4 : 1), reason: '$page: $whole, the name $name');
        if (middle != null) expect(middle.center.dx, moreOrLessEquals(whole.center.dx, epsilon: 2), reason: '$page: $whole, the switch $middle');
        if (keys.isNotEmpty) {
          expect(keys.map((key) => key.right).reduce(math.max), moreOrLessEquals(whole.right, epsilon: page == 'tasks' ? 4 : 1), reason: '$page: $whole, the keys $keys');
        }
      }
    }, variant: deviceAt(width));
  }

  // What is chosen in [bar] has its mark run to it from the one before, whatever else changes with the page.
  Future<void> marksRun(WidgetTester tester, Finder bar, List<String> names) async {
    final pane = find.descendant(of: bar, matching: find.byType(LensPane));
    double? mark() => pane.evaluate().isEmpty ? null : tester.getRect(pane.first).left + tester.widget<LensPane>(pane.first).motion.middle;
    for (final name in names) {
      final from = mark()!, way = <double?>[];
      await tester.tap(find.descendant(of: bar, matching: find.text(name)).first, warnIfMissed: false);
      for (var i = 0; i < 50; i++) {
        await tester.pump(const Duration(milliseconds: 16));
        way.add(mark());
      }
      await settle(tester);
      final to = mark()!;
      expect((to - from).abs(), greaterThan(20), reason: 'to $name');
      bool between(double? at) => at != null && (at - from) / (to - from) > .15 && (at - from) / (to - from) < .85;
      expect(way.where(between), isNotEmpty, reason: 'to $name: from $from to $to by $way');
    }
  }

  for (final width in [402.0, 834.0]) {
    testWidgets('the mark of the places runs from one to the next at ${width.round()}, with the timer over them or without', (tester) async {
      await drawn.open(tester, 'page=today', width: width, height: width == 402 ? 874 : 1194);
      await marksRun(tester, find.byType(GlassTabBar), [for (final place in [Place.tasks, Place.today, Place.time, Place.projects, Place.chats]) w.nameOf(place)]);
    });
  }

  testWidgets('a notice goes along as the timer under it comes and goes with the pages', (tester) async {
    await studio.open(tester, 'page=today', width: 402, height: 874);
    // The app's own has the whole window; this is the one of the pages.
    tester.state<GlassToasterState>(find.byType(GlassToaster).last).show(const RawToast(message: 'Saved'));
    await settle(tester);
    double foot() => tester.getRect(find.text('Saved')).bottom;
    for (final place in [Place.tasks, Place.today]) {
      final from = foot(), way = <double>[];
      await tester.tap(find.descendant(of: find.byType(GlassTabBar), matching: find.text(w.nameOf(place))).first);
      for (var i = 0; i < 40; i++) {
        await tester.pump(const Duration(milliseconds: 16));
        way.add(foot());
      }
      expect((foot() - from).abs(), closeTo(56, 1));
      expect(way.where((at) => (at - from).abs() > 5 && (at - foot()).abs() > 5), isNotEmpty, reason: 'from $from by $way');
    }
  });

  testWidgets('the mark of the switch in a Mac\'s bar runs from one view to the next', (tester) async {
    final bar = find.descendant(of: find.byType(GlassNavigationBar).first, matching: find.byWidgetPredicate((part) => part is GlassSegmentedControl));
    await drawn.open(tester, 'page=project&id=guide', width: 1440, height: 900);
    await marksRun(tester, bar, [w.tasks, w.files, w.talk]);
    await drawn.open(tester, 'page=tasks', width: 1440, height: 900);
    await marksRun(tester, bar, [w.arrangementName(Arrangement.list), w.arrangementName(Arrangement.board)]);
    await drawn.open(tester, 'page=time', width: 1440, height: 900);
    await marksRun(tester, bar, [w.report, w.timesheet]);
    await drawn.open(tester, 'page=projects', width: 1440, height: 900);
    await marksRun(tester, bar, [w.team, w.projects]);
  }, variant: deviceAt(1440));

  testWidgets('the search of the tasks keeps what is written and the keyboard as the board becomes a list', (tester) async {
    await studio.open(tester, 'page=tasks', width: 1440, height: 900);
    final field = find.descendant(of: find.byType(GlassNavigationBar).first, matching: find.byType(EditableText));
    await tester.tap(field);
    await settle(tester);
    await tester.enterText(field, 'map');
    await settle(tester);
    final state = tester.state(field);
    await press(tester, w.arrangementName(Arrangement.list));
    expect(tester.state(field), same(state));
    expect(tester.widget<EditableText>(field).controller.text, 'map');
  }, variant: deviceAt(1440));

  testWidgets('a key of a Mac\'s bar has its name under it for a mouse that rests on it', (tester) async {
    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await mouse.addPointer(location: const Offset(700, 600));
    addTearDown(mouse.removePointer);
    for (final (page, names) in [
      ('tasks', [w.filters, w.newTask]),
      ('today', [w.startNew, w.searchOrAsk]),
      ('project&id=guide', [w.searchOrAsk, w.editProject, w.aboutIt]),
    ]) {
      await studio.open(tester, 'page=$page', width: 1440, height: 900);
      for (final name in names) {
        final key = tester.getRect(find.byWidgetPredicate((part) => part is GlassTooltip && part.message == name));
        await mouse.moveTo(key.center);
        await tester.pump(const Duration(seconds: 2));
        await settle(tester);
        // The one in the page's line is the panel's own name.
        final tip = [for (final said in find.text(name).evaluate()) tester.getRect(find.byElementPredicate((e) => e == said))].firstWhere((at) => at.top > key.center.dy);
        // It begins at the pointer, or ends near the window's end.
        expect(tip.left < key.right + 24 && tip.right > key.left - 24, isTrue, reason: '$page: $name at $tip, its key at $key');
        await mouse.moveTo(const Offset(700, 600));
        await settle(tester);
      }
    }
  }, variant: deviceAt(1440));

  testWidgets('with a Mac\'s sizes nothing shows through a page\'s title as the page scrolls', (tester) async {
    for (final page in ['tasks&layout=list', 'today', 'time', 'project&id=guide']) {
      await drawn.open(tester, 'page=$page', width: 1440, height: 500);
      await tester.sendEventToBinding(const PointerScrollEvent(position: Offset(800, 300), scrollDelta: Offset(0, 147)));
      await settle(tester);
      // Over the second line, and well clear of the switch, which has a shadow of its own.
      final (name, _, _) = barOf(tester);
      final beside = Rect.fromLTRB(name.right + 4, 4, name.right + 124, name.bottom - 1);
      final colors = colorsIn(await pictured(tester), beside).toSet();
      expect(colors, hasLength(1), reason: page);
    }
  }, variant: deviceAt(1440));

  for (final (width, lang) in [
    for (final width in [1024.0, 1100.0, 1210.0, 1440.0])
      for (final lang in ['en', 'es', 'ar']) (width, lang),
  ]) {
    testWidgets('the name, the switch and the keys of a bar keep off each other at ${width.round()} in $lang', (tester) async {
      for (final page in ['today', 'tasks', 'tasks&layout=list', 'time', 'projects', 'project&id=guide', 'chat&id=quill', 'detail']) {
        await studio.open(tester, 'page=$page&lang=$lang', width: width, height: 900);
        final (name, middle, keys) = barOf(tester);
        final parts = [name, ?middle, ...keys];
        for (final (i, one) in parts.indexed) {
          for (final other in parts.skip(i + 1)) {
            expect(one.inflate(3).overlaps(other), isFalse, reason: '$page: $one and $other');
          }
        }
        if (middle != null) expect(middle.top, lessThan(32), reason: '$page: in the bar');
      }
    }, variant: deviceAt(width));
  }
}
