part of '../stint_minimal.dart';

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
                      MinimalPageRoute<void>(builder: builder),
                  detailBuilder: (_, id) => sideBySide
                      ? StintPane.detail(child: _projectPage(id, pushed: false))
                      : _projectPage(id, pushed: true),
                  emptyDetailBuilder: (_) => MinimalScaffold(
                    topBar: MinimalAppBar(title: w.projects, large: false),
                    scroll: false,
                    body: _centred(
                      Visibility(
                        visible: c.state == DataState.ready,
                        child: MinimalEmptyState(
                          icon: const Icon(LucideIcons.folderOpen),
                          title: Text(w.chooseProject),
                          body: Text(w.chooseProjectHelp),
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
  Widget get _projectTabs => MinimalTabBar(
    key: projectTabs,
    selectedIndex: c.projectView.index,
    onChanged: (i) => c.showProjects(ProjectView.values[i]),
    tabs: [Text(w.projects), Text(w.team)],
  );

  /// The place's bar.
  Widget get _projectsBar =>
      MinimalAppBar(title: w.projects, large: false, actions: [command]);

  /// The list pane, as the task list's stands.
  Widget _listPane(bool sideBySide, Widget child) => child;

  /// The commands key, as a page's bar has it.
  Widget get command => commandKey;

  /// The projects under their clients: a tree on a wide window, a group of
  /// rows for each client on a phone.
  Widget _projectList({required bool tree}) => MinimalScaffold(
    topBar: _projectsBar,
    body: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: MinimalSpacing.s16,
      children: [
        _projectTabs,
        dataBody(
          () => tree
              ? MinimalTreeView<String>(
                  roots: [for (final client in c.clientsWithWork) client.id],
                  childrenOf: (node) => [
                    for (final plan in c.projectsFor(node)) plan.project,
                  ],
                  labelOf: c.nodeName,
                  initiallyExpanded: [for (final client in clients) client.id],
                  selected: c.openedProject,
                  // A client's row opens and closes itself.
                  onActivate: (node) {
                    if (c.projectsFor(node).isEmpty) c.openProject(node);
                  },
                  semanticLabel: w.projectsByClient,
                  iconBuilder: (_, node, _) => Icon(
                    c.projectsFor(node).isEmpty
                        ? LucideIcons.folder
                        : LucideIcons.building2,
                  ),
                )
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: MinimalSpacing.s24,
                  children: [
                    for (final client in c.clientsWithWork)
                      _clientGroup(client.id, [
                        for (final plan in c.projectsFor(client.id))
                          MinimalListTile(
                            title: Text(
                              c.projectName(plan.project),
                              maxLines: 2,
                            ),
                            subtitle: Text(_projectLine(plan), maxLines: 2),
                            // In large text the row is its words'; the project's page
                            // shows its people.
                            trailing: largeText(context)
                                ? null
                                : _people(plan, most: 3),
                            style: _washed(context),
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
      MinimalSection(title: c.clientName(client), child: _WashRows(rows));

  /// The line under a project's name: its stage and its hours of the budget.
  String _projectLine(ProjectPlan plan) => w.metaLine([
    w.stageName(plan.stage),
    w.usedOfBudget(c.minutesOn(plan.project), plan.budget),
  ]);

  /// The people on [plan], their avatars overlapping, the lead first.
  Widget _people(ProjectPlan plan, {int most = 4}) => Semantics(
    label: w.peopleOn(c.peopleOn(plan.project)),
    child: ExcludeSemantics(
      child: MinimalAvatarGroup([
        for (final person in plan.members) c.personName(person),
      ], max: most),
    ),
  );

  /// [child], with [person]'s facts in a card as a pointer rests on it.
  Widget _personCard(String person, Widget child) => KeyedSubtree(
    key: ValueKey('person-$person'),
    child: MinimalHoverCard(card: _personFacts(person), child: child),
  );

  /// Who [person] is, what they are on now and their week so far.
  Widget _personFacts(String person) {
    final t = context.minimalTheme;
    final task = c.currentTask(person);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      spacing: MinimalSpacing.s4,
      children: [
        Text(c.personName(person), style: t.body),
        Text(
          c.roleOf(person),
          style: t.bodySmall.copyWith(color: t.mutedForeground),
        ),
        Text(
          task == null ? w.noTimerRunning : w.nowOn(w.text(task.title)),
          style: t.body,
        ),
        Text(
          w.weekHours(c.weekMinutesOf(person)),
          style: t.bodySmall.copyWith(color: t.mutedForeground),
        ),
      ],
    );
  }

  /// A section's name on a project's page.
  Widget _heading(String text) => Semantics(
    header: true,
    child: Text(text, style: context.minimalTheme.h3),
  );

  /// A project's page: its client and stage, its budget against the hours
  /// used, its dates, its hours week by week, its people and its tasks.
  /// [pushed]: a page over the list, with a key back to it.
  Widget _projectPage(String id, {required bool pushed}) => ListenableBuilder(
    listenable: budget,
    builder: (ctx, _) {
      if (c.data.plans[id] == null) return const SizedBox.shrink();
      final plan = c.planOf(id), used = c.minutesOn(id);
      final t = ctx.minimalTheme;
      final next = plan.stage.next;
      final chart = c.chartOf(id);
      final wide = MediaQuery.sizeOf(ctx).width >= 600;
      final budgetField = MinimalInputGroup(
        controller: budget.showing(id),
        labelText: w.budget,
        suffixText: w.hoursUnit,
        keyboardType: TextInputType.number,
        errorText: budget.error,
        onChanged: budget.changed,
      );
      final meter = MinimalMeter(
        label: Text(w.hoursUsed, style: t.caption.medium.c(t.foreground)),
        value: used / 60,
        max: plan.budget / 60,
        destructiveAt: 1,
        valueLabel: w.usedOfBudget(used, plan.budget),
      );
      final dates = MinimalDateRangePicker(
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
        child: MinimalScaffold(
          topBar: MinimalAppBar(
            title: c.projectName(id),
            large: false,
            leading: pushed
                ? icon(
                    w.arabic ? LucideIcons.arrowRight : LucideIcons.arrowLeft,
                    w.back,
                    () => c.openProject(null),
                  )
                : null,
            actions: [if (pushed) command],
          ),
          maxWidth: 720,
          body: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: MinimalSpacing.s24,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: MinimalSpacing.s16,
                children: [
                  Row(
                    spacing: MinimalSpacing.s16,
                    children: [
                      Expanded(
                        child: Text(
                          c.clientName(plan.client),
                          style: t.caption.copyWith(color: t.mutedForeground),
                        ),
                      ),
                      _people(plan),
                    ],
                  ),
                  MinimalStepProgress(
                    steps: [
                      for (final stage in ProjectStage.values)
                        w.stageName(stage),
                    ],
                    current: plan.stage.index,
                  ),
                  if (next != null)
                    Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: MinimalButton(
                        variant: MinimalButtonVariant.secondary,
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
                  spacing: MinimalSpacing.s16,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: MinimalSpacing.s24,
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
                  spacing: MinimalSpacing.s16,
                  children: [budgetField, dates, meter],
                ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: MinimalSpacing.s16,
                children: [
                  _heading(w.hoursToDate),
                  MinimalAreaChart(
                    height: 220,
                    labels: chart.labels,
                    series: [
                      // The budget behind, the hours to date in front of it.
                      MinimalChartSeries(
                        w.budget,
                        chart.budget,
                        color: t.textTertiary,
                      ),
                      MinimalChartSeries(
                        w.hoursSeries,
                        chart.hours,
                        color: t.foreground,
                      ),
                    ],
                    format: (hours) => w.wholeHours((hours * 60).round()),
                    semanticLabel: w.hoursToDate,
                  ),
                ],
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: MinimalSpacing.s16,
                children: [
                  _heading(w.team),
                  Wrap(
                    spacing: MinimalSpacing.s24,
                    runSpacing: MinimalSpacing.s8,
                    children: [
                      for (final (i, person) in plan.members.indexed)
                        _personCard(
                          person,
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            spacing: MinimalSpacing.s8,
                            children: [
                              ExcludeSemantics(
                                child: MinimalAvatar(
                                  c.personName(person),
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
                spacing: MinimalSpacing.s16,
                children: [
                  _heading(w.tasks),
                  Text(w.openTaskCount(c.openTasksIn(id)), style: t.body),
                  Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: MinimalButton(
                      variant: MinimalButtonVariant.secondary,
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
  Widget _teamPage(double place) => MinimalScaffold(
    topBar: _projectsBar,
    maxWidth: place,
    body: TabbedPage(
      place: place,
      spacing: MinimalSpacing.s16,
      measure: 1080,
      tabs: _projectTabs,
      body: dataBody(
        () => MinimalListSection(
          gutter: false,
          children: [
            for (final person in team)
              MinimalListTile(
                leading: ExcludeSemantics(
                  child: MinimalAvatar(c.personName(person.id), size: 36),
                ),
                title: Text(c.personName(person.id)),
                subtitle: Text(
                  w.metaLine([
                    c.roleOf(person.id),
                    w.weekHours(c.weekMinutesOf(person.id)),
                  ]),
                ),
                below: Text(_nowOf(person.id)),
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
