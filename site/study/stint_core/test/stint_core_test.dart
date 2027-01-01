import 'dart:ui' show Color;

import 'package:flutter_test/flutter_test.dart';
import 'package:stint_core/stint_core.dart';
import 'package:ui_core/ui_core.dart' show RawChatRunPosition, RawChatStatus;

void main() {
  late StintRepository repo;
  late StintController c;
  setUp(() {
    repo = StintRepository();
    c = StintController(repo);
  });
  tearDown(() => c.dispose());

  test(
    'week ranges retain both dates across months and years in both languages',
    () {
      const en = StintWords(), ar = StintWords(StintLanguage.ar);
      final november = DateTime(2026, 11, 16), newYear = DateTime(2026, 12, 28);
      expect(en.weekRange(november), 'Nov\u00a016 – Nov\u00a022');
      expect(en.weekRange(november, compact: true), 'Nov\u00a016–22');
      expect(ar.weekRange(november, compact: true), '١٦–٢٢\u00a0نوفمبر');
      expect(
        en.weekRange(DateTime(2026, 11, 30), compact: true),
        'Nov\u00a030 – Dec\u00a06',
      );
      expect(en.weekRange(newYear, compact: true), 'Dec\u00a028 – Jan\u00a03');
      expect(
        ar.weekRange(newYear, compact: true),
        '٢٨\u00a0ديسمبر – ٣\u00a0يناير',
      );
    },
  );
  test('a day and its month hold together in every language', () {
    final day = DateTime(2026, 11, 20);
    for (final language in StintLanguage.values) {
      final w = StintWords(language), short = w.shortDate(day);
      expect(short, isNot(contains(' ')), reason: language.name);
      for (final longer in [
        w.dueDate(day),
        w.dayHeading(day),
        w.weekRange(addDays(day, -6)),
        w.dateRange(day, day),
        w.commentDay(day, DateTime(2027)),
      ]) {
        expect(longer, contains(short), reason: language.name);
      }
      expect(
        w.weekRange(DateTime(2026, 11, 16), compact: true),
        isNot(contains(' ')),
        reason: language.name,
      );
    }
  });
  test('a fresh studio has the same forty planned tasks, sixty done before them, five of the agents, related team, projects and two weeks of entries', () async {
    await c.refresh();
    expect(team.length, 5);
    expect(projects.length, 3);
    expect(c.data.tasks.map((t) => t.id).toSet().length, 105);
    expect(c.data.tasks.where((t) => t.done).length, 70);
    expect(c.data.tasks.map((t) => t.title), seedTasks().map((t) => t.title));
    for (final t in c.data.tasks) {
      expect(
        team.any((p) => p.id == t.assignee) || agentOf(t.assignee) != null,
        isTrue,
      );
      expect(projects.any((p) => p.id == t.project), isTrue);
    }
    expect(c.openTasks.length, 35);
    expect(c.entriesFor(c.week).length, 10);
    expect(c.entriesFor(addDays(c.week, -7)).length, 10);
    expect(
      c.totalMinutes(c.week),
      c.entriesFor(c.week).fold<int>(0, (n, e) => n + e.end - e.start),
    );
  });
  test('loads, fails once, retries and ignores stale completions after a faster retry or disposal', () async {
    repo.latency = const Duration(milliseconds: 8);
    repo.failNext = true;
    final older = c.refresh();
    expect(c.state, DataState.loading);
    repo.latency = Duration.zero;
    await c.refresh();
    await older;
    expect(c.state, DataState.ready);
    repo.failNext = true;
    await c.refresh();
    expect(c.state, DataState.error);
    await c.refresh();
    expect(c.state, DataState.ready);
    final empty = StintController(StintRepository(empty: true));
    await empty.refresh();
    expect(empty.openTasks, isEmpty);
    expect(empty.data.entries, isEmpty);
    final last = empty.refresh();
    empty.dispose();
    await last;
  });
  test('filters intersect, search uses the chosen language, sort is stable, selections mutate only named tasks', () async {
    await c.refresh();
    c.filter((f) {
      f.status = TaskStatus.open;
      f.projects = {'studio'};
      f.assignees = {'maya'};
      f.search = 'ST-101';
    });
    expect(c.visible.map((t) => t.id), ['ST-101']);
    c.filter((f) => f.reset());
    c.settings.update(() => c.settings.language = StintLanguage.ar);
    c.filter((f) => f.search = 'خريطة الاستوديو');
    expect(c.visible.single.id, 'ST-101');
    c.filter((f) {
      f.reset();
      f.status = TaskStatus.open;
      f.sort = TaskSort.priority;
    });
    expect(c.visible.first.priority, Priority.high);
    expect(c.visible.last.priority, Priority.low);
    c.filter((f) => f.sort = TaskSort.title);
    expect(
      c.visible.first.title,
      c.visible
          .map((t) => t.title)
          .reduce((a, b) => a.$2.compareTo(b.$2) < 0 ? a : b),
    );
    c.toggleSelection('ST-101');
    c.toggleSelection('ST-102');
    c.changeTasks(c.selected, project: 'workshops', done: true);
    expect(c.openTasks.length, 33);
    expect(c.selected, isEmpty);
    expect(c.data.tasks.first.project, 'workshops');
    c.selectResults();
    expect(c.selected.length, 33);
    final deleted = c.deleteTasks(c.selected);
    expect(c.data.tasks.length, 72);
    c.undoDelete(deleted);
    c.undoDelete(deleted);
    expect(c.data.tasks.length, 105);
  });
  test('what is done to another task leaves the picked ones picked', () {
    final c = StintController(StintRepository());
    addTearDown(c.dispose);
    c.pickOnly({'ST-101', 'ST-102'});
    c.changeTasks(['ST-103'], done: true);
    expect(c.selected, {'ST-101', 'ST-102'});
    c.deleteTasks(['ST-101']);
    expect(c.selected, {'ST-102'});
    expect(c.selecting, isTrue);
    c.changeTasks(['ST-102'], done: true);
    expect(c.selected, isEmpty);
    expect(c.selecting, isFalse);
  });
  test('tasks that are marked are so no longer once the list shows others', () {
    final c = StintController(StintRepository());
    addTearDown(c.dispose);
    void mark() {
      c.mark({'ST-101', 'ST-102'});
      expect(c.selecting, isFalse);
      expect(c.selected, hasLength(2));
    }

    mark();
    c.filter((f) => f.sort = TaskSort.title);
    expect(c.selected, isEmpty);
    mark();
    c.arrange(Arrangement.board);
    expect(c.selected, isEmpty);
  });
  test('one deleted task is said as one', () {
    for (final (language, one, several) in [
      (StintLanguage.en, 'Task deleted', 'Tasks deleted'),
      (StintLanguage.ar, 'حُذفت المهمة', 'حُذفت المهام'),
      (StintLanguage.zh, '任务已删除', '任务已删除'),
      (StintLanguage.es, 'Tarea eliminada', 'Tareas eliminadas'),
    ]) {
      final w = StintWords(language);
      expect([w.deleted(1), w.deleted(2)], [one, several]);
    }
  });
  test('drafts validate in both languages, reverting clears dirty, material edits survive a refresh', () async {
    await c.refresh();
    final task = c.data.tasks.first;
    c.openTask(task);
    final d = c.draft!;
    d.setDue(null);
    expect(c.saveTask(), isFalse);
    expect(
      d.errors(const StintWords(StintLanguage.ar))['due'],
      const StintWords(StintLanguage.ar).dateError,
    );
    d.setDue(task.due);
    expect(d.dirty, isFalse);
    d.title('', StintLanguage.en);
    expect(c.saveTask(), isFalse);
    expect(
      d.errors(const StintWords(StintLanguage.ar))['title'],
      const StintWords(StintLanguage.ar).titleError,
    );
    d.title(task.title.$1, StintLanguage.en);
    expect(d.dirty, isFalse);
    d.edit(d.task.copyWith(estimate: 2, assignee: '', project: ''));
    expect(
      d.errors(c.words).keys,
      containsAll(['estimate', 'assignee', 'project']),
    );
    d.edit(task);
    d.toggle(Label.review);
    d.notes('A new note', StintLanguage.en);
    d.title('Trace the step-free path', StintLanguage.en);
    d.edit(d.task.copyWith(reminderMinute: 12 * 60, done: true));
    expect(c.saveTask(), isTrue);
    expect(c.draft!.dirty, isFalse);
    await c.refresh();
    expect(c.data.tasks.first.notes.$2, 'A new note');
    expect(c.data.tasks.first.reminderMinute, 720);
    expect(c.data.tasks.first.labels, contains(Label.review));
    c.openTask(null);
    expect(c.draft, isNull);
  });
  test('a task closed keeps its draft for the page that moves away', () async {
    await c.refresh();
    final [first, second, ...] = c.data.tasks;
    c.openTask(first);
    final open = c.draftOf(first.id);
    expect(open, same(c.draft));
    c.openTask(null);
    expect(c.draftOf(first.id), same(open));
    c.openTask(second);
    expect(c.draftOf(first.id), same(open), reason: 'it still moves away');
    expect(c.draftOf(second.id), same(c.draft));
    c.openTask(first);
    expect(c.draftOf(first.id), same(c.draft));
  });
  test('time validates order and notes, logs to its date, shifts calendar weeks, totals by day', () async {
    await c.refresh();
    c.shiftWeek(-1);
    final before = c.totalMinutes(c.week);
    final entry = EntryDraft(addDays(c.week, 6))..end = 500;
    expect(c.addEntry(entry), isFalse);
    expect(
      entry.errors(const StintWords(StintLanguage.ar)).keys,
      containsAll(['end', 'note']),
    );
    entry.update(() {
      entry.end = 630;
      entry.note = '  Bind samples  ';
    });
    expect(c.addEntry(entry), isTrue);
    expect(c.dailyMinutes(c.week).last, 90);
    expect(c.totalMinutes(c.week), before + 90);
    expect(c.entriesFor(c.week).first.note.$1, 'Bind samples');
    entry.dispose();
    expect(mondayOf(DateTime(2027, 1, 1)), DateTime(2026, 12, 28));
  });
  test('launch links, scenarios, preferences and Arabic formatting apply to the same data', () async {
    final l = StintLaunch.fromUri(
      Uri.parse(
        'https://example.test/?dir=rtl#/detail?theme=night&scale=2&density=compact&state=error',
      ),
    );
    final model = StintController(
      l.createRepository()..latency = Duration.zero,
      launch: l,
    );
    await model.refresh();
    expect(model.state, DataState.error);
    await model.refresh();
    expect(model.place, Place.tasks);
    expect(model.draft!.task.id, 'ST-101');
    expect(model.settings.compact, isTrue);
    expect(model.settings.scale, 2);
    expect(model.settings.appearance, Appearance.dark);
    expect(model.words.duration(90), '١\u00a0س ٣٠\u00a0د');
    expect(model.words.clock(545), '٠٩:٠٥');
    expect(model.words.shortDate(studyToday), '٢٠\u00a0نوفمبر');
    model.signIn(false);
    expect(model.signedIn, isFalse);
    model.signIn(true);
    expect(model.place, Place.today);
    model.dispose();
  });
  test('a link with a preset\'s old name opens the preset', () {
    String? preset(String query) => StintLaunch.fromUri(
      Uri.parse('https://example.test/?$query'),
      renamed: const {'before': 'after'},
    ).preset;
    expect(preset('preset=before'), 'after');
    expect(preset('preset=after'), 'after');
    expect(preset('preset=other'), 'other');
    expect(preset('page=today'), isNull);
  });
  test('a link lays a photograph under the chats, for a host too', () {
    final link = StintLaunch.fromUri(
      Uri.parse('https://example.test/?page=chats&photo=1'),
    );
    final settings = StintSettings(link);
    expect(link.photograph, isTrue);
    expect(link.sharing(settings).photograph, isTrue);
    expect(const StintLaunch().photograph, isFalse);
    settings.dispose();
  });
  test('Chinese and Spanish read as a native speaker writes them', () {
    const zh = StintWords(StintLanguage.zh), es = StintWords(StintLanguage.es);
    final day = DateTime(2026, 11, 20);
    expect(zh.duration(90), '1\u00a0小\u2060时 30\u00a0分\u2060钟');
    expect(zh.durationLines(90), '1\u00a0小\u2060时\n30\u00a0分\u2060钟');
    expect(zh.weekdayLetters.first, '一');
    expect(zh.weekdayNarrow(day), '五');
    // A date holds together on its line; without its joiners it reads so.
    String read(String date) => date.replaceAll('\u2060', '');
    expect(zh.shortDate(day), '11\u2060月\u206020\u2060日');
    expect(read(zh.shortDate(day)), '11月20日');
    expect(read(zh.dueDate(day)), '2026年11月20日');
    expect(read(zh.dayHeading(day)), '11月20日 周五');
    expect(
      read(zh.weekRange(DateTime(2026, 11, 16), compact: true)),
      '11月16日–22日',
    );
    expect(zh.totalTasks(5), '5 个任务');
    expect(zh.parseMinutes('９０'), 90);
    expect(es.duration(90), '1\u00a0h 30\u00a0min');
    expect(es.shortDate(day), '20\u00a0nov');
    expect(es.dayHeading(day), 'vie, 20\u00a0nov');
    expect(es.weekdayNarrow(day), 'V');
    expect(
      es.weekRange(DateTime(2026, 12, 28), compact: true),
      '28\u00a0dic – 3\u00a0ene',
    );
    expect(es.percent(1.5), '150\u00a0%');
    expect(es.rowCount(1), '1 fila');
    expect(es.statusName(TaskStatus.done), 'Completadas');
    expect(es.done, 'Completada', reason: 'one task');
    expect(
      es.timeSavedBeforeSwitch('X'),
      'Tu tiempo en “X” se guarda antes de cambiar.',
    );
    const en = StintWords();
    for (final task in seedTasks()) {
      expect(zh.text(task.title), isNot(en.text(task.title)));
      expect(es.text(task.title), isNot(en.text(task.title)));
    }
    for (final language in StintLanguage.values) {
      expect(StintLanguage.forCode(language.name), language);
      expect(language.rtl, language == StintLanguage.ar);
    }
    // Older links ask for Japanese and German, which Stint no longer speaks.
    for (final code in ['ja', 'de', 'fr']) {
      expect(
        StintLaunch.fromUri(Uri.parse('https://example.test/?lang=$code'))
            .language,
        StintLanguage.en,
      );
    }
    expect(
      StintLaunch.fromUri(Uri.parse('https://example.test/?lang=zh')).language,
      StintLanguage.zh,
    );
    expect(
      StintLaunch.fromUri(Uri.parse('https://example.test/?dir=rtl&lang=es'))
          .language,
      StintLanguage.ar,
    );
  });
  test('an accent opens from the address and is shared with the settings', () {
    String? accent(String query) =>
        StintLaunch.fromUri(Uri.parse('https://example.test/?$query')).accent;
    expect(accent('accent=mint'), 'mint');
    expect(accent('theme=night'), isNull);
    final launch = StintLaunch.fromUri(
      Uri.parse('https://example.test/?accent=sky'),
    );
    final settings = StintSettings(launch);
    expect(settings.accent, 'sky');
    expect(launch.sharing(settings).accent, 'sky');
    settings.update(() => settings.accent = null);
    expect(settings.accent, isNull);
  });

  test("an edition's palettes reach the settings it shares; the accent picks "
      "one of them, else the look's own", () {
    const own = StintPalette('clay', Color(0xFFD9825B));
    const mint = StintPalette('mint', Color(0xFF3E9C7C));
    const launch = StintLaunch(accent: 'mint');
    final settings = StintSettings(launch);
    var heard = 0;
    settings.addListener(() => heard++);
    expect(settings.palette, isNull);
    final controller = StintController(
      StintRepository(),
      launch: launch.sharing(settings),
      palettes: const [own, mint],
    );
    expect(heard, 1, reason: 'a host hears the palettes arrive');
    expect(settings.palettes.map((p) => p.name), ['Clay', 'Mint']);
    expect(settings.palette, mint);
    expect(settings.presetOf(const ['clay', 'mint']), 'mint');
    // Another look's palette (an old address) keeps this look's own.
    settings.update(() => settings.accent = 'navy');
    expect(settings.palette, own);
    expect(settings.presetOf(const ['clay', 'mint']), 'clay');
    controller.dispose();
    settings.dispose();
  });

  test("the Material and Cupertino references offer their own and Stint's "
      'five seeds', () {
    const own = StintPalette('look', Color(0xFF415F91), label: 'Look’s own');
    expect(StintAccent.palettesAfter(own).map((p) => (p.id, p.name)), [
      ('look', 'Look’s own'),
      ('navy', 'Navy'),
      ('green', 'Green'),
      ('gold', 'Black + gold'),
      ('purple', 'Purple'),
      ('pastel', 'Pastel'),
    ]);
  });

  test('week readings too wide for their slot read h:mm, never decimal '
      'hours', () {
    const en = StintWords(), es = StintWords(StintLanguage.es);
    const ar = StintWords(StintLanguage.ar);
    expect(en.hours(165), '2:45');
    expect(en.hours(168), '2:48');
    expect(en.hours(60), '1:00');
    expect(es.hours(5), '0:05');
    expect(ar.hours(165), '٢:٤٥');
  });

  test(
    'filters take several projects and teammates; none takes them all',
    () async {
      await c.refresh();
      c.filter((f) {
        f.reset();
        f.projects = {'studio', 'guide'};
        f.assignees = {'maya', 'leo'};
      });
      expect(c.filters.count, 4);
      expect(c.visible, isNotEmpty);
      for (final t in c.visible) {
        expect(t.project, anyOf('studio', 'guide'));
        expect(t.assignee, anyOf('maya', 'leo'));
      }
      c.filter((f) => f.reset());
      expect(c.visible.length, 105);
    },
  );

  test("a start moves its block's end along, and is missing until whole", () {
    const w = StintWords();
    final entry = EntryDraft(studyToday)
      ..note = 'Fold the maps'
      ..setStart(DateTime(2026, 11, 18, 13, 15));
    expect(entry.date, DateTime(2026, 11, 18));
    expect((entry.start, entry.end), (13 * 60 + 15, 14 * 60 + 15));
    entry.setStart(null);
    expect(entry.startsAt, isNull);
    expect(entry.errors(w), {'start': w.startError});
    entry.setStart(DateTime(2026, 11, 18, 23, 30));
    expect(entry.end, 1439, reason: 'a block ends on its own day');
    expect(entry.errors(w), isEmpty);
    entry.dispose();
  });

  test(
    'a comment goes out, is sent, and reaches the thread and the feed',
    () async {
      repo.latency = const Duration(milliseconds: 4);
      await c.refresh();
      final thread = c.thread('ST-101');
      expect(thread.map((t) => t.position), [
        RawChatRunPosition.first,
        RawChatRunPosition.last,
        RawChatRunPosition.single,
        RawChatRunPosition.single,
        RawChatRunPosition.single,
      ]);
      expect(thread.map((t) => t.opensDay), [true, false, false, false, false]);
      await c.comment('ST-101', '   ');
      expect(c.thread('ST-101').length, 5);
      final posting = c.comment('ST-101', ' On the map now. ');
      expect(c.thread('ST-101').last.comment.status, RawChatStatus.sending);
      expect(c.thread('ST-101').last.opensDay, isTrue);
      await posting;
      final posted = c.thread('ST-101').last.comment;
      expect(posted.text.$3, 'On the map now.');
      expect(posted.status, RawChatStatus.sent);
      expect(c.data.activity.first.kind, ActivityKind.commented);
      // The comments the feed reports can be read on their tasks.
      for (final event in seedActivity().where(
        (e) => e.kind == ActivityKind.commented,
      )) {
        expect(
          seedComments().any(
            (c) => c.person == event.person && c.at == event.at,
          ),
          isTrue,
        );
      }
      const w = StintWords();
      expect(w.commentDay(thread.first.comment.at, studyMorning), 'Yesterday');
      expect(w.commentDay(posted.at, studyMorning), 'Today');
      expect(w.commentDay(DateTime(2026, 11, 9), studyMorning), 'Nov\u00a09');
    },
  );

  test(
    'a report adds up the week by hour and holds estimates to the time taken',
    () async {
      await c.refresh();
      final worked = c.workedHours(c.week);
      expect(worked.firstHour, 7);
      expect(worked.minutes.length, 7);
      expect([
        for (final day in worked.minutes) day.fold(0, (a, b) => a + b),
      ], c.dailyMinutes(c.week));
      expect(worked.minutes.expand((day) => day).every((m) => m <= 60), isTrue);
      expect(c.daysWorked(c.week).first, studyToday);
      expect(c.daysWorked(c.week).length, 5);
      expect(
        c.totalMinutes(addDays(c.week, -7)),
        lessThan(c.totalMinutes(c.week)),
      );
      expect((c.withinEstimate, c.measuredTasks.length), (6, 10));
      // A stopped timer's time counts towards its task, and the finished task
      // joins the others.
      c.stopTimer();
      c.changeTasks(['ST-101'], done: true);
      expect(c.data.tracked['ST-101'], greaterThan(0));
      expect(c.measuredTasks.length, 11);
      final late = EntryDraft(studyToday)
        ..note = 'Late print run'
        ..setStart(DateTime(2026, 11, 20, 20, 30));
      expect(c.addEntry(late), isTrue);
      expect(c.workedHours(c.week).minutes.first.length, 22 - 7);
      late.dispose();
    },
  );

  test('a duration splits into figures and units in every language', () {
    for (final language in StintLanguage.values) {
      final w = StintWords(language);
      for (final minutes in [0, 45, 60, 945]) {
        final parts = w.durationParts(minutes);
        expect(parts.map((p) => p.text).join(), w.duration(minutes));
        expect(parts.map((p) => p.isUnit).take(2), [false, true]);
      }
    }
    const w = StintWords();
    expect(w.toTarget(945, 1200), '4h 15m to your target');
    expect(w.toTarget(1200, 1200), 'Target reached');
    expect(w.toTarget(1230, 1200), '30m over your target');
  });

  test('the tour opens on Today and ends where it is told', () {
    c.navigate(Place.settings);
    c.startTour();
    expect((c.place, c.tourStep), (Place.today, 0));
    expect(c.words.tour.length, 4);
    c.showTourStep(null);
    expect(c.tourStep, isNull);
  });

  test('page=report opens Time on its report', () {
    final launch = StintLaunch.fromUri(
      Uri.parse('https://example.test/?page=report'),
    );
    expect((launch.place, launch.timeView), (Place.time, TimeView.report));
    expect(launch.sharing(StintSettings(launch)).timeView, TimeView.report);
  });

  test('page=comments opens the task on its comments; another task opens on '
      'its details', () async {
    final c = StintController(
      StintRepository(latency: Duration.zero),
      launch: StintLaunch.fromUri(
        Uri.parse('https://x.example/?page=comments'),
      ),
    );
    await c.refresh();
    expect((c.place, c.taskView), (Place.tasks, TaskView.comments));
    expect(c.draft, isNotNull);
    c.openTask(c.openTasks.last);
    expect(c.taskView, TaskView.details);
    c.dispose();
  });

  test(
    'the settings name the open page, and a link with it opens it',
    () async {
      StintController open(String page) => StintController(
        StintRepository(latency: Duration.zero),
        launch: StintLaunch.fromUri(Uri.parse('https://x.example/?page=$page')),
      );
      for (final page in [
        for (final place in Place.values) place.name,
        'detail',
        'comments',
        'project',
        'team',
        'report',
      ]) {
        final c = open(page);
        expect(c.settings.page.value, page);
        await c.refresh();
        expect(c.settings.page.value, page);
        c.dispose();
      }
      final c = open('nowhere');
      final named = <String?>[];
      c.settings.page.addListener(() => named.add(c.settings.page.value));
      await c.refresh();
      c.navigate(Place.time);
      c.showTime(TimeView.report);
      c.openTask(c.openTasks.first);
      c.openTask(null);
      c.newTask();
      c.showProject('guide');
      c.navigate(Place.today);
      expect(named, ['time', 'report', 'detail', 'tasks', 'project', 'today']);
      c.dispose();
    },
  );

  test(
    'a narrow timesheet unfolds the latest day and the day just added',
    () async {
      final c = StintController(StintRepository(latency: Duration.zero));
      await c.refresh();
      final week = c.week, monday = week, friday = addDays(week, 4);
      expect(c.openDays(week, all: false), {friday});
      expect(c.openDays(week, all: true).length, 5);
      final entry = EntryDraft(monday)..note = 'Sort the plates';
      expect(c.addEntry(entry), isTrue);
      expect(c.openDays(week, all: false), {monday, friday});
      c.unfoldDays(week, {});
      expect(c.openDays(week, all: true), isEmpty);
      entry.dispose();
      c.dispose();
    },
  );

  test("the report's figures, charts and spoken summaries agree", () async {
    final c = StintController(StintRepository(latency: Duration.zero));
    await c.refresh();
    expect(c.weekReview, (total: 945, change: 75, average: 189, days: 5));
    expect(c.weekProgress, (hours: 15.75, scale: 20.0));
    c.settings.weekTarget = 10 * 60;
    expect(c.weekProgress.scale, 15.75);
    final grid = c.hoursGrid;
    expect((grid.days.length, grid.hours.length), (7, 12));
    expect(
      grid.minutes.expand((day) => day).reduce((a, b) => a + b),
      c.totalMinutes(c.week),
    );
    final marks = c.estimateSeries.expand((s) => s.points);
    expect(
      {for (final mark in marks) (mark.x, mark.y)},
      {
        for (final t in c.measuredTasks)
          (t.estimate.toDouble(), c.data.tracked[t.id]!.toDouble()),
      },
    );
    expect(c.hoursSpoken, startsWith('Mon 2h 30m, Tue 3h'));
    expect(c.estimateSpoken, 'Within estimate: 6 of 10 finished tasks');
    c.dispose();

    final empty = StintController(
      StintRepository(latency: Duration.zero, empty: true),
    );
    await empty.refresh();
    expect(empty.estimateSeries, isEmpty);
    expect(empty.hoursSpoken, '0h');
    empty.dispose();
  });

  test('a shared settings object outlives the controller that borrows it', () {
    final settings = StintSettings(const StintLaunch());
    final borrowed = StintController(
      StintRepository(),
      launch: const StintLaunch().sharing(settings),
    );
    expect(borrowed.settings, same(settings));
    borrowed.dispose();
    settings.update(() => settings.language = StintLanguage.es);
    expect(settings.words.language, StintLanguage.es);
    settings.dispose();
  });

  test('a test can see the app as the web build does, then as before', () {
    final platform = takesDroppedFiles;
    addTearDown(() => debugTakesDroppedFiles = null);
    debugTakesDroppedFiles = true;
    expect(takesDroppedFiles, isTrue);
    debugTakesDroppedFiles = false;
    expect(takesDroppedFiles, isFalse);
    debugTakesDroppedFiles = null;
    expect(takesDroppedFiles, platform);
  });

  test('a clock is listened to again when it is laid out anew', () async {
    final c = StintController(StintRepository());
    addTearDown(c.dispose);
    final ticks = c.ticks(const Duration(milliseconds: 1));
    expect(await ticks.first, isA<DateTime>());
    expect(await ticks.first, isA<DateTime>());
  });
}
