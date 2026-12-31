import 'dart:ui' show PointerDeviceKind, Tristate;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stint_core/stint_core.dart';
import 'package:stint_core/studio.dart';
import 'package:ui_core/ui_core.dart' show RawFollowEnd, RawMotion;

import 'figures.dart';
import 'screen.dart';

// Everybody's name, as a screen reader says it.
final _everyName = {
  for (final person in team) person.name.inLanguage(StintLanguage.en),
  for (final agent in agents) agent.name,
};

/// Walks what people and agents do together in Stint: a question answered, a
/// chat, a project and a task begun, a task given to an agent, the board, a
/// phone's stages, and all of it in every language and size.
void checkCrew({
  required Widget Function(StintLaunch launch, StintRepository repository) app,
  required Future<void> Function() loadFonts,

  /// Whether a form's button sleeps until the form has what it can't do
  /// without ([StudioKit.until]).
  bool sleeps = false,
}) {
  const w = StintWords();
  final studio = StudioTester(app, loadFonts: loadFonts);
  const phone = 402.0, desktop = 1440.0;

  Task taskOf(StintRepository kept, String id) =>
      kept.snapshot.tasks.firstWhere((t) => t.id == id);
  Task seed(String title) => seedTasks().firstWhere((t) => t.title.$1 == title);

  // Every page there is, and what opens over them.
  const pages = [
    'today',
    'tasks',
    'tasks&layout=list',
    'detail',
    'comments',
    'time',
    'report',
    'projects',
    'team',
    'project&id=guide',
    'project&id=workshops',
    'chats',
    'chat&id=quill',
    'chat&id=tally',
    'chat&id=pin',
    'chat&id=noor',
    'chat&id=chat-1',
    'chat&id=new',
    'settings',
  ];
  // A project's own tabs, not the places of the same name.
  Pattern tab(StintWords w, String name) =>
      RegExp('^${RegExp.escape(name)}(\$|[,،]|\n)');
  List<(String page, List<Pattern> presses)> opened(StintWords w) => [
    ('today', [w.startNew]),
    ('today', [w.startNew, w.aProject]),
    ('today', [starting(w.searchOrAsk)]),
    ('today', [w.sendNow]),
    ('tasks', [starting(w.filters)]),
    ('tasks', [w.newTask]),
    ('project&id=guide', [tab(w, w.tasks)]),
    ('project&id=guide', [starting(w.files)]),
    ('project&id=guide', [w.editProject]),
    ('chat&id=pin', [starting(w.aboutIt)]),
    ('chat&id=noor', [starting(w.aboutIt)]),
    ('chat&id=pin', [w.more]),
    ('time', [w.addEntry]),
    ('settings', [w.takeTour]),
  ];

  for (final width in [phone, 834.0, desktop, 1920.0]) {
    for (final (name, options) in [
      ('English', ''),
      ('English at 200%', '&scale=2'),
      ('Arabic, dark, at 200%', '&lang=ar&theme=night&scale=2'),
      ('Spanish at 150%', '&lang=es&scale=1.5'),
      ('Chinese, compact', '&lang=zh&density=compact'),
    ]) {
      testWidgets('every page fits ${width.round()}, $name', (tester) async {
        final own = StintWords(
          StintLaunch.fromUri(Uri.parse('?x$options')).language,
        );
        for (final page in pages) {
          await studio.open(tester, 'page=$page$options', width: width);
          fits(tester, page);
        }
        for (final (page, presses) in opened(own)) {
          await studio.open(tester, 'page=$page$options', width: width);
          for (final name in presses) {
            // Some of it stands open on a wide window, or on a tab of its own
            // on a phone.
            if (control(name).evaluate().isEmpty) break;
            await press(tester, name);
            fits(tester, '$page, $name');
          }
        }
      });
    }
  }

  testWidgets('a name keeps its words whole beside its control', (
    tester,
  ) async {
    Future<void> whole(String page) async {
      final names = find.descendant(
        of: find.byType(NameAndControl),
        matching: find.byWidgetPredicate(
          (widget) => widget is Text && widget.data != null,
        ),
      );
      final lines = {
        for (final line in tester.widgetList<NameAndControl>(
          find.byType(NameAndControl),
        ))
          line.name,
      };
      // A look with rows of its own for them: every word on the page.
      final own = lines.isEmpty;
      final said = own
          ? find.byWidgetPredicate(
              (widget) => widget is Text && widget.data != null,
            )
          : names;
      expect(said, findsWidgets, reason: page);
      for (final element in said.evaluate()) {
        final name = (element.widget as Text).data!;
        if (!own && !lines.contains(name)) continue;
        final words = tester.renderObject<RenderParagraph>(
          find.descendant(
            of: find.byElementPredicate((e) => e == element),
            matching: find.byType(RichText),
          ),
        );
        for (final word in RegExp(r'\S+').allMatches(name)) {
          final tops = {
            for (final box in words.getBoxesForSelection(
              TextSelection(baseOffset: word.start, extentOffset: word.end),
            ))
              box.top.round(),
          };
          expect(tops, hasLength(1), reason: '$page: "${word[0]}" in "$name"');
        }
      }
    }

    await studio.open(tester, 'page=settings&scale=2', width: phone);
    await whole('settings');
    await studio.open(tester, 'page=chat&id=pin&scale=2', width: phone);
    await press(tester, starting(w.aboutIt));
    await whole('chat&id=pin');
  });

  for (final width in [834.0, desktop]) {
    testWidgets("a talk's suggestions stand in its column, ${width.round()}", (
      tester,
    ) async {
      // Large text: at its own size the row has room.
      for (final page in ['chat&id=quill', 'project&id=guide']) {
        final kept = await studio.open(
          tester,
          'page=$page&scale=2',
          width: width,
          height: 1200,
        );
        final model = StintController(kept)..data = kept.snapshot;
        final talk = tester.widget<TalkView>(find.byType(TalkView)).talk;
        final offers = [
          for (final offer in model.crew.offersIn(talk)) w.text(offer.text),
        ];
        model.dispose();
        expect(offers, isNotEmpty);
        final column = tester.getRect(find.byType(TalkColumn).last);
        for (final offer in offers) {
          expect(drawn(offer).hitTestable(), findsOne, reason: offer);
          final place = tester.getRect(drawn(offer));
          expect(place.left, greaterThanOrEqualTo(column.left), reason: offer);
          expect(place.right, lessThanOrEqualTo(column.right), reason: offer);
        }
      }
    });
  }

  testWidgets('what one writes pushes a short talk up, and nothing jumps', (
    tester,
  ) async {
    await studio.open(tester, 'page=chat&id=tally', width: 834, height: 2400);
    final talk = tester.widget<TalkView>(find.byType(TalkView)).talk;
    final said = find.byKey(ObjectKey(talk.messages.last));
    double top() => tester.getTopLeft(said).dy;
    final before = top();
    expect(before, greaterThan(600));
    await tester.enterText(find.byType(EditableText).last, 'On the map now.');
    await settle(tester);
    final written = top();
    tester.semantics.tap(control(starting(w.send)).last);
    await tester.pump();
    final list = tester.widget<RawFollowEnd>(find.byType(RawFollowEnd));
    final slides = list.motion != RawMotion.none;
    if (slides) expect(top(), greaterThan(written - 8));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 16));
    final onItsWay = top();
    await settle(tester);
    expect(top(), lessThan(written - 30));
    if (slides) expect(onItsWay, inExclusiveRange(top(), written));
    await letWork(tester);
  });

  testWidgets('a short talk only goes up as an agent begins', (tester) async {
    await studio.open(tester, 'page=chat', width: phone);
    final talk = tester.widget<TalkView>(find.byType(TalkView)).talk;
    final said = find.byKey(ObjectKey(talk.messages.last));
    double top() => tester.getTopLeft(said).dy;
    await tester.enterText(find.byType(EditableText).last, 'On the map now.');
    await settle(tester);
    tester.semantics.tap(control(starting(w.send)).last);
    // The offers over the field go as the agent begins, half a second later.
    var before = top();
    for (var frame = 0; frame < 60; frame++) {
      await tester.pump(const Duration(milliseconds: 16));
      expect(top(), lessThan(before + 1), reason: 'frame $frame');
      before = top();
    }
    await letWork(tester);
  });

  for (final scale in [1, 2]) {
    testWidgets('no figure is cut where hours are counted, letters ${scale}x', (
      tester,
    ) async {
      final cut = <String>[];
      for (final language in ['en', 'es', 'zh', 'ar']) {
        for (final page in ['today', 'time', 'report']) {
          await studio.open(
            tester,
            'page=$page&lang=$language&scale=$scale',
            width: phone,
            height: 3200,
          );
          cut.addAll([
            for (final line in cutFigures(tester).toSet())
              '$language, $page: $line',
          ]);
        }
      }
      expect(cut, isEmpty, reason: cut.join('\n'));
    });
  }

  testWidgets('figures beside each other are of one size', (tester) async {
    for (final language in ['en', 'es', 'zh', 'ar']) {
      final said = StintWords(
        StintLaunch.fromUri(Uri.parse('?lang=$language')).language,
      );
      final kept = await studio.open(
        tester,
        'page=report&lang=$language',
        width: phone,
      );
      final model = StintController(kept)..data = kept.snapshot;
      final week = tester.widget<WeekReport>(find.byType(WeekReport)).week;
      String hours(Iterable<String> who) => said.duration(
        who
            .expand((id) => model.crew.byProject(id, week: week))
            .fold(0, (sum, project) => sum + project.$2),
      );
      final high = [
        for (final figure in [
          hours([for (final person in team) person.id]),
          hours([for (final agent in agents) agent.id]),
        ])
          drawnHigh(tester, figure).first,
      ];
      model.dispose();
      expect(
        high.last,
        moreOrLessEquals(high.first, epsilon: .1),
        reason: '$language: $high',
      );
    }
  });

  testWidgets('a name is said once where its picture stands beside it', (
    tester,
  ) async {
    final twice = <String>{};
    for (final width in [phone, desktop]) {
      for (final page in [
        'today',
        'project&id=guide',
        'team',
        'report',
        'chats',
        'chat&id=quill',
        'chat&id=noor',
        'chat&id=chat-1',
        'settings',
      ]) {
        await studio.open(tester, 'page=$page', width: width);
        void hear(String where) {
          // Whom the picture just before shows.
          String? shown;
          for (final node in heard(tester)) {
            final data = node.getSemanticsData(), said = data.label.trim();
            final parts = said.split(RegExp(r'\n|, '));
            for (final (at, part) in parts.indexed.skip(1)) {
              if (parts.take(at).contains(part) && _everyName.contains(part)) {
                twice.add('$where at ${width.round()}: $said');
              }
            }
            if (shown != null && '$shown '.startsWith('${parts.first} ')) {
              twice.add('$where at ${width.round()}: $shown, $said');
            }
            shown = data.flagsCollection.isImage && _everyName.contains(said)
                ? said
                : null;
          }
        }

        hear(page);
        if (control(starting(w.aboutIt)).evaluate().isEmpty) continue;
        await press(tester, starting(w.aboutIt));
        hear('$page, ${w.aboutIt}');
      }
    }
    expect(twice, isEmpty, reason: twice.join('\n'));
  });

  testWidgets('each project and the way to all of them have their own sign', (
    tester,
  ) async {
    await studio.open(tester, 'page=today', width: desktop, height: 1000);
    // Not every edition's side names them.
    final all = drawn(w.allProjects);
    if (all.evaluate().isEmpty) return;
    final picture = await pictured(tester);
    final edge = tester.getRect(all.first);
    final signs = <String, List<Color>>{};
    for (final name in [
      for (final project in projects) project.name.inLanguage(w.language),
      w.allProjects,
    ]) {
      for (final row in drawn(name).evaluate()) {
        final words = tester.getRect(find.byElementPredicate((e) => e == row));
        // A name in the page, not in the side.
        if ((words.left - edge.left).abs() > 2) continue;
        signs[name] = colorsIn(
          picture,
          Rect.fromLTRB(
            words.left - 36,
            words.center.dy.roundToDouble() - 12,
            words.left - 2,
            words.center.dy.roundToDouble() + 12,
          ),
        );
      }
    }
    var pairs = 0;
    final same = <String>[];
    for (final (at, one) in signs.entries.indexed) {
      for (final other in signs.entries.skip(at + 1)) {
        pairs++;
        final apart = [
          for (final (dot, color) in one.value.indexed)
            if (other.value[dot] case final there
                when (color.r - there.r).abs() +
                        (color.g - there.g).abs() +
                        (color.b - there.b).abs() >
                    .2)
              dot,
        ];
        if (apart.length < 8) same.add('${one.key} and ${other.key}');
      }
    }
    // Nor has every side signs.
    if (same.length == pairs) return;
    expect(same, isEmpty, reason: 'One sign for $same');
  });

  testWidgets("the letters of a person's picture can be read", (tester) async {
    final pale = <String>[];
    var seen = 0;
    for (final theme in ['day', 'night']) {
      await studio.open(
        tester,
        'page=team&theme=$theme',
        width: phone,
        height: 1700,
      );
      final picture = await pictured(tester);
      for (final person in team) {
        final letters = initialsOf(
          w.avatarName(person.name.inLanguage(w.language)),
        );
        for (final face in drawn(letters).evaluate().take(1)) {
          seen++;
          final box = tester.getRect(find.byElementPredicate((e) => e == face));
          final colors = colorsIn(picture, box), often = <Color, int>{};
          for (final color in colors) {
            often[color] = (often[color] ?? 0) + 1;
          }
          final ground = often.entries
              .reduce((a, b) => b.value > a.value ? b : a)
              .key;
          double reads(Color ink) {
            final (a, b) = (ink.computeLuminance(), ground.computeLuminance());
            return a > b ? (a + .05) / (b + .05) : (b + .05) / (a + .05);
          }

          final best = colors.map(reads).fold(0.0, (a, b) => a > b ? a : b);
          if (best < 3) {
            pale.add('$letters, $theme: ${best.toStringAsFixed(1)}:1');
          }
        }
      }
    }
    expect(pale, isEmpty, reason: '$pale of $seen');
  });

  for (final language in ['ar', 'zh', 'es']) {
    testWidgets('nothing is said in English in $language', (tester) async {
      final own = StintWords(
        StintLaunch.fromUri(Uri.parse('?lang=$language')).language,
      );
      // Names that stay as they are.
      final names = RegExp(
        r'\b(Stint|Quill|Tally|Pin|ST-\d+|ID|English|Español|Control|Command|'
        r'Ctrl|Cmd|Alt|PDF|HEIC|KB|MB|Pasarela, 200 m|'
        r'Ranunculus ficaria|Ficaria verna|Epilobium angustifolium|'
        r'Chamaenerion angustifolium|Polygonum amphibium|Persicaria amphibia)\b'
        r'|\.(png|jpe?g|heic|pdf)\b|_v\d',
        caseSensitive: false,
      );
      // Spanish is told from English by words only English has.
      final english = language == 'es'
          ? RegExp(
              r'.*\b(the|and|of|to|is|with|for|your|you|task|tasks|open|close|'
              r'more|send|message|page|week|play|pause|unread|working|back|'
              r'select|attach|search|sort|tab|next|previous|remove)\b.*',
              caseSensitive: false,
            )
          : RegExp('.*[A-Za-z]{2,}.*');
      final said = <String>{};
      void hear(String where) => said.addAll([
        for (final line in english.allMatches(
          words(tester).replaceAll(names, ''),
        ))
          '$where: ${line[0]}',
      ]);
      for (final width in [phone, desktop]) {
        for (final page in pages) {
          await studio.open(tester, 'page=$page&lang=$language', width: width);
          hear(page);
        }
        for (final (page, presses) in opened(own)) {
          await studio.open(tester, 'page=$page&lang=$language', width: width);
          for (final name in presses) {
            if (control(name).evaluate().isEmpty) break;
            await press(tester, name);
            hear('$page, $name');
          }
        }
      }
      expect(said, isEmpty, reason: said.join('\n'));
    });
  }

  for (final width in [phone, desktop]) {
    final at = 'at ${width.round()}';

    testWidgets('a question is answered on Today, and taken back, $at', (
      tester,
    ) async {
      final kept = await studio.open(tester, 'page=today', width: width);
      final asks = w.questionOn(CardKind.names);
      expect(words(tester), contains(asks));
      await ask(tester, asks);
      await press(tester, w.keep);
      expect(words(tester), isNot(contains(asks)));
      expect(words(tester), contains(w.newNamesStay));
      expect(taskOf(kept, 'ST-142').done, isTrue);
      await press(tester, w.undo);
      expect(words(tester), contains(asks));
      expect(taskOf(kept, 'ST-142').done, isFalse);
    });

    testWidgets('and in its talk, where the answer stays, $at', (tester) async {
      // Tall enough for the whole talk.
      final kept = await studio.open(
        tester,
        'page=project&id=guide',
        width: width,
        height: 2400,
      );
      await press(tester, w.putBack);
      expect(words(tester), contains(w.oldNamesBack));
      expect(control(w.putBack), findsNothing);
      await press(tester, w.undo);
      expect(control(w.putBack), findsOne);
      expect(words(tester), isNot(contains(w.oldNamesBack)));
      expect(taskOf(kept, 'ST-142').done, isFalse);
    });

    testWidgets('a chat is begun from New, and the agent answers, $at', (
      tester,
    ) async {
      await studio.open(tester, 'page=today', width: width, height: 1000);
      await begin(tester, w, w.newChat, w.aChat);
      await press(tester, w.text(tally.good.first.$2));
      await letWork(tester);
      expect(words(tester), contains(w.thisWeekSoFar));
      // What it did unfolds under its answer.
      final before = words(tester);
      await press(tester, starting('Worked'));
      expect(words(tester).length, greaterThan(before.length));
    });

    testWidgets('a first line is for whom it names, and stays until it is '
        'for somebody, $at', (tester) async {
      await studio.open(tester, 'page=chat&id=new', width: width, height: 1000);
      final field = find.descendant(
        of: find.byType(Writing),
        matching: find.byType(EditableText),
      );
      await tester.enterText(field, 'Is the table free?');
      await settle(tester);
      await press(tester, starting(w.send));
      expect(words(tester), contains(w.toMissing));
      expect(
        tester.widget<EditableText>(field).controller.text,
        'Is the table free?',
      );
      await tester.enterText(field, '@No');
      await settle(tester);
      await press(tester, starting('Noor'));
      await press(tester, starting(w.send));
      final talk = tester.widget<TalkView>(find.byType(TalkView)).talk;
      expect(talk.members, ['noor']);
      await letWork(tester);
    });

    testWidgets('whoever writes a first line goes on writing, $at', (
      tester,
    ) async {
      await studio.open(tester, 'page=chat&id=new', width: width, height: 1000);
      Finder field() => find.descendant(
        of: find.byType(Writing).last,
        matching: find.byType(EditableText),
      );
      // A name in the text says whom it is for.
      await tester.tap(field());
      tester.testTextInput.enterText('@No');
      await settle(tester);
      await press(tester, starting('Noor'));
      await press(tester, starting(w.send));
      final talk = tester.widget<TalkView>(find.byType(TalkView)).talk;
      expect(talk.members, ['noor']);
      expect(tester.testTextInput.isVisible, isTrue);
      tester.testTextInput.enterText('And the map?');
      await settle(tester);
      final now = tester.widget<EditableText>(field());
      expect(now.focusNode.hasFocus, isTrue);
      expect(now.controller.text, 'And the map?');
      await letWork(tester);
    });

    testWidgets('a project is begun, with a plan by Pin, $at', (tester) async {
      final kept = await studio.open(
        tester,
        'page=today',
        width: width,
        height: 1200,
      );
      final before = kept.snapshot.tasks.length;
      await begin(tester, w, w.newProject, w.aProject);
      if (sleeps) {
        // Without a name it can't be made; with one it says what is missing.
        expect(asleep(tester, w.createProject), isTrue);
        await write(tester, w.name, 'River walk leaflet');
        await press(tester, w.createProject);
      } else {
        // Empty, it says what is missing.
        await press(tester, w.createProject);
        expect(words(tester), contains(w.projectNameMissing));
      }
      expect(words(tester), contains(w.clientMissing));
      await write(tester, w.name, 'River walk leaflet');
      await press(tester, starting(w.client));
      await choose(tester, starting('Riverside'));
      await write(tester, w.budget, '40');
      await press(tester, w.createProject);
      expect(words(tester), contains(w.projectReady('River walk leaflet')));
      await letWork(tester);
      await press(tester, w.addTasks(5));
      expect(words(tester), contains(w.tasksAdded(5)));
      expect(kept.snapshot.tasks, hasLength(before + 5));
      await press(tester, w.undo);
      expect(kept.snapshot.tasks, hasLength(before));
    });

    testWidgets('a task is begun, and left unsaved it asks first, $at', (
      tester,
    ) async {
      final kept = await studio.open(tester, 'page=tasks', width: width);
      final before = kept.snapshot.tasks.length;
      await begin(tester, w, w.newTask, w.aTask);
      await write(tester, w.title, 'Hang the guide proofs');
      await tester.binding.handlePopRoute();
      await settle(tester);
      expect(words(tester), contains(w.leaveMessage));
      await press(tester, w.cancel);
      expect(words(tester), isNot(contains(w.leaveMessage)));
      await press(tester, w.createTask);
      expect(kept.snapshot.tasks, hasLength(before + 1));
      expect(kept.snapshot.tasks.last.title.$1, 'Hang the guide proofs');
    });

    testWidgets('a task there keeps what is changed by itself, $at', (
      tester,
    ) async {
      final kept = await studio.open(tester, 'page=detail', width: width);
      await write(tester, w.title, 'Hang the courtyard map');
      // It outlives a change of the window's width.
      studio.resize(tester, width == phone ? desktop : phone);
      await settle(tester);
      expect(taskOf(kept, 'ST-101').title.$1, 'Hang the courtyard map');
      expect(words(tester), contains('Hang the courtyard map'));
      // An empty title can't be kept: it stays what it was.
      await write(tester, w.title, '');
      await tester.binding.handlePopRoute();
      await settle(tester);
      expect(taskOf(kept, 'ST-101').title.$1, 'Hang the courtyard map');
    });

    testWidgets('a title just typed is kept however its task is left, $at', (
      tester,
    ) async {
      final ways = <String, Future<void> Function(StudioHost host)>{
        'the key that closes it': (_) =>
            press(tester, width == phone ? w.back : w.close),
        'Escape': (_) => tester.sendKeyEvent(LogicalKeyboardKey.escape),
        'the way back': (_) => tester.binding.handlePopRoute(),
        'a place': (host) => host.go(Place.time),
        'another task': (host) => host.open(
          host.c.data.tasks.firstWhere((task) => task.id == 'ST-106'),
        ),
        'Done': (_) => press(tester, w.complete),
      };
      for (final MapEntry(key: way, value: leave) in ways.entries) {
        final kept = await studio.open(tester, 'page=detail', width: width);
        final title = 'Hang the courtyard map, $way';
        await write(tester, w.title, title);
        // Sooner than it is kept by itself.
        expect(taskOf(kept, 'ST-101').title.$1, isNot(title));
        await leave(
          tester
              .widget<StudioScope>(find.byType(StudioScope).first)
              .host
              .currentState!,
        );
        await settle(tester);
        expect(taskOf(kept, 'ST-101').title.$1, title, reason: way);
      }
    });

    testWidgets('a task given to an agent comes back with a question, $at', (
      tester,
    ) async {
      final given = seedTasks().firstWhere((t) => t.id == 'ST-106');
      final kept = await studio.open(
        tester,
        'page=tasks&layout=list',
        width: width,
        height: 3000,
      );
      // The key at the height of its row.
      final row = placeOf(control(starting(given.title.$1)).evaluate().last);
      final person = w.text(
        team.firstWhere((p) => p.id == given.assignee).name,
      );
      final key = control(w.whoDoesIt(person)).evaluate().firstWhere(
        (node) => (placeOf(node).center.dy - row.center.dy).abs() < 20,
      );
      tester.semantics.tap(find.semantics.byPredicate((n) => n == key));
      await settle(tester);
      await press(tester, 'Quill');
      expect(taskOf(kept, given.id).assignee, 'quill');
      await letWork(tester);
      // Its question waits on Today.
      await press(tester, starting(w.nameOf(Place.today)));
      final model = StintController(kept)..data = kept.snapshot;
      final accept = model.crew.outcomeOf(given).button;
      model.dispose();
      await press(tester, w.text(accept));
      expect(taskOf(kept, given.id).done, isTrue);
      await press(tester, w.undo);
      expect(taskOf(kept, given.id).done, isFalse);
    });

    testWidgets('the files are slid to the printer, $at', (tester) async {
      final kept = await studio.open(
        tester,
        'page=today',
        width: width,
        height: 1200,
      );
      await press(tester, w.sendNow);
      final track = placeOf(control(starting(w.slideToSend)).evaluate().last);
      Future<void> slide(double by) async {
        final finger = await tester.startGesture(
          track.centerLeft + const Offset(24, 0),
        );
        for (var step = 0; step < 20; step++) {
          await finger.moveBy(Offset(by / 20, 0));
          await tester.pump(const Duration(milliseconds: 16));
        }
        await finger.up();
        await settle(tester);
      }

      // Half the way is not enough.
      await slide(track.width / 2);
      await settle(tester, 2000);
      expect(taskOf(kept, 'ST-143').done, isFalse);
      await slide(track.width);
      await settle(tester, 2500);
      expect(taskOf(kept, 'ST-143').done, isTrue);
      expect(words(tester), isNot(contains(w.questionOn(CardKind.print))));
    });

    testWidgets('the week is read as its days and their hours, $at', (
      tester,
    ) async {
      final kept = await studio.open(tester, 'page=time', width: width);
      final model = StintController(kept)..data = kept.snapshot;
      final days = [...model.crew.daysOf('maya')];
      model.dispose();
      final monday = mondayOf(studyToday);
      final said = words(tester);
      for (final (i, minutes) in days.indexed) {
        expect(
          said,
          contains(
            RegExp('${w.weekday(addDays(monday, i))}:? ${w.duration(minutes)}'),
          ),
        );
      }
    });

    testWidgets('Today is heard from what waits to what is at work, $at', (
      tester,
    ) async {
      await studio.open(tester, 'page=today', width: width, height: 3000);
      final said = words(tester);
      final order = [
        w.needsYou,
        for (final (kind, answer) in [
          (CardKind.print, w.sendNow),
          (CardKind.names, w.putBack),
          (CardKind.entries, w.saveBoth),
        ]) ...[
          w.questionOn(kind),
          // Not those of a question that is still to be opened.
          if (control(starting(w.questionOn(kind))).evaluate().isEmpty) answer,
        ],
        w.atWorkNow,
      ].map(said.lastIndexOf).toList();
      expect(order, everyElement(isNonNegative));
      expect(order, [...order]..sort());
    });
  }

  // The column a card is heard in.
  Stage columnOf(WidgetTester tester, String title) {
    Stage? at;
    for (final node in heard(tester)) {
      final label = node.getSemanticsData().label;
      for (final stage in Stage.values) {
        if (label.startsWith(w.taskStage(stage)) &&
            node.getSemanticsData().flagsCollection.isHeader) {
          at = stage;
        }
      }
      if (at != null && label.contains(title)) return at;
    }
    fail('$title in\n${words(tester)}');
  }

  testWidgets('the board moves a card with the keys, but not under Needs you', (
    tester,
  ) async {
    await studio.open(tester, 'page=tasks', width: desktop);
    const title = 'Send the materials list';
    Future<void> keys(List<LogicalKeyboardKey> keys) async {
      for (final key in keys) {
        await tester.sendKeyEvent(key);
        await settle(tester, 500);
      }
    }

    bool on() => heard(tester).any((node) {
      final data = node.getSemanticsData();
      return data.flagsCollection.isFocused == Tristate.isTrue &&
          data.label.contains(title);
    });
    // The board is one stop, on its first card.
    for (var i = 0; i < 60 && !on(); i++) {
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
    }
    expect(on(), isTrue);
    expect(columnOf(tester, title), Stage.todo);
    await keys([
      LogicalKeyboardKey.space,
      LogicalKeyboardKey.arrowRight,
      LogicalKeyboardKey.space,
    ]);
    expect(columnOf(tester, title), Stage.working);
    await keys([
      LogicalKeyboardKey.space,
      LogicalKeyboardKey.arrowRight,
      LogicalKeyboardKey.space,
    ]);
    expect(columnOf(tester, title), isNot(Stage.needsYou));
  });

  testWidgets('the board moves a card with a mouse, but not under Needs you', (
    tester,
  ) async {
    final kept = await studio.open(tester, 'page=tasks', width: desktop);
    const title = 'Send the materials list';
    Future<void> carry(Stage stage) async {
      final from = tester.getCenter(drawn(title));
      final to = tester.getCenter(drawn(w.taskStage(stage)).last);
      final mouse = await tester.startGesture(
        from,
        kind: PointerDeviceKind.mouse,
      );
      for (var step = 1; step <= 20; step++) {
        await mouse.moveTo(
          Offset.lerp(from, to + const Offset(40, 80), step / 20)!,
        );
        await tester.pump(const Duration(milliseconds: 16));
      }
      await mouse.up();
      await settle(tester);
    }

    await carry(Stage.needsYou);
    expect(columnOf(tester, title), Stage.todo);
    await carry(Stage.done);
    expect(columnOf(tester, title), Stage.done);
    expect(taskOf(kept, seed(title).id).done, isTrue);
  });

  group('on a phone', () {
    const title = 'Send the materials list', next = 'Edit the walking route';
    Future<void> swipe(WidgetTester tester, double by) async {
      await tester.flingFrom(Offset(201 - by / 2, 560), Offset(by, 0), 900);
      await settle(tester);
    }

    testWidgets('a tab or a swipe turns to the next stage', (tester) async {
      await studio.open(tester, 'page=tasks');
      expect(drawn(title).hitTestable(), findsOne);
      await press(tester, starting(w.taskStage(Stage.working)));
      expect(drawn(title).hitTestable(), findsNothing);
      expect(drawn(next).hitTestable(), findsOne);
      await swipe(tester, -260);
      expect(drawn('Check the plant names').hitTestable(), findsOne);
      await swipe(tester, 260);
      expect(drawn(next).hitTestable(), findsOne);
      // Right to left, the next stage comes from the other side.
      await studio.open(tester, 'page=tasks&lang=ar');
      await swipe(tester, 260);
      expect(drawn(seed(next).title.$2).hitTestable(), findsOne);
    });

    Future<TestGesture> lift(WidgetTester tester) async {
      final finger = await tester.startGesture(tester.getCenter(drawn(title)));
      await tester.pump(const Duration(milliseconds: 450));
      return finger;
    }

    Future<void> carry(WidgetTester tester, Stage stage) async {
      final from = tester.getCenter(drawn(title));
      final finger = await lift(tester);
      final to = tester.getCenter(drawn(w.taskStage(stage)).last);
      for (var step = 1; step <= 20; step++) {
        await finger.moveTo(Offset.lerp(from, to, step / 20)!);
        await tester.pump(const Duration(milliseconds: 16));
      }
      await finger.up();
      await settle(tester);
    }

    testWidgets('a task held is carried to a stage, and taken back', (
      tester,
    ) async {
      await studio.open(tester, 'page=tasks');
      await carry(tester, Stage.working);
      expect(words(tester), contains(w.movedTo(title, Stage.working)));
      expect(drawn(title).hitTestable(), findsNothing);
      await press(tester, w.undo);
      expect(drawn(title).hitTestable(), findsOne);
      // Only an agent's question puts a task under Needs you.
      await carry(tester, Stage.needsYou);
      expect(drawn(title).hitTestable(), findsOne);
      expect(words(tester), isNot(contains(w.movedTo(title, Stage.needsYou))));
    });

    testWidgets('a task held and let go opens its menu', (tester) async {
      final kept = await studio.open(tester, 'page=tasks');
      final finger = await lift(tester);
      await finger.up();
      await settle(tester);
      expect(control(w.moveToStage(Stage.needsYou)), findsNothing);
      await press(tester, w.moveToStage(Stage.done));
      expect(taskOf(kept, seed(title).id).done, isTrue);
      await press(tester, w.undo);
      expect(taskOf(kept, seed(title).id).done, isFalse);
      // A screen reader opens the same menu.
      final row = control(starting(title), SemanticsAction.longPress);
      tester.semantics.longPress(row.last);
      await settle(tester);
      expect(control(w.moveToStage(Stage.working)), findsOne);
    });
  });
}
