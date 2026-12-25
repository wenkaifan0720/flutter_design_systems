import 'package:flutter_test/flutter_test.dart';
import 'package:stint_core/stint_core.dart';

void main() {
  late StintRepository repository;
  late StintController c;
  setUp(() {
    repository = StintRepository(clock: () => studyMorning);
    c = StintController(repository);
  });
  tearDown(() => c.dispose());

  test('links open Projects, a project and the team', () {
    StintLaunch at(String page) =>
        StintLaunch.fromUri(Uri.parse('https://stint.example/?page=$page'));
    expect(
      (at('projects').place, at('projects').project),
      (Place.projects, null),
    );
    expect(
      (at('project').place, at('project').project),
      (Place.projects, 'guide'),
    );
    expect(
      (at('team').place, at('team').projectView),
      (Place.projects, ProjectView.team),
    );
    final launched = StintController(repository, launch: at('project'));
    addTearDown(launched.dispose);
    expect(launched.openedProject, 'guide');
    launched.navigate(Place.today);
    expect(launched.openedProject, isNull);
  });

  test('the clients hold their projects, those under way first', () async {
    await c.refresh();
    expect(
      [for (final client in c.clientsWithWork) client.id],
      ['centre', 'trust', 'own'],
    );
    expect(
      [for (final plan in c.projectsFor('trust')) plan.project],
      ['guide', 'signs'],
    );
    expect(
      [for (final plan in c.projectsFor('centre')) plan.project],
      ['workshops', 'fair'],
    );
    expect(c.projectName('fair'), 'Summer print fair');
    expect(c.clientName('own'), c.words.teamName);
    // Tasks offers only the projects under way.
    expect([for (final p in projects) p.id], ['studio', 'guide', 'workshops']);
  });

  test("a project's weeks add Maya's own entries to the team's", () async {
    await c.refresh();
    final weeks = c.weeksOf('studio');
    expect(weeks.first.monday, DateTime(2026, 10, 12));
    expect(weeks.length, 6);
    // Maya's 7h 45m last week and 8h 15m this week.
    expect(weeks[4].minutes, 960 + 465);
    expect(weeks.last.minutes, 720 + 495);
    expect(c.minutesOn('studio'), 4200 + 960);
    expect(c.overBudget('studio'), isTrue);
    expect(
      c.words.usedOfBudget(c.minutesOn('studio'), 80 * 60),
      '86h of 80h, 6h over',
    );
    expect(c.overBudget('guide'), isFalse);
    expect(
      c.words.usedOfBudget(c.minutesOn('guide'), 160 * 60),
      '118h of 160h',
    );
    expect(c.minutesOn('signs'), 57 * 60);

    // An entry this week on the guide joins its last week.
    c.addEntry(
      EntryDraft(studyToday)
        ..start = 15 * 60
        ..end = 16 * 60
        ..project = 'guide'
        ..note = 'Walk the canal path',
    );
    expect(c.minutesOn('guide'), 6630 + 450 + 60);
  });

  test('the budget takes whole hours in any digits, and the stage moves on '
      'to delivered', () async {
    await c.refresh();
    expect(c.budgetFrom('guide', '200'), isNull);
    expect(c.planOf('guide').budget, 200 * 60);
    expect(c.budgetFrom('guide', '١٢٠'), isNull);
    expect(c.planOf('guide').budget, 120 * 60);
    for (final input in ['', '0', '12.5', 'lots', '10000', '160200']) {
      expect(c.budgetFrom('guide', input), c.words.budgetError, reason: input);
    }
    expect(c.planOf('guide').budget, 120 * 60);

    c.advanceStage('guide');
    expect(c.planOf('guide').stage, ProjectStage.review);
    c.advanceStage('guide');
    c.advanceStage('guide');
    expect(c.planOf('guide').stage, ProjectStage.delivered);
    expect(c.planOf('guide').stage.next, isNull);

    c.setDates('guide', DateTime(2026, 9, 14, 9), DateTime(2027, 1, 8));
    expect(c.planOf('guide').start, DateTime(2026, 9, 14));
    expect(
      c.words.dateRange(c.planOf('guide').start, c.planOf('guide').end),
      'Sep\u00a014, 2026\u2009–\u2009Jan\u00a08, 2027',
    );
  });

  test('the budget error says the range, in the reader\'s digits', () {
    expect(
      const StintWords().budgetError,
      'Enter whole hours, from 1 to 9,999.',
    );
    expect(
      const StintWords(StintLanguage.es).budgetError,
      'Escribe horas enteras, de 1 a 9999.',
    );
    expect(
      const StintWords(StintLanguage.zh).budgetError,
      '请输入 1 到 9,999 之间的整数。',
    );
    expect(
      const StintWords(StintLanguage.ar).budgetError,
      'أدخل ساعات كاملة، من ١ إلى ٩٬٩٩٩.',
    );
  });

  test(
    'a budget field shows the open project, and keeps what is typed',
    () async {
      await c.refresh();
      final field = BudgetText(c);
      addTearDown(field.dispose);
      expect(field.showing('guide').text, '160');
      field.changed('170');
      expect((c.planOf('guide').budget, field.error), (170 * 60, null));
      field.text = '17x';
      field.changed('17x');
      expect(field.showing('guide').text, '17x');
      expect(field.error, c.words.budgetError);
      expect(field.showing('studio').text, '80');
      expect(field.error, isNull);
    },
  );

  test('the team reads its roles, current tasks and hours this week', () async {
    await c.refresh();
    expect(c.roleOf('sam'), 'Cartography');
    expect(c.currentTask('sam')?.id, 'ST-102');
    expect(c.weekMinutesOf('sam'), 25 * 60 + 30);
    expect(c.weekMinutesOf('maya'), c.totalMinutes(mondayOf(studyToday)));
    expect(c.projectsWith('leo'), ['guide', 'workshops']);
    expect(c.peopleOn('studio'), ['Maya Reed', 'Inez Park', 'Sam Okafor']);
    expect(c.openTasksIn('studio'), greaterThan(0));
  });

  test('the Projects words read in each language', () {
    const ar = StintWords(StintLanguage.ar), zh = StintWords(StintLanguage.zh);
    expect(ar.usedOfBudget(118 * 60, 160 * 60), '١١٨\u00a0س من ١٦٠\u00a0س');
    expect(zh.moveTo(ProjectStage.review), '进入“审核”阶段');
    expect(
      const StintWords().moveTo(ProjectStage.delivered),
      'Mark as delivered',
    );
    expect(
      const StintWords(StintLanguage.es).place(Place.projects),
      'Proyectos',
    );
  });
}
