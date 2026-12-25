part of '../stint_streamline.dart';

extension _Projects on _WorkspaceState {
  /// Projects: the projects by client and, side by side on a wide window,
  /// the one open; or the team.
  Widget projectsPlace() => SafeArea(
    // The panes split the room clear of the floating navigation, as the
    // tasks' do.
    bottom: false,
    child: NavigatorPopHandler<void>(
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
                        StreamlinePageRoute<void>(builder: builder),
                    detailBuilder: (_, id) => sideBySide
                        ? StintPane.detail(
                            child: _projectPage(id, pushed: false),
                          )
                        : _projectPage(id, pushed: true),
                    emptyDetailBuilder: (_) => Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        StreamlineAppBar(
                          title: Text(w.projects),
                          titleSpacing: margin,
                        ),
                        Expanded(
                          child: SafeArea(
                            top: false,
                            child: _centred(
                              Visibility(
                                visible: c.state == DataState.ready,
                                child: StreamlineStatusView(
                                  icon: const StreamlineIcon(
                                    StreamlineIcons.folder,
                                  ),
                                  title: Text(w.chooseProject),
                                  message: Text(w.chooseProjectHelp),
                                ),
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
    ),
  );

  /// The place's two views, under its bar.
  Widget get _projectTabs => _wholeTabs(
    StreamlineTabBar(
      key: projectTabs,
      semanticLabel: w.projects,
      selectedIndex: c.projectView.index,
      onChanged: (i) => c.showProjects(ProjectView.values[i]),
      tabs: [
        StreamlineTab(label: w.projects),
        StreamlineTab(label: w.team),
      ],
    ),
  );

  /// The place's bar.
  Widget get _projectsBar => StreamlineAppBar(
    title: Text(w.projects),
    titleSpacing: margin,
    actions: [command],
  );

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
        child: SafeArea(
          top: false,
          child: scrolled(
            (_) => Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 16,
              children: [
                _projectTabs,
                dataBody(
                  () => tree
                      ? StreamlineTree<String>(
                          controller: projectTree.controller,
                          labelOf: projectTree.labelOf,
                          onActivate: projectTree.activate,
                          semanticLabel: w.projectsByClient,
                          iconOf: (node, {required expanded}) => StreamlineIcon(
                            projectTree.controller.hasChildren(node)
                                ? StreamlineIcons.work
                                : StreamlineIcons.folder,
                          ),
                        )
                      : Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          spacing: 24,
                          children: [
                            for (final client in c.clientsWithWork)
                              _clientGroup(client.id, [
                                for (final plan in c.projectsFor(client.id))
                                  StreamlineListTile(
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
  Widget _people(ProjectPlan plan, {int most = 4}) => StreamlineAvatarGroup(
    semanticLabel: w.peopleOn(c.peopleOn(plan.project)),
    max: most,
    size: 32,
    children: [
      for (final person in plan.members)
        StreamlineAvatar(initials: _initials(c.personName(person)), size: 32),
    ],
  );

  /// [child], with [person]'s facts in a card as a pointer rests on it.
  Widget _personCard(String person, Widget child) => KeyedSubtree(
    key: ValueKey('person-$person'),
    child: StreamlineHoverCard(card: (_) => _personFacts(person), child: child),
  );

  /// Who [person] is, what they are on now and their week so far.
  Widget _personFacts(String person) {
    final theme = StreamlineTheme.of(context);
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
          style: type.small.copyWith(color: colors.inkSoft),
        ),
        Text(
          task == null ? w.noTimerRunning : w.nowOn(w.text(task.title)),
          style: type.body,
        ),
        Text(
          w.weekHours(c.weekMinutesOf(person)),
          style: type.small.copyWith(color: colors.inkSoft),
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
      final theme = StreamlineTheme.of(ctx);
      final type = theme.textTheme, colors = theme.colors;
      final next = plan.stage.next;
      final chart = c.chartOf(id);
      final wide = MediaQuery.sizeOf(ctx).width >= 600;
      List<RawChartPoint> points(List<double> ys) => [
        for (final (i, y) in ys.indexed) RawChartPoint(i.toDouble(), y),
      ];
      final budgetField = StreamlineInputGroup(
        controller: budget.showing(id),
        label: w.budget,
        suffix: w.hoursUnit,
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
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              spacing: 8,
              children: [
                Flexible(
                  child: Text(
                    type.caps(w.hoursUsed, Localizations.maybeLocaleOf(ctx)),
                    style: type.overline.copyWith(color: colors.inkSoft),
                  ),
                ),
                Flexible(
                  child: Text(
                    w.usedOfBudget(used, plan.budget),
                    style: StreamlineTheme.of(context).textTheme.small,
                    textAlign: TextAlign.end,
                  ),
                ),
              ],
            ),
          ),
          StreamlineMeter(
            value: math.min(used, plan.budget) / 60,
            max: plan.budget / 60,
            high: plan.budget * 0.9 / 60,
            optimum: 0,
            semanticLabel: w.hoursUsed,
            semanticValue: w.usedOfBudget(used, plan.budget),
          ),
        ],
      );
      final dates = StreamlineDateRangePicker(
        label: w.dates,
        value: StreamlineDateRange(start: plan.start, end: plan.end),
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
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            StreamlineAppBar(
              title: Text(c.projectName(id)),
              titleSpacing: margin,
              automaticallyImplyLeading: false,
              leading: pushed
                  ? StreamlineIconButton(
                      flat: true,
                      icon: const StreamlineIcon(StreamlineIcons.back),
                      semanticLabel: RawWidgetsLocalizations.of(context)
                          .backButtonTooltip,
                      onPressed: () => c.openProject(null),
                    )
                  : null,
              actions: [if (pushed) command],
            ),
            Expanded(
              child: SafeArea(
                top: false,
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
                                  style: type.small.copyWith(
                                    color: colors.inkSoft,
                                  ),
                                ),
                              ),
                              _people(plan),
                            ],
                          ),
                          StintSteps(
                            names: [
                              for (final s in ProjectStage.values)
                                w.stageName(s),
                            ],
                            current: plan.stage.index,
                            heard: w.stageOf(plan.stage),
                            inset: 4,
                            styleOf: (step) => type.small.copyWith(
                              color: step <= plan.stage.index
                                  ? colors.ink
                                  : colors.inkSoft,
                              fontWeight: step == plan.stage.index
                                  ? FontWeight.w600
                                  : FontWeight.w400,
                            ),
                            builder: (names) => StreamlineStepProgress(
                              steps: names,
                              current: plan.stage.index,
                            ),
                          ),
                          if (next != null)
                            Align(
                              alignment: AlignmentDirectional.centerStart,
                              child: StreamlineButton(
                                icon: const StreamlineIcon(
                                  StreamlineIcons.forward,
                                ),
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
                          StreamlineAreaChart(
                            height: 220,
                            xAxis: RawChartXAxis.band,
                            categories: chart.labels,
                            formatY: (hours) =>
                                w.wholeHours((hours * 60).round()),
                            semanticLabel: w.hoursToDate,
                            semanticSummary: w.hoursChartSummary(
                              used,
                              plan.budget,
                              chart.labels.length,
                            ),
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
                                        child: StreamlineAvatar(
                                          initials: _initials(
                                            c.personName(person),
                                          ),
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
                        spacing: 16,
                        children: [
                          _heading(w.tasks),
                          Text(
                            w.openTaskCount(c.openTasksIn(id)),
                            style: type.body,
                          ),
                          Align(
                            alignment: AlignmentDirectional.centerStart,
                            child: StreamlineButton(
                              icon: const StreamlineIcon(StreamlineIcons.list),
                              onPressed: () => c.showProjectTasks(id),
                              child: Text(w.showTasks),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  measure: 720,
                ),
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
        child: SafeArea(
          top: false,
          child: scrolled(
            (_) => TabbedPage(
              place: place,
              spacing: 16,
              measure: _measure,
              seam: 2,
              tabs: _projectTabs,
              body: dataBody(
                () => _Group(
                  rows: [
                    for (final person in team)
                      StreamlineListTile(
                        leading: ExcludeSemantics(
                          child: StreamlineAvatar(
                            initials: _initials(c.personName(person.id)),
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
            measure: place,
          ),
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
