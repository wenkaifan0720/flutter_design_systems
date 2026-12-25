part of '../stint_brutal.dart';

extension _Projects on _StudioState {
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
                      BrutalPageRoute<void>(builder: builder),
                  detailBuilder: (_, id) => sideBySide
                      ? StintPane.detail(child: _projectPage(id, pushed: false))
                      : _projectPage(id, pushed: true),
                  emptyDetailBuilder: (_) => BrutalScreen(
                    topBar: BrutalAppBar(title: Text(w.projects)),
                    scroll: false,
                    body: _centred(
                      Visibility(
                        visible: c.state == DataState.ready,
                        child: BrutalStateView(
                          state: BrutalState.empty,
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
  Widget get _projectTabs => BrutalTabBar(
    key: projectTabs,
    selectedIndex: c.projectView.index,
    onTap: (i) => c.showProjects(ProjectView.values[i]),
    tabs: [Text(w.projects), Text(w.team)],
  );

  /// The place's bar.
  Widget get _projectsBar =>
      BrutalAppBar(title: StintTitle(w.projects), actions: [command]);

  /// The list pane: side by side, a rule in the ink stands at its end, as
  /// the task list's does.
  Widget _listPane(bool sideBySide, Widget child) => sideBySide
      ? DecoratedBox(
          position: DecorationPosition.foreground,
          decoration: BoxDecoration(
            border: BorderDirectional(
              end: BorderSide(
                color: context.brutalTheme.colors.foreground,
                width: context.brutalTheme.borderWidth,
              ),
            ),
          ),
          child: child,
        )
      : child;

  /// [child] at most [width] wide, in the middle of the page.
  Widget _measured(double width, Widget child) => Align(
    alignment: Alignment.topCenter,
    child: ConstrainedBox(
      constraints: BoxConstraints(maxWidth: width),
      child: child,
    ),
  );

  /// The commands key, as a page's bar has it.
  Widget get command => _roomForWords
      ? Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: BrutalButton.text(onPressed: palette, child: Text(w.commands)),
        )
      : BrutalAppBarAction(
          icon: const Icon(LucideIcons.search),
          semanticLabel: w.commands,
          onPressed: palette,
        );

  /// What the place shows: [ready] once the workspace has loaded.
  Widget dataBody(Widget Function() ready) => loaded(ready);

  /// The projects under their clients: a tree on a wide window, a group of
  /// rows for each client on a phone.
  Widget _projectList({required bool tree}) => BrutalScreen(
    topBar: _projectsBar,
    body: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: BrutalSpacing.regular,
      children: [
        _projectTabs,
        dataBody(
          () => tree
              ? BrutalTree<String>(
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
                  spacing: BrutalSpacing.large,
                  children: [
                    for (final client in c.clientsWithWork)
                      _clientGroup(client.id, [
                        for (final plan in c.projectsFor(client.id))
                          BrutalListTile(
                            title: Text(c.projectName(plan.project)),
                            subtitle: Text(_projectLine(plan)),
                            // In large text the row is its words'; the project's
                            // page shows its people.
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
      BrutalListGroup(header: Text(c.clientName(client)), children: rows);

  /// The line under a project's name: its stage and its hours of the budget.
  String _projectLine(ProjectPlan plan) => w.metaLine([
    w.stageName(plan.stage),
    w.usedOfBudget(c.minutesOn(plan.project), plan.budget),
  ]);

  /// The people on [plan], their avatars overlapping, the lead first.
  Widget _people(ProjectPlan plan, {int most = 4}) => Semantics(
    label: w.peopleOn(c.peopleOn(plan.project)),
    child: ExcludeSemantics(
      child: BrutalAvatarGroup(
        max: most,
        size: 32,
        avatars: [
          for (final person in plan.members)
            BrutalAvatar(name: c.personName(person), size: 32),
        ],
      ),
    ),
  );

  /// [child], with [person]'s facts in a card as a pointer rests on it.
  Widget _personCard(String person, Widget child) => KeyedSubtree(
    key: ValueKey('person-$person'),
    child: BrutalHoverCard(content: (_) => _personFacts(person), child: child),
  );

  /// Who [person] is, what they are on now and their week so far.
  Widget _personFacts(String person) {
    final theme = BrutalTheme.of(context);
    final type = theme.textTheme, colors = theme.colors;
    final task = c.currentTask(person);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      spacing: BrutalSpacing.tight,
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
    child: Text(text, style: BrutalTheme.of(context).textTheme.title),
  );

  /// A project's page: its client and stage, its budget against the hours
  /// used, its dates, its hours week by week, its people and its tasks.
  /// [pushed]: a page over the list, with a key back to it.
  Widget _projectPage(String id, {required bool pushed}) => ListenableBuilder(
    listenable: budget,
    builder: (ctx, _) {
      if (c.data.plans[id] == null) return const SizedBox.shrink();
      final plan = c.planOf(id), used = c.minutesOn(id);
      final theme = BrutalTheme.of(ctx);
      final type = theme.textTheme, colors = theme.colors;
      final next = plan.stage.next;
      final chart = c.chartOf(id);
      final wide = MediaQuery.sizeOf(ctx).width >= 600;
      final budgetField = BrutalInputGroup(
        controller: budget.showing(id),
        labelText: w.budget,
        after: w.hoursUnit,
        keyboardType: TextInputType.number,
        errorText: budget.error,
        onChanged: budget.changed,
      );
      final meter = BrutalMeter(
        label: Text(
          w.hoursUsed,
          style: type.label.copyWith(
            fontSize: 14,
            height: 20 / 14,
            color: colors.foreground,
          ),
        ),
        value: used / 60,
        max: plan.budget / 60,
        high: plan.budget / 60,
        valueText: w.usedOfBudget(used, plan.budget),
      );
      final dates = BrutalDateRangePicker(
        labelText: w.dates,
        value: BrutalDateRange(start: plan.start, end: plan.end),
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
        child: BrutalScreen(
          topBar: BrutalAppBar(
            title: Text(c.projectName(id)),
            leading: pushed
                ? BrutalAppBarAction(
                    icon: Icon(
                      w.arabic ? LucideIcons.arrowRight : LucideIcons.arrowLeft,
                    ),
                    semanticLabel: w.back,
                    onPressed: () => c.openProject(null),
                  )
                : null,
            actions: [if (pushed) command],
          ),
          body: _measured(
            720,
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: BrutalSpacing.large,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: BrutalSpacing.regular,
                  children: [
                    Row(
                      spacing: BrutalSpacing.regular,
                      children: [
                        Expanded(
                          child: Text(
                            c.clientName(plan.client),
                            style: type.caption.copyWith(
                              color: colors.textMuted,
                            ),
                          ),
                        ),
                        _people(plan),
                      ],
                    ),
                    BrutalStepProgress(
                      steps: [
                        for (final stage in ProjectStage.values)
                          w.stageName(stage),
                      ],
                      currentStep: plan.stage.index,
                    ),
                    if (next != null)
                      Align(
                        alignment: AlignmentDirectional.centerStart,
                        child: BrutalButton(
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
                    spacing: BrutalSpacing.regular,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        spacing: BrutalSpacing.large,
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
                    spacing: BrutalSpacing.regular,
                    children: [budgetField, dates, meter],
                  ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: BrutalSpacing.regular,
                  children: [
                    _heading(w.hoursToDate),
                    BrutalAreaChart(
                      height: 220,
                      labels: chart.labels,
                      series: [
                        // The budget behind, the hours to date in front of it.
                        BrutalSeries(
                          w.budget,
                          chart.budget,
                          color: colors.textMuted,
                        ),
                        BrutalSeries(
                          w.hoursSeries,
                          chart.hours,
                          color: colors.blue,
                        ),
                      ],
                      valueFormat: w.wholeHoursFormat,
                      semanticLabel: w.hoursToDate,
                    ),
                  ],
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: BrutalSpacing.regular,
                  children: [
                    _heading(w.team),
                    Wrap(
                      spacing: BrutalSpacing.large,
                      runSpacing: BrutalSpacing.small,
                      children: [
                        for (final (i, person) in plan.members.indexed)
                          _personCard(
                            person,
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              spacing: BrutalSpacing.small,
                              children: [
                                ExcludeSemantics(
                                  child: BrutalAvatar(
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
                  spacing: BrutalSpacing.regular,
                  children: [
                    _heading(w.tasks),
                    Text(w.openTaskCount(c.openTasksIn(id)), style: type.body),
                    Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: BrutalButton(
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
        ),
      );
    },
  );

  /// The team: each teammate's role, what they are on now and their week.
  Widget _teamPage(double place) {
    final page = TabbedPage(
      place: place,
      spacing: BrutalSpacing.regular,
      measure: 1080,
      tabs: _projectTabs,
      body: dataBody(
        () => BrutalListGroup(
          children: [
            for (final person in team)
              BrutalListTile(
                leading: BrutalAvatar(name: c.personName(person.id), size: 32),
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
    );
    if (!PaneNotices.sideBySideAt(place)) {
      return BrutalScreen(topBar: _projectsBar, body: page);
    }
    // From the list's edge: the page's own column stands in the middle.
    final margin = BrutalSpacing.pageMargin(MediaQuery.sizeOf(context).width);
    return BrutalScreen(
      topBar: BrutalAppBar(
        title: Text(w.projects),
        actions: [command],
        style: BrutalStyle(
          padding: WidgetStatePropertyAll(
            EdgeInsetsDirectional.only(
              start: margin,
              end: BrutalSpacing.regular,
            ),
          ),
        ),
      ),
      fullBleed: true,
      body: Padding(
        padding: EdgeInsets.fromLTRB(
          margin,
          BrutalSpacing.large,
          margin,
          BrutalSpacing.huge,
        ),
        child: page,
      ),
    );
  }

  /// What [person] is on now.
  String _nowOf(String person) => switch (c.currentTask(person)) {
    final task? => w.nowOn(w.text(task.title)),
    null => w.noTimerRunning,
  };
}

/// [child] in the middle of the room left.
Widget _centred(Widget child) => LayoutBuilder(
  builder: (_, box) => SingleChildScrollView(
    child: ConstrainedBox(
      constraints: BoxConstraints(minHeight: box.maxHeight),
      child: Center(child: child),
    ),
  ),
);
