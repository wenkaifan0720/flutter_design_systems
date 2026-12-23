part of '../stint_cyberdeck.dart';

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
                      CyberdeckPageRoute<void>(builder: builder),
                  detailBuilder: (_, id) => sideBySide
                      ? StintPane.detail(child: _projectPage(id, pushed: false))
                      : _projectPage(id, pushed: true),
                  emptyDetailBuilder: (_) => CyberdeckScreen(
                    topBar: CyberdeckAppBar(title: Text(w.projects)),
                    scroll: false,
                    body: _centred(
                      Visibility(
                        visible: c.state == DataState.ready,
                        child: CyberdeckEmptyState(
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
  Widget get _projectTabs => CyberdeckTabBar(
    key: projectTabs,
    semanticLabel: w.projects,
    selectedIndex: c.projectView.index,
    onChanged: (i) => c.showProjects(ProjectView.values[i]),
    tabs: [Text(w.projects), Text(w.team)],
  );

  /// The place's bar.
  Widget get _projectsBar =>
      CyberdeckAppBar(title: Text(w.projects), actions: [command]);

  /// The list pane, as the task list's stands.
  Widget _listPane(bool sideBySide, Widget child) => child;

  /// The projects under their clients: a tree on a wide window, a group of
  /// rows for each client on a phone.
  Widget _projectList({required bool tree}) => CyberdeckScreen(
    topBar: _projectsBar,
    body: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: CyberdeckSpacing.regular,
      children: [
        _projectTabs,
        dataBody(
          () => tree
              ? CyberdeckTreeView<String>(
                  controller: projectTree.controller,
                  labelOf: projectTree.labelOf,
                  onActivate: projectTree.activate,
                  semanticLabel: w.projectsByClient,
                )
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: CyberdeckSpacing.large,
                  children: [
                    for (final client in c.clientsWithWork)
                      _clientGroup(client.id, [
                        for (final plan in c.projectsFor(client.id))
                          CyberdeckListTile(
                            title: Text(c.projectName(plan.project)),
                            subtitle: Text(_projectLine(plan)),
                            trailing: _people(plan, most: 3),
                            showRule: plan != c.projectsFor(client.id).last,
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
    children: [
      CyberdeckSectionHeader(title: Text(c.clientName(client))),
      CyberdeckDataFrame(children: rows),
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
      child: CyberdeckAvatarGroup(
        size: 32,
        overflowCount: plan.members.length > most
            ? plan.members.length - most
            : 0,
        avatars: [
          for (final person in plan.members.take(most))
            CyberdeckAvatar(
              initials: _initials(c.personName(person)),
              size: 32,
            ),
        ],
      ),
    ),
  );

  /// [child], with [person]'s facts in a card as a pointer rests on it.
  Widget _personCard(String person, Widget child) => KeyedSubtree(
    key: ValueKey('person-$person'),
    child: CyberdeckHoverCard(content: _personFacts(person), child: child),
  );

  /// Who [person] is, what they are on now and their week so far.
  Widget _personFacts(String person) {
    final theme = CyberdeckTheme.of(context);
    final type = theme.textTheme, colors = theme.colors;
    final task = c.currentTask(person);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      spacing: CyberdeckSpacing.tight,
      children: [
        Text(c.personName(person), style: type.bodyStrong),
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
    child: Text(text, style: CyberdeckTheme.of(context).textTheme.heading),
  );

  /// A project's page: its client and stage, its budget against the hours
  /// used, its dates, its hours week by week, its people and its tasks.
  /// [pushed]: a page over the list, with a key back to it.
  Widget _projectPage(String id, {required bool pushed}) => ListenableBuilder(
    listenable: budget,
    builder: (ctx, _) {
      if (c.data.plans[id] == null) return const SizedBox.shrink();
      final plan = c.planOf(id), used = c.minutesOn(id);
      final theme = CyberdeckTheme.of(ctx);
      final type = theme.textTheme, colors = theme.colors;
      final next = plan.stage.next;
      final chart = c.chartOf(id);
      final wide = MediaQuery.sizeOf(ctx).width >= 600;
      List<RawChartPoint> points(List<double> ys) => [
        for (final (i, y) in ys.indexed) RawChartPoint(i.toDouble(), y),
      ];
      final budgetField = CyberdeckInputGroup(
        controller: budget.showing(id),
        labelText: w.budget,
        suffix: Text(w.hoursUnit),
        keyboardType: TextInputType.number,
        errorText: budget.error,
        onChanged: budget.changed,
      );
      final meter = CyberdeckMeter(
        label: Text(w.hoursUsed),
        value: (used / plan.budget).clamp(0, 1).toDouble(),
        valueText: w.usedOfBudget(used, plan.budget),
        warningAt: 0.9,
        dangerAt: 1,
      );
      final dates = CyberdeckDateRangePicker(
        labelText: w.dates,
        value: RawDateRange(plan.start, plan.end),
        firstDate: DateTime(2026),
        lastDate: DateTime(2027, 12, 31),
        // A range half chosen waits for its end.
        onChanged: (range) {
          if (range?.end case final end?) c.setDates(id, range!.start, end);
        },
      );
      return PopScope<Object?>(
        canPop: false,
        onPopInvokedWithResult: (didPop, _) {
          if (!didPop) c.openProject(null);
        },
        child: CyberdeckScreen(
          topBar: CyberdeckAppBar(
            title: Text(c.projectName(id)),
            onBack: pushed ? () => c.openProject(null) : null,
            backLabel: w.back,
            actions: [if (pushed) command],
          ),
          maxWidth: CyberdeckMetrics.readingWidth,
          body: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: CyberdeckSpacing.large,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: CyberdeckSpacing.regular,
                children: [
                  Row(
                    spacing: CyberdeckSpacing.regular,
                    children: [
                      Expanded(
                        child: Text(
                          c.clientName(plan.client),
                          style: type.caption.copyWith(color: colors.textMuted),
                        ),
                      ),
                      _people(plan),
                    ],
                  ),
                  CyberdeckStepProgress(
                    steps: [
                      for (final stage in ProjectStage.values)
                        CyberdeckStep(label: Text(w.stageName(stage))),
                    ],
                    currentStep: plan.stage.index,
                  ),
                  if (next != null)
                    Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: CyberdeckButton(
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
                  spacing: CyberdeckSpacing.regular,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: CyberdeckSpacing.large,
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
                  spacing: CyberdeckSpacing.regular,
                  children: [budgetField, dates, meter],
                ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: CyberdeckSpacing.regular,
                children: [
                  _heading(w.hoursToDate),
                  CyberdeckAreaChart(
                    height: 220,
                    categories: chart.labels,
                    semanticLabel: w.hoursToDate,
                    series: [
                      // The budget behind, the hours to date in front of it.
                      RawChartSeries(
                        label: w.budget,
                        points: points(chart.budget),
                      ),
                      RawChartSeries(
                        label: w.hoursSeries,
                        points: points(chart.hours),
                      ),
                    ],
                  ),
                ],
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: CyberdeckSpacing.regular,
                children: [
                  _heading(w.team),
                  Wrap(
                    spacing: CyberdeckSpacing.large,
                    runSpacing: CyberdeckSpacing.small,
                    children: [
                      for (final (i, person) in plan.members.indexed)
                        _personCard(
                          person,
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            spacing: CyberdeckSpacing.small,
                            children: [
                              _Avatar(
                                id: person,
                                name: c.personName(person),
                                size: 32,
                              ),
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
                spacing: CyberdeckSpacing.regular,
                children: [
                  _heading(w.tasks),
                  Text(w.openTaskCount(c.openTasksIn(id)), style: type.body),
                  Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: CyberdeckButton(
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
  Widget _teamPage(double place) => CyberdeckScreen(
    topBar: _projectsBar,
    maxWidth: place,
    body: TabbedPage(
      place: place,
      spacing: CyberdeckSpacing.regular,
      measure: _measure,
      tabs: _projectTabs,
      body: dataBody(
        () => CyberdeckDataFrame(
          children: [
            for (final person in team)
              CyberdeckListTile(
                leading: _Avatar(
                  id: person.id,
                  name: c.personName(person.id),
                  size: 36,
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
                showRule: person != team.last,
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
