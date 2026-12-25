part of '../stint_hologram.dart';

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
                  listBuilder: (_) => sideBySide
                      ? StintPane.list(
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Expanded(child: _projectList(tree: true)),
                              const HologramDivider.vertical(space: 1),
                            ],
                          ),
                        )
                      : _projectList(tree: false),
                  detailRouteBuilder: (builder) =>
                      HologramPageRoute<void>(builder: builder),
                  detailBuilder: (_, id) => sideBySide
                      ? StintPane.detail(child: _projectPage(id, pushed: false))
                      : _projectPage(id, pushed: true),
                  emptyDetailBuilder: (_) => _Screen(
                    topBar: HologramAppBar(title: Text(w.projects)),
                    scroll: false,
                    body: _centred(
                      Visibility(
                        visible: c.state == DataState.ready,
                        child: HologramStatusView(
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
    child: HologramTabs(
      key: projectTabs,
      semanticLabel: w.projects,
      selectedIndex: c.projectView.index,
      onChanged: (i) => c.showProjects(ProjectView.values[i]),
      tabs: [Text(w.projects), Text(w.team)],
    ),
  );

  HologramAppBar get _projectsBar =>
      HologramAppBar(title: Text(w.projects), actions: [command]);

  /// The projects under their clients: a tree on a wide window, a group of
  /// rows for each client on a phone.
  Widget _projectList({required bool tree}) => _Screen(
    topBar: _projectsBar,
    body: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: _section,
      children: [
        _projectTabs,
        dataBody(
          () => tree
              ? HologramTreeView<String>(
                  controller: projectTree.controller,
                  labelOf: projectTree.labelOf,
                  onActivate: projectTree.activate,
                  semanticLabel: w.projectsByClient,
                  leading: (_, node) => Icon(
                    projectTree.controller.hasChildren(node)
                        ? LucideIcons.building2
                        : LucideIcons.folder,
                  ),
                )
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: _section,
                  children: [
                    for (final client in c.clientsWithWork)
                      HologramListGroup(
                        header: Text(c.clientName(client.id)),
                        children: [
                          for (final plan in c.projectsFor(client.id))
                            HologramListRow(
                              title: Text(
                                c.projectName(plan.project),
                                maxLines: 2,
                              ),
                              subtitle: Text(
                                w.metaLine([
                                  w.stageName(plan.stage),
                                  w.usedOfBudget(
                                    c.minutesOn(plan.project),
                                    plan.budget,
                                  ),
                                ]),
                              ),
                              // In large text the row is its words'; the project's page
                              // shows its people.
                              trailing: largeText(context)
                                  ? null
                                  : _people(plan, size: 28, most: 3),
                              onTap: () => c.openProject(plan.project),
                            ),
                        ],
                      ),
                  ],
                ),
        ),
      ],
    ),
  );

  /// The people on [plan]: their avatars overlapping, the lead first.
  Widget _people(ProjectPlan plan, {double size = 36, int most = 5}) =>
      HologramAvatarGroup(
        size: size,
        max: most,
        overlap: size / 4,
        semanticLabel: w.peopleOn(c.peopleOn(plan.project)),
        children: [
          for (final person in plan.members)
            HologramAvatar(
              initials: _initials(c.personName(person)),
              size: size,
              semanticLabel: c.personName(person),
            ),
        ],
      );

  /// [avatar], with [person]'s facts in a card as a pointer rests on it.
  Widget _personCard(String person, Widget avatar) => KeyedSubtree(
    key: ValueKey('person-$person'),
    child: HologramHoverCard(card: (_) => _personFacts(person), child: avatar),
  );

  /// Who [person] is, what they are on now and their week so far.
  Widget _personFacts(String person) {
    final type = theme.textTheme, colors = theme.colors;
    final task = c.currentTask(person);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      spacing: 4,
      children: [
        Text(c.personName(person), style: type.label),
        Text(c.roleOf(person), style: type.secondary),
        Text(
          task == null ? w.noTimerRunning : w.nowOn(w.text(task.title)),
          style: type.body,
        ),
        Text(
          w.weekHours(c.weekMinutesOf(person)),
          style: type.secondary.copyWith(color: colors.inkMuted),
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
      final over = used > plan.budget;
      final type = theme.textTheme, colors = theme.colors;
      final next = plan.stage.next;
      final chart = c.chartOf(id);
      final wide = MediaQuery.sizeOf(ctx).width >= 600;
      Widget heading(String text) =>
          Semantics(header: true, child: Text(text, style: type.heading));
      final budgetField = HologramInputGroup(
        controller: budget.showing(id),
        labelText: w.budget,
        trailing: Text(w.hoursUnit),
        keyboardType: TextInputType.number,
        errorText: budget.error,
        onChanged: budget.changed,
      );
      final meter = Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 6,
        children: [
          // Its name over the cells as a field's label stands over its well,
          // the figure at the line's end on its baseline; the meter says
          // both.
          ExcludeSemantics(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              spacing: 12,
              children: [
                Flexible(
                  child: Text(
                    w.hoursUsed,
                    style: type.label.copyWith(color: colors.inkMuted),
                  ),
                ),
                Flexible(
                  child: Text(
                    w.usedOfBudget(used, plan.budget),
                    style: type.secondary.copyWith(
                      color: over ? colors.danger : colors.inkMuted,
                    ),
                    textAlign: TextAlign.end,
                  ),
                ),
              ],
            ),
          ),
          HologramMeter(
            value: used.clamp(0, plan.budget) / 60,
            max: plan.budget / 60,
            high: plan.budget * 0.9 / 60,
            optimum: 0,
            semanticLabel: w.hoursUsed,
            semanticValue: w.usedOfBudget(used, plan.budget),
          ),
        ],
      );
      final dates = HologramDateRangePicker(
        labelText: w.dates,
        value: HologramDateRange(start: plan.start, end: plan.end),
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
        child: _Screen(
          topBar: HologramAppBar(
            title: Text(c.projectName(id)),
            leading: pushed
                ? HologramIconButton(
                    icon: const Icon(LucideIcons.chevronLeftDir),
                    semanticLabel: RawWidgetsLocalizations.of(ctx)
                        .backButtonTooltip,
                    onPressed: () => c.openProject(null),
                  )
                : null,
            actions: [if (pushed) command],
          ),
          maxWidth: 720,
          body: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: _section,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: _gap,
                children: [
                  Row(
                    spacing: _gap,
                    children: [
                      Expanded(
                        child: Text(
                          c.clientName(plan.client),
                          style: type.label.copyWith(color: colors.inkMuted),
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
                      color: step == plan.stage.index
                          ? colors.ink
                          : step < plan.stage.index
                          ? colors.inkMuted
                          : colors.inkFaint,
                    ),
                    builder: (names) => HologramStepProgress(
                      steps: names,
                      currentStep: plan.stage.index,
                    ),
                  ),
                  if (next != null)
                    Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: HologramButton(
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
                  spacing: _gap,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: _section,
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
                  spacing: _gap,
                  children: [budgetField, dates, meter],
                ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: _gap,
                children: [
                  heading(w.hoursToDate),
                  HologramAreaChart(
                    height: 220,
                    labels: chart.labels,
                    series: [
                      // The budget behind, the hours to date in front of it in the
                      // palette's own light.
                      HologramChartSeries(
                        w.budget,
                        chart.budget,
                        color: colors.inkFaint,
                      ),
                      HologramChartSeries(
                        w.hoursSeries,
                        chart.hours,
                        color: colors.light,
                      ),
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
                spacing: _gap,
                children: [
                  heading(w.team),
                  Wrap(
                    spacing: _section,
                    runSpacing: _gap,
                    children: [
                      for (final (i, person) in plan.members.indexed)
                        _personCard(
                          person,
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            spacing: 8,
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
                spacing: _gap,
                children: [
                  heading(w.tasks),
                  Text(w.openTaskCount(c.openTasksIn(id)), style: type.body),
                  Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: HologramButton(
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

  /// The team: each teammate's work, what they are on now and their week.
  Widget _teamPage(double place) => _Screen(
    topBar: _projectsBar,
    maxWidth: place,
    body: TabbedPage(
      place: place,
      spacing: _section,
      measure: _measure,
      seam: 1,
      tabs: _projectTabs,
      body: dataBody(
        () => LayoutBuilder(
          builder: (_, box) {
            final columns = box.maxWidth >= 720 ? 2 : 1;
            final cardWidth = (box.maxWidth - _gap * (columns - 1)) / columns;
            return Wrap(
              spacing: _gap,
              runSpacing: _gap,
              children: [
                for (final person in team)
                  SizedBox(
                    width: cardWidth,
                    child: HologramCard(
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        spacing: _gap,
                        children: [
                          _Avatar(id: person.id, name: c.personName(person.id)),
                          Expanded(child: _personFacts(person.id)),
                        ],
                      ),
                    ),
                  ),
              ],
            );
          },
        ),
      ),
    ),
  );
}
