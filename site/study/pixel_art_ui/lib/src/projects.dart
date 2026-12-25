part of '../stint_pixel_art.dart';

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
                      PixelPageRoute<void>(builder: builder),
                  detailBuilder: (_, id) => sideBySide
                      ? StintPane.detail(child: _projectPage(id, pushed: false))
                      : _projectPage(id, pushed: true),
                  emptyDetailBuilder: (_) => Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      PixelAppBar(title: Text(w.projects), style: barRoom),
                      Expanded(
                        child: _centred(
                          Visibility(
                            visible: c.state == DataState.ready,
                            child: PixelStatusView(
                              icon: PixelIcons.folder,
                              title: Text(w.chooseProject),
                              message: Text(w.chooseProjectHelp),
                            ),
                          ),
                        ),
                      ),
                    ],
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
  Widget get _projectTabs => PixelTabBar(
    key: projectTabs,
    semanticLabel: w.projects,
    selectedIndex: c.projectView.index,
    onChanged: (i) => c.showProjects(ProjectView.values[i]),
    tabs: [
      PixelTab(label: Text(w.projects)),
      PixelTab(label: Text(w.team)),
    ],
  );

  /// The place's bar.
  Widget get _projectsBar =>
      PixelAppBar(title: Text(w.projects), style: barRoom, actions: [command]);

  /// The list pane: side by side, a seam stands at its end, as the task
  /// list's does.
  Widget _listPane(bool sideBySide, Widget child) =>
      _Seam(shown: sideBySide, child: child);

  /// The projects under their clients: a tree on a wide window, a group of
  /// rows for each client on a phone.
  Widget _projectList({required bool tree}) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      _projectsBar,
      Expanded(
        child: scrolled(
          (_) => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 16,
            children: [
              _projectTabs,
              dataBody(
                () => tree
                    ? PixelTree<String>(
                        controller: projectTree.controller,
                        labelOf: projectTree.labelOf,
                        onActivate: projectTree.activate,
                        semanticLabel: w.projectsByClient,
                        iconOf: (node, {required expanded}) => PixelIcon(
                          projectTree.controller.hasChildren(node)
                              ? PixelIcons.users
                              : PixelIcons.folder,
                        ),
                      )
                    : Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        spacing: 24,
                        children: [
                          for (final client in c.clientsWithWork)
                            _clientGroup(client.id, [
                              for (final plan in c.projectsFor(client.id))
                                PixelListTile(
                                  title: Text(
                                    c.projectName(plan.project),
                                    maxLines: 2,
                                  ),
                                  subtitle: Text(_projectLine(plan)),
                                  // In large text the row is its words'; the project's page
                                  // shows its people.
                                  trailing: large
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
        ),
      ),
    ],
  );

  /// A client's projects under its name.
  Widget _clientGroup(String client, List<Widget> rows) =>
      _Group(header: c.clientName(client), rows: rows);

  /// The line under a project's name: its stage and its hours of the budget.
  String _projectLine(ProjectPlan plan) => w.metaLine([
    w.stageName(plan.stage),
    w.usedOfBudget(c.minutesOn(plan.project), plan.budget),
  ]);

  /// The people on [plan], their avatars overlapping, the lead first.
  Widget _people(ProjectPlan plan, {int most = 4}) => PixelAvatarGroup(
    semanticLabel: w.peopleOn(c.peopleOn(plan.project)),
    max: most,
    children: [
      for (final person in plan.members)
        PixelAvatar(
          initials: _initials(c.personName(person)),
          tone: _tone(person),
        ),
    ],
  );

  /// [child], with [person]'s facts in a card as a pointer rests on it.
  Widget _personCard(String person, Widget child) => KeyedSubtree(
    key: ValueKey('person-$person'),
    child: PixelHoverCard(card: (_) => _personFacts(person), child: child),
  );

  /// Who [person] is, what they are on now and their week so far.
  Widget _personFacts(String person) {
    final theme = PixelTheme.of(context);
    final type = theme.textTheme, colors = theme.colors;
    final task = c.currentTask(person);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      spacing: 4,
      children: [
        Text(c.personName(person), style: type.body),
        Text(
          c.roleOf(person),
          style: type.caption.copyWith(color: colors.textMuted),
        ),
        Text(
          task == null ? w.noTimerRunning : w.nowOn(w.text(task.title)),
          style: type.body,
        ),
        Text(
          w.weekHours(c.weekMinutesOf(person)),
          style: type.caption.copyWith(color: colors.textMuted),
        ),
      ],
    );
  }

  /// A section's name on a project's page.
  Widget _heading(String text) => _SectionHead(text);

  /// A project's page: its client and stage, its budget against the hours
  /// used, its dates, its hours week by week, its people and its tasks.
  /// [pushed]: a page over the list, with a key back to it.
  Widget _projectPage(String id, {required bool pushed}) => ListenableBuilder(
    listenable: budget,
    builder: (ctx, _) {
      if (c.data.plans[id] == null) return const SizedBox.shrink();
      final plan = c.planOf(id), used = c.minutesOn(id);
      final theme = PixelTheme.of(ctx);
      final type = theme.textTheme, colors = theme.colors;
      final next = plan.stage.next;
      final chart = c.chartOf(id);
      final wide = MediaQuery.sizeOf(ctx).width >= 600;
      final budgetField = PixelTextField(
        controller: budget.showing(id),
        labelText: w.budget,
        suffixText: w.hoursUnit,
        keyboardType: TextInputType.number,
        errorText: budget.error,
        onChanged: budget.changed,
      );
      final meter = Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 8,
        children: [
          // The bar's label and figure, said by the bar itself.
          ExcludeSemantics(
            child: Wrap(
              alignment: WrapAlignment.spaceBetween,
              spacing: 8,
              children: [
                Text(
                  w.hoursUsed,
                  style: type.caption.copyWith(color: colors.textMuted),
                ),
                Text(
                  w.usedOfBudget(used, plan.budget),
                  style: PixelTheme.of(context).textTheme.caption,
                ),
              ],
            ),
          ),
          PixelMeter(
            value: math.min(used, plan.budget) / 60,
            max: plan.budget / 60,
            high: plan.budget * 0.9 / 60,
            optimum: 0,
            semanticLabel: w.hoursUsed,
            semanticValue: w.usedOfBudget(used, plan.budget),
          ),
        ],
      );
      final dates = PixelDateRangePicker(
        labelText: w.dates,
        value: PixelDateRange(start: plan.start, end: plan.end),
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
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            PixelAppBar(
              title: Text(c.projectName(id)),
              style: barRoom,
              automaticallyImplyLeading: false,
              leading: pushed
                  ? PixelIconButton(
                      flat: true,
                      icon: const PixelIcon(PixelIcons.back),
                      semanticLabel: RawWidgetsLocalizations.of(context)
                          .backButtonTooltip,
                      onPressed: () => c.openProject(null),
                    )
                  : null,
              actions: [if (pushed) command],
            ),
            Expanded(
              child: scrolled(
                (_) => Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: 24,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      spacing: 16,
                      children: [
                        Row(
                          spacing: 16,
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
                        PixelStepProgress(
                          steps: [
                            for (final stage in ProjectStage.values)
                              w.stageName(stage),
                          ],
                          currentStep: plan.stage.index,
                        ),
                        if (next != null)
                          Align(
                            alignment: AlignmentDirectional.centerStart,
                            child: PixelButton(
                              icon: const PixelIcon(PixelIcons.forward),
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
                        spacing: 16,
                        children: [
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            spacing: 24,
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
                        spacing: 16,
                        children: [budgetField, dates, meter],
                      ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      spacing: 16,
                      children: [
                        _heading(w.hoursToDate),
                        PixelAreaChart(
                          height: 110,
                          labels: chart.labels,
                          series: [
                            // The budget behind, the hours to date in front of it.
                            PixelChartSeries(w.budget, chart.budget),
                            PixelChartSeries(w.hoursSeries, chart.hours),
                          ],
                          valueFormat: w.wholeHoursFormat,
                          semanticLabel: w.hoursToDate,
                          semanticSummary: w.hoursChartSummary(
                            used,
                            plan.budget,
                            chart.labels.length,
                          ),
                        ),
                      ],
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      spacing: 16,
                      children: [
                        _heading(w.team),
                        Wrap(
                          spacing: 24,
                          runSpacing: 8,
                          children: [
                            for (final (i, person) in plan.members.indexed)
                              _personCard(
                                person,
                                Row(
                                  mainAxisSize: MainAxisSize.min,
                                  spacing: 8,
                                  children: [
                                    ExcludeSemantics(
                                      child: PixelAvatar(
                                        initials: _initials(
                                          c.personName(person),
                                        ),
                                        tone: _tone(person),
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
                      spacing: 16,
                      children: [
                        _heading(w.tasks),
                        Text(
                          w.openTaskCount(c.openTasksIn(id)),
                          style: type.body,
                        ),
                        Align(
                          alignment: AlignmentDirectional.centerStart,
                          child: PixelButton(
                            icon: const PixelIcon(PixelIcons.tasks),
                            onPressed: () => c.showProjectTasks(id),
                            child: Text(w.showTasks),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                measure: 360,
              ),
            ),
          ],
        ),
      );
    },
  );

  /// The team: each teammate's role, what they are on now and their week.
  Widget _teamPage(double place) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      _projectsBar,
      Expanded(
        child: scrolled(
          (_) => TabbedPage(
            place: place,
            spacing: 16,
            measure: grid.art(_measure),
            tabs: _projectTabs,
            body: dataBody(
              () => _Group(
                rows: [
                  for (final person in team)
                    PixelListTile(
                      leading: ExcludeSemantics(
                        child: _Lead(
                          size: 24,
                          child: PixelAvatar(
                            initials: _initials(c.personName(person.id)),
                            tone: _tone(person.id),
                          ),
                        ),
                      ),
                      title: Text(c.personName(person.id)),
                      // Each line wraps on its own: pixel type is wide.
                      subtitle: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            w.metaLine([
                              c.roleOf(person.id),
                              w.weekHours(c.weekMinutesOf(person.id)),
                            ]),
                          ),
                          Text(_nowOf(person.id)),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ),
          measure: place.ceil(),
        ),
      ),
    ],
  );

  /// What [person] is on now.
  String _nowOf(String person) => switch (c.currentTask(person)) {
    final task? => w.nowOn(w.text(task.title)),
    null => w.noTimerRunning,
  };
}
