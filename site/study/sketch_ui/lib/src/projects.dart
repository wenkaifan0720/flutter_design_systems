part of '../stint_sketch.dart';

extension _Projects on _WorkspaceState {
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
                        ? StintPane.list(child: _projectList(tree: true))
                        : _projectList(tree: false),
                  ),
                  detailRouteBuilder: (builder) =>
                      SketchPageRoute<void>(builder: builder),
                  detailBuilder: (_, id) => sideBySide
                      ? StintPane.detail(child: _projectPage(id, pushed: false))
                      : _projectPage(id, pushed: true),
                  emptyDetailBuilder: (_) => SketchScreen(
                    topBar: SketchAppBar(title: Text(w.projects)),
                    scroll: false,
                    body: _centred(
                      Visibility(
                        visible: c.state == DataState.ready,
                        child: SketchStatusView(
                          status: SketchStatus.empty,
                          icon: const Icon(LucideIcons.folderOpen),
                          title: Text(w.chooseProject),
                          message: Text(w.chooseProjectHelp),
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
  Widget get _projectTabs => SketchTabBar<ProjectView>(
    key: projectTabs,
    semanticLabel: w.projects,
    value: c.projectView,
    onChanged: c.showProjects,
    tabs: [
      SketchSegment(value: ProjectView.projects, label: w.projects),
      SketchSegment(value: ProjectView.team, label: w.team),
    ],
  );

  /// The place's bar.
  Widget get _projectsBar =>
      SketchAppBar(title: Text(w.projects), actions: [command]);

  /// The list pane, as the task list's stands.
  Widget _listPane(bool sideBySide, Widget child) => child;

  /// The projects under their clients: a tree on a wide window, a group of
  /// rows for each client on a phone.
  Widget _projectList({required bool tree}) => SketchScreen(
    topBar: _projectsBar,
    body: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: SketchSpacing.regular,
      children: [
        _projectTabs,
        dataBody(
          () => tree
              ? SketchTree<String>(
                  controller: projectTree.controller,
                  labelOf: projectTree.labelOf,
                  onActivate: projectTree.activate,
                  semanticLabel: w.projectsByClient,
                  iconOf: (node) => Icon(
                    projectTree.controller.hasChildren(node)
                        ? LucideIcons.building2
                        : LucideIcons.folder,
                  ),
                )
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: SketchSpacing.large,
                  children: [
                    for (final client in c.clientsWithWork)
                      _clientGroup(client.id, [
                        for (final plan in c.projectsFor(client.id))
                          SketchListTile(
                            title: Text(c.projectName(plan.project)),
                            subtitle: Text(_projectLine(plan)),
                            trailing: _people(plan, most: 3),
                            onTap: () => c.openProject(plan.project),
                          ),
                      ]),
                  ],
                ),
        ),
      ],
    ),
  );

  /// A client's projects under its name.
  Widget _clientGroup(String client, List<Widget> rows) =>
      SketchListGroup(header: Text(c.clientName(client)), children: rows);

  /// The line under a project's name: its stage and its hours of the budget.
  String _projectLine(ProjectPlan plan) => w.metaLine([
    w.stageName(plan.stage),
    w.usedOfBudget(c.minutesOn(plan.project), plan.budget),
  ]);

  /// The people on [plan], their avatars overlapping, the lead first.
  Widget _people(ProjectPlan plan, {int most = 4}) => Semantics(
    label: w.peopleOn(c.peopleOn(plan.project)),
    child: ExcludeSemantics(
      child: SketchAvatarGroup(
        max: most,
        avatars: [
          for (final person in plan.members)
            SketchAvatar(name: c.personName(person), size: 32),
        ],
      ),
    ),
  );

  /// [child], with [person]'s facts in a card as a pointer rests on it.
  Widget _personCard(String person, Widget child) => KeyedSubtree(
    key: ValueKey('person-$person'),
    child: SketchHoverCard(content: (_) => _personFacts(person), child: child),
  );

  /// Who [person] is, what they are on now and their week so far.
  Widget _personFacts(String person) {
    final theme = SketchTheme.of(context);
    final type = theme.textTheme, colors = theme.colors;
    final task = c.currentTask(person);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      spacing: SketchSpacing.tight,
      children: [
        Text(c.personName(person), style: type.label),
        Text(
          c.roleOf(person),
          style: type.bodySmall.copyWith(color: colors.textMuted),
        ),
        Text(
          task == null ? w.noTimerRunning : w.nowOn(w.text(task.title)),
          style: type.body,
        ),
        Text(
          w.weekHours(c.weekMinutesOf(person)),
          style: type.bodySmall.copyWith(color: colors.textMuted),
        ),
      ],
    );
  }

  /// A section's name on a project's page.
  Widget _heading(String text) => Semantics(
    header: true,
    child: Text(text, style: SketchTheme.of(context).textTheme.title),
  );

  /// A project's page: its client and stage, its budget against the hours
  /// used, its dates, its hours week by week, its people and its tasks.
  /// [pushed]: a page over the list, with a key back to it.
  Widget _projectPage(String id, {required bool pushed}) => ListenableBuilder(
    listenable: budget,
    builder: (ctx, _) {
      if (c.data.plans[id] == null) return const SizedBox.shrink();
      final plan = c.planOf(id), used = c.minutesOn(id);
      final theme = SketchTheme.of(ctx);
      final type = theme.textTheme, colors = theme.colors;
      final next = plan.stage.next;
      final chart = c.chartOf(id);
      final wide = MediaQuery.sizeOf(ctx).width >= 600;
      List<RawChartPoint> points(List<double> ys) => [
        for (final (i, y) in ys.indexed) RawChartPoint(i.toDouble(), y),
      ];
      final budgetField = SketchInputGroup(
        controller: budget.showing(id),
        labelText: w.budget,
        suffixText: w.hoursUnit,
        keyboardType: TextInputType.number,
        errorText: budget.error,
        onChanged: budget.changed,
      );
      final meter = SketchMeter(
        label: Text(
          w.hoursUsed,
          style: type.label.copyWith(color: colors.text),
        ),
        value: used / 60,
        max: plan.budget / 60,
        high: plan.budget / 60,
        valueText: Text(w.usedOfBudget(used, plan.budget)),
        semanticLabel: w.hoursUsed,
      );
      final dates = SketchDateRangePicker(
        labelText: w.dates,
        value: SketchDateRange(start: plan.start, end: plan.end),
        firstDate: DateTime(2026),
        lastDate: DateTime(2027, 12, 31),
        currentDate: studyToday,
        onChanged: (range) {
          if (range != null) c.setDates(id, range.start, range.end);
        },
      );
      return PopScope<Object?>(
        canPop: false,
        onPopInvokedWithResult: (didPop, _) {
          if (!didPop) c.openProject(null);
        },
        child: SketchScreen(
          topBar: SketchAppBar(
            title: Text(c.projectName(id)),
            onBack: pushed ? () => c.openProject(null) : null,
            actions: [if (pushed) command],
          ),
          maxWidth: _readingWidth,
          body: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: SketchSpacing.large,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: SketchSpacing.regular,
                children: [
                  Row(
                    spacing: SketchSpacing.regular,
                    children: [
                      Expanded(
                        child: Text(
                          c.clientName(plan.client),
                          style: type.labelSmall.copyWith(
                            color: colors.textMuted,
                          ),
                        ),
                      ),
                      _people(plan),
                    ],
                  ),
                  StintSteps(
                    names: [
                      for (final s in ProjectStage.values) w.stageName(s),
                    ],
                    current: plan.stage.index,
                    heard: w.stageOf(plan.stage),
                    inset: SketchSpacing.tight,
                    styleOf: (step) => type.bodySmall.copyWith(
                      color: step == plan.stage.index
                          ? colors.text
                          : colors.textMuted,
                      fontWeight: step == plan.stage.index
                          ? FontWeight.w600
                          : null,
                    ),
                    builder: (names) => SketchStepProgress(
                      steps: [for (final name in names) Text(name)],
                      currentStep: plan.stage.index,
                    ),
                  ),
                  if (next != null)
                    Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: SketchButton(
                        icon: const Icon(LucideIcons.arrowRightDir),
                        onPressed: () => c.advanceStage(id),
                        child: Text(w.moveTo(next)),
                      ),
                    ),
                ],
              ),
              if (wide)
                // Budget and Dates side by side, level, and the hours used under
                // them across the whole width: nothing stands alone in a half.
                Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: SketchSpacing.regular,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: SketchSpacing.large,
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
                  spacing: SketchSpacing.regular,
                  children: [budgetField, dates, meter],
                ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: SketchSpacing.regular,
                children: [
                  _heading(w.hoursToDate),
                  SketchAreaChart(
                    height: 220,
                    xAxis: RawChartXAxis.band,
                    categories: chart.labels,
                    formatY: (hours) => w.wholeHours((hours * 60).round()),
                    semanticLabel: w.hoursToDate,
                    semanticSummary: w.hoursChartSummary(
                      used,
                      plan.budget,
                      chart.labels.length,
                    ),
                    series: [
                      RawChartSeries(
                        label: w.hoursSeries,
                        points: points(chart.hours),
                      ),
                      RawChartSeries(
                        label: w.budget,
                        points: points(chart.budget),
                      ),
                    ],
                  ),
                ],
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: SketchSpacing.regular,
                children: [
                  _heading(w.team),
                  Wrap(
                    spacing: SketchSpacing.large,
                    runSpacing: SketchSpacing.small,
                    children: [
                      for (final (i, person) in plan.members.indexed)
                        _personCard(
                          person,
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            spacing: SketchSpacing.small,
                            children: [
                              _Avatar(id: person, name: c.personName(person)),
                              Flexible(
                                child: Text(
                                  i == 0
                                      ? w.metaLine([
                                          c.personName(person),
                                          w.lead,
                                        ])
                                      : c.personName(person),
                                  style: type.body,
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
                spacing: SketchSpacing.regular,
                children: [
                  _heading(w.tasks),
                  Text(w.openTaskCount(c.openTasksIn(id)), style: type.body),
                  Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: SketchButton(
                      icon: const Icon(LucideIcons.listChecks),
                      onPressed: () => c.showProjectTasks(id),
                      child: Text(w.showTasks),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      );
    },
  );

  /// The team: each teammate's role, what they are on now and their week.
  Widget _teamPage(double place) => SketchScreen(
    topBar: _projectsBar,
    maxWidth: place,
    body: TabbedPage(
      place: place,
      spacing: SketchSpacing.regular,
      measure: _measure,
      tabs: _projectTabs,
      body: dataBody(
        () => SketchListGroup(
          children: [
            for (final person in team)
              SketchListTile(
                leading: _Avatar(id: person.id, name: c.personName(person.id)),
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
