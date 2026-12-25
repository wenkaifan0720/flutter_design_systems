part of '../stint_studio.dart';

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
                      StudioPageRoute<void>(builder: builder),
                  detailBuilder: (_, id) => sideBySide
                      ? StintPane.detail(child: _projectPage(id, pushed: false))
                      : _projectPage(id, pushed: true),
                  emptyDetailBuilder: (_) => StudioScreen(
                    topBar: StudioAppBar(
                      automaticallyImplyLeading: false,
                      title: Text(w.projects),
                    ),
                    scroll: false,
                    body: _centred(
                      Visibility(
                        visible: c.state == DataState.ready,
                        child: StudioStatusView(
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
  Widget get _projectTabs => StintFit(
    names: [w.projects, w.team],
    letters: 7,
    child: StudioTabBar(
      key: projectTabs,
      selectedIndex: c.projectView.index,
      onChanged: (i) => c.showProjects(ProjectView.values[i]),
      tabs: [Text(w.projects), Text(w.team)],
    ),
  );

  /// The place's bar.
  Widget get _projectsBar => StudioAppBar(
    automaticallyImplyLeading: false,
    title: Text(w.projects),
    actions: [command],
  );

  /// The list pane: Studio's panes stand side by side with no seam.
  Widget _listPane(bool sideBySide, Widget child) => child;

  /// [child] at most [width] wide, in the middle of the page.
  Widget _measured(double width, Widget child) => Align(
    alignment: Alignment.topCenter,
    child: ConstrainedBox(
      constraints: BoxConstraints(maxWidth: width),
      child: child,
    ),
  );

  /// The projects under their clients: a tree on a wide window, a group of
  /// rows for each client on a phone.
  Widget _projectList({required bool tree}) => StudioScreen(
    topBar: _projectsBar,
    body: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 12.0,
      children: [
        _projectTabs,
        data(
          () => tree
              ? StudioTree<String>(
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
                  spacing: 24.0,
                  children: [
                    for (final client in c.clientsWithWork)
                      _clientGroup(client.id, [
                        for (final plan in c.projectsFor(client.id))
                          StudioListTile(
                            title: Text(c.projectName(plan.project)),
                            subtitle: Text(_projectLine(plan)),
                            // In large text the row is its words'; the project's
                            // page shows its people.
                            trailing: largeText(context)
                                ? null
                                : _people(plan, most: 3),
                            showChevron: false,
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
      StudioListGroup(header: Text(c.clientName(client)), children: rows);

  /// The line under a project's name: its stage and its hours of the budget.
  String _projectLine(ProjectPlan plan) => w.metaLine([
    w.stageName(plan.stage),
    w.usedOfBudget(c.minutesOn(plan.project), plan.budget),
  ]);

  /// The people on [plan], their avatars overlapping, the lead first.
  Widget _people(ProjectPlan plan, {int most = 4}) => Semantics(
    label: w.peopleOn(c.peopleOn(plan.project)),
    child: ExcludeSemantics(
      // One size at every text size: the group's faces grow with the text and
      // its own room does not, so larger text cut them.
      child: MediaQuery.withNoTextScaling(
        child: StudioAvatarGroup(
          names: [for (final person in plan.members) c.personName(person)],
          max: most,
          size: 32,
        ),
      ),
    ),
  );

  /// [child], with [person]'s facts in a card as a pointer rests on it.
  Widget _personCard(String person, Widget child) => KeyedSubtree(
    key: ValueKey('person-$person'),
    child: StudioHoverCard(content: (_) => _personFacts(person), child: child),
  );

  /// Who [person] is, what they are on now and their week so far.
  Widget _personFacts(String person) {
    final t = StudioTheme.of(context);
    final type = t.textTheme, colors = t.colors;
    final task = c.currentTask(person);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      spacing: 8.0,
      children: [
        Text(c.personName(person), style: type.label),
        Text(
          c.roleOf(person),
          style: type.caption.copyWith(color: colors.legendMuted),
        ),
        Text(
          task == null ? w.noTimerRunning : w.nowOn(w.text(task.title)),
          style: type.body,
        ),
        Text(
          w.weekHours(c.weekMinutesOf(person)),
          style: type.caption.copyWith(color: colors.legendMuted),
        ),
      ],
    );
  }

  /// A section's name on a project's page.
  Widget _heading(String text) => Semantics(
    header: true,
    child: Text(text, style: StudioTheme.of(context).textTheme.title),
  );

  /// A project's page: its client and stage, its budget against the hours
  /// used, its dates, its hours week by week, its people and its tasks.
  /// [pushed]: a page over the list, with a key back to it.
  Widget _projectPage(String id, {required bool pushed}) => ListenableBuilder(
    listenable: budget,
    builder: (ctx, _) {
      if (c.data.plans[id] == null) return const SizedBox.shrink();
      final plan = c.planOf(id), used = c.minutesOn(id);
      final t = StudioTheme.of(ctx);
      final type = t.textTheme, colors = t.colors;
      final next = plan.stage.next;
      final chart = c.chartOf(id);
      final wide = MediaQuery.sizeOf(ctx).width >= 600;
      final budgetField = StudioInputGroup(
        controller: budget.showing(id),
        labelText: w.budget,
        trailing: Text(w.hoursUnit),
        keyboardType: TextInputType.number,
        errorText: budget.error,
        onChanged: budget.changed,
      );
      final meter = Semantics(
        label: w.hoursUsed,
        value: w.usedOfBudget(used, plan.budget),
        child: ExcludeSemantics(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 8.0,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.baseline,
                textBaseline: TextBaseline.alphabetic,
                spacing: 12.0,
                children: [
                  Flexible(
                    child: Text(
                      w.hoursUsed,
                      style: type.label.copyWith(
                        fontSize: 14,
                        height: 20 / 14,
                        color: colors.legend,
                      ),
                    ),
                  ),
                  Flexible(
                    child: Text(
                      w.usedOfBudget(used, plan.budget),
                      style: type.caption.copyWith(color: colors.legendMuted),
                      textAlign: TextAlign.end,
                    ),
                  ),
                ],
              ),
              // The budget is the meter's clip: the segments past it, lit as
              // the hours run over, are the danger red.
              StudioMeter(
                level: math.min(used / plan.budget, 1.25) / 1.25,
                clip: 0.8,
                segments: 25,
              ),
            ],
          ),
        ),
      );
      final dates = StudioDateRangePicker(
        labelText: w.dates,
        value: StudioDateRange(start: plan.start, end: plan.end),
        firstDate: DateTime(2026),
        lastDate: DateTime(2027, 12, 31),
        currentDate: studyToday,
        clearable: false,
        onChanged: (range) {
          if (range != null) c.setDates(id, range.start, range.end);
        },
      );
      return PopScope<Object?>(
        canPop: false,
        onPopInvokedWithResult: (didPop, _) {
          if (!didPop) c.openProject(null);
        },
        child: StudioScreen(
          topBar: StudioAppBar(
            automaticallyImplyLeading: false,
            title: Text(c.projectName(id)),
            leading: pushed
                ? StudioIconButton(
                    icon: const Icon(LucideIcons.chevronLeftDir),
                    tooltip: w.back,
                    onPressed: () => c.openProject(null),
                  )
                : null,
            actions: [if (pushed) command],
          ),
          body: _measured(
            720,
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 24.0,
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
                            style: type.caption.copyWith(
                              color: colors.legendMuted,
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
                      styleOf: (step) => type.caption.copyWith(
                        color: step <= plan.stage.index
                            ? colors.legend
                            : colors.legendMuted,
                        fontWeight: step == plan.stage.index
                            ? FontWeight.w700
                            : FontWeight.w500,
                      ),
                      builder: (names) => StudioStepProgress(
                        steps: [for (final name in names) Text(name)],
                        currentStep: plan.stage.index,
                      ),
                    ),
                    if (next != null)
                      Align(
                        alignment: AlignmentDirectional.centerStart,
                        child: StudioButton(
                          Text(w.moveTo(next)),
                          icon: const Icon(LucideIcons.arrowRightDir),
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
                        spacing: 24.0,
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
                    StudioAreaChart(
                      height: 220,
                      labels: chart.labels,
                      series: [
                        StudioSeries(w.hoursSeries, chart.hours),
                        StudioSeries(w.budget, chart.budget),
                      ],
                      semanticLabel: w.hoursToDate,
                    ),
                  ],
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: 12.0,
                  children: [
                    _heading(w.team),
                    Wrap(
                      spacing: 24.0,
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
                                  child: StudioAvatar(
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
                  spacing: 12.0,
                  children: [
                    _heading(w.tasks),
                    Text(w.openTaskCount(c.openTasksIn(id)), style: type.body),
                    Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: StudioButton(
                        Text(w.showTasks),
                        icon: const Icon(LucideIcons.listChecks),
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
  Widget _teamPage(double place) => StudioScreen(
    topBar: _projectsBar,
    maxWidth: place,
    body: TabbedPage(
      place: place,
      spacing: 12.0,
      measure: 720,
      tabs: _projectTabs,
      body: data(
        () => StudioListGroup(
          children: [
            for (final person in team)
              StudioListTile(
                leading: ExcludeSemantics(
                  child: StudioAvatar(name: c.personName(person.id), size: 36),
                ),
                title: Text(c.personName(person.id)),
                showChevron: false,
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
