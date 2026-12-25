part of '../stint_civic.dart';

extension _Projects on _ServiceState {
  /// Projects: the projects by client and, side by side on a wide window,
  /// the one open; or the team.
  Widget projectsPlace() => Padding(
    // In the frame the masthead's words stand in, as the tasks' records are.
    padding: EdgeInsetsDirectional.only(end: _frameEnd),
    child: _projectsPlace(),
  );

  Widget _projectsPlace() => NavigatorPopHandler<void>(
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
            builder: (ctx, _) => ColoredBox(
              color: ctx.civicTheme.scaffoldBackground,
              child: LayoutBuilder(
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
                    detailRouteBuilder: (builder) => CivicPageRoute<void>(
                      builder: (ctx) => ColoredBox(
                        color: ctx.civicTheme.scaffoldBackground,
                        child: builder(ctx),
                      ),
                    ),
                    detailBuilder: (_, id) => sideBySide
                        ? StintPane.detail(
                            child: _projectPage(id, pushed: false),
                          )
                        : _projectPage(id, pushed: true),
                    // Beside an empty or failed list there is nothing to open.
                    emptyDetailBuilder: (_) => Visibility(
                      visible: c.state == DataState.ready,
                      child: CivicPageBody(
                        title: Text(w.chooseProject),
                        children: [
                          CivicInset(child: Text(w.chooseProjectHelp)),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
        ),
      ),
    ),
  );

  /// The place's two views, under its bar.
  Widget get _projectTabs => CivicTabBar(
    key: projectTabs,
    selectedIndex: c.projectView.index,
    onTap: (i) => c.showProjects(ProjectView.values[i]),
    tabs: [
      CivicTab(label: Text(w.projects)),
      CivicTab(label: Text(w.team)),
    ],
  );

  /// The place's bar.
  (Widget, VoidCallback?) get _projectsBar => (Text(w.projects), null);

  /// The list pane, with its own notices beside the open project's.
  Widget _listPane(bool sideBySide, Widget child) =>
      notices.list(sideBySide: sideBySide, child: child);

  /// A page of the place: its title over its body, and on a phone a
  /// project's way back to the list above both.
  Widget _page((Widget, VoidCallback?) head, Widget body, {double? maxWidth}) =>
      CivicPageBody(
        maxWidth: maxWidth,
        backLink: switch (head.$2) {
          final back? => CivicBackLink(label: Text(w.back), onPressed: back),
          null => null,
        },
        title: head.$1,
        children: [body],
      );

  /// The projects under their clients: a tree on a wide window, a group of
  /// rows for each client on a phone.
  Widget _projectList({required bool tree}) => _page(
    _projectsBar,
    Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 16.0,
      children: [
        _projectTabs,
        load(
          () => tree
              ? CivicTree<String>(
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
                  spacing: 32.0,
                  children: [
                    for (final client in c.clientsWithWork)
                      _clientGroup(client.id, [
                        for (final plan in c.projectsFor(client.id))
                          CivicListRow(
                            title: Text(c.projectName(plan.project)),
                            subtitle: Text(_projectLine(plan)),
                            trailing: _people(plan, most: 3),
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
  Widget _clientGroup(String client, List<Widget> rows) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      CivicSectionHeader(title: Text(c.clientName(client))),
      CivicListGroup(children: rows),
    ],
  );

  /// The line under a project's name: its stage and its hours of the budget.
  String _projectLine(ProjectPlan plan) => w.metaLine([
    w.stageName(plan.stage),
    w.usedOfBudget(c.minutesOn(plan.project), plan.budget),
  ]);

  /// A project's place among its stages: each name under its step or, where a
  /// step is too narrow for a word, the line a phone has, "Step 1 of 4:
  /// Planning".
  Widget _steps(ProjectStage stage) => LayoutBuilder(
    builder: (context, box) {
      final names = [for (final s in ProjectStage.values) w.stageName(s)];
      final text = context.civicText, media = MediaQuery.of(context);
      final step = box.maxWidth / names.length - CivicSpacing.s4;
      final tick = media.textScaler.scale(18) + CivicSpacing.s4;
      final whole = [
        for (final (i, name) in names.indexed)
          textWidth(
                context,
                name,
                i == stage.index ? text.label : text.bodySmall,
              ) +
              (i < stage.index ? tick : 0),
      ].every((width) => width <= step);
      final steps = CivicStepIndicator(steps: names, currentStep: stage.index);
      return whole
          ? steps
          : MediaQuery(
              data: media.copyWith(size: Size(0, media.size.height)),
              child: steps,
            );
    },
  );

  /// The people on [plan], their avatars overlapping, the lead first.
  Widget _people(ProjectPlan plan, {int most = 4}) => Semantics(
    label: w.peopleOn(c.peopleOn(plan.project)),
    child: ExcludeSemantics(
      child: CivicAvatarGroup(
        names: [for (final person in plan.members) c.personName(person)],
        max: most,
      ),
    ),
  );

  /// [child], with [person]'s facts named in a tooltip as a pointer rests
  /// on it (the Team tab has the rest).
  Widget _personCard(String person, Widget child) => KeyedSubtree(
    key: ValueKey('person-$person'),
    child: CivicTooltip(
      message: c.personName(person),
      excludeFromSemantics: true,
      child: child,
    ),
  );

  /// A section's name on a project's page.
  Widget _heading(String text) => CivicSectionHeader(title: Text(text));

  /// A project's page: its client and stage, its budget against the hours
  /// used, its dates, its hours week by week, its people and its tasks.
  /// [pushed]: a page over the list, with a key back to it.
  Widget _projectPage(String id, {required bool pushed}) => ListenableBuilder(
    listenable: budget,
    builder: (ctx, _) {
      if (c.data.plans[id] == null) return const SizedBox.shrink();
      final plan = c.planOf(id), used = c.minutesOn(id);
      final t = ctx.civicTheme;
      final next = plan.stage.next;
      final chart = c.chartOf(id);
      final wide = MediaQuery.sizeOf(ctx).width >= 600;
      // GOV.UK states a unit in the label: a screen reader does not say the
      // suffix.
      final budgetField = CivicTextField(
        controller: budget.showing(id),
        labelText: w.budgetInHours,
        suffix: Text(w.hoursUnit),
        widthInCharacters: 5,
        keyboardType: TextInputType.number,
        errorText: budget.error,
        onChanged: budget.changed,
      );
      final meter = CivicMeter(
        // In the fields' label style, as Budget's and the dates' legend.
        label: Text(
          w.hoursUsed,
          style: ctx.civicText.body.copyWith(color: t.textPrimary),
        ),
        value: used / 60,
        max: plan.budget / 60,
        high: plan.budget / 60,
        valueLabel: w.usedOfBudget(used, plan.budget),
      );
      final dates = CivicDateRangePicker(
        labelText: w.dates,
        value: RawDateRange(plan.start, plan.end),
        firstDate: DateTime(2026),
        lastDate: DateTime(2027, 12, 31),
        onChanged: (range) {
          if (range?.end case final end?) c.setDates(id, range!.start, end);
        },
      );
      return PopScope<Object?>(
        canPop: false,
        onPopInvokedWithResult: (didPop, _) {
          if (!didPop) c.openProject(null);
        },
        child: _page(
          (Text(c.projectName(id)), pushed ? () => c.openProject(null) : null),
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 32.0,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 16.0,
                children: [
                  Row(
                    spacing: 16.0,
                    children: [
                      Expanded(
                        child: Text(
                          c.clientName(plan.client),
                          style: TextStyle(color: t.textSecondary),
                        ),
                      ),
                      _people(plan),
                    ],
                  ),
                  _steps(plan.stage),
                  if (next != null)
                    Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: CivicButton.secondary(
                        expand: false,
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
                  spacing: 16.0,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: 32.0,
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
                  spacing: 16.0,
                  children: [budgetField, dates, meter],
                ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 16.0,
                children: [
                  CivicAreaChart(
                    height: 220,
                    title: Text(w.hoursToDate),
                    labels: chart.labels,
                    series: [
                      CivicChartSeries(w.hoursSeries, chart.hours),
                      CivicChartSeries(w.budget, chart.budget),
                    ],
                    valueLabel: (hours) => w.wholeHoursFormat.format(
                      hours,
                      RawWidgetsLocalizations.of(ctx),
                    ),
                  ),
                ],
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 16.0,
                children: [
                  _heading(w.team),
                  Wrap(
                    spacing: 32.0,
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
                                child: CivicAvatar(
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
                                  style: const TextStyle(),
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
                spacing: 16.0,
                children: [
                  _heading(w.tasks),
                  Text(
                    w.openTaskCount(c.openTasksIn(id)),
                    style: const TextStyle(),
                  ),
                  Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: CivicButton.secondary(
                      expand: false,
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
  Widget _teamPage(double place) => _page(
    _projectsBar,
    TabbedPage(
      place: place,
      spacing: 16.0,
      measure: context.civicTheme.measure,
      tabs: _projectTabs,
      body: load(
        () => CivicListGroup(
          children: [
            for (final person in team)
              CivicListRow(
                leading: ExcludeSemantics(
                  child: CivicAvatar(name: c.personName(person.id), size: 40),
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
    maxWidth: place,
  );

  /// What [person] is on now.
  String _nowOf(String person) => switch (c.currentTask(person)) {
    final task? => w.nowOn(w.text(task.title)),
    null => w.noTimerRunning,
  };
}
