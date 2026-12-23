part of '../stint_comic.dart';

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
                      ComicPageRoute<void>(builder: builder),
                  detailBuilder: (_, id) => sideBySide
                      ? StintPane.detail(child: _projectPage(id, pushed: false))
                      : _projectPage(id, pushed: true),
                  emptyDetailBuilder: (_) => ComicScaffold(
                    topBar: ComicAppBar(title: Text(w.projects)),
                    scroll: false,
                    body: _centred(
                      Visibility(
                        visible: c.state == DataState.ready,
                        child: ComicPanel(
                          child: ComicEmptyState(
                            title: Text(w.chooseProject),
                            body: Text(w.chooseProjectHelp),
                          ),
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
  Widget get _projectTabs => ComicTabBar(
    key: projectTabs,
    selectedIndex: c.projectView.index,
    onTap: (i) => c.showProjects(ProjectView.values[i]),
    semanticLabel: w.projects,
    tabs: [w.projects, w.team],
  );

  /// The place's bar.
  Widget get _projectsBar =>
      ComicAppBar(title: Text(w.projects), actions: [commands]);

  /// The list pane: Comic's panes stand side by side with no seam.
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
  Widget _projectList({required bool tree}) => ComicScaffold(
    topBar: _projectsBar,
    body: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 12.0,
      children: [
        _projectTabs,
        data(
          () => tree
              ? ComicPanel(
                  child: ComicTreeView<String>(
                    controller: projectTree.controller,
                    labelOf: projectTree.labelOf,
                    onActivate: projectTree.activate,
                    semanticLabel: w.projectsByClient,
                  ),
                )
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: 24.0,
                  children: [
                    for (final client in c.clientsWithWork)
                      _clientGroup(client.id, [
                        for (final plan in c.projectsFor(client.id))
                          _InkRow(
                            first: plan == c.projectsFor(client.id).first,
                            last: plan == c.projectsFor(client.id).last,
                            title: c.projectName(plan.project),
                            subtitle: _projectLine(plan),
                            trailing: _people(plan, most: 3),
                            onPressed: () => c.openProject(plan.project),
                          ),
                      ]),
                  ],
                ),
        ),
      ],
    ),
  );

  /// A client's projects under its name.
  Widget _clientGroup(String client, List<Widget> rows) => ComicPanel(
    caption: Text(c.clientName(client)),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: rows,
    ),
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
      child: ComicAvatarGroup([
        for (final person in plan.members)
          ComicAvatarGroupMember(
            _initials(c.personName(person)),
            name: c.personName(person),
          ),
      ], max: most),
    ),
  );

  /// [child], with [person]'s facts in a card as a pointer rests on it.
  Widget _personCard(String person, Widget child) => KeyedSubtree(
    key: ValueKey('person-$person'),
    child: ComicHoverCard(card: _personFacts(person), child: child),
  );

  /// Who [person] is, what they are on now and their week so far.
  Widget _personFacts(String person) {
    final t = context.comicTheme;
    final type = t.type, colors = t.colors;
    final task = c.currentTask(person);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      spacing: 8.0,
      children: [
        Text(c.personName(person), style: type.item),
        Text(
          c.roleOf(person),
          style: type.meta.copyWith(color: colors.textSecondary),
        ),
        Text(
          task == null ? w.noTimerRunning : w.nowOn(w.text(task.title)),
          style: type.body,
        ),
        Text(
          w.weekHours(c.weekMinutesOf(person)),
          style: type.meta.copyWith(color: colors.textSecondary),
        ),
      ],
    );
  }

  /// A section's name on a project's page.
  Widget _heading(String text) => Semantics(
    header: true,
    child: Text(text, style: context.comicTheme.type.title),
  );

  /// A project's page: its client and stage, its budget against the hours
  /// used, its dates, its hours week by week, its people and its tasks.
  /// [pushed]: a page over the list, with a key back to it.
  Widget _projectPage(String id, {required bool pushed}) => ListenableBuilder(
    listenable: budget,
    builder: (ctx, _) {
      if (c.data.plans[id] == null) return const SizedBox.shrink();
      final plan = c.planOf(id), used = c.minutesOn(id);
      final t = ctx.comicTheme;
      final type = t.type, colors = t.colors;
      final next = plan.stage.next;
      final chart = c.chartOf(id);
      final wide = MediaQuery.sizeOf(ctx).width >= 600;
      final budgetField = ComicInputGroup(
        controller: budget.showing(id),
        labelText: w.budget,
        trailing: [Text(w.hoursUnit)],
        keyboardType: TextInputType.number,
        errorText: budget.error,
        onChanged: budget.changed,
      );
      final meter = ComicMeter(
        label: Text(w.hoursUsed),
        value: used / 60,
        max: plan.budget / 60,
        unit: w.hoursUnit,
        valueLabel: Text(w.usedOfBudget(used, plan.budget)),
      );
      final dates = ComicSelectField(
        labelText: w.dates,
        value: w.dateRange(plan.start, plan.end),
        onPressed: () async {
          final range = await showComicDateRangePicker(
            ctx,
            title: w.dates,
            firstDate: DateTime(2026),
            lastDate: DateTime(2027, 12, 31),
            currentDate: studyToday,
            value: RawDateRange(plan.start, plan.end),
            confirmText: w.apply,
            cancelText: w.cancel,
          );
          if (range == null || !mounted) return;
          if (range.end case final end?) c.setDates(id, range.start, end);
        },
      );
      return PopScope<Object?>(
        canPop: false,
        onPopInvokedWithResult: (didPop, _) {
          if (!didPop) c.openProject(null);
        },
        child: ComicScaffold(
          topBar: ComicAppBar(
            title: Text(c.projectName(id)),
            leading: pushed
                ? icon(ComicGlyphs.back, w.back, () => c.openProject(null))
                : null,
            actions: [if (pushed) commands],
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
                            style: type.meta.copyWith(
                              color: colors.textSecondary,
                            ),
                          ),
                        ),
                        _people(plan),
                      ],
                    ),
                    ComicStepProgress(
                      count: ProjectStage.values.length,
                      currentStep: plan.stage.index,
                      name: Text(w.stageName(plan.stage)),
                    ),
                    if (next != null)
                      Align(
                        alignment: AlignmentDirectional.centerStart,
                        child: ComicButton(
                          icon: Icon(ComicGlyphs.forward),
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
                    ComicAreaChart(
                      height: 220,
                      labels: chart.labels,
                      series: [
                        ComicChartSeries(w.hoursSeries, chart.hours),
                        ComicChartSeries(w.budget, chart.budget),
                      ],
                      valueFormat: w.wholeHoursFormat,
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
                                  child: ComicAvatar(
                                    _initials(c.personName(person)),
                                    name: c.personName(person),
                                    size: 36,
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
                      child: ComicButton(
                        icon: Icon(ComicGlyphs.circleCheck),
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
      spacing: 12.0,
      measure: 720,
      tabs: _projectTabs,
      body: data(
        () => ComicPanel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final person in team)
                ComicListTile(
                  isFirst: person == team.first,
                  leading: ExcludeSemantics(
                    child: ComicAvatar(
                      _initials(c.personName(person.id)),
                      name: c.personName(person.id),
                      size: 40,
                    ),
                  ),
                  title: Text(c.personName(person.id)),
                  subtitle: Text(
                    w.metaLine([
                      c.roleOf(person.id),
                      w.weekHours(c.weekMinutesOf(person.id)),
                    ]),
                  ),
                  note: Text(_nowOf(person.id)),
                ),
            ],
          ),
        ),
      ),
    );
    if (!PaneNotices.sideBySideAt(place)) {
      return ComicScaffold(topBar: _projectsBar, body: page);
    }
    // From the list's edge: the page's own column stands in the middle.
    return ComicScaffold(
      topBar: _projectsBar,
      fullBleed: true,
      body: Padding(
        padding: const EdgeInsets.fromLTRB(
          ComicSpace.tier,
          ComicSpace.room,
          ComicSpace.tier,
          ComicSpace.spread + ComicSpace.gap,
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

/// A person's initials, as the look's avatar groups draw them: the first
/// letters of their first two names.
String _initials(String name) => name
    .split(' ')
    .where((part) => part.isNotEmpty)
    .take(2)
    .map((part) => String.fromCharCode(part.runes.first).toUpperCase())
    .join();
