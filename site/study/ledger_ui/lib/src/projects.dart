part of '../stint_ledger.dart';

extension _Projects on _BookState {
  /// Projects: the projects by client and, side by side on a wide window,
  /// the one open; or the team.
  Widget projectsPlace() => NavigatorPopHandler<void>(
    onPopWithResult: (_) => projectNavigator.currentState?.maybePop(),
    child: Semantics(
      explicitChildNodes: true,
      child: Navigator(
        key: projectNavigator,
        onGenerateRoute: (_) => PageRouteBuilder<void>(
          transitionDuration: Duration.zero,
          reverseTransitionDuration: Duration.zero,
          pageBuilder: (ctx, _, _) => ListenableBuilder(
            listenable: c,
            builder: (ctx, _) => LayoutBuilder(
              builder: (_, panes) {
                if (c.projectView == ProjectView.team) {
                  return _teamPage(panes.maxWidth);
                }
                final sideBySide = PaneNotices.sideBySideAt(panes.maxWidth);
                return RawListDetail<String>(
                  sideBySide: sideBySide,
                  selectedItem: c.openedProject,
                  onSelectedItemChanged: (id) {
                    if (id == null) c.openProject(null);
                  },
                  listWidth: 400,
                  listBuilder: (_) => _listPane(
                    sideBySide,
                    sideBySide
                        ? StintPane.list(child: _projectList(tree: false))
                        : _projectList(tree: false),
                  ),
                  detailRouteBuilder: (builder) =>
                      LedgerPageRoute<void>(builder: builder),
                  detailBuilder: (_, id) => sideBySide
                      ? StintPane.detail(child: _projectPage(id, pushed: false))
                      : _projectPage(id, pushed: true),
                  emptyDetailBuilder: (_) => LedgerScreen(
                    topBar: null,
                    scrollable: false,
                    body: _centred(
                      Visibility(
                        visible: c.state == DataState.ready,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          spacing: 22,
                          children: [
                            DefaultTextStyle.merge(
                              style: ink.title,
                              child: Text(w.chooseProject),
                            ),
                            DefaultTextStyle.merge(
                              style: ink.body,
                              child: Text(w.chooseProjectHelp),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ),
    ),
  );

  /// The place's two views, under its bar.
  Widget get _projectTabs => LedgerTabs(
    key: projectTabs,
    selectedIndex: c.projectView.index,
    onSelected: (i) => c.showProjects(ProjectView.values[i]),
    tabs: [Text(w.projects), Text(w.team)],
  );

  /// The place's bar.
  Widget get _projectsBar => bar(w.projects);

  /// The list pane: Ledger's panes stand side by side with no seam.
  Widget _listPane(bool sideBySide, Widget child) => child;

  /// [child] at most [width] wide, at the page's start.
  Widget _measured(double width, Widget child) => Align(
    alignment: AlignmentDirectional.topStart,
    child: ConstrainedBox(
      constraints: BoxConstraints(maxWidth: width),
      child: child,
    ),
  );

  Widget _centred(Widget child) => child;

  /// The hours to date against the budget, week by week: Ledger's goal
  /// chart, the budget its target's double rule.
  Widget _hoursChart(
    BuildContext ctx,
    ({List<String> labels, List<double> hours, List<double> budget}) chart,
    double budget,
  ) {
    final say = RawWidgetsLocalizations.of(ctx);
    String hours(double value) => w.wholeHoursFormat.format(value, say);
    final top = math.max(budget, chart.hours.lastOrNull ?? 0) * 1.15;
    final step = top <= 60
        ? 20.0
        : top <= 150
        ? 50.0
        : 100.0;
    final high = (top / step).ceilToDouble() * step;
    final narrow = MediaQuery.sizeOf(ctx).width < 600;
    final last = chart.labels.length - 1;
    return LedgerGoalChart(
      history: [for (final (i, h) in chart.hours.indexed) (i, h)],
      months: chart.labels.length,
      target: budget,
      low: 0,
      high: high,
      grid: [
        for (var v = 0.0; v <= high; v += step) LedgerGridLine(v, hours(v)),
      ],
      targetLabel: Text('${w.budget} ${hours(budget)}'),
      // A phone keys every other week, and the last.
      keys: [
        for (final (i, label) in chart.labels.indexed)
          narrow && i.isOdd && i != last ? '' : label,
      ],
      now: last,
      semanticLabel: w.hoursToDate,
    );
  }

  /// The projects under their clients: a group of rows for each client.
  Widget _projectList({required bool tree}) => LedgerScreen(
    topBar: _projectsBar,
    body: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 16.0,
      children: [
        _projectTabs,
        load(
          () => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 28.0,
            children: [
              for (final client in c.clientsWithWork)
                _clientGroup(client.id, [
                  for (final plan in c.projectsFor(client.id))
                    _PressRow(
                      LedgerRow(
                        title: Text(c.projectName(plan.project)),
                        subtitle: Text(_projectLine(plan)),
                        // In large text the row is its words'; the project's
                        // page shows its people.
                        trailing: largeText(context)
                            ? null
                            : _people(plan, most: 3),
                      ),
                      semanticLabel: [
                        c.projectName(plan.project),
                        _projectLine(plan),
                        w.peopleOn(c.peopleOn(plan.project)),
                      ].join(', '),
                      onTap: () => c.openProject(plan.project),
                      chosen: plan.project == c.openedProject,
                    ),
                ]),
            ],
          ),
        ),
      ],
    ),
  );

  /// A client's projects under its name.
  Widget _clientGroup(String client, List<Widget> rows) => LedgerSection(
    head: LedgerHead(Text(c.clientName(client))),
    child: LedgerRows(children: rows),
  );

  /// The line under a project's name: its stage and its hours of the budget.
  String _projectLine(ProjectPlan plan) => w.metaLine([
    w.stageName(plan.stage),
    w.usedOfBudget(c.minutesOn(plan.project), plan.budget),
  ]);

  /// The people on [plan], their avatars overlapping, the lead first.
  Widget _people(ProjectPlan plan, {int most = 4}) => Semantics(
    label: w.peopleOn(c.peopleOn(plan.project)),
    child: ExcludeSemantics(
      child: LedgerAvatarStack(
        names: [
          for (final person in plan.members) w.avatarName(c.personName(person)),
        ],
        max: most,
        size: 28,
      ),
    ),
  );

  /// [child], with [person]'s facts named in a tooltip as a pointer rests
  /// on it (the Team tab has the rest).
  Widget _personCard(String person, Widget child) => KeyedSubtree(
    key: ValueKey('person-$person'),
    child: LedgerTooltip(message: c.personName(person), child: child),
  );

  /// A section's name on a project's page.
  Widget _heading(String text) => LedgerHead(Text(text));

  /// A project's page: its client and stage, its budget against the hours
  /// used, its dates, its hours week by week, its people and its tasks.
  /// [pushed]: a page over the list, with a key back to it.
  Widget _projectPage(String id, {required bool pushed}) => ListenableBuilder(
    listenable: budget,
    builder: (ctx, _) {
      if (c.data.plans[id] == null) return const SizedBox.shrink();
      final plan = c.planOf(id), used = c.minutesOn(id);
      final t = ctx.ledgerTheme;
      final next = plan.stage.next;
      final chart = c.chartOf(id);
      final wide = MediaQuery.sizeOf(ctx).width >= 600;
      final budgetField = LedgerInputGroup(
        controller: budget.showing(id),
        labelText: w.budget,
        after: Text(w.hoursUnit),
        keyboardType: TextInputType.number,
        errorText: budget.error,
        onChanged: budget.changed,
      );
      final meter = LedgerField(
        labelText: w.hoursUsed,
        note: Text(w.usedOfBudget(used, plan.budget)),
        // The budget stands at four fifths, room left for going over.
        child: LedgerGauge(
          ratio: used / plan.budget,
          budgetAt: 0.8,
          semanticLabel: w.hoursUsed,
        ),
      );
      final dates = LedgerDateRangeField(
        labelText: w.dates,
        value: LedgerDateRange(plan.start, plan.end),
        firstDate: DateTime(2026),
        lastDate: DateTime(2027, 12, 31),
        currentDate: studyToday,
        spanLabel: (nights) => w.spanDays(nights + 1),
        onChanged: (span) {
          if (span.end case final end?) c.setDates(id, span.start, end);
        },
      );
      return PopScope<Object?>(
        canPop: false,
        onPopInvokedWithResult: (didPop, _) {
          if (!didPop) c.openProject(null);
        },
        child: LedgerScreen(
          topBar: LedgerTopBar(
            title: Text(c.projectName(id)),
            leading: pushed
                ? LedgerBack(
                    label: Text(w.projects),
                    onPressed: () => c.openProject(null),
                  )
                : null,
          ),
          body: _measured(
            720,
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 28.0,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: 16.0,
                  children: [
                    Row(
                      spacing: 16.0,
                      children: [
                        Expanded(
                          child: Text(
                            c.clientName(plan.client),
                            style: t.meta.colored(t.textSecondary),
                          ),
                        ),
                        _people(plan),
                      ],
                    ),
                    LayoutBuilder(
                      builder: (ctx, strip) {
                        final names = [
                          for (final stage in ProjectStage.values)
                            w.stageName(stage),
                        ];
                        // The size that keeps the longest name (Spanish's
                        // "Planificación") whole in its part of the strip.
                        final each = strip.maxWidth / names.length - 2;
                        final longest = names
                            .map(
                              (name) => textWidth(
                                ctx,
                                name.toUpperCase(),
                                t.meta.medium,
                              ),
                            )
                            .reduce(math.max);
                        return LedgerStepProgress(
                          steps: [for (final name in names) Text(name)],
                          currentStep: plan.stage.index,
                          style: longest <= each
                              ? null
                              : LedgerStyle(
                                  textStyle: WidgetStatePropertyAll(
                                    TextStyle(
                                      fontSize:
                                          t.meta.fontSize! * each / longest,
                                    ),
                                  ),
                                ),
                        );
                      },
                    ),
                    if (next != null)
                      Align(
                        alignment: AlignmentDirectional.centerStart,
                        child: LedgerButton(
                          Text(w.moveTo(next)),
                          icon: Icon(LucideIcons.arrowRight),
                          onPressed: () => c.advanceStage(id),
                        ),
                      ),
                  ],
                ),
                if (wide)
                  // Budget and Dates side by side, level, and the hours used under
                  // them across the whole width: nothing stands alone in a half.
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: 16.0,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        spacing: 28.0,
                        children: [
                          Expanded(child: budgetField),
                          Expanded(child: dates),
                        ],
                      ),
                      meter,
                    ],
                  )
                else
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: 16.0,
                    children: [budgetField, dates, meter],
                  ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: 16.0,
                  children: [
                    _heading(w.hoursToDate),
                    _hoursChart(ctx, chart, plan.budget / 60),
                  ],
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: 16.0,
                  children: [
                    _heading(w.team),
                    Wrap(
                      spacing: 28.0,
                      runSpacing: 8.0,
                      children: [
                        for (final (i, person) in plan.members.indexed)
                          _personCard(
                            person,
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              spacing: 8.0,
                              children: [
                                ExcludeSemantics(
                                  child: LedgerAvatar(
                                    initials: _initials(c.personName(person)),
                                  ),
                                ),
                                Flexible(
                                  child: Text(
                                    i == 0
                                        ? w.metaLine([
                                            c.personName(person),
                                            w.lead,
                                          ])
                                        : c.personName(person),
                                    style: t.body,
                                  ),
                                ),
                              ],
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: 16.0,
                  children: [
                    _heading(w.tasks),
                    Text(w.openTaskCount(c.openTasksIn(id)), style: t.body),
                    Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: LedgerButton(
                        Text(w.showTasks),
                        icon: Icon(LucideIcons.listChecks),
                        onPressed: () => c.showProjectTasks(id),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      );
    },
  );

  /// The team: each teammate's role, what they are on now and their week.
  Widget _teamPage(double place) => LedgerScreen(
    topBar: _projectsBar,
    body: TabbedPage(
      place: place,
      spacing: 16.0,
      measure: 720,
      tabs: _projectTabs,
      body: load(
        () => LedgerRows(
          children: [
            for (final person in team)
              LedgerRow(
                leading: ExcludeSemantics(
                  child: LedgerAvatar(
                    initials: _initials(c.personName(person.id)),
                  ),
                ),
                title: Text(c.personName(person.id)),
                subtitle: Text(
                  [
                    w.metaLine([
                      c.roleOf(person.id),
                      w.weekHours(c.weekMinutesOf(person.id)),
                    ]),
                    _nowOf(person.id),
                  ].join('\n'),
                ),
              ),
          ],
        ),
      ),
    ),
  );

  /// What [person] is on now.
  String _nowOf(String person) => switch (c.currentTask(person)) {
    final task? => w.nowOn(w.text(task.title)),
    null => w.noTimerRunning,
  };
}

/// A person's initials, as the look's avatar groups draw them: the first
/// letters of their first two names.
String _initials(String name) => name
    .split(' ')
    .where((part) => part.isNotEmpty)
    .take(2)
    .map((part) => String.fromCharCode(part.runes.first).toUpperCase())
    .join();
