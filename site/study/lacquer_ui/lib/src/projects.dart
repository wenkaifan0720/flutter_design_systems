part of '../stint_lacquer.dart';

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
                      LacquerPageRoute<void>(builder: builder),
                  detailBuilder: (_, id) => sideBySide
                      ? StintPane.detail(child: _projectPage(id, pushed: false))
                      : _projectPage(id, pushed: true),
                  emptyDetailBuilder: (_) => LacquerScreen(
                    topBar: LacquerAppBar(title: Text(w.projects)),
                    scroll: false,
                    body: _centred(
                      Visibility(
                        visible: c.state == DataState.ready,
                        child: LacquerStatusView(
                          status: LacquerStatus.empty,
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
  Widget get _projectTabs => LacquerTabBar<ProjectView>(
    semanticLabel: w.projects,
    value: c.projectView,
    onChanged: c.showProjects,
    tabs: [
      LacquerSegment(value: ProjectView.projects, label: Text(w.projects)),
      LacquerSegment(value: ProjectView.team, label: Text(w.team)),
    ],
  );

  /// The place's bar.
  Widget get _projectsBar =>
      LacquerAppBar(title: Text(w.projects), actions: [command]);

  /// The list pane, as the task list's stands.
  Widget _listPane(bool sideBySide, Widget child) => child;

  /// The projects under their clients: a tree on a wide window, a group of
  /// rows for each client on a phone.
  Widget _projectList({required bool tree}) => LacquerScreen(
    topBar: _projectsBar,
    body: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: LacquerSpacing.regular,
      children: [
        _projectTabs,
        dataBody(
          () => tree
              ? LacquerTree<String>(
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
                  spacing: LacquerSpacing.large,
                  children: [
                    for (final client in c.clientsWithWork)
                      _clientGroup(client.id, [
                        for (final plan in c.projectsFor(client.id))
                          LacquerListTile(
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
  Widget _clientGroup(String client, List<Widget> rows) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: LacquerSpacing.small,
    children: [
      Semantics(
        header: true,
        child: Text(
          c.clientName(client),
          style: LacquerTheme.of(context).textTheme.label
              .copyWith(color: LacquerTheme.of(context).colors.textMuted),
        ),
      ),
      LacquerListGroup(children: rows),
    ],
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
      child: LacquerAvatarGroup(
        max: most,
        avatars: [
          for (final person in plan.members)
            LacquerAvatar(name: c.personName(person), size: 32),
        ],
      ),
    ),
  );

  /// [child], with [person]'s facts in a card as a pointer rests on it.
  Widget _personCard(String person, Widget child) => KeyedSubtree(
    key: ValueKey('person-$person'),
    child: LacquerHoverCard(content: (_) => _personFacts(person), child: child),
  );

  /// Who [person] is, what they are on now and their week so far.
  Widget _personFacts(String person) {
    final theme = LacquerTheme.of(context);
    final type = theme.textTheme, colors = theme.colors;
    final task = c.currentTask(person);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      spacing: LacquerSpacing.tight,
      children: [
        Text(c.personName(person), style: type.label),
        Text(
          c.roleOf(person),
          style: type.secondary.copyWith(color: colors.textMuted),
        ),
        Text(
          task == null ? w.noTimerRunning : w.nowOn(w.text(task.title)),
          style: type.body,
        ),
        Text(
          w.weekHours(c.weekMinutesOf(person)),
          style: type.secondary.copyWith(color: colors.textMuted),
        ),
      ],
    );
  }

  /// A section's name on a project's page.
  Widget _heading(String text) => Semantics(
    header: true,
    child: Text(text, style: LacquerTheme.of(context).textTheme.heading),
  );

  /// A project's page: its client and stage, its budget against the hours
  /// used, its dates, its hours week by week, its people and its tasks.
  /// [pushed]: a page over the list, with a key back to it.
  Widget _projectPage(String id, {required bool pushed}) => ListenableBuilder(
    listenable: budget,
    builder: (ctx, _) {
      if (c.data.plans[id] == null) return const SizedBox.shrink();
      final plan = c.planOf(id), used = c.minutesOn(id);
      final theme = LacquerTheme.of(ctx);
      final type = theme.textTheme, colors = theme.colors;
      final next = plan.stage.next;
      final chart = c.chartOf(id);
      final wide = MediaQuery.sizeOf(ctx).width >= 600;
      List<RawChartPoint> points(List<double> ys) => [
        for (final (i, y) in ys.indexed) RawChartPoint(i.toDouble(), y),
      ];
      final budgetField = LacquerInputGroup(
        controller: budget.showing(id),
        labelText: w.budget,
        suffixText: w.hoursUnit,
        keyboardType: TextInputType.number,
        errorText: budget.error,
        onChanged: budget.changed,
      );
      // Its name in the fields' tracked capitals, heard as written.
      final meter = Semantics(
        label: w.hoursUsed,
        value: w.usedOfBudget(used, plan.budget),
        child: ExcludeSemantics(
          child: LacquerMeter(
            label: Text(
              upperCaseFor(w.hoursUsed, Localizations.maybeLocaleOf(ctx)),
              style: type.label.copyWith(color: colors.textMuted),
            ),
            value: used / 60,
            max: plan.budget / 60,
            high: plan.budget / 60,
            valueText: w.usedOfBudget(used, plan.budget),
          ),
        ),
      );
      final dates = LacquerDateRangePicker(
        labelText: w.dates,
        value: LacquerDateRange(start: plan.start, end: plan.end),
        firstDate: DateTime(2026),
        lastDate: DateTime(2027, 12, 31),
        currentDate: studyToday,
        onChanged: (range) => c.setDates(id, range.start, range.end),
      );
      return PopScope<Object?>(
        canPop: false,
        onPopInvokedWithResult: (didPop, _) {
          if (!didPop) c.openProject(null);
        },
        child: LacquerScreen(
          topBar: LacquerAppBar(
            title: Text(c.projectName(id)),
            onBack: pushed ? () => c.openProject(null) : null,
            backLabel: RawWidgetsLocalizations.of(context).backButtonTooltip,
            actions: [if (pushed) command],
          ),
          maxWidth: LacquerTheme.of(context).metrics.readingWidth,
          body: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: LacquerSpacing.large,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: LacquerSpacing.regular,
                children: [
                  Row(
                    spacing: LacquerSpacing.regular,
                    children: [
                      Expanded(
                        child: Text(
                          c.clientName(plan.client),
                          style: type.label.copyWith(color: colors.textMuted),
                        ),
                      ),
                      _people(plan),
                    ],
                  ),
                  LacquerStepProgress(
                    steps: [
                      for (final stage in ProjectStage.values)
                        Text(w.stageName(stage)),
                    ],
                    currentStep: plan.stage.index,
                  ),
                  if (next != null)
                    Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: LacquerButton(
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
                  spacing: LacquerSpacing.regular,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: LacquerSpacing.large,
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
                  spacing: LacquerSpacing.regular,
                  children: [budgetField, dates, meter],
                ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: LacquerSpacing.regular,
                children: [
                  _heading(w.hoursToDate),
                  LacquerAreaChart(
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
                spacing: LacquerSpacing.regular,
                children: [
                  _heading(w.team),
                  Wrap(
                    spacing: LacquerSpacing.large,
                    runSpacing: LacquerSpacing.small,
                    children: [
                      for (final (i, person) in plan.members.indexed)
                        _personCard(
                          person,
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            spacing: LacquerSpacing.small,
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
                spacing: LacquerSpacing.regular,
                children: [
                  _heading(w.tasks),
                  Text(w.openTaskCount(c.openTasksIn(id)), style: type.body),
                  Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: LacquerButton(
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
  Widget _teamPage() => LacquerScreen(
    topBar: _projectsBar,
    maxWidth: _measure,
    body: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: LacquerSpacing.regular,
      children: [
        _projectTabs,
        dataBody(
          () => LacquerListGroup(
            children: [
              for (final person in team)
                LacquerListTile(
                  leading: _Avatar(
                    id: person.id,
                    name: c.personName(person.id),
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
      ],
    ),
  );

  /// What [person] is on now.
  String _nowOf(String person) => switch (c.currentTask(person)) {
    final task? => w.nowOn(w.text(task.title)),
    null => w.noTimerRunning,
  };
}
