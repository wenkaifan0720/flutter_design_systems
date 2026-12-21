part of '../stint_terminal.dart';

extension _Projects on _ConsoleState {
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
                if (c.projectView == ProjectView.team) return _teamPage();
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
                        ? StintPane.list(child: _projectList(tree: true))
                        : _projectList(tree: false),
                  ),
                  detailRouteBuilder: (builder) =>
                      TermPageRoute<void>(builder: builder),
                  detailBuilder: (_, id) => sideBySide
                      ? StintPane.detail(child: _projectPage(id, pushed: false))
                      : _projectPage(id, pushed: true),
                  emptyDetailBuilder: (_) => _Page(
                    children: [
                      const SizedBox.shrink(),
                      _centred(
                        Visibility(
                          visible: c.state == DataState.ready,
                          child: TermPane(
                            title: Text(w.projects),
                            child: TermEmptyState(
                              glyph: Text('>'),
                              title: Text(w.chooseProject),
                              message: Text(w.chooseProjectHelp),
                            ),
                          ),
                        ),
                      ),
                    ],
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
  Widget get _projectTabs => TermTabBar(
    selectedIndex: c.projectView.index,
    onTap: (i) => c.showProjects(ProjectView.values[i]),
    tabs: [Text(w.projects), Text(w.team)],
  );

  /// The place's bar.
  Widget get _projectsBar => _Heading(w.projects);

  /// The list pane, with its own notices beside the open project's.
  Widget _listPane(bool sideBySide, Widget child) =>
      notices.list(sideBySide: sideBySide, child: child);

  /// [child] at most [width] wide, at the page's start.
  Widget _measured(double width, Widget child) => Align(
    alignment: AlignmentDirectional.topStart,
    child: ConstrainedBox(
      constraints: BoxConstraints(maxWidth: width),
      child: child,
    ),
  );

  Widget _centred(Widget child) => child;

  /// The projects under their clients: a tree on a wide window, a group of
  /// rows for each client on a phone.
  Widget _projectList({required bool tree}) => _Page(
    children: [
      _projectsBar,
      Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 12.0,
        children: [
          _projectTabs,
          content(
            () => tree
                ? TermTree<String>(
                    controller: projectTree.controller,
                    labelOf: projectTree.labelOf,
                    onActivate: projectTree.activate,
                    semanticLabel: w.projectsByClient,
                  )
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: 16.0,
                    children: [
                      for (final client in c.clientsWithWork)
                        _clientGroup(client.id, [
                          for (final plan in c.projectsFor(client.id))
                            TermListTile(
                              title: Text(c.projectName(plan.project)),
                              subtitle: Text(_projectLine(plan)),
                              trailing: _people(plan, most: 3),
                              selected: plan.project == c.openedProject,
                              onTap: () => c.openProject(plan.project),
                            ),
                        ]),
                    ],
                  ),
          ),
        ],
      ),
    ],
  );

  /// A client's projects under its name.
  Widget _clientGroup(String client, List<Widget> rows) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      TermSectionHeader(title: Text(c.clientName(client))),
      ...rows,
    ],
  );

  /// The line under a project's name: its stage and its hours of the budget.
  String _projectLine(ProjectPlan plan) => w.metaLine([
    w.stageName(plan.stage),
    w.usedOfBudget(c.minutesOn(plan.project), plan.budget),
  ]);

  /// The people on [plan], their avatars overlapping, the lead first.
  Widget _people(ProjectPlan plan, {int most = 4}) => TermAvatarGroup(
    names: [for (final person in plan.members) c.personName(person)],
    max: most,
    semanticLabel: w.peopleOn(c.peopleOn(plan.project)),
  );

  /// [child], with [person]'s facts in a card as a pointer rests on it.
  Widget _personCard(String person, Widget child) => KeyedSubtree(
    key: ValueKey('person-$person'),
    child: TermHoverCard(
      title: Text(c.personName(person)),
      builder: (_) => _personFacts(person),
      child: child,
    ),
  );

  /// What [person] does, what they are on now and their week so far: the
  /// card's title names them.
  Widget _personFacts(String person) {
    final t = TermTheme.of(context);
    final task = c.currentTask(person);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      spacing: 4.0,
      children: [
        Text(c.roleOf(person), style: t.dimStyle),
        Text(
          task == null ? w.noTimerRunning : w.nowOn(w.text(task.title)),
          style: t.textStyle,
        ),
        Text(w.weekHours(c.weekMinutesOf(person)), style: t.dimStyle),
      ],
    );
  }

  /// A section's name on a project's page.
  Widget _heading(String text) => _Heading(text);

  /// A project's page: its client and stage, its budget against the hours
  /// used, its dates, its hours week by week, its people and its tasks.
  /// [pushed]: a page over the list, with a key back to it.
  Widget _projectPage(String id, {required bool pushed}) => ListenableBuilder(
    listenable: budget,
    builder: (ctx, _) {
      if (c.data.plans[id] == null) return const SizedBox.shrink();
      final plan = c.planOf(id), used = c.minutesOn(id);
      final t = TermTheme.of(ctx);
      final next = plan.stage.next;
      final chart = c.chartOf(id);
      final wide = MediaQuery.sizeOf(ctx).width >= 600;
      final budgetField = TermTextField(
        controller: budget.showing(id),
        labelText: w.budget,
        suffixText: w.hoursUnit,
        keyboardType: TextInputType.number,
        errorText: budget.error,
        onChanged: budget.changed,
      );
      final meter = TermMeter(
        label: Text(
          w.hoursUsed,
          style: t.textStyle.copyWith(color: t.foreground),
        ),
        value: used / plan.budget,
        reading: Text(w.usedOfBudget(used, plan.budget)),
        high: 0.9,
        full: 1,
      );
      final dates = TermDateRangePicker(
        labelText: w.dates,
        value: RawDateRange(plan.start, plan.end),
        firstDate: DateTime(2026),
        lastDate: DateTime(2027, 12, 31),
        currentDate: studyToday,
        onChanged: (range) {
          if (range.end case final end?) c.setDates(id, range.start, end);
        },
      );
      return PopScope<Object?>(
        canPop: false,
        onPopInvokedWithResult: (didPop, _) {
          if (!didPop) c.openProject(null);
        },
        child: _Page(
          children: [
            Row(
              children: [
                if (pushed) ...[
                  act(w.arabic ? '→' : '←', w.back, () => c.openProject(null)),
                  SizedBox(width: context.termGrid.cellWidth),
                ],
                Expanded(child: _Heading(c.projectName(id))),
              ],
            ),
            _measured(
              720,
              Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 16.0,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: 12.0,
                    children: [
                      Row(
                        spacing: 12.0,
                        children: [
                          Expanded(
                            child: Text(
                              c.clientName(plan.client),
                              style: t.dimStyle,
                            ),
                          ),
                          _people(plan),
                        ],
                      ),
                      TermSteps(
                        steps: [
                          for (final stage in ProjectStage.values)
                            (
                              label: w.stageName(stage),
                              state: stage.index < plan.stage.index
                                  ? TermStepState.done
                                  : stage == plan.stage
                                  ? TermStepState.current
                                  : TermStepState.upcoming,
                            ),
                        ],
                      ),
                      if (next != null)
                        Align(
                          alignment: AlignmentDirectional.centerStart,
                          child: TermButton(
                            label: Text(w.moveTo(next)),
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
                      spacing: 12.0,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          spacing: 16.0,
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
                      spacing: 12.0,
                      children: [budgetField, dates, meter],
                    ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: 12.0,
                    children: [
                      _heading(w.hoursToDate),
                      TermAreaChart(
                        semanticLabel: w.hoursToDate,
                        min: 0,
                        xLabels: (chart.labels.first, chart.labels.last),
                        series: [
                          TermSeries(label: w.hoursSeries, values: chart.hours),
                          TermSeries(label: w.budget, values: chart.budget),
                        ],
                      ),
                    ],
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: 12.0,
                    children: [
                      _heading(w.team),
                      Wrap(
                        spacing: 16.0,
                        runSpacing: 4.0,
                        children: [
                          for (final (i, person) in plan.members.indexed)
                            _personCard(
                              person,
                              Row(
                                mainAxisSize: MainAxisSize.min,
                                spacing: 4.0,
                                children: [
                                  TermAvatar(name: c.personName(person)),
                                  Flexible(
                                    child: Text(
                                      i == 0
                                          ? w.metaLine([
                                              c.personName(person),
                                              w.lead,
                                            ])
                                          : c.personName(person),
                                      style: t.textStyle,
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
                    spacing: 12.0,
                    children: [
                      _heading(w.tasks),
                      Text(
                        w.openTaskCount(c.openTasksIn(id)),
                        style: t.textStyle,
                      ),
                      Align(
                        alignment: AlignmentDirectional.centerStart,
                        child: TermButton(
                          label: Text(w.showTasks),
                          onPressed: () => c.showProjectTasks(id),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    },
  );

  /// The team: each teammate's role, what they are on now and their week.
  /// A row on one line (a desk's) has the role and the task beside the name
  /// and the week at the end, a column of hours; a narrow one has them under
  /// the name, the week on the role's line and the task on its own.
  Widget _teamPage() => _Page(
    children: [
      _projectsBar,
      _measured(
        960,
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 12.0,
          children: [
            _projectTabs,
            content(
              () => LayoutBuilder(
                builder: (ctx, box) {
                  final grid = ctx.termGrid;
                  final oneLine =
                      box.maxWidth >= grid.cols(TermListTile.besideCols);
                  // The names' column: an avatar (its initials and a cell
                  // either side), a cell, the longest name and two cells.
                  var longest = 0;
                  for (final person in team) {
                    final name = c.personName(person.id);
                    final cols = (grid.widthOf(name) / grid.cellWidth).ceil();
                    if (cols > longest) longest = cols;
                  }
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      for (final person in team)
                        TermListTile(
                          leading: TermAvatar(
                            name: c.personName(person.id),
                            lines: 2,
                          ),
                          title: Text(c.personName(person.id)),
                          titleCols: 4 + 1 + longest + 2,
                          subtitle: Text(
                            oneLine
                                ? w.metaLine([
                                    c.roleOf(person.id),
                                    _nowOf(person.id),
                                  ])
                                : [
                                    w.metaLine([
                                      c.roleOf(person.id),
                                      w.weekHours(c.weekMinutesOf(person.id)),
                                    ]),
                                    _nowOf(person.id),
                                  ].join('\n'),
                          ),
                          trailing: oneLine
                              ? Text(w.weekHours(c.weekMinutesOf(person.id)))
                              : null,
                        ),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    ],
  );

  /// What [person] is on now.
  String _nowOf(String person) => switch (c.currentTask(person)) {
    final task? => w.nowOn(w.text(task.title)),
    null => w.noTimerRunning,
  };
}
