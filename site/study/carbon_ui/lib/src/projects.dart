part of '../stint_carbon.dart';

extension _Projects on _WorkspaceState {
  /// Projects: the projects by client and, side by side on a wide window,
  /// the one open; or the team.
  Widget projectsPlace() => NavigatorPopHandler<void>(
    onPopWithResult: (_) => projectNavigator.currentState?.maybePop(),
    child: Semantics(
      explicitChildNodes: true,
      child: Navigator(
        key: projectNavigator,
        onGenerateRoute: (_) => _root(
          (ctx) => ListenableBuilder(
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
                  // Side by side, a hairline stands between the panes, as
                  // between Carbon's panels.
                  listBuilder: (_) => _Seam(
                    shown: sideBySide,
                    child: sideBySide
                        ? StintPane.list(child: _projectList(tree: true))
                        : _projectList(tree: false),
                  ),
                  detailRouteBuilder: (builder) =>
                      CarbonPageRoute<void>(builder: builder),
                  detailBuilder: (_, id) => sideBySide
                      ? StintPane.detail(child: _projectPage(id, pushed: false))
                      : _projectPage(id, pushed: true),
                  emptyDetailBuilder: (_) => CarbonScreen(
                    topBar: CarbonAppBar(title: Text(w.projects)),
                    scroll: false,
                    body: _centred(
                      Visibility(
                        visible: c.state == DataState.ready,
                        child: CarbonStatusView(
                          status: CarbonStatus.empty,
                          icon: const Icon(CarbonIcons.folder),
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
  Widget get _projectTabs => CarbonTabBar<ProjectView>(
    semanticLabel: w.projects,
    value: c.projectView,
    onChanged: c.showProjects,
    tabs: [
      CarbonSegment(value: ProjectView.projects, label: w.projects),
      CarbonSegment(value: ProjectView.team, label: w.team),
    ],
  );

  CarbonAppBar get _projectsBar =>
      CarbonAppBar(title: Text(w.projects), actions: [command]);

  /// The projects under their clients: a tree on a wide window, a group of
  /// rows for each client on a phone.
  Widget _projectList({required bool tree}) => CarbonScreen(
    topBar: _projectsBar,
    body: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: CarbonSpacing.spacing05,
      children: [
        _projectTabs,
        dataBody(
          () => tree
              ? CarbonTree<String>(
                  controller: projectTree.controller,
                  labelOf: projectTree.labelOf,
                  onActivate: projectTree.activate,
                  semanticLabel: w.projectsByClient,
                  iconOf: (node) => Icon(
                    projectTree.controller.hasChildren(node)
                        ? CarbonIcons.catalog
                        : CarbonIcons.folder,
                  ),
                )
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: CarbonSpacing.spacing06,
                  children: [
                    for (final client in c.clientsWithWork)
                      _clientGroup(client.id, [
                        for (final plan in c.projectsFor(client.id))
                          CarbonListTile(
                            title: Text(c.projectName(plan.project)),
                            subtitle: Text(
                              w.metaLine([
                                w.stageName(plan.stage),
                                w.usedOfBudget(
                                  c.minutesOn(plan.project),
                                  plan.budget,
                                ),
                              ]),
                            ),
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

  /// A client's projects under its name, as Today's sections stand.
  Widget _clientGroup(String client, List<Widget> rows) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      CarbonSectionHeader(Text(c.clientName(client))),
      CarbonListGroup(children: rows),
    ],
  );

  /// A section's name on a project's page.
  Widget _heading(String text, CarbonThemeData theme) => Semantics(
    header: true,
    child: Text(text, style: theme.textTheme.heading02),
  );

  /// The people on [plan], their avatars overlapping, the lead first.
  Widget _people(ProjectPlan plan, {int most = 4}) => Semantics(
    label: w.peopleOn(c.peopleOn(plan.project)),
    child: ExcludeSemantics(
      child: CarbonAvatarGroup(
        max: most,
        avatars: [
          for (final person in plan.members)
            CarbonAvatar(name: c.personName(person), size: 32),
        ],
      ),
    ),
  );

  /// [child], with [person]'s facts in a card as a pointer rests on it.
  Widget _personCard(String person, Widget child) => KeyedSubtree(
    key: ValueKey('person-$person'),
    child: CarbonHoverCard(content: (_) => _personFacts(person), child: child),
  );

  /// Who [person] is, what they are on now and their week so far.
  Widget _personFacts(String person) {
    final theme = CarbonTheme.of(context);
    final type = theme.textTheme, colors = theme.colors;
    final task = c.currentTask(person);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      spacing: CarbonSpacing.spacing02,
      children: [
        Text(c.personName(person), style: type.headingCompact01),
        Text(
          c.roleOf(person),
          style: type.bodyCompact01.copyWith(color: colors.textSecondary),
        ),
        Text(
          task == null ? w.noTimerRunning : w.nowOn(w.text(task.title)),
          style: type.bodyCompact01,
        ),
        Text(
          w.weekHours(c.weekMinutesOf(person)),
          style: type.label01.copyWith(color: colors.textSecondary),
        ),
      ],
    );
  }

  /// A project's page: its client and stage, its budget against the hours
  /// used, its dates, its hours week by week, its people and its tasks.
  /// [pushed]: a page over the list, with a key back to it.
  Widget _projectPage(String id, {required bool pushed}) => ListenableBuilder(
    listenable: budget,
    builder: (ctx, _) {
      if (c.data.plans[id] == null) return const SizedBox.shrink();
      final plan = c.planOf(id), used = c.minutesOn(id);
      final theme = CarbonTheme.of(ctx);
      final type = theme.textTheme, colors = theme.colors;
      final next = plan.stage.next;
      final chart = c.chartOf(id);
      final wide = MediaQuery.sizeOf(ctx).width >= _tabletWidth;
      List<RawChartPoint> points(List<double> ys) => [
        for (final (i, y) in ys.indexed) RawChartPoint(i.toDouble(), y),
      ];
      final budgetField = CarbonInputGroup(
        controller: budget.showing(id),
        labelText: w.budget,
        suffixText: w.hoursUnit,
        keyboardType: TextInputType.number,
        errorText: budget.error,
        onChanged: budget.changed,
      );
      final meter = CarbonMeter(
        label: Text(w.hoursUsed, style: type.label01),
        value: used / 60,
        max: plan.budget / 60,
        high: plan.budget / 60,
        valueText: Text(w.usedOfBudget(used, plan.budget)),
        semanticLabel: w.hoursUsed,
      );
      final dates = CarbonDateRangePicker(
        labelText: w.dates,
        value: CarbonDateRange(start: plan.start, end: plan.end),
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
        child: CarbonScreen(
          topBar: CarbonAppBar(
            title: Text(c.projectName(id)),
            onBack: pushed ? () => c.openProject(null) : null,
            actions: [if (pushed) command],
          ),
          maxWidth: _formWidth,
          body: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: CarbonSpacing.spacing07,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: CarbonSpacing.spacing05,
                children: [
                  Row(
                    spacing: CarbonSpacing.spacing05,
                    children: [
                      Expanded(
                        child: Text(
                          c.clientName(plan.client),
                          style: type.label01.copyWith(
                            color: colors.textSecondary,
                          ),
                        ),
                      ),
                      _people(plan),
                    ],
                  ),
                  // Carbon's step is 128 across; where the four don't fit,
                  // its vertical form, so every name reads whole.
                  LayoutBuilder(
                    builder: (context, box) => CarbonStepProgress(
                      steps: [
                        for (final stage in ProjectStage.values)
                          Text(w.stageName(stage)),
                      ],
                      currentStep: plan.stage.index,
                      vertical: box.maxWidth < ProjectStage.values.length * 128,
                    ),
                  ),
                  if (next != null)
                    Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: CarbonButton(
                        icon: const Icon(CarbonIcons.arrowRight),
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
                  spacing: CarbonSpacing.spacing05,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: CarbonSpacing.spacing07,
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
                  spacing: CarbonSpacing.spacing05,
                  children: [budgetField, dates, meter],
                ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: CarbonSpacing.spacing05,
                children: [
                  _heading(w.hoursToDate, theme),
                  CarbonAreaChart(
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
                spacing: CarbonSpacing.spacing05,
                children: [
                  _heading(w.team, theme),
                  Wrap(
                    spacing: CarbonSpacing.spacing06,
                    runSpacing: CarbonSpacing.spacing04,
                    children: [
                      for (final (i, person) in plan.members.indexed)
                        _personCard(
                          person,
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            spacing: CarbonSpacing.spacing03,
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
                                  style: type.bodyCompact01,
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
                spacing: CarbonSpacing.spacing04,
                children: [
                  _heading(w.tasks, theme),
                  Text(w.openTaskCount(c.openTasksIn(id)), style: type.body01),
                  Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: CarbonButton(
                      icon: const Icon(CarbonIcons.listChecked),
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
  Widget _teamPage() => CarbonScreen(
    topBar: _projectsBar,
    maxWidth: _measure,
    body: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: CarbonSpacing.spacing05,
      children: [
        _projectTabs,
        dataBody(
          () => CarbonListGroup(
            children: [
              for (final person in team)
                CarbonListTile(
                  leading: _Avatar(
                    id: person.id,
                    name: c.personName(person.id),
                  ),
                  title: Text(c.personName(person.id)),
                  subtitle: Text(
                    w.metaLine([
                      c.roleOf(person.id),
                      switch (c.currentTask(person.id)) {
                        final task? => w.nowOn(w.text(task.title)),
                        null => w.noTimerRunning,
                      },
                    ]),
                  ),
                  value: w.weekHours(c.weekMinutesOf(person.id)),
                ),
            ],
          ),
        ),
      ],
    ),
  );
}
