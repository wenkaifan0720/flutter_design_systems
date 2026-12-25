part of '../stint_appliance.dart';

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
                      AppliancePageRoute<void>(builder: builder),
                  detailBuilder: (_, id) => sideBySide
                      ? StintPane.detail(child: _projectPage(id, pushed: false))
                      : _projectPage(id, pushed: true),
                  emptyDetailBuilder: (_) => ApplianceScreen(
                    topBar: ApplianceAppBar(title: Text(w.projects)),
                    scroll: false,
                    body: _centred(
                      Visibility(
                        visible: c.state == DataState.ready,
                        child: ApplianceEmptyState(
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
  Widget get _projectTabs => ApplianceTabBar<ProjectView>(
    key: projectTabs,
    semanticLabel: w.projects,
    value: c.projectView,
    onChanged: c.showProjects,
    tabs: [
      ApplianceSegment(value: ProjectView.projects, label: Text(w.projects)),
      ApplianceSegment(value: ProjectView.team, label: Text(w.team)),
    ],
  );

  /// The place's bar.
  Widget get _projectsBar =>
      ApplianceAppBar(title: Text(w.projects), actions: [command]);

  /// The list pane, as the task list's stands.
  Widget _listPane(bool sideBySide, Widget child) => child;

  /// The commands key, as a page's bar has it.
  Widget get command => commandKey;

  /// The projects under their clients: a tree on a wide window, a group of
  /// rows for each client on a phone.
  Widget _projectList({required bool tree}) => ApplianceScreen(
    topBar: _projectsBar,
    body: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: ApplianceSpacing.regular,
      children: [
        _projectTabs,
        dataBody(
          () => tree
              ? ApplianceTree<String>(
                  controller: projectTree.controller,
                  labelOf: projectTree.labelOf,
                  onActivate: projectTree.activate,
                  semanticLabel: w.projectsByClient,
                )
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: ApplianceSpacing.large,
                  children: [
                    for (final client in c.clientsWithWork)
                      _clientGroup(client.id, [
                        for (final plan in c.projectsFor(client.id))
                          ApplianceListTile(
                            title: Text(
                              c.projectName(plan.project),
                              maxLines: 2,
                            ),
                            subtitle: Text(_projectLine(plan)),
                            // In large text the row is its words'; the project's page
                            // shows its people.
                            trailing: largeText(context)
                                ? null
                                : _people(plan, most: 3),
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
      ApplianceListGroup(header: Text(c.clientName(client)), children: rows);

  /// The line under a project's name: its stage and its hours of the budget.
  String _projectLine(ProjectPlan plan) => w.metaLine([
    w.stageName(plan.stage),
    w.usedOfBudget(c.minutesOn(plan.project), plan.budget),
  ]);

  /// The people on [plan], their avatars overlapping, the lead first.
  Widget _people(ProjectPlan plan, {int most = 4}) => Semantics(
    label: w.peopleOn(c.peopleOn(plan.project)),
    child: ExcludeSemantics(
      child: ApplianceAvatarGroup(
        max: most,
        names: [for (final person in plan.members) c.personName(person)],
      ),
    ),
  );

  /// [child], with [person]'s facts in a card as a pointer rests on it.
  Widget _personCard(String person, Widget child) => KeyedSubtree(
    key: ValueKey('person-$person'),
    child: ApplianceHoverCard(card: (_) => _personFacts(person), child: child),
  );

  /// Who [person] is, what they are on now and their week so far.
  Widget _personFacts(String person) {
    final theme = ApplianceTheme.of(context);
    final type = theme.textTheme, colors = theme.colors;
    final task = c.currentTask(person);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      spacing: ApplianceSpacing.tight,
      children: [
        Text(c.personName(person), style: type.body),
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
    child: Text(text, style: ApplianceTheme.of(context).textTheme.heading),
  );

  /// A project's page: its client and stage, its budget against the hours
  /// used, its dates, its hours week by week, its people and its tasks.
  /// [pushed]: a page over the list, with a key back to it.
  Widget _projectPage(String id, {required bool pushed}) => ListenableBuilder(
    listenable: budget,
    builder: (ctx, _) {
      if (c.data.plans[id] == null) return const SizedBox.shrink();
      final plan = c.planOf(id), used = c.minutesOn(id);
      final theme = ApplianceTheme.of(ctx);
      final type = theme.textTheme, colors = theme.colors;
      final next = plan.stage.next;
      final chart = c.chartOf(id);
      final wide = MediaQuery.sizeOf(ctx).width >= 600;
      final budgetField = ApplianceInputGroup(
        controller: budget.showing(id),
        labelText: w.budget,
        suffix: w.hoursUnit,
        keyboardType: TextInputType.number,
        errorText: budget.error,
        onChanged: budget.changed,
      );
      // The dial at the column's start, its name and figure beside it, as a
      // field's label and value read.
      final meter = Align(
        alignment: AlignmentDirectional.centerStart,
        child: ApplianceMeter(
          direction: Axis.horizontal,
          label: Text(
            w.hoursUsed,
            style: type.secondary.copyWith(
              fontWeight: FontWeight.w500,
              letterSpacing: type.secondary.letterSpacing ?? 0,
              color: colors.text,
            ),
          ),
          // The needle stops at the end of its scale past the budget; the
          // figure says by how much.
          value: (used / plan.budget).clamp(0, 1).toDouble(),
          valueText: w.usedOfBudget(used, plan.budget),
        ),
      );
      final dates = ApplianceDateRangePicker(
        labelText: w.dates,
        value: RawDateRange(plan.start, plan.end),
        firstDate: DateTime(2026),
        lastDate: DateTime(2027, 12, 31),
        currentDate: studyToday,
        // A range half chosen waits for its end.
        onChanged: (range) {
          if (range.end case final end?) c.setDates(id, range.start, end);
        },
      );
      return PopScope<Object?>(
        canPop: false,
        onPopInvokedWithResult: (didPop, _) {
          if (!didPop) c.openProject(null);
        },
        child: ApplianceScreen(
          topBar: ApplianceAppBar(
            title: Text(c.projectName(id)),
            onBack: pushed ? () => c.openProject(null) : null,
            actions: [if (pushed) command],
          ),
          maxWidth: 720,
          body: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: ApplianceSpacing.large,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: ApplianceSpacing.regular,
                children: [
                  Row(
                    spacing: ApplianceSpacing.regular,
                    children: [
                      Expanded(
                        child: Text(
                          c.clientName(plan.client),
                          style: type.legend.copyWith(color: colors.textMuted),
                        ),
                      ),
                      _people(plan),
                    ],
                  ),
                  ApplianceStepProgress(
                    steps: [
                      for (final stage in ProjectStage.values)
                        Text(w.stageName(stage)),
                    ],
                    current: plan.stage.index,
                  ),
                  if (next != null)
                    Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: ApplianceButton(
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
                  spacing: ApplianceSpacing.regular,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: ApplianceSpacing.large,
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
                  spacing: ApplianceSpacing.regular,
                  children: [budgetField, dates, meter],
                ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: ApplianceSpacing.regular,
                children: [
                  _heading(w.hoursToDate),
                  ApplianceAreaChart(
                    height: 220,
                    labels: chart.labels,
                    series: [
                      // The budget behind, the hours to date in front of it.
                      ApplianceChartSeries(
                        w.budget,
                        chart.budget,
                        color: colors.textMuted,
                      ),
                      ApplianceChartSeries(
                        w.hoursSeries,
                        chart.hours,
                        color: colors.signal,
                      ),
                    ],
                    valueText: (hours) => w.wholeHours((hours * 60).round()),
                    semanticLabel: w.hoursToDate,
                  ),
                ],
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: ApplianceSpacing.regular,
                children: [
                  _heading(w.team),
                  Wrap(
                    spacing: ApplianceSpacing.large,
                    runSpacing: ApplianceSpacing.small,
                    children: [
                      for (final (i, person) in plan.members.indexed)
                        _personCard(
                          person,
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            spacing: ApplianceSpacing.small,
                            children: [
                              ExcludeSemantics(
                                child: ApplianceAvatar(
                                  name: c.personName(person),
                                  size: 32,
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
                spacing: ApplianceSpacing.regular,
                children: [
                  _heading(w.tasks),
                  Text(w.openTaskCount(c.openTasksIn(id)), style: type.body),
                  Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: ApplianceButton(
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
  Widget _teamPage(double place) => ApplianceScreen(
    topBar: _projectsBar,
    maxWidth: place,
    body: TabbedPage(
      place: place,
      spacing: ApplianceSpacing.regular,
      measure: 1080,
      tabs: _projectTabs,
      body: dataBody(
        () => ApplianceListGroup(
          children: [
            for (final person in team)
              ApplianceListTile(
                leading: ExcludeSemantics(
                  child: ApplianceAvatar(
                    name: c.personName(person.id),
                    size: 36,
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
