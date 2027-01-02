import 'package:flutter_test/flutter_test.dart';
import 'package:stint_core/stint_core.dart';
import 'package:ui_core/ui_core.dart' show RawWorkState;

void main() {
  late StintController c;
  late StintCrew crew;

  final opened = <StintController>[];

  Future<void> open(WidgetTester tester) async {
    c = StintController(StintRepository(clock: () => studyMorning));
    opened.add(c);
    final loaded = c.refresh();
    await tester.pump(const Duration(milliseconds: 300));
    await loaded;
    crew = c.crew;
  }

  // A test of the studio. Its clock stops before the test ends: Flutter 3.47
  // counts a timer that only a tear-down would stop.
  void studioTest(String what, WidgetTesterCallback body) =>
      testWidgets(what, (tester) async {
        try {
          await body(tester);
        } finally {
          for (final studio in opened) {
            studio.dispose();
          }
          opened.clear();
        }
      });

  // An agent's work takes a few seconds, step by step.
  Future<void> work(WidgetTester tester) async {
    for (var i = 0; i < 12; i++) {
      await tester.pump(const Duration(seconds: 1));
    }
  }

  Message asked(CardKind card) => [
    for (final talk in [...crew.rooms.values, ...crew.chats]) ...talk.messages,
  ].lastWhere((m) => m.card == card);

  Task task(String id) => c.data.tasks.firstWhere((t) => t.id == id);

  studioTest('a question stands on Today and in its talk, and one answer '
      'settles both, the board too', (tester) async {
    await open(tester);
    expect(crew.needs, hasLength(3));
    expect(crew.stageOf(task('ST-142')), Stage.needsYou);
    final names = asked(CardKind.names);
    crew.answer(names, Answer.kept);
    expect(crew.needs, hasLength(2));
    expect(crew.stageOf(task('ST-142')), Stage.done);
    crew.askAgain(names);
    expect(crew.needs, hasLength(3));
    expect(crew.stageOf(task('ST-142')), Stage.needsYou);
    expect(task('ST-142').done, isFalse);
  });

  studioTest('entries kept are in the timesheet, and undone they are gone', (
    tester,
  ) async {
    await open(tester);
    final before = c.data.entries.length;
    crew.setEntry(1, 'workshops');
    final entries = asked(CardKind.entries);
    crew.answer(entries, Answer.kept);
    expect(c.data.entries, hasLength(before + 2));
    expect(c.data.entries.last.project, 'workshops');
    crew.askAgain(entries);
    expect(c.data.entries, hasLength(before));
  });

  studioTest('the Trust is asked, answers, and the guide is sent', (
    tester,
  ) async {
    await open(tester);
    final print = asked(CardKind.print);
    final trust = crew.askTheTrust(print);
    expect(crew.needs, hasLength(2));
    expect(crew.stageOf(task('ST-143')), Stage.working);
    await work(tester);
    await trust;
    expect(print.answer, Answer.approved);
    expect(crew.needs, hasLength(3));
    crew.answer(print, Answer.sent);
    expect(task('ST-143').done, isTrue);
  });

  studioTest('what an agent is asked for, it does: offered or written, in '
      'every language', (tester) async {
    for (final (language, agent, text, card) in [
      (
        StintLanguage.en,
        'quill',
        'Make the introduction shorter',
        CardKind.intro,
      ),
      (StintLanguage.en, 'quill', 'Shorten the brief', CardKind.brief),
      (StintLanguage.ar, 'quill', 'اختصر المقدمة', CardKind.intro),
      (StintLanguage.zh, 'quill', '把简介改短一点', CardKind.brief),
      (StintLanguage.es, 'quill', 'Acorta la introducción', CardKind.intro),
      (StintLanguage.en, 'tally', 'Add up my week', CardKind.week),
      (StintLanguage.ar, 'tally', 'كم ساعة بقيت؟', CardKind.hours),
      (StintLanguage.zh, 'tally', '预算还剩多少？', CardKind.hours),
      (StintLanguage.es, 'tally', 'Suma mi semana', CardKind.week),
      (StintLanguage.en, 'pin', 'Plan next week', CardKind.plan),
      (StintLanguage.ar, 'pin', 'ذكّر سام بمسار المشي', CardKind.reminder),
      (StintLanguage.zh, 'pin', '提醒萨姆步行路线的事', CardKind.reminder),
      (StintLanguage.es, 'pin', 'Planifica la próxima semana', CardKind.plan),
    ]) {
      await open(tester);
      c.settings.update(() => c.settings.language = language);
      final talk = crew.chatWith([agent], text: text);
      await work(tester);
      expect(talk.last!.card, card, reason: '$language: $text');
      expect(talk.last!.arrived, isTrue);
    }
  });

  studioTest('every offer of every agent has an answer of its own', (
    tester,
  ) async {
    await open(tester);
    final cant = const StintWords().cantYet;
    for (final agent in agents) {
      for (final thing in agent.good) {
        final talk = crew.askFor(agent, thing);
        await work(tester);
        expect(talk.last!.text.$1, isNot(cant), reason: thing.$2.$1);
      }
    }
    for (final talk in [...crew.rooms.values, ...crew.chats]) {
      for (final offer in crew.offersIn(talk)) {
        final asked = crew.ask(talk, offer);
        await work(tester);
        await asked;
        expect(talk.last!.text.$1, isNot(cant), reason: offer.text.$1);
        expect(crew.offersIn(talk), isNot(contains(offer)));
      }
    }
  });

  studioTest('Tally finds the hours that are missing, until they are not', (
    tester,
  ) async {
    await open(tester);
    const w = StintWords();
    final find = tally.good.last;
    final talk = crew.askFor(tally, find);
    await work(tester);
    expect(w.text(talk.last!.text), w.hoursMissing);
    crew.answer(asked(CardKind.entries), Answer.kept);
    crew.askFor(tally, find);
    await work(tester);
    expect(w.text(talk.last!.text), w.noHoursMissing);
  });

  studioTest('a plan kept adds its tasks, and undone takes them away', (
    tester,
  ) async {
    await open(tester);
    final before = c.data.tasks.length;
    final id = crew.addProject(
      name: 'River walk leaflet',
      client: 'trust',
      newClient: '',
      start: DateTime(2026, 11, 23),
      end: DateTime(2026, 12, 18),
      budget: 40 * 60,
      members: ['maya', 'leo'],
      brief: 'Eight pages for the river walk.',
      sign: 0,
      hue: 3,
      plan: true,
    );
    expect(c.openedProject, id);
    expect(crew.roomOf(id).members, containsAll(['leo', 'pin']));
    await work(tester);
    final plan = asked(CardKind.plan);
    expect(plan.plan, hasLength(5));
    expect(plan.plan.every((p) => p.due.weekday < 6), isTrue);
    crew.answer(plan, Answer.kept);
    expect(c.data.tasks, hasLength(before + 5));
    expect(c.openTasksIn(id), 5);
    crew.askAgain(plan);
    expect(c.data.tasks, hasLength(before));
    c.removeProject(id);
    expect(c.projects.map((p) => p.id), isNot(contains(id)));
  });

  studioTest('a task given to an agent is worked on, comes back with a '
      'question, and is accepted', (tester) async {
    await open(tester);
    final given = crew.give(task('ST-106'), 'quill');
    await tester.pump(const Duration(seconds: 1));
    expect(crew.stageOf(task('ST-106')), Stage.working);
    expect(crew.stateOf('quill'), RawWorkState.working);
    await work(tester);
    await given;
    expect(crew.stageOf(task('ST-106')), Stage.needsYou);
    expect(crew.doingOf('ST-106'), 'Send it to twelve people?');
    expect(crew.needs.whereType<TaskNeed>().single.task.id, 'ST-106');
    crew.accept(task('ST-106'));
    expect(task('ST-106').done, isTrue);
    crew.reopen(task('ST-106'));
    expect(crew.stageOf(task('ST-106')), Stage.needsYou);
  });

  studioTest('a reminder sent stands on the task, and undone it is gone', (
    tester,
  ) async {
    await open(tester);
    crew.askFor(pin, pin.good.last);
    await work(tester);
    crew.reminder = 'Sam, the route, please.';
    final reminder = asked(CardKind.reminder);
    crew.answer(reminder, Answer.kept);
    await tester.pump(const Duration(seconds: 1));
    expect(c.data.comments.last.text.$1, 'Sam, the route, please.');
    crew.askAgain(reminder);
    expect(c.data.comments.last.text.$1, isNot('Sam, the route, please.'));
  });

  studioTest('a talk follows the language, what was typed stays', (
    tester,
  ) async {
    await open(tester);
    final talk = crew.chatOf('noor')!;
    await crew.say(talk, 'See you at two');
    String last() => c.words.text(talk.last!.text);
    String first() => c.words.text(talk.messages.first.text);
    expect(first(), startsWith('Can I borrow'));
    c.settings.update(() => c.settings.language = StintLanguage.es);
    expect(first(), startsWith('¿Puedo usar'));
    expect(last(), 'See you at two');
    expect(crew.titleOf(crew.chatOf('chat-1')!), 'Sam, Inez');
    c.settings.update(() => c.settings.language = StintLanguage.zh);
    expect(crew.titleOf(crew.chatOf('chat-1')!), '萨姆、伊内兹');
    expect(crew.stamp(talk.messages.first.at), '8:52');
    c.settings.update(() => c.settings.language = StintLanguage.ar);
    expect(crew.stamp(talk.messages.first.at), '٨:٥٢');
  });

  test('a list of chats has the time today, then the day, then the date', () {
    const w = StintWords();
    final now = DateTime(2026, 11, 20);
    expect(w.talkDay(DateTime(2026, 11, 20, 9, 5), now), '9:05');
    expect(w.talkDay(DateTime(2026, 11, 19, 17, 45), now), 'Thu');
    expect(
      w.talkDay(DateTime(2026, 11, 6, 17, 45), now),
      w.shortDate(DateTime(2026, 11, 6)),
    );
  });

  test('the introduction is shorter in every language, and says how much', () {
    for (final language in StintLanguage.values) {
      final (:before, :after) = introductionLength(StintWords(language));
      expect(after, lessThan(before * .75), reason: language.name);
      expect(after, greaterThan(before * .3), reason: language.name);
    }
  });

  test('every text of the talks is written in four languages', () {
    final c = StintController(StintRepository());
    addTearDown(c.dispose);
    final crew = c.crew;
    final texts = <TeamText>[
      for (final talk in [...crew.rooms.values, ...crew.chats])
        for (final m in talk.messages) ...[m.text, ...?m.work?.steps],
      for (final agent in agents) ...[
        agent.job,
        agent.about,
        for (final (_, text) in agent.good) text,
        for (final (what, _) in crew.rules[agent.id]!) what,
        for (final r in crew.routines[agent.id]!) ...[r.name, r.when],
        for (final p in crew.pastOf(agent.id)) ...[p.title, p.when, ...p.steps],
      ],
      for (final project in c.everyProject)
        for (final file in crew.filesOf(project.id)) ...[
          file.folder,
          file.name,
        ],
      for (final t in seedTasks()) t.title,
      for (final entry in looseEntries) entry.note,
      for (final (plant, _, _) in plantNames) plant,
    ];
    expect(texts, isNotEmpty);
    // A name may be the same in English and Spanish, a whole sentence not.
    final latin = RegExp('[A-Za-z]{3,}'),
        kept = RegExp('Quill|Tally|Pin|Pasarela');
    for (final (en, ar, zh, es) in texts) {
      expect(ar.replaceAll(kept, ''), isNot(matches(latin)), reason: en);
      expect(zh.replaceAll(kept, ''), isNot(matches(latin)), reason: en);
      if (en.contains(' ')) expect(es, isNot(en));
    }
  });
}
